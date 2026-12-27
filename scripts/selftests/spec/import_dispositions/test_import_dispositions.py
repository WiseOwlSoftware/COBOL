#!/usr/bin/env python3
"""The import of a disposition campaign's records on planted data: the latest slice's record wins, an
OVERTURNED refuter record's correction wins over its reader's disposition, a `restates` or `not-a-rule` stands only on
an UPHELD record of its own slice, a hold leaves its unit pending, a `restates` chain resolves, the `not-rules` blocks
take their records; and each refusal fires on its planted failure: a stale key imported, a refutation ignored, a
pending unit with no record."""
import copy
import sys

import fixtures as F
import selftest_cases
from standard_streams import ensure_utf8

M = selftest_cases.subject(__file__)   # scripts/spec/import_dispositions.py
import clause_identity as I  # noqa: E402  (beside the subject)


def _row_id(kind, clause, label):
    return f"1985-{kind}-{clause.split(':')[1]}-{label}"


#: The tree: two clauses' units, each (label, digest, order).
TREE = {"§1985:IV.1": [("p1", "aaa", 0), ("p2", "bbb", 0), ("p3", "ccc", 0)],
        "§1985:IV.2": [("p1", "ddd", 0), ("p2", "eee", 0)]}


def _r(clause, unit, digest, disposition, **more):
    return {"clause": clause, "unit": unit, "digest": digest, "order": 0, "disposition": disposition, **more}


def _ref(clause, unit, digest, outcome, **more):
    return {"clause": clause, "unit": unit, "digest": digest, "outcome": outcome, "refuter": "planted", **more}


def _slices():
    first = ("85u-01", [_r("§1985:IV.1", "p1", "aaa", "GR", definitional=True),
                        _r("§1985:IV.1", "p2", "bbb", "restates", rules=["1985-GR-IV.1-p1"]),
                        _r("§1985:IV.1", "p3", "ccc", "not-a-rule", **{"class": "lead-in"}),
                        _r("§1985:IV.2", "p1", "ddd", "SR"),
                        _r("§1985:IV.2", "p9", "zzz", "GR")],          # a key a re-segmentation retired
             [_ref("§1985:IV.1", "p2", "bbb", "UPHELD"), _ref("§1985:IV.1", "p3", "ccc", "OVERTURNED", corrected="SR"),
              _ref("§1985:IV.2", "p1", "ddd", "OVERTURNED", corrected="restates 1985-GR-IV.1-p2")])
    second = ("85r-01", [_r("§1985:IV.2", "p1", "ddd", "restates", rules=["1985-GR-IV.1-p2"]),
                         _r("§1985:IV.2", "p2", "eee", "GR", hold="a later list")],
              [_ref("§1985:IV.2", "p1", "ddd", "UPHELD")])
    return [first, second]


SKIP = [{"clause": "§1985:IV.2", "unit": "p9", "digest": "zzz", "order": 0, "file": "85u-01.json"}]


def _decide(slices=None, skip=SKIP, tree=TREE):
    return M.decide(tree, slices if slices is not None else _slices(), skip, lambda n: f"refutations/{n}-refute.jsonl",
                    _row_id)


def case_01_the_records_decide_every_unit(expect):
    out = _decide()
    expect.equal("no refusal", out.refusals, [])
    e = {(c, k[0]): v for c, es in out.entries.items() for k, v in es.items()}
    # A reader's `definitional` advice never rides into the manifest: the arm is the store derivation's.
    expect.equal("a reader's row stands, its definitional advice left behind", e["§1985:IV.1", "aaa"],
                 {"unit": "p1", "digest": "aaa", "order": 0, "disposition": "GR"})
    expect.equal("an OVERTURNED record's correction wins over its reader", e["§1985:IV.1", "ccc"]["disposition"], "SR")
    expect.equal("the later slice wins, and its UPHELD record lets a restates stand",
                 (e["§1985:IV.2", "ddd"]["disposition"], e["§1985:IV.2", "ddd"]["refuted"]),
                 ("restates", "refutations/85r-01-refute.jsonl"))
    expect.equal("a hold leaves its unit pending", e["§1985:IV.2", "eee"]["disposition"], "pending")
    expect.equal("a restates of a unit that restates resolves to that unit's rules",
                 (e["§1985:IV.2", "ddd"]["rules"], e["§1985:IV.2", "ddd"]["restated_via"]),
                 (["1985-GR-IV.1-p1"], ["1985-GR-IV.1-p2"]))


