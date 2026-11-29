#!/usr/bin/env python3
"""Check that relative Markdown links and heading anchors resolve."""

import os
import re
import sys
from urllib.parse import unquote

SKIP_DIRS = {".git", "node_modules"}
LINK = re.compile(r"\[[^\]]*\]\(<?([^)\s>]+)>?(?:\s+\"[^\"]*\")?\)")
SCHEME = re.compile(r"^[A-Za-z][A-Za-z0-9+.-]*:")
HEADING = re.compile(r"^ {0,3}#{1,6}\s+(.*?)\s*$")
LINE_ANCHOR = re.compile(r"^L\d+(-L\d+)?$")


def slug(text):
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"\s+#+$", "", text).lower()
    text = re.sub(r"[^\w\- ]", "", text)
    return text.replace(" ", "-")


def visible_lines(path):
    fenced = False
    with open(path, encoding="utf-8") as stream:
        for number, line in enumerate(stream, 1):
            if line.lstrip().startswith(("```", "~~~")):
                fenced = not fenced
                continue
            if not fenced:
                yield number, line.rstrip("\n")


def anchors(path):
    seen = {}
    found = set()
    for _, line in visible_lines(path):
        match = HEADING.match(line)
        if not match:
            continue
        base = slug(match.group(1))
        count = seen.get(base, 0)
        seen[base] = count + 1
        found.add(base if count == 0 else f"{base}-{count}")
    return found


def markdown_files(root):
    for folder, names, files in os.walk(root):
        names[:] = [name for name in names if name not in SKIP_DIRS]
        for name in files:
            if name.endswith(".md"):
                yield os.path.join(folder, name)


def check(root):
    root = os.path.realpath(root)
    cache = {}
    errors = []
    for path in markdown_files(root):
        real = os.path.realpath(path)
        base = os.path.dirname(real)
        name = os.path.relpath(path, root)
        for number, line in visible_lines(real):
            line = re.sub(r"`[^`]*`", "", line)
            for target in LINK.findall(line):
                if SCHEME.match(target) or target.startswith("//"):
                    continue
                file_part, _, fragment = target.partition("#")
                file_part = unquote(file_part)
                if not file_part:
                    resolved = real
                elif file_part.startswith("/"):
                    resolved = os.path.join(root, file_part.lstrip("/"))
                else:
                    resolved = os.path.join(base, file_part)
                resolved = os.path.realpath(resolved)
                where = f"{name}:{number}: {target}"
                if not os.path.exists(resolved):
                    errors.append(f"{where}: target does not exist")
                    continue
                if not fragment or LINE_ANCHOR.match(fragment):
                    continue
                if not (os.path.isfile(resolved) and resolved.endswith(".md")):
                    continue
                if resolved not in cache:
                    cache[resolved] = anchors(resolved)
                if unquote(fragment).lower() not in cache[resolved]:
                    errors.append(f"{where}: heading anchor not found")
    return errors


def main():
    here = os.path.dirname(os.path.realpath(__file__))
    root = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(here)
    errors = check(root)
    for error in errors:
        print(error)
    print(f"Markdown link check: {len(errors)} broken")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
