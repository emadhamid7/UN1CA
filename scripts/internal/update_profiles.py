#!/usr/bin/env python3
"""Keep the ART profiles working after the jars and apps have been modified.

ART compiles the framework on the phone with the help of /system/etc/boot-image.prof. The profile stores the
checksum of every dex file, and the number of the methods and classes instead of their names. Both change when
a jar is rebuilt, then ART skips the whole jar and all of its code is interpreted, which is very slow.
This finds the same methods and classes in the rebuilt files and writes the new numbers and checksums.

update_profiles.py <stock system folder> <new system folder>
"""
import os
import struct
import sys
import zipfile
import zlib

HOT = 1
IC_MISSING, IC_MEGAMORPHIC = 6, 7


class Dex:
    """Names of the classes and methods of a dex file"""

    def __init__(self, data):
        self.d = data
        (self.nstr, self.ostr, self.ntype, self.otype, self.nproto, self.oproto,
         _, _, self.nmeth, self.ometh) = struct.unpack_from("<10I", data, 0x38)
        self.cache = {}
        self.classes = None

    def string(self, i):
        if i not in self.cache:
            p = struct.unpack_from("<I", self.d, self.ostr + 4 * i)[0]
            while self.d[p] & 0x80:
                p += 1
            self.cache[i] = self.d[p + 1:self.d.index(b"\0", p + 1)]
        return self.cache[i]

    def type(self, i):
        return self.string(struct.unpack_from("<I", self.d, self.otype + 4 * i)[0])

    def defined(self):
        if self.classes is None:
            n, o = struct.unpack_from("<2I", self.d, 0x60)
            self.classes = {self.type(struct.unpack_from("<I", self.d, o + 32 * i)[0]) for i in range(n)}
        return self.classes

    def types(self):
        return [self.type(i) for i in range(self.ntype)]

    def proto(self, i):
        _, ret, off = struct.unpack_from("<III", self.d, self.oproto + 12 * i)
        args = ()
        if off:
            n = struct.unpack_from("<I", self.d, off)[0]
            args = tuple(self.type(t) for t in struct.unpack_from("<%dH" % n, self.d, off + 4))
        return (self.type(ret),) + args

    def methods(self):
        protos = [self.proto(i) for i in range(self.nproto)]
        r = []
        for i in range(self.nmeth):
            c, p, n = struct.unpack_from("<HHI", self.d, self.ometh + 8 * i)
            r.append((self.type(c), self.string(n), protos[p]))
        return r


def read_profile(path):
    with open(path, "rb") as f:
        b = f.read()
    if b[:4] != b"pro\0" or b[4:8] not in (b"015\0", b"016\0"):
        raise ValueError("unknown profile version")
    sections = []
    for i in range(struct.unpack_from("<I", b, 8)[0]):
        kind, off, size, inflated = struct.unpack_from("<4I", b, 12 + 16 * i)
        data = b[off:off + size]
        sections.append((kind, zlib.decompress(data) if inflated else data, bool(inflated)))
    return b[:8], sections


def write_profile(path, head, sections):
    off = 12 + 16 * len(sections)
    table = struct.pack("<I", len(sections))
    body = b""
    for kind, data, compress in sections:
        out = zlib.compress(data, 9) if compress else data
        table += struct.pack("<4I", kind, off + len(body), len(out), len(data) if compress else 0)
        body += out
    with open(path, "wb") as f:
        f.write(head + table + body)


def new_type(i, old_count, new_count, tmap):
    # Numbers after the last class of the dex are names stored in the profile
    if i >= old_count:
        return i - old_count + new_count
    return tmap.get(i)


class Map:
    """Old number -> (number of the dex in the profile, new number)"""

    def __init__(self, old, new):
        self.old, self.new = old, new
        self.type_names, self.method_names = old.types(), old.methods()
        self.new_types = {t: j for j, t in enumerate(new.types())}
        self.new_methods = {m: j for j, m in enumerate(new.methods())}
        self.defined = new.defined()

    def type(self, i):
        # Numbers after the last class of the dex are names stored in the profile
        if i >= self.old.ntype:
            return i - self.old.ntype + self.new.ntype
        return self.new_types.get(self.type_names[i])


def diffs(values):
    return [b - a for a, b in zip([0] + values, values)]


def read_deltas(d, o, n):
    r, cur = [], 0
    for x in struct.unpack_from("<%dH" % n, d, o):
        cur += x
        r.append(cur)
    return r


