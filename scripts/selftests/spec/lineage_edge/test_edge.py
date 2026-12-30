#!/usr/bin/env python3
"""The pairs of an edge between two editions the lineage does not link, on planted texts (DESIGN-conformance-suite.md
section 3.5): the pairing by words, each question the screen asks of what the words refer to, and what becomes of a pair."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # scripts/spec/lineage_edge.py
S = T.screen


def _rule(rid, text, section, kind="GR", ordinal=1, subject="MOVE statement", **more):
    return {"id": rid, "kind": kind, "section": section, "ordinal": ordinal, "subject": subject, "text": text, **more}


def _screen(older, newer, own_older=None, own_newer=None, register=None, behaviours=(), placed=None, sources=None):
    """A screen of planted rules and clause bodies; the triggers are this module's own mechanisms."""
    def clauses(own):
        return S.Clauses({c: c for c in own}, own, tuple(own))
    texts = {2002: clauses(own_older or {}), 2014: clauses(own_newer or {})}
    table = {"register": register or {}, "register-sources": sources or {}, "behaviours": placed or {},
             "triggers": [{"name": m, "mechanism": m, "params": {}, "reason": "planted"} for m in T.MECHANISMS]
             + [{"name": "construct", "mechanism": "pair-match", "params": {"accept": ["exact"]}, "reason": "planted"},
                {"name": "ambiguous", "mechanism": "pair-targets", "params": {"max": 1}, "reason": "planted"}]}
    s = S.Screen(2002, 2014, {r["id"]: r for r in older}, {r["id"]: r for r in newer}, [], table, [], texts.__getitem__,
                 lambda y: "", list(behaviours))
    s.pairs = T.pairs(s.rules.values(), s.newer_rules.values())
    return s


def _flags(s):
    return {name: set(m) for name, m in S.text_marks(s).items() if m}


def case_00_a_pair_is_the_same_kind_construct_and_words_once_clause_numbers_are_set_aside(expect):
    old = [_rule("o-1", "The item is moved as in 14.5.9, Overlapping operands.", "14.8.24.3"),
           _rule("o-2", "The item is moved.", "14.8.24.2", kind="SR"), _rule("o-3", "Shared words.", "14.8.24.3", ordinal=3)]
    new = [_rule("n-1", "The item is moved as in 14.6.9, Overlapping operands.", "14.9.24.3"),
           _rule("n-2", "The item is moved.", "14.9.24.3"), _rule("n-3", "Shared words.", "14.9.35.3", subject="SET statement")]
    got = {p["rule-id"]: (p["to"], p["match"]) for p in T.pairs(old, new)}
    expect.equal("a renumbered reference pairs, another kind does not, and another construct is marked so", got,
                 {"o-1": (["n-1"], "exact"), "o-3": (["n-3"], "other-subject")})


def case_01_several_rules_of_the_words_are_told_apart_by_clause_title_then_by_place(expect):
    words = "The type of this function is numeric."
    old = [_rule(f"o-{n}", words, f"15.{n}", kind="RV", subject="Intrinsic functions") for n in (7, 8)]
    new = [_rule(f"n-{n}", words, f"15.{n}", kind="RV", subject="Intrinsic functions") for n in (8, 9, 10)]
    titles = ({"15.7": "ACOS function", "15.8": "ANNUITY function"},
              {"15.8": "ACOS function", "15.9": "ANNUITY function", "15.10": "TRIM function"})
    expect.equal("the clause's title decides, and a function the newer text adds continues none", {p["rule-id"]: p["to"] for p in T.pairs(old, new, *titles)},
                 {"o-7": ["n-8"], "o-8": ["n-9"]})
    expect.equal("with no title the pair is shared", {p["match"] for p in T.pairs(old, new)}, {"shared"})
    block = _rule("o-1", words, "14.8.24.3")
    expect.equal("a block's title names no construct", T.construct_name(block, {"14.8.24.3": "General rules"}), "MOVE statement")
    twice = [_rule("o-1", words, "14.8.24.3", ordinal=1), _rule("o-2", words, "14.8.24.3", ordinal=2)]
    again = [_rule("n-1", words, "14.9.24.3", ordinal=1), _rule("n-2", words, "14.9.24.3", ordinal=2)]
    expect.equal("one construct's repeated sentence goes by its ordinal",
                 {p["rule-id"]: (p["to"], p["match"]) for p in T.pairs(twice, again)},
                 {"o-1": (["n-1"], "exact"), "o-2": (["n-2"], "exact")})


