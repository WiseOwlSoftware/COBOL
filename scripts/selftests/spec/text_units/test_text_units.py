#!/usr/bin/env python3
"""The units of unnumbered text on planted text (decision PB5448 point 1): the segmentation (a ".)"
ending, a colon unit's dash list and closing tail, numbered prose items and a held list, a NOTE and a general format,
the lowercase and continuation-word joins, the three table kinds), the key (digest and order), the dispositions'
regeneration and every refusal of their audit, and the 42 blank-line joins of the 2023 text kept as data; and the three
shapes of text it reads whole: a numbered list printed one item per line and two lists in one clause, a table continued
across pages, and 1985's folio pointer ("See page VI-13, <title>."); and the one reading
of a rule block's paragraphs every edition's reader shares: its lead-ins, its paragraphs after a rule keyed across the
clause, and the margin paragraphs numbered on after the clause's own."""
import dataclasses
import hashlib
import json
import sys

import selftest_cases
from standard_streams import ensure_utf8

U = selftest_cases.subject(__file__)   # scripts/spec/text_units.py
#: The 2023 text's sentences broken across a plain blank line (`tails.py`).
JOINS = U.REPO / "scripts" / "spec" / "data" / "paragraph-joins-2023.json"


def _seg(text: str, held=None) -> list:
    return U.segment(list(enumerate(text.split("\n"), start=1)), held)


def _paged(text: str, breaks: tuple[int, ...] = ()) -> list:
    """`text` segmented as a page-keeping edition's reader segments it: a new page opens at each line of `breaks`."""
    lines = text.split("\n")
    pages = [1 + sum(b <= no for b in breaks) for no in range(1, len(lines) + 1)]
    return U.segment(list(enumerate(lines, start=1)), None, page=lambda no: pages[no - 1])


def _rows(units: list) -> list:
    return [(u.label, u.lines, u.text) for u in units]


def _shown(units: list) -> list:
    return [(u.label, u.text) for u in units]


#: The planted catalog the dispositions are checked against: a numbered rule, a general rule that names Table 4, and
#: §2023:14.5.2's own shape ("The conditional phrases are specified in Table 12"), which reads like a pointer and is a row.
ROWS = {"GR-9.9.4-1": "The lock is held until the file is closed.",
        "GR-9.9.4-2": "The values a key may take are those of Table 4.",
        "GR-14.5.2-p1": "The conditional phrases are specified in Table 12."}
RECORDS = "planted/refutations.jsonl"


#: The planted pages a folio pointer may name, each with the titles it prints.
PAGES = {"p.VI-11": ("The OBJECT-COMPUTER Paragraph",), "p.VI-13": ("The SPECIAL-NAMES Paragraph",),
         "p.VII-21": ("File Section",), "p.III-1": ("glossary",),
         "p.IV-25": ("Explicit and Implicit Transfers of Control",)}


def _context(records: list | None = None) -> object:
    """A Context over `ROWS`, the edition-wide verbal forms of 2023, the locators 8.4.6 and 14.5.1 and the folios of
    `PAGES` with their titles, and `records` as the one refuter record file `RECORDS`."""
    return U.Context(row_ids=set(ROWS), shapes=U.openings(ROWS.values()), verbal=U.verbal_forms(2023),
                     named=lambda clause, u: u.table == "4",
                     resolves=lambda loc, title="": loc in ("8.4.6", "14.5.1") or title in PAGES.get(loc, ()),
                     records=lambda path: records if path == RECORDS else None)


def _decided(units: dict, disposition: str, **fields) -> dict:
    """`units`' one clause, its every unit given `disposition` and `fields` (a regeneration's entries, decided)."""
    (clause, us), = units.items()
    entries = U.regenerated(units, {}, lambda c: "Planted")[clause]["units"]
    return {clause: {"units": [dict(e, disposition=disposition, **fields) for e in entries]}}


def _upheld(units: dict, outcome: str = "UPHELD", **judged) -> list:
    """A refuter record of each unit of `units` at its digest, upholding the disposition `judged` states (its
    `disposition` and its `rules` or `class`, as the import commits them)."""
    return [{"unit": u.label, "clause": clause, "digest": u.digest, "outcome": outcome, "attempt": "planted",
             "refuter": "planted", **judged} for clause, us in units.items() for u in us]


def case_00_a_sentence_ends_in_closing_brackets(expect):
    # §2023:8.4.2.1 reads as three paragraphs, not two: the second ends "(See 8.4.6, Scope of names.)".
    u = _seg("First paragraph. (See 8.3.2.2, User-defined words.)\n\nThen certain conventions apply. (See 8.4.6, "
             "Scope of names.)\n\nThe same name shall not be used both as the name of an external record.")
    expect.equal("'.)' ends a sentence", [x.label for x in u], ["p1", "p2", "p3"])


def case_01_a_colon_unit_owns_its_list_and_its_tail(expect):
    # §2023:14.6.2.2's dash list, and the closing tail of §2023:14.7.5's list.
    u = _seg("An instance remains active until the execution of one of the following:\n\n— a STOP statement\n\n"
             "— a GOBACK statement\n\nand processing proceeds as specified in 14.6.13.1.3.\n\nWhenever an instance is "
             "activated, the control mechanisms are set to their initial states.")
    expect("a dash list and its tail are the colon unit's",
           len(u) == 2 and "STOP" in u[0].text and "proceeds" in u[0].text and u[1].label == "p2", _shown(u))


def case_02_a_numbered_prose_item_is_a_unit(expect):
    u = _seg("The following are implementor-defined:\n\n1) the first item\n\na) its sub-item\n\n2) the second item\n\n"
             "and these apply to every element.\n\nA new paragraph.")
    expect("items by printed number; the list's tail is the lead's, never the last item's",
           [x.label for x in u] == ["p1", "1", "2", "p2"] and "every element" in u[0].text and "sub-item" in u[1].text,
           _shown(u))
    u = _seg("The following are implementor-defined:\n\n1) the first item\n\n2) the second item\n\nA new paragraph.",
             held=U.NUMBERED_ITEM)
    expect("a list a block disposition holds is no unit", [x.label for x in u] == ["p1", "p2"]
           and "first" not in u[0].text, _shown(u))


def case_03_a_note_stays_and_a_format_goes(expect):
    u = _seg("The rule applies.\n\nNOTE This is informative.\n\n<pre style=\"line-height:1\">\nFORMAT LINE\n</pre>\n\n"
             "Another rule applies.")
    expect("a NOTE stays in the unit it follows; a general format is no unit",
           [x.label for x in u] == ["p1", "p2"] and "informative" in u[0].text and "FORMAT" not in u[1].text, _shown(u))


