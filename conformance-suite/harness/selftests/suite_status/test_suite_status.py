#!/usr/bin/env python3
"""The suite status line on planted terms (DESIGN-conformance-suite.md section 8 Stage 0, kb/Work PB6047): each of the
seven terms planted red on its own, the term whose tool does not exist, a tool that cannot answer, and a text-layer result
(kb/Work PB6791) that is missing or STALE against its inputs."""
import importlib
import json
import sys
import types

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/suite_status.py
import text_layer_diff  # noqa: E402  (on sys.path through the subject: scripts/spec)
ZERO = {"non-support": 0, "suite": 0, "determination": 0, "derivation": 0, "accepted-uncleared": 0, "wiseowl-tree-only": 0, "refusal-only": 0,
        "other-edition-only": 0, "header-omits": 0, "shared-test": 0, "no-test": 0, "rows": 0, "observable": 0, "unmet": 0}


class World:
    """A planted tree: the measurement of tests a and b (b failing with `cause`), a transcription's text-layer result
    measured from its planted inputs (`left` rows of an open class, `not_located` Amendment entries), and stub tools on
    sys.path."""

    def __init__(self, cause="non-portable-test", left=0, not_located=0):
        self.root = scratch_dir("status-")
        (self.root / "harness").mkdir()
        measured = self.root / "measurements" / T.SECOND_COMPILER
        (measured / "85").mkdir(parents=True)
        for rel, entry in (("record.json", {"version": "cobc 1", "complete": []}), ("85/a.json", {"verdict": "PASS"}),
                           ("85/b.json", {"verdict": "FAIL", "bucket": "output: x", "cause": cause})):
            (measured / rel).write_text(json.dumps(entry) + "\n", encoding="utf-8", newline="\n")
        self.run = types.SimpleNamespace(
            edition=1985, converted=False, markdown=self.root / "SPEC.md", ledger=self.root / "LEDGER.json",
            verdicts=self.root / "VERDICTS.json", result=self.root / "TEXT-LAYER-DIFF.json", rerun="re-measure it")
        self.run.markdown.write_text("## Page 1\n\nThe text.\n", encoding="utf-8", newline="\n")
        self.run.ledger.write_text("{}\n", encoding="utf-8", newline="\n")
        self.run.verdicts.write_text("[]\n", encoding="utf-8", newline="\n")
        counts = {"READ-EXPLAINED": 4, "INDENT-UNMEASURED": 2} | ({"LIKELY-ERROR": left} if left else {})
        self.run.result.write_text(json.dumps({
            "edition": 1985, "inputs": text_layer_diff.inputs(self.run), "amendment_entries_not_located": not_located,
            "pages": {"1": {"counts": counts, "differences": []}}}), encoding="utf-8", newline="\n")
        sys.dont_write_bytecode = True  # a stub rewritten within a second at one size must not be read from a stale .pyc
        sys.path.insert(0, str(self.root / "harness"))

    def tool(self, name, body):
        sys.modules.pop(name, None)
        (self.root / "harness" / f"{name}.py").write_text(body, encoding="utf-8", newline="\n")
        importlib.invalidate_caches()

    def terms(self, rows=None, population=("a", "b"), transcription=True):
        return T.status("85", rows=lambda: rows or ZERO, population=lambda: set(population), root=self.root,
                        transcription=self.run if transcription else None)[0]

    def detail(self):
        return T.status("85", rows=lambda: ZERO, population=lambda: {"a", "b"}, root=self.root, transcription=self.run)[1]

    def close(self):
        sys.path.remove(str(self.root / "harness"))
        for name in ("coverage", "crosswalk"):
            sys.modules.pop(name, None)


def _world(expect, **kw):
    w = World(**kw)
    w.tool("coverage", "def unmet(edition):\n    return 0\n\ndef argued_upheld(edition):\n    return 0\n\ndef unframed(edition):\n    return 0\n")
    w.tool("crosswalk", "def unmet(edition):\n    return 0\n\ndef awaiting(edition):\n    return 0\n")
    return w


def case_01_every_term_zero_is_complete(expect):
    w = _world(expect)
    try:
        expect.equal("the line", T.verdict_line("85", w.terms()), "=== SUITE 85: COMPLETE ===")
    finally:
        w.close()


def case_02_the_rows_term_planted_red(expect):
    w = _world(expect)
    try:
        line = T.verdict_line("85", w.terms(rows=ZERO | {"unmet": 4, "observable": 9}))
        expect("rows red", line.startswith("=== SUITE 85: INCOMPLETE — rows 4 ·"), line)
    finally:
        w.close()