def case_02_a_clause_cited_whose_words_differ_flags_the_rule_that_cites_it(expect):
    old = [_rule("o-1", "See 14.5.9, Overlapping operands.", "14.8.24.3"),
           _rule("o-2", "See 14.5.4, Items.", "14.8.24.3", ordinal=2)]
    new = [_rule("n-1", "See 14.6.9, Overlapping operands.", "14.9.24.3"),
           _rule("n-2", "See 14.6.4, Items.", "14.9.24.3", ordinal=2)]
    s = _screen(old, new, {"14.5.9": "The result is undefined.", "14.5.4": "Same.\n## Page 400", "14.5.4.1": "Below 14.5.9."},
                {"14.6.9": "The result is defined.", "14.6.4": "Same.", "14.6.4.1": "Below 14.6.9."})
    expect.equal("only the rule whose cited clause differs; a renumbering or a page heading in a clause is no difference", _flags(s),
                 {"cited-clause": {"o-1"}})
    gone = _screen(old[:1], new[:1], {"14.5.9": "The result is undefined."}, {})
    expect.equal("a cited clause the text does not hold is asked about", _flags(gone), {"cited-clause": {"o-1"}})


def case_03_a_rule_cited_by_number_must_be_the_same_words_on_the_two_sides(expect):
    old = [_rule("o-1", "As in general rule 2.", "14.8.24.3"), _rule("o-2", "The sign is kept.", "14.8.24.3", ordinal=2)]
    new = [_rule("n-1", "As in general rule 2.", "14.9.24.3"), _rule("n-2", "The sign is kept.", "14.9.24.3", ordinal=2)]
    expect.equal("the rules of the number are one pair", _flags(_screen(old, new)), {})
    moved = [new[0], _rule("n-2", "Something new.", "14.9.24.3", ordinal=2),
             _rule("n-3", "The sign is kept.", "14.9.24.3", ordinal=3)]
    expect.equal("a renumbered rule is asked about", _flags(_screen(old, moved)), {"cited-rule": {"o-1"}})


def case_04_an_operand_that_stands_behind_other_keywords_flags_the_rule_that_names_it(expect):
    old = [_rule("o-f", "MOVE identifier-1 TO identifier-2", "14.8.24.1", kind="FMT"),
           _rule("o-1", "Identifier-9 aside, identifier-2 receives.", "14.8.24.3"),
           _rule("o-2", "The operand identifier-1 is sent.", "14.8.24.3", ordinal=2)]
    new = [_rule("n-f", "MOVE identifier-1 [ LENGTH identifier-3 ] INTO identifier-2", "14.9.24.1", kind="FMT"),
           _rule("n-1", "Identifier-9 aside, identifier-2 receives.", "14.9.24.3"),
           _rule("n-2", "The operand identifier-1 is sent.", "14.9.24.3", ordinal=2)]
    expect.equal("identifier-2 moved, identifier-1 did not", _flags(_screen(old, new)), {"format-operand": {"o-1"}})
    expect.equal("the places of the operands", T.operand_places([new[0]["text"]]),
                 {"identifier-1": frozenset({"MOVE"}), "identifier-3": frozenset({"LENGTH"}),
                  "identifier-2": frozenset({"INTO"})})


def case_05_an_exception_condition_whose_table_row_differs_flags_the_rule_that_names_it(expect):
    row = "| EC-SIZE-{0} | {1} | Too large |"
    old = [_rule("o-1", "EC-SIZE-A is set.", "14.8.24.3"), _rule("o-2", "EC-SIZE-B is set.", "14.8.24.3", ordinal=2)]
    new = [_rule("n-1", "EC-SIZE-A is set.", "14.9.24.3"), _rule("n-2", "EC-SIZE-B is set.", "14.9.24.3", ordinal=2)]
    s = _screen(old, new, {"14.5": row.format("A", "Fatal") + "\n" + row.format("B", "Fatal")},
                {"14.6": row.format("A", "Nonfatal") + "\n" + row.format("B", "Fatal")})
    expect.equal("the category of one row changed", _flags(s), {"exception-condition": {"o-1"}})


