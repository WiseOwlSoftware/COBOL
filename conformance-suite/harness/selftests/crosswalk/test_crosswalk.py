#!/usr/bin/env python3
"""The NIST-85 crosswalk on planted programs and a planted catalog (DESIGN-conformance-suite.md section 6.3, kb/Work PB6049):
the units a program holds, the reference in effect at each, the reference's tokens, the mechanical map (mapped, ambiguous,
unmapped, excluded), the flag units, the audit of the files and the NIST term."""
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/crosswalk.py


def _row(locator, kind, ordinal, subject, folio="VI-1", status="normal", rid=None):
    return {"rule-id": rid or f"1985-{kind}-{locator}-{ordinal}", "locator": locator, "kind": kind, "ordinal": ordinal,
            "subject": subject, "folio": folio, "status": status, "document": "X3.23-1985"}


def _catalog():
    rows = [_row("VI.6.20.2", "FMT", None, "THE MULTIPLY STATEMENT", rid="1985-FMT-VI.6.20.2"),
            _row("VI.6.20.4", "GR", 1, "THE MULTIPLY STATEMENT"), _row("VI.6.20.4", "GR", 2, "THE MULTIPLY STATEMENT"),
            _row("VI.6.19.4", "GR", 1, "THE MOVE STATEMENT"), _row("VI.6.19.4", "GR", 2, "THE MOVE STATEMENT"),
            _row("VI.5.12.4", "GR", 1, "THE SIGN CLAUSE"), _row("VI.5.12.4", "GR", 2, "THE SIGN CLAUSE"),
            _row("VI.6.7.1", "GR", 1, "THE ALTER STATEMENT", status="obsolete: C.1(10)", rid="1985-GR-VI.6.7.1-p1"),
            _row("VI.4.4.1", "GR", 1, "THE OBJECT-COMPUTER PARAGRAPH", status="obsolete: C.1(4)", rid="1985-GR-VI.4.4.1-p1"),
            _row("VI.6.12.1", "GR", 1, "THE ENTER STATEMENT", status="obsolete: C.1(13)", rid="1985-GR-VI.6.12.1-p1"),
            _row("VI.6.12.4", "GR", 1, "THE ENTER STATEMENT", status="obsolete: C.1(13)"),
            _row("A.2.22", "GR", 1, "LOWER-CASE", folio="A-51")]
    return T.Catalog(rows)


def _line(n, text, indicator=" "):
    return f"{n * 100:06d}{indicator}{text}".ljust(72) + "NC1014.2"


def _program(*lines):
    return "\n".join(_line(i, t, "*" if t.startswith("*") else " ") if not t.startswith("*") else
                     _line(i, t[1:], "*") for i, t in enumerate(lines, 1))


#: a corpus of no other program: a planted file is read whole
_ALONE: frozenset[str] = frozenset()


def _parse(text):
    return T.parse_program("X", text, _ALONE)


def case_01_a_program_holds_one_unit_per_distinct_paragraph_name_with_the_references_in_effect(expect):
    text = _program(
        'MOVE "MULTIPLY BY" TO FEATURE.', 'MOVE "VI-106 6.19.4 GR1" TO ANSI-REFERENCE.',
        'MPY-TEST-F1-1.', 'MOVE "MPY-TEST-F1-1 " TO PAR-NAME.', 'MPY-TEST-F1-1-0.',
        '*MOVE "NOT-A-UNIT" TO PAR-NAME.',
        'MOVE "VI-42 5.12.4" TO ANSI-REFERENCE.', 'MOVE "SIGN" TO FEATURE.',
        'MOVE "MPY-TEST-F1-1" TO PAR-NAME.', 'MOVE "TWO" TO FEATURE, PAR-NAME.',
        'IF REC-CT EQUAL TO ZERO MOVE SPACE TO PAR-NAME.', 'MOVE TAB-LOC TO PAR-NAME.')
    prog = _parse(text)
    expect.equal("a name once, the trailing blank trimmed, a commented move no unit and a SPACE reset no unit",
                 list(prog.units), ["MPY-TEST-F1-1", "TWO"])
    expect.equal("the first move's lines, feature and reference", prog.units["MPY-TEST-F1-1"], ([4, 9], "MULTIPLY BY", "VI-106 6.19.4 GR1"))
    expect.equal("the reference and feature in effect at a later unit", prog.units["TWO"], ([10], "TWO", "VI-42 5.12.4"))
    expect.equal("a PAR-NAME move naming no literal is listed, not dropped", prog.unenumerated, [(12, "MOVE TAB-LOC TO PAR-NAME")])


def case_02_a_unit_before_any_reference_has_none(expect):
    prog = _parse(_program('MOVE "A-TEST" TO PAR-NAME.'))
    expect.equal("no reference", prog.units["A-TEST"], ([1], "", None))


def case_03_a_flag_comment_is_a_unit_of_the_statement_it_follows(expect):
    text = _program("AUTHOR. SOMEONE.", "*Message expected for above statement: OBSOLETE",
                    "ALTER A TO B.", "*MESSAGE EXPECTED FOR ABOVE STATEMENT: NON-CONFORMING STANDARD",
                    "*Message expected for following statement: NON-CONFORMING", "STOP RUN.")
    expect.equal("each flag is a unit: its line, its kind, the statement flagged",
                 _parse(text).flags,
                 [(2, "OBSOLETE", "AUTHOR SOMEONE"), (4, "NON-CONFORMING", "ALTER A TO B"), (5, "NON-CONFORMING", "")])


def case_04_a_reference_is_read_as_page_and_section_tokens(expect):
    def tokens(ref):
        return [(c.roman, c.page, c.section, c.rules) for c in T.parse_reference(ref)]
    expect.equal("page, section and rule", tokens("VI-106 6.19.4 GR1"), [("VI", 106, "6.19.4", [1])])
    expect.equal("a digit typed for a letter of the numeral", tokens("V1-89 6.15.4 GR2"), [("VI", 89, "6.15.4", [2])])
    expect.equal("a range of rules", tokens("V1-71 6.5.4 GR1-5"), [("VI", 71, "6.5.4", [1, 2, 3, 4, 5])])
    expect.equal("a parenthesised rule number", tokens("VII-51,4.6.4(5)"), [("VII", 51, "4.6.4", [5])])
    expect.equal("a second section after a slash", tokens("VI-89 6.15.3/4"),
                 [("VI", 89, "6.15.3", []), ("VI", None, "6.15.4", [])])
    expect.equal("a page alone and an annex section", tokens("VI-31"), [("VI", 31, None, [])])
    expect.equal("an annex reference", tokens("See ref. A-65 2.65"), [("A", 65, "2.65", [])])
    expect.equal("a reference naming nothing", tokens("FILE STATUS"), [])
    expect.equal("a list of rules, a lettered sub-rule its rule", (tokens("V1-74 6.6.4 GR1,2"), tokens("VI-132 6.24.4 GR9, 10"),
                 tokens("VII-31 3.8.4 GR 5 & 5B"), tokens("V1-56 6.3.1.2(3,4)")),
                 ([("VI", 74, "6.6.4", [1, 2])], [("VI", 132, "6.24.4", [9, 10])], [("VII", 31, "3.8.4", [5])],
                  [("VI", 56, "6.3.1.2", [3, 4])]))
    expect.equal("a list stops at the next section", tokens("VI-88 6.14.3 SR3, 6.14.4 GR2"),
                 [("VI", 88, "6.14.3", [3]), ("VI", None, "6.14.4", [2])])
    expect.equal("a syntax rule is read, with its kind", [(c.section, c.rules, c.kind) for c in
                 T.parse_reference("XII-6 3.3 (SR5&6) AND XII-8 3.4(GR11)")],
                 [("3.3", [5, 6], "SR"), ("3.4", [11], "GR")])
    expect.equal("a parenthesised number names no kind", [c.kind for c in T.parse_reference("VII-51,4.6.4(5)")], [None])