def case_02_a_stale_key_imported_is_refused(expect):
    out = _decide(skip=[])
    expect("a record of a key no unit of the tree has", any("no unit of the tree has this key" in f
                                                            for f in out.refusals), out.refusals)
    phantom = SKIP + [{"clause": "§1985:IV.2", "unit": "p8", "digest": "yyy", "order": 0, "file": "85u-01.json"}]
    expect("a skip no record holds", any("a skip no record holds" in f for f in _decide(skip=phantom).refusals))


def case_03_a_refutation_ignored_is_refused(expect):
    slices = _slices()
    slices[1] = ("85r-01", slices[1][1], [])            # the restates' UPHELD record never written
    out = _decide(slices)
    expect("a restates whose correction no later record upholds", any(
        "IV.2 p1" in f and "no UPHELD refuter record" in f and "OVERTURNED" not in f for f in out.refusals),
        out.refusals)
    slices = _slices()[:1]                               # the OVERTURNED correction to restates, never refuted itself
    slices[0][1][3]["disposition"] = "SR"
    out = _decide([slices[0], ("85r-01", [_r("§1985:IV.2", "p2", "eee", "GR")], [])])
    expect("a row an earlier refuter OVERTURNED to restates stays out of nothing without a later UPHELD record",
           any("IV.2 p1" in f and "OVERTURNED it" in f for f in out.refusals), out.refusals)
    slices = _slices()
    slices[0][2][0] = _ref("§1985:IV.1", "p2", "bbb", "OVERTURNED", corrected="GR")
    e = _decide(slices).entries["§1985:IV.1"]["bbb", 0]
    expect.equal("an OVERTURNED restates is the correction's row, never the reader's restates", e["disposition"], "GR")


def case_04_a_pending_unit_with_no_record_is_refused(expect):
    tree = copy.deepcopy(TREE)
    tree["§1985:IV.2"].append(("p3", "fff", 0))
    expect("a unit of the tree no record disposes", any("IV.2 p3: a unit of the tree with no record" in f
                                                       for f in _decide(tree=tree).refusals))


