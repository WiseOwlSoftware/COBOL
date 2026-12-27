#!/usr/bin/env python3
"""attach.py — adds the docs bundle and the conformance suite archives to a GitHub release (DESIGN-USER-DOCUMENTATION.md section 6).

    python scripts/release/attach.py --tag v1.2.3 --commit SHA FILE...

It adds each file the release does not hold, and replaces none: a file of the same name and the same bytes is there already (a second
attempt, or a release whose files were attached to its draft), and one of other bytes is another commit's, which refuses the whole
step before anything is added. So does a tag that does not name SHA. GitHub adds nothing to an immutable release, so there every
file has to be on the draft.

Exit status: 0 every file is on the release, 1 refused, 2 a usage error.
"""
from __future__ import annotations

import argparse
import hashlib
import os
import subprocess
import sys
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent), str(HERE)]
from may_publish import gh  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402


def plan(files: list[Path], commit: str, tag: dict[str, Any], release: dict[str, Any]) -> tuple[list[Path], list[str]]:
    """The files to add to the release, and why none may be: GitHub's answers about the tag's commit and the release decide."""
    if tag.get("sha") != commit:
        return [], [f"the tag names the commit {tag.get('sha')}, and the files are of {commit}"]
    if "assets" not in release:
        return [], ["GitHub gave no release of this tag"]
    held = {a["name"]: a.get("digest") for a in release["assets"]}
    missing = [f for f in files if f.name not in held]
    why = [f"the release holds another {f.name}" for f in files
           if f.name in held and held[f.name] != f"sha256:{hashlib.sha256(f.read_bytes()).hexdigest()}"]
    if missing and release.get("immutable"):
        why.append(f"the release is immutable and lacks {', '.join(f.name for f in missing)}")
    return ([], why) if why else (missing, [])


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tag", required=True)
    ap.add_argument("--commit", required=True, metavar="SHA", help="the commit the files were made from")
    ap.add_argument("--repository", default=os.environ.get("GITHUB_REPOSITORY", "WiseOwlSoftware/COBOL"), metavar="OWNER/NAME")
    ap.add_argument("files", nargs="+", type=Path, metavar="FILE")
    a = ap.parse_args()
    if absent := [f for f in a.files if not f.is_file()]:
        ap.error(f"{absent[0]} is no file")
    adds, why = plan(a.files, a.commit, gh(a.repository, f"commits/tags/{a.tag}"), gh(a.repository, f"releases/tags/{a.tag}"))
    for reason in why:
        print(f"  {reason}")
    if why:
        print(f"=== ATTACH {a.tag}: REFUSED ===")
        return 1
    if adds and subprocess.run(["gh", "release", "upload", a.tag, "--repo", a.repository, *map(str, adds)]).returncode != 0:
        print(f"=== ATTACH {a.tag}: gh release upload failed ===")
        return 1
    print(f"=== ATTACH {a.tag}: {len(adds)} added, {len(a.files) - len(adds)} there already ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