def case_05_a_unit_maps_to_its_rows_only_when_the_reference_and_its_words_agree(expect):
    catalog = _catalog()
    mapped = T.map_unit(catalog, "SIGN-TEST-1", [4], "SIGN", "VI-42 5.12.4 GR2")
    expect.equal("the rule it names, the section's subject naming the unit",
                 (mapped["disposition"], mapped["rows"]), ("rows", ["1985-GR-VI.5.12.4-2"]))
    keyed = T.map_unit(catalog, "SIGN-TEST-F1-1", [4], "SIGN", "VI-42 5.12.4 GR2")
    expect.equal("a format-keyed name keeps its format", keyed.get("format"), 1)
    fmt = T.map_unit(catalog, "MPY-TEST-F1-1", [4], "MULTIPLY BY", "VI-106 6.19.4 GR1")
    expect.equal("a format-keyed name adds the statement's FMT row, at the held text's number",
                 fmt["rows"], ["1985-GR-VI.6.20.4-1", "1985-FMT-VI.6.20.2"])
    section_only = T.map_unit(catalog, "SIGN-TEST-2", [4], "SIGN", "VI-42 5.12.4")
    expect.equal("a section with no rule named is ambiguous: every row of it is a candidate",
                 (section_only["disposition"], section_only["resolution"], section_only["literal"]),
                 ("open", "ambiguous", ["1985-GR-VI.5.12.4-1", "1985-GR-VI.5.12.4-2"]))


def case_06_nists_numbering_of_the_nucleus_statements_is_carried_to_the_held_texts(expect):
    def section(ref):
        return [T.held(c).locator for c in T.parse_reference(ref)]
    expect.equal("NIST's 6.12 (EVALUATE, no ENTER before it) is the held 6.13, its rules kept",
                 [(T.held(c).locator, T.held(c).rules, T.held(c).page) for c in T.parse_reference("VI-87 6.12.4 GR2")],
                 [("VI.6.13.4", [2], 87)])
    expect.equal("a section below ENTER keeps its number", section("VI-81 6.11.4 GR1"), ["VI.6.11.4"])
    expect.equal("a whole section and a two-digit one move", section("VI-140 6.26 VI-95 6.17.3/4"),
                 ["VI.6.27", "VI.6.18.3", "VI.6.18.4"])
    expect.equal("another chapter's section 6 and chapter VI's section 5 keep theirs",
                 section("IV-41 6.14.2 VI-42 5.12.4"), ["IV.6.14.2", "VI.5.12.4"])
    expect.equal("a page alone has no section to move", section("VI-31"), [None])
    unit = T.map_unit(_catalog(), "MPY-TEST-F1-1", [4], "MULTIPLY BY", "VI-106 6.19.4 GR1")
    expect.equal("NIST's MULTIPLY 6.19.4 resolves to the held MULTIPLY, whose subject names the unit: mapped",
                 (unit["disposition"], unit["rows"]), ("rows", ["1985-GR-VI.6.20.4-1", "1985-FMT-VI.6.20.2"]))


def case_06b_a_held_section_the_words_do_not_name_is_never_believed_but_offers_the_section_they_name(expect):
    unit = T.map_unit(_catalog(), "MPY-TEST-F1-1", [4], "MULTIPLY BY", "VI-106 6.18.4 GR1")
    expect.equal("NIST's 6.18.4 is the held MOVE: a word of the unit does not agree, so the unit stays open",
                 (unit["disposition"], unit["resolution"], unit["literal"], unit["literal-agrees"]),
                 ("open", "ambiguous", ["1985-GR-VI.6.19.4-1"], False))
    expect.equal("MULTIPLY is the one section of the chapter whose subject names the unit: its rule 1 is offered",
                 unit["by-name"], ["1985-GR-VI.6.20.4-1"])
    kinded = T.map_unit(_catalog(), "MPY-TEST-9", [4], "MULTIPLY BY", "VI-106 6.18.2 GR2")
    expect.equal("the by-name offer reads a kinded rule as the map does: the named section's GR2",
                 kinded["by-name"], ["1985-GR-VI.6.20.4-2"])


def case_06c_a_kinded_rule_on_another_kinds_subsection_names_that_statements_rule(expect):
    catalog = _catalog()
    unit = T.map_unit(catalog, "MPY-TEST-7", [4], "MULTIPLY BY", "VI-106 6.19.2 GR2")
    expect.equal("NIST's `6.19.2 GR2` (a format subsection, a general rule) is the held MULTIPLY's GR2: mapped",
                 (unit["disposition"], unit["rows"]), ("rows", ["1985-GR-VI.6.20.4-2"]))
    missing = T.map_unit(catalog, "MPY-TEST-8", [4], "MULTIPLY BY", "VI-106 6.19.2 GR9")
    expect.equal("a rule the statement lacks is no exact cite: the cited subsection's rows stay the literal",
                 (missing["disposition"], missing["literal"]), ("open", ["1985-FMT-VI.6.20.2"]))
    sr = T.map_unit(catalog, "SIGN-TEST-3", [4], "SIGN", "VI-42 5.12.4 SR1")
    expect.equal("a syntax rule on a general-rules subsection names the clause's SR, absent here: open",
                 sr["disposition"], "open")


def case_07_a_unit_with_no_usable_reference_is_unmapped(expect):
    catalog = _catalog()
    for ref in (None, "FILE STATUS", "VI-943"):
        unit = T.map_unit(catalog, "X-TEST", [1], "UNRELATED", ref)
        expect.equal(f"reference {ref!r}", (unit["disposition"], unit["resolution"]), ("open", "unmapped"))


def case_08_an_annex_section_unit_agrees_by_its_function_name(expect):
    unit = T.map_unit(_catalog(), "F-LOWCASE-04", [1], "LOWER-CASE Function", "See ref. A-51 2.22")
    expect.equal("one row at the section and its subject names the function", (unit["disposition"], unit["rows"]),
                 ("rows", ["1985-GR-A.2.22-1"]))


