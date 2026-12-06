#!/usr/bin/env python3
"""The self-test of scripts/fuzz_pair.py, pair mode of scripts/differential_fuzz.py (kb/Work PB6847). No build, no compiler, no
model, no network.

  PAIR      `wiseowl:csharp,wiseowl:cecil` parses; one side, a foreign compiler, an unknown or a repeated back end is refused; the
            names agree with BackendNames (src/WiseOwl.Cobol.Compiler/Backend/CodeGenBackend.cs), the spellings of `--backend`.
  SIDES     each side's compile and flag commands carry its `--backend`, its run command does not, and the two sides do not share
            a work directory.
  VERDICT   the classes are differential_fuzz.classify's with A as the reference: agreement, B's refusal, B's crash (the one added
            class), a difference between the sides, and a difference A shows against ITSELF (UNDEFINED_RESULT, _never a lead).
  REPLAY    stored programs are deduplicated by content (a CRLF copy is the same program), a correction round's file is not a
            program, a work directory is not a program source, the clause and verdict come from the run's record, a sample is
            seeded; a replay runs end to end over stub observations, calls no model, judges each program once and resumes.
  GENERATION  Fuzz._one under the pair judge: both sides refuse, one correction naming A's error, then the pair judges the program.
  FAMILIES  a compiler without `--emit-tree` stops the run naming W1-2 (_never keeps every program); a dump with no family line
            stops it; the families of a dump are read; a refused program has none.
  REPORT    a B refusal whose error codes are all CIL is an admission gap, a warning's code is no refusal's; every other class
            in LEADS is a lead.
  FLAGS     pair mode refuses the Claude and files writers, --families and --limit without --replay, --replay with a model.
"""
import argparse
import contextlib
import io
import json
import re
import sys
import types
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

import differential_fuzz as df
from differential_fuzz import Observation

fp = selftest_cases.subject(__file__)   # scripts/fuzz_pair.py
PAIR = fp.PairMode("csharp", "cecil")
_Parser = argparse.ArgumentParser         # the flags under test are differential_fuzz.py's, rebuilt here: this file is no CLI


def _refuses(fn) -> str:
    """The text of the SystemExit fn raises, or "" when it returns."""
    err = io.StringIO()
    try:
        with contextlib.redirect_stderr(err):
            fn()
    except SystemExit as e:
        return str(e.code) + err.getvalue()
    return ""


def _ran(output: str = "X=007\n", rc: int = 0, **kw) -> Observation:
    return Observation(True, 0, "", [], ran=True, run_rc=rc, output=output, **kw)


def _never():
    raise AssertionError("A was run again")


def case_00_pair_parsing_and_the_back_end_names(expect):
    expect.equal("csharp,cecil parses", fp.parse_pair("wiseowl:csharp,wiseowl:cecil"), ("csharp", "cecil"))
    for bad in ("wiseowl:csharp", "wiseowl:csharp,wiseowl:cecil,wiseowl:srm", "gnucobol:x,wiseowl:cecil", "wiseowl:csharp,wiseowl:llvm",
                "wiseowl:cecil,wiseowl:cecil", "csharp,cecil"):
        try:
            fp.parse_pair(bad)
            expect(f"{bad!r} is refused", False)
        except ValueError:
            expect(f"{bad!r} is refused", True)
    named = re.findall(r'BackendId\.\w+ => "(\w+)"', fp.BACKEND_NAMES_SOURCE.read_text(encoding="utf-8"))
    expect.equal("BACKENDS are BackendNames' spellings (CodeGenBackend.cs)", sorted(fp.BACKENDS), sorted(named))


def case_01_each_side_adds_its_backend_to_the_adapters_commands(expect):
    root = scratch_dir("fuzz-pair-sides-")
    a = fp.side_run("csharp", root, root / "w" / "csharp", "cobol", False)
    b = fp.side_run("cecil", root, root / "w" / "cecil", "cobol", False)
    plain = df.load_compiler("wiseowl", root, root / "w" / "plain", {"cobol": "cobol"}, False)
    expect("compile and flag end with --backend NAME, run is the adapter's own",
           all(r.adapter.commands[op][-2:] == ("--backend", n) for r, n in ((a, "csharp"), (b, "cecil")) for op in ("compile", "flag"))
           and a.adapter.commands["run"] == plain.adapter.commands["run"] == b.adapter.commands["run"])
    expect("the adapter's own commands are not edited, and the sides have their own work directories",
           "--backend" not in plain.adapter.commands["compile"] and a.work != b.work)


