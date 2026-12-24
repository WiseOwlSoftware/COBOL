#!/usr/bin/env python3
"""Which coverage points a parse credits (DESIGN-conformance-suite.md section 3.4, decision 8; kb/Work PB6050): the matcher on
planted formats and token streams, the operand kinds, the frames of a row, the record's encoding, its inputs beside its points,
the loud failures of `unmet`, and two branches' records merging clean."""
import contextlib
import io
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/coverage.py
F = T.formats
P = T.points


def _credit(tree_json, tokens):
    """The point ids (after the row and format) a node's tokens credit on a planted format, [] when the format derives none."""
    tree = F.from_json(tree_json)
    pts = P.points_of("1985-FMT-X.1.1", 1, tree)
    m = T.Matcher(tree, tokens)
    if not m.credit():
        return []
    ids = {id(n): i for i, n in enumerate(P.number(tree))}
    got = {(ids[i], e) for i, e in m.events}
    return [p["id"].split("/", 1)[1] for p in pts if (p["node"], p["event"]) in got]


def _kw(*words):
    return [(w, "kw") for w in words]


ADD = [F.SEQ, [F.WORD, "ADD"], [F.OPERAND, "identifier"], [F.WORD, "TO"], [F.OPERAND, "identifier"], [F.OPT, [F.WORD, "ROUNDED"]]]


def case_01_a_bracket_left_out_credits_the_omission_and_written_the_other(expect):
    expect.equal("omitted", _credit(ADD, _kw("ADD") + [("", "id")] + _kw("TO") + [("", "id")]), ["f1", "f1/omit:ROUNDED"])
    expect.equal("written", _credit(ADD, _kw("ADD") + [("", "id")] + _kw("TO") + [("", "id")] + _kw("ROUNDED")), ["f1", "f1/written:ROUNDED"])


def case_02_a_node_the_format_does_not_derive_credits_nothing(expect):
    expect.equal("an unlisted word", _credit(ADD, _kw("ADD") + [("", "id")] + _kw("INTO") + [("", "id")]), [])
    expect.equal("text left over", _credit(ADD, _kw("ADD") + [("", "id")] + _kw("TO") + [("", "id")] + _kw("ROUNDED", "ROUNDED")), [])


def case_03_only_the_alternative_taken_is_credited(expect):
    tree = [F.SEQ, [F.WORD, "OPEN"], [F.ALT, [F.WORD, "INPUT"], [F.WORD, "OUTPUT"]], [F.OPERAND, "file-name"]]
    expect.equal("INPUT", _credit(tree, _kw("OPEN", "INPUT") + [("", "id")]), ["f1", "f1/written:INPUT"])


def case_04_a_portion_is_repeated_only_when_written_twice(expect):
    tree = [F.SEQ, [F.WORD, "GO"], [F.REP, [F.OPERAND, "procedure-name"]]]
    expect.equal("once", _credit(tree, _kw("GO") + [("", "id")]), ["f1"])
    expect.equal("twice", _credit(tree, _kw("GO") + [("", "id")] * 2), ["f1", "f1/rep:opnd:procedure-name"])


def case_05_choice_indicators_credit_one_alone_and_two_out_of_order(expect):
    tree = [F.SEQ, [F.WORD, "SET"], [F.BAR, [F.WORD, "A"], [F.WORD, "B"]]]
    expect.equal("one alone", _credit(tree, _kw("SET", "B")), ["f1", "f1/alone:B"])
    expect.equal("out of order", _credit(tree, _kw("SET", "B", "A")), ["f1", "f1/order:A+B"])


def case_06_an_optional_word_is_credited_by_its_presence_and_by_its_absence(expect):
    tree = [F.SEQ, [F.WORD, "MOVE"], [F.OPERAND, "identifier"], [F.OPTIONAL, "TO"], [F.OPERAND, "identifier"]]
    expect.equal("written", _credit(tree, _kw("MOVE") + [("", "id")] + _kw("TO") + [("", "id")]), ["f1", "f1/written:TO"])
    expect.equal("omitted", _credit(tree, _kw("MOVE") + [("", "id")] * 2), ["f1", "f1/omit:TO"])


def case_07_an_operand_is_one_item_of_its_kind(expect):
    ok = T.operand_ok
    expect("a user word is an identifier", ok("identifier", ("", "id")))
    expect("a literal is no identifier... but a compound reference is", ok("identifier", ("dataReference", "ph")) and not ok("literal", ("", "id")))
    expect("an integer is only an integer", ok("integer", ("", "int")) and not ok("integer", ("", "str")))
    expect("a nested statement is no operand", not ok("identifier", (T.STATEMENT, "ph")))
    expect("a figurative constant is a literal", ok("literal", ("ZERO", "kw")))
    expect("a division is its own placeholder", ok("data-division", ("dataDivision", "ph")) and not ok("data-division", ("", "id")))


def case_08_statements_nested_in_a_phrase_are_a_run_of_one_or_more(expect):
    tree = [F.SEQ, [F.WORD, "IF"], [F.OPERAND, "condition"], [F.OPERAND, "statement"], [F.OPT, [F.SEQ, [F.WORD, "ELSE"], [F.OPERAND, "statement"]]]]
    s = (T.STATEMENT, "ph")
    expect.equal("a branch of two statements", _credit(tree, _kw("IF") + [("condition", "ph"), s, s]), ["f1", "f1/omit:ELSE"])
    expect.equal("an ELSE", _credit(tree, _kw("IF") + [("condition", "ph"), s] + _kw("ELSE") + [s]), ["f1", "f1/written:ELSE"])


def case_09_the_period_and_the_comma_are_no_token(expect):
    expect("a period", T.token_of(".", "DOT") is None)
    expect("a comma", T.token_of(",", "COMMA") is None)
    expect.equal("a user word is erased unless a format prints it", (T.token_of("X", "IDENTIFIER"), T.token_of("COS", "IDENTIFIER", {"COS"})),
                 (("", "id"), ("COS", "id")))


def case_10_the_record_is_point_numbers_as_ranges(expect):
    expect.equal("encoded", T.encode([5, 3, 4, 9, 3, 12, 11]), "3-5,9,11-12")
    expect.equal("round trip", T.decode(T.encode([0, 1, 2, 7])), [0, 1, 2, 7])
    expect.equal("empty", (T.encode([]), T.decode("")), ("", []))


