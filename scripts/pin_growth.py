#!/usr/bin/env python3
"""THE PIN GROWTH AUDIT (DESIGN-landing-pipeline.md section 5.4): "the file only shrinks" for every pin and baseline,
as a comparison with the base in place of a literal (a ceiling, a count) a merge can corrupt.

    python scripts/pin_growth.py [--base BASE] [--rev REV] [--root DIR]

WHAT IT READS. The files PINS declares (`tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json`, the one list: the
registry-shape rule, RegistryShapeDriftTests.EveryPinAndBaseline_HoldsEntriesOnly, reads the same file), each with the
kind of its entries (KINDS). A path ending in `/` is every `*.json` file under it. The pins of the declaration at
`--rev` and at the base are both read, so a change cannot take a file out of the audit in the change that grows it. A
file is read at the base only where the base declares it a pin of the kind it is judged as: a pin the change declares
held no entry of that kind there, so every entry it holds is the change's and carries its decision. A file the change
deletes is read at neither end: it holds no entry the change adds, whatever it held, so a pin whose entries move to
files of another shape is judged by the files that hold them at `--rev`.

THE RULE. Between the merge base of `--base` and `--rev` (the change's own commits, whatever the base gained since) every
pin file the change touches is read at both ends, as committed (never a working tree), and its entries are compared by
identity, as a multiset: an entry the change adds must carry its decision, in the entry (KINDS says where: a
classification's or a baseline entry's `reason`, a tolerated row's `plan`, a tolerated pair's `removedBy`, a recorded
verdict); an entry removed, kept or moved passes. So two branches that each add an entry with its reason merge into a
file that passes, where a ceiling both raised by one reads one short.

Exit 0 passes; exit 1 refuses, naming each added entry without its decision; any other exit is "could not run", never
a pass. The gate runs it base-scoped (`gate_audits.BASE_SCOPED`: `--base <the gate's base>`); without `--base`, the
base is origin/main.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import sys
from collections import Counter
from dataclasses import dataclass
from typing import Callable, Iterable, Iterator

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))   # scripts/: git_batch, settle, standard_streams
sys.path.append(str(pathlib.Path(__file__).resolve().parent / "semgrep"))   # scripts/semgrep: verify, appended
import git_batch  # noqa: E402  — THE batched object reads
import settle  # noqa: E402  — the citation baseline's entry identity (`settle.citation_entries`)
import verify as semgrep_verify  # noqa: E402  — the semgrep baseline's entry identity (`baseline_identities`)
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)

TOOL = "pin_growth.py"
REPO = pathlib.Path(__file__).resolve().parents[1]
#: THE DECLARATION of every pin and baseline, by path, with the kind of its entries.
PINS = "tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json"
BASE = "origin/main"


class NotRun(Exception):
    """The audit could not read what it judges: never a pass."""


@dataclass(frozen=True)
class Entry:
    """One entry of a pin: what identifies it, the value that records why it stands, and where that value is written."""
    identity: tuple
    decision: object
    field: str


def _rows(doc: object, key: str) -> list[dict]:
    rows = doc.get(key) if isinstance(doc, dict) else None
    if not isinstance(rows, list) or not all(isinstance(r, dict) for r in rows):
        raise ValueError(f"`{key}` is not a list of entries")
    return rows


def edges_entries(doc: object) -> Iterator[Entry]:
    """The architecture edges file: each tolerated row, decided by its `plan`, and each of its walked pairs, decided by
    the notes that remove it (`removedBy`)."""
    for row in _rows(doc, "tolerated"):
        yield Entry(("row", row["from"], row["to"]), row.get("plan"), "plan")
        for pair in row.get("pairs") or []:
            yield Entry(("pair", row["from"], row["to"], pair["from"], pair["to"]), pair.get("removedBy"), "removedBy")


def member_entries(doc: object) -> Iterator[Entry]:
    """The string-taking members classification (NameTableOwnershipDriftTests rule 3): each member, with its reason."""
    for m in _rows(doc, "members"):
        yield Entry(("member", m["member"]), m.get("reason"), "reason")


def site_entries(doc: object) -> Iterator[Entry]:
    """The name comparisons classification (NameTableOwnershipDriftTests rule 5): each site in its class, with its reason."""
    for s in _rows(doc, "sites"):
        yield Entry(("site", s["site"], s["class"]), s.get("reason"), "reason")


def citation_entries(doc: object) -> Iterator[Entry]:
    """A citation baseline file (one per source): each entry by the audit's own key (`settle.citation_entries`), with
    the reason it stands."""
    if not isinstance(doc, list) or not all(isinstance(e, dict) for e in doc):
        raise ValueError("not a list of entries")
    for e, identity in zip(doc, settle.citation_entries(doc)):
        yield Entry(("citation", *identity), e.get("reason"), "reason")


def verdict_entries(doc: object) -> Iterator[Entry]:
    """A file of a recorded suite baseline (`run.py --record-baseline`, `baselines/<compiler>/<edition>/<test id>.json`):
    its one test's verdict at that edition, which is its decision. The file's path is the entry's identity (each pin file is
    compared with itself at the base)."""
    if not isinstance(doc, dict) or set(doc) != {"verdict"}:
        raise ValueError('not one baseline entry, {"verdict": <verdict>}')
    yield Entry(("verdict",), doc["verdict"], "verdict")


def finding_entries(doc: object) -> Iterator[Entry]:
    """The semgrep baseline (scripts/semgrep/verify.py): each finding that stands, by verify.py's own identity of it
    (`baseline_identities`), with the reason it stands."""
    for row, identity in zip(semgrep_verify.baseline_rows(doc), semgrep_verify.baseline_identities(doc)):
        yield Entry(("finding", *identity), row.get("reason"), "reason")


#: THE KINDS OF ENTRIES a pin may declare (PINS' values), each a function of the parsed file to its entries.
KINDS: dict[str, Callable[[object], Iterable[Entry]]] = {
    "edges": edges_entries, "members": member_entries, "sites": site_entries, "citations": citation_entries,
    "verdicts": verdict_entries, "findings": finding_entries,
}
#: The kinds whose pins are classifications: each entry is a judgement a person wrote, so no settler may write one
#: (settle.table_findings).
CLASSIFICATIONS = ("members", "sites")


def decided(value: object) -> bool:
    """An entry's decision is written: a non-blank text, or a non-empty list of non-blank texts."""
    if isinstance(value, str):
        return bool(value.strip())
    return isinstance(value, list) and bool(value) and all(isinstance(v, str) and v.strip() for v in value)