def case_05_the_blocks_take_their_records(expect):
    # 1985's 85b-01: refuter records of declared not-rules blocks alone (no reader record), one slice of them.
    declared = {"§1985:II.1": {"disposition": "not-rules"}, "§1985:II.2": {"disposition": "not-rules"},
                "§1985:II.3": {"disposition": "rules", "kind": "GR"}}
    measured = {"§1985:II.1": {"digest": "d1"}, "§1985:II.2": {"digest": "d2"}, "§1985:II.3": {"digest": "d3"}}
    recs = [{"unit": "§1985:II.1", "digest": "old", "outcome": "UPHELD"},
            {"unit": "§1985:II.2", "digest": "d2", "outcome": "OVERTURNED", "corrected": "GR"}]

    def path_of(name):
        return f"refutations/{name}-refute.jsonl"
    blocks, committed, refused = M.dispose_blocks(declared, measured, [("85b-01", [], recs)], path_of)
    expect.equal("an upheld block names its record and the digest its text has now; an overturned one is pending",
                 (blocks["§1985:II.1"].get("refuted"), blocks["§1985:II.1"]["digest"], blocks["§1985:II.2"]["disposition"],
                  committed["85b-01"][0]["digest"], committed["85b-01"][0]["digest_read"], refused),
                 ("refutations/85b-01-refute.jsonl", "d1", "pending", "d1", "old", []))
    expect.equal("a rules block no record names is left as declared", blocks["§1985:II.3"], declared["§1985:II.3"])
    _b, _c, refused = M.dispose_blocks(declared, measured, [("85b-01", [], recs[:1])], path_of)
    expect("a not-rules block with no record is refused", any("§1985:II.2" in f and "no refuter record" in f
                                                             for f in refused), refused)
    # A slice's reader records of its blocks: the latest wins, corrected by its own slice's refuter.
    declared = {"7.1": {"disposition": "pending", "ordinals": 2}, "7.2": {"disposition": "pending", "ordinals": 2},
                "7.3": {"disposition": "pending", "ordinals": 2}}
    measured = {c: {"digest": c} for c in declared}
    slices = [("02u-01", [{"clause": "7.1", "disposition": "not-rules", "reason": "r1"},
                          {"clause": "7.2", "disposition": "rules", "kind": "GR"},
                          {"clause": "7.3", "disposition": "rules", "kind": "GR"}],
               [{"unit": "7.1", "clause": "7.1", "digest": "7.1", "outcome": "UPHELD"},
                {"unit": "7.2", "clause": "7.2", "digest": "7.2", "outcome": "OVERTURNED", "corrected": "units"},
                {"clause": "7.3", "unit": "p1", "digest": "x", "outcome": "UPHELD"}]),     # a unit's: passed over
              ("02u-02", [{"clause": "7.3", "disposition": "rules", "kind": {"items": {"1": "GR", "2": "SR"}}}], [])]
    blocks, committed, refused = M.dispose_blocks(declared, measured, slices, path_of)
    expect.equal("not-rules on its UPHELD record; an OVERTURNED rules takes its whole correction; the later slice wins",
                 ([blocks[c]["disposition"] for c in ("7.1", "7.2", "7.3")], blocks["7.3"]["kind"], refused,
                  sorted(r["unit"] for r in committed["02u-01"])),
                 (["not-rules", "units", "rules"], {"items": {"1": "GR", "2": "SR"}}, [], ["7.1", "7.2"]))
    for bad, why in (({"clause": "7.3", "disposition": "rules", "kind": "XX"}, "kind 'XX'"),
                     ({"clause": "7.3", "disposition": "rules", "kind": {"items": {"1": "GR"}}}, "not the list's 2 items"),
                     ({"clause": "7.3", "disposition": "not-rules"}, "no UPHELD refuter record"),
                     ({"clause": "7.9", "disposition": "rules", "kind": "GR"}, "no block of the manifest")):
        _b, _c, refused = M.dispose_blocks(declared, measured, slices[:1] + [("02u-02", [bad], [])], path_of)
        expect(f"refused: {why}", any(why in f for f in refused), refused)
    # A several-list block takes a `sublists` map naming each list; an `items` map numbered on across its lists (the
    # reader record of §2002:8.3.1.1.1, five lists) would type only the first list's rules.
    listed = {"7.3": {"disposition": "pending", "ordinals": 4, "lists": 2}}
    for kind, why in (({"items": {"1": "GR", "2": "GR", "3": "SR", "4": "SR"}}, "an items map of a block of 2 lists"),
                      ({"sublists": {"1": "GR"}}, "not the block's 2 lists"),
                      ({"sublists": {"1": "GR", "2": "SR", "3": "SR"}}, "not the block's 2 lists")):
        _b, _c, refused = M.dispose_blocks(listed, measured, [("02u-02", [{"clause": "7.3", "disposition": "rules",
                                                                           "kind": kind}], [])], path_of)
        expect(f"refused: {why}", any(why in f for f in refused), refused)
    ok, _c, refused = M.dispose_blocks(listed, measured, [("02u-02", [{"clause": "7.3", "disposition": "rules", "kind": {
        "sublists": {"1": "GR", "2": {"items": {"1": "SR", "2": "GR"}}}}}], [])], path_of)
    expect.equal("a sublists map naming each list, one of them by item, stands", (refused, ok["7.3"]["disposition"]),
                 ([], "rules"))
    _b, _c, refused = M.dispose_blocks(declared, {}, slices, path_of)
    expect("a block the scan does not measure is refused", any("does not measure" in f for f in refused), refused)
    _b, _c, refused = M.dispose_blocks(declared, measured, slices[1:], path_of)
    expect("a pending block no record decides is refused", any("7.1: a pending block no record decides" in f
                                                              for f in refused), refused)


def case_06_an_earlier_imports_entries_stand(expect):
    # A later campaign (85w) disposes only the units still pending: every other unit keeps the entry an earlier import
    # wrote, and a pending unit no slice holds is still refused.
    tree = copy.deepcopy(TREE)
    tree["§1985:IV.2"].append(("p3", "fff", 0))
    tree["§1985:IV.2"].append(("p4", "ggg", 0))
    standing = {("§1985:IV.2", "fff", 0): {"unit": "p3", "digest": "fff", "order": 0, "disposition": "GR"},
                ("§1985:IV.2", "ggg", 0): {"unit": "p4", "digest": "ggg", "order": 0, "disposition": "pending"}}
    out = M.decide(tree, _slices(), SKIP, lambda n: f"refutations/{n}-refute.jsonl", _row_id, standing)
    expect.equal("a decided entry no slice holds stands, untouched", out.entries["§1985:IV.2"].get(("fff", 0)),
                 standing["§1985:IV.2", "fff", 0])
    expect("a PENDING entry no slice holds is a unit with no record",
           any("IV.2 p4: a unit of the tree with no record" in f for f in out.refusals), out.refusals)
    expect.equal("the standing units are told apart from the decided", out.standing, {("§1985:IV.2", "fff", 0)})
    tree["§1985:IV.2"].pop()
    slices = _slices()
    slices[1][1].append(_r("§1985:IV.2", "p3", "fff", "SR"))
    out = M.decide(tree, slices, SKIP, lambda n: f"refutations/{n}-refute.jsonl", _row_id, standing)
    expect.equal("a slice holding a standing unit's key decides it again", out.entries["§1985:IV.2"]["fff", 0]
                 ["disposition"], "SR")


