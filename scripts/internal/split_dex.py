#!/usr/bin/env python3
# Usage: split_dex.py <decoded apk/jar>
# A dex file cannot use more than 65536 methods or fields. Moves classes out of
# the folders which are over that limit to the last one, or to a new one.
import os
import re
import sys

LIMIT = 65536
TYPE = r"\[*(?:L[^\s;]+;|[VZBSCIJFD])"
METHOD = re.compile(r"((?:" + TYPE + r")->[\w$<>\-]+\([^)\s]*\)" + TYPE + r")")
FIELD = re.compile(r"(\[*L[^\s;]+;->[\w$\-]+:" + TYPE + r")")


def refs(path):
    with open(path, errors="replace") as f:
        text = f.read()
    name = re.search(r"(?m)^\.class .*?(L\S+;)$", text)[1]
    methods = set(METHOD.findall(text))
    methods.update(f"{name}->{m}" for m in re.findall(r"(?m)^\.method .*?(\S+\(.*)$", text))
    fields = set(FIELD.findall(text))
    fields.update(f"{name}->{m}" for m in re.findall(r"(?m)^\.field (?:[\w\-]+ )*?([\w$\-]+:\S+)", text))
    return methods, fields


def load(folder):
    out = {}
    for root, _, files in os.walk(folder):
        for name in files:
            if name.endswith(".smali"):
                path = os.path.join(root, name)
                out[os.path.relpath(path, folder)] = refs(path)
    return out


def used(classes, kind):
    count = {}
    for item in classes.values():
        for ref in item[kind]:
            count[ref] = count.get(ref, 0) + 1
    return count


root = sys.argv[1]
number = lambda d: int(d[len("smali_classes"):] or 1) if d != "smali" else 1
folders = sorted((d for d in os.listdir(root) if re.fullmatch(r"smali(_classes\d+)?", d)), key=number)
data = {d: load(os.path.join(root, d)) for d in folders}

for folder in list(folders):
    for kind in (0, 1):
        count = used(data[folder], kind)
        extra = len(count) - LIMIT + 64
        if extra <= 64:
            continue
        # Classes with the most methods that nothing else in this folder uses
        own = {c: sum(count[r] == 1 for r in v[kind]) for c, v in data[folder].items()}
        moved = []
        for name in sorted(own, key=lambda c: (-own[c], c)):
            if extra <= 0:
                break
            moved.append(name)
            extra -= own[name]
        target = folders[-1]
        if target != folder:
            merged = {**data[target], **{c: data[folder][c] for c in moved}}
        if target == folder or max(len(used(merged, 0)), len(used(merged, 1))) > LIMIT - 64:
            target = f"smali_classes{number(folders[-1]) + 1}"
            folders.append(target)
            data[target] = {}
        for name in moved:
            new = os.path.join(root, target, name)
            os.makedirs(os.path.dirname(new), exist_ok=True)
            os.replace(os.path.join(root, folder, name), new)
            data[target][name] = data[folder].pop(name)
        print(f"Moved {len(moved)} classes from {folder} to {target}: {', '.join(moved[:5])}")
