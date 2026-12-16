#!/usr/bin/env python3
"""Cases of pin_growth.py (DESIGN-landing-pipeline.md section 5.4) on planted repositories: a base and a head of every kind
of pin the declaration names. An entry added with its decision passes, one without is refused, a removed entry passes; an
entry only the base gained is not the change's; a pin the change drops from the declaration is still read; the design's
merge (two branches each add an entry where a ceiling read 135) passes where the ceiling read one short; a pin that
cannot be read is NOT RUN, never a pass; a change that touches no pin reads none; a pin the change declares (the
semgrep baseline, a count per rule at the base) held no entry at the base, so each it lists needs its reason; and a pin
file the change deletes (the suite baseline's one file, in a shape its kind does not read) is read at neither end.
Run: python scripts/self_tests.py --only scripts/selftests/pin_growth/test_pin_growth.py"""
from __future__ import annotations

import json
import sys

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

pg = selftest_cases.subject(__file__)   # scripts/pin_growth.py

EDGES = "docs/rearchitecture/architecture-edges.json"
CITES = "scripts/spec/data/cite-resolve-baseline/"
SUITE = "conformance-suite/baselines/"
SEMGREP = "scripts/semgrep/baseline.json"
DECLARED = {EDGES: "edges", CITES: "citations", SUITE: "verdicts", SEMGREP: "findings"}


def _json(doc: object) -> str:
    return json.dumps(doc, indent=2) + "\n"


def _finding(match: str, ordinal: int = 1, reason: str | None = "a site that stands") -> dict:
    return {"rule": "wiseowl-cobol-no-biginteger", "path": "src/a.cs", "match": match, "ordinal": ordinal,
            **({} if reason is None else {"reason": reason})}


def _pair(i: int, removers: list | None = None) -> dict:
    return {"from": f"A.Low.T{i}", "to": f"A.High.U{i}", "removedBy": ["PB1"] if removers is None else removers}


def _edges(rows: list[dict]) -> dict:
    return {"schema": 1, "census": "c1", "allowed": [], "tolerated": rows}


def _row(frm: str, pairs: list[dict], plan: str | None = "PB1 moves the low types up") -> dict:
    return {"from": frm, "to": "A.High", "uses": len(pairs), "walkUses": len(pairs),
            "removedBy": sorted({n for p in pairs for n in p["removedBy"]}), **({} if plan is None else {"plan": plan}),
            "pairs": pairs}


def _world(name: str, declared: dict | None = None, files: dict | None = None) -> ScratchRepo:
    """A planted repository whose base commit on `main` holds one pin of each kind, each entry with its decision
    (`files` replaces any of them)."""
    isolate()
    repo = ScratchRepo.init(scratch_dir(f"pin-growth-{name}-") / "repo")
    repo.commit("base", {
        pg.PINS: _json({"about": "planted", "pins": DECLARED if declared is None else declared}),
        EDGES: _json(_edges([_row("A.Low", [_pair(1), _pair(2)])])),
        CITES + "src/a.cs.json": _json([{"line": 3, "citation": "<c1>", "kind": "k", "reason": "the checker's message"}]),
        SUITE + "gnucobol/85/t1.json": _json({"verdict": "PASS"}),
        SEMGREP: _json({"note": "planted", "findings": [_finding("A")]}),
        **(files or {}),
    })
    repo.git("checkout", "-q", "-b", "change")
    return repo


def _judge(repo: ScratchRepo, base: str = "main") -> tuple[int, list[str]]:
    said: list[str] = []
    try:
        code = pg.check(repo.path, "HEAD", base, said.append)
    except pg.NotRun as e:
        return 2, [str(e)]
    return code, said


def _change(name: str, files: dict) -> tuple[int, list[str]]:
    repo = _world(name)
    repo.commit("the change", files)
    return _judge(repo)


def case_a_an_entry_added_with_its_decision_passes(expect):
    code, said = _change("decided", {
        EDGES: _json(_edges([_row("A.Low", [_pair(1), _pair(2), _pair(3)]), _row("A.Low.Sub", [_pair(4)])])),
        CITES + "src/b.cs.json": _json([{"line": 1, "citation": "<c2>", "kind": "k", "reason": "the checker's message"}]),
        SUITE + "gnucobol/85/t2.json": _json({"verdict": "FAIL"}),
        SEMGREP: _json({"note": "planted", "findings": [_finding("A"), _finding("A", 2)]}),
    })
    expect("a tolerated row with its plan and pairs with their removers, a baseline file of a new source with its "
           "reasons, a recorded verdict and a semgrep finding with its reason pass, and the verdict line counts them",
           code == 0 and any("PIN GROWTH: GREEN — 6 entr(ies) added in 4 pin file(s)" in s for s in said), str(said))


