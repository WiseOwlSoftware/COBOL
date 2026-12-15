#!/usr/bin/env python3
"""The coverage-point catalog of the 1985 general formats (DESIGN-conformance-suite.md section 3.4, kb/Work PB6050): the points of
a planted tree, the committed catalog against the transcription it is read from, and the digest that guards it."""
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/points.py
F = T.formats


def _ids(tree_json, row="1985-FMT-X.1.1"):
    return [p["id"].split("/", 1)[1] for p in T.points_of(row, 1, F.from_json(tree_json))]


def case_01_a_bracket_is_written_and_omitted(expect):
    expect.equal("points", _ids([F.SEQ, [F.WORD, "ADD"], [F.OPT, [F.WORD, "ROUNDED"]]]),
                 ["f1", "f1/omit:ROUNDED", "f1/written:ROUNDED"])


def case_02_each_alternative_is_written_and_a_bracket_of_them_omitted(expect):
    expect.equal("points", _ids([F.OPT, [F.ALT, [F.WORD, "NEXT"], [F.WORD, "PRIOR"]]]),
                 ["f1", "f1/omit:NEXT+PRIOR", "f1/written:NEXT", "f1/written:PRIOR"])


def case_03_an_optional_word_is_written_and_omitted(expect):
    expect.equal("points", _ids([F.SEQ, [F.WORD, "MOVE"], [F.OPTIONAL, "TO"]]), ["f1", "f1/written:TO", "f1/omit:TO"])


def case_04_a_repeated_portion_is_written_twice(expect):
    expect.equal("points", _ids([F.SEQ, [F.WORD, "GO"], [F.REP, [F.OPERAND, "procedure-name"]]]), ["f1", "f1/rep:opnd:procedure-name"])


def case_05_each_choice_indicator_alternative_alone_and_two_out_of_order(expect):
    expect.equal("points", _ids([F.BAR, [F.WORD, "A"], [F.WORD, "B"]]), ["f1", "f1/alone:A", "f1/alone:B", "f1/order:A+B"])


def case_06_a_name_a_format_gives_twice_is_told_apart_by_its_place(expect):
    got = _ids([F.SEQ, [F.OPT, [F.WORD, "ON"]], [F.OPT, [F.WORD, "ON"]]])
    expect.equal("points", got, ["f1", "f1/omit:ON#1", "f1/written:ON#1", "f1/omit:ON#2", "f1/written:ON#2"])


def case_07_an_alternative_that_can_be_empty_is_a_default_and_is_omitted_too(expect):
    got = _ids([F.ALT, [F.WORD, "FIRST"], [F.OPTIONAL, "LAST"]])
    expect("the default is written and omitted", "f1/omit:LAST" in got and "f1/written:LAST" in got, str(got))


def case_08_a_catalog_that_does_not_match_its_digest_is_refused(expect):
    d = scratch_dir("points-")
    path = d / "catalog.json"
    catalog = {"edition": 1985, "rows": {"1985-FMT-X.1.1": [{"format": 1, "page": 1, "tree": [F.WORD, "STOP"],
                                                             "points": T.points_of("1985-FMT-X.1.1", 1, F.from_json([F.WORD, "STOP"]))}]}}
    path.write_text(T.dump(catalog), encoding="utf-8", newline="\n")
    expect.equal("a catalog as written loads", T.read_catalog(path)["rows"].keys(), catalog["rows"].keys())
    tampered = json.loads(path.read_text(encoding="utf-8"))
    tampered["rows"]["1985-FMT-X.1.1"][0]["points"][0]["id"] = "1985-FMT-X.1.1/f9"
    path.write_text(json.dumps(tampered), encoding="utf-8", newline="\n")
    try:
        T.read_catalog(path)
        expect("a changed point is refused", False, "no error")
    except T.CatalogError:
        expect("a changed point is refused", True)


def case_09_the_committed_catalog_is_what_the_transcription_yields(expect):
    built = T.build("85")
    expect("the file is the generated one", T.catalog_path("85").read_text(encoding="utf-8") == T.dump(built), "run points.py --edition 85 --write")


def case_10_every_fmt_row_of_the_1985_catalog_has_a_format_and_every_point_a_unique_id(expect):
    import inventory_view
    data = T.load("85")
    rows = {r["rule-id"] for r in inventory_view.inventory(1985) if r["kind"] == "FMT"}
    expect.equal("the rows", set(data["rows"]), rows)
    ids = [p["id"] for fmts in data["rows"].values() for f in fmts for p in f["points"]]
    expect.equal("no id twice", len(ids), len(set(ids)))


