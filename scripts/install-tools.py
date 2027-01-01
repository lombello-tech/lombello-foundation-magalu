#!/usr/bin/env python3
"""Download the tools of config/tool-versions.json into .tools/bin (Linux x86-64).

Each download must match its SHA-256, and only the named binary leaves the archive.
"""

import argparse
import hashlib
import io
import json
import sys
import tarfile
import urllib.request
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def extract(name, archive):
    """Return the content of the file called name, wherever it is in the archive."""
    if archive[:2] == b"PK":
        with zipfile.ZipFile(io.BytesIO(archive)) as z:
            found = [i for i in z.namelist() if Path(i).name == name]
            if len(found) == 1:
                return z.read(found[0])
    else:
        with tarfile.open(fileobj=io.BytesIO(archive), mode="r:gz") as t:
            found = [m for m in t.getmembers() if m.isfile() and Path(m.name).name == name]
            if len(found) == 1:
                return t.extractfile(found[0]).read()
    raise ValueError(f"{name}: expected one binary in the archive, found {len(found)}")


def verify(name, archive, sha256):
    actual = hashlib.sha256(archive).hexdigest()
    if actual != sha256:
        raise ValueError(f"{name}: SHA-256 is {actual}, expected {sha256}")


def install(name, tool, dest):
    stamp = dest / f".{name}.sha256"
    target = dest / name
    if target.exists() and stamp.exists() and stamp.read_text() == tool["sha256"]:
        return f"{name} {tool['version']} already installed"
    with urllib.request.urlopen(tool["url"].format(version=tool["version"]), timeout=60) as response:
        archive = response.read()
    verify(name, archive, tool["sha256"])
    partial = dest / f".{name}.partial"
    partial.write_bytes(extract(name, archive))
    partial.chmod(0o755)
    partial.replace(target)
    stamp.write_text(tool["sha256"])
    return f"{name} {tool['version']} installed"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dest", type=Path, default=ROOT / ".tools" / "bin")
    dest = parser.parse_args().dest
    dest.mkdir(parents=True, exist_ok=True)
    tools = json.loads((ROOT / "config" / "tool-versions.json").read_text())
    with ThreadPoolExecutor(max_workers=len(tools)) as pool:
        for message in pool.map(lambda item: install(*item, dest), tools.items()):
            print(message)


if __name__ == "__main__":
    sys.exit(main())