def case_02_the_verdict_classes_with_a_as_the_reference(expect):
    expect.equal("equal outputs agree", PAIR.judge(_ran(), _ran(), _never), "AGREE")
    expect.equal("B refuses what A compiled: THEY_REJECT",
                 PAIR.judge(_ran(), Observation(False, 1, "x.cob: error CIL0001: no", ["CIL0001"]), _never), "THEY_REJECT")
    expect.equal("B crashes where A does not: THEY_CRASH",
                 PAIR.judge(_ran(), Observation(False, -1, "boom", [], crashed=True), _never), fp.THEY_CRASH)
    expect.equal("B's program crashes at run time where A's does not: THEY_CRASH",
                 PAIR.judge(_ran(), _ran("", 134, crashed=True), _never), fp.THEY_CRASH)
    expect.equal("both crash is A's WE_CRASH (the reference's own crash outranks)",
                 PAIR.judge(_ran("", 1, crashed=True), _ran("", 1, crashed=True), _never), "WE_CRASH")
    expect.equal("a difference that A reproduces is OUTPUT_DIFFERS",
                 PAIR.judge(_ran("1\n"), _ran("2\n"), lambda: _ran("1\n")), "OUTPUT_DIFFERS")
    expect.equal("a difference that A does not reproduce is UNDEFINED_RESULT, not a lead",
                 PAIR.judge(_ran("1\n"), _ran("2\n"), lambda: _ran("3\n")), "UNDEFINED_RESULT")
    expect.equal("B fails where A ends well is THEY_FAIL_RUN", PAIR.judge(_ran("1\n", 0), _ran("1\n", 2), _never), "THEY_FAIL_RUN")
    expect.equal("two different failures are EXIT_DIFFERS",
                 PAIR.judge(_ran("1\n", 1), _ran("1\n", 2), lambda: _ran("1\n", 1)), "EXIT_DIFFERS")
    expect.equal("both refuse is the model's BOTH_REJECT",
                 PAIR.judge(Observation(False, 1, "e", []), Observation(False, 1, "e", []), _never), "BOTH_REJECT")


def _corpus(base: Path) -> tuple[Path, Path]:
    r1, r2 = base / "run1", base / "run2"
    for p in (r1 / "programs", r2 / "programs", r1 / "work" / "x"):
        p.mkdir(parents=True)
    (r1 / "programs" / "fz00000.cob").write_bytes(b"A\nB\n")
    (r1 / "programs" / "fz00000.r0.cob").write_bytes(b"EARLIER\n")
    (r1 / "programs" / "fz00001.cob").write_bytes(b"C\n")
    (r1 / "work" / "x" / "fz00000.cob").write_bytes(b"STAGED COPY\n")
    (r2 / "programs" / "fz00007.cob").write_bytes(b"A\r\nB\r\n")       # fz00000 with CRLF line ends: the same program
    (r2 / "programs" / "fz00008.cob").write_bytes(b"D\n")
    (r2 / "programs" / "fz00009.cob").write_bytes(b"E\n")
    (r2 / "results.jsonl").write_text(json.dumps({"id": "fz00009", "source": "programs/fz00009.cob", "clause": "8.8",
                                                  "verdict": "BOTH_REJECT"}) + "\n", encoding="utf-8", newline="\n")
    (r1 / "results.jsonl").write_text(json.dumps({"id": "fz00000", "source": "programs/fz00000.cob", "clause": "14.9.25"}) + "\n",
                                      encoding="utf-8", newline="\n")
    return r1, r2