def undecided(kind: Callable[[object], Iterable[Entry]], before: object | None, after: object | None) -> list[Entry]:
    """The entries of `after` whose identity it holds more often than `before` does and that carry no decision (None:
    the file is absent at that end)."""
    held = Counter(e.identity for e in kind(before)) if before is not None else Counter()
    entries = list(kind(after)) if after is not None else []
    grown = {i for i, n in Counter(e.identity for e in entries).items() if n > held[i]}
    return [e for e in entries if e.identity in grown and not decided(e.decision)]


def added(kind: Callable[[object], Iterable[Entry]], before: object | None, after: object | None) -> int:
    """How many entries `after` holds beyond `before`, by identity."""
    held = Counter(e.identity for e in kind(before)) if before is not None else Counter()
    return sum((Counter(e.identity for e in kind(after)) - held).values()) if after is not None else 0


def _ran(r) -> str:
    """A git read's output; NotRun, with git's own words, when git refused it."""
    if r.returncode != 0:
        raise NotRun(f"{' '.join(r.args)}: {r.stderr.strip() or f'exit {r.returncode}'}")
    return r.stdout


def _read(root: pathlib.Path, rev: str, paths: list[str]) -> dict[str, object]:
    """{path: its parsed JSON} at `rev`, for each of `paths` the commit holds."""
    ids = git_batch.path_ids(root, rev, paths)
    if ids is None:
        raise NotRun(f"{rev} names no commit")
    text = dict(git_batch.blobs(root, ids.values()))
    out: dict[str, object] = {}
    for path, oid in ids.items():
        try:
            out[path] = json.loads(text[oid].decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError) as e:
            raise NotRun(f"{path} at {rev} is not JSON: {e}") from e
    return out