def case_03_the_second_compiler_term_planted_red(expect):
    w = _world(expect)
    try:
        expect.equal("an unrecorded test", w.terms(population=("a", "b", "c"))["second compiler"], 1)
    finally:
        w.close()
    w = _world(expect, cause="unclassified")
    try:
        expect.equal("a failure with no cause", w.terms()["second compiler"], 1)
    finally:
        w.close()


def case_04_the_transcription_term_planted_red(expect):
    w = _world(expect, left=2, not_located=1)
    try:
        expect.equal("open rows and an Amendment entry not located are left for a reader", w.terms()["transcription"], 3)
        expect.equal("the term is the diff's own count", w.terms()["transcription"],
                     text_layer_diff.left_for_a_reader(json.loads(w.run.result.read_text(encoding="utf-8"))))
    finally:
        w.close()
    w = _world(expect)
    try:
        expect.equal("read-explained and unmeasured rows leave nothing", w.terms()["transcription"], 0)
    finally:
        w.close()


def case_05_the_points_and_nist_terms_planted_red(expect):
    w = _world(expect)
    try:
        w.tool("coverage", "def unmet(edition):\n    return 5\n\ndef argued_upheld(edition):\n    return 0\n\ndef unframed(edition):\n    return 0\n")
        w.tool("crosswalk", "def unmet(edition):\n    return 2\n\ndef awaiting(edition):\n    return 3\n")
        t = w.terms()
        expect.equal("points red", t["points"], 5)
        expect.equal("NIST red", t["NIST"], 2)
        expect.equal("awaiting is its own term", t["awaiting"], 3)
        expect("a status with only awaiting units left is NOT complete",
               T.verdict_line("85", {k: 0 for k in T.TERMS} | {"awaiting": 3}).startswith("=== SUITE 85: INCOMPLETE"))
        w.tool("crosswalk", "x = 1\n")
        try:
            w.terms()
            expect("a tool that cannot answer fails loudly", False, "no error")
        except T.StatusError:
            expect("a tool that cannot answer fails loudly", True)
    finally:
        w.close()


def case_06_a_term_whose_tool_does_not_exist_is_unmeasured_never_zero(expect):
    w = World()
    try:
        t = w.terms(transcription=False)
        expect("points, NIST and the transcription print UNMEASURED",
               (t["points"], t["NIST"], t["transcription"]) == (T.UNMEASURED,) * 3 and t["awaiting"] == T.UNMEASURED, str(t))
        line = T.verdict_line("85", {"rows": 0, "points": T.UNMEASURED, "NIST": 0, "awaiting": 0, "second compiler": 0, T.FAILURES: 0, "transcription": 0})
        expect("an unmeasured term keeps the line INCOMPLETE even when every number is zero",
               line.startswith("=== SUITE 85: INCOMPLETE"), line)
    finally:
        w.close()


def _refusal(run):
    """The StatusError the transcription term raises on `run`, or None when it answers."""
    try:
        T.transcription_term(run)
    except T.StatusError as e:
        return str(e)
    return None


def case_07_a_stale_or_missing_text_layer_result_fails_loudly(expect):
    for changed in ("markdown", "ledger", "verdicts"):
        w = World()
        try:
            path = getattr(w.run, changed)
            path.write_text(path.read_text(encoding="utf-8") + "\n", encoding="utf-8", newline="\n")
            why = _refusal(w.run)
            expect(f"a changed {changed} makes the result STALE", why is not None and f"STALE ({changed} changed" in why, str(why))
        finally:
            w.close()
    w = World()
    try:
        w.run.result.unlink()
        why = _refusal(w.run)
        expect("an uncommitted result fails loudly", why is not None and "is not committed" in why, str(why))
        expect.equal("an edition the diff does not measure is UNMEASURED", T.transcription_term(T.transcription_run("74")),
                     T.UNMEASURED)
        expect("85 reads the 1985 diff", T.transcription_run("85") is text_layer_diff.RUNS[1985])
    finally:
        w.close()



def _plant_failure(w, test, cause="unclassified", note=None):
    d = w.root / "measurements" / T.OWN_COMPILER / "85"
    d.mkdir(parents=True, exist_ok=True)
    entry = {"verdict": "FAIL", "bucket": "refused-legal: x", "cause": cause, **({"note": note} if note else {})}
    (d / f"{test}.json").write_text(json.dumps(entry) + "\n", encoding="utf-8", newline="\n")