def case_10b_each_record_names_what_its_points_were_measured_from(expect):
    """A test's record carries its own inputs beside its points (RECORD_FIELDS), so two changes that record different tests
    write different files; a file of the old shape, or of any other, is refused and named."""
    import json
    import tempfile
    from pathlib import Path
    inputs = {"text": "t" * 12, "catalog": "c" * 12, "reading": "r" * 12}
    text = T.record_text("85", [7, 3, 4, 5], inputs)
    expect.equal("the one spelling: the edition's points as ranges, then the test's text, the catalog and the reading",
                 json.loads(text), {"85": {"points": "3-5,7", **inputs}})
    with tempfile.TemporaryDirectory() as d:
        (Path(d) / "t1.json").write_text(text, encoding="utf-8", newline="\n")
        expect.equal("read back by test id", T.read_entries("85", Path(d)), {"t1": {"points": "3-5,7", **inputs}})
        (Path(d) / "t2.json").write_text(json.dumps({"85": "3-5"}) + "\n", encoding="utf-8", newline="\n")
        (Path(d) / "t3.json").write_text(json.dumps({"85": {"points": "1", "text": "x"}}) + "\n", encoding="utf-8",
                                         newline="\n")
        try:
            T.read_entries("85", Path(d))
            expect("a record of another shape is refused", False, "no error")
        except RuntimeError as e:
            expect("a record of the old shape and one missing its inputs are refused, both named",
                   "2 points record(s)" in str(e) and "'t2'" in str(e) and "'t3'" in str(e), str(e))


def case_11_a_row_with_no_frame_fails_loudly_and_a_text_row_has_its_text_frame(expect):
    rules = T.grammar_rules()
    try:
        T.frames_of("1985-FMT-Z.9.9.2", "THE UNHEARD-OF PIECE", rules)
        expect("an unplaceable row is refused", False, "no error")
    except T.points.CatalogError:
        expect("an unplaceable row is refused", True)
    expect.equal("COPY is read from the text", T.frames_of("1985-FMT-XII.2.2", "THE COPY STATEMENT", rules), ["copyStatement"])
    expect.equal("a division header is its division's node", T.frames_of("1985-FMT-IV.6.2.3.1", "THE ENVIRONMENT DIVISION", rules),
                 ["environmentDivision"])
    expect.equal("MOVE is its statement", T.frames_of("1985-FMT-VI.6.19.2", "THE MOVE STATEMENT", rules), ["moveStatement"])
    expect.equal("a function", T.frames_of("1989-FMT-A.2.10.2", "THE COS FUNCTION", rules), ["functionCall"])


def case_12_every_row_of_the_committed_catalog_has_a_frame_the_grammar_has(expect):
    rules = T.grammar_rules()
    cat = T.Catalog(P.load("85"))
    expect("every frame is a grammar rule or a text frame", all(f in rules or f in T.TEXT_FRAMES for f in cat.frames),
           str(sorted(set(cat.frames) - rules - set(T.TEXT_FRAMES))))


def case_13_the_committed_catalog_credits_a_move_a_corresponding_move_and_a_function(expect):
    cat = T.Catalog(P.load("85"))
    move = cat.credit("moveStatement", _kw("MOVE") + [("", "id")] + _kw("TO") + [("", "id")])
    expect("MOVE format 1", "1985-FMT-VI.6.19.2/f1" in move and "1985-FMT-VI.6.19.2/f2" not in move, str(sorted(move)[:4]))
    corr = cat.credit("moveStatement", _kw("MOVE", "CORRESPONDING") + [("", "id")] + _kw("TO") + [("", "id")])
    expect("MOVE CORRESPONDING", "1985-FMT-VI.6.19.2/f2/written:CORRESPONDING" in corr, str(sorted(corr)[:4]))
    call = cat.credit("functionCall", [("FUNCTION", "kw"), ("COS", "id"), ("(", "kw"), ("arithmeticExpression", "ph"), (")", "kw")])
    expect("FUNCTION COS (x)", "1989-FMT-A.2.10.2/f1" in call, str(sorted(call)[:4]))


def case_14_a_file_description_credits_without_the_record_descriptions_after_it(expect):
    cat = T.Catalog(P.load("85"))
    toks = _kw("FD") + [("", "id")] + [("dataDescriptionEntry", "ph")] * 2
    got = cat.credit("fileDescriptionEntry", toks)
    expect("the sequential FD format", "1985-FMT-VII.3.2.2/f1" in got, str(sorted(got)[:3]))


def case_15_a_clause_is_credited_without_the_context_the_page_prints_before_it(expect):
    tree = F.from_json([F.SEQ, [F.OPERAND, "level-number"], [F.OPERAND, "data-name"], [F.WORD, "TO"], [F.OPERAND, "data-name"]])
    expect.equal("the context before the first required word is dropped", T.Catalog.without_context(tree).as_json(),
                 [F.SEQ, [F.WORD, "TO"], [F.OPERAND, "data-name"]])
    expect("a format that begins at its first word has none to drop", T.Catalog.without_context(F.from_json([F.SEQ, [F.WORD, "TO"], [F.OPERAND, "data-name"]])) is None)


def case_16_a_record_that_is_not_a_measure_of_the_tests_fails_loudly(expect):
    class Case:
        test_id = "t1"
        path = "none"
    saved = (T.accepted, T.read_entries)
    T.accepted = lambda edition: [Case()]
    T.read_entries = lambda edition: {}
    try:
        T.unmet("85")
        expect("a test with no record is refused", False, "no error")
    except RuntimeError as e:
        expect("a test with no record is refused", "no points record" in str(e), str(e))
    finally:
        T.accepted, T.read_entries = saved


def case_17_the_reading_digest_moves_with_the_mapping_and_the_matcher(expect):
    """A record measured under another row-to-frame mapping or matcher is stale: the mapping and the matcher's tables are
    this module's source text, which the digest holds (`measure_sources`), so an edit to any keyed module moves it."""
    cat = T.Catalog(P.load("85"))
    base = T.reading_digest(cat)
    real = T.measure_sources
    for module, edit in (("conformance-suite/harness/coverage.py", 'FRAME_OVERRIDES["Z.9.9.2"] = ["planted"]\n'),
                         ("conformance-suite/harness/formats.py", "# a format reading changed\n"),
                         ("conformance-suite/harness/cobol_text.py", "# the tokens changed\n")):
        T.measure_sources = lambda m=module, e=edit: {k: v + (e if k == m else "") for k, v in real().items()}
        try:
            expect(f"an edit to {module} moves the digest", T.reading_digest(cat) != base)
        finally:
            T.measure_sources = real
    expect.equal("restored, the digest is the same", T.reading_digest(cat), base)