def case_04_a_broken_sentence_joins(expect):
    u = _seg("the item is moved to\n\nwhere length is the length of\n\nor the literal.\n\nA new one.")
    expect.equal("lowercase openings join an unterminated unit", [x.label for x in u], ["p1", "p2"])
    u = _seg("A sentence that stops short\n\nbut a continuation word joins it.\n\nThis one does not join.")
    expect.equal("a lowercase continuation word joins, a capital does not", [x.label for x in u], ["p1", "p2"])
    u = _seg("reference modification\n\nUnless otherwise specified, item identification is done first.")
    expect.equal("a capital opens a sentence, a continuation word's too (kb/Work PB5456, §2002:14.5.4)",
                 [x.label for x in u], ["p1", "p2"])
    expect.equal("so a paragraph after a rule's unterminated item is a candidate for the margin measurement",
                 [x.text for x in U.after_rule([(1, "reference modification"), (2, ""),
                                                (3, "Unless otherwise specified, item identification is done first.")])],
                 ["Unless otherwise specified, item identification is done first."])
    joins = json.loads(JOINS.read_text(encoding="utf-8"))["joins"]
    split = [j for j in joins if len(_seg(f"{j['tail']}\n\n{j['head']}")) != 1]
    expect("every one of the 2023 text's 42 blank-line breaks stays one unit", len(joins) == 42 and not split,
           f"{len(joins)} joins, split: {split[:3]}")


def case_05_tables_by_kind(expect):
    entries = ("**Table 12 — Procedural statements**\n\n| **Statement name** | **Conditional phrase** | **Terminator** |\n"
               "|---|---|---|\n| ACCEPT | [NOT] ON EXCEPTION | END-ACCEPT |\n| ALLOCATE | | |\n"
               "| ADD | [NOT] ON SIZE ERROR | END-ADD |\n| CALL | [NOT] ON EXCEPTION | END-CALL |\n"
               "| CANCEL | | |\n| CLOSE | | |\n| COMMIT | | |")
    u = _seg("Statement names are identified in Table 12.\n\n" + entries)
    expect("an entries table: a unit per body row, numbered by its caption",
           [x.label for x in u] == ["p1"] + [f"T12.{r}" for r in range(1, 8)] and u[1].table_kind == "entries"
           and u[2].text.startswith("ALLOCATE"), [(x.label, x.table_kind) for x in u])
    u = _seg("| | Alphabetic | Numeric | National |\n|---|---|---|---|\n| Alphabetic | Yes | No | Yes |\n"
             "| Numeric | No | Yes | No |")
    expect("a matrix (a corner cell, few values): a unit per row line, an uncaptioned table by its position",
           [x.label for x in u] == ["T1.1", "T1.2"] and u[0].table_kind == "matrix", [(x.label, x.table_kind) for x in u])
    u = _seg("**Table 1 — Character repertoire**\n\n| Code | Character |\n|---|---|\n| 0041 | A |\n| 0041 | A |")
    expect("a data table is one unit", [x.label for x in u] == ["T1"] and u[0].table_kind == "data",
           [(x.label, x.table_kind) for x in u])
    expect.equal("tables_named reads a row's table references",
                 U.tables_named("Table 16 specifies the validity of the move; see tables 3 and 4"), {"16", "3"})
    expect.equal("an annex table's number is read by the one table-number grammar (citation.TABLE_NUMBER)",
                 U.tables_named("as Table A.1 shows"), {"A.1"})


def case_06_the_key_is_the_words_and_their_order(expect):
    u = _seg("The set statement is unsuccessful and\nthe index is unchanged.\n\nThe set statement is unsuccessful and\n"
             "the index is unchanged.")
    expect("equal digests are told apart by order", [o for _, o in U.keyed(u)] == [0, 1] and u[0].digest == u[1].digest)
    expect("a digest is of the words, never the typography",
           U.digest("The  “same” words.") == U.digest("The same words") != U.digest("The same word"))


def case_07_the_dispositions_are_regenerated_and_audited(expect):
    units = {"9.9": _seg("The record is locked.\n\nThe lock is released at CLOSE.")}
    label, kinds = str, (lambda clause: {"SR", "GR"})
    fresh = U.regenerated(units, {}, lambda clause: "Planted")
    expect("a regeneration enters every unit pending, and the audit accepts it",
           [e["disposition"] for e in fresh["9.9"]["units"]] == [U.PENDING, U.PENDING] and U.pending(fresh) == 2
           and not U.audit(units, fresh, label, kinds), fresh)
    decided = {"9.9": {"title": "Planted", "units": [dict(fresh["9.9"]["units"][0], disposition="GR"),
                                                    fresh["9.9"]["units"][1]]}}
    repaired = {"9.9": _seg("The record is locked.\n\nThe lock is released at CLOSE or COMMIT.")}
    found = U.audit(repaired, decided, label, kinds)
    expect("a repair of a unit's words orphans its entry and leaves the new text undisposed, both refused",
           any("no disposition entry" in f for f in found) and any("an entry no unit has" in f for f in found), found)
    again = U.regenerated(repaired, decided, lambda clause: "Planted")
    expect.equal("a regeneration keeps a decided entry and drops a pending one that lost its unit",
                 [e["disposition"] for e in again["9.9"]["units"]], ["GR", U.PENDING])
    moved = {"9.9": _seg("A new first paragraph.\n\nThe record is locked.\n\nThe lock is released at CLOSE.")}
    expect("a decided unit whose label moved is refused", any("moved to p2" in f for f in U.audit(moved, decided, label,
                                                                                                  kinds)))
    # THE MOVE BATCH: read before the relabel, a decided ROW's old and new id; a pending unit
    # that moved has no row and no record, so it moves nothing.
    expect.equal("a moved decided row is a move; a moved pending unit is none",
                 U.moves(moved, decided, lambda k, c, lab: f"{k}-{c}-{lab}"), [("GR-9.9-p1", "GR-9.9-p2")])
    relabelled = U.regenerated(moved, decided, lambda clause: "Planted")
    expect.equal("after the regeneration nothing moves and the audit accepts the labels",
                 (U.moves(moved, relabelled, lambda k, c, lab: lab),
                  [f for f in U.audit(moved, relabelled, label, kinds) if "moved" in f]), ([], []))
    wrong = {"9.9": {"units": [dict(fresh["9.9"]["units"][0], disposition="RV"),
                               dict(fresh["9.9"]["units"][1], disposition=U.NOT_A_RULE, **{"class": "lead-in"})]}}
    found = U.audit(units, wrong, label, kinds, _context())
    expect("a kind the clause does not take and a not-a-rule with no refuter record are refused",
           any("kind RV is not a kind of this clause" in f for f in found) and any("names no refuter record" in f
                                                                                  for f in found), found)
    twice = {"9.9": {"units": fresh["9.9"]["units"] + [dict(fresh["9.9"]["units"][0])]}}
    expect("two entries for one unit are refused", any("two entries" in f for f in U.audit(units, twice, label, kinds)))
    odd = {"9.9": {"units": [dict(fresh["9.9"]["units"][0], disposition="maybe"), fresh["9.9"]["units"][1]]}}
    expect("a disposition outside the vocabulary is refused",
           any("is not one of" in f for f in U.audit(units, odd, label, kinds)))


