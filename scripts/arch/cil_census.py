#!/usr/bin/env python3
"""cil_census.py - the CIL census: the evidence a construct family is promoted by (kb/Work PB6861; the Cecil parity plan,
PB6838, section 4.1 W1-5 and section 4.5).

`WiseOwl.Cobol.ArchOracle cil-census` compiles every case of the oracle's population (the suites' own, ArchOracle.Population)
under each writer (csharp, cecil, srm) and writes one JSON line per case (tests/WiseOwl.Cobol.Tests.Conformance/Census/
CilCensus.cs). This script builds and runs it (`run`) and reads the lines (`report`). It runs nightly and at each promotion
and NEVER in the gate.

THE FILE's first line is the census's header, {"header": {"move_universe": [...]}}: every MoveClassifier cell the binder can
produce (MoveCoverage.Universe, derived from the classifier's arms and ISO Table 16's cells), so `report` lists the cells no case
reached. Every other line is one case.

THE RECORD, per case (a case that compiles several times has one entry per compile in each array):
  tree[]        the C# compile's lowered tree: `families_used`, `families` {name: {nodes, raw}}, `raw_nodes`, `raw_sites`
                {emitter: raw nodes it recorded}, `tree_check` (the checker's findings), `admitted_auto` and
                `admitted_explicit` (Admission.Decide, the one predicate), `declined` (why not, explicit policy), `moves`
                (MoveClassifier kind|sending Table 16 position|receiving position -> count, the plan's F5)
  writers{}[]   per writer (csharp, cecil, srm): `status` (the driver's outcome; `CheckOnly` for a verdict with no image, `NoImage` for
                a reported success that wrote none: neither is `Success`, which always has an image, kb/Work PB6953), `crash`, `tree_check`, `image`, `verify` {findings, tagged, first}
                (ILVerify), `surface`, `visible_points`, `hidden_points`, `run`
  compare[]     per compile, per IL writer: `d4` (outcome, diagnostics, stdout, stderr, exit code, files), `d5_surface`
                (types and members with their nullability decoded per member), `d5_visible_points`, each
                {status: equal|differs|not-run|not-compared, differences, excused}; or {status: refused, reason} when the writer
                declined a program csharp compiled; `twin` (cecil's decoded view against srm's, every sequence point with it: item 5's
                hidden-point equality is the two IL writers', kb/Work PB6877); `skeleton` {writer: {status,
                statements, hidden_reference, hidden_writer, differences, excused}}, PB6862's statement-skeleton differential.
                `excused` lists what PB6834 decision 11's rules excuse (a statement after an unconditional STOP RUN or GOBACK)
  nondeterministic  false, or the list of what moved when csharp was run against itself (section 4.5 item 8)
  error         present only when the census itself failed on the case

THE PROMOTION BAR (section 4.5), per family F. E_F is every compile whose tree has an F-origin node and is admitted under the
EXPLICIT policy. `report` evaluates items 2 to 6 and 8 over E_F: zero D4 differences, zero tree-check findings, zero IL-printer or
writer failures (a refusal or a crash of a program the policy admitted), a twin that decodes equal, ILVerify clean, D5 equal and
the skeleton equal; and lists every nondeterministic case with its moves. Item 7 (the fuzz pair) and item 9 (witnesses) are not
census columns; the MoveClassifier coverage, with the cells of the universe no case reached, is item 7's second half.
A pass is only what was COMPARED: a family with an empty E_F, or one with an admitted compile any column of the bar did not
compare (D4 `not-run`, a `not-compared` column, a writer or the twin missing), has NO EVIDENCE: it is not clean, and `report`
says what was not compared.

USAGE
  python scripts/arch/cil_census.py run [--no-build] [--jobs N] [--sample N] [--shard K/N] [--no-run] [--writers LIST] [--only IDFILE] [--out FILE]
  python scripts/arch/cil_census.py report FILE [--family NAME ...] [--json]
`report` exits 1 when a census record carries an error, or when any family has an admitted program that fails the bar (the
nightly's red); a census in which no program is admitted exits 0.
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from collections import Counter, defaultdict
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
sys.path.append(str(Path(__file__).resolve().parent))      # scripts/arch/, for capture_oracle
import capture_oracle  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

REPO = capture_oracle.REPO
RESULTS = REPO / "TestResults" / "cil-census"
IL_WRITERS = ("cecil", "srm")
#: The writer outcomes that are no Success (kb/Work PB6953; WriterImage.NoImageStatus): a Success is an image the bar can compare.
#: CHECK_ONLY is a verdict with no image (the continuity sweep's compiles); NO_IMAGE is a driver that reported success, named an
#: output and wrote none, which fails the bar for a program the explicit policy admitted.
CHECK_ONLY = "CheckOnly"
NO_IMAGE = "NoImage"

#: The bar's items, each a count of the admitted compiles that fail it, in the order the report prints them.
BLOCKING = ("d4", "tree_check", "failures", "twin", "verify", "d5", "skeleton")
#: The admitted compiles some column of the bar did not compare: no evidence, never a pass.
UNCOMPARED = "uncompared"
#: The comparison columns of one IL writer's entry that the bar reads, by the bar item each feeds.
#: Hidden sequence points are no column (kb/Work PB6877): they are equal between the two IL writers through the twin, and never
#: compared with the Roslyn image, whose hidden points are its own branch layout; the counts stay recorded.
COLUMNS = (("d4", "d4"), ("d5_surface", "d5"), ("d5_visible_points", "d5"))


def load(path: Path) -> list[dict]:
    """The census lines of `path`, one record per line (the header line among them)."""
    return [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]


def _compiles(record: dict):
    """The (index, tree, compare) of each compile of a case that lowered a tree."""
    trees = record.get("tree") or []
    compare = record.get("compare") or []
    for i, tree in enumerate(trees):
        if tree is not None and i < len(compare):
            yield i, tree, compare[i]


def _writer_failure(record: dict, i: int, entry: dict) -> list[str]:
    """What an IL writer did to a program the explicit policy admitted: refused it, or crashed on it."""
    failures = []
    for writer in IL_WRITERS:
        column = entry.get(writer)
        if column is None:
            continue
        if column.get("status") == "refused":
            failures.append(f"{writer} refused it ({column.get('reason')})")
        w = (record.get("writers", {}).get(writer) or [])
        if i < len(w) and w[i].get("crash"):
            failures.append(f"{writer} crashed: {w[i]['crash']}")
        if i < len(w) and w[i].get("status") == NO_IMAGE:
            failures.append(f"{writer} reported success and wrote no image")
    return failures


def _judge(found: dict[str, list[str]], item: str, what: str, column: dict | None) -> None:
    """One column of the bar: a difference fails `item`; anything but `equal` (not-run, not-compared, absent) compared nothing."""
    status = None if column is None else column.get("status")
    if status == "differs":
        found[item] += [f"{what}: {d}" for d in column.get("differences", [])] or [f"{what} differs"]
    elif status != "equal":
        found[UNCOMPARED].append(f"{what} {status or 'absent'}")


def evaluate_compile(record: dict, i: int, tree: dict, entry: dict) -> dict[str, list[str]]:
    """The failures of one admitted compile, by bar item, and what it did not compare (all lists empty: CLEAN)."""
    found: dict[str, list[str]] = {key: [] for key in (*BLOCKING, UNCOMPARED)}
    compared = []
    for writer in IL_WRITERS:
        column = entry.get(writer)
        if column is None:
            found[UNCOMPARED].append(f"{writer} not compiled by the census")
            continue
        if column.get("status") == "refused":
            continue   # a failure of the bar, read by _writer_failure below
        if "compiles" in column:   # the writer compiled the case a different number of times than the reference did
            found["failures"].append(f"{writer}: {column['compiles']}")
            continue
        compared.append(writer)
        for key, item in COLUMNS:
            _judge(found, item, f"{writer} {key}", column.get(key))
        _judge(found, "skeleton", f"{writer} skeleton", (entry.get("skeleton") or {}).get(writer))
        w = record.get("writers", {}).get(writer) or []
        if i >= len(w):
            found[UNCOMPARED].append(f"{writer} has no image record")
            continue
        if w[i]["verify"]["findings"]:
            found["verify"] += [f"{writer}: {d}" for d in w[i]["verify"]["first"]] or [f"{writer}: {w[i]['verify']['findings']} finding(s)"]
        found["tree_check"] += [f"{writer}: {d}" for d in w[i].get("tree_check", [])]
    found["tree_check"] += tree.get("tree_check", [])
    found["failures"] += _writer_failure(record, i, entry)
    if len(compared) == len(IL_WRITERS):
        _judge(found, "twin", "twin", entry.get("twin"))
    else:
        found[UNCOMPARED].append("twin not compared (both IL writers' images are needed)")
    return found


def evaluate(records: list[dict], only: list[str] | None = None) -> dict:
    """Aggregate the census: the per-family bar, the tree columns, the writers' outcomes and the MoveClassifier coverage."""
    families: dict[str, dict] = defaultdict(lambda: {"programs": 0, "nodes": 0, "raw": 0, "admitted": 0,
                                                       **{k: 0 for k in (*BLOCKING, UNCOMPARED)}, "detail": defaultdict(list)})
    outcomes: dict[str, Counter] = defaultdict(Counter)
    moves: Counter = Counter()
    sites: Counter = Counter()
    errors, nondeterministic = [], []
    compiles = admitted_auto = admitted_explicit = 0
    verify = Counter()
    universe: set[str] = set()
    for record in records:
        if "header" in record:
            universe.update(record["header"].get("move_universe", []))
            continue
        if "error" in record:
            errors.append((record["id"], record["error"]))
            continue
        if record.get("nondeterministic"):
            nondeterministic.append((record["id"], record["nondeterministic"]))
        for writer, images in (record.get("writers") or {}).items():
            for image in images:
                outcomes[writer][image["status"]] += 1
                verify[writer] += image["verify"]["findings"]
        for i, tree, entry in _compiles(record):
            compiles += 1
            admitted_auto += bool(tree["admitted_auto"])
            admitted_explicit += bool(tree["admitted_explicit"])
            moves.update(tree.get("moves", {}))
            sites.update(tree.get("raw_sites", {}))
            failed = evaluate_compile(record, i, tree, entry) if tree["admitted_explicit"] else None
            for family, count in tree["families"].items():
                row = families[family]
                row["programs"] += 1
                row["nodes"] += count["nodes"]
                row["raw"] += count["raw"]
                if failed is None:
                    continue
                row["admitted"] += 1
                for key, found in failed.items():
                    if found:
                        row[key] += 1
                        row["detail"][key] += [f"{record['id']}#{i}: {d}" for d in found[:2]]
    wanted = set(only) if only else None
    shown = {name: row for name, row in sorted(families.items()) if wanted is None or name in wanted}
    for name in (wanted or set()) - set(shown):
        shown[name] = {"programs": 0, "nodes": 0, "raw": 0, "admitted": 0, **{k: 0 for k in (*BLOCKING, UNCOMPARED)}, "detail": {}}
    return {"cases": sum("header" not in r for r in records), "compiles": compiles, "admitted_auto": admitted_auto, "admitted_explicit": admitted_explicit,
            "families": shown, "outcomes": {w: dict(c) for w, c in sorted(outcomes.items())}, "verify": dict(verify),
            "moves": dict(sorted(moves.items())), "move_universe": sorted(universe),
            "moves_unreached": sorted(universe - set(moves)), "moves_outside": sorted(set(moves) - universe) if universe else [],
            "raw_sites": dict(sorted(sites.items(), key=lambda kv: (-kv[1], kv[0]))),
            "errors": errors, "nondeterministic": nondeterministic}