def case_18_the_per_row_report_fails_loudly_on_a_stale_record(expect):
    """kb/Work PB6050 review R1-4: the report runs unmet's checks first, never printing a missing record as a measure."""
    class Case:
        test_id = "t1"
        path = "none"
    saved = (T.accepted, T.read_entries)
    T.accepted = lambda edition: [Case()]
    T.read_entries = lambda edition: {}
    try:
        T.report("85")
        expect("the report refuses a test with no record", False, "no error")
    except RuntimeError as e:
        expect("the report refuses a test with no record", "no points record" in str(e), str(e))
    finally:
        T.accepted, T.read_entries = saved


def case_19_the_check_refuses_a_missing_record_naming_every_test(expect):
    """kb/Work PB6563: the landing check and the gate audit are `check`: exit 1, and the message names every test, not a prefix."""
    class Case:
        def __init__(self, n):
            self.test_id = f"t{n}"
            self.path = "none"
    saved = (T.accepted, T.read_entries)
    T.accepted = lambda edition: [Case(n) for n in range(6)]
    T.read_entries = lambda edition: {}
    out = io.StringIO()
    try:
        with contextlib.redirect_stdout(out):
            rc = T.check("85")
    finally:
        T.accepted, T.read_entries = saved
    expect("a test with no record is exit 1", rc == 1, f"{rc}")
    expect("every one of six unrecorded tests is named", all(f"t{n}" in out.getvalue() for n in range(6)), out.getvalue())


class _Case:
    def __init__(self, n):
        self.test_id = f"t{n}"
        self.path = "none"


def case_20_the_check_names_every_changed_test_and_every_stale_point(expect):
    """kb/Work PB6566: the changed-test and the stale-point refusals name every test, never the first three. Each record
    names its own inputs, so a merge that brings in a test recorded under an older catalog is stale by that test's
    record, whatever the other records say (a catalog change and a new test, recorded on two branches and merged clean)."""
    tests = [_Case(n) for n in range(6)]
    want = {c.test_id: {"text": "new", "catalog": "c2", "reading": "r"} for c in tests}

    def entries(text: str, catalog: str, points: str = "") -> dict:
        return {c.test_id: {"points": points, "text": text, "catalog": catalog, "reading": "r"} for c in tests}

    saved = (T.accepted, T.read_entries, T.inputs_of)
    T.accepted = lambda edition: tests
    T.inputs_of = lambda cat, digest, ts: want
    try:
        def checked(planted: dict) -> tuple[int, str]:
            T.read_entries = lambda edition: planted
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                rc = T.check("85")
            return rc, out.getvalue()

        rc, said = checked(entries("old", "c2"))
        expect("six changed tests are exit 1, every one named", rc == 1 and all(f"'t{n}'" in said for n in range(6)), said)
        merged = {**entries("new", "c2"), "t3": {"points": "", "text": "new", "catalog": "c1", "reading": "r"}}
        rc, said = checked(merged)
        expect("a test whose record names the older catalog is stale, and only it is named, though every other record "
               "names the new one", rc == 1 and "'t3'" in said and "another catalog" in said
               and not any(f"'t{n}'" in said for n in (0, 1, 2, 4, 5)), said)
        rc, said = checked(entries("new", "c2", points="999999"))
        expect("six records naming point numbers the catalog lacks are exit 1, every one named",
               rc == 1 and "6 points record(s) name point numbers the catalog lacks" in said
               and all(f"'t{n}'" in said for n in range(6)), said)
        rc, said = checked(entries("new", "c2"))
        expect("records of every test's own text, the catalog and the reading are CURRENT", rc == 0 and "CURRENT" in said, said)
    finally:
        T.accepted, T.read_entries, T.inputs_of = saved


def case_21_verify_sees_a_parse_that_changed_under_an_unchanged_test(expect):
    """kb/Work PB6565: `check` reads the tests' text, never the parse; `verify` re-measures and names every test whose credit
    the parse changed, the text and the record untouched."""
    tests = [_Case(n) for n in range(4)]
    record = {"t0": set(), "t1": set(), "t2": set(), "t3": set()}
    saved = (T.accepted, T.read_record, T.check, T.measure, T.unproven)
    T.accepted = lambda edition: tests
    T.read_record = lambda edition: record
    T.check = lambda edition: 0
    T.unproven = lambda cat, data, credited, dll, edition: 0       # what no test credits is `reachable.prove`'s, its own case below
    try:
        T.measure = lambda cat, ts, dll, edition: dict(record)
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            rc = T.verify("85", None)
        expect("the same parse is CURRENT, exit 0", rc == 0 and "CURRENT" in out.getvalue(), (rc, out.getvalue()))
        T.measure = lambda cat, ts, dll, edition: {**record, "t1": {"p1"}, "t3": {"p2"}}
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            rc = T.verify("85", None)
        expect("a parse that credits other points is STALE, exit 1", rc == 1 and "STALE" in out.getvalue(), (rc, out.getvalue()))
        expect("every test whose credit differs is named, and no other",
               "['t1', 't3']" in out.getvalue(), out.getvalue())
        T.check = lambda edition: 1
        expect("a record check refuses is refused before any parse", T.verify("85", None) == 1)
    finally:
        T.accepted, T.read_record, T.check, T.measure, T.unproven = saved


def case_22_an_alternative_written_empty_and_an_omitted_bracket_credit_their_omissions(expect):
    """The format notation: `{ [a] | [b] }` written as a credits a alone, since the omission of b is the text that chose b and left it
    out (a different text); written as nothing it credits both; an omitted `[ { [x] | y } ]` omits x too."""
    alt = [F.SEQ, [F.WORD, "A"], [F.ALT, [F.OPT, [F.WORD, "X"]], [F.OPT, [F.WORD, "Y"]]]]
    expect.equal("the chosen optional is written, the unchosen one credits nothing", _credit(alt, _kw("A", "X")), ["f1", "f1/written:X"])
    expect.equal("neither chosen, both omitted", _credit(alt, _kw("A")), ["f1", "f1/omit:X", "f1/omit:Y"])
    block = [F.SEQ, [F.WORD, "BLOCK"], [F.OPERAND, "integer"], [F.ALT, [F.WORD, "RECORDS"], [F.OPTIONAL, "CHARACTERS"]]]
    expect.equal("BLOCK 3 RECORDS does not credit CHARACTERS left out", _credit(block, _kw("BLOCK") + [("", "int")] + _kw("RECORDS")),
                 ["f1", "f1/written:RECORDS"])
    expect.equal("BLOCK 3 does", _credit(block, _kw("BLOCK") + [("", "int")]), ["f1", "f1/omit:CHARACTERS"])
    inner = [F.SEQ, [F.WORD, "A"], [F.OPT, [F.ALT, [F.OPT, [F.WORD, "X"]], [F.WORD, "Y"]]]]
    expect.equal("an alternative inside an omitted bracket is omitted with it", _credit(inner, _kw("A")),
                 ["f1", "f1/omit:X+Y", "f1/omit:X"])


