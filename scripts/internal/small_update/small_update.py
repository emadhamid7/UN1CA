#!/usr/bin/env python3
"""
Makes the small update zips, used by scripts/internal/save_ota.sh (needs root to open the images)

small_update.py <target files zip> <update-binary> <output folder> [file list of an older build]...

Writes in the output folder:
- files.txt.gz: list of all of the files in this build, to compare it with the next ones
- <older build timestamp>.zip: files which have changed since that build (not signed)
- result.json: what can be done from each one of the older builds, "small", "same" (no changes) or "full"
"""

import gzip
import hashlib
import json
import os
import re
import shutil
import stat
import struct
import subprocess
import sys
import zipfile
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
# Image in the zip: where it is in the phone
PARTITIONS = {"system": "", "vendor": "/vendor", "product": "/product", "odm": "/odm", "optics": "/optics", "prism": "/prism"}
# Image in the zip: name of the partition
IMAGES = {"boot": "boot", "dt": "dtb", "dtbo": "dtbo", "init_boot": "init_boot", "vendor_boot": "vendor_boot"}
BLOCK = "/dev/block/bootdevice/by-name/"
# Bigger than this it is better to download the whole build
MAX_SIZE = 1500000000
# These lines are different in every build
BUILD_LINES = re.compile(rb"^ro\.unica\.(version|timestamp|fingerprint)=.*$", re.M)
# The phone must be restarted after these files are updated, before installing anything else
REBOOT = re.compile(r"^(/init|/system/bin/(init|unica_update|sh$|toybox|linker)|/(system|vendor)/etc/(init|selinux|fstab|vintf)|"
                    r"/system/apex/|/system/etc/linker|/system/framework/framework-res\.apk|/system/lib(64)?/(bootstrap/|lib(c|dl|m)\.so)|"
                    r"/system/priv-app/ChoiDujour/|/vendor/(firmware|lib(64)?/(hw|modules))/|/vendor/bin/hw/)")