def case_08_a_not_a_rule_passes_its_class_test_its_guards_and_its_refuter(expect):
    label, kinds = str, (lambda clause: {"SR", "GR"})

    def refused(text: str, cls: str, records: object = "upheld", clause: str = "9.9") -> list:
        units = {clause: _seg(text)}
        recs = _upheld(units, disposition=U.NOT_A_RULE, **{"class": cls}) if records == "upheld" else records
        return U.audit(units, _decided(units, U.NOT_A_RULE, **{"class": cls, "refuted": RECORDS}), label, kinds,
                       _context(recs))

    expect.equal("a lead-in (a colon) on an UPHELD record stands", refused("The size error condition exists in:",
                                                                           "lead-in"), [])
    expect.equal("a lead-in is not guarded: its words are its list's", refused("The following shall apply:", "lead-in"),
                 [])
    expect("a lead-in that ends a sentence fails its class test",
           any("a lead-in ends in a colon" in f for f in refused("The size error condition exists in this case.",
                                                                 "lead-in")))
    expect.equal("a cross-reference whose every sentence is a pointer to a resolving locator stands",
                 refused("See 8.4.6, Scope of names.", "cross-reference"), [])
    expect("a cross-reference with a sentence that is no pointer fails",
           any("is no pointer" in f for f in refused("See 8.4.6. The scope is the run unit.", "cross-reference")))
    expect("a cross-reference to a locator that resolves to nothing fails",
           any("resolves to no clause" in f for f in refused("See 99.9, Nothing.", "cross-reference")))
    expect("THE SHAPE GUARD: a pointer-shaped unit that opens as a row's sentence does is refused (§2023:14.5.2's shape)",
           any("the shape guard" in f for f in refused("The conditional phrases are specified in 14.5.1.",
                                                       "cross-reference")))
    expect("THE VERBAL FORMS: a data unit holding 'the type of this function is' is refused",
           any("verbal form" in f for f in refused("**Table 4 — Types**\n\n| Name | Type |\n|---|---|\n"
                                                   "| X | the type of this function is numeric |", "data")))
    table = "**Table 4 — Key values**\n\n| Value | Meaning |\n|---|---|\n| 00 | none |\n| 00 | none |"
    expect.equal("data a row names (Table 4) stands", refused(table, "data"), [])
    expect("data no row names is a row itself",
           any("no row's text names" in f for f in refused(table.replace("Table 4", "Table 5"), "data")))
    expect("data holds no sentence", any("holds no sentence" in f for f in refused("The values are listed here.", "data")))
    note = "NOTE The colors above are a rough guide; the actual color may be affected by the HIGHLIGHT attribute."
    expect.equal("an informative NOTE stands, its 'may' a possibility (kb/Work PB6840)", refused(note, "informative"), [])
    expect("an informative unit opens with NOTE or EXAMPLE",
           any("opens with NOTE or EXAMPLE" in f for f in refused("The colors above are a rough guide.", "informative")))
    expect("an informative NOTE holding 'shall' is still refused: a requirement is a rule",
           any("verbal form" in f for f in refused("NOTE The implementor shall map each color.", "informative")))
    expect("'may' still guards every other class",
           any("verbal form" in f for f in refused("**Table 4 — Key values**\n\n| Value | Meaning |\n|---|---|\n"
                                                   "| 00 | the value may vary |", "data")))
    expect("a class outside the vocabulary is refused", any("is not one of" in f for f in refused("A label:", "summary")))
    expect("an OVERTURNED record does not let a not-a-rule stand",
           any("not UPHELD" in f for f in refused("See 8.4.6, Scope of names.", "cross-reference",
                                                  _upheld({"9.9": _seg("See 8.4.6, Scope of names.")}, "OVERTURNED"))))
    expect("a record of other text does not let it stand",
           any("holds no record of this unit" in f for f in refused("See 8.4.6, Scope of names.", "cross-reference",
                                                                    _upheld({"9.9": _seg("See 8.4.6, Names.")}))))
    expect("a record file the tree lacks is refused",
           any("is not in the tree" in f for f in refused("See 8.4.6, Scope of names.", "cross-reference", None)))


def case_09_a_restates_names_existing_rules_and_a_block_its_record(expect):
    label, kinds = str, (lambda clause: {"SR", "GR"})
    units = {"9.9": _seg("The lock is held until the file is closed, as the rule says.")}
    ctx = _context(_upheld(units, disposition=U.RESTATES, rules=["GR-9.9.4-1"]))
    expect.equal("a restates of an existing rule on an UPHELD record stands",
                 U.audit(units, _decided(units, U.RESTATES, rules=["GR-9.9.4-1"], refuted=RECORDS), label, kinds, ctx), [])
    expect("a restates of a rule the catalog lacks is refused",
           any("rules the catalog lacks: GR-9.9.4-9" in f
               for f in U.audit(units, _decided(units, U.RESTATES, rules=["GR-9.9.4-9"], refuted=RECORDS), label,
                                kinds, ctx)))
    expect("a restates of no rule is refused",
           any("names no rule" in f for f in U.audit(units, _decided(units, U.RESTATES, refuted=RECORDS), label, kinds,
                                                     ctx)))
    expect("a restates with no record is refused",
           any("names no refuter record" in f
               for f in U.audit(units, _decided(units, U.RESTATES, rules=["GR-9.9.4-1"]), label, kinds, ctx)))
    expect("with no context, a decided restates is refused, never passed",
           any("none was given" in f for f in U.audit(units, _decided(units, U.RESTATES, rules=["GR-9.9.4-1"],
                                                                      refuted=RECORDS), label, kinds)))
    lead = {"9.9": _seg("The following apply:")}
    counted = U.class_counts(_decided(lead, U.NOT_A_RULE, **{"class": "lead-in", "refuted": RECORDS}),
                             _context(_upheld(lead, disposition="not-a-rule lead-in")))
    expect.equal("the per-class count holds dispositions and their UPHELD records equal", counted["lead-in"], (1, 1))
    blocks = {"§2023:15.1": {"disposition": "not-rules", "why": "a prose enumeration"}}
    expect.equal("a not-rules block with no record passes while its edition is not refuted yet",
                 U.block_refusals(blocks, _context([]), required=False), [])
    expect("and is refused once the manifest requires its record",
           any("names no refuter record" in f for f in U.block_refusals(blocks, _context([]), required=True)))
    recorded = {"§2023:15.1": dict(blocks["§2023:15.1"], digest="abc", refuted=RECORDS)}
    expect.equal("a not-rules block on its UPHELD record stands",
                 U.block_refusals(recorded, _context([{"unit": "§2023:15.1", "digest": "abc", "outcome": "UPHELD"}]),
                                  required=True), [])
    expect("a block record already given is held to its form before the edition is refuted",
           any("not UPHELD" in f for f in U.block_refusals(recorded, _context(
               [{"unit": "§2023:15.1", "digest": "abc", "outcome": "OVERTURNED"}]), required=False)))
    carried = {"15.1": {"disposition": "not-rules", "digest": "abc", U.SAME_AS: {"edition": 2002, "clause": "14.1", "digest": "abc"}}}
    for refuted, stands in (({"refuted": RECORDS}, True), ({}, False)):
        source = U.Source(entries={}, blocks={"14.1": {"disposition": "not-rules", "digest": "abc", **refuted}}, words={}, sections={})
        ctx = dataclasses.replace(_context([]), source=lambda edition, src=source: src, clause_refusal=lambda *_: None)
        found = U.block_refusals(carried, ctx, required=True)
        expect(f"a not-rules block of the same words {'stands on' if stands else 'is refused without'} its source's record",
               (found == []) == stands, str(found))