def case_23_a_nonnumeric_literal_is_spelled_as_its_format_prints_it(expect):
    expect.equal("quotation marks around each character", T.literal_characters([('"AB"', "STRINGLIT")]),
                 [('"', "kw"), ("", "id"), ("", "id"), ('"', "kw")])
    expect.equal("an apostrophe literal is spelled with apostrophes", T.literal_characters([("'AB'", "STRINGLIT")]),
                 [("'", "kw"), ("", "id"), ("", "id"), ("'", "kw")])
    expect.equal("a Boolean literal opens with its prefix", T.literal_characters([('B"01"', "BOOLLIT")]),
                 [('B"', "kw"), ("", "id"), ("", "id"), ('"', "kw")])
    expect.equal("a hexadecimal literal is its prefix, one sequence and the closing word", T.literal_characters([('X"41"', "HEXLIT")]),
                 [('X"', "kw"), ("", "id"), ("…\"", "kw")])
    expect.equal("a token that is no literal is none", T.literal_characters([("AB", "WORD")]), None)


def case_24_the_text_frames_read_copy_replace_and_comment_entries_from_the_source_text(expect):
    text = "\n".join(["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       AUTHOR. ME", "           AND YOU.",
                      "       DATE-COMPILED. TODAY.", "       PROCEDURE DIVISION.",
                      "           COPY ABC OF LIB REPLACING ==A== BY ==B==.", "           STOP RUN.", ""])
    keys = {"IDENTIFICATION", "DIVISION", "PROGRAM-ID", "AUTHOR", "DATE-COMPILED", "PROCEDURE", "STOP", "RUN"}
    nodes = dict(T.text_frames.nodes(text, "fixed", keys))
    expect.equal("COPY with qualification and REPLACING", nodes["copyStatement"],
                 [("COPY", "kw"), ("", "id"), ("OF", "kw"), ("", "id"), ("REPLACING", "kw"), ("pseudo-text", "ph"), ("BY", "kw"),
                  ("pseudo-text", "ph")])
    expect.equal("a DATE-COMPILED paragraph", nodes["dateCompiledParagraphText"], [("DATE-COMPILED", "kw"), ("commentEntry", "ph")])
    expect.equal("one comment-entry per entry line", [t for t in nodes["identificationDivisionText"] if t[0] == "commentEntry"],
                 [("commentEntry", "ph")] * 3)


def case_24a_the_comment_text_of_a_page_directive_is_one_operand(expect):
    """§2002:7.2.16.1: `>>PAGE [comment-text-1]`."""
    for text, tail in ((">>PAGE", []), (">>PAGE COPY OF THE CHAPTER", [("commentText", "ph")]), (">>PAGE PAGE", [("commentText", "ph")])):
        nodes = T.text_frames.nodes(text + "\nCONTINUE.", "free", {"PAGE", "COPY", "OF", "CONTINUE"})
        expect.equal(text, nodes[0], ("compilerDirective", [(">>", "kw"), ("PAGE", "kw"), *tail]))


def case_25_a_windowed_format_is_credited_inside_its_entry(expect):
    tree = F.from_json([F.SEQ, [F.WORD, "ACCESS"], [F.WORD, "MODE"], [F.OPT, [F.WORD, "KEY"]]])
    toks = _kw("SELECT", "ACCESS", "MODE", "KEY", "ASSIGN")
    got = T.Catalog.windows(tree, toks)
    expect.equal("the longest run that derives, from each first word", got, [_kw("ACCESS", "MODE", "KEY")])
    # The phrase written before the format's first word is not the phrase (§1985:VIII.2.4.3 SR5: "the RELATIVE KEY phrase within
    # the ACCESS MODE clause"; written first it is the 2002 clause, §2002:F.2 item 112): the window starts at ACCESS and leaves it out.
    first = T.Catalog.windows(tree, _kw("SELECT", "KEY", "ACCESS", "MODE", "ASSIGN"))
    expect.equal("a phrase written before the format's first word is outside every window", first, [_kw("ACCESS", "MODE")])


def case_25b_the_record_clause_depending_phrase_belongs_to_its_varying_alternative(expect):
    """Pages X-16 and XI-7 print `[DEPENDING ON data-name-1]` under `IS VARYING IN SIZE ...`: RECORD CONTAINS 2 CHARACTERS credits no
    DEPENDING point, RECORD IS VARYING IN SIZE credits its omission, and RECORD alone is no RECORD clause."""
    for key in [("1985-FMT-X.4.2.2", 1), ("1985-FMT-X.4.2.2", 2), ("1985-FMT-X.4.2.2", 3), ("1985-FMT-XI.3.2.2", 1)]:
        clause = next(k for k in T.formats.DECIDED_READINGS[key][1:] if k[0] == F.OPT and k[1][1] == [F.WORD, "RECORD"])
        expect.equal(f"{key}: the RECORD clause is the shared reading", clause, T.formats._record_clause())
    tree = T.formats._record_clause()[1]
    contains = _credit(tree, _kw("RECORD", "CONTAINS") + [("", "int")] + _kw("CHARACTERS"))
    expect("CONTAINS n CHARACTERS credits no DEPENDING point", bool(contains) and not any("DEPENDING" in p for p in contains), str(contains))
    varying = _credit(tree, _kw("RECORD", "IS", "VARYING"))
    expect("IS VARYING credits DEPENDING ON left out", "f1/omit:DEPENDING+ON" in varying, str(varying))
    expect.equal("RECORD alone derives nothing", _credit(tree, _kw("RECORD")), [])


def case_26_a_printed_misprint_reads_as_the_word_it_stands_for(expect):
    expect.equal("1S is IS (page VI-122 prints it)", T.formats.PRINTED_MISPRINTS, {"1S": "IS"})


def case_27_every_point_of_the_committed_catalog_is_reachable_and_a_planted_dead_point_is_named(expect):
    import reachable
    data = P.load("85")
    expect.equal("no point of the catalog is unreachable", reachable.unearnable(data), [])
    tree = [F.SEQ, [F.WORD, "A"], [F.OPT, [F.WORD, "B"]]]
    planted = {"rows": {"1985-FMT-X.1.1": [{"format": 1, "tree": tree, "points": [{"id": "1985-FMT-X.1.1/f9/omit:A", "node": 1, "event": "omit"}]}]}}
    expect("a point no derivation earns is named", bool(reachable.unearnable(planted)), str(reachable.unearnable(planted)))