def verdict(row: dict) -> str:
    """One family's verdict over its E_F: BLOCKED (what fails), NO EVIDENCE (E_F is empty, or some admitted compile was not
    compared on every column of the bar), or CLEAN (every column of every admitted compile was compared and holds)."""
    if row["admitted"] == 0:
        return "NO EVIDENCE (E_F is empty: no admitted program uses it)"
    blocked = [key for key in BLOCKING if row[key]]
    if blocked:
        return "BLOCKED: " + ", ".join(blocked)
    if row[UNCOMPARED]:
        return f"NO EVIDENCE ({row[UNCOMPARED]} of {row['admitted']} admitted compile(s) not compared on every column of the bar)"
    return "CLEAN"


def red(result: dict) -> bool:
    """The nightly's red: a census error, or an admitted program that fails the bar (no evidence is not red, and never CLEAN)."""
    return bool(result["errors"]) or any(any(row[key] for key in BLOCKING) for row in result["families"].values())


def render(result: dict) -> str:
    out = [f"cil census: {result['cases']} cases, {result['compiles']} lowered compiles; admitted auto {result['admitted_auto']}, "
           f"admitted explicit {result['admitted_explicit']}"]
    out.append("writers' outcomes: " + "; ".join(f"{w} " + ", ".join(f"{s} {n}" for s, n in sorted(c.items())) for w, c in result["outcomes"].items()))
    out.append("ILVerify findings (untagged): " + ", ".join(f"{w} {n}" for w, n in sorted(result["verify"].items())))
    out.append("")
    out.append(f"{'family':36} {'programs':>8} {'nodes':>8} {'raw':>8} {'E_F':>6}  verdict")
    for name, row in result["families"].items():
        out.append(f"{name:36} {row['programs']:>8} {row['nodes']:>8} {row['raw']:>8} {row['admitted']:>6}  {verdict(row)}")
        for key, lines in row["detail"].items():
            for line in lines[:3]:
                out.append(f"    {key}: {line}")
    if result["raw_sites"]:
        out.append("")
        out.append("raw-text nodes by emitter (the hatch's dynamic count):")
        out += [f"  {n:>8}  {site}" for site, n in list(result["raw_sites"].items())[:15]]
    if result["moves"] or result["move_universe"]:
        out.append("")
        out.append(f"MoveClassifier coverage (kind | sending | receiving Table 16 position: stores), {len(result['moves'])} of "
                   f"{len(result['move_universe'])} cells of the universe reached:")
        out += [f"  {cell:60} {n}" for cell, n in result["moves"].items()]
        if result["moves_unreached"]:
            out.append(f"  NOT REACHED ({len(result['moves_unreached'])}): " + ", ".join(result["moves_unreached"]))
        if result["moves_outside"]:
            out.append("  REACHED OUTSIDE THE UNIVERSE (MoveClassifier.CanClassify fell behind an arm): " + ", ".join(result["moves_outside"]))
    if result["nondeterministic"]:
        out.append("")
        out.append("NONDETERMINISTIC (csharp differs from itself; section 4.5 item 8):")
        out += [f"  {case}: {'; '.join(moved[:3]) if isinstance(moved, list) else moved}" for case, moved in result["nondeterministic"]]
    if result["errors"]:
        out.append("")
        out.append("CENSUS ERRORS:")
        out += [f"  {case}: {error}" for case, error in result["errors"][:20]]
    return "\n".join(out)


