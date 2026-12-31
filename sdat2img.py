#!/usr/bin/env python3
"""sdat2img.py <transfer.list> <new.dat> <out.img>"""
import sys


def ranges(text):
    n = [int(i) for i in text.split(",")]
    return list(zip(n[1::2], n[2::2]))


with open(sys.argv[1]) as f:
    lines = f.read().split("\n")
with open(sys.argv[2], "rb") as dat, open(sys.argv[3], "wb") as out:
    end = 0
    for line in lines:
        part = line.split(" ")
        if part[0] not in ("new", "zero", "erase"):
            continue
        for a, b in ranges(part[1]):
            end = max(end, b)
            if part[0] != "new":
                continue
            out.seek(a * 4096)
            left = (b - a) * 4096
            while left:
                data = dat.read(min(left, 1 << 22))
                if not data:
                    raise SystemExit("new.dat is too short")
                out.write(data)
                left -= len(data)
    out.truncate(end * 4096)