def case_09_a_flag_maps_through_its_appendix_c1_item(expect):
    catalog = _catalog()
    one = T.map_flag(catalog, 5, "OBSOLETE", "OBJECT-COMPUTER. MEMORY SIZE 100 CHARACTERS", False)
    expect.equal("an element whose item marks one row maps to it", (one["disposition"], one["rows"], one["element"]),
                 ("rows", ["1985-GR-VI.4.4.1-p1"], "C.1(4)"))
    many = T.map_flag(catalog, 6, "OBSOLETE", "ENTER COBOL", False)
    expect.equal("an element whose item marks several is ambiguous", (many["disposition"], many["resolution"]),
                 ("open", "ambiguous"))
    expect.equal("with every row as a candidate", many["candidates"], ["1985-GR-VI.6.12.1-p1", "1985-GR-VI.6.12.4-1"])
    none = T.map_flag(catalog, 7, "OBSOLETE", "SOMETHING ELSE", False)
    expect.equal("a statement naming no element is unmapped", (none["disposition"], none["resolution"], none["element"]),
                 ("open", "unmapped", None))
    fips = T.map_flag(catalog, 8, "NON-CONFORMING", "STOP RUN", True)
    expect.equal("a FIPS flag is excluded with its reason", (fips["disposition"], fips["reason"]), ("excluded", "fips-pub-21-1"))


def case_10_a_fips_program_holds_only_excluded_flag_units(expect):
    text = _program("STOP RUN.", "*MESSAGE EXPECTED FOR ABOVE STATEMENT: NON-CONFORMING STANDARD")
    obj = T.build_program(_catalog(), "FIPS1", text, _ALONE)
    expect.equal("one excluded unit", [(u["unit"], u["disposition"]) for u in obj["units"]], [("NON-CONFORMING@2", "excluded")])


def _world(programs):
    directory = scratch_dir("crosswalk-")
    catalog = _catalog()
    for name, obj in T.build_all(catalog, programs).items():
        T.write_file(directory / f"{name}.json", obj)
    return catalog, directory


def _edit(directory, name, change):
    path = directory / f"{name}.json"
    obj = json.loads(path.read_text(encoding="utf-8"))
    change(obj)
    T.write_file(path, obj)


def case_11_the_audit_is_silent_on_the_files_the_tool_writes(expect):
    programs = {"A": _program('MOVE "SIGN" TO FEATURE.', 'MOVE "VI-42 5.12.4 GR1" TO ANSI-REFERENCE.', 'MOVE "SIGN-TEST-1" TO PAR-NAME.')}
    catalog, directory = _world(programs)
    expect.equal("no problem", T.audit(catalog, programs, directory), [])


def case_12_the_audit_names_each_way_a_file_disagrees_with_its_program_or_the_catalog(expect):
    programs = {"A": _program('MOVE "SIGN" TO FEATURE.', 'MOVE "VI-42 5.12.4 GR1" TO ANSI-REFERENCE.', 'MOVE "SIGN-TEST-1" TO PAR-NAME.'),
                "B": _program('MOVE "B-TEST" TO PAR-NAME.')}
    catalog, directory = _world(programs)
    (directory / "B.json").unlink()
    (directory / "Z.json").write_text("{}", encoding="utf-8", newline="\n")
    _edit(directory, "A", lambda o: o["units"][0].update(rows=["1985-GR-NOPE-1"]))
    got = "\n".join(T.audit(catalog, programs, directory))
    expect("a program with no file", "B: no crosswalk file" in got, got)
    expect("a file of no program", "Z: a crosswalk file of no program" in got, got)
    expect("a row the catalog lacks", "row 1985-GR-NOPE-1 is no row of the 1985 catalog" in got, got)
    expect("a mechanical entry that no longer equals the map", "a mechanical entry differs" in got, got)
    (directory / "Z.json").unlink()
    _edit(directory, "A", lambda o: o["units"][0].update(rows=["1985-GR-VI.5.12.4-1"], basis="adjudicated: planted (selftest)"))
    expect.equal("an adjudicated entry may differ from the map while its rows exist",
                 [p for p in T.audit(catalog, programs, directory) if p.startswith("A:")], [])
    _edit(directory, "A", lambda o: o["units"][0].update(disposition="excluded", reason="nope"))
    expect("an unknown exclusion reason", "exclusion reason 'nope' is unknown" in "\n".join(T.audit(catalog, programs, directory)))
    _edit(directory, "A", lambda o: o["units"][0].update(unit="OTHER", disposition="open", resolution="unmapped"))
    got = "\n".join(T.audit(catalog, programs, directory))
    expect("a unit with no entry and an entry of no unit", "unit SIGN-TEST-1 (line 3) has no entry" in got and "entry OTHER is no unit" in got, got)
    _edit(directory, "A", lambda o: o["units"][0].update(unit="SIGN-TEST-1", feature="CHANGED"))
    expect("a stored fact the program contradicts", "feature is 'CHANGED'" in "\n".join(T.audit(catalog, programs, directory)))


def case_13_the_term_counts_open_units_unenumerated_sites_and_rows_no_cleared_test_witnesses(expect):
    crosswalk = {"A": {"program": "A", "units": [
        {"unit": "a", "disposition": "open", "resolution": "unmapped"},
        {"unit": "b", "disposition": "rows", "rows": ["r1", "r2"]},
        {"unit": "c", "disposition": "rows", "rows": ["r1"]},
        {"unit": "d", "disposition": "excluded", "reason": "fips-pub-21-1"}],
        "unenumerated": [{"line": 1, "text": "x", "reason": "y"}]}}
    witness = {"r1": "suite", "r2": "accepted-uncleared"}
    expect.equal("open 1, unenumerated 1, unsubsumed 1 (b: r2 is not cleared)", T.owed(crosswalk, witness),
                 {"open": 1, "unenumerated": 1, "unsubsumed": 1, "awaiting": 0})
    expect.equal("every row met leaves only the open unit and the site", T.owed(crosswalk, {"r1": "suite", "r2": "derivation"}),
                 {"open": 1, "unenumerated": 1, "unsubsumed": 0, "awaiting": 0})
    expect.equal("a row ruled implementor-only is met: WiseOwl's own test pins what the unit checks",
                 T.owed(crosswalk, {"r1": "suite", "r2": "implementor-only"}),
                 {"open": 1, "unenumerated": 1, "unsubsumed": 0, "awaiting": 0})
    held = {"A": {"program": "A", "units": [{"unit": "e", "disposition": "rows", "rows": ["r1", "n1"]},
                                            {"unit": "f", "disposition": "rows", "rows": ["n1", "r2"]},
                                            {"unit": "g", "disposition": "rows", "rows": ["n1"]}]}}
    got = T.owed(held, {"r1": "suite", "r2": "accepted-uncleared", "n1": "non-support"})
    expect.equal("a unit whose only unmet row is non-support awaits an implementation; one with an observable row unmet is owed",
                 (got["awaiting"], got["unsubsumed"], T.authoring_owed(got)), (2, 1, 1))
    closed = T.owed(held, {"r1": "suite", "r2": "suite", "n1": "closed-departure"})
    expect.equal("a unit whose only unmet row is a closed departure is met (a landed decision settles it): nothing awaits",
                 (closed["awaiting"], closed["unsubsumed"]), (0, 0))
    mixed = T.owed(held, {"r1": "suite", "r2": "suite", "n1": "non-support"})
    expect.equal("a non-support row with no closing decision (an ENTER row) stays awaiting", mixed["awaiting"], 3)
    try:
        T.owed(crosswalk, {"r1": "suite"})
        expect("a row the catalog lacks fails loudly", False, "no error")
    except T.CrosswalkError:
        expect("a row the catalog lacks fails loudly", True)


