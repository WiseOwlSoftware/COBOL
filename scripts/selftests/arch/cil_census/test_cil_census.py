#!/usr/bin/env python3
"""Cases of cil_census.py's evaluation of a census (kb/Work PB6861; the Cecil parity plan's section 4.5): E_F is every
compile whose tree has an F-origin node and that is admitted under the explicit policy; a family with an empty E_F has NO
EVIDENCE (never clean); an admitted compile fails the bar by a D4 difference, a tree-check finding, a writer's refusal or
crash, a twin difference, an ILVerify finding, a D5 difference or a skeleton difference; an admitted compile that some column of
the bar did not compare (D4 not run, a column not compared, a writer or the twin missing) is NO EVIDENCE, never CLEAN and never
red; a refusal of a program the policy did not admit is no failure; a nondeterministic case is listed; the MoveClassifier cells
of the header's universe that no case reached are listed; the report is red on an admitted failure or a census error and green
on a census in which nothing is admitted.
Run: python scripts/self_tests.py --only scripts/selftests/arch/cil_census/test_cil_census.py"""
from __future__ import annotations

import sys

import selftest_cases
from standard_streams import ensure_utf8

cc = selftest_cases.subject(__file__)   # scripts/arch/cil_census.py


def _tree(families: dict[str, tuple[int, int]], explicit: bool, moves: dict[str, int] | None = None) -> dict:
    return {"families_used": sorted(families), "families": {f: {"nodes": n, "raw": r} for f, (n, r) in families.items()},
            "raw_nodes": sum(r for _, r in families.values()), "raw_sites": {"Emitter.cs#Emit": 1}, "tree_hash": "h", "tree_check": [],
            "admitted_auto": False, "admitted_explicit": explicit, "declined": [], "moves": moves or {}}


def _column(status: str = "equal", differences: list[str] | None = None) -> dict:
    return {"status": status, "differences": differences or []}


def _writer(verify: int = 0, crash: str | None = None, status: str = "Success") -> dict:
    return {"status": status, "crash": crash, "tree_check": [], "image": True, "verify": {"findings": verify, "tagged": 0, "first": ["finding"] * min(verify, 1)},
            "surface": 3, "visible_points": 2, "hidden_points": 1, "run": {"exit": 0, "stdout": 1, "stderr": 0, "files": 0}}


def _entry(*, d4: str = "equal", d5: str = "equal", twin: str = "equal", skeleton: str = "equal", refused: bool = False) -> dict:
    def per_writer() -> dict:
        if refused:
            return {"status": "refused", "reason": "not covered"}
        return {"d4": _column(d4, ["standard output differs"] if d4 == "differs" else []), "d5_surface": _column(d5, ["- a"] if d5 == "differs" else []),
                "d5_visible_points": _column()}
    return {"cecil": per_writer(), "srm": per_writer(),
            "skeleton": {w: {"status": skeleton, "statements": 2, "hidden_reference": 3, "hidden_writer": 2,
                             "differences": ["range"] if skeleton == "differs" else [], "excused": []} for w in ("cecil", "srm")},
            "twin": _column(twin, ["a line"] if twin == "differs" else [])}


def _record(case_id: str, tree: dict, entry: dict, *, writers: dict | None = None, nondeterministic=False) -> dict:
    return {"id": case_id, "population": "p", "compiles": 1, "tree": [tree], "compare": [entry],
            "writers": writers or {"csharp": [_writer()], "cecil": [_writer()], "srm": [_writer()]}, "nondeterministic": nondeterministic}


def _row(records: list[dict], family: str = "Move") -> dict:
    return cc.evaluate(records)["families"][family]


def case_a_census_error_is_red_and_never_a_clean_family(expect) -> None:
    result = cc.evaluate([{"id": "x", "population": "p", "error": "InvalidOperationException: broken"}])
    expect.equal("the error is listed", result["errors"], [("x", "InvalidOperationException: broken")])
    expect("the census is red", cc.red(result))
    expect("the report prints it", "CENSUS ERRORS" in cc.render(result))