def case_07_a_restates_is_verified_against_the_catalog_and_this_import(expect):
    # 85w-05's p170 restates 1985-GR-III.2-p173, a row of its own slice: an id of THE SAME import stands, a catalog id
    # stands, and an id neither has is refused at the import (it would otherwise surface only after the mint).
    catalog = {"1985-GR-IV.9-3"}
    slices = _slices()
    slices[1][1][0]["rules"] = ["1985-GR-IV.1-p2", "1985-GR-IV.9-3"]
    out = M.decide(TREE, slices, SKIP, lambda n: f"refutations/{n}-refute.jsonl", _row_id, None, catalog)
    expect.equal("a row of this import and a catalog row both stand", out.refusals, [])
    expect.equal("the chain still resolves through this import's restates",
                 sorted(out.entries["§1985:IV.2"]["ddd", 0]["rules"]), ["1985-GR-IV.1-p1", "1985-GR-IV.9-3"])
    slices = _slices()
    slices[1][1][0]["rules"] = ["1985-GR-IV.1-p7"]
    out = M.decide(TREE, slices, SKIP, lambda n: f"refutations/{n}-refute.jsonl", _row_id, None, catalog)
    expect("an id no catalog row and no unit of the import is", any(
        "restates 1985-GR-IV.1-p7, which is no row of the catalog" in f for f in out.refusals), out.refusals)


def case_07b_an_iso_edition_imports_by_its_bare_clause_and_its_own_ids(expect):
    # 2002's manifest keys a clause by its bare number and its mint spells a unit's row with the ISO
    # edition's `rule_id` (`2002-GR-8.8.1.3.1.3-p2`); the import decides by the same rules, one function for every edition.
    import extract_rule_catalog as E  # noqa: PLC0415
    ed = E.ISO[2002]

    def row_id(kind, clause, label):
        return ed.rule_id(kind, clause, label)
    tree = {"8.8.1.3.1.3": [("p1", "aaa", 0), ("p2", "bbb", 0)], "6.1": [("p1", "ccc", 0)]}
    slices = [("02u-01", [_r("8.8.1.3.1.3", "p1", "aaa", "not-a-rule", **{"class": "lead-in"}),
                          _r("8.8.1.3.1.3", "p2", "bbb", "GR"),
                          _r("6.1", "p1", "ccc", "restates", rules=["2002-GR-8.8.1.3.1.3-p2", "2002-SR-6.1-3"])],
               [_ref("8.8.1.3.1.3", "p1", "aaa", "UPHELD"), _ref("6.1", "p1", "ccc", "UPHELD")])]
    out = M.decide(tree, slices, [], lambda n: f"{M.into(2002)}/{n}-refute.jsonl", row_id, None, {"2002-SR-6.1-3"})
    expect.equal("a 2002 slice imports: a row of the same import and a catalog row both stand", out.refusals, [])
    expect.equal("the refuter records are committed beside the 2002 manifest",
                 out.entries["6.1"]["ccc", 0]["refuted"], "docs/rearchitecture/spec-dispositions-2002/02u-01-refute.jsonl")
    slices[0][1][2]["rules"] = ["2002-GR-8.8.1.3.1.3-p1"]
    out = M.decide(tree, slices, [], lambda n: f"{M.into(2002)}/{n}-refute.jsonl", row_id, None, {"2002-SR-6.1-3"})
    expect("a restates of a 2002 unit disposed not-a-rule is refused", any(
        "restates 2002-GR-8.8.1.3.1.3-p1, whose unit is not-a-rule" in f for f in out.refusals), out.refusals)
    expect.equal("every edition whose manifest disposes units is importable", M.EDITIONS, (1985, 2002, 2014, 2023))