def case_14_a_missing_file_or_another_edition_fails_loudly(expect):
    directory = scratch_dir("crosswalk-")
    try:
        T.load_crosswalk(directory, {"A": "x"})
        expect("a program with no file fails loudly", False, "no error")
    except T.CrosswalkError:
        expect("a program with no file fails loudly", True)
    try:
        T.unmet("2002")
        expect("an edition but 85 fails loudly", False, "no error")
    except T.CrosswalkError:
        expect("an edition but 85 fails loudly", True)


def case_15_the_element_table_is_held_to_appendix_c1_of_the_transcription(expect):
    items = "\n".join(f"({n}) <u>{words} clause (1 NUC)</u>. text." for n, words in sorted(T.C1_HEADINGS.items()))
    spec = f"## 1. <u>OBSOLETE LANGUAGE ELEMENT LIST</u>\n\n{items}\n\n## 2. <u>NEXT</u>\n"
    expect.equal("a list whose headings say the elements is sound", T.audit_elements(spec), [])
    bad = spec.replace("(10) <u>ALTER clause", "(10) <u>PERFORM clause")
    got = "\n".join(T.audit_elements(bad))
    expect("a heading that names another element", "item 10 is 'PERFORM clause (1 NUC)'" in got, got)
    expect("a transcription with no Appendix C.1", "is not in the 1985 transcription" in "\n".join(T.audit_elements("x")))


def case_16_a_reference_moved_after_the_name_in_the_same_init_paragraph_is_the_units_own(expect):
    text = _program(
        'MOVE "VI-72 6.5.4 GR7" TO ANSI-REFERENCE.', 'MOVE "ACCEPT DATE" TO FEATURE.',
        'ACC-TEST-F2-1.', 'ACCEPT X FROM DATE.',
        'ACC-INIT-F2-2.', 'MOVE "ACC-TEST-F2-2" TO PAR-NAME.', 'MOVE "VI-72 6.5.4 GR8" TO ANSI-REFERENCE.',
        'MOVE "ACCEPT DAY" TO FEATURE.', 'ACC-TEST-F2-2.', 'ACCEPT X FROM DAY.',
        'ACC-INIT-F2-3.', 'MOVE "ACC-TEST-F2-3" TO PAR-NAME.', 'ACC-TEST-F2-3.')
    prog = _parse(text)
    expect.equal("the reference and feature set after the name and before its test paragraph", prog.units["ACC-TEST-F2-2"],
                 ([6], "ACCEPT DAY", "VI-72 6.5.4 GR8"))
    expect.equal("a unit with none of its own keeps the one in effect", prog.units["ACC-TEST-F2-3"],
                 ([12], "ACCEPT DAY", "VI-72 6.5.4 GR8"))


def case_17_a_unit_binds_its_feature_and_reference_once_and_a_later_move_is_the_next_units(expect):
    # a second FEATURE line of the same test, after the name and the first FEATURE move
    two_lines = _parse(_program(
        'ACC-INIT-F1-1.', 'MOVE "ACC-TEST-F1-1" TO PAR-NAME.', 'MOVE "VI-72 6.5.4 GR7" TO ANSI-REFERENCE.',
        'MOVE "ACCEPT DATE" TO FEATURE.', 'MOVE "CONTINUED" TO FEATURE.', 'ACC-TEST-F1-1.'))
    expect.equal("a second FEATURE move before the test paragraph does not replace the first", two_lines.units["ACC-TEST-F1-1"],
                 ([2], "ACCEPT DATE", "VI-72 6.5.4 GR7"))
    # a FEATURE move in a failure branch that follows the unit's own moves with no header between
    failure = _parse(_program(
        'MOVE "ACCEPT DAY" TO FEATURE.', 'MOVE "VI-72 6.5.4 GR8" TO ANSI-REFERENCE.',
        'MOVE "ACC-TEST-F1-2" TO PAR-NAME.', 'IF X EQUAL TO 1 MOVE "FAILED" TO FEATURE.', 'ACC-TEST-F1-2.'))
    expect.equal("a move after the unit's own, in its window, is not the unit's", failure.units["ACC-TEST-F1-2"],
                 ([3], "ACCEPT DAY", "VI-72 6.5.4 GR8"))
    # the next unit's FEATURE moved just before its PAR-NAME move, in the previous unit's paragraph
    chained = _parse(_program(
        'ACC-INIT-F1-3.', 'MOVE "ACC-TEST-F1-3" TO PAR-NAME.', 'MOVE "VI-72 6.5.4 GR1" TO ANSI-REFERENCE.',
        'MOVE "ACCEPT TIME" TO FEATURE.', 'MOVE "SIGN" TO FEATURE.', 'MOVE "VI-42 5.12.4" TO ANSI-REFERENCE.',
        'MOVE "ACC-TEST-F1-4" TO PAR-NAME.', 'ACC-TEST-F1-3.'))
    expect.equal("the first unit keeps its own", chained.units["ACC-TEST-F1-3"], ([2], "ACCEPT TIME", "VI-72 6.5.4 GR1"))
    expect.equal("the next unit takes the moves made before its name", chained.units["ACC-TEST-F1-4"],
                 ([7], "SIGN", "VI-42 5.12.4"))


_SIGN = ('MOVE "SIGN" TO FEATURE.', 'MOVE "VI-42 5.12.4 GR1" TO ANSI-REFERENCE.', 'MOVE "SIGN-TEST-1" TO PAR-NAME.',
         'MOVE "MPY-TEST-F1-1" TO PAR-NAME.')
_DECIDED = {"disposition": "rows", "rows": ["1985-GR-VI.5.12.4-2"], "basis": "adjudicated: planted (selftest)"}