def case_09b_an_upheld_record_upholds_one_disposition(expect):
    # The branch review of train-1985-d: an UPHELD record stood for its unit whatever the entry said, so a `restates` list
    # edited after its refutation (or another class, another kind) stood on the old record and its unit left the prose
    # holes uncounted. The record now upholds the disposition it judged (`text_units.disposition_refusal`).
    label, kinds = str, (lambda clause: {"SR", "GR"})
    units = {"9.9": _seg("The lock is held until the file is closed, as the rule says.")}

    def audit(entry_rules: list, **judged) -> list:
        return U.audit(units, _decided(units, U.RESTATES, rules=entry_rules, refuted=RECORDS), label, kinds,
                       _context(_upheld(units, **judged)))

    expect("a restates whose rule list was edited after its record is refused",
           any("refute the edited rule list" in f for f in audit(["GR-9.9.4-1", "GR-9.9.4-2"], disposition=U.RESTATES,
                                                                rules=["GR-9.9.4-1"])))
    expect("and so is one that dropped a rule its record upheld",
           any("refute the edited rule list" in f for f in audit(["GR-9.9.4-1"], disposition=U.RESTATES,
                                                                rules=["GR-9.9.4-1", "GR-9.9.4-2"])))
    expect.equal("the rule list a record spells in its disposition stands, in any order",
                 audit(["GR-9.9.4-2", "GR-9.9.4-1"], disposition="restates GR-9.9.4-1,GR-9.9.4-2"), [])
    expect("a record that states no rule upholds no restates",
           any("states no rule it upheld" in f for f in audit(["GR-9.9.4-1"], disposition=U.RESTATES)))
    expect("a record of another kind upholds no restates",
           any("upheld 'GR', not restates" in f for f in audit(["GR-9.9.4-1"], disposition="GR")))
    via = U.audit(units, _decided(units, U.RESTATES, rules=["GR-9.9.4-1", "GR-9.9.4-2"], restated_via=["GR-9.9.5-p1"],
                                  refuted=RECORDS), label, kinds,
                  _context(_upheld(units, disposition=U.RESTATES, rules=["GR-9.9.4-1", "GR-9.9.5-p1"])))
    expect("a chain the import resolved keeps the record's ids but the replaced one",
           not any("refute the edited rule list" in f for f in via), via)
    lead = {"9.9": _seg("The following apply:")}
    found = U.audit(lead, _decided(lead, U.NOT_A_RULE, **{"class": "lead-in", "refuted": RECORDS}), label, kinds,
                    _context(_upheld(lead, disposition="not-a-rule/data")))
    expect("a not-a-rule whose class was edited after its record is refused",
           any("refute the new class" in f for f in found), found)


def case_10_a_numbered_list_printed_one_item_per_line(expect):
    # §1985:IV.4.2.2.1.1 prints its two lists one item per line (the 1985 PDF, page 152), with no blank
    # line between items; each item is a unit, and the clause's second list is told from its first.
    u = _seg("The types of user-defined words are:\n\n1. alphabet-name\n2. cd-name\n3. class-name\n\n"
             "The user-defined words are grouped into the following disjoint sets:\n\n1. alphabet-names\n2. cd-names\n\n"
             "All user-defined words belong to one set.")
    expect.equal("each item at its own marker; a later list's items are L<m>.<n>", _shown(u),
                 [("p1", "The types of user-defined words are:"), ("1", "1. alphabet-name"), ("2", "2. cd-name"),
                  ("3", "3. class-name"), ("p2", "The user-defined words are grouped into the following disjoint sets:"),
                  ("L2.1", "1. alphabet-names"), ("L2.2", "2. cd-names"), ("p3", "All user-defined words belong to one set.")])
    expect.equal("an item's ordinal and list, as a numbered rule's",
                 [(getattr(x, "ordinal", None), getattr(x, "sublist", None)) for x in u[1:7]],
                 [(1, 1), (2, 1), (3, 1), (2, 1), (1, 2), (2, 2)])
    u = _seg("The following apply:\n\n(1) the first item\n(2) the second item\n\nA last paragraph.")
    expect.equal("1985's (n) marker likewise", [x.label for x in u], ["p1", "1", "2", "p2"])
    u = _seg("The following apply:\n\n1) the first item, which runs on\n1985 was the year of the standard.\n2) the next")
    expect.equal("a line whose number does not continue the list is the item's text", _shown(u),
                 [("p1", "The following apply:"), ("1", "1) the first item, which runs on 1985 was the year of the standard."),
                  ("2", "2) the next")])
    u = _seg("The following apply:\n\n1. first\n2. second\n\nA paragraph between items.\n\n3. third")
    expect.equal("a list resumed after a paragraph at its next number is the same list", [x.label for x in u],
                 ["p1", "1", "2", "p2", "3"])
    u = _seg("Held:\n\n1. first\n2. second\n\nAfter.", held=U.NUMBERED_ITEM)
    expect.equal("a held list's items one per line are still no unit", _shown(u), [("p1", "Held:"), ("p2", "After.")])


