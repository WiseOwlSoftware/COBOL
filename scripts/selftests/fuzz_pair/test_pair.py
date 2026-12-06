#!/usr/bin/env python3
"""selftests/fuzz_pair/test_pair.py — the self-test of scripts/fuzz_pair.py, pair mode of scripts/differential_fuzz.py (kb/Work PB6847).

    python scripts/selftests/fuzz_pair/test_pair.py       # no build, no compiler, no model, no network

  PAIR      `wiseowl:csharp,wiseowl:cecil` parses; one side, a foreign compiler, an unknown or a repeated back end is refused; the
            names agree with BackendNames (src/WiseOwl.Cobol.Compiler/Backend/CodeGenBackend.cs), the spellings of `--backend`.
  SIDES     each side's compile and flag commands carry its `--backend`, its run command does not, and the two sides do not share
            a work directory.
  VERDICT   the classes are differential_fuzz.classify's with A as the reference: agreement, B's refusal, B's crash (the one added
            class), a difference between the sides, and a difference A shows against ITSELF (UNDEFINED_RESULT, never a lead).
  REPLAY    stored programs are deduplicated by content (a CRLF copy is the same program), a correction round's file is not a
            program, a work directory is not a program source, the clause comes from the run's record, a sample is seeded; a replay
            runs end to end over stub observations, calls no model, judges each program once and resumes without repeating one.
  FAMILIES  a compiler without `--emit-tree` stops the run naming W1-2 (never keeps every program); a dump with no family line
            stops it; the families of a dump are read; a refused program has none.
  REPORT    a B refusal that carries a CIL code is an admission gap, not a disagreement; every other class in LEADS is a lead.
  FLAGS     pair mode refuses the Claude and files writers, --families and --limit without --replay, --replay with a model.
"""
from __future__ import annotations

import argparse
import contextlib
import io
import json
import re
import sys
import tempfile
import types
from pathlib import Path

HERE = Path(__file__).resolve().parents[2]      # scripts/
sys.path.insert(0, str(HERE))
import differential_fuzz as df  # noqa: E402
import fuzz_pair as fp  # noqa: E402
from differential_fuzz import Observation  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

FAILS: list[str] = []


def expect(name: str, ok: bool, got: object = None) -> None:
    print(f"{'PASS' if ok else 'FAIL'}  {name}" + ("" if ok else f"  (got {got!r})"))
    if not ok:
        FAILS.append(name)


def refuses(fn) -> str:
    """The text of the SystemExit fn raises, or "" when it returns."""
    err = io.StringIO()
    try:
        with contextlib.redirect_stderr(err):
            fn()
    except SystemExit as e:
        return str(e.code) + err.getvalue()
    return ""


def ran(output: str = "X=007\n", rc: int = 0, **kw) -> Observation:
    return Observation(True, 0, "", [], ran=True, run_rc=rc, output=output, **kw)