def case_06_a_rule_a_variant_names_is_flagged_and_a_behaviour_needs_its_variant(expect):
    old, new = [_rule("o-1", "Words.", "14.8.24.3")], [_rule("n-1", "Words.", "14.9.24.3")]
    for side in ("o-1", "n-1"):
        expect.equal(f"named by {side}", _flags(_screen(old, new, register={side: ["E.2-1"]})), {"register": {"o-1"}})
    behaviour = [{"id": "b-1", "changedIn": 2014}, {"id": "later", "changedIn": 2023}]
    placed = {"b-1": {"sections": ["14.8.24"], "why": "w", "source": "VCR-7.1"}}
    good = _screen(old, new, behaviours=behaviour, placed=placed, sources={"VCR-7.1": "variant"})
    expect.equal("a behaviour judged a variant; one of a later edge is not asked", T.behaviour_errors(good), [])
    for name, p, src in (("a not-variant", placed, {"VCR-7.1": "not-variant"}), ("no source", {"b-1": {}}, {}),
                         ("no place", {}, {})):
        found = T.behaviour_errors(_screen(old, new, behaviours=behaviour, placed=p, sources=src))
        expect(f"{name} is an error", len(found) == 1 and "b-1" in found[0], str(found))


def case_07_an_unflagged_pair_continues_and_every_other_newer_rule_is_owed_a_read(expect):
    old = [_rule("o-1", "Kept.", "14.8.24.3"), _rule("o-2", "See 14.5.9.", "14.8.24.3", ordinal=2),
           _rule("o-3", "Gone.", "14.8.24.3", ordinal=3)]
    new = [_rule("n-1", "Kept.", "14.9.24.3"), _rule("n-2", "See 14.6.9.", "14.9.24.3", ordinal=2),
           _rule("n-3", "Reworded.", "14.9.24.3", ordinal=3)]
    doc = T.document("2002|2014", _screen(old, new, {"14.5.9": "a b"}, {"14.6.9": "a c"}), {})
    expect.equal("continued", doc["continued"], {"n-1": "o-1"})
    expect.equal("owed, with the flag to answer or no counterpart",
                 {r: (o["counterpart-2002"], sorted(o["flags"])) for r, o in doc["owed"].items()},
                 {"n-2": (["o-2"], ["cited-clause"]), "n-3": ([], [])})


def case_08_a_file_computed_from_other_content_credits_nothing(expect):
    import json
    import tempfile
    from pathlib import Path
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        (root / "text.md").write_text("The rule.\n", encoding="utf-8", newline="\n")
        digest = T.lineage.content_digest(root / "text.md")
        pairs = root / "pairs.json"
        pairs.write_text(json.dumps({"read-from": {"text.md": digest}, "continued": {"n-1": "o-1"}}), encoding="utf-8", newline="\n")
        expect.equal("the pairs of the texts the tree holds", T.lineage.edge_continued_by(pairs, root), {"n-1": "o-1"})
        (root / "text.md").write_text("The rule.\r\n", encoding="utf-8", newline="")
        expect.equal("line ends are no content", T.lineage.edge_continued_by(pairs, root), {"n-1": "o-1"})
        (root / "text.md").write_text("Another rule.\n", encoding="utf-8", newline="\n")
        try:
            T.lineage.edge_continued_by(pairs, root)
            expect("a changed text is refused", False, "no error")
        except SystemExit as e:
            expect("a changed text is refused, naming it and the command", "text.md" in str(e) and "--write" in str(e), str(e))


def _titled(older, newer, own_older, own_newer, sets=()):
    """`_screen` whose clause bodies are given as {clause: (title, body)}, with the general names of `named-set`."""
    s = _screen(older, newer)
    texts = {y: S.Clauses({c: t for c, (t, _) in own.items()}, {c: b for c, (_, b) in own.items()}, tuple(own))
             for y, own in ((2002, own_older), (2014, own_newer))}
    s.clauses = texts.__getitem__
    next(t for t in s.table["triggers"] if t["name"] == "named-set")["params"] = {"sets": list(sets)}
    return s


def case_09_a_range_of_clauses_cites_every_clause_inside_it(expect):
    text = "The values are given in {}.1 through {}.3."
    old, new = [_rule("o-1", text.format("9.1.12", "9.1.12"), "9.1.12")], [_rule("n-1", text.format("9.1.13", "9.1.13"), "9.1.13")]
    own = {"9.1.12.1": "One.", "9.1.12.2": "Two.", "9.1.12.2.1": "Below two.", "9.1.12.3": "Three.", "9.1.12.4": "Beyond."}
    newer = {c.replace("9.1.12", "9.1.13"): b for c, b in own.items()}
    expect.equal("the clauses between the two ends, on their level", T.cited_clauses(old[0]["text"], own), ["9.1.12.1", "9.1.12.2", "9.1.12.3"])
    expect.equal("two clauses joined by `and` are no range", T.cited_clauses("See 9.1.12.1 and 9.1.12.3.", own), ["9.1.12.1", "9.1.12.3"])
    expect.equal("a title may stand between the ends", T.cited_clauses("See 9.1.12.1, Successful completion, through 9.1.12.3, Other.", own),
                 ["9.1.12.1", "9.1.12.2", "9.1.12.3"])
    expect.equal("the same clauses inside", _flags(_screen(old, new, own, newer | {"9.1.13.4": "Changed beyond."})), {})
    for what, change in (("inside", {"9.1.13.2": "Two, changed."}), ("below one inside", {"9.1.13.2.1": "Changed."})):
        expect.equal(f"a clause {what} differs", _flags(_screen(old, new, own, newer | change)), {"cited-clause": {"o-1"}})
    fewer = {c: b for c, b in newer.items() if not c.startswith("9.1.13.2")}
    expect.equal("a range that lost a clause", _flags(_screen(old, new, own, fewer)), {"cited-clause": {"o-1"}})