def moved_to(maps, pi, cls):
    """The rebuilt dex which has this class, big jars can get their classes in another dex"""
    if cls in maps[pi].defined or cls not in maps[pi].old.defined():
        return pi
    return next((i for i, m in maps.items() if m.jar == maps[pi].jar and cls in m.defined), pi)


def convert(sections, dex_pairs):
    """dex_pairs: profile key -> (old Dex, new Dex, new checksum)"""
    maps, out, lost, kept = {}, [], 0, 0
    for kind, d, compress in sections:
        if kind == 0:
            count, o = struct.unpack_from("<H", d)[0], 2
            r = struct.pack("<H", count)
            for i in range(count):
                crc, nt, nm, kl = struct.unpack_from("<IIIH", d, o)
                key = d[o + 14:o + 14 + kl]
                o += 14 + kl
                name = key.decode()
                if name in dex_pairs:
                    old, new, ncrc = dex_pairs[name]
                    if (old.ntype, old.nmeth) != (nt, nm):
                        raise ValueError("%s does not belong to this profile" % name)
                    maps[i] = Map(old, new)
                    maps[i].jar = name.partition("!")[0]
                    crc, nt, nm = ncrc, new.ntype, new.nmeth
                r += struct.pack("<IIIH", crc, nt, nm, kl) + key
            out.append((kind, r, compress))
        elif kind == 2:
            o, lists = 0, {}
            while o < len(d):
                pi, n = struct.unpack_from("<HH", d, o)
                values = read_deltas(d, o + 4, n)
                o += 4 + 2 * n
                new = lists.setdefault(pi, set())
                for v in values:
                    if pi not in maps:
                        new.add(v)
                    elif v >= maps[pi].old.ntype:
                        new.add(maps[pi].type(v))
                    else:
                        t = moved_to(maps, pi, maps[pi].type_names[v])
                        i = maps[t].new_types.get(maps[pi].type_names[v])
                        if i is not None:
                            lists.setdefault(t, set()).add(i)
            r = b""
            for pi in sorted(lists):
                x = diffs(sorted(lists[pi]))
                r += struct.pack("<HH%dH" % len(x), pi, len(x), *x)
            out.append((kind, r, compress))
        elif kind == 3:
            o, raw, dexes = 0, {}, {}
            while o < len(d):
                pi, size, flags = struct.unpack_from("<HIH", d, o)
                body = d[o + 6:o + 6 + size]
                o += 6 + size
                if pi not in maps:
                    raw[pi] = body
                    continue
                dexes.setdefault(pi, [flags, [], {}])
                for i, bits, cache in read_methods(body, flags, maps[pi].old.nmeth):
                    name = maps[pi].method_names[i]
                    t = moved_to(maps, pi, name[0])
                    j = maps[t].new_methods.get(name)
                    if j is None:
                        lost += cache is not None
                        continue
                    if t not in dexes:
                        dexes[t] = [flags, [], {}]
                    if t != pi and dexes[t][0] != flags and dexes[t][1]:
                        lost += cache is not None
                        continue
                    dexes[t][1].append((j, bits))
                    if cache is not None:
                        kept += 1
                        dexes[t][2][j] = convert_cache(cache, maps[pi], maps[t])
            for pi, (flags, bits, hot) in dexes.items():
                raw[pi] = write_methods(flags, bits, hot, maps[pi].new.nmeth)
            out.append((kind, b"".join(struct.pack("<HI", pi, len(raw[pi])) + raw[pi] for pi in sorted(raw)), compress))
        else:
            out.append((kind, d, compress))
    return out, kept, lost


def read_methods(body, flags, count):
    nflags = bin(flags & ~HOT).count("1")
    size = (count * nflags + 7) // 8
    bitmap = int.from_bytes(body[2:2 + size], "little")
    q, cur, hot = 2 + size, 0, {}
    while q < len(body):
        diff, n = struct.unpack_from("<HH", body, q)
        q += 4
        cur += diff
        hot[cur] = []
        for _ in range(n):
            pc, k = struct.unpack_from("<HB", body, q)
            q += 3
            if k in (IC_MISSING, IC_MEGAMORPHIC):
                hot[cur].append((pc, k))
            else:
                hot[cur].append((pc, read_deltas(body, q, k)))
                q += 2 * k
    text = bin(bitmap)[2:][::-1].ljust(count * nflags, "0")
    for i in range(count):
        bits = [f for f in range(nflags) if text[f * count + i] == "1"]
        if bits or i in hot:
            yield i, bits, hot.get(i)