def case_08_a_committed_record_states_the_disposition_it_upheld(expect):
    # The branch review of train-1985-d: an UPHELD record that spells only the kind (or none) is committed with the rules
    # or the class of the reader record it judged, so the audit refuses an entry edited after it (text_units).
    out = _decide()
    recs = {(r["clause"], r["digest"]): r for rs in out.records.values() for r in rs}
    expect.equal("a restates record gains its reader's rules and kind",
                 (recs["§1985:IV.1", "bbb"]["disposition"], recs["§1985:IV.1", "bbb"]["rules"]),
                 ("restates", ["1985-GR-IV.1-p1"]))
    expect.equal("an OVERTURNED record gains nothing",
                 M.judged_fields({"outcome": "OVERTURNED", "corrected": "SR"}, {"disposition": "restates", "rules": ["x"]}),
                 {})
    expect.equal("a not-a-rule record gains its reader's class",
                 M.judged_fields({"outcome": "UPHELD", "disposition": "not-a-rule"},
                                 {"disposition": "not-a-rule", "class": "data"}), {"class": "data"})
    expect.equal("a record that spells its own rules keeps them",
                 M.judged_fields({"outcome": "UPHELD", "disposition": "restates 1985-GR-IV.1-p1"},
                                 {"disposition": "restates", "rules": ["1985-GR-IV.1-p9"]}), {})
    expect.equal("a record of another kind than its reader's gains nothing",
                 M.judged_fields({"outcome": "UPHELD", "disposition": "GR"}, {"disposition": "restates", "rules": ["x"]}),
                 {})


def case_09_a_real_2002_block_record_is_written(expect):
    # Two real 2002 block records copied unchanged into fixtures.BLOCKS_2002, 02u-10's not-rules
    # §2002:8.5.1.2.1 with its UPHELD refuter record and 02u-01's rules §2002:6 with its items map, written through the
    # one block-disposition writer against the 2002 scan's block key.
    fx = F.BLOCKS_2002
    declared = {b["clause"]: b["declared"] for b in fx}
    measured = {b["clause"]: b["measured"] for b in fx}
    slices = [(b["slice"], [b["reader"]], b["refuters"]) for b in fx]
    blocks, committed, refused = M.dispose_blocks(declared, measured, slices,
                                                  lambda n: f"{M.into(2002)}/{n}-refute.jsonl")
    expect.equal("no refusal", refused, [])
    nr, rules = blocks["8.5.1.2.1"], blocks["6"]
    read = fx[0]["refuters"][0]["digest"]
    expect.equal("the not-rules block stands on its UPHELD record, whose digest is the 2002 block key",
                 (nr["disposition"], nr["digest"], nr["refuted"], committed["02u-10"][0]["digest"],
                  "digest_read" in committed["02u-10"][0]),
                 ("not-rules", read, "docs/rearchitecture/spec-dispositions-2002/02u-10-refute.jsonl", read, False))
    expect.equal("the rules block takes its reader's items map and the block key, and no refuter file",
                 (rules["disposition"], rules["kind"], rules["digest"], "refuted" in rules, "02u-01" in committed),
                 ("rules", {"items": {"1": "GR", "2": "GR", "3": "SR"}}, measured["6"]["digest"], False, False))
    expect("each why names its slice", "02u-10" in nr["why"] and "02u-01" in rules["why"], (nr["why"], rules["why"]))


def case_10_a_restates_may_name_an_item_of_a_rules_block(expect):
    # 2002's 7.1 p1 restates 2002-GR-7.1-1..3, the items of the block 7.1 the same import decides
    # `rules`; an item past the scan's ordinals, an item the kind map does not type and a row of a several-list block
    # (whose sub-list lengths the scan does not measure) are not ids the block mints.
    import extract_rule_catalog as E  # noqa: PLC0415
    ed = E.ISO[2002]

    def row_id(kind, clause, label):
        return ed.rule_id(kind, clause, label)
    blocks = {"7.1": {"disposition": "rules", "kind": "GR"},
              "6": {"disposition": "rules", "kind": {"items": {"1": "GR", "3": "SR"}}},
              "3.3": {"disposition": "rules", "kind": "GR"},
              "8.5.1.2.1": {"disposition": "not-rules"}, "_doc": {"disposition": "rules", "kind": "GR"}}
    measured = {"7.1": {"ordinals": 3, "lists": 1}, "6": {"ordinals": 3, "lists": 1},
                "3.3": {"ordinals": 4, "lists": 2}, "8.5.1.2.1": {"ordinals": 2, "lists": 1}}
    expect.equal("each item of a one-list rules block, typed by its kind map",
                 sorted(M.block_row_ids(blocks, measured, row_id)),
                 ["2002-GR-6-1", "2002-GR-7.1-1", "2002-GR-7.1-2", "2002-GR-7.1-3", "2002-SR-6-3"])
    tree = {"7.1": [("p1", "aaa", 0)]}
    slices = [("02u-03", [_r("7.1", "p1", "aaa", "restates", rules=["2002-GR-7.1-1", "2002-GR-7.1-3"])],
               [_ref("7.1", "p1", "aaa", "UPHELD")])]
    ids = M.block_row_ids(blocks, measured, row_id)
    out = M.decide(tree, slices, [], lambda n: f"{M.into(2002)}/{n}-refute.jsonl", row_id, None, ids)
    expect.equal("a restates of the block's items stands", out.refusals, [])
    slices[0][1][0]["rules"] = ["2002-GR-7.1-4"]
    out = M.decide(tree, slices, [], lambda n: f"{M.into(2002)}/{n}-refute.jsonl", row_id, None, ids)
    expect("an item past the list's ordinals is refused", any(
        "restates 2002-GR-7.1-4, which is no row of the catalog" in f for f in out.refusals), out.refusals)


