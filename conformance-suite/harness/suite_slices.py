#!/usr/bin/env python3
"""The COBOL-85 suite's owed work, partitioned by clause family (kb/Work PB7023's attribution rule, PB7071).

    python conformance-suite/harness/suite_slices.py            the table of every slice
    python conformance-suite/harness/suite_slices.py PB7031     one slice's share, by section, point row and NIST program

The shares are the status line's own terms (suite_status.py) split among the eight content slices PB7028 to PB7035 and the
cross-family notes, so each column sums to the edition total:

    rows       a row belongs to the slice of its locator's module (VI splits at VI.6). A row whose only test is
               accepted-uncleared is PB7024's residue and is counted beside the slice, not in it.
    points     a point belongs to its FMT row's slice, or to PB7026 when the row is one coverage.py's catalog says no
               parse node carries.
    NIST       a unit with an unmet row that is not non-support belongs to PB7024 when every such row is accepted-uncleared,
               else to the slice holding most of its other unmet rows (a unit spanning modules closes only when every
               slice it touches lands). An unenumerated site belongs to the slice of its program's module (NC, OB, DB).
    awaiting   a unit whose only unmet rows are documented non-support is PB7027's; it is counted in the slice of its first row.

`partition` is the attribution on plain data (self-tested); `read` feeds it from the tools' own records;
every run holds the sums equal to the status line's terms and fails loudly (exit 2) when they differ.
"""
from __future__ import annotations