def case_11_a_table_continued_across_pages_numbers_its_rows_on(expect):
    # §1989:A.2.4's Table 1 prints on three pages, each repeating its header, its caption below it.
    head = "| FUNCTION-NAME | ARGUMENTS | TYPE |\n|---|---|---|\n"
    u = _seg("Table 1 summarizes the functions.\n\n" + head + "| ACOS | N1 | N |\n| ASIN | N1 | N |\n\n"
             "Table 1: Table of Functions\n\n" + head + "| COS | N1 | N |\n| LOG | N1 | N |\n\n"
             "Table 1: Table of Functions (Continued)\n\n" + head + "| SIN | N1 | N |\n\n"
             "Table 1: Table of Functions (Continued)")
    expect.equal("one table, its rows numbered on across the pages", [(x.label, x.text.split()[0]) for x in u],
                 [("p1", "Table"), ("T1.1", "ACOS"), ("T1.2", "ASIN"), ("T1.3", "COS"), ("T1.4", "LOG"), ("T1.5", "SIN")])
    expect("the continued table's kind is read over all its rows", {x.table_kind for x in u[1:]} == {"entries"},
           [x.table_kind for x in u])
    u = _seg("**Table 13 — Statements**\n\n| Name | Phrase |\n|---|---|\n| ACCEPT | x |\n\n**Table 13 — Statements "
             "(continued)**\n\n| Name | Phrase |\n|---|---|\n| WRITE | y |")
    expect.equal("a caption above each page's part (2002's Table 13)", [x.label for x in u], ["T13.1", "T13.2"])
    try:
        got = _seg("**Table 4 — One**\n\n| A | B |\n|---|---|\n| x | 1 |\n\n**Table 4 — Other**\n\n| C | D | E |\n"
                   "|---|---|---|\n| y | 2 | 3 |")
    except ValueError as e:
        got = str(e)
    expect("two tables of one number and different headers are refused, never given one id twice",
           isinstance(got, str) and "T4.1" in got, got)


def case_11b_a_continued_caption_is_read_once(expect):
    # cite.py#_resolve_table reads every "(Continued)" part of a table as that table, so the
    # mark has one reading, beside the caption's (`caption_number`).
    expect.equal("the 1985, the boxed and the 2002 continued captions, the first parts and a sentence that names one",
                 [U.continued_caption(x) for x in ("Table 1: Table of Functions (Continued)",
                                                   "║Table 2: Report Groups (continued)║",
                                                   "**Table 13 — Procedural statements (Continued)**",
                                                   "Table 1: Table of Functions", "**Table 13 — Procedural statements**",
                                                   "Table 22 is continued below (Continued).")],
                 [True, True, True, False, False, False])


def case_12_a_1985_folio_pointer_is_a_cross_reference(expect):
    # The 1985 text points by folio; the pointer resolves when the page prints the title it gives.
    label, kinds = str, (lambda clause: {"SR", "GR"})

    def refused(text: str) -> list:
        units = {"9.9": _seg(text)}
        return U.audit(units, _decided(units, U.NOT_A_RULE, **{"class": "cross-reference", "refuted": RECORDS}), label,
                       kinds, _context(_upheld(units, disposition="not-a-rule cross-reference")))

    expect.equal("(See page VI-13, <title>.) stands", refused("(See page VI-13, The SPECIAL-NAMES Paragraph.)"), [])
    expect.equal("and its lowercase form with the stop outside", refused("(see page VI-13, The SPECIAL-NAMES Paragraph)."),
                 [])
    expect.equal("two folios in one pointer", refused("See page VI-11, The OBJECT-COMPUTER Paragraph, and page VI-13, The "
                                                      "SPECIAL-NAMES Paragraph."), [])
    expect.equal("'<subject> is specified on page <folio>, <title>.'",
                 refused("The figurative constants are specified on page VI-13, The SPECIAL-NAMES Paragraph."), [])
    expect("a title the page does not print resolves to nothing",
           any("resolves to no clause" in f for f in refused("See page VI-13, The OCCURS Clause.")))
    expect("a folio with no title resolves to nothing", any("resolves to no clause" in f for f in refused("See page VI-13.")))
    # The 1985 text's other phrasings of a pointer, each resolving on its page.
    expect.equal("'<subject> is located on page <folio>.' names the page by its subject (a stray second stop too)",
                 refused("Information concerning the File Section is located on page VII-21.."), [])
    expect.equal("a part named by where it begins", refused(
        "All other types of user-defined words are defined in the glossary beginning on page III-1."), [])
    expect.equal("a footnote's marker and the pointer's purpose", refused(
        "\\* See page VI-13, The SPECIAL-NAMES Paragraph, for a description of the abbreviations used."), [])
    expect.equal("a paragraph named before its page", refused(
        "See paragraph 4.4.2, Explicit and Implicit Transfers of Control, page IV-25."), [])
    expect.equal("'elsewhere in these specifications' with a sentence that names the page", refused(
        "The clauses are described elsewhere in these specifications. (See page VI-13, The SPECIAL-NAMES Paragraph.)"),
        [])
    expect("'elsewhere in these specifications' alone names no target", any("names no target" in f for f in refused(
        "The clauses are described elsewhere in these specifications.")))
    expect("a located page whose subject the page does not print resolves to nothing", any(
        "resolves to no clause" in f for f in refused("Information concerning the OCCURS Clause is located on page VI-13.")))
    targets = getattr(U, "pointer_targets", lambda s: "no pointer_targets")
    expect.equal("the targets a pointer names, in order", targets(
        "See page VI-11, The OBJECT-COMPUTER Paragraph, and page VI-13, The SPECIAL-NAMES Paragraph."),
        [("p.VI-11", "The OBJECT-COMPUTER Paragraph"), ("p.VI-13", "The SPECIAL-NAMES Paragraph")])
    expect.equal("an ISO pointer's target", targets("(See 8.4.6, Scope of names.)"), [("8.4.6", "Scope of names")])
    expect.equal("no pointer, no targets", targets("The scope is the run unit."), None)
    # The extractor's own resolver on the 1985 transcription: the folio is a page region, and the page prints the title.
    import extract_rule_catalog  # noqa: PLC0415  (scripts/spec, on the path text_units put there)
    real = extract_rule_catalog.unit_context(1985, []).resolves
    expect.equal("on the 1985 text, page VI-13 prints The SPECIAL-NAMES Paragraph and not The OCCURS Clause, and a page "
                 "with no title names nothing", (real("p.VI-13", "The SPECIAL-NAMES Paragraph"),
                                                 real("p.VI-13", "The OCCURS Clause"), real("p.VI-13", ""),
                                                 real("p.VI-9999", "The SPECIAL-NAMES Paragraph")),
                 (True, False, False, False))


def case_13_a_sentence_broken_inside_a_parenthesis_joins(expect):
    # §1985:VI.4.5.4 rule (3) breaks across pages 246 and 247 inside its parenthesis.
    u = _seg("the status of that switch may be altered by a SET statement (see page VI-127,\n\nThe SET Statement). The "
             "implementor defines which external switches can be referenced.\n\nA new paragraph.")
    expect.equal("an unclosed parenthesis joins the next candidate, whatever it opens with", [x.label for x in u],
                 ["p1", "p2"])
    expect("the join keeps both halves", "page VI-127, The SET Statement). The implementor" in u[0].text, _shown(u))
    u = _seg("Hangul: 1100-11FF, FFA0-FFBE,\n\nHanifi_Rohingya: 10D00-10D23")
    expect.equal("a trailing comma alone joins nothing (2023 Annex B.3's data lines)", [x.label for x in u], ["p1", "p2"])