def case_28_two_branches_recording_different_tests_merge_clean(expect):
    """Replays land attempt 001548 (2026-12-10T13:31:50Z): the branch recorded pb6963-pseudo-text-2-separator-space and main
    pb6965-reversed-line-delimited-85, under one catalog and one reading, and the two lines they added to one shared map of
    the tests' inputs conflicted. `record` on each side writes only its own test's file, so the two merge clean and each
    record reads back with its own inputs."""
    from scratch_repo import ScratchRepo, scratch_dir
    base, ours, theirs = "t-base", "pb6963-pseudo-text-2-separator-space", "pb6965-reversed-line-delimited-85"
    first = T.numbered(P.load("85"))[:3]
    credit = {base: {first[0]}, ours: {first[1]}, theirs: {first[1], first[2]}}
    repo = ScratchRepo.init(scratch_dir("coverage-merge-") / "repo")
    saved = (T.POINTS_DIR, T.accepted, T.measure, T.inputs_of, T.unproven)
    T.POINTS_DIR = repo.path / "points"
    T.unproven = lambda cat, data, credited, dll, edition: 0
    T.measure = lambda cat, tests, dll, edition: {c.test_id: credit[c.test_id] for c in tests}
    T.inputs_of = lambda cat, digest, tests: {c.test_id: {"text": f"text-{c.test_id}", "catalog": "c", "reading": "r"}
                                              for c in tests}

    def recorded(*ids: str) -> None:
        T.accepted = lambda edition: [type("Case", (), {"test_id": t, "path": "none"})() for t in ids]
        with contextlib.redirect_stdout(io.StringIO()):
            T.record("85", None)

    try:
        recorded(base)
        repo.commit("the base's record")
        repo.git("checkout", "-q", "-b", "branch")
        recorded(base, ours)
        repo.commit("the branch records its test")
        repo.git("checkout", "-q", "main")
        recorded(base, theirs)
        repo.commit("main records its test")
        merged = repo.run("merge", "--no-edit", "branch")
        expect("the two sides' records merge with no conflict", merged.returncode == 0, merged.stdout + merged.stderr)
        expect.equal("the merged tree holds each test's record with its own inputs and its own points",
                     T.read_entries("85", T.POINTS_DIR),
                     {t: {"points": T.encode(sorted(T.numbered(P.load("85")).index(p) for p in credit[t])),
                          "text": f"text-{t}", "catalog": "c", "reading": "r"} for t in (base, ours, theirs)})
    finally:
        T.POINTS_DIR, T.accepted, T.measure, T.inputs_of, T.unproven = saved


class _Cat:
    """A catalog stand-in for `measure`: one parse reading, no text frames, nothing credited."""
    parse_frames = ["statement"]
    frames: list = []
    keywords: set = set()

    @staticmethod
    def credit(rule, toks):
        return set()


def _measured(refused, translation_failures):
    """`measure` over tests t0..t2 where `refused` do not parse and WiseOwl's record names `translation_failures`; the error
    it raises, or the ids it credited."""
    tests = [_Case(n) for n in range(3)]
    saved = (T.read_parses, T.translation_failures)
    T.read_parses = lambda dll, ts, frames, operands, flat, edition: ((c, c.test_id not in refused, []) for c in ts)
    T.translation_failures = lambda edition: set(translation_failures)
    out = io.StringIO()
    try:
        with contextlib.redirect_stdout(out):
            return sorted(T.measure(_Cat, tests, None, "85"))
    except RuntimeError as e:
        return str(e)
    finally:
        T.read_parses, T.translation_failures = saved


def case_28b_the_key_holds_every_module_the_measure_imports_and_a_change_to_one_stales_the_record(expect):
    """A record measured before a matcher or format change read CURRENT when the change lay outside a hand-picked list of
    functions (the formats module, the crosswalk, the parse-dump reading). The key now holds the source of every module
    the measure imports at module level, found from the import statements."""
    import tempfile
    from pathlib import Path
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        (root / "start.py").write_text("import helper\nimport json\n\ndef audit():\n    import audited\n", encoding="utf-8", newline="\n")
        (root / "helper.py").write_text("from deeper import X\nimport catalog_reader\n", encoding="utf-8", newline="\n")
        (root / "deeper.py").write_text("X = 1\n", encoding="utf-8", newline="\n")
        (root / "audited.py").write_text("Y = 2\n", encoding="utf-8", newline="\n")
        outside = root / "outside"
        outside.mkdir()
        (outside / "catalog_reader.py").write_text("Z = 1\n", encoding="utf-8", newline="\n")
        saved = T.REPO
        T.REPO = root

        def key() -> dict:
            return T.measure_sources(root / "start.py", root, (outside,))
        try:
            before = key()
            expect.equal("the harness's module-level closure: the standard library, a module outside the harness and "
                         "function-level imports left out", sorted(before), ["deeper.py", "helper.py", "start.py"])
            (root / "audited.py").write_text("Y = 3\n", encoding="utf-8", newline="\n")
            expect.equal("a module imported inside a function does not move the key", key(), before)
            (outside / "catalog_reader.py").write_text("Z = 2\n", encoding="utf-8", newline="\n")
            expect.equal("a module outside the harness does not move the key", key(), before)
            (root / "deeper.py").write_text("X = 2\n", encoding="utf-8", newline="\n")
            expect("a change two imports deep moves the key", key() != before)
            (root / "deeper.py").write_bytes(b"X = 2\r\n")
            expect.equal("a CRLF checkout keys as LF", key()["deeper.py"], "X = 2\n")
            (outside / "deeper.py").write_text("X = 9\n", encoding="utf-8", newline="\n")
            try:
                key()
                expect("a harness module shadowed on the import path is refused", False)
            except RuntimeError as e:
                expect("a harness module shadowed on the import path is refused, naming both",
                       "outside/deeper.py shadows deeper.py" in str(e), str(e))
        finally:
            T.REPO = saved
    expect.equal("the measure's key is exactly the harness modules it is built from (no lint, no catalog builder outside "
                 "the harness, no console helper)", sorted(T.measure_sources()),
                 [f"conformance-suite/harness/{m}.py" for m in ("cobol_text", "coverage", "formats", "points", "text_frames")])