import collections
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parents[1] / "scripts" / "spec"))
sys.path.append(str(HERE.parents[1] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

#: slice note -> (family, the module keys it owns); a key is the row locator's module, VI split into VI-data and VI.6
SLICES: dict[str, tuple[str, tuple[str, ...]]] = {
    "PB7028": ("III and IV: the glossary's rules and the overall language concepts", ("III", "IV")),
    "PB7029": ("VI.2 to VI.5: the Nucleus's Identification, Environment and Data Division", ("VI-data",)),
    "PB7030": ("VI.6: the Nucleus's Procedure Division statements", ("VI.6",)),
    "PB7031": ("VII: Sequential I-O", ("VII",)),
    "PB7032": ("VIII and IX: Relative I-O and Indexed I-O", ("VIII", "IX")),
    "PB7033": ("X, XI and XII: Inter-Program Communication, Sort-Merge and Source Text Manipulation", ("X", "XI", "XII")),
    "PB7034": ("XIII: Report Writer", ("XIII",)),
    "PB7035": ("XIV, XV, XVI and the 1989 amendment: Communication, Debug, Segmentation and the intrinsic functions",
               ("XIV", "XV", "XVI", "A")),
}
RESIDUE, NO_FRAME = "PB7024", "PB7026"
RESIDUE_WITNESS = "accepted-uncleared"
NON_SUPPORT = "non-support"
#: an unenumerated NIST site belongs to the slice of its program's module, by the program name's prefix
PROGRAM_SLICE = {"DB": "PB7035", "NC": "PB7030", "OB": "PB7033"}
_OWNER = {key: note for note, (_, keys) in SLICES.items() for key in keys}


def locator(rule_id: str) -> str:
    """The clause part of a row id: `1985-GR-VII.4.4.4-9` is `VII.4.4.4`; a trailing `-<ordinal>` is dropped."""
    m = re.match(r"(?:1985|1989)-[A-Z]+-(.+?)(?:-[^-.]*)?$", rule_id)
    if not m:
        raise ValueError(f"{rule_id!r} is no 1985 or 1989 row id")
    return m.group(1)


def section(rule_id: str) -> str:
    return ".".join(locator(rule_id).split("-")[0].split(".")[:3])


def module_key(rule_id: str) -> str:
    parts = locator(rule_id).split(".")
    if parts[0] == "VI":
        return "VI.6" if len(parts) > 1 and parts[1].split("-")[0] == "6" else "VI-data"
    return parts[0].split("-")[0]


def slice_of(rule_id: str) -> str:
    key = module_key(rule_id)
    if key not in _OWNER:
        raise ValueError(f"{rule_id!r} is in module {key}, which no slice owns")
    return _OWNER[key]


@dataclass(frozen=True)
class Unit:
    """A NIST unit mapped to rows: `unmet` are its rows with no cleared test, as (row id, witness kind)."""
    program: str
    unmet: tuple[tuple[str, str], ...]


@dataclass
class Share:
    rows: collections.Counter = field(default_factory=collections.Counter)         # witness kind -> rows
    by_section: dict[str, int] = field(default_factory=lambda: collections.defaultdict(int))
    residue_rows: int = 0                                                         # PB7024's, in this slice's modules
    points: dict[str, int] = field(default_factory=dict)                          # FMT row -> points owed
    no_frame_points: int = 0                                                      # PB7026's, in this slice's modules
    nist: int = 0
    nist_programs: collections.Counter = field(default_factory=collections.Counter)
    unenumerated: list[str] = field(default_factory=list)
    awaiting: int = 0

    def row_total(self) -> int:
        return sum(self.rows.values())

    def point_total(self) -> int:
        return sum(self.points.values())

    def nist_total(self) -> int:
        return self.nist + len(self.unenumerated)


@dataclass
class Partition:
    slices: dict[str, Share]
    residue_rows: int
    residue_nist: int
    no_frame_points: int
    awaiting: int


def partition(*, rows: Iterable[tuple[str, str]], points: dict[str, int], no_frame: set[str],
              units: Iterable[Unit], unenumerated: Iterable[tuple[str, str]],
              awaiting_units: Iterable[Unit] = ()) -> Partition:
    """The PB7023 attribution. `rows` are (row id, witness kind) of every unmet observable row; `points` the points owed per
    FMT row id; `no_frame` the FMT row ids no parse node carries; `units` the NIST units with an unmet row that is not
    non-support; `unenumerated` (program, site) pairs; `awaiting_units` the units whose only unmet rows are non-support."""
    out = {note: Share() for note in SLICES}
    residue_rows = no_frame_points = residue_nist = awaiting = 0
    for rid, witness in rows:
        share = out[slice_of(rid)]
        if witness == RESIDUE_WITNESS:
            share.residue_rows += 1
            residue_rows += 1
        else:
            share.rows[witness] += 1
            share.by_section[section(rid)] += 1
    for rid, n in points.items():
        share = out[slice_of(rid)]
        if rid in no_frame:
            share.no_frame_points += n
            no_frame_points += n
        else:
            share.points[rid] = n
    for unit in units:
        mine = [rid for rid, witness in unit.unmet if witness not in (RESIDUE_WITNESS, NON_SUPPORT)]
        if not mine:
            residue_nist += 1
            continue
        owner = collections.Counter(slice_of(rid) for rid in mine).most_common(1)[0][0]
        out[owner].nist += 1
        out[owner].nist_programs[unit.program] += 1
    for program, site in unenumerated:
        out[PROGRAM_SLICE[program[:2]]].unenumerated.append(f"{program}:{site}")
    for unit in awaiting_units:
        out[slice_of(unit.unmet[0][0])].awaiting += 1
        awaiting += 1
    return Partition(out, residue_rows, residue_nist, no_frame_points, awaiting)


def read(edition: str = "85") -> Partition:
    """The partition of the repository's own measurements: obligations (rows), coverage and its catalog (points), the crosswalk (NIST)."""
    if edition != "85":
        raise ValueError(f"the slices partition the COBOL-85 suite; no slice table exists for {edition}")
    import coverage
    import crosswalk
    import obligations
    import points as points_catalog
    facts, _, _ = obligations.facts_of_repository(edition)
    witness = {f.rule_id: f.witness for f in facts}
    met = crosswalk.MET
    rows = [(f.rule_id, f.witness) for f in facts if f.witness not in met and f.witness not in obligations.UNOBSERVABLE]
    data = points_catalog.load()
    record = coverage.read_record(edition)
    credited = {p for t in {c.test_id for c in coverage.accepted(edition)} for p in record.get(t, ())}
    catalog = coverage.Catalog(data)
    owed: dict[str, int] = {}
    no_frame: set[str] = set()
    for row, formats in data["rows"].items():
        n = len({p["id"] for f in formats for p in f["points"]} - credited)
        if not n:
            continue
        rid = row if re.match(r"\d{4}-", row) else f"1985-FMT-{row}"
        owed[rid] = n
        if row in catalog.no_frame or rid in catalog.no_frame or locator(rid) in catalog.no_frame:
            no_frame.add(rid)
    units: list[Unit] = []
    awaiting: list[Unit] = []
    unenumerated: list[tuple[str, str]] = []
    cw = crosswalk.load_crosswalk(crosswalk.CROSSWALK, crosswalk.read_programs())
    for obj in cw.values():
        unenumerated += [(obj["program"], str(site["line"])) for site in obj.get("unenumerated", [])]
        for u in obj["units"]:
            if u["disposition"] != "rows":
                continue
            unmet = tuple((r, witness[r]) for r in u["rows"] if witness[r] not in met)
            if any(w != NON_SUPPORT for _, w in unmet):
                units.append(Unit(obj["program"], unmet))
            elif unmet:
                awaiting.append(Unit(obj["program"], unmet))
    return partition(rows=rows, points=owed, no_frame=no_frame, units=units, unenumerated=unenumerated, awaiting_units=awaiting)


def totals(p: Partition) -> dict[str, int]:
    """Each term's slices-plus-cross-family sum: equal to suite_status.py's term of the same name."""
    s = p.slices.values()
    return {"rows": sum(x.row_total() for x in s) + p.residue_rows,
            "points": sum(x.point_total() for x in s) + p.no_frame_points,
            "NIST": sum(x.nist_total() for x in s) + p.residue_nist,
            "awaiting": p.awaiting}


def mismatches(p: Partition, terms: dict) -> list[str]:
    """Each term of the status line the partition's sum does not equal: the attribution loses or repeats nothing."""
    got = totals(p)
    return [f"{name}: the slices sum to {got[name]}, the status line reads {terms[name]}" for name in got if got[name] != terms[name]]


def table(p: Partition) -> list[str]:
    lines = [f"{'slice':<8}{'rows':>6}{'points':>8}{'NIST':>7}{'awaiting':>10}  family"]
    for note, (family, _) in SLICES.items():
        x = p.slices[note]
        lines.append(f"{note:<8}{x.row_total():>6}{x.point_total():>8}{x.nist_total():>7}{x.awaiting:>10}  {family}")
    lines.append(f"{RESIDUE:<8}{p.residue_rows:>6}{'':>8}{p.residue_nist:>7}{'':>10}  the residue: rows whose only test is accepted-uncleared")
    lines.append(f"{NO_FRAME:<8}{'':>6}{p.no_frame_points:>8}{'':>7}{'':>10}  points of FMT rows no parse node carries")
    t = totals(p)
    lines.append(f"{'TOTAL':<8}{t['rows']:>6}{t['points']:>8}{t['NIST']:>7}{t['awaiting']:>10}  equal to the status line's terms")
    return lines


def detail(p: Partition, note: str) -> list[str]:
    family, _ = SLICES[note]
    x = p.slices[note]
    return [f"{note} {family}",
            f"  rows {x.row_total()} {dict(x.rows)} (+{x.residue_rows} residue rows of {RESIDUE})",
            f"  points {x.point_total()} (+{x.no_frame_points} of {NO_FRAME})",
            f"  NIST {x.nist} units in {len(x.nist_programs)} programs + {len(x.unenumerated)} unenumerated {x.unenumerated}",
            f"  awaiting {x.awaiting}",
            "  rows by section: " + ", ".join(f"{k} {v}" for k, v in sorted(x.by_section.items())),
            "  points by row: " + ", ".join(f"{k.split('-FMT-')[1]} {v}" for k, v in sorted(x.points.items(), key=lambda kv: -kv[1])),
            "  NIST programs: " + ", ".join(f"{k} {v}" for k, v in x.nist_programs.most_common(10))]


def main(argv: list[str]) -> int:
    import argparse
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("slice", nargs="?", choices=sorted(SLICES), help="one slice's note id; omitted, the table of all of them")
    ap.add_argument("--edition", default="85")
    args = ap.parse_args(argv)
    import suite_status
    try:
        p = read(args.edition)
        wrong = mismatches(p, suite_status.measure(args.edition)[0])
    except (suite_status.StatusError, RuntimeError, ValueError) as e:
        print(f"=== SLICES {args.edition}: ERROR — {e} ===")
        return 2
    if wrong:
        print(f"=== SLICES {args.edition}: ERROR — the partition disagrees with the status line ({'; '.join(wrong)}) ===")
        return 2
    print("\n".join(detail(p, args.slice) if args.slice else table(p)))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
