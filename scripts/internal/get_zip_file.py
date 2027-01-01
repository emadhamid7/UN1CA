#!/usr/bin/env python3
# Takes single files out of a zip on a server, without downloading all of it
# get_zip_file.py <url> <file in the zip> <output> <sha1>
import hashlib
import io
import os
import sys
import time
import urllib.request
import zipfile


class Remote(io.RawIOBase):
    def __init__(self, url):
        self.url, self.pos = url, 0
        with self.get(url, {}, "HEAD") as r:
            self.size = int(r.headers["Content-Length"])

    @staticmethod
    def get(url, headers, method="GET"):
        for i in range(5):
            try:
                return urllib.request.urlopen(urllib.request.Request(url, headers=headers, method=method), timeout=60)
            except OSError:
                if i == 4:
                    raise
                time.sleep(5 * (i + 1))

    def seekable(self):
        return True

    def readable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, offset, whence=0):
        self.pos = offset + (0, self.pos, self.size)[whence]
        return self.pos

    def readinto(self, b):
        if self.pos >= self.size:
            return 0
        end = min(self.pos + len(b), self.size) - 1
        with self.get(self.url, {"Range": f"bytes={self.pos}-{end}"}) as r:
            if r.status != 206:
                raise OSError("The server does not support ranges")
            data = r.read()
        b[:len(data)] = data
        self.pos += len(data)
        return len(data)


url, name, out, sha1 = sys.argv[1:5]
with zipfile.ZipFile(io.BufferedReader(Remote(url), 1 << 20)) as z:
    data = z.read(name)
if hashlib.sha1(data).hexdigest() != sha1:
    raise SystemExit(f"{name} is not the expected file")
os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
with open(out, "wb") as f:
    f.write(data)