def case_11_an_entry_a_rules_block_absorbs_leaves_only_by_a_skip(expect):
    # §2002:8.8.2 Table 5, decided row by row while its block is pending,
    # is printed in rule 5 of the block the same import admits, so the tree has no unit of it. Its entry leaves the
    # manifest when a --skip key names it, and an entry no unit has and no skip names fails the write loudly.
    listed = [{"unit": "p1", "digest": "aaa"}, {"unit": "T5.1", "digest": "ttt"}, {"unit": "p2", "digest": "bbb"}]
    decided = {("aaa", 0): {"unit": "p1", "digest": "aaa", "disposition": "GR"},
               ("bbb", 0): {"unit": "p2", "digest": "bbb", "disposition": "SR"}}
    skip = [{"clause": "8.8.2", "unit": "T5.1", "digest": "ttt", "order": 0, "file": "02u-41.json"}]
    expect.equal("the decided entries in the manifest's order, the skipped one gone",
                 M.clause_entries("8.8.2", listed, decided, skip), [decided["aaa", 0], decided["bbb", 0]])
    for other in ([], [dict(skip[0], clause="8.8.1.1")], [dict(skip[0], order=1)]):
        try:
            M.clause_entries("8.8.2", listed, decided, other)
            expect("an entry no unit has and no skip of its clause and key names is refused", False, other)
        except SystemExit as e:
            expect("an entry no unit has and no skip of its clause and key names is refused",
                   "8.8.2 T5.1" in str(e) and "no --skip key names" in str(e), str(e))


def _edition(year, text, decided=None, blocks=None, rows=None, measured=None):
    """An edition of planted clauses: `text` clause => its paragraphs, `decided` clause => label => disposition fields."""
    import text_units as U  # noqa: PLC0415
    units = {c: U.segment([(i, l) for i, l in enumerate("\n\n".join(ps).split("\n"), 1)]) for c, ps in text.items()}
    entries = {c: {(u.digest, o): {"digest": u.digest, "order": o, **(decided or {}).get(c, {}).get(u.label, {"disposition": "pending"})}
                   for u, o in U.keyed(us)} for c, us in units.items()}
    titles = {"9": "File handling", "9.1": "Locks", "9.2": "CLOSE statement", "9.2.3": "General rules",
              "8": "File handling", "8.1": "Locks", "8.2": "CLOSE statement", "8.2.3": "General rules", "7": "Tasks", "7.7": "Waits",
              "9.4": "Alphanumeric operands", "9.4.1": "Standard comparison", "9.5": "National operands", "9.5.1": "Standard comparison",
              "8.4": "Alphanumeric operands", "8.4.1": "Standard comparison", "8.5": "National operands", "8.5.1": "Standard comparison"}
    # A clause this edition is given neither text, block nor row of is none of its clauses.
    held = {*text, *(measured or {}), *(r["section"] for r in (rows or {}).values())}
    titles = {c: t for c, t in titles.items() if any(h == c or h.startswith(c + ".") for h in held)}
    lines = {c: frozenset(text.get(c, [f"The rules of {t}."])) for c, t in titles.items()}
    return M.Edition(year, units, measured or {}, blocks or {}, entries, rows or {}, I.Clauses(year, titles, lines))


