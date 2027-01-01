#!/usr/bin/env python3
"""lpunpack.py <super.img> <out folder> [partition...]: takes the partitions out of a (raw) super image."""
import os
import struct
import sys

SECTOR = 512


def main(path, out, wanted):
    with open(path, "rb") as f:
        f.seek(4096)
        magic, _, _, max_size, slots, _ = struct.unpack("<II32sIII", f.read(52))
        if magic != 0x616C4467:
            sys.exit("This is not a super image")
        # The geometry is there twice, then the metadata of every slot
        f.seek(4096 * 3)
        data = f.read(max_size)
        magic, _, _, header_size = struct.unpack_from("<IHHI", data)
        if magic != 0x414C5030:
            sys.exit("No partition table in the super image")
        tables = [struct.unpack_from("<III", data, 80 + 12 * i) for i in range(2)]

        def entries(table):
            offset, count, size = table
            return [data[header_size + offset + i * size:][:size] for i in range(count)]

        extents = [struct.unpack_from("<QIQI", e) for e in entries(tables[1])]
        done = 0
        for e in entries(tables[0]):
            name, _, first, count, _ = struct.unpack_from("<36sIIII", e)
            name = name.rstrip(b"\0").decode()
            base = name[:-2] if name.endswith(("_a", "_b")) else name
            if not count or (wanted and base not in wanted):
                continue
            print(f"{name}: {sum(x[0] for x in extents[first:first + count]) * SECTOR} bytes")
            with open(os.path.join(out, f"{base}.img"), "wb") as o:
                for sectors, kind, start, _ in extents[first:first + count]:
                    left = sectors * SECTOR
                    if kind != 0:
                        o.seek(left, os.SEEK_CUR)
                        o.truncate()
                        continue
                    f.seek(start * SECTOR)
                    while left:
                        block = f.read(min(left, 16 << 20))
                        if not block:
                            sys.exit(f"{name} is cut off")
                        o.write(block)
                        left -= len(block)
            done += 1
        if not done:
            sys.exit("None of the partitions were found")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3:])