def run(*cmd):
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL)


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def extract(z, name, out):
    """Extract an image, sparse ones are converted"""
    with z.open(name) as f, open(out, "wb") as o:
        head = f.read(28)
        if head[:4] != b"\x3a\xff\x26\xed":
            o.write(head)
            shutil.copyfileobj(f, o, 1 << 20)
            return
        _, _, _, hs, cs, bs, total, chunks, _ = struct.unpack("<IHHHHIIII", head)
        f.read(hs - 28)
        for _ in range(chunks):
            kind, _, blocks, size = struct.unpack("<HHII", f.read(12))
            f.read(cs - 12)
            size -= cs
            if kind == 0xCAC1:
                while size:
                    b = f.read(min(size, 1 << 20))
                    o.write(b)
                    size -= len(b)
            elif kind == 0xCAC2:
                fill = f.read(4)
                if fill == b"\0\0\0\0":
                    o.seek(blocks * bs, 1)
                else:
                    o.write(fill * (blocks * bs // 4))
            else:
                f.read(size)
                if kind == 0xCAC3:
                    o.seek(blocks * bs, 1)
        o.truncate(total * bs)


def mount(img, folder):
    os.makedirs(folder)
    run("mount", "-o", "ro,loop,noload", img, folder)


def fingerprint(path, digest, tmp):
    """Same value if the content is the same, the files in APKs/JARs have a different date in every build"""
    if path.endswith("/build.prop"):
        with open(path, "rb") as f:
            return hashlib.sha256(BUILD_LINES.sub(b"", f.read())).hexdigest()
    if not path.endswith((".apk", ".jar", ".zip", ".apex")) or not zipfile.is_zipfile(path):
        return digest
    h = hashlib.sha256()
    with zipfile.ZipFile(path) as z:
        names = [(i.filename, i.CRC, i.file_size, i.compress_type) for i in z.infolist()]
        if path.endswith(".apex") and "apex_payload.img" in z.namelist():
            # It is an image which is made again in every build, look at the files in it
            names = [n for n in names if not n[0].startswith("META-INF/") and n[0] != "apex_payload.img"]
            img, folder = os.path.join(tmp, "apex.img"), os.path.join(tmp, "apex")
            with z.open("apex_payload.img") as f, open(img, "wb") as o:
                shutil.copyfileobj(f, o)
            try:
                mount(img, folder)
                try:
                    for p, e in walk(folder, "", None).items():
                        names.append((p,) + tuple(e))
                finally:
                    run("umount", folder)
            except (subprocess.CalledProcessError, OSError):
                return digest
            finally:
                os.remove(img)
                if os.path.isdir(folder):
                    os.rmdir(folder)
    for n in sorted(names, key=str):
        h.update(repr(n).encode())
    return h.hexdigest()


def attr(path, name):
    try:
        return os.getxattr(path, name, follow_symlinks=False)
    except OSError:
        return b""


def walk(root, prefix, tmp):
    """{path: [type, mode, uid, gid, label, capabilities, value, fingerprint, size]}, type is D (folder), F (file) or L (link)"""
    files = {}
    for d, dirs, names in os.walk(root):
        for n in dirs + names:
            p = os.path.join(d, n)
            path = prefix + p[len(root):]
            if n == "lost+found" and stat.S_ISDIR(os.lstat(p).st_mode):
                continue
            s = os.lstat(p)
            kind, value, fp, size = "D", "", "", 0
            if stat.S_ISLNK(s.st_mode):
                kind, value = "L", os.readlink(p)
            elif stat.S_ISREG(s.st_mode):
                kind, value, size = "F", sha256(p), s.st_size
                # Files in an apex, content and APKs are enough
                fp = fingerprint(p, value, tmp) if tmp or not p.endswith(".apex") else value
            files[path] = [kind, "%04o" % (s.st_mode & 0o7777), str(s.st_uid), str(s.st_gid),
                           attr(p, "security.selinux").rstrip(b"\0").decode(), attr(p, "security.capability").hex(), value, fp, str(size)]
    return files


def load(path):
    info, files = {}, {}
    with gzip.open(path, "rt") as f:
        for line in f:
            line = line.rstrip("\n")
            if line.startswith("#"):
                k, v = line[1:].split("=", 1)
                info[k] = v
            else:
                c = line.split("\t")
                files[c[0]] = c[1:]
    return info, files


def q(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def edify(info, base, entries, sizes):
    """updater-script, to flash the update in TWRP"""
    def twrp(p):
        return p if p.startswith(tuple(m + "/" for m in PARTITIONS.values() if m)) else "/system_root" + p

    def meta(p, e):
        return 'set_metadata(%s, "uid", %s, "gid", %s, "mode", %s, "selabel", %s);' % (q(twrp(p)), e[2], e[3], e[1], q(e[4]))

    o = []
    models = [m for m in re.split("[;: ]", info.get("model", "")) if m]
    if models:
        o.append(" || ".join('getprop("ro.boot.em.model") == "%s"' % m for m in models) +
                 ' || abort("E3004: This package is for \\"%s\\" devices.");' % info["device"])
    o += ['ui_print("****************************************");',
          'ui_print("UN1CA %s for %s");' % (info["version"], info.get("name", info["device"])),
          'ui_print("Small update");',
          'ui_print("****************************************");']
    mounts = [("/system_root", "system")] + [(m, n) for n, m in PARTITIONS.items() if m and m in sizes]
    for m, n in mounts:
        o.append('ifelse(is_mounted("%s"), unmount("%s"));' % (m, m))
        o.append('mount("ext4", "EMMC", "%s%s", "%s");' % (BLOCK, n, m))
    o.append('file_getprop("/system_root/system/build.prop", "ro.unica.timestamp") == "%s" || '
             'abort("E3003: This update is only for UN1CA %s");' % (base["timestamp"], base["version"]))
    gone = [p for k, p, e in entries if k in "RL"]
    if gone:
        o.append('ui_print("Removing old files...");')
        o += ["delete_recursive(%s);" % q(twrp(p)) for p in gone]
    o += ['show_progress(0.800000, 20);', 'ui_print("Installing new files...");']
    for folder in sorted({s.split("/")[0] for k, _, _, s in ((k, p, e, source(p)) for k, p, e in entries) if k == "F"}):
        o.append('package_extract_dir("%s", "%s");' % (folder, {"system": "/system_root/system", "root": "/system_root"}.get(folder, "/" + folder)))
    for t, title in (("D", "# Folders"), ("F", "# Files")):
        o += ["", title] + [meta(p, e) for k, p, e in entries if k == t]
    o += ["", "# Links"] + ["symlink(%s, %s);" % (q(e[6]), q(twrp(p))) for k, p, e in entries if k == "L"]
    for k, p, e in entries:
        if k == "I":
            o += ['ui_print("Installing %s.img...");' % e[4], 'package_extract_file("%s.img", "%s%s");' % (e[4], BLOCK, p)]
    o.append('delete_recursive("/data/system/package_cache");')
    o += ['unmount("%s");' % m for m, _ in reversed(mounts)]
    o += ['set_progress(1.000000);', 'ui_print("Done");']
    return "\n".join(o) + "\n"


def source(path):
    """Where the file is in the zip: system, vendor, product, optics, prism... (root for the ones outside of /system)"""
    p = path.lstrip("/")
    return p if p.split("/")[0] in ("system", "vendor", "product", "odm", "optics", "prism") else "root/" + p


def compare(old, new):
    """[(type, path, entry)], sorted: folders first"""
    out = []
    for p, e in new.items():
        o = old.get(p)
        if o and o[:6] == e[:6] and (o[7] == e[7] if e[0] == "F" else o[6] == e[6]):
            continue
        if o and o[0] != e[0] and "D" in (o[0], e[0]):
            raise ValueError("%s was a folder" % p if o[0] == "D" else "%s is a folder now" % p)
        out.append((e[0], p, e))
    gone = sorted(p for p in old if p not in new and old[p][0] != "I")
    # Only the top folder
    for p in gone:
        if not any(p.startswith(g + "/") for g in gone):
            out.append(("R", p, old[p]))
    return sorted(out, key=lambda x: ("DFLRI".index(x[0]), x[1]))


def make(info, files, base, old, roots, binary, out):
    """Returns the result for result.json"""
    if base.get("source") != info.get("source") or base.get("target") != info.get("target"):
        return {"type": "full", "reason": "new firmware"}
    if info.get("dynamic") == "true":
        return {"type": "full", "reason": "dynamic partitions"}
    try:
        entries = compare(old, files)
    except ValueError as e:
        return {"type": "full", "reason": str(e)}
    if not entries:
        return {"type": "same"}
    # The version is there, it is always updated
    prop = "/system/build.prop"
    if prop not in [p for _, p, _ in entries]:
        entries = sorted(entries + [("F", prop, files[prop])], key=lambda x: ("DFLRI".index(x[0]), x[1]))
    for k, p, e in entries:
        if k == "F" and e[5]:
            return {"type": "full", "reason": "%s needs capabilities" % p}
        if "\t" in p or "\n" in p:
            return {"type": "full", "reason": "%s has a wrong name" % p}

    sizes = {}
    for k, p, e in entries:
        if k != "I":
            m = next((m for m in PARTITIONS.values() if m and p.startswith(m + "/")), "/")
            # Blocks of 4 KB
            sizes[m] = sizes.get(m, 0) + ((int(e[8]) + 4095) // 4096 * 4 if k == "F" else 4)
    if sum(sizes.values()) * 1024 > MAX_SIZE:
        return {"type": "full", "reason": "%d MB have changed" % (sum(sizes.values()) // 1024)}
    reboot = any(k == "I" or REBOOT.match(p) for k, p, _ in entries)

    lines = []
    for k, p, e in entries:
        if k == "I":
            lines.append("\t".join(("I", p, "-", "-", "-", "-", e[6], e[4] + ".img")))
        elif k == "R":
            lines.append("\t".join(("R", p, "-", "-", "-", "-", "-", "-")))
        else:
            lines.append("\t".join((k, p, e[1], e[2], e[3], e[4], e[6] or "-", source(p) if k == "F" else "-")))
    text = ["device=" + info["device"], "version=" + info["version"], "timestamp=" + info["timestamp"],
            "base=" + base["timestamp"], "base_version=" + base["version"], "reboot=%d" % reboot, "entries=%d" % len(lines)]
    text += ["size_%s=%d" % i for i in sorted(sizes.items())]

    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        def add(name, data, mode=0o644):
            i = zipfile.ZipInfo(name, (2009, 1, 1, 0, 0, 0))
            i.compress_type = zipfile.ZIP_DEFLATED
            i.external_attr = (stat.S_IFREG | mode) << 16
            if isinstance(data, bytes):
                z.writestr(i, data)
            else:
                with open(data["path"], "rb") as f, z.open(i, "w", force_zip64=True) as o:
                    shutil.copyfileobj(f, o, 1 << 20)
        z.write(binary, "META-INF/com/google/android/update-binary")
        add("META-INF/com/google/android/updater-script", edify(info, base, entries, sizes).encode())
        add("install.sh", {"path": os.path.join(HERE, "install.sh")}, 0o755)
        add("update.txt", ("\n".join(text) + "\n").encode())
        add("files.txt", ("\n".join(lines) + "\n").encode())
        for k, p, e in entries:
            if k == "F":
                m = next((m for m in PARTITIONS.values() if m and p.startswith(m + "/")), "")
                add(source(p), {"path": roots[m] + p[len(m):]})
            elif k == "I":
                add(e[4] + ".img", {"path": roots["images"] + "/" + e[4] + ".img"})
    return {"type": "small", "reboot": reboot, "files": [p for k, p, _ in entries]}


def main():
    target, binary, out = sys.argv[1:4]
    tmp = os.path.join(out, "tmp")
    os.makedirs(tmp)
    roots, files, mounted = {"images": tmp}, {}, []
    try:
        with zipfile.ZipFile(target) as z:
            names = z.namelist()
            build = dict(l.split("=", 1) for l in z.read("build_info.txt").decode().splitlines() if "=" in l)
            for n, m in PARTITIONS.items():
                if n + ".img" in names:
                    print("- Reading %s.img" % n, flush=True)
                    img, folder = os.path.join(tmp, n + ".img"), os.path.join(tmp, "mnt_" + n)
                    extract(z, n + ".img", img)
                    mount(img, folder)
                    mounted.append(folder)
                    roots[m] = folder
                    files.update(walk(folder, m, tmp))
            for n, p in IMAGES.items():
                if n + ".img" in names:
                    extract(z, n + ".img", os.path.join(tmp, n + ".img"))
                    h = sha256(os.path.join(tmp, n + ".img"))
                    files[p] = ["I", "", "", "", n, "", h, h, "0"]
        info = {"device": build["device"], "version": build["version"], "timestamp": build["timestamp"], "model": build.get("model", ""),
                "name": build.get("name", ""), "source": build.get("source_fingerprint", ""), "target": build.get("target_fingerprint", ""),
                "dynamic": build.get("use_dynamic_partitions", "")}
        with gzip.open(os.path.join(out, "files.txt.gz"), "wt") as f:
            for k, v in info.items():
                f.write("#%s=%s\n" % (k, v))
            for p in sorted(files):
                f.write("\t".join([p] + files[p]) + "\n")

        result = []
        for path in sys.argv[4:]:
            base, old = load(path)
            r = make(info, files, base, old, roots, binary, os.path.join(out, base["timestamp"] + ".zip"))
            r["incremental"] = int(base["timestamp"])
            print("- From %s: %s" % (base["version"], r["type"] + (" (%s)" % r["reason"] if "reason" in r else "")))
            for p in r.get("files", []):
                print("    " + p)
            r["files"] = len(r.get("files", []))
            result.append(r)
        with open(os.path.join(out, "result.json"), "w") as f:
            json.dump(result, f)
    finally:
        for m in reversed(mounted):
            subprocess.run(["umount", m])
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    main()