def declared(root: pathlib.Path, rev: str) -> dict[str, str]:
    """{pin path: its kind} declared by PINS at `rev` ({} where PINS is absent)."""
    doc = _read(root, rev, [PINS]).get(PINS)
    if doc is None:
        return {}
    table = doc.get("pins") if isinstance(doc, dict) else None
    if not isinstance(table, dict) or not all(isinstance(v, str) for v in table.values()):
        raise NotRun(f"{PINS} at {rev} holds no map of pin paths to kinds (`pins`)")
    unknown = sorted({k for k in table.values() if k not in KINDS})
    if unknown:
        raise NotRun(f"{PINS} at {rev} names kinds {unknown}, which this audit cannot read (KINDS: {sorted(KINDS)})")
    return dict(table)


def kind_of(path: str, pins: dict[str, str]) -> str | None:
    """The kind of the pin `path` is (a declared file, or a `*.json` file under a declared directory), or None."""
    if path in pins:
        return pins[path]
    return next((k for p, k in pins.items() if p.endswith("/") and path.startswith(p) and path.endswith(".json")), None)


def check(root: pathlib.Path, rev: str, base: str, say: Callable[[str], None] = print) -> int:
    since = _ran(git.run("merge-base", base, rev, cwd=root, check=False)).strip()
    at_base = declared(root, since)
    pins = {**at_base, **declared(root, rev)}   # both ends, the head's kind where both declare one
    if not pins:
        raise NotRun(f"no pin is declared: {PINS} is absent at every revision read")
    changed = [p for p in _ran(git.run("diff", "--name-only", "-z", "--no-renames", since, rev, "--", *pins, cwd=root,
                                       check=False)).split("\0")
               if p and kind_of(p, pins) is not None]
    after = _read(root, rev, changed)
    # A file is read at the base only where the change keeps it and the base declares it a pin of the kind it is judged
    # as. A file the change deletes adds no entry, whatever it held and in whatever shape; a pin the change declares (or
    # gives another kind) held no entry of that kind there, so each entry it holds is the change's.
    before = {p: doc for p, doc in _read(root, since, [p for p in changed if p in after]).items()
              if kind_of(p, at_base) == kind_of(p, pins)}
    refused: list[str] = []
    grew = 0
    for path in changed:
        kind = KINDS[kind_of(path, pins)]
        try:
            grew += added(kind, before.get(path), after.get(path))
            refused += [f"{path}: an entry the change adds carries no decision (its {e.field}): "
                        f"{' '.join(str(x) for x in e.identity)}" for e in undecided(kind, before.get(path), after.get(path))]
        except (ValueError, TypeError, KeyError, AttributeError) as e:
            raise NotRun(f"{path} is not a {kind_of(path, pins)} pin: {type(e).__name__}: {e}") from e
    scope = f"{len(changed)} pin file(s) the change touches since {since[:12]}"
    if not refused:
        say(f"=== PIN GROWTH: GREEN — {grew} entr(ies) added in {scope}, each with its decision ===")
        return 0
    say(f"⛔ {TOOL}: {len(refused)} entr(ies) added without the decision that lets a pin grow (DESIGN-landing-pipeline.md "
        "section 5.4): write why each stands, in the entry, or remove it")
    for line in refused:
        say(f"    {line}")
    say(f"=== PIN GROWTH: RED — {len(refused)} undecided entr(ies) in {scope} ===")
    return 1


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Refuse an entry a change adds to a pin or baseline without its decision "
                                             "(DESIGN-landing-pipeline.md section 5.4).")
    ap.add_argument("--rev", default="HEAD", help="the head judged")
    ap.add_argument("--base", default=BASE, help="what the change is measured from (its merge base with --rev)")
    ap.add_argument("--root", type=pathlib.Path, default=REPO)
    a = ap.parse_args(argv)
    try:
        return check(a.root, a.rev, a.base)
    except (NotRun, git.GitError) as e:
        print(f"⛔ {TOOL}: NOT RUN: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