def case_14_a_list_is_held_by_its_marker_not_by_its_clause(expect):
    # §1985:IV.4.2.2.1.3 (page 154) holds a `(n)` list its not-rules block disposes, then a
    # second list printed `1.` one item per line, which no block holds.
    import re  # noqa: PLC0415
    paren = re.compile(r"^\\?\(\d+\\?\)\s")
    u = _seg("Reserved words satisfy the following conditions:\n\n(1) Reserved words do not begin with X.\n\n"
             "(2) Reserved words do not contain one character.\n\nThere are three types of reserved words:\n\n"
             "1. required words\n2. optional words\n3. special purpose words", held=paren)
    expect.equal("the held (n) list is no unit; the clause's other list is units, as its second list", _shown(u),
                 [("p1", "Reserved words satisfy the following conditions:"),
                  ("p2", "There are three types of reserved words:"), ("L2.1", "1. required words"),
                  ("L2.2", "2. optional words"), ("L2.3", "3. special purpose words")])
    expect.equal("a rule's text holds every list", [x.label for x in _seg("A.\n\n1. x\n\n(1) y", held=U.NUMBERED_ITEM)],
                 ["p1"])
    expect.equal("each unit holds its own lines, never a held item's", [x.lines for x in u],
                 [(1,), (7,), (9,), (10,), (11,)])


def case_15_an_html_table_is_a_table_and_a_caption_below_numbers_it(expect):
    # §1985:XIII.3.10.7 holds its Table 2 as an HTML <table>, captioned below it.
    html = ("Table 2 shown below points to the rules.\n\n<table>\n<tr>\n<td>Sequence</td>\n<td>Rule</td>\n</tr>\n"
            "<tr><td>A R</td><td>1</td></tr>\n<tr><td>R</td><td>2</td></tr>\n</table>\n\n"
            "Table 2: Page Heading Group Presentation Rules Table\n\n\\* A note after the table.")
    u = _seg(html)
    expect.equal("the HTML table is table 2 by its caption below, read as a | table; no paragraph holds its markup",
                 [(x.label, x.shape) for x in u], [("p1", "paragraph"), ("T2.1", "table-row"), ("T2.2", "table-row"),
                                                   ("p2", "paragraph")])
    expect.equal("its rows are its <tr> cells, on the line the row opens", [(x.text, x.line) for x in u[1:3]],
                 [("A R | 1", 8), ("R | 2", 9)])
    u = _seg("| A | B |\n|---|---|\n| x | 1 |\n\nTable 3: Below\n\n| C | D | E |\n|---|---|---|\n| y | 2 | 3 |")
    expect.equal("a caption below names the table above it; a table under another header after it is not its part",
                 [x.label for x in u], ["T3.1", "T2.1"])
    expect("and never takes a number another table of the clause has",
           not any(x.label.startswith("T3.") for x in _seg("**Table 3 — A**\n\n| A | B |\n|---|---|\n| x | 1 |\n\n"
                                                          "| C | D |\n|---|---|\n| y | 2 |\n\nTable 3: again")[1:]))


def case_16_a_record_is_keyed_by_clause_digest_and_order_never_by_label(expect):
    # A repair before a unit (an HTML table that becomes a table unit) moves its label, not its words.
    label, kinds = str, (lambda clause: {"SR", "GR"})
    before = {"9.9": _seg("A first paragraph.\n\nSee 8.4.6, Scope of names.")}
    records = [dict(r, unit="p2") for r in _upheld(before, disposition="not-a-rule/cross-reference") if r["unit"] == "p2"]
    after = {"9.9": _seg("See 8.4.6, Scope of names.")}
    blocks = _decided(after, U.NOT_A_RULE, **{"class": "cross-reference", "refuted": RECORDS})
    expect.equal("the record read as p2 stands for the same words now p1", U.audit(after, blocks, label, kinds,
                                                                                    _context(records)), [])
    other = [dict(r, clause="9.8") for r in records]
    expect("a record of the same words in another clause does not",
           any("holds no record" in f for f in U.audit(after, blocks, label, kinds, _context(other))))
    second = [dict(r, order=1) for r in records]
    expect("a record of the second unit of those words does not stand for the first",
           any("holds no record" in f for f in U.audit(after, blocks, label, kinds, _context(second))))


def case_17_one_reading_of_the_displays(expect):
    # The measure and the 1985 spans read a display as `segment` does, so a
    # fenced code line is no unit text anywhere; a <pre> or a fence closes on </pre> or a bare fence, a table on </table>.
    text = ["Prose one.", "```", "CODE LINE", "```", "After two.", '<pre style="x">', "FORMAT", "</pre>", "<pre>one</pre>",
            "<table>", "<tr><td>c</td></tr>", "</table>", "End three."]
    expect.equal("every display line, its fences and tags included, and nothing else", U.display_mask(text),
                 [False, True, True, True, False, True, True, True, True, True, True, True, False])
    expect.equal("segment makes no unit of code; the HTML table is read as a table (its unit)",
                 [x.text for x in _seg("\n".join(text))], ["Prose one.", "After two.", "c", "End three."])