def main() -> int:
    # ── PAIR
    expect("PAIR: csharp,cecil parses", fp.parse_pair("wiseowl:csharp,wiseowl:cecil") == ("csharp", "cecil"))
    for bad in ("wiseowl:csharp", "wiseowl:csharp,wiseowl:cecil,wiseowl:srm", "gnucobol:x,wiseowl:cecil", "wiseowl:csharp,wiseowl:llvm",
                "wiseowl:cecil,wiseowl:cecil", "csharp,cecil"):
        try:
            fp.parse_pair(bad)
            expect(f"PAIR: {bad!r} is refused", False)
        except ValueError:
            expect(f"PAIR: {bad!r} is refused", True)
    source = fp.BACKEND_NAMES_SOURCE.read_text(encoding="utf-8")
    named = re.findall(r'BackendId\.\w+ => "(\w+)"', source)
    expect("PAIR: BACKENDS are BackendNames' spellings (CodeGenBackend.cs)", sorted(named) == sorted(fp.BACKENDS), named)

    # ── SIDES
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        a, b = fp.side_run("csharp", root, root / "w" / "csharp", "cobol", False), fp.side_run("cecil", root, root / "w" / "cecil", "cobol", False)
        plain = df.load_compiler("wiseowl", root, root / "w" / "plain", {"cobol": "cobol"}, False)
        expect("SIDES: compile and flag end with --backend NAME, run is the adapter's own",
              all(r.adapter.commands[op][-2:] == ("--backend", n) for r, n in ((a, "csharp"), (b, "cecil")) for op in ("compile", "flag"))
              and a.adapter.commands["run"] == plain.adapter.commands["run"] == b.adapter.commands["run"],
              (a.adapter.commands["compile"], a.adapter.commands["run"]))
        expect("SIDES: the adapter's own commands are not edited, and the sides have their own work directories",
              "--backend" not in plain.adapter.commands["compile"] and a.work != b.work)

    # ── VERDICT
    pair = fp.PairMode("csharp", "cecil")
    never = lambda: (_ for _ in ()).throw(AssertionError("A was run again"))  # noqa: E731
    expect("VERDICT: equal outputs agree", pair.judge(ran(), ran(), never) == "AGREE")
    expect("VERDICT: B refuses what A compiled: THEY_REJECT",
           pair.judge(ran(), Observation(False, 1, "x.cob: error CIL0001: no", ["CIL0001"]), never) == "THEY_REJECT")
    expect("VERDICT: B crashes where A does not: THEY_CRASH",
           pair.judge(ran(), Observation(False, -1, "boom", [], crashed=True), never) == fp.THEY_CRASH)
    expect("VERDICT: B's program crashes at run time where A's does not: THEY_CRASH",
           pair.judge(ran(), ran("", 134, crashed=True), never) == fp.THEY_CRASH)
    expect("VERDICT: both crash is A's WE_CRASH (the reference's own crash outranks)",
           pair.judge(ran("", 1, crashed=True), ran("", 1, crashed=True), never) == "WE_CRASH")
    expect("VERDICT: a difference that A reproduces is OUTPUT_DIFFERS",
           pair.judge(ran("1\n"), ran("2\n"), lambda: ran("1\n")) == "OUTPUT_DIFFERS")
    expect("VERDICT: a difference that A does not reproduce is UNDEFINED_RESULT, not a lead",
           pair.judge(ran("1\n"), ran("2\n"), lambda: ran("3\n")) == "UNDEFINED_RESULT")
    expect("VERDICT: B fails where A ends well is THEY_FAIL_RUN; two different failures are EXIT_DIFFERS",
           pair.judge(ran("1\n", 0), ran("1\n", 2), never) == "THEY_FAIL_RUN"
           and pair.judge(ran("1\n", 1), ran("1\n", 2), lambda: ran("1\n", 1)) == "EXIT_DIFFERS")
    expect("VERDICT: both refuse is the model's BOTH_REJECT",
           pair.judge(Observation(False, 1, "e", []), Observation(False, 1, "e", []), never) == "BOTH_REJECT")

    # ── REPLAY: the programs
    with tempfile.TemporaryDirectory() as d:
        r1, r2 = Path(d) / "run1", Path(d) / "run2"
        for p in (r1 / "programs", r2 / "programs", r1 / "work" / "x"):
            p.mkdir(parents=True)
        (r1 / "programs" / "fz00000.cob").write_bytes(b"A\nB\n")
        (r1 / "programs" / "fz00000.r0.cob").write_bytes(b"EARLIER\n")
        (r1 / "programs" / "fz00001.cob").write_bytes(b"C\n")
        (r1 / "work" / "x" / "fz00000.cob").write_bytes(b"STAGED COPY\n")
        (r2 / "programs" / "fz00007.cob").write_bytes(b"A\r\nB\r\n")       # fz00000 with CRLF line ends: the same program
        (r2 / "programs" / "fz00008.cob").write_bytes(b"D\n")
        (r2 / "programs" / "fz00009.cob").write_bytes(b"E\n")
        (r2 / "results.jsonl").write_text(json.dumps({"id": "fz00009", "source": "programs/fz00009.cob", "clause": "8.8", "verdict": "BOTH_REJECT"}) + "\n",
                                          encoding="utf-8", newline="\n")
        (r1 / "results.jsonl").write_text(json.dumps({"id": "fz00000", "source": "programs/fz00000.cob", "clause": "14.9.25"}) + "\n", encoding="utf-8", newline="\n")
        found, dupes = fp.stored_programs([r1, r2])
        expect("REPLAY: four distinct programs, one duplicate; the round file and the work copy are not programs; a record's verdict is kept",
               [p.path.name for p in found] == ["fz00000.cob", "fz00001.cob", "fz00008.cob", "fz00009.cob"] and dupes == 1
               and found[3].recorded == "BOTH_REJECT" and found[3].clause == "8.8",
               ([p.path.name for p in found], dupes))
        expect("REPLAY: the clause comes from the run's record", found[0].clause == "14.9.25" and found[1].clause == "", found[0])
        many = [fp.Stored(f"{i:064x}", Path(f"p{i}.cob"), "", "") for i in range(50)]
        expect("REPLAY: a sample is seeded, bounded, and the whole corpus when the limit covers it",
               fp.sample(many, 10, 1) == fp.sample(many, 10, 1) and len(fp.sample(many, 10, 1)) == 10
               and fp.sample(many, 10, 1) != fp.sample(many, 10, 2) and fp.sample(many, 99, 1) is many and fp.sample(many, None, 1) is many)
        try:
            fp.stored_programs([Path(d) / "absent"])
            expect("REPLAY: a missing directory is refused", False)
        except SystemExit:
            expect("REPLAY: a missing directory is refused", True)

        # ── REPLAY: end to end over stub observations (no compiler, no model)
        cobol = Path(d) / "cobol.exe"
        cobol.write_text("", encoding="utf-8", newline="\n")
        seen: list[str] = []

        def fresh(run, entry, name):
            side = "A" if run.work.name == "csharp" else "B"
            seen.append(f"{side}:{name}")
            text = (run.root / entry["source"]).read_text(encoding="utf-8")
            if side == "B" and text.startswith("D"):
                return Observation(False, 1, "error: the selected back end does not compile this program:\n  x.cob(1,1): error CIL0001: "
                                   "the cecil back end does not compile the MOVE statement: a receiving operand (WS-A) yet; use csharp", ["CIL0001"])
            return ran("1\n" if side == "A" or not text.startswith("C") else "2\n")

        out = Path(d) / "out"
        args = argparse.Namespace(replay=[str(r1), str(r2)], families=None, limit=None, seed=1, cobol=str(cobol), keep=False, jobs=1)
        saved = df.observe_fresh
        try:
            df.observe_fresh = fresh
            with contextlib.redirect_stdout(io.StringIO()):
                rc = fp.replay(args, argparse.ArgumentParser(), pair, out)
                first = len(seen)
                fp.replay(args, argparse.ArgumentParser(), pair, out)
        finally:
            df.observe_fresh = saved
        rows = [json.loads(line) for line in (out / "results.jsonl").read_text(encoding="utf-8").splitlines()]
        by = {r["origin"].rsplit("/", 1)[-1]: r["verdict"] for r in rows}
        expect("REPLAY: each distinct program is judged once, by both sides, with the verdict classes, and the one recorded BOTH_REJECT is left out", rc == 0 and by == {
            "fz00000.cob": "AGREE", "fz00001.cob": "OUTPUT_DIFFERS", "fz00008.cob": "THEY_REJECT"} and len(rows) == 3, by)
        expect("REPLAY: a second run over the same --out judges nothing again", len(seen) == first and len(rows) == 3, (first, len(seen)))
        report = (out / "pair-report.md").read_text(encoding="utf-8")
        expect("REPORT: the CIL refusal is an admission gap, the output difference the one disagreement",
               "admission gaps, not disagreements): 1" in report and "1 x the cecil back end does not compile the MOVE statement" in report and "Disagreements, each a lead: 1" in report
               and "OUTPUT_DIFFERS clause -" in report and "THEY_REJECT clause" not in report, report)

    # ── GENERATION: Fuzz._one under the pair judge, over a stub writer and stub observations (no model, no compiler)
    with tempfile.TemporaryDirectory() as d:
        one = Path(d)
        (one / "programs").mkdir()
        asked: list[str] = []
        calls: list[str] = []
        replies = iter(["```cobol\nPROCEDURE DIVISION. BAD\n```", "```cobol\nPROCEDURE DIVISION. GOOD\n```"])

        def writer(_s, _opts, messages, _name=""):
            asked.append(messages[-1]["content"])
            return next(replies), 0.1, "stop", 0

        def fresh(run, entry, name):
            side = run.name
            text = (one / entry["source"]).read_text(encoding="utf-8")
            calls.append(f"{side}:{text.strip()}")
            if "BAD" in text:
                return Observation(False, 1, f"{name}.cob(2,1): error COBOL0001: a slip in {side}", ["COBOL0001"])
            return ran("1\n") if side == "a" else ran("2\n")

        gate = df.PauseGate(one, sleep=lambda _s: None, say=lambda _m: None)
        s = types.SimpleNamespace(model="m", temperature=0.3, repairs=1, keep=True, writer="ollama", pair=pair)
        fake = types.SimpleNamespace(s=s, out=one, programs=one / "programs", we=types.SimpleNamespace(name="a", work=one / "wa"),
                                     they=types.SimpleNamespace(name="b", work=one / "wb"), pause=gate, model_options={},
                                     spent_out=lambda: False, system_prompts={"statement": "sys"})
        saved_writer, saved_fresh = df.writer_reply, df.observe_fresh
        try:
            df.writer_reply, df.observe_fresh = writer, fresh
            row = df.Fuzz._one(fake, 0, "fz00000", "14.9.25", "MOVE statement", "body", 0, {"id": "fz00000"})  # type: ignore[arg-type]
        finally:
            df.writer_reply, df.observe_fresh = saved_writer, saved_fresh
        expect("GENERATION: both sides refuse, ONE correction naming A's error and no GnuCOBOL; then the pair judges the new program",
               row["verdict"] == "OUTPUT_DIFFERS" and row["repairs"] == 1 and row["pair"] == "csharp,cecil"
               and len(asked) == 2 and "a slip in a" in asked[1] and "GnuCOBOL" not in asked[1]
               and calls == ["b:PROCEDURE DIVISION. BAD", "a:PROCEDURE DIVISION. BAD", "b:PROCEDURE DIVISION. GOOD", "a:PROCEDURE DIVISION. GOOD", "a:PROCEDURE DIVISION. GOOD"], (row.get("verdict"), calls, asked[-1][:80]))

    # ── FAMILIES
    def runner(text: str, rc: int = 0):
        return lambda *a, **k: types.SimpleNamespace(returncode=rc, stdout=text, stderr="")
    gone = refuses(lambda: fp.require_emit_tree("cobol", runner("Unrecognized command or argument '--emit-tree'.", 1)))
    expect("FAMILIES: a compiler without --emit-tree stops the run, naming W1-2", "W1-2" in gone and "nothing was run" in gone, gone)
    dump = "node Program\n  family: Move\n  family: Display\n"
    expect("FAMILIES: a dump with family lines is accepted", refuses(lambda: fp.require_emit_tree("cobol", runner(dump))) == "")
    expect("FAMILIES: a dump with no family line stops the run", "family: NAME" in refuses(lambda: fp.require_emit_tree("cobol", runner("node Program"))))
    expect("FAMILIES: the families of a dump are read, a refused program has none",
           fp.tree_families("cobol", Path("x.cob"), runner(dump)) == {"Move", "Display"}
           and fp.tree_families("cobol", Path("x.cob"), runner(dump, 1)) == set())

    # ── REPORT
    gap = {"verdict": "THEY_REJECT", "they": {"error_codes": ["CIL0001"]}}
    front = {"verdict": "THEY_REJECT", "they": {"error_codes": ["CIL0001", "COBOL3146"]}}
    expect("REPORT: a THEY_REJECT whose codes are all CIL is a gap; one with a front-end code too, or with none, is a lead",
           fp.is_admission_gap(gap) and not fp.is_admission_gap(front) and not fp.is_admission_gap({"verdict": "THEY_REJECT", "they": {}}))
    both_sides = ("a.cob(6,1): warning COBOL1662: ORDER TABLE\nerror: the selected back end does not compile this program:\n"
                  "  error CIL0001: the cecil back end does not compile the DISPLAY statement: an operand (WS-A) yet; compile with --backend csharp\n"
                  "  error CIL0001: the cecil back end does not compile the control-flow statements yet; compile with --backend csharp")
    note = types.SimpleNamespace(crashed=False, diagnostics=both_sides)
    annotated: dict = {"they": {}}
    pair.annotate(annotated, note)  # type: ignore[arg-type]
    expect("REPORT: a warning's code is not a refusal's; the reasons lose the item names and the 'yet; ...' tail",
           annotated["they"]["error_codes"] == ["CIL0001"] and annotated["pair"] == "csharp,cecil"
           and annotated["they"]["refusals"] == ["the cecil back end does not compile the DISPLAY statement",
                                                 "the cecil back end does not compile the control-flow statements"], annotated)
    expect("REPORT: THEY_CRASH is a lead class and AGREE is not", fp.THEY_CRASH in fp.LEADS and "AGREE" not in fp.LEADS)

    # ── FLAGS
    def parse(*argv: str):
        ap = argparse.ArgumentParser()
        for flag, kw in (("--model", {}), ("--writer", {"default": "ollama"}), ("--count", {"type": int}), ("--hours", {"type": float}),
                         ("--bake-off", {}), ("--report", {}), ("--limit", {"type": int}), ("--families", {}), ("--pair", {}),
                         ("--jobs", {"type": int, "default": 2}), ("--clauses", {"default": "14.9"}), ("--temperature", {"type": float, "default": 0.3}),
                         ("--repairs", {"type": int, "default": 3}), ("--seed", {"type": int, "default": 1}), ("--cobol", {"default": sys.executable}),
                         ("--out", {})):
            ap.add_argument(flag, **kw)
        ap.add_argument("--replay", nargs="+")
        ap.add_argument("--in-order", action="store_true")
        ap.add_argument("--keep", action="store_true")
        return ap, ap.parse_args(list(argv))
    both = "wiseowl:csharp,wiseowl:cecil"
    for name, argv in (("--writer claude", ("--pair", both, "--writer", "claude", "--model", "m", "--count", "1")),
                       ("--writer files", ("--pair", both, "--writer", "files", "--model", "m", "--count", "1")),
                       ("--families without --replay", ("--pair", both, "--families", "Move", "--model", "m", "--count", "1")),
                       ("--limit without --replay", ("--pair", both, "--limit", "5", "--model", "m", "--count", "1")),
                       ("--replay with a model", ("--pair", both, "--replay", ".", "--model", "m")),
                       ("--replay without --pair", ("--replay", ".")),
                       ("a model without --count", ("--pair", both, "--model", "m")),
                       ("--pair without a model", ("--pair", both, "--count", "1")),
                       ("a bad pair", ("--pair", "wiseowl:csharp", "--model", "m", "--count", "1"))):
        ap, ns = parse(*argv)
        expect(f"FLAGS: {name} is refused", refuses(lambda: fp.main(ns, ap)) != "")
    print(f"=== test_fuzz_pair: {'GREEN' if not FAILS else 'RED'} ({len(FAILS)} failure(s)) ===")
    return 1 if FAILS else 0


if __name__ == "__main__":
    ensure_utf8()
    raise SystemExit(main())