def case_03_stored_programs_are_distinct_by_content(expect):
    base = scratch_dir("fuzz-pair-stored-")
    r1, r2 = _corpus(base)
    found, dupes = fp.stored_programs([r1, r2])
    expect.equal("four distinct programs, one duplicate; the round file and the work copy are not programs",
                 ([p.path.name for p in found], dupes), (["fz00000.cob", "fz00001.cob", "fz00008.cob", "fz00009.cob"], 1))
    expect("a record's clause and verdict are kept, a program with no record has none",
           found[0].clause == "14.9.25" and found[1].clause == "" and found[3].recorded == "BOTH_REJECT" and found[3].clause == "8.8", found)
    many = [fp.Stored(f"{i:064x}", Path(f"p{i}.cob"), "", "") for i in range(50)]
    expect("a sample is seeded, bounded, and the whole corpus when the limit covers it",
           fp.sample(many, 10, 1) == fp.sample(many, 10, 1) and len(fp.sample(many, 10, 1)) == 10
           and fp.sample(many, 10, 1) != fp.sample(many, 10, 2) and fp.sample(many, 99, 1) is many and fp.sample(many, None, 1) is many)
    expect("a missing directory is refused", _refuses(lambda: fp.stored_programs([base / "absent"])) != "")


def case_04_a_replay_judges_each_program_once_and_resumes(expect):
    base = scratch_dir("fuzz-pair-replay-")
    r1, r2 = _corpus(base)
    cobol = base / "cobol.exe"
    cobol.write_text("", encoding="utf-8", newline="\n")
    seen: list[str] = []

    def fresh(run, entry, name):
        side = "A" if run.work.name == "csharp" else "B"
        seen.append(f"{side}:{name}")
        text = (run.root / entry["source"]).read_text(encoding="utf-8")
        if side == "B" and text.startswith("D"):
            return Observation(False, 1, "error: the selected back end does not compile this program:\n  x.cob(1,1): error CIL0001: "
                               "the cecil back end does not compile the MOVE statement: a receiving operand (WS-A) yet; use csharp", ["CIL0001"])
        return _ran("1\n" if side == "A" or not text.startswith("C") else "2\n")

    out = base / "out"
    args = argparse.Namespace(replay=[str(r1), str(r2)], families=None, limit=None, seed=1, cobol=str(cobol), keep=False, jobs=1)
    saved = df.observe_fresh
    try:
        df.observe_fresh = fresh
        with contextlib.redirect_stdout(io.StringIO()):
            rc = fp.replay(args, _Parser(), PAIR, out)
            first = len(seen)
            fp.replay(args, _Parser(), PAIR, out)
    finally:
        df.observe_fresh = saved
    rows = [json.loads(line) for line in (out / "results.jsonl").read_text(encoding="utf-8").splitlines()]
    by = {r["origin"].rsplit("/", 1)[-1]: r["verdict"] for r in rows}
    expect("each distinct program is judged once, by both sides, with the verdict classes; the recorded BOTH_REJECT is left out",
           rc == 0 and by == {"fz00000.cob": "AGREE", "fz00001.cob": "OUTPUT_DIFFERS", "fz00008.cob": "THEY_REJECT"} and len(rows) == 3, by)
    expect("a second run over the same --out judges nothing again", len(seen) == first and len(rows) == 3, (first, len(seen)))
    report = (out / "pair-report.md").read_text(encoding="utf-8")
    expect("the CIL refusal is an admission gap with its reason, the output difference the one disagreement",
           "admission gaps, not disagreements): 1" in report and "1 x the cecil back end does not compile the MOVE statement" in report
           and "Disagreements, each a lead: 1" in report and "OUTPUT_DIFFERS clause -" in report and "THEY_REJECT clause" not in report, report)