def case_29_a_test_wiseowl_cannot_parse_credits_nothing_only_with_a_failure_record_saying_so(expect):
    """kb/Work PB7195: an accepted test that does not parse is the failure `measure` names, unless WiseOwl's failure record
    holds that test's failure in translation; then it credits no points and the others are measured."""
    got = _measured({"t1"}, set())
    expect("an unparsed test with no failure record raises, naming it and the command",
           isinstance(got, str) and "'t1'" in got and "measurements.py record --compiler wiseowl" in got, str(got))
    expect.equal("an unparsed test with a failure record credits nothing and the rest are measured",
                 _measured({"t1"}, {"t1"}), ["t0", "t2"])
    got = _measured({"t1", "t2"}, {"t1"})
    expect("a record for one of two unparsed tests leaves the other named, and only it",
           isinstance(got, str) and "'t2'" in got and "'t1'" not in got, str(got))
    expect.equal("a failure record on a test that parses is no reason to skip it", _measured(set(), {"t1"}), ["t0", "t1", "t2"])


def case_30_a_missing_points_record_is_allowed_only_for_a_translation_failure(expect):
    """kb/Work PB7195: `unmet` and `check` accept an accepted test with no points record exactly when WiseOwl's failure record
    says the test fails in translation."""
    tests = [_Case(n) for n in range(3)]
    planted = {"t0": {"points": "", "text": "new", "catalog": "c", "reading": "r"},
               "t2": {"points": "", "text": "new", "catalog": "c", "reading": "r"}}
    want = {c.test_id: {"text": "new", "catalog": "c", "reading": "r"} for c in tests}
    saved = (T.accepted, T.read_entries, T.inputs_of, T.translation_failures)
    T.accepted = lambda edition: tests
    T.read_entries = lambda edition: planted
    T.inputs_of = lambda cat, digest, ts: {c.test_id: want[c.test_id] for c in ts}
    try:
        def checked(failures):
            T.translation_failures = lambda edition: set(failures)
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                rc = T.check("85")
            return rc, out.getvalue()

        rc, said = checked(set())
        expect("a test with no points record and no failure record is exit 1, named", rc == 1 and "'t1'" in said, said)
        rc, said = checked({"t0"})
        expect("a failure record on another test does not excuse it", rc == 1 and "'t1'" in said, said)
        rc, said = checked({"t1"})
        expect("a test WiseOwl fails to translate needs no points record", rc == 0 and "CURRENT" in said, said)
        planted["t2"] = {**planted["t2"], "text": "old"}
        rc, said = checked({"t1"})
        expect("a record of a changed test is still stale beside it", rc == 1 and "'t2'" in said and "'t1'" not in said, said)
    finally:
        T.accepted, T.read_entries, T.inputs_of, T.translation_failures = saved


def case_30_a_reference_modifier_is_one_operand_whatever_its_expressions(expect):
    """§1985:IV.4.3.8.4.2 prints `(leftmost-character-position:[length])`; a parse holds it as `( p : l )` with any expression."""
    tree = [F.SEQ, [F.OPERAND, "data-name"], [F.OPT, [F.OPERAND, "reference-modifier"]]]
    ref = [("", "id")]
    plain = ref + _kw("(") + [("", "int")] + _kw(":") + [("", "int")] + _kw(")")
    expect("written with both positions", "f1/written:opnd:reference-modifier" in _credit(tree, plain), str(_credit(tree, plain)))
    long = ref + _kw("(") + [("", "id")] + _kw("+") + [("", "int")] + _kw(":") + _kw(")")
    expect("an expression and no length", "f1/written:opnd:reference-modifier" in _credit(tree, long), str(_credit(tree, long)))
    expect.equal("a subscript is no reference modifier", _credit(tree, ref + _kw("(") + [("", "int")] + _kw(")")), [])
    expect.equal("nothing after the closing parenthesis", _credit(tree, plain + [("", "int")]), [])


def case_31_a_contained_program_is_a_source_program_operand_of_the_program_unit(expect):
    """§1985:X.2.3.1: `[source-program] ...` after the procedure division is a program the grammar holds as a `nestedProgram`."""
    expect("nestedProgram is an operand context", "nestedProgram" in T.OPERAND_RULES, "")
    tree = [F.SEQ, [F.OPERAND, "identification-division"], [F.REP, [F.OPT, [F.OPERAND, "source-program"]]]]
    toks = [("identificationDivision", "ph"), ("nestedProgram", "ph"), ("nestedProgram", "ph")]
    expect("two contained programs credit the repetition", "f1/rep:opnd:source-program" in _credit(tree, toks), str(_credit(tree, toks)))
    expect.equal("a program unit is not a contained program", _credit(tree, [("identificationDivision", "ph"), ("programUnit", "ph")]), [])


def case_32_a_format_that_begins_with_the_entrys_name_is_matched_against_the_entrys_head(expect):
    """§1985:VI.5.5.2: `{data-name-1 | FILLER}` and §1985:VI.5.10.2: `level-number {data-name-1 | FILLER} REDEFINES data-name-2` are the
    first words of the entry, which the grammar holds in the entry and not in a clause node."""
    name = [F.OPT, [F.ALT, [F.OPERAND, "data-name"], [F.OPTIONAL, "FILLER"]]]
    tree = F.from_json(name)
    expect.equal("a named entry: the run after the level number", T.Catalog.prefix(tree, [("", "int"), ("", "id"), ("PIC", "kw")], 1), [[("", "id")]])
    expect.equal("an unnamed entry: the empty run", T.Catalog.prefix(tree, [("", "int"), ("PIC", "kw")], 1), [[]])
    expect.equal("a FILLER entry", T.Catalog.prefix(tree, [("", "int"), ("FILLER", "kw"), ("PIC", "kw")], 1), [[("FILLER", "kw")]])
    redefines = F.from_json([F.SEQ, [F.OPERAND, "level-number"], name, [F.WORD, "REDEFINES"], [F.OPERAND, "data-name"]])
    toks = [("", "int"), ("", "id"), ("REDEFINES", "kw"), ("", "id"), ("PIC", "kw")]
    expect.equal("the head up to the clause's last operand", T.Catalog.prefix(redefines, toks, 0), [toks[:4]])
    expect.equal("an entry with no such clause has no head", T.Catalog.prefix(redefines, [("", "int"), ("", "id"), ("PIC", "kw")], 0), [])
    cat = T.Catalog(P.load("85"))
    got = cat.credit("dataDescriptionEntry", [("", "int"), ("", "id"), ("REDEFINES", "kw"), ("", "id"), ("PIC", "kw"), ("", "int")])
    expect("a REDEFINES entry credits the clause's format", "1985-FMT-VI.5.10.2/f1" in got, str(sorted(got)[:3]))
    omitted = cat.credit("dataDescriptionEntry", [("", "int"), ("PIC", "kw"), ("", "int")])
    expect("an entry with no name credits the omission of FILLER", any(p.startswith("1985-FMT-VI.5.5.2/f1/omit:FILLER") for p in omitted), str(sorted(omitted)[:3]))


