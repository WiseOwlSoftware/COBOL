#!/usr/bin/env python3
"""id_ratchet.py — the count of kb/Work ids cited in scripts/orchestrator only goes down (DESIGN-orchestrator-loop.md §18).

    python scripts/orchestrator/id_ratchet.py            # the count, the ratchet and the verdict (exit 1 above it)
    python scripts/orchestrator/id_ratchet.py --lower    # write the current count as the ratchet (refused when higher)

The count is the number of DISTINCT `PB<digits>` ids named anywhere under scripts/orchestrator (any file, any comment),
the ratchet file itself excepted. Each id in a comment is a rule restated where it is applied; the loop's rules live in
the design document, so a change states a rule once and cites no note. The ratchet is `id_ratchet.json`, `{"max": N}`.
"""
from __future__ import annotations

# The ratchet reads every file under scripts/orchestrator as text.
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.append(str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402

RATCHET = HERE / "id_ratchet.json"
ID = re.compile(r"\bPB\d+\b")
SKIPPED_DIRS = {"__pycache__"}


def cited_ids(root: pathlib.Path = HERE, ratchet: pathlib.Path = RATCHET) -> set[str]:
    """The distinct ids cited in the text files under `root`; a file that is not UTF-8 text is not counted."""
    ids: set[str] = set()
    for f in sorted(root.rglob("*")):
        if not f.is_file() or f == ratchet or SKIPPED_DIRS & set(f.relative_to(root).parts):
            continue
        try:
            ids.update(ID.findall(f.read_text(encoding="utf-8")))
        except UnicodeDecodeError:
            continue
    return ids


def read_max(path: pathlib.Path = RATCHET) -> int:
    return int(json.loads(path.read_text(encoding="utf-8"))["max"])


def main(argv: list[str]) -> int:
    count, top = len(cited_ids()), read_max()
    if "--lower" in argv:
        if count > top:
            print(f"⛔ {count} ids are cited, above the ratchet {top}: remove citations; the ratchet never rises")
            return 1
        RATCHET.write_text(json.dumps({"max": count}) + "\n", encoding="utf-8", newline="\n")
        print(f"ratchet {top} -> {count}")
        return 0
    print(f"{count} distinct kb/Work ids cited in scripts/orchestrator; ratchet {top}")
    return 1 if count > top else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