def case_a_clean_admitted_program_is_clean_only_when_every_column_was_compared(expect) -> None:
    clean = _row([_record("a", _tree({"Move": (4, 0)}, explicit=True), _entry())])
    expect.equal("E_F holds the program", clean["admitted"], 1)
    expect.equal("every column compared and equal is clean", cc.verdict(clean), "CLEAN")

    def entry_where(change) -> dict:
        entry = _entry()
        change(entry)
        return entry
    uncompared = {
        "D4 not run (a library, an unobserved run, --no-run)": _entry(d4="not-run"),
        "a D5 column not compared (no PDB)": entry_where(lambda e: e["cecil"].update(d5_visible_points=_column("not-compared"))),
        "a skeleton not compared": _entry(skeleton="not-compared"),
        "a skeleton absent": entry_where(lambda e: e.pop("skeleton")),
        "the twin not compared": _entry(twin="not-compared"),
        "the twin absent": entry_where(lambda e: e.pop("twin")),
        "an IL writer the census did not run (--writers csharp,cecil)": entry_where(lambda e: (e.pop("srm"), e.pop("twin"))),
    }
    for what, entry in uncompared.items():
        records = [_record("a", _tree({"Move": (4, 0)}, explicit=True), entry)]
        row = _row(records)
        expect(f"{what}: NO EVIDENCE, never a pass", cc.verdict(row).startswith("NO EVIDENCE ("), cc.verdict(row))
        expect.equal(f"{what}: one admitted compile not compared", row["uncompared"], 1)
        expect(f"{what}: not the nightly's red", not cc.red(cc.evaluate(records)))


def case_a_compile_count_that_disagrees_is_a_writer_failure(expect) -> None:
    entry = _entry()
    entry["cecil"] = {"compiles": "1 against csharp's 2"}
    row = _row([_record("a", _tree({"Move": (4, 0)}, True), entry)])
    expect.equal("the disagreement is a failure of the bar, not a crash of the report", row["failures"], 1)
    expect("the report names it", any("against csharp" in line for line in row["detail"]["failures"]))


def case_a_compile_that_wrote_no_image_is_no_writer_success(expect) -> None:
    """kb/Work PB6953: a check-only compile (the continuity sweep's) has no tree and no image; the census counts it as its own outcome, never as Success."""
    no_tree = {"id": "nist-continuity/IC101A@2014", "population": "p", "compiles": 1, "tree": [None], "compare": [{}],
               "writers": {w: [_writer(status="CheckOnly") | {"image": False}] for w in ("csharp", "cecil", "srm")}, "nondeterministic": False}
    ok = _record("a", _tree({"Move": (4, 0)}, True), _entry())
    result = cc.evaluate([no_tree, ok])
    expect.equal("cecil's Success counts only the compile that wrote an image", result["outcomes"]["cecil"], {"CheckOnly": 1, "Success": 1})
    expect("the report prints the outcome apart", "CheckOnly 1, Success 1" in cc.render(result), cc.render(result))
    expect("a check-only compile is no failure", not cc.red(result))
    # A driver that reported success, named an output and wrote none fails the bar for an admitted program.
    broken = {"csharp": [_writer()], "cecil": [_writer(status="NoImage")], "srm": [_writer()]}
    row = _row([_record("a", _tree({"Move": (4, 0)}, True), _entry(), writers=broken)])
    expect.equal("the missing image is a failure of the bar", row["failures"], 1)
    expect("the report names it", any("wrote no image" in line for line in row["detail"]["failures"]))


def case_a_crash_of_an_admitted_program_is_a_writer_failure(expect) -> None:
    crashed = {"csharp": [_writer()], "cecil": [_writer(crash="InvalidOperationException: boom", status="Crashed")], "srm": [_writer()]}
    row = _row([_record("a", _tree({"Move": (4, 0)}, True), _entry(), writers=crashed)])
    expect.equal("the crash is a failure of the bar", row["failures"], 1)
    expect("the report names the crash", any("boom" in line for line in row["detail"]["failures"]))


def case_a_family_is_judged_only_over_the_programs_that_use_it(expect) -> None:
    result = cc.evaluate([_record("a", _tree({"Move": (4, 0)}, True), _entry(d4="differs")),
                          _record("b", _tree({"Display": (2, 0)}, True), _entry())])
    expect.equal("Move is blocked by its own program", cc.verdict(result["families"]["Move"]), "BLOCKED: d4")
    expect.equal("Display is clean: the other program's difference is not its", cc.verdict(result["families"]["Display"]), "CLEAN")


def case_a_family_with_no_admitted_program_has_no_evidence(expect) -> None:
    result = cc.evaluate([_record("a", _tree({"Move": (4, 0)}, explicit=False), _entry(refused=True))])
    row = result["families"]["Move"]
    expect.equal("one program uses the family", row["programs"], 1)
    expect.equal("none is admitted", row["admitted"], 0)
    expect("an empty E_F is NO EVIDENCE, not clean", cc.verdict(row).startswith("NO EVIDENCE"), cc.verdict(row))
    expect("a census in which nothing is admitted is not red", not cc.red(result))


