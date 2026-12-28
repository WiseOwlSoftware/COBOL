#!/usr/bin/env python3
"""bundle.py — the manual of one version of the compiler as a zip file, which the site mounts (DESIGN-USER-DOCUMENTATION.md
section 3).

    python scripts/docs/bundle.py --out DIR

`docs-bundle-<version>.zip` holds the pages of docs/manual/ at their paths there, without the writers' brief, the four editions
of the standard as the appendices `standard/<edition>/` (scripts/docs/ref_standard.py), the conformance statement as `conformance/`
(scripts/docs/ref_statement.py), and `index.json`: the version, the commit and the commit's time. The same commit gives the same bytes. A page that differs from the commit, an e-mail address and a
path of somebody's machine are refused.

Exit status: 0 written, 1 refused, 2 a usage error.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "release")]
import ref_standard  # noqa: E402  (this directory's: the standard's pages)
import ref_statement  # noqa: E402  (this directory's: the conformance statement's pages)
import release_files  # noqa: E402  (scripts/release/: the version, the commit, the private-content check, the zip writer)
from release_files import REPO, ReleaseError  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

MANUAL = "docs/manual"
#: The writers' brief: it stands beside the pages it is about, and is no page of the manual.
BRIEF = "reference/CONTRIBUTING.md"
#: The standard's own addresses and example path, which its text prints and the appendices keep, and the manual's example paths.
PUBLIC = ("copyright@iso.ch", "copyright@iso.org", "D:\\LocaleLib", "C:\\apps", "D:\\data")
#: What the pages are made from: a change here would make the bundle another commit's.
SOURCES = (MANUAL, "docs/conformance", "docs/rearchitecture", "specs", "scripts", "tests/version-matrix", "Directory.Build.props")


def pages(repo: Path = REPO) -> dict[str, bytes]:
    """Every page of the manual, its path in the bundle to its content."""
    held = {p.removeprefix(MANUAL + "/"): (repo / p).read_bytes() for p in release_files.tracked(repo, MANUAL)}
    if BRIEF not in held or "index.md" not in held:
        raise ReleaseError(f"{MANUAL} holds no index.md or no {BRIEF}")
    del held[BRIEF]
    statement = ref_statement.load(repo)
    held = {path: statement.link_page(text.decode("utf-8"), ref_statement.url_of(path)).encode("utf-8") for path, text in held.items()}
    held |= {path: text.encode("utf-8") for path, text in statement.pages().items()}
    for edition in sorted(ref_standard.EDITIONS):
        held |= {path: text.encode("utf-8") for path, text in ref_standard.rendered(edition, repo).items()}
    return held


def write(out: Path) -> Path:
    commit = release_files.commit(REPO, SOURCES)
    version = release_files.product_version()
    held = pages()
    if found := release_files.private(held, PUBLIC):
        raise ReleaseError(f"the bundle would hold {len(found)} private text(s): {'; '.join(found[:5])}")
    held["index.json"] = (json.dumps({"version": version, "commit": commit.sha, "committed": commit.when.isoformat()}, indent=2) + "\n").encode()
    path = out / f"docs-bundle-{version}.zip"
    release_files.write_zip(path, held, commit.when)
    print(f"  {path} ({len(held):,} files, {path.stat().st_size / 1e6:.1f} MB)")
    return path


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", type=Path, required=True, metavar="DIR", help="where the bundle goes")
    a = ap.parse_args()
    try:
        write(a.out)
    except ReleaseError as e:
        print(f"=== DOCS BUNDLE: REFUSED: {e} ===")
        return 1
    print("=== DOCS BUNDLE: written ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