def case_18_a_rebuild_keeps_an_adjudicated_entry_verbatim_and_rebuilds_the_mechanical_ones(expect):
    programs = {"A": _program(*_SIGN)}
    catalog, directory = _world(programs)
    _edit(directory, "A", lambda o: (o["units"][0].update(_DECIDED), o["units"][1].update(feature="STALE")))
    before = json.loads((directory / "A.json").read_text(encoding="utf-8"))
    files, kept, conflicts = T.build(catalog, programs, directory)
    after = json.loads((directory / "A.json").read_text(encoding="utf-8"))
    expect.equal("one file, one adjudication kept, no conflict", (files, kept, conflicts), (1, 1, []))
    expect.equal("the adjudicated entry is written back verbatim, in its place", after["units"][0], before["units"][0])
    expect.equal("the mechanical entry is rebuilt", after["units"][1], T.build_program(catalog, "A", programs["A"], frozenset(programs))["units"][1])
    expect.equal("the audit of the rebuilt file is silent", T.audit(catalog, programs, directory), [])
    raw = (directory / "A.json").read_bytes()
    expect("the file is LF, never CRLF", b"\n" in raw and b"\r" not in raw, repr(raw[:80]))


def case_19_a_rebuild_reports_an_adjudication_the_program_no_longer_supports_and_still_keeps_it(expect):
    catalog, directory = _world({"A": _program(*_SIGN)})
    _edit(directory, "A", lambda o: (o["units"][0].update(_DECIDED), o["units"][1].update(_DECIDED)))
    kept = json.loads((directory / "A.json").read_text(encoding="utf-8"))["units"]
    # the program moved: SIGN-TEST-1 has another FEATURE, MPY-TEST-F1-1 is gone
    moved = {"A": _program('MOVE "SIGNS" TO FEATURE.', 'MOVE "VI-42 5.12.4 GR1" TO ANSI-REFERENCE.',
                           'MOVE "SIGN-TEST-1" TO PAR-NAME.')}
    files, count, conflicts = T.build(catalog, moved, directory)
    got = "\n".join(conflicts)
    expect.equal("two adjudications kept, two conflicts", (count, len(conflicts)), (2, 2))
    expect("a changed fact is named", "A:SIGN-TEST-1: feature is 'SIGN', the program says 'SIGNS' (adjudicated entry kept" in got, got)
    expect("a vanished unit is named", "A:MPY-TEST-F1-1: an adjudicated entry of no unit of the program (kept" in got, got)
    expect.equal("both entries are kept verbatim", json.loads((directory / "A.json").read_text(encoding="utf-8"))["units"], kept)
    audit = "\n".join(T.audit(catalog, moved, directory))
    expect("the audit names the stale fact and the vanished unit",
           "feature is 'SIGN', the program says 'SIGNS'" in audit and "entry MPY-TEST-F1-1 is no unit" in audit, audit)
    expect("and no rebuild would change either entry", "a rebuild would change" not in audit, audit)


def case_20_a_unit_adjudicated_twice_fails_loudly_and_writes_nothing(expect):
    programs = {"A": _program(*_SIGN)}
    catalog, directory = _world(programs)
    _edit(directory, "A", lambda o: o.update(units=[o["units"][0] | _DECIDED, o["units"][0] | _DECIDED | {"rows": []}]))
    before = (directory / "A.json").read_bytes()
    try:
        T.build(catalog, programs, directory)
        expect("a unit adjudicated twice fails loudly", False, "no error")
    except T.CrosswalkError as e:
        expect("a unit adjudicated twice fails loudly", "adjudicated twice" in str(e), str(e))
    expect.equal("the file is untouched", (directory / "A.json").read_bytes(), before)
    expect("the audit names it", "adjudicated twice" in "\n".join(T.audit(catalog, programs, directory)))


def case_21_the_audit_refuses_a_file_a_rebuild_would_change_an_adjudicated_entry_of(expect):
    programs = {"A": _program(*_SIGN)}
    catalog, directory = _world(programs)
    _edit(directory, "A", lambda o: o["units"][0].update(_DECIDED))
    stored = json.loads((directory / "A.json").read_text(encoding="utf-8"))
    fresh = T.build_program(catalog, "A", programs["A"], frozenset(programs))
    expect.equal("a sound file", T.rebuild_problems(fresh, stored), [])
    real = T.merge
    try:   # a merge that drops adjudications, as the builder before PB6131 did
        T.merge = lambda f, s: (f, 0, [])
        expect.equal("is named when the rebuild would replace its adjudicated entry", T.rebuild_problems(fresh, stored),
                     ["A:SIGN-TEST-1: a rebuild would change this adjudicated entry"])
    finally:
        T.merge = real


def case_22_a_basis_neither_mechanical_nor_adjudicated_with_a_reason_is_refused_by_the_build_and_the_audit(expect):
    programs = {"A": _program(*_SIGN)}
    for basis in (None, "mechanical ", "Mechanical", "adjudicated", "adjudicated:   ", "Adjudicated: x", 7):
        catalog, directory = _world(programs)
        _edit(directory, "A", lambda o, b=basis: o["units"][0].update(rows=["1985-GR-VI.6.19.4-1"], basis=b)
              if b is not None else (o["units"][0].update(rows=["1985-GR-VI.6.19.4-1"]), o["units"][0].pop("basis")))
        stored = json.loads((directory / "A.json").read_text(encoding="utf-8"))["units"][0]
        _, kept, conflicts = T.build(catalog, programs, directory)
        want = f"A:SIGN-TEST-1: basis {basis!r} is neither 'mechanical' nor 'adjudicated: ' and a reason"
        expect.equal(f"basis {basis!r}: the build reports it and counts no adjudication", (kept, conflicts),
                     (0, [want + " (entry kept: correct its basis)"]))
        expect.equal(f"basis {basis!r}: the entry is kept, never silently replaced",
                     json.loads((directory / "A.json").read_text(encoding="utf-8"))["units"][0], stored)
        expect(f"basis {basis!r}: the audit refuses it", want in T.audit(catalog, programs, directory))
    expect.equal("the legal forms", [T.basis_problems("w", {"basis": b}) for b in ("mechanical", "adjudicated: why")], [[], []])


def case_23_each_exclusion_reason_of_the_design_is_accepted_on_an_adjudicated_entry(expect):
    expect.equal("the reasons are the design's three", sorted(T.EXCLUSIONS), ["ccvs-scaffolding", "fips-pub-21-1", "nist-deleted"])
    programs = {"A": _program(*_SIGN)}
    for reason in sorted(T.EXCLUSIONS):
        catalog, directory = _world(programs)
        _edit(directory, "A", lambda o, r=reason: o["units"][0].update(disposition="excluded", reason=r,
                                                                       basis="adjudicated: planted (selftest)"))
        expect.equal(f"reason {reason}: the audit accepts it", T.audit(catalog, programs, directory), [])