def case_12_a_disposition_is_carried_by_words_and_subject(expect):
    held = "The lock is held until the file is closed."
    old = _edition(2002, {"8.1": ["A lock is a hold on a record.", "A file has locks.", "A lock waits."], "7.7": ["A wait ends."]},
                   {"8.1": {"p1": {"disposition": "GR"}, "p2": {"disposition": "restates", "rules": ["2002-GR-8.2.3-1"]},
                            "p3": {"disposition": "restates", "rules": ["2002-GR-8.2.3-2"]}}, "7.7": {"p1": {"disposition": "GR"}}},
                   rows={"2002-GR-8.2.3-1": {"section": "8.2.3", "kind": "GR", "text": held},
                         "2002-GR-8.2.3-2": {"section": "8.2.3", "kind": "GR", "text": "A wait is ten seconds."}})
    new = _edition(2014, {"9.1": ["A lock is a hold on a record.", "A file has locks.", "A lock waits.", "A lock is new.", "A wait ends."]},
                   rows={"2014-GR-9.2.3-7": {"section": "9.2.3", "kind": "GR", "text": held},
                         "2014-GR-9.2.3-8": {"section": "9.2.3", "kind": "GR", "text": "A wait is nine seconds."}})
    out, left = M.carry(new, [old], lambda kind, clause, label: f"2014-{kind}-{clause}-{label}")
    got = {e["unit"]: e for e in out["9.1"].values()}
    expect.equal("the units of the same words and subject are carried, a restates to this edition's rule of the same words",
                 {k: (v["disposition"], v.get("rules")) for k, v in got.items()},
                 {"p1": ("GR", None), "p2": ("restates", ["2014-GR-9.2.3-7"])})
    expect.equal("each names its source", {(v["same-as"]["edition"], v["same-as"]["clause"]) for v in got.values()}, {(2002, "8.1")})
    # 2023 carried from 2014, whose own entries were carried from 2002: the refuter's record is 2002's.
    middle = _edition(2014, {"9.1": ["A lock is a hold on a record."]},
                      {"9.1": {"p1": {"disposition": "not-a-rule", "class": "data",
                                      "same-as": {"edition": 2002, "clause": "8.1", "digest": "ddd", "order": 0}}}})
    last, _ = M.carry(_edition(2023, {"8.1": ["A lock is a hold on a record."]}), [middle],
                      lambda kind, clause, label: f"{kind}-{clause}-{label}")
    expect.equal("a carried source passes on the unit it names", [v["same-as"] for v in last["8.1"].values()],
                 [{"edition": 2002, "clause": "8.1", "digest": "ddd", "order": 0}])
    expect("a restates whose rule has other words here is left, with the rule named",
           len(left) == 1 and left[0].startswith("9.1 p3:") and "2002-GR-8.2.3-2" in left[0], left)
    second = _edition(2023, {"8.1": ["A lock is a hold on a record."]}, {"8.1": {"p1": {"disposition": "SR"}}})
    out, left = M.carry(new, [old, second], lambda kind, clause, label: f"2014-{kind}-{clause}-{label}")
    expect("editions that dispose the same words differently carry nothing",
           "p1" not in {e["unit"] for e in out["9.1"].values()} and any("9.1 p1: the same words are disposed differently" in f
                                                                        for f in left), (out, left))


def case_13_the_blocks_are_carried_by_words_and_subject(expect):
    def block(title, dg, **more):
        return {"title": title, "digest": dg, "ordinals": 2, **more}
    old = _edition(2002, {}, measured={"8.1": block("Locks", "aaa"), "7.7": block("Waits", "bbb")},
                   blocks={"8.1": block("Locks", "aaa", disposition="rules", kind="SR"),
                           "7.7": block("Waits", "bbb", disposition="not-rules")})
    new = _edition(2014, {}, measured={"9.1": block("Locks", "aaa"), "9.2": block("CLOSE statement", "bbb")})
    blocks, left = M.carry_blocks(new, [old])
    expect.equal("a block of the same words and subject takes the disposition, the kind and the source",
                 {k: blocks["9.1"][k] for k in ("disposition", "kind", "same-as")},
                 {"disposition": "rules", "kind": "SR", "same-as": {"edition": 2002, "clause": "8.1", "digest": "aaa"}})
    expect("a block of the same words under another subject is left pending",
           blocks["9.2"]["disposition"] == "pending" and len(left) == 1 and left[0].startswith("9.2 "), (blocks["9.2"], left))