def case_10_a_set_named_by_its_container_flags_the_rule_when_the_set_changed(expect):
    def sides(text, printed_newer, body_newer="Same.", kind="GR"):
        texts = ({"11.8": ("OPTIONS paragraph", "Same."), "11.8.1": ("General format", "")},
                 {"11.9": ("OPTIONS paragraph", body_newer), "11.9.1": ("General format", "")})
        old = [_rule("o-f", "OPTIONS. [ arithmetic-clause ]", "11.8.1", kind="FMT", subject="OPTIONS paragraph"),
               _rule("o-1", text, "14.8.24.3", kind=kind)]
        new = [_rule("n-f", printed_newer, "11.9.1", kind="FMT", subject="OPTIONS paragraph"), _rule("n-1", text, "14.9.24.3", kind=kind)]
        return _flags(_titled(old, new, *texts)).get("named-set", set())
    same, larger = "OPTIONS. [ arithmetic-clause ]", "OPTIONS. [ arithmetic-clause ] [ rounding-clause ]"
    clauses = "The clauses in the OPTIONS paragraph apply to every contained element."
    expect.equal("the paragraph prints another clause", sides(clauses, larger), {"o-1"})
    expect.equal("the paragraph prints the same clauses", sides(clauses, same), set())
    expect.equal("one clause of a paragraph is named, not the set", sides("The ARITHMETIC clause in the OPTIONS paragraph applies.", larger), set())
    expect.equal("the members left out", sides("An OPTIONS paragraph without any optional clauses is implied.", larger), {"o-1"})
    expect.equal("a word before the container's name", sides("The clauses of the associated OPTIONS paragraph apply.", larger), {"o-1"})
    expect.equal("a container no text titles is asked about", sides("The clauses in the CHOICES paragraph apply.", same), {"o-1"})
    rules = "The item is described by the rules of the OPTIONS paragraph."
    expect.equal("what the whole clause settles: its words differ", sides(rules, same, "Changed."), {"o-1"})
    expect.equal("what the whole clause settles: its words are the same", sides(rules, same), set())
    for deferral in ("The argument is such that an OPTIONS paragraph is valid.", "The rules are the same as for an OPTIONS paragraph."):
        expect.equal(f"another construct's rules by validity: {deferral}", (sides(deferral, same, "Changed."), sides(deferral, same)), ({"o-1"}, set()))


def case_11_the_members_of_the_own_format_and_a_set_known_by_a_general_name(expect):
    def sides(text, printed_newer, words_newer="ABS SUM", sets=()):
        old = [_rule("o-f", "MOVE a [ b-phrase ]", "14.8.24.1", kind="FMT"), _rule("o-1", text, "14.8.24.2", kind="SR")]
        new = [_rule("n-f", printed_newer, "14.9.24.1", kind="FMT"), _rule("n-1", text, "14.9.24.2", kind="SR")]
        texts = ({"14.8.24": ("MOVE statement", ""), "8.11": ("Intrinsic function names", "ABS SUM")},
                 {"14.9.24": ("MOVE statement", ""), "8.11": ("Intrinsic function names", words_newer)})
        return _flags(_titled(old, new, *texts, sets=sets)).get("named-set", set())
    order = "The remaining phrases may appear in any order."
    expect.equal("the rule's own format prints another phrase", sides(order, "MOVE a [ b-phrase ] [ c-phrase ]"), {"o-1"})
    expect.equal("the rule's own format is the same", sides(order, "MOVE a [ b-phrase ]"), set())
    names = [["the names", "names of the intrinsic functions", "8.11", "8.11"]]
    text, form = "None of the names of the intrinsic functions is a user-defined word.", "MOVE a [ b-phrase ]"
    expect.equal("a set known by a general name grew", sides(text, form, "ABS CONCATENATE SUM", names), {"o-1"})
    expect.equal("the set is the same", sides(text, form, sets=names), set())


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