def case_b_an_entry_added_without_its_decision_is_refused(expect):
    refusals = {
        "a semgrep finding with a blank reason": {SEMGREP: _json({"note": "p", "findings": [_finding("A"),
                                                                                          _finding("B", reason="  ")]})},
        "a tolerated row with no plan": {EDGES: _json(_edges([_row("A.Low", [_pair(1), _pair(2)]),
                                                              _row("A.Low.Sub", [_pair(4)], plan=None)]))},
        "a pair no note removes": {EDGES: _json(_edges([_row("A.Low", [_pair(1), _pair(2), _pair(3, [])])]))},
        "a baseline entry of a new source with no reason": {CITES + "src/b.cs.json": _json([{"line": 1, "citation": "<c2>",
                                                                                           "kind": "k"}])},
        "a second entry of an identity the baseline lists once, with no reason": {CITES + "src/a.cs.json": _json([
            {"line": 3, "citation": "<c1>", "kind": "k", "reason": "the checker's message"},
            {"line": 9, "citation": "<c1>", "kind": "k", "reason": ""}])},
        "an empty verdict": {SUITE + "gnucobol/85/t2.json": _json({"verdict": ""})},
        "a semgrep finding with no reason": {SEMGREP: _json({"note": "p", "findings": [_finding("A"),
                                                                                     _finding("B", reason=None)]})},
    }
    got = {name: _change(f"refused-{i}", files) for i, (name, files) in enumerate(refusals.items())}
    expect("each is refused, exit 1, naming the file, the entry and where its decision belongs: " + ", ".join(refusals),
           all(code == 1 and any("carries no decision" in s for s in said) for code, said in got.values()),
           str({k: v for k, v in got.items() if v[0] != 1}))
    code, said = got["a pair no note removes"]
    expect("the refusal names the pin, the field and the entry",
           any(f"{EDGES}: an entry the change adds carries no decision (its removedBy): pair A.Low A.High A.Low.T3 "
               "A.High.U3" in s for s in said) and "PIN GROWTH: RED" in said[-1], str(said))


def case_c_a_removed_kept_or_moved_entry_passes(expect):
    repo = _world("removed", files={SEMGREP: _json({"note": "planted", "findings": [_finding("A"), _finding("B")]})})
    repo.commit("the change", {
        SEMGREP: _json({"note": "moved", "findings": [_finding("B", reason="reworded")]}),
        EDGES: _json(_edges([_row("A.Low", [_pair(2)])])),
        CITES + "src/a.cs.json": None,
    })
    code, said = _judge(repo)
    expect("an entry removed (a finding, a pair, a whole baseline file), and one kept with its reason reworded, pass",
           code == 0 and any("GREEN — 0 entr(ies) added" in s for s in said), str(said))
    repo = _world("lost-reason")
    repo.commit("the change", {SEMGREP: _json({"note": "p", "findings": [_finding("A", reason=None)]})})
    code, said = _judge(repo)
    expect("an entry the base already held is no growth, whatever the change does to its text (the drift tests "
           "require every entry's reason)", code == 0, str(said))


def case_d_only_the_changes_own_entries_are_judged(expect):
    repo = _world("base-moved")
    repo.commit("the change: a decided finding", {SEMGREP: _json({"note": "p", "findings": [
        _finding("A"), _finding("M9")]})})
    repo.git("checkout", "-q", "main")
    repo.commit("main gains an undecided finding", {SEMGREP: _json({"note": "p", "findings": [
        _finding("A"), _finding("M8", reason=None)]})})
    repo.git("checkout", "-q", "change")
    code, said = _judge(repo)
    expect("an entry only the base gained after the change's merge base is not the change's: it is judged from the merge "
           "base", code == 0, str(said))


def case_e_a_pin_dropped_from_the_declaration_is_still_read(expect):
    repo = _world("undeclared")
    repo.commit("the change", {pg.PINS: _json({"about": "p", "pins": {k: v for k, v in DECLARED.items() if k != SEMGREP}}),
                               SEMGREP: _json({"note": "p", "findings": [_finding("A"), _finding("M9", reason=None)]})})
    code, said = _judge(repo)
    expect("a change that takes a pin out of the declaration and grows it is still refused: the declarations at both "
           "ends are read", code == 1, str(said))