def convert_cache(cache, old, new):
    r = []
    for pc, types in cache:
        if isinstance(types, list):
            if old is new:
                types = [old.type(t) for t in types]
            else:
                # The names stored in the profile belong to one dex
                types = [new.new_types.get(old.type_names[t]) if t < old.old.ntype else None for t in types]
            types = IC_MISSING if None in types else sorted(types)
        r.append((pc, types))
    return r


def write_methods(flags, bits, hot, count):
    nflags = bin(flags & ~HOT).count("1")
    bitmap = bytearray((count * nflags + 7) // 8)
    for i, fs in bits:
        for f in fs:
            n = f * count + i
            bitmap[n >> 3] |= 1 << (n & 7)
    r, last = [struct.pack("<H", flags), bytes(bitmap)], 0
    for i in sorted(hot):
        r.append(struct.pack("<HH", i - last, len(hot[i])))
        last = i
        for pc, types in hot[i]:
            if isinstance(types, list):
                r.append(struct.pack("<HB%dH" % len(types), pc, len(types), *diffs(types)))
            else:
                r.append(struct.pack("<HB", pc, types))
    return b"".join(r)


def dex_files(path):
    """name -> (checksum in a profile, function which returns the dex)"""
    r = {}
    with zipfile.ZipFile(path) as z:
        for i in z.infolist():
            if not i.filename.startswith("classes") or not i.filename.endswith(".dex"):
                continue
            with z.open(i) as f:
                container = f.read(8) == b"dex\n041\0"
            if not container:
                r[i.filename] = (i.CRC, lambda n=i.filename: read_dex(path, n))
                continue
            # A single file can hold all of the dex files since version 041, one after another. All of the offsets
            # are from the start of the file
            d, o, n = z.read(i), 0, 0
            while o < len(d):
                size, header = struct.unpack_from("<II", d, o + 0x20)
                r["classes%s.dex" % (n + 1 if n else "")] = (
                    (i.CRC + n) & 0xffffffff, lambda o=o, h=header, d=d: d[o:o + h] + d[h:])
                o += size
                n += 1
    return r


def read_dex(path, name):
    with zipfile.ZipFile(path) as z:
        return z.read(name)


def update(profile, archives):
    """archives: name in the profile -> (stock file, new file)"""
    head, sections = read_profile(profile)
    d, pairs = sections[0][1], {}
    o = 2
    for _ in range(struct.unpack_from("<H", d)[0]):
        crc, _, _, kl = struct.unpack_from("<IIIH", d, o)
        key = d[o + 14:o + 14 + kl].decode()
        o += 14 + kl
        name, _, dex = key.partition("!")
        dex = dex or "classes.dex"
        if name not in archives:
            continue
        stock, new = archives[name]
        if not os.path.isfile(stock) or not os.path.isfile(new):
            continue
        olds, news = dex_files(stock), dex_files(new)
        if dex not in news or news[dex][0] == crc:
            continue
        if dex not in olds or olds[dex][0] != crc:
            raise ValueError("%s is not the stock file of this profile" % name)
        pairs[key] = (Dex(olds[dex][1]()), Dex(news[dex][1]()), news[dex][0])
    if not pairs:
        return None
    sections, kept, lost = convert(sections, pairs)
    write_profile(profile, head, sections)
    return len(pairs), kept, lost


def main():
    stock, work = sys.argv[1:3]
    failed = False

    def run(profile, archives):
        nonlocal failed
        try:
            r = update(profile, archives)
        except (ValueError, KeyError, struct.error, zlib.error, zipfile.BadZipFile) as e:
            print("- %s: %s" % (os.path.relpath(profile, work), e))
            return False
        if r:
            print("- %s: %d dex files, %d hot methods kept, %d gone" % ((os.path.relpath(profile, work),) + r))
        return True

    boot = os.path.join(work, "etc/boot-image.prof")
    if os.path.isfile(boot):
        names = [f for f in os.listdir(os.path.join(work, "framework")) if f.endswith(".jar")]
        failed = not run(boot, {f: (os.path.join(stock, "framework", f), os.path.join(work, "framework", f))
                                for f in names})
    for base, _, files in os.walk(work):
        for f in files:
            if f.endswith((".apk.prof", ".jar.prof")):
                a = os.path.join(base, f[:-5])
                b = os.path.join(stock, os.path.relpath(a, work))
                run(os.path.join(base, f), {f[:-5]: (b, a), "base.apk": (b, a)})
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