def case_11_a_figure_that_holds_two_formats_is_cut_at_its_labels_and_each_part_boxed(expect):
    rows = ["╔ <u>Format</u> <u>2</u>:     ╗", "║                  ║", "║ 66 a <u>RENAMES</u> b ║", "║                  ║",
            "║ <u>Format</u> <u>3:</u>     ║", "║ 88 c <u>VALUE</u> d ║", "╚                  ╝"]
    first, second = T.split_formats(rows)
    expect.equal("the first part is closed", [first[0][0], first[-1][0], first[-1][-1]], ["╔", "╚", "╝"])
    expect.equal("the first part ends before the label", [r for r in first if "Format" in r], [rows[0]])
    expect.equal("the second part opens on its label", [second[0][0], second[0][-1], "Format" in second[0]], ["╔", "╗", True])
    expect.equal("the second part keeps its rows", second[1:], rows[5:])
    expect.equal("a figure with one label is whole", T.split_formats(rows[:4] + rows[-1:]), [rows[:4] + rows[-1:]])


def case_12_the_data_description_entry_prints_66_and_88_as_formats_of_their_own(expect):
    data = T.load("85")["rows"]["1985-FMT-VI.5.3.2"]
    firsts = [F.from_json(f["tree"]).kids[0].text for f in data]
    expect.equal("one format each: level numbers 66 and 88 after the data entry's", firsts[1:], ["66", "88"])


def case_13_an_editions_catalog_is_named_by_its_year_and_an_unknown_edition_is_refused(expect):
    expect.equal("85 is 1985, 2002 is 2002", (T.year_of("85"), T.year_of("2002")), (1985, 2002))
    expect.equal("the catalog file is named by the year", T.catalog_path("2002").name, "format-points-2002.json")
    try:
        T.year_of("1999")
        expect("an edition the schema lacks is refused", False, "no error")
    except T.CatalogError:
        expect("an edition the schema lacks is refused", True)


def case_14_the_committed_2002_catalog_is_what_the_2002_transcription_yields(expect):
    import inventory_view
    expect("the file is the generated one", T.catalog_path("2002").read_text(encoding="utf-8") == T.dump(T.build("2002")),
           "run points.py --edition 2002 --write")
    data = T.load("2002")
    rows = {r["rule-id"] for r in inventory_view.inventory(2002) if r["kind"] == "FMT"}
    expect.equal("every 2002 FMT row has its formats", set(data["rows"]), rows)
    ids = [p["id"] for fmts in data["rows"].values() for f in fmts for p in f["points"]]
    expect.equal("no id twice", len(ids), len(set(ids)))
    expect.equal("the catalog names its year", data["edition"], 2002)


def case_15_a_pair_of_choice_indicators_in_a_brace_is_not_omittable_and_one_in_a_bracket_is(expect):
    """§2002:5.1.5.3: braces around choice indicators: one or more shall be specified; brackets: zero or more."""
    braced = F.Node(F.ALT, kids=[F.Node(F.WORD, "A"), F.Node(F.BAR, kids=[F.Node(F.WORD, "B"), F.Node(F.WORD, "C")])])
    expect("the brace's alternative of choice indicators is not nullable", not T.nullable(braced.kids[1]))
    expect("so the brace has no omit point for it", not any(p["event"] == "omit" for p in T.points_of("r", 1, braced)))
    bracketed = F.Node(F.OPT, kids=[braced.kids[1]])
    expect("a bracket around them is", T.nullable(bracketed))


def case_16_the_2002_stacked_line_and_column_pairs_are_two_alternatives_of_one_choice_indicator_pair(expect):
    """14.8.1.1 format 3: the AT bracket's two rows (`LINE NUMBER {..}` and `{COLUMN | COL} NUMBER {..}`) begin on one margin, the
    second with a brace glyph, so they are alternatives of the pair of choice indicators."""
    rows = {r: {f["format"]: f for f in fmts} for r, fmts in T.load("2002")["rows"].items()}
    tree = F.from_json(rows["2002-FMT-14.8.1.1"][3]["tree"])
    bars = [n for n in T.number(tree) if n.kind == F.BAR]
    expect.equal("both choice-indicator pairs hold two alternatives", [len(b.kids) for b in bars], [2, 2])
    expect("the COMMON, INITIAL, RECURSIVE pair holds COMMON beside the brace of the other two",
           [len(n.kids) for n in T.number(F.from_json(rows["2002-FMT-11.9.1"][1]["tree"])) if n.kind == F.BAR] == [2])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