def case_24_a_chain_file_holds_its_first_programs_units_and_flags_and_the_programs_it_contains(expect):
    first = ('IDENTIFICATION DIVISION.', 'PROGRAM-ID. A.', 'MOVE "A-TEST-1" TO PAR-NAME.', 'ALTER P TO Q.',
             '*Message expected for above statement: OBSOLETE')
    follower = ('IDENTIFICATION DIVISION.', 'PROGRAM-ID. B.', 'MOVE "A-TEST-1" TO PAR-NAME.', 'MOVE "B-TEST-1" TO PAR-NAME.',
                'ALTER P TO Q.', '*Message expected for above statement: OBSOLETE')
    corpus = frozenset({"A", "B"})
    chain = _program(*first, "*END PROGRAM A.", "END PROGRAM A.", *follower)
    expect.equal("the file's separately compiled programs, each to its end program header, the last to the file's end",
                 T.separate_programs(T.source_lines(chain)), [("A", 1, 7), ("B", 8, 13)])
    read = T.parse_program("A", chain, corpus)
    expect.equal("a later program of the corpus is its own file's: a name both use is the first program's lines alone",
                 read.units, {"A-TEST-1": ([3], "", None)})
    expect.equal("its flag is not the first program's", [line for line, _, _ in read.flags], [5])
    called = T.parse_program("A", chain, frozenset({"A"}))
    expect.equal("a later program the corpus holds no file of is read with the file's (a program it calls)",
                 (list(called.units), [line for line, _, _ in called.flags]), (["A-TEST-1", "B-TEST-1"], [5, 13]))
    nested = T.parse_program("A", _program(*first, *follower, "END PROGRAM B.", "END PROGRAM A."), corpus)
    expect.equal("a program the first contains is read with it, up to the first's own end program header",
                 (list(nested.units), [line for line, _, _ in nested.flags]), (["A-TEST-1", "B-TEST-1"], [5, 11]))
    whole = T.parse_program("A", _program(*first, *follower), corpus)
    expect.equal("with no end program header naming the first program the file is one program to its last line",
                 list(whole.units), ["A-TEST-1", "B-TEST-1"])


#: NC250A's IF--TEST-44-45 shape: two reserved numbers printed NOT USED, the second followed at once by the next test's
#: code under the same reference, so a window running past the second's NOT USED line finds a statement it never runs
_RESERVED = ('MOVE "SIGN" TO FEATURE.', 'MOVE "VI-42 5.12.4 GR1" TO ANSI-REFERENCE.', 'SIGN-TEST-44-45.',
             'MOVE SPACES TO TEST-RESULTS.', 'MOVE "NOT USED" TO RE-MARK.', 'MOVE "SIGN-TEST-44" TO PAR-NAME.',
             'PERFORM PRINT-DETAIL.', 'MOVE "NOT USED" TO RE-MARK.', 'MOVE "SIGN-TEST-45" TO PAR-NAME.',
             'PERFORM PRINT-DETAIL.', 'SIGN-TEST-46.', 'MOVE "NOT USED" TO RE-MARK.', 'IF A IS POSITIVE PERFORM PASS',
             'ELSE PERFORM FAIL.', 'MOVE "SIGN-TEST-46" TO PAR-NAME.', 'PERFORM PRINT-DETAIL.')


def case_25_a_test_number_the_program_writes_not_used_is_excluded_as_ccvs_scaffolding_and_never_disposed_otherwise(expect):
    prog = _parse(_program(*_RESERVED))
    expect.equal("each NOT USED line's number is reserved, the first and the last of the run alike; a remark that a test's "
                 "own statement follows is no NOT USED line", sorted(prog.reserved), ["SIGN-TEST-44", "SIGN-TEST-45"])
    programs = {"A": _program(*_RESERVED)}
    catalog, directory = _world(programs)
    got = {u["unit"]: (u["disposition"], u.get("reason"), u["basis"]) for u in json.loads((directory / "A.json").read_text("utf-8"))["units"]}
    expect.equal("the map excludes a reserved number, though its reference resolves and agrees, and maps the written test",
                 got, {"SIGN-TEST-44": ("excluded", "ccvs-scaffolding", "mechanical"),
                       "SIGN-TEST-45": ("excluded", "ccvs-scaffolding", "mechanical"),
                       "SIGN-TEST-46": ("rows", None, "mechanical")})
    expect.equal("the audit is silent on what the tool writes", T.audit(catalog, programs, directory), [])
    _edit(directory, "A", lambda o: o["units"][1].update(disposition="rows", rows=["1985-GR-VI.5.12.4-1"],
                                                         basis="adjudicated: planted (selftest)"))
    expect.equal("an adjudication disposing of a reserved number as rows is refused",
                 T.audit(catalog, programs, directory),
                 ["A:SIGN-TEST-45: the program writes this test number NOT USED, so it is excluded (ccvs-scaffolding), never 'rows'"])
    _edit(directory, "A", lambda o: o["units"][1].update(disposition="excluded", reason="nist-deleted"))
    expect.equal("an adjudicated exclusion of it with another known reason stands", T.audit(catalog, programs, directory), [])
    once = T.parse_program("X", _program('MOVE "NOT USED" TO RE-MARK.', 'MOVE "T-1" TO PAR-NAME.', 'PERFORM PRINT-DETAIL.',
                                         'IF A = 1 PERFORM PASS.', 'MOVE "T-1" TO PAR-NAME.', 'PERFORM PRINT-DETAIL.'), _ALONE)
    expect.equal("a number written NOT USED once and reported by a test later is the test's", once.reserved, set())


def case_26_a_unit_in_the_conditional_phrase_of_a_file_statement_holds_a_row_of_that_statement(expect):
    catalog = T.Catalog([_row("VIII.4.5.2", "FMT", None, "THE READ STATEMENT", rid="1985-FMT-VIII.4.5.2"),
                         _row("VIII.4.6.2", "FMT", None, "THE REWRITE STATEMENT", rid="1985-FMT-VIII.4.6.2"),
                         _row("VIII.1.3.5", "GR", 1, "LANGUAGE CONCEPTS.")])
    text = _program('REWRITE-TEST-GF-01.', 'READ RL-FR1', '    INVALID KEY', '    MOVE "READ-INIT" TO PAR-NAME',
                    '    GO TO X.', 'MOVE R TO S.', 'REWRITE RL-REC', '    INVALID KEY', '    MOVE "REWRITE RECORD" TO FEATURE',
                    '    MOVE "REWRITE-TEST-GF-01" TO PAR-NAME', '    GO TO X.', 'REWRITE-TEST-01.',
                    '    MOVE "REWRITE-TEST-GF-01" TO PAR-NAME.', 'WRITE RL-REC.', '    MOVE "W-1" TO PAR-NAME.')
    lines = T.source_lines(text)
    expect.equal("the statement whose INVALID KEY phrase holds the move", T.enclosing_statement(lines, 10), ("REWRITE", "RL-REC", 7))
    expect.equal("a READ's phrase", T.enclosing_statement(lines, 4), ("READ", "RL-FR1", 2))
    expect.equal("a move after a paragraph header is in no statement", T.enclosing_statement(lines, 13), None)
    expect.equal("a move after a sentence that ends is in no statement", T.enclosing_statement(lines, 15), None)
    read_only = {"unit": "REWRITE-TEST-GF-01", "lines": [10, 13], "disposition": "rows",
                 "rows": ["1985-FMT-VIII.4.5.2", "1985-GR-VIII.1.3.5-1"]}
    expect.equal("rows that miss the statement the test exists for are refused",
                 T.statement_problems(catalog, "A:REWRITE-TEST-GF-01", lines, read_only),
                 ["A:REWRITE-TEST-GF-01: line 10 is in the conditional phrase of REWRITE RL-REC (line 7), "
                  "and no row names the REWRITE statement"])
    expect.equal("rows that hold it pass", T.statement_problems(
        catalog, "A:X", lines, dict(read_only, rows=read_only["rows"] + ["1985-FMT-VIII.4.6.2"])), [])
    expect.equal("an open or excluded unit is not held to it", T.statement_problems(
        catalog, "A:X", lines, dict(read_only, disposition="open")), [])