def case_33_a_witness_is_source_text_set_in_the_shell_of_its_frame(expect):
    import reachable as R
    toks = [("MOVE", "kw"), ("dataReference", "ph"), ("TO", "kw"), ("", "id"), ("", "int"), ("", "str"), ("<statement>", "ph")]
    expect.equal("the words", R.render(toks), 'MOVE Q1 TO Q1 1 "S" CONTINUE')
    source = R.program(["searchStatement"], toks[:4])
    expect("a statement sits in a paragraph of the Procedure Division", "PROCEDURE DIVISION.\nP1.\nMOVE Q1 TO Q1\n.\n" in source, source)
    expect("an entry's head is set between its lead and its tail", "1 Q1 PIC X\n" in R.program(["dataDescriptionEntry"], [("", "id")], "1", "PIC X"), "")
    try:
        R.program(["usingClause"], toks)
        expect("a frame with no shell is named", False, "no error")
    except R.NoShell as e:
        expect("a frame with no shell is named", "usingClause" in str(e), str(e))
    try:
        R.render([("mystery", "ph")])
        expect("a placeholder with no source is named", False, "no error")
    except R.NoShell as e:
        expect("a placeholder with no source is named", "mystery" in str(e), str(e))


def case_34_an_owed_point_whose_witness_is_no_program_is_named_and_an_argued_row_is_left_to_its_argument(expect):
    """A text the matcher credits is not a program: `<int> OCCURS <int> OCCURS <int> TO <int> DEPENDING <id>` was reachable and no
    COBOL. `prove` asks the compiler, and here a compiler that refuses the witness."""
    import reachable as R
    tree = [F.SEQ, [F.WORD, "SEND"], [F.OPERAND, "cd-name"], [F.OPT, [F.WORD, "FROM"]]]
    pts = P.points_of("1985-FMT-XIV.3.6.2", 1, F.from_json(tree))
    other = P.points_of("1985-FMT-VI.6.12.2", 1, F.from_json(tree))
    data = {"rows": {"1985-FMT-XIV.3.6.2": [{"format": 1, "tree": tree, "points": pts}],
                     "1985-FMT-VI.6.12.2": [{"format": 1, "tree": tree, "points": other}]}}
    cat = type("Cat", (), {"by_rule": {"sendStatement": [0], "enterStatement": [1]},
                           "formats": [("1985-FMT-XIV.3.6.2",), ("1985-FMT-VI.6.12.2",)]})()
    saved = R.coverage.parse_credit
    try:
        R.coverage.parse_credit = lambda c, cases, dll, edition: ({}, [x.test_id for x in cases], 0)
        got = R.prove(cat, data, {p["id"] for p in pts} | {p["id"] for p in other}, None, "85")
        expect.equal("every owed point of the unargued row is named", sorted(g.split(": ")[0] for g in got), sorted(p["id"] for p in pts))
        expect("each says the witness does not parse", all("does not parse" in g for g in got), str(got))
        R.coverage.parse_credit = lambda c, cases, dll, edition: ({x.test_id: {x.test_id} for x in cases}, [], 0)
        expect.equal("a witness that parses and credits its point is accepted", R.prove(cat, data, {pts[0]["id"]}, None, "85"), [])
        R.coverage.parse_credit = lambda c, cases, dll, edition: ({x.test_id: set() for x in cases}, [], 0)
        got = R.prove(cat, data, {pts[0]["id"]}, None, "85")
        expect("a witness that parses and credits nothing is named", len(got) == 1 and "does not credit" in got[0], str(got))
    finally:
        R.coverage.parse_credit = saved
    expect("what is argued carries the rule that argues it", all(R.RULE.match(why) for why in R.ARGUED.values()), str(R.ARGUED))


def case_35_an_argued_point_leaves_the_owed_count_only_with_an_upheld_record_that_cites_its_rule(expect):
    """`reachable.upheld`: the record's verdict, its citation of the row's rule, the row and the point it names."""
    import json
    import tempfile
    from pathlib import Path
    import reachable as R
    row = "1985-FMT-VI.6.12.2"
    other = "1985-FMT-XII.2.2"
    data = {"edition": 1985, "rows": {row: [{"format": 1, "tree": [F.WORD, "ENTER"], "points": [{"id": f"{row}/f1"}, {"id": f"{row}/f1/omit:x"}]}],
                                      other: [{"format": 1, "tree": [F.WORD, "COPY"], "points": [{"id": f"{other}/f1"}]}]}}
    rule = R.RULE.match(R.ARGUED[row]).group()

    def ruled(*records):
        with tempfile.TemporaryDirectory(prefix="refutations-") as tmp:
            (Path(tmp) / "r.jsonl").write_text("".join(json.dumps(r) + "\n" for r in records), encoding="utf-8", newline="\n")
            try:
                return sorted(R.upheld(data, Path(tmp)))
            except RuntimeError as e:
                return str(e)
    good = {"row": row, "point-id": f"{row}/f1", "verdict": "UPHELD", "citations": [f'{rule} "text" (OK)']}
    with tempfile.TemporaryDirectory(prefix="refutations-") as empty:
        expect.equal("an argued point with no record stays owed", R.upheld(data, Path(empty)), set())
    expect.equal("an UPHELD record that cites the rule excludes its point and no other", ruled(good), [f"{row}/f1"])
    expect.equal("an OVERTURNED record excludes nothing", ruled({**good, "verdict": "OVERTURNED"}), [])
    expect.equal("an UPHELD record that cites another rule excludes nothing", ruled({**good, "citations": ['§1985:VI.6.12.3 SR1 "x" (OK)']}), [])
    expect.equal("a rule that only begins like the cited one is another rule", ruled({**good, "citations": [rule + '.1 "x" (OK)']}), [])
    expect("a record of a point no one argues fails loudly", "does not argue" in str(ruled({**good, "row": other, "point-id": f"{other}/f1"})), "")
    expect("a record of a point of another row fails loudly", "is no point of" in str(ruled({**good, "row": other})), "")
    expect("a record of a point the row lacks fails loudly", "is no point of" in str(ruled({**good, "point-id": f"{row}/f1/nope"})), "")
    expect("a line that is no record fails loudly", "not a refuter record" in str(ruled({"row": row})), "")