def case_18_one_reading_of_a_rule_blocks_paragraphs(expect):
    # The ISO reader and the 1985 reader hand their rules' lines to the same functions.
    rules = [("GR1", [(10, "When compared."), (11, ""), (12, "   with no rounding."), (13, ""),
                      (14, "The same words again."), (15, ""), (16, "a) an item stays the paragraph's.")]),
             ("GR2", [(20, "When moved."), (21, ""), (22, "The same words again."), (23, ""),
                      (24, "1. a numbered item is the rule's.")])]
    after = U.paragraphs_after("8.8.1.3.1.3", rules, lambda no: 100 + no // 20)
    expect.equal("every later paragraph of each rule, an indented continuation, an item and a list staying the rule's",
                 [(p.follows, p.unit.text, p.order, p.page) for p in after],
                 [("GR1", "The same words again. a) an item stays the paragraph's.", 0, 100),
                  ("GR2", "The same words again.", 0, 101)])
    twice = U.paragraphs_after("c", [("GR1", [(1, "x."), (2, ""), (3, "Same.")]),
                                     ("GR2", [(4, "y."), (5, ""), (6, "Same.")])], lambda no: 1)
    expect.equal("equal words are keyed by their order across the clause's rules",
                 [p.key for p in twice], [("c", U.digest("Same."), 0), ("c", U.digest("Same."), 1)])
    lead = _seg("Rounding occurs as follows:\n\nA second lead-in paragraph.\n\n| a | b |\n|---|---|\n| 1 | 2 |")
    expect.equal("the lead-ins are the lead's paragraphs, never its table",
                 [(p.follows, p.unit.text) for p in U.lead_paragraphs("c", lead, lambda no: 7)],
                 [("", "Rounding occurs as follows:"), ("", "A second lead-in paragraph.")])
    expect.equal("a margin paragraph is p<n> numbered on after the clause's paragraphs, whatever its label was",
                 [(u.label, u.text) for u in U.numbered_on(lead, [after[1].unit])],
                 [("p1", "Rounding occurs as follows:"), ("p2", "A second lead-in paragraph."), ("T1.1", "1 | 2"),
                  ("p3", "The same words again.")])


def case_19_the_carve_takes_only_a_decided_margin_paragraph(expect):
    # The one carve of every edition. Two margin paragraphs after a rule and a lead-in; only the margin
    # paragraph whose disposition is not pending gives its lines, each read on the span the reader gives.
    rules = [("GR1", [(10, "When compared."), (11, ""), (12, "First margin words."), (13, "and its second line.")]),
             ("GR2", [(20, "When moved."), (21, ""), (22, "Second margin words.")])]
    margin = U.paragraphs_after("c", rules, lambda no: 1)
    lead = _seg("Rounding occurs as follows:")
    units = {"c": U.numbered_on(lead, [p.unit for p in margin])}
    entries = U.regenerated(units, {}, lambda c: "Planted")["c"]["units"]
    blocks = {"c": {"units": [dict(e, disposition={"p2": "GR", "p3": "pending"}.get(e["unit"], "not-a-rule"))
                              for e in entries]}}
    expect.equal("the decided margin paragraph's own lines, never a pending one's or a lead-in's",
                 sorted(U.carved_lines(units, margin, blocks, lambda clause, u: u.lines)), [12, 13])
    expect.equal("the reader's span decides which lines a carved unit gives",
                 sorted(U.carved_lines(units, margin, blocks, lambda clause, u: range(u.line, u.line + 3))), [12, 13, 14])
    expect.equal("nothing is carved while every margin paragraph is pending",
                 U.carved_lines(units, margin, {"c": {"units": [dict(e, disposition="pending") for e in entries]}},
                                lambda clause, u: u.lines), frozenset())


def case_20_the_printed_page_shapes_the_units(expect):
    # The segmentation repairs: each shape the 2002 text prints, read by its one mechanism.
    head = "**Table 1 — Lock modes**\n\n| Statement | Mode | Effect |\n|---|---|---|\n| OPEN | single | locks |\n"
    part = "\n| WRITE | single | locks |\n| UNLOCK | manual | frees all |"
    empty = head + "\n| | | |\n|---|---|---|" + part
    expect.equal("a table printed across a page goes on under an empty header: its part is the same table",
                 [u.label for u in _paged(empty, breaks=(7,))], ["T1.1", "T1.2", "T1.3"])
    expect.equal("and under its own header repeated",
                 [u.label for u in _paged(head + "\n| Statement | Mode | Effect |\n|---|---|---|" + part, breaks=(7,))],
                 ["T1.1", "T1.2", "T1.3"])
    expect.equal("the same layout on one page is another table", [u.label for u in _paged(empty)],
                 ["T1.1", "T2.1", "T2.2"])
    cut = ("**Table 1 — Names**\n\n| Category | Name | Meaning |\n|---|---|---|\n| LC_ALL | all | every category |\n"
           "| LC_CTYPE | ctype | the character |\n\n| | | |\n|---|---|---|\n| | | classes |\n| LC_TIME | time | dates |")
    expect.equal("a row the page cuts is one row: its tail joins it cell by cell and gives its line",
                 _rows(_paged(cut, breaks=(8,)))[1:], [("T1.2", (6, 10), "LC_CTYPE | ctype | the character classes"),
                                                       ("T1.3", (11,), "LC_TIME | time | dates")])
    two = ("**Table 4 — Results**\n\n| Operand | Result | |\n|---|---|---|\n| | signed | unsigned |\n"
           "| binary | yes | no |\n| packed | no | yes |\n| NOTE This table is informative. | | |")
    expect.equal("a header's second row is the header's, and a NOTE row is no row", _rows(_paged(two)),
                 [("T4.1", (6,), "binary | yes | no"), ("T4.2", (7,), "packed | no | yes")])
    expect.equal("a figure's caption is no paragraph",
                 _rows(_paged("Some text of the rule.\n\nFigure 3 — The layout of a record\n\nMore text follows.")),
                 [("p1", (1,), "Some text of the rule."), ("p2", (5,), "More text follows.")])
    expect.equal("a display of data (no word in it) is its paragraph's text, never verbatim code",
                 _rows(_paged("The code points are:\n\n```\n0041 0042 0043\n00C0 00C1 00C2\n```\n\nThe end.")),
                 [("p1", (1, 4, 5), "The code points are: 0041 0042 0043 00C0 00C1 00C2"), ("p2", (8,), "The end.")])
    expect.equal("a <pre> display of data is its item's text as transcribed, as §2002:D.2.1 writes its pairs",
                 _rows(_paged("1) Latin\n\n<pre>\n(&lt;U0041&gt;,&lt;U0061&gt;);\n</pre>")),
                 [("1", (1, 4), "1) Latin (&lt;U0041&gt;,&lt;U0061&gt;);")])
    cut_text = "The record is read as specified\n\nWhen the file is open, the record is locked.\n\nA new paragraph."
    expect.equal("a paragraph a page break cuts mid-sentence is one paragraph",
                 [u.lines for u in _paged(cut_text, breaks=(3,))], [(1, 3), (5,)])
    expect.equal("the same blank on one page parts two paragraphs", [u.lines for u in _paged(cut_text)],
                 [(1,), (3,), (5,)])
    expect.equal("a lead-in across a page break is not cut", [u.lines for u in _paged(
        cut_text.replace("as specified", "as follows:"), breaks=(3,))], [(1,), (3,), (5,)])
    expect.equal("nor is a paragraph whose last line is a list item",
                 [u.lines for u in _paged("The rules are:\n\n- a) the first\n\nWhen the file is open, it is locked.",
                                          breaks=(5,))], [(1, 3), (5,)])
    annex = _paged("**Table A.1 — Annex values**\n\n| Value | Meaning |\n|---|---|\n| 00 | none |\n| 01 | one |")
    expect.equal("an annex table is numbered by its caption (citation.TABLE_NUMBER)",
                 [(u.label, u.table) for u in annex], [("TA.1.1", "A.1"), ("TA.1.2", "A.1")])


def case_21_a_key_says_the_units_symbols(expect):
    """`cite.norm` keeps words only, so a row of symbols was keyed da39a3ee5e6b (the empty string's
    digest) and two rows that differ by a symbol or a letter's case shared one key."""
    empty = "da39a3ee5e6b"
    sym = U.segment(list(enumerate(["| Symbol | A | B |", "|---|---|---|", "| + |  |  |", "| - | x |  |", "| . | x | x |"],
                                   start=1)))
    expect("a table row of symbols is not keyed by the empty string", all(u.digest != empty for u in sym))
    expect("an empty-word row is keyed on its symbols, so a plus row and a minus row differ",
           len({u.digest for u in sym}) == len(sym) and U.digest("| + |  |  |") != U.digest("| - |  |  |"))
    expect("the key of text with words is the key it always was: the sha1 of its norm form",
           U.digest("The  “same” words.") == hashlib.sha1(b"the same words").hexdigest()[:12])
    pair = U.segment(list(enumerate(["| Sign | Effect |", "|---|---|", "| + | The effect of the literal +1 |",
                                     "| – | The effect of the literal -1 |"], start=1)))
    expect("two rows with the same words and different symbols are keyed apart, order 0 each",
           pair[0].digest != pair[1].digest and [o for _, o in U.keyed(pair)] == [0, 0])
    case = U.segment(list(enumerate(["| Char | Meaning |", "|---|---|", "| D | the debugging indicator |",
                                     "| d | the debugging indicator |"], start=1)))
    expect("rows that differ only by a letter's case are keyed apart", case[0].digest != case[1].digest)
    again = U.segment(list(enumerate(["The set statement is unsuccessful.", "", "The set statement is unsuccessful."],
                                     start=1)))
    expect("a text repeated verbatim keeps its norm key and is told apart by order",
           again[0].digest == again[1].digest == U.digest("The set statement is unsuccessful.")
           and [o for _, o in U.keyed(again)] == [0, 1])


def case_22_a_note_after_a_table_is_a_unit_of_its_own(expect):
    """A NOTE after a table stayed in no unit (a table row takes none). It is a paragraph, labelled after
    every other paragraph so that no existing label shifts."""
    text = ("The rule applies.\n\n| Color | Value |\n|---|---|\n| red | 1 |\n\nNOTE The colors above are a guide.\n"
            "It runs on.\n\nAnother rule applies.")
    u = _seg(text)
    note = [x for x in u if "guide" in x.text]
    expect("the NOTE and its continuation are one unit of their own, outside the table's rows",
           len(note) == 1 and "runs on" in note[0].text and note[0].shape == "paragraph"
           and not any("guide" in x.text for x in u if x.shape != "paragraph"), _shown(u))
    expect("its label follows every other paragraph's, which keep theirs",
           [x.label for x in u if x.shape == "paragraph"] == ["p1", "p3", "p2"] and note[0].label == "p3", _shown(u))
    expect("a rule's text keeps its NOTE after a table: it is no candidate margin paragraph",
           [x.text for x in U.after_rule(list(enumerate(text.split("\n"), start=1)))] == ["Another rule applies."])
    expect("a NOTE after a paragraph still stays in it",
           [x.label for x in _seg("The rule applies.\n\nNOTE informative.")] == ["p1"])


def case_23_a_same_as_entry_stands_on_the_other_editions_own(expect):
    label, kinds = str, (lambda clause: {"SR", "GR"})
    units = {"9.9": _seg("The lock is held until the file is closed, as the rule says.")}
    dg = units["9.9"][0].digest
    records = _upheld({"8.8": units["9.9"]}, disposition=U.RESTATES, rules=["2002-GR-8.8.4-1"])

    def run(entry=None, theirs=None, words="w1", recs=records, other=()):
        ctx = _context(recs)
        named = {"unit": "p1", "digest": dg, "order": 0, "disposition": U.RESTATES, "rules": ["2002-GR-8.8.4-1"], "refuted": RECORDS}
        ctx.source = lambda y: U.Source({"8.8": {(dg, 0): {**named, **(theirs or {})}}}, {}, {"2002-GR-8.8.4-1": words},
                                        {"2002-GR-8.8.4-1": "8.8.4"}) if y == 2002 else None
        ctx.sections = {"GR-9.9.4-1": "9.9.4", "GR-9.9.4-2": "9.9.4"}
        ctx.clause_refusal = lambda clause, edition, theirs: f"{theirs} is not {clause}" if clause in other else None
        ctx.words = {"GR-9.9.4-1": "w1", "GR-9.9.4-2": "w2"}
        e = {"rules": ["GR-9.9.4-1"], "same-as": {"edition": 2002, "clause": "8.8", "digest": dg, "order": 0}, **(entry or {})}
        return U.audit(units, _decided(units, U.RESTATES, **e), label, kinds, ctx)
    expect.equal("a restates by identity stands on the other edition's UPHELD record", run(), [])
    for what, found in (
            ("other words", run(entry={"same-as": {"edition": 2002, "clause": "8.8", "digest": "zzz", "order": 0}})),
            ("an edition that cannot be read", run(entry={"same-as": {"edition": 2023, "clause": "8.8", "digest": dg, "order": 0}})),
            ("another disposition", run(theirs={"disposition": "GR"})),
            ("a rule of other words", run(entry={"rules": ["GR-9.9.4-2"]})),
            ("a clause of its title alone", run(other=["9.9"])),
            ("a rule of a clause of its title alone", run(other=["9.9.4"])),
            ("no record of its own", run(recs=[]))):
        expect(f"and is refused on {what}", len(found) == 1, found)


def case_24_a_reading_awaits_its_refuter_only_where_the_manifest_says_so(expect):
    label, kinds = str, (lambda clause: {"SR", "GR"})
    units = {"9.9": _seg("The following apply:")}
    read = _decided(units, U.NOT_A_RULE, **{"class": "lead-in", "why": "Introduces the list."})
    ctx = _context()
    expect("refused while the manifest does not say its readings await a refuter",
           any("names no refuter record" in f for f in U.audit(units, read, label, kinds, ctx)))
    ctx.awaiting = True
    expect.equal("it stands on the reader's reason where the manifest says so, and is counted",
                 (U.audit(units, read, label, kinds, ctx), U.awaiting(read)), ([], 1))
    expect("with no reason it is refused", len(U.audit(units, _decided(units, U.NOT_A_RULE, **{"class": "lead-in"}), label, kinds, ctx)) == 1)
    prose = {"9.9": _seg("A lock shall be held.")}
    expect("the class test still refuses a rule read as none", len(U.audit(prose, _decided(
        prose, U.NOT_A_RULE, **{"class": "lead-in", "why": "x"}), label, kinds, ctx)) >= 1)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