#: THE DESIGN'S MERGE (DESIGN-landing-pipeline.md section 5.4): two branches each record one finding, each raising the
#: ceiling a test held from 135 to 136; git merges the two raises as one identical edit, and the true count is 137. With
#: no ceiling, the merge holds 137 decided entries and the audit passes at the merge.
def case_f_the_designs_merge_passes_with_no_ceiling(expect):
    repo = _world("merge")
    findings = [_finding(f"M{i}") for i in range(135)]
    repo.commit("135 recorded findings", {SEMGREP: _json({"note": "p", "findings": findings})})
    base = repo.git("rev-parse", "HEAD")
    for branch, name in (("one", "MA"), ("two", "MZ")):
        repo.git("checkout", "-q", "-b", branch, base)
        repo.commit(f"record {name}", {SEMGREP: _json({"note": "p", "findings": [*findings, _finding(name)]
                                                       if name == "MZ" else [_finding(name), *findings]})})
    repo.git("checkout", "-q", "-b", "merged", "one")
    repo.git("merge", "-q", "--no-ff", "-m", "merge two", "two")
    merged = json.loads((repo.path / SEMGREP).read_text(encoding="utf-8"))["findings"]
    code, said = _judge(repo, base)
    expect("the clean merge holds both findings, 137 entries, and the audit passes there: nothing a merge can corrupt",
           len(merged) == 137 and code == 0 and any("GREEN — 2 entr(ies) added" in s for s in said), str(said))


def case_g_what_cannot_be_read_is_not_run(expect):
    repo = _world("unreadable")
    repo.commit("the change", {SEMGREP: "{ not json\n"})
    code, said = _judge(repo)
    expect("a pin that is not JSON at the head is NOT RUN", code == 2 and "not JSON" in said[0], str(said))
    repo = _world("shape")
    repo.commit("the change", {SEMGREP: _json({"note": "p", "findings": {"M0": "r"}})})
    code, said = _judge(repo)
    expect("a pin not of its kind's shape is NOT RUN", code == 2 and "is not a findings pin" in said[0], str(said))
    repo = _world("kind", {**DECLARED, SEMGREP: "lists"})
    code, said = _judge(repo)
    expect("a declared kind the audit has no reader for is NOT RUN", code == 2 and "lists" in said[0], str(said))
    repo = _world("base")
    code, said = _judge(repo, "no-such-branch")
    expect("a base that names no commit is NOT RUN", code == 2 and "merge-base" in said[0], str(said))
    expect("main() answers NOT RUN with exit 2", pg.main(["--root", str(repo.path), "--base", "no-such-branch"]) == 2)


def case_h_the_declaration_kinds_are_the_audits(expect):
    expect("every kind the planted declaration uses has a reader, and decided() wants a non-blank text or a non-empty list "
           "of them", set(DECLARED.values()) == set(pg.KINDS) and pg.decided("r") and pg.decided(["PB1"])
           and not pg.decided("") and not pg.decided([]) and not pg.decided(["PB1", " "]) and not pg.decided(None)
           and not pg.decided(3))


def case_i_a_change_that_touches_no_pin_reads_none(expect):
    repo = _world("pinless")
    repo.commit("the change", {".gitattributes": "* text=auto eol=lf\n", "DEVLOG/pending-x.md": "## X\n",
                               "kb/Work/PB1.md": "---\nid: PB1\n---\n"})
    code, said = _judge(repo)
    expect("a change that touches no pin, beside a root file that is no JSON, reads no pin and is GREEN (no path asked "
           "names no file: git_batch.path_ids)",
           code == 0 and any("PIN GROWTH: GREEN — 0 entr(ies) added in 0 pin file(s)" in s for s in said), str(said))