def run(args: argparse.Namespace) -> int:
    commit, dirty = capture_oracle.commit_state()
    label = commit[:12] + ("-dirty" if dirty else "")
    out = Path(args.out) if args.out else RESULTS / label / "census.jsonl"
    if not args.no_build:
        r = subprocess.run(["dotnet", "build", str(capture_oracle.HOST_PROJECT), "-c", "Debug", "-nologo", "-v", "quiet"], cwd=REPO)
        if r.returncode != 0:
            sys.exit(f"cil_census: building the oracle host failed (exit {r.returncode})")
    command = ["dotnet", str(capture_oracle.host_dll("Debug")), "cil-census", "--out", str(out)]
    if args.jobs:
        command += ["--jobs", str(args.jobs)]
    if args.sample:
        command += ["--sample", str(args.sample)]
    if args.shard:
        command += ["--shard", args.shard]
    if args.no_run:
        command.append("--no-run")
    if args.writers:
        command += ["--writers", args.writers]
    if args.only:
        command += ["--only", args.only]
    started = time.monotonic()
    code = subprocess.run(command, cwd=REPO, env=capture_oracle.oracle_environment()).returncode
    print(f"cil_census: {time.monotonic() - started:.0f} s, exit {code} -> {out}")
    if code not in (0, 4):
        sys.exit(f"cil_census: the census host failed (exit {code})")
    print(render(evaluate(load(out))))
    return 1 if red(evaluate(load(out))) or code != 0 else 0


def report(args: argparse.Namespace) -> int:
    result = evaluate(load(Path(args.file)), args.family)
    print(json.dumps(result, indent=2, default=list) if args.json else render(result))
    return 1 if red(result) else 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = parser.add_subparsers(dest="command", required=True)
    p = sub.add_parser("run", help="build and run the census host, then report")
    p.add_argument("--no-build", action="store_true")
    p.add_argument("--jobs", type=int)
    p.add_argument("--sample", type=int, help="every Nth case of the id order")
    p.add_argument("--shard", help="K/N: the cases whose position in the id order is K modulo N (the nightly's legs partition the population)")
    p.add_argument("--no-run", action="store_true", help="do not run the compiled programs (D4 reports not-run)")
    p.add_argument("--writers", help="comma list of csharp, cecil, srm (the first is the reference)")
    p.add_argument("--only", help="a file of case ids, one per line")
    p.add_argument("--out", help="the census file (default TestResults/cil-census/<commit>/census.jsonl)")
    p.set_defaults(func=run)
    p = sub.add_parser("report", help="read a census file")
    p.add_argument("file")
    p.add_argument("--family", action="append", help="show only this family (repeatable)")
    p.add_argument("--json", action="store_true")
    p.set_defaults(func=report)
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