def case_08_the_wiseowl_failures_term_counts_each_failure_and_the_unclassified(expect):
    w = _world(expect)
    try:
        expect.equal("no failure record is zero failures", (w.terms()[T.FAILURES], w.terms()[T.UNCLASSIFIED]), (0, 0))
        _plant_failure(w, "a")
        _plant_failure(w, "b", "wiseowl-defect", "PB7195")
        t = w.terms()
        expect.equal("each failure is owed, classified or not", (t[T.FAILURES], t[T.UNCLASSIFIED]), (2, 1))
        line = T.verdict_line("85", t)
        expect("the line prints the failures and the unclassified among them",
               line.startswith("=== SUITE 85: INCOMPLETE") and f"{T.FAILURES} 2 (unclassified 1)" in line, line)
        expect("a failure keeps the line INCOMPLETE though every other term is zero",
               not T.verdict_line("85", {k: 0 for k in T.TERMS} | {T.FAILURES: 1, T.UNCLASSIFIED: 0}).endswith("COMPLETE ==="))
        (w.root / "measurements" / T.OWN_COMPILER / "85" / "a.json").write_text("{}", encoding="utf-8", newline="\n")
        try:
            w.terms()
            expect("a malformed failure file fails loudly", False, "no error")
        except ValueError:
            expect("a malformed failure file fails loudly", True)
    finally:
        w.close()


def case_09_an_argued_point_a_refuter_upheld_is_shown_beside_the_owed_count_and_not_in_it(expect):
    w = _world(expect)
    try:
        w.tool("coverage", "def unmet(edition):\n    return 0\n\ndef argued_upheld(edition):\n    return 3\n\ndef unframed(edition):\n    return 0\n")
        expect.equal("the term is zero", w.terms()["points"], 0)
        expect.equal("the detail names the argued points", w.detail()["points"], "0 owed (3 argued, upheld)")
        w.tool("coverage", "def unmet(edition):\n    return 2\n\ndef argued_upheld(edition):\n    return 0\n\ndef unframed(edition):\n    return 0\n")
        expect.equal("with none upheld the detail is the owed count alone", w.detail()["points"], "2 owed")
        w.tool("coverage", "def unmet(edition):\n    return 0\n")
        try:
            w.detail()
            expect("a coverage tool that cannot count its upheld points fails loudly", False, "no error")
        except T.StatusError:
            expect("a coverage tool that cannot count its upheld points fails loudly", True)
    finally:
        w.close()


def case_10_nist_is_not_applicable_where_ccvs85_does_not_test(expect):
    w = _world(expect)
    try:
        w.tool("crosswalk", "def applies(edition):\n    return edition == '85'\n\ndef unmet(edition):\n    return 2\n\ndef awaiting(edition):\n    return 3\n")
        t, detail = T.status("2002", rows=lambda: ZERO, population=lambda: {"a", "b"}, root=w.root, transcription=w.run)
        expect.equal("NIST at 2002", (t["NIST"], t["awaiting"]), (T.NOT_APPLICABLE, T.NOT_APPLICABLE))
        expect("the detail says so and is no count", detail["NIST"].startswith("n/a: ") and "owed" not in detail["NIST"], detail["NIST"])
        expect("n/a with every other term zero is COMPLETE, never 0 and never an error",
               T.verdict_line("2002", {k: 0 for k in T.TERMS} | {"NIST": T.NOT_APPLICABLE, "awaiting": T.NOT_APPLICABLE}) == "=== SUITE 2002: COMPLETE ===")
        line = T.verdict_line("2002", {k: 0 for k in T.TERMS} | {"NIST": T.NOT_APPLICABLE, "awaiting": T.NOT_APPLICABLE, "rows": 3})
        expect("n/a prints as n/a beside a red term", "NIST n/a" in line and line.startswith("=== SUITE 2002: INCOMPLETE"), line)
        expect.equal("at 85 the same tool answers", w.terms()["NIST"], 2)
    finally:
        w.close()


def case_11_the_points_detail_names_the_points_of_rows_no_frame_carries(expect):
    w = _world(expect)
    try:
        w.tool("coverage", "def unmet(edition):\n    return 7\n\ndef argued_upheld(edition):\n    return 0\n\ndef unframed(edition):\n    return 4\n")
        expect.equal("the owed count and its unframed share", w.detail()["points"],
                     "7 owed (4 of them in rows no frame carries yet, coverage.UNFRAMED)")
    finally:
        w.close()


def case_12_the_2002_transcription_is_measured_by_its_own_text_layer_diff(expect):
    expect.equal("85 and 2002 each name their diff", dict(T.TRANSCRIPTIONS), {"85": 1985, "2002": 2002})
    expect("a text-layer diff run exists for each", all(y in text_layer_diff.RUNS for y in T.TRANSCRIPTIONS.values()))
    expect("an edition the diff does not measure is UNMEASURED, never 0", T.transcription_term(T.transcription_run("2014")) == T.UNMEASURED)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