def case_27_a_locator_with_rows_of_its_own_also_holds_every_row_filed_beneath_it(expect):
    # the three measured in the 1985 catalog (kb/Work PB7009): a lead row at the clause, its format and rules beneath
    catalog = T.Catalog([
        _row("X.2.3", "SR", 1, "LEAD", rid="1985-SR-X.2.3-p1"), _row("X.2.3.1", "FMT", None, "F", rid="1985-FMT-X.2.3.1"),
        _row("X.2.3.2", "SR", 1, "S"), _row("X.2.3.3", "GR", 1, "G"), _row("X.2.3.3", "GR", 2, "G"),
        _row("VII.2.12", "GR", 1, "LEAD", rid="1985-GR-VII.2.12-p1"), _row("VII.2.12.2", "FMT", None, "F", rid="1985-FMT-VII.2.12.2"),
        _row("VII.2.12.3", "SR", 1, "S"),
        _row("VI.3.2", "GR", 1, "LEAD", rid="1985-GR-VI.3.2-p1"), _row("VI.3.2", "GR", 2, "LEAD", rid="1985-GR-VI.3.2-p2"),
        _row("VI.3.2.1.1", "FMT", None, "F", rid="1985-FMT-VI.3.2.1.1"), _row("VI.3.2.1.2", "SR", 1, "S"),
        _row("X.2.30", "GR", 1, "A SIBLING WHOSE NUMBER BEGINS WITH THE SAME DIGITS")])
    ids = lambda loc: sorted(r["rule-id"] for r in catalog.under(loc))
    expect.equal("X.2.3: its lead row, its format, its syntax rule and its general rules, not X.2.30", ids("X.2.3"),
                 ["1985-FMT-X.2.3.1", "1985-GR-X.2.3.3-1", "1985-GR-X.2.3.3-2", "1985-SR-X.2.3-p1", "1985-SR-X.2.3.2-1"])
    expect.equal("VII.2.12 holds the rows beneath its lead", ids("VII.2.12"),
                 ["1985-FMT-VII.2.12.2", "1985-GR-VII.2.12-p1", "1985-SR-VII.2.12.3-1"])
    expect.equal("VI.3.2 holds both lead paragraphs and what is beneath", ids("VI.3.2"),
                 ["1985-FMT-VI.3.2.1.1", "1985-GR-VI.3.2-p1", "1985-GR-VI.3.2-p2", "1985-SR-VI.3.2.1.2-1"])
    mapped = T.map_unit(catalog, "LEAD-TEST-1", [4], "LEAD", "X-9 2.3")
    expect.equal("a section alone whose one lead row names it maps with the rows beneath it as witnesses",
                 (mapped["disposition"], sorted(mapped["rows"])),
                 ("rows", ["1985-FMT-X.2.3.1", "1985-GR-X.2.3.3-1", "1985-GR-X.2.3.3-2", "1985-SR-X.2.3-p1", "1985-SR-X.2.3.2-1"]))


def case_28_an_adjudicated_site_is_a_unit_of_its_rows_kept_by_the_build_and_checked_by_the_audit(expect):
    programs = {"A": _program(*_SIGN)}
    catalog, directory = _world(programs)
    site = {"line": 9, "text": "MOVE T TO PAR-NAME", "reason": "a PAR-NAME move naming no literal: its units are owed"}
    row = next(iter(catalog.rows))
    decided = site | {"basis": "adjudicated: a table-driven report of the unit's cases", "rows": [row]}
    fresh = {"program": "A", "units": [], "unenumerated": [site]}
    expect.equal("an open site is owed, a decided one is not",
                 (len(T.open_sites(fresh)), len(T.open_sites(fresh | {"unenumerated": [decided]}))), (1, 0))
    expect.equal("a decided site is counted as a unit of its rows",
                 T.owed({"A": fresh | {"unenumerated": [decided]}}, {row: "no-test"})["unsubsumed"], 1)
    conflicts: list[str] = []
    expect.equal("the build keeps the decided site verbatim", T.merge_sites("A", [site], [decided], conflicts), [decided])
    expect.equal("no conflict while the program's facts hold", conflicts, [])
    T.merge_sites("A", [site | {"line": 10}], [decided], conflicts)
    expect("a site of no move of the program is reported", len(conflicts) == 1, str(conflicts))
    expect("a decided site with no row is refused",
           any("names no row" in q for q in T.site_problems(catalog, "A", {**decided, "rows": []})))
    expect("a row the catalog lacks is refused",
           any("no row of the 1985 catalog" in q for q in T.site_problems(catalog, "A", {**decided, "rows": ["nope"]})))


def _write_catalog():
    return T.Catalog([_row("VII.4.7.4", "GR", n, "THE WRITE STATEMENT") for n in (1, 15, 16)]
                     + [_row("VII.4.4.4", "GR", 9, "THE READ STATEMENT")])