def case_05_generation_under_the_pair_judge(expect):
    one = scratch_dir("fuzz-pair-generation-")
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
        return _ran("1\n") if side == "a" else _ran("2\n")

    gate = df.PauseGate(one, sleep=lambda _s: None, say=lambda _m: None)
    s = types.SimpleNamespace(model="m", temperature=0.3, repairs=1, keep=True, writer="ollama", pair=PAIR)
    fake = types.SimpleNamespace(s=s, out=one, programs=one / "programs", we=types.SimpleNamespace(name="a", work=one / "wa"),
                                 they=types.SimpleNamespace(name="b", work=one / "wb"), pause=gate, model_options={},
                                 spent_out=lambda: False, system_prompts={"statement": "sys"})
    saved_writer, saved_fresh = df.writer_reply, df.observe_fresh
    try:
        df.writer_reply, df.observe_fresh = writer, fresh
        row = df.Fuzz._one(fake, 0, "fz00000", "14.9.25", "MOVE statement", "body", 0, {"id": "fz00000"})
    finally:
        df.writer_reply, df.observe_fresh = saved_writer, saved_fresh
    expect("both sides refuse: ONE correction naming A's error and no GnuCOBOL; then the pair judges the new program",
           row["verdict"] == "OUTPUT_DIFFERS" and row["repairs"] == 1 and row["pair"] == "csharp,cecil"
           and len(asked) == 2 and "a slip in a" in asked[1] and "GnuCOBOL" not in asked[1], (row.get("verdict"), asked[-1][:80]))
    expect.equal("B is observed first, A when B refused, and A once more for the stability check",
                 calls, ["b:PROCEDURE DIVISION. BAD", "a:PROCEDURE DIVISION. BAD", "b:PROCEDURE DIVISION. GOOD",
                         "a:PROCEDURE DIVISION. GOOD", "a:PROCEDURE DIVISION. GOOD"])


def _runner(text: str, rc: int = 0):
    return lambda *a, **k: types.SimpleNamespace(returncode=rc, stdout=text, stderr="")


def case_06_families_need_the_emit_tree(expect):
    gone = _refuses(lambda: fp.require_emit_tree("cobol", _runner("Unrecognized command or argument '--emit-tree'.", 1)))
    expect("a compiler without --emit-tree stops the run, naming W1-2", "W1-2" in gone and "nothing was run" in gone, gone)
    dump = "node Program\n  family: Move\n  family: Display\n"
    expect.equal("a dump with family lines is accepted", _refuses(lambda: fp.require_emit_tree("cobol", _runner(dump))), "")
    expect("a dump with no family line stops the run", "family: NAME" in _refuses(lambda: fp.require_emit_tree("cobol", _runner("node Program"))))
    expect("the families of a dump are read, a refused program has none",
           fp.tree_families("cobol", Path("x.cob"), _runner(dump)) == {"Move", "Display"}
           and fp.tree_families("cobol", Path("x.cob"), _runner(dump, 1)) == set())


def case_07_a_cil_refusal_is_a_gap_and_everything_else_a_lead(expect):
    gap = {"verdict": "THEY_REJECT", "they": {"error_codes": ["CIL0001"]}}
    front = {"verdict": "THEY_REJECT", "they": {"error_codes": ["CIL0001", "COBOL3146"]}}
    expect("a THEY_REJECT whose error codes are all CIL is a gap; one with a front-end code too, or with none, is a lead",
           fp.is_admission_gap(gap) and not fp.is_admission_gap(front) and not fp.is_admission_gap({"verdict": "THEY_REJECT", "they": {}}))
    diagnostics = ("a.cob(6,1): warning COBOL1662: ORDER TABLE\nerror: the selected back end does not compile this program:\n"
                   "  error CIL0001: the cecil back end does not compile the DISPLAY statement: an operand (WS-A) yet; compile with --backend csharp\n"
                   "  error CIL0001: the cecil back end does not compile the control-flow statements yet; compile with --backend csharp")
    annotated: dict = {"they": {}}
    PAIR.annotate(annotated, types.SimpleNamespace(crashed=False, diagnostics=diagnostics))
    expect("a warning's code is not a refusal's; the reasons lose the item names and the 'yet; ...' tail",
           annotated["they"]["error_codes"] == ["CIL0001"] and annotated["pair"] == "csharp,cecil"
           and annotated["they"]["refusals"] == ["the cecil back end does not compile the DISPLAY statement",
                                                 "the cecil back end does not compile the control-flow statements"], annotated)
    expect("THEY_CRASH is a lead class and AGREE is not", fp.THEY_CRASH in fp.LEADS and "AGREE" not in fp.LEADS)


def _parse(*argv: str):
    ap = _Parser()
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


def case_08_pair_mode_refuses_the_flags_it_cannot_honour(expect):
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
        ap, ns = _parse(*argv)
        expect(f"{name} is refused", _refuses(lambda: fp.main(ns, ap)) != "")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
