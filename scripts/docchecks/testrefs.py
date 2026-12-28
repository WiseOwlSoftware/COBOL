"""docchecks/testrefs.py — every reference to a conformance-suite case names one that exists.

A case is named `conformance:cases/<clause folder>/<id>` (`wiseowl/cases/...` for Wise Owl's own), its folder alone, or a
family `<folder or *>/<id glob>`. The short form `<edition>/<name>` (and `negative/<name>`) names the folders of
`tests/conformance/`, which do not exist, so it is refused whatever it names.

Read as history, and left alone: `docs/history/`, the evidence batches of `docs/rearchitecture/evidence/`, the lineage
read records, and a `retired-witness:` mark, which names a witness a row no longer has.
"""
from __future__ import annotations

import fnmatch
import re
from pathlib import Path

from . import common
from .common import Check

SUITE = "conformance-suite/"
ROOTS = ("docs", "src", "tests", "scripts")
HISTORY = ("docs/history/", "docs/rearchitecture/evidence/", "tests/version-matrix/lineage-reads")
#: This module plants references that name nothing, for its self-test.
FIXTURES = "scripts/docchecks/testrefs.py"
RETIRED = "retired-witness: "

_EDITION = r"(?:85|2002|2014|2023|negative)"
#: An edition folder (or a brace set of them) and a name, not preceded by another path segment.
SHORT = re.compile(
    r"(?P<pre>conformance:\s*|tests/conformance/|(?<![\w\-./}{]))"
    r"(?P<ed>\{" + _EDITION + r"(?:,\s*" + _EDITION + r")*\}|" + _EDITION + r")/"
    r"(?P<name>[A-Za-z][\w\-]*(?:\{[\w,\-]*\}[\w\-]*)*\*?)")
FULL = re.compile(r"conformance:((?:wiseowl/)?cases/[^\s`\"<>;,()\[\]|]+)")
#: The current-form references are read in prose and C#; a script's are its self-test fixtures, and a JSON record's test-refs
#: are resolved by the inventory's own reader while its notes may argue about a witness that is gone.
FULL_ROOTS = ("docs/", "src/", "tests/")
FULL_KINDS = (".md", ".cs")
#: A listing that finds fewer cases than this is a broken listing.
MIN_CASES = 5000


def findings(files: dict[str, str], cases: list[str], minimum: int = MIN_CASES) -> list[str]:
    """`files`: {tracked path: text}; `cases`: the case files under conformance-suite/."""
    paths = {p.removeprefix(SUITE).removesuffix(".cob") for p in cases}
    ids = {p.rpartition("/")[2]: p for p in paths}
    folders = {p.rpartition("/")[0] for p in paths}
    out = [] if len(paths) >= minimum else [f"only {len(paths)} case file(s) found: the listing is broken"]
    for path, text in sorted(files.items()):
        if path.startswith(HISTORY) or path == FIXTURES:
            continue
        for m in SHORT.finditer(text):
            name = m.group("name")
            goldenlike = name in ids or re.match(r"pb\d", name) or ("_" in name and m.group("ed") != "negative")
            if goldenlike and not text[:m.start()].endswith(RETIRED):
                now = f"conformance:{ids[name]}" if name in ids else "conformance:cases/<folder>/<id>"
                out.append(f"{path}: `{m.group(0)}` names a folder of tests/conformance/, which is gone: write {now}")
        if path.startswith(FULL_ROOTS) and path.endswith(FULL_KINDS):
            for m in FULL.finditer(text):
                ref = m.group(1).rstrip(".:'").removesuffix("'s")
                folder, _, name = ref.rpartition("/")
                if "*" in name:
                    found = any(fnmatch.fnmatchcase(i, name) and (folder.endswith("*") or p.rpartition("/")[0] == folder)
                                for i, p in ids.items())
                else:
                    found = ref in paths or ref in folders
                if not found:
                    now = f" (the case is conformance:{ids[name]})" if name in ids else ""
                    out.append(f"{path}: `conformance:{ref}` names no conformance-suite case{now}")
    return out


def _run(root: Path) -> list[str]:
    files = {}
    for p in common.tracked(root, *ROOTS):
        try:
            files[p] = common.text(root, p)
        except UnicodeDecodeError:
            continue
    cases = common.tracked(root, f"{SUITE}cases/*.cob", f"{SUITE}wiseowl/cases/*.cob")
    return findings(files, cases)


CHECKS = (Check("TEST REFERENCES name conformance-suite cases that exist", _run),)


def self_test() -> list[str]:
    cases = ["conformance-suite/cases/1.1-A/pb1_x", "conformance-suite/cases/1.1-A/pb1-refused"]
    cases = [f"{c}.cob" for c in cases]

    def n(text: str, path: str = "docs/a.md") -> int:
        return len(findings({path: text}, cases, minimum=1))

    return common.self_test_arms([
        ("the full form, a folder and a family resolve",
         n("conformance:cases/1.1-A/pb1_x. conformance:cases/1.1-A, conformance:cases/*/pb1-* conformance:cases/1.1-A/pb1_x's"), 0),
        ("a full form naming no case is a finding", n("conformance:cases/1.1-A/pb2_x"), 1),
        ("a case under another folder is a finding", n("conformance:cases/2.2-B/pb1_x"), 1),
        ("a family matching nothing is a finding", n("conformance:cases/1.1-A/pb9-*"), 1),
        ("the short form is refused though the case exists", n("golden `2002/pb1_x`"), 1),
        ("so are a brace set, a negative and the old long form",
         n("`{85,2002}/pb1_x` negative/pb1-refused tests/conformance/2023/pb1_x.cob"), 3),
        ("a short form naming no case is a finding", n("2014/pb99 and 85/gone_golden"), 2),
        ("a path, a ratio and a folder of another tree are no reference",
         n("runs/2002/pb1_x/log.txt, suite/2023/pb1_x, 85/2002, 2014/ranges.json, 2023/manifest"), 0),
        ("a retired-witness mark is history", n("retired-witness: conformance:85/pb1_old (moved)"), 0),
        ("a history folder is left alone", n("2002/pb1_x", "docs/history/a.md"), 0),
        ("a script's fixture reference is not resolved", n("conformance:cases/X/a", "scripts/a.py"), 0),
        ("a broken listing is a finding", len(findings({}, cases)), 1),
    ])
