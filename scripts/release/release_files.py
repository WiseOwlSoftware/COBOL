#!/usr/bin/env python3
"""release_files.py — what the files of a release share (DESIGN-USER-DOCUMENTATION.md section 6): the product version, the commit they are
made from, the check that they hold nothing private, and the one writer of their zip files.

scripts/docs/bundle.py and conformance-suite/harness/archive.py make their files with it. A file is made of a commit and says which, so
each refuses a checkout whose sources are not the commit's.

    python scripts/release/release_files.py      (prints the product version)
"""
from __future__ import annotations

import re
import subprocess
import sys
import zipfile
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Iterable, Mapping

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402
_VERSION = re.compile(r"<VersionPrefix>(?P<prefix>\d+\.\d+\.\d+)</VersionPrefix>\s*(?:<VersionSuffix>(?P<suffix>[0-9A-Za-z.-]*)</VersionSuffix>)?")
#: What no file of a release holds: an e-mail address, and a path of somebody's machine. A drive letter counts only where no letter
#: stands before it, as in `https://`, and with a name of two characters or more after it, which a regular expression's `A:\d` lacks.
_EMAIL = re.compile(rb"[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}")
_PATH = re.compile(rb"(?<![A-Za-z0-9])[A-Za-z]:(?:\\{1,2}|/)[A-Za-z0-9_.-]{2,}"
                   rb"|(?<![A-Za-z0-9_./-])/(?:home/|mnt/[a-z]/|Users/|root/)[A-Za-z0-9_.-]{2,}")


class ReleaseError(Exception):
    """Why a file of a release cannot be made."""


@dataclass(frozen=True)
class Commit:
    sha: str
    when: datetime


def _git(repo: Path, *args: str) -> str:
    done = subprocess.run(["git", "-C", str(repo), *args], capture_output=True, text=True, encoding="utf-8")
    if done.returncode != 0:
        raise ReleaseError(f"git {' '.join(args)} exited {done.returncode}: {done.stderr.strip()}")
    return done.stdout


def product_version(repo: Path = REPO) -> str:
    """The version of the packages (`1.0.0-preview.1`), read where it is written: Directory.Build.props."""
    found = list(_VERSION.finditer((repo / "Directory.Build.props").read_text(encoding="utf-8")))
    if len(found) != 1:
        raise ReleaseError(f"Directory.Build.props states {len(found)} versions, not one")
    return found[0]["prefix"] + (f"-{found[0]['suffix']}" if found[0]["suffix"] else "")


def commit(repo: Path, sources: Iterable[str]) -> Commit:
    """The commit `repo` stands at. Refused when a file under `sources` differs from the commit's or is not tracked."""
    changed = _git(repo, "status", "--porcelain", "--", *sources).splitlines()
    if changed:
        raise ReleaseError(f"{len(changed)} file(s) differ from the commit, so the release would not be the commit's: {', '.join(c[3:] for c in changed[:5])}")
    sha, when = _git(repo, "show", "-s", "--format=%H %ct", "HEAD").split()
    return Commit(sha, datetime.fromtimestamp(int(when), timezone.utc))


def tracked(repo: Path, folder: str) -> set[str]:
    """The files of the commit under `folder`, by their paths from the root. A submodule's content is no file of the commit."""
    entries = _git(repo, "ls-files", "--stage", "-z", "--", folder).split("\0")
    return {path for mode, path in ((e.split(" ", 1)[0], e.split("\t", 1)[1]) for e in entries if e) if mode.startswith("100")}


def private(files: Mapping[str, bytes], allowed: Iterable[str] = ()) -> list[str]:
    """What `files` (path to content) hold that a published file must not: each e-mail address and each path of a machine, but the
    `allowed` texts."""
    fine = {a.encode("utf-8") for a in allowed}
    return [f"{name}:{content.count(b'\n', 0, m.start()) + 1}: {m[0].decode('utf-8', 'replace')}"
            for name, content in sorted(files.items()) for pattern in (_EMAIL, _PATH) for m in pattern.finditer(content) if m[0] not in fine]


def write_zip(path: Path, files: Mapping[str, bytes], when: datetime) -> None:
    """Writes `files` to the zip file `path` in the order of their names, each with the time `when`: the same files at the same commit
    are the same bytes."""
    path.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for name in sorted(files):
            info = zipfile.ZipInfo(name, when.timetuple()[:6])
            info.compress_type = zipfile.ZIP_DEFLATED
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            z.writestr(info, files[name])


if __name__ == "__main__":
    ensure_utf8()
    print(product_version())