def case_14_a_reading_waits_for_its_refuter_only_when_asked(expect):
    tree = {"9.1": [("p1", "aaa", 0), ("p2", "bbb", 0)]}

    def run(awaiting, reason="Introduces the list."):
        slices = [("14u-01", [_r("9.1", "p1", "aaa", "GR", reason="Defines a lock."),
                              _r("9.1", "p2", "bbb", "not-a-rule", reason=reason, **{"class": "lead-in"})], [])]
        return M.decide(tree, slices, [], lambda n: n, lambda k, c, u: f"2014-{k}-{c}-{u}", awaiting=awaiting)
    out = run(True)
    expect.equal("the reading enters with its reason and no refuter file", (out.refusals, {
        k[0]: (e["disposition"], e["why"], "refuted" in e) for k, e in out.entries["9.1"].items()}),
        ([], {"aaa": ("GR", "Defines a lock.", False), "bbb": ("not-a-rule", "Introduces the list.", False)}))
    expect("a reading with no reason is refused", any("a reading with no reason" in f for f in run(True, "").refusals))
    expect("without the option, a not-a-rule with no record is refused",
           any("no UPHELD refuter record" in f for f in run(False).refusals), run(False).refusals)


def _comparisons(year, own, decided=None):
    """An edition with "Standard comparison" under two parents, both opening with the same words; `own` its number."""
    lead = "The comparison proceeds character by character:"
    text = {f"{own}.{n}.1": [lead, f"The operand is {kind}."] for n, kind in ((4, "alphanumeric"), (5, "national"))}
    rows = {f"{year}-GR-{own}.{n}.1-1": {"section": f"{own}.{n}.1", "kind": "GR", "text": "The shorter operand is extended."}
            for n in (4, 5)}
    return _edition(year, text, decided, rows=rows)


def case_15_a_title_alone_never_pairs_two_clauses(expect):
    def row_id(kind, clause, label):
        return f"2014-{kind}-{clause}-{label}"
    restates = {f"8.{n}.1": {"p1": {"disposition": "restates", "rules": [f"2002-GR-8.{n}.1-1"]}} for n in (4, 5)}
    out, left = M.carry(_comparisons(2014, 9), [_comparisons(2002, 8, restates)], row_id)
    expect.equal("each Standard comparison takes its own parent's, and restates the rule of its own clause",
                 ({c: [(e["same-as"]["clause"], e["rules"]) for e in es.values()] for c, es in out.items()}, left),
                 ({f"9.{n}.1": [(f"8.{n}.1", [f"2014-GR-9.{n}.1-1"])] for n in (4, 5)}, []))
    out, left = M.carry(_comparisons(2014, 9), [_comparisons(2002, 8, {"8.4.1": restates["8.4.1"]})], row_id)
    expect("where only the other parent's is decided, the clause is refused by name and stays pending",
           "9.5.1" not in out and left == ["9.5.1 p1: §2002:8.4.1 is not §2014:9.5.1: equal in title alone, §2014:9.5.1 is §2002:8.5.1"],
           (out, left))


def case_16_an_ambiguous_pair_is_refused_by_name(expect):
    def row_id(kind, clause, label):
        return f"2014-{kind}-{clause}-{label}"
    held = {"section": "8.2.3", "kind": "GR", "text": "The lock is held."}
    old = _edition(2002, {"8.1": ["A file has locks.", "A lock waits."]},
                   {"8.1": {"p1": {"disposition": "restates", "rules": ["2002-GR-8.2.3-1"]}, "p2": {"disposition": "GR"}}},
                   rows={"2002-GR-8.2.3-1": held})
    new = _edition(2014, {"9.1": ["A file has locks.", "A lock waits.", "A lock waits."]},
                   rows={f"2014-GR-9.2.3-{n}": dict(held, section="9.2.3") for n in (1, 2)})
    out, left = M.carry(new, [old], row_id)
    expect.equal("nothing ambiguous is carried", out, {})
    expect("two rules of the words restated are named", any(
        f.startswith("9.1 p1:") and "ambiguous" in f and "2014-GR-9.2.3-1, 2014-GR-9.2.3-2" in f for f in left), left)
    expect("words printed once there and twice here are named", sum(
        "is ambiguous: the clause prints its words 2 time(s), §2002:8.1 1" in f for f in left) == 2, left)
    blocks = {f"{c}.1": {"title": "Standard comparison", "digest": "aaa", "ordinals": 2} for c in ("9.4", "9.5")}
    done = {"8.4.1": {"title": "Standard comparison", "digest": "aaa", "ordinals": 2, "disposition": "rules", "kind": "GR"}}
    got, left = M.carry_blocks(_edition(2014, {}, measured=blocks),
                               [_edition(2002, {}, measured={**done, "8.5.1": blocks["9.5.1"]}, blocks=done)])
    expect("a block of an equal title under another parent is refused by name",
           got["9.4.1"]["disposition"] == "rules" and got["9.5.1"]["disposition"] == "pending"
           and len(left) == 1 and "§2002:8.4.1 is not §2014:9.5.1" in left[0], (got, left))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