def case_a_named_family_with_no_program_is_reported_empty(expect) -> None:
    result = cc.evaluate([_record("a", _tree({"Move": (4, 0)}, False), _entry(refused=True))], ["Search"])
    expect.equal("only the named family is shown", list(result["families"]), ["Search"])
    expect("it has no evidence", cc.verdict(result["families"]["Search"]).startswith("NO EVIDENCE"))


def case_a_refusal_outside_e_f_is_no_failure(expect) -> None:
    row = _row([_record("a", _tree({"Move": (4, 0)}, explicit=False), _entry(refused=True)),
                _record("b", _tree({"Move": (4, 0)}, explicit=True), _entry())])
    expect.equal("two programs use the family", row["programs"], 2)
    expect.equal("one is admitted", row["admitted"], 1)
    expect.equal("the refusal of the unadmitted one counts nowhere", row["failures"], 0)


def case_each_bar_item_blocks_the_family_it_names(expect) -> None:
    cases = {
        "d4": _record("a", _tree({"Move": (4, 0)}, True), _entry(d4="differs")),
        "d5": _record("a", _tree({"Move": (4, 0)}, True), _entry(d5="differs")),
        "twin": _record("a", _tree({"Move": (4, 0)}, True), _entry(twin="differs")),
        "skeleton": _record("a", _tree({"Move": (4, 0)}, True), _entry(skeleton="differs")),
        "failures": _record("a", _tree({"Move": (4, 0)}, True), _entry(refused=True)),
        "verify": _record("a", _tree({"Move": (4, 0)}, True), _entry(), writers={"csharp": [_writer()], "cecil": [_writer(verify=2)], "srm": [_writer()]}),
        "tree_check": _record("a", {**_tree({"Move": (4, 0)}, True), "tree_check": ["[Move] bad store"]}, _entry()),
    }
    for item, record in cases.items():
        row = _row([record])
        expect(f"{item} counts one failing compile", row[item] == 1, str(row[item]))
        expect(f"{item} blocks the family", cc.verdict(row) == f"BLOCKED: {item}", cc.verdict(row))
        expect(f"{item} is the nightly's red", cc.red(cc.evaluate([record])))


def case_raw_nodes_moves_and_nondeterminism_are_tallied(expect) -> None:
    result = cc.evaluate([_record("a", _tree({"Unconverted": (5, 4)}, False, {"Convert|Numeric|Numeric": 2}), _entry(refused=True), nondeterministic=["compile 0: x"]),
                         _record("b", _tree({"Unconverted": (5, 4)}, False, {"Convert|Numeric|Numeric": 1, "Group|Group|Group": 3}), _entry(refused=True))])
    expect.equal("raw nodes add up per family", result["families"]["Unconverted"]["raw"], 8)
    expect.equal("the moves add up per cell", result["moves"], {"Convert|Numeric|Numeric": 3, "Group|Group|Group": 3})
    expect.equal("with no header there is no universe to list unreached cells of", result["moves_unreached"], [])
    expect.equal("the emitter's raw nodes are counted", result["raw_sites"], {"Emitter.cs#Emit": 2})
    expect.equal("the nondeterministic case is listed with what moved", result["nondeterministic"], [("a", ["compile 0: x"])])
    expect("the report prints the list", "NONDETERMINISTIC" in cc.render(result))


def case_the_header_universe_lists_the_cells_no_case_reached(expect) -> None:
    header = {"header": {"move_universe": ["Convert|NumericInteger|NumericInteger", "FillNumber|None|NumericEdited", "Group|None|None"]}}
    records = [header, _record("a", _tree({"Move": (4, 0)}, False, {"Convert|NumericInteger|NumericInteger": 2, "Group|None|Alphanumeric": 1}), _entry(refused=True))]
    result = cc.evaluate(records)
    expect.equal("the header is not a case", result["cases"], 1)
    expect.equal("the universe's cells no case reached", result["moves_unreached"], ["FillNumber|None|NumericEdited", "Group|None|None"])
    expect.equal("a reached cell outside the universe is named", result["moves_outside"], ["Group|None|Alphanumeric"])
    text = cc.render(result)
    expect("the report lists the unreached cells", "NOT REACHED (2): FillNumber|None|NumericEdited, Group|None|None" in text, text)
    expect("the report names the cell outside", "REACHED OUTSIDE THE UNIVERSE" in text, text)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