def case_j_a_pin_the_change_declares_held_no_entry_at_the_base(expect):
    """The semgrep baseline's own migration: at the base it is a count per rule and no pin; the change declares it and
    lists each finding. Read at the base by its new kind it is no list of entries, which would be NOT RUN; it held no
    entry of that kind there, so each finding it lists is the change's."""
    undeclared = {k: v for k, v in DECLARED.items() if k != SEMGREP}
    counted = {SEMGREP: _json({"wiseowl-cobol-no-biginteger": 17})}
    listed = [_finding("A"), _finding("A", 2), _finding("B")]
    repo = _world("declares", undeclared, counted)
    repo.commit("the change", {pg.PINS: _json({"about": "planted", "pins": DECLARED}),
                               SEMGREP: _json({"note": "p", "findings": listed})})
    code, said = _judge(repo)
    expect("a pin the change declares, a count per rule at the base, holds no entry there: each of its findings, with its "
           "reason, is added and passes",
           code == 0 and any("PIN GROWTH: GREEN — 3 entr(ies) added in 1 pin file(s)" in s for s in said), str(said))
    repo = _world("declares-undecided", undeclared, counted)
    repo.commit("the change", {pg.PINS: _json({"about": "planted", "pins": DECLARED}),
                               SEMGREP: _json({"note": "p", "findings": [*listed, _finding("C", reason=None)]})})
    code, said = _judge(repo)
    expect("one of its findings with no reason is refused, named by its identity",
           code == 1 and any(f"{SEMGREP}: an entry the change adds carries no decision (its reason): finding "
                             "wiseowl-cobol-no-biginteger src/a.cs C 1" in s for s in said), str(said))


def case_k_a_file_the_change_deletes_is_read_at_neither_end(expect):
    """The suite baseline's own migration: the base declares the directory a verdicts pin and holds every verdict in one
    file of another shape; the change deletes that file and records one file per test. Read at the base by the kind's
    reader the one file is no baseline entry, which is NOT RUN; deleted, it adds no entry, so it is not read."""
    one_file = {SUITE + "gnucobol.json": _json({"verdicts": {"85": {"t1": "PASS", "t0": "FAIL"}}})}
    repo = _world("reshaped", files=one_file)
    repo.commit("the change", {SUITE + "gnucobol.json": None, SUITE + "gnucobol/85/t0.json": _json({"verdict": "FAIL"})})
    code, said = _judge(repo)
    expect("a pin file the change deletes, in a shape its kind does not read, is not read: the change passes, and the "
           "entry it records in a file of the kind's shape is the one counted",
           code == 0 and any("PIN GROWTH: GREEN — 1 entr(ies) added in 2 pin file(s)" in s for s in said), str(said))
    repo = _world("reshaped-kept", files=one_file)
    repo.commit("the change", {SUITE + "gnucobol.json": _json({"verdicts": {"85": {"t1": "PASS"}}})})
    code, said = _judge(repo)
    expect("the control: the same file kept and changed is read at both ends, and is NOT RUN as no pin of its kind",
           code == 2 and f"{SUITE}gnucobol.json is not a verdicts pin" in said[0], str(said))
    repo = _world("reshaped-undecided", files=one_file)
    repo.commit("the change", {SUITE + "gnucobol.json": None, SUITE + "gnucobol/85/t0.json": _json({"verdict": ""})})
    code, said = _judge(repo)
    expect("an entry recorded with no verdict beside the deleted file is still refused",
           code == 1 and any(f"{SUITE}gnucobol/85/t0.json: an entry the change adds carries no decision" in s
                             for s in said), str(said))


def case_l_a_kind_the_change_retires_is_read_at_neither_end(expect):
    """The base declares a pin of a kind the audit at the head has no reader for (the change retired the kind with its
    reader): the base's pin is not read, and the change's own entries are still judged."""
    retired = {**DECLARED, "tests/R/classified.json": "members"}
    files = {"tests/R/classified.json": _json({"members": [{"member": "M0"}]})}
    repo = _world("retired", retired, files)
    repo.commit("the change", {pg.PINS: _json({"about": "planted", "pins": DECLARED}), "tests/R/classified.json": None,
                               SEMGREP: _json({"note": "p", "findings": [_finding("A"), _finding("B")]})})
    code, said = _judge(repo)
    expect("a pin of a retired kind at the base is not read: the change passes and counts its own entry",
           code == 0 and any("PIN GROWTH: GREEN — 1 entr(ies) added in 1 pin file(s)" in s for s in said), str(said))
    repo = _world("retired-undecided", retired, files)
    repo.commit("the change", {pg.PINS: _json({"about": "planted", "pins": DECLARED}), "tests/R/classified.json": None,
                               SEMGREP: _json({"note": "p", "findings": [_finding("A"), _finding("B", reason=None)]})})
    code, said = _judge(repo)
    expect("an undecided entry beside the retired kind is still refused", code == 1, str(said))
    repo = _world("retired-at-head")
    repo.commit("the change", {pg.PINS: _json({"about": "planted", "pins": retired})})
    code, said = _judge(repo)
    expect("the control: the same kind declared at the head is NOT RUN", code == 2 and "members" in said[0], str(said))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