def case_29_a_unit_never_maps_to_a_row_no_unit_can_observe_and_the_audit_refuses_a_file_that_names_one(expect):
    catalog = _write_catalog()
    expect("the row of WRITE's end of reel/unit is in the table", "1985-GR-VII.4.7.4-15" in T.UNREACHABLE_ROWS)
    expect("the row of READ's end of reel/unit is in the table", "1985-GR-VII.4.4.4-9" in T.UNREACHABLE_ROWS)
    write = T.map_unit(catalog, "WRT-TEST-1", [3], "WRITE", "VII-52 4.7.4 GR1,15,16")
    expect.equal("a unit citing the rules of WRITE maps to all but the end of reel/unit",
                 (write["disposition"], write["rows"]), ("rows", ["1985-GR-VII.4.7.4-1", "1985-GR-VII.4.7.4-16"]))
    read = T.map_unit(catalog, "RD-TEST-1", [3], "READ", "VII-46 4.4.4 GR9")
    expect.equal("a unit whose every cited row is unobservable is open, never a rows unit with none",
                 (read["disposition"], "rows" in read), ("open", False))
    programs = {"A": _program('MOVE "WRITE" TO FEATURE.', 'MOVE "VII-52 4.7.4 GR1,15,16" TO ANSI-REFERENCE.',
                              'MOVE "WRT-TEST-1" TO PAR-NAME.')}
    directory = scratch_dir("crosswalk-")
    for name, obj in T.build_all(catalog, programs).items():
        T.write_file(directory / f"{name}.json", obj)
    expect.equal("the file the tool writes is sound", T.audit(catalog, programs, directory), [])
    _edit(directory, "A", lambda o: o["units"][0].update(
        rows=["1985-GR-VII.4.7.4-1", "1985-GR-VII.4.7.4-15"], basis="adjudicated: planted (selftest)"))
    got = "\n".join(T.audit(catalog, programs, directory))
    expect("an adjudicated unit that names the row is refused", "row 1985-GR-VII.4.7.4-15 is unobservable by any unit" in got, got)
    site = {"line": 9, "text": "MOVE T TO PAR-NAME", "reason": "x", "basis": "adjudicated: planted (selftest)",
            "rows": ["1985-GR-VII.4.4.4-9"]}
    expect("an adjudicated site that names the row is refused",
           any("is unobservable by any unit" in q for q in T.site_problems(catalog, "A", site)))


#: OBIC1A's shape: the test's name moved to PARAGRAPH-NAME, its feature to FEATURE-TESTED, its result handed to the
#: printing subprogram OBIC3A
_CALLER = ('DATA DIVISION.', 'WORKING-STORAGE SECTION.', '01 PRINT-LINE-VALUES.', '02 PASS-OR-FAIL PICTURE X(5).',
           '02 FEATURE-TESTED PICTURE X(20).', '02 PARAGRAPH-NAME PICTURE X(12).', 'PROCEDURE DIVISION.', 'CALL-FAIL.',
           'MOVE "CALL-MAIN-IC" TO PARAGRAPH-NAME.', 'MOVE "CONTROL RETURNED" TO FEATURE-TESTED.',
           'MOVE "FAIL " TO PASS-OR-FAIL.', 'CALL "PRINTER" USING PRINT-LINE-VALUES.')
#: OBIC3A's shape: the name a caller moved, received in the LINKAGE SECTION and printed through PAR-NAME
_PRINTER = ('DATA DIVISION.', 'WORKING-STORAGE SECTION.', '01 TEST-RESULTS.', '02 PAR-NAME PIC X(19).',
            'LINKAGE SECTION.', '01 PRINT-LINE-VALUES.', '02 PASS-OR-FAIL PICTURE X(5).', '02 PARAGRAPH-NAME PICTURE X(12).',
            'PROCEDURE DIVISION USING PRINT-LINE-VALUES.', 'PROCESS-LINE.', 'IF PASS-OR-FAIL EQUAL TO "PASS " PERFORM PASS',
            'ELSE PERFORM FAIL.', 'MOVE PARAGRAPH-NAME TO PAR-NAME.', 'PERFORM PRINT-DETAIL.')
#: NC110M's shape: no data division; each test a paragraph whose DISPLAY prints its feature in the report's FEATURE column
_DISPLAYED = ('PROCEDURE DIVISION.', 'HEADER-PRINT.', 'DISPLAY " FEATURE     RESULTS AND".', 'GO-TEST.',
              'DISPLAY " GO TO       THIS TEST PASSES UNLESS FAIL APPEARS BELOW.".', 'GO TO PERFORM-TEST.', 'GO-FAIL.',
              'DISPLAY "             FAIL".', 'PERFORM-TEST.', 'DISPLAY " PERFORM     THIS TEST FAILS UNLESS PASS".',
              'PERFORM PASS.', 'ENDER-PRINT.', 'STOP RUN.', 'PASS.', 'DISPLAY "             PASS".')


def case_30_each_test_name_convention_of_the_corpus_is_enumerated(expect):
    caller = _parse(_program(*_CALLER))
    expect.equal("a literal moved to PARAGRAPH-NAME is a unit, its feature the one moved to FEATURE-TESTED",
                 caller.units, {"CALL-MAIN-IC": ([9], "CONTROL RETURNED", None)})
    expect("a program that hands a FAIL literal to a printing program reports a result", caller.reports)
    printer = _parse(_program(*_PRINTER))
    expect.equal("a PAR-NAME move from a LINKAGE SECTION item relays the caller's unit: no unit, no unenumerated site",
                 (printer.units, printer.unenumerated, printer.relayed), ({}, [], [(13, "MOVE PARAGRAPH-NAME TO PAR-NAME")]))
    table = _parse(_program('DATA DIVISION.', 'WORKING-STORAGE SECTION.', '01 PARAGRAPH-NAME.', '02 PARAGRAPH-NAME-11 PIC X.',
                            'PROCEDURE DIVISION.', 'MOVE "X" TO PARAGRAPH-NAME-11.', 'MOVE PARAGRAPH-NAME TO PAR-NAME.',
                            'PERFORM PASS.'))
    expect.equal("NC210A's shape: a longer word is another item, and a move from a working-storage name is unenumerated",
                 (table.units, table.unenumerated, table.relayed), ({}, [(7, "MOVE PARAGRAPH-NAME TO PAR-NAME")], []))
    shown = _parse(_program(*_DISPLAYED))
    expect.equal("a program declaring no test-name field names each test by its -TEST paragraph, the feature its report shows",
                 shown.units, {"GO-TEST": ([4], "GO TO", None), "PERFORM-TEST": ([9], "PERFORM", None)})
    boilerplate = _parse(_program('DATA DIVISION.', 'PROCEDURE DIVISION.', 'CALL-TEST-1.', 'DISPLAY "X".',
                                  'PASS. MOVE "PASS " TO P-OR-F.'))
    expect.equal("the PASS paragraph's own move reports no test, so a called program's -TEST paragraphs are no units",
                 (boilerplate.reports, boilerplate.units), (False, {}))


def case_31_the_audit_refuses_a_program_that_reports_a_result_and_names_no_test_it_reads(expect):
    programs = {"A": _program(*_CALLER), "PRINTER": _program(*_PRINTER), "N": _program(*_DISPLAYED)}
    catalog, directory = _world(programs)
    expect.equal("every convention read: no problem", T.audit(catalog, programs, directory), [])
    unknown = {"U": _program('DATA DIVISION.', 'WORKING-STORAGE SECTION.', '01 TEST-NAME PIC X(12).', 'PROCEDURE DIVISION.',
                             'MOVE "U-TEST-1" TO TEST-NAME.', 'PERFORM PASS.')}
    catalog, directory = _world(unknown)
    expect.equal("a test named through a field the enumeration does not know is refused", T.audit(catalog, unknown, directory),
                 ["U: reports a test's result but names no test the enumeration reads (a test-name field it does not know)"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