def case_35b_a_point_argued_by_its_own_id_is_ruled_alone_and_a_2002_rule_is_a_rule(expect):
    """`ARGUED` keys a row or one point; the rule a ruling cites is of the edition the point's row belongs to."""
    import json
    import tempfile
    from pathlib import Path
    import reachable as R
    row = "2002-FMT-13.16.37.1"
    argued, other = f"{row}/f1/omit:LINE+LINES+COLS", f"{row}/f1"
    data = {"edition": 2002, "rows": {row: [{"format": 1, "tree": [F.WORD, "PAGE"], "points": [{"id": other}, {"id": argued}]}]}}
    rule = R.RULE.match(R.ARGUED[argued]).group()
    expect.equal("a 2002 rule is read as a rule", rule, "§2002:13.16.37.2")
    expect.equal("the point argues itself and its row does not", (R.argued_for(row, argued) is not None, R.argued_for(row, other)), (True, None))

    def ruled(point):
        with tempfile.TemporaryDirectory(prefix="refutations-") as tmp:
            record = {"row": row, "point-id": point, "verdict": "UPHELD", "citations": [f'{rule} SR2 "x" (OK)']}
            (Path(tmp) / "r.jsonl").write_text(json.dumps(record) + "\n", encoding="utf-8", newline="\n")
            try:
                return sorted(R.upheld(data, Path(tmp)))
            except RuntimeError as e:
                return str(e)
    expect.equal("an UPHELD record excludes the argued point", ruled(argued), [argued])
    expect("a record of a sibling point the entry does not argue fails loudly", "does not argue" in str(ruled(other)), str(ruled(other)))


def case_35c_a_point_unshown_is_no_catalog_error_while_it_stays_unshown_and_is_one_when_shown(expect):
    """`reachable.prove` and `UNSHOWN`: a listed point whose witness fails is excused; one a witness now shows is named for deletion."""
    import reachable as R
    row = "2002-FMT-99.9.9"
    pid = f"{row}/f1"
    tree = [F.SEQ, [F.WORD, "ENTER"]]
    points = [{"id": pid, "event": "format", "node": 0}]
    data = {"edition": 2002, "rows": {row: [{"format": 1, "tree": tree, "points": points}]}}
    cat = type("C", (), {"by_rule": {"dataDivision": [0]}, "formats": [(row, 1, F.from_json(tree), points)]})()
    saved, saved_unshown = R.coverage.parse_credit, dict(R.UNSHOWN)
    try:
        R.UNSHOWN.clear()
        R.UNSHOWN[pid] = "why"
        R.coverage.parse_credit = lambda c, cases, dll, edition: ({}, [x.test_id for x in cases], 0)
        expect.equal("an unshown point whose witness is refused is excused", R.prove(cat, data, {pid}, None, "2002"), [])
        R.coverage.parse_credit = lambda c, cases, dll, edition: ({x.test_id: {pid} for x in cases}, [], 0)
        got = R.prove(cat, data, {pid}, None, "2002")
        expect("an unshown point whose witness now credits is named for deletion", len(got) == 1 and "delete the entry" in got[0], str(got))
    finally:
        R.coverage.parse_credit = saved
        R.UNSHOWN.clear()
        R.UNSHOWN.update(saved_unshown)


def case_36_the_2002_catalog_is_framed_row_by_row_and_a_row_without_a_frame_is_refused(expect):
    """`frames_of` at 2002: the intrinsic-function clauses are function calls, a subject names its grammar rule in any case, and a row no frame carries is an error at either edition."""
    rules = T.grammar_rules()
    expect.equal("a 2002 function clause is a function call", T.frames_of("2002-FMT-15.6.1", "ABS function", rules), ["functionCall"])
    expect.equal("so is a 1989 amendment function", T.frames_of("1989-FMT-A.2.10.2", "THE COS FUNCTION", rules), ["functionCall"])
    expect.equal("a 2002 statement is its subject in camel case", T.frames_of("2002-FMT-14.8.2.1", "ADD statement", rules), ["addStatement"])
    expect.equal("a 1985 subject is read as before", T.frames_of("1985-FMT-VI.6.2.2", "THE ADD STATEMENT", rules), ["addStatement"])
    try:
        T.frames_of("1985-FMT-ZZ.9.9.9", "Something unframed", rules)
        expect("a 1985 row no frame carries is an error", False, "no error")
    except T.points.CatalogError:
        expect("a 1985 row no frame carries is an error", True)
    data = T.points.load("2002")
    expect("and the Catalog builds, each row framed", bool(T.Catalog(data).formats))


def case_37_a_test_accepted_at_two_editions_keeps_both_records_through_a_record(expect):
    import json
    import tempfile
    from pathlib import Path
    inputs = {"text": "t", "catalog": "c", "reading": "r"}
    with tempfile.TemporaryDirectory(prefix="points-") as tmp:
        path = Path(tmp) / "x.json"
        path.write_text(T.record_text("85", [1, 2, 3], inputs), encoding="utf-8", newline="\n")
        held = T.held_records(path)
        path.write_text(T.record_text("2002", [7], inputs, held), encoding="utf-8", newline="\n")
        both = json.loads(path.read_text(encoding="utf-8"))
        expect.equal("both editions are in the file, in the order they were recorded", list(both), ["85", "2002"])
        expect.equal("the 85 record is untouched", both["85"]["points"], "1-3")
        path.write_text(T.record_text("85", [1, 2, 3], inputs, T.held_records(path)), encoding="utf-8", newline="\n")
        expect.equal("a re-record of one edition keeps its place and the other's value", json.loads(path.read_text(encoding="utf-8")), both)
        expect.equal("a file of no record reads as empty", T.held_records(Path(tmp) / "none.json"), {})


def case_38_a_refuter_record_of_another_editions_row_is_that_editions_to_read(expect):
    import json
    import tempfile
    from pathlib import Path
    import reachable as R
    row = "1985-FMT-VI.6.12.2"
    record = {"row": row, "point-id": f"{row}/f1", "verdict": "UPHELD", "citations": [R.RULE.match(R.ARGUED[row]).group() + ' "x" (OK)']}
    with tempfile.TemporaryDirectory(prefix="refutations-") as tmp:
        (Path(tmp) / "r.jsonl").write_text(json.dumps(record) + "\n", encoding="utf-8", newline="\n")
        expect.equal("the 2002 catalog reads no ruling on a 1985 row", R.upheld({"edition": 2002, "rows": {}}, Path(tmp)), set())


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
