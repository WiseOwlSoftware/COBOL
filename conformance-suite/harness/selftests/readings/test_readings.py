#!/usr/bin/env python3
"""The readings on planted files and lines (DESIGN-conformance-suite.md section 6.1.1): every refusal of a file and of a line, what a
recorded line makes of a file, and what a prune takes away."""
import copy
import json
import sys
from dataclasses import dataclass

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/readings.py

RULE, OTHER, OLD, NEW = "a" * 16, "b" * 16, "0" * 16, "1" * 16


@dataclass
class Flag:
    at: tuple
    kind: str = "syntax"

    @property
    def refused_at(self):
        return () if self.kind == "directive" else self.at


@dataclass
class Case:
    test_id: str
    accept: tuple = ()
    flag: object = None


ACCEPTED, REFUSED, AT_85 = Case("t-acc", ("2002", "2023")), Case("t-ref", (), Flag(("2002", "2023"))), Case("t-85", ("85", "2002"))
CASES = [ACCEPTED, REFUSED, AT_85, Case("t-dir", ("2002",), Flag(("2002",), "directive"))]


def _part(**changed):
    return {"id": "a", "text": "words", "observable": "yes", "restricts": "no", **changed}


def _pair(test="t-acc", **changed):
    return {"test": test, "test-digest": OLD, "shows": ["a"], "how": "read", "reader": "opus", **changed}


def _file(parts=None, pairs=None, **changed):
    return {"rule-digest": RULE, "parts": [_part()] if parts is None else parts, "pairs": [_pair()] if pairs is None else pairs, **changed}


def _problems(entry, name=RULE):
    root = scratch_dir("readings-")
    (root / T.DIRECTORY).mkdir()
    (root / T.DIRECTORY / f"{name}.json").write_text(entry if isinstance(entry, str) else json.dumps(entry), encoding="utf-8", newline="\n")
    return T.problems(root, CASES)


OPEN = {"open-at": ["2023"], "clause": "§2023:4.2.2", "quote": "words of the clause", "reason": "No rule of the edition raises it."}
HIDDEN = {"restricts": "yes", "distinguishable": "no", "clause": "§1985:I.1.5.2.5.2", "quote": "words of the clause"}
CLOSED = {"observable": "no", "clause": "§2023:4.2.2", "quote": "words of the clause"}


def case_01_a_well_formed_file_draws_no_refusal(expect):
    for name, entry in {
            "one part, one pair": _file(),
            "a pair that shows nothing": _file(pairs=[_pair(shows=[])]),
            "a screen that says nothing is shown": _file(pairs=[_pair(shows=[], how="screen:delete-phrase@2")]),
            "parts alone": _file(pairs=[]),
            "a part no program shows, with its clause": _file([_part(), _part(id="b", **CLOSED)]),
            "a restriction shown by a refused program": _file([_part(restricts="yes")], [_pair("t-ref")]),
            "a restriction whose violation the text does not show, by an accepted test at 85": _file([_part(**HIDDEN)], [_pair("t-85")]),
            "a part no program of one edition shows, shown at another": _file([_part(**OPEN)]),
            "a part one row leaves open, shown at another": _file([_part(**{**OPEN, "open-at": ["GR-4.2.2-1"]})]),
            "a restriction an accepted test was read not to show": _file([_part(restricts="yes")], [_pair(shows=[])]),
            "several rows of one text": _file(pairs=[_pair(places=2)])}.items():
        expect.equal(name, _problems(entry), [])
    expect.equal("a stale digest is counted, never refused: no digest is computed here", _problems(_file(pairs=[_pair(**{"test-digest": NEW})])), [])
    expect.equal("a suite with no readings", T.problems(scratch_dir("readings-"), CASES), [])


def case_02_a_malformed_file_is_refused(expect):
    for name, (entry, said) in {
            "a file that is no JSON": ("{", "is not JSON"),
            "a file that is no object": ([], "is a JSON object"),
            "a missing key": ({k: v for k, v in _file().items() if k != "pairs"}, "states no pairs"),
            "an unknown key": (_file(row="GR-1.1-1"), "unknown key row"),
            "another digest than its name": (_file(**{"rule-digest": OTHER}), "not the digest the file is named by"),
            "no part": (_file([], []), "one part or more"),
            "a part defined twice": (_file([_part(), _part()]), "'a' is defined twice"),
            "a part with no text": (_file([_part(text=" ")]), "states no text"),
            "a part with a bad id": (_file([_part(id="A B")], []), "an id is lower-case"),
            "an unknown observability": (_file([_part(observable="maybe")], []), "observable is yes, implementor, no"),
            "a part that does not say whether it restricts": (
                _file([{k: v for k, v in _part().items() if k != "restricts"}], []), "states no restricts"),
            "an unknown restriction": (_file([_part(restricts=True)], []), "restricts is yes or no"),
            "a part no program shows with no clause": (_file([_part(observable="no")], []), "no `clause` and `quote`"),
            "an implementor's part with no quote": (
                _file([_part(observable="implementor", clause="§2023:4.2.2")], []), "no `clause` and `quote`"),
            "a clause that is no citation": (_file([_part(**{**CLOSED, "clause": "4.2.2"})], []), "carries no edition"),
            "a clause on an observable part": (_file([_part(clause="§2023:4.2.2")], []), "is observable, so it cites no clause"),
            "a violation the text does not show with no clause": (
                _file([_part(restricts="yes", distinguishable="no")], []), "`distinguishable: no` with no `clause` and `quote`"),
            "a reason that is no text": (_file([_part(**{**CLOSED, "reason": ["a", "b"]})], []), "its reason is a text"),
            "a reason beside no clause": (_file([_part(observable="no", reason="r")], []), "no `clause` and `quote`"),
            "a reason of an observable part": (_file([_part(reason="r")], []), "so it states no reason"),
            "a distinguishable that is no `no`": (_file([_part(**{**HIDDEN, "distinguishable": "yes"})], []), "stated only as `no`"),
            "an indistinguishable violation of a part that restricts nothing": (
                _file([_part(**{**HIDDEN, "restricts": "no"})], []), "stated only as `no`"),
            "an indistinguishable violation of a part no program shows": (
                _file([_part(**{**HIDDEN, "observable": "no"})], []), "stated only as `no`"),
            "an open-at with no quote": (
                _file([_part(**{k: v for k, v in OPEN.items() if k != "quote"})], []), "`open-at` with no `clause` and `quote`"),
            "an open-at with no reason": (_file([_part(**{**OPEN, "reason": " "})], []), "takes a reason"),
            "an open-at that names no edition": (_file([_part(**{**OPEN, "open-at": []})], []), "a list of one edition or row, or more"),
            "an open-at with the clause of another edition": (
                _file([_part(**{**OPEN, "open-at": ["2002"]})], []), "of no edition of its open-at"),
            "an open-at with the clause of another edition than its row's": (
                _file([_part(**{**OPEN, "open-at": ["1985-GR-4.2.2-1"]})], []), "of no edition of its open-at"),
            "an open-at of a part no program shows": (
                _file([_part(**{**OPEN, "observable": "no"})], []), "only on an observable part"),
            "pairs that are no list": (_file(pairs={}), "`pairs` is a list"),
            "a pair with no reader": (_file(pairs=[_pair(reader="")]), "names no reader"),
            "a pair with no digest": (_file(pairs=[_pair(**{"test-digest": "x"})]), "is no test digest"),
            "a test read twice": (_file(pairs=[_pair(), _pair()]), "has two pairs"),
            "shows that is no list": (_file(pairs=[_pair(shows="a")]), "shows is a list of part ids"),
            "a part shown that the file does not define": (_file(pairs=[_pair(shows=["z"])]), "shows part 'z', which the file does not define"),
            "a part shown that no program shows": (_file([_part(**CLOSED)]), "which is `observable: no`"),
            "an unknown how": (_file(pairs=[_pair(how="guessed")]), "how is read, mutation or screen"),
            "a screen without its version": (_file(pairs=[_pair(shows=[], how="screen:x")]), "how is read, mutation or screen"),
            "a screen that says a part is shown": (_file(pairs=[_pair(how="screen:x@1")]), "a screen says only that nothing is shown"),
            "one row stated as several": (_file(pairs=[_pair(places=1)]), "stated only from 2 on")}.items():
        got = _problems(entry)
        expect(f"{name} is refused", any(said in why for _, why in got), str(got))
    got = _problems(_file(), name="rule-one")
    expect("a file named by no digest is refused", any("is no rule digest" in why for _, why in got), str(got))


def case_03_a_pair_is_held_to_its_test(expect):
    got = _problems(_file(pairs=[_pair("t-gone")]))
    expect("a test that does not exist is refused, and the file named", got and got[0][0] == f"readings/{RULE}.json"
           and "'t-gone', which does not exist" in got[0][1], str(got))
    for test in ("t-acc", "t-dir", "t-85"):
        got = _problems(_file([_part(restricts="yes")], [_pair(test)]))
        expect(f"a restriction shown by a test that is refused nowhere ({test}) is refused",
               any("shows the restriction a, but no edition flags the test" in why for _, why in got), str(got))


CLAIMS = {"85": T.Claims({"old": RULE}, {"old": (AT_85,)}),
          "2002": T.Claims({"r": RULE, "twin": OTHER, "twin2": OTHER, "bare": NEW}, {"r": (ACCEPTED, REFUSED), "twin": (ACCEPTED,), "twin2": (ACCEPTED,)}),
          "2023": T.Claims({"n": RULE}, {"n": (ACCEPTED,)})}


def _line(edition="2002", row="r", test="t-acc", **changed):
    return {"edition": edition, "row": row, "test": test, "shows": "all", "how": "read", "reader": "opus", **changed}


def _record(*lines, held=None, restricts=False):
    r = T.Recorder(held or {}, CLAIMS, lambda digest: restricts, lambda case: OLD)
    r.record([(f"f:{n}", copy.deepcopy(line)) for n, line in enumerate(lines, 1)])
    return r


def _whole(shows=("rule",), test="t-acc", restricts=False, **more):
    return T.Reading(T.whole(restricts), (T.Pair(test, OLD, tuple(shows), "read", "opus", **more),))


def case_04_a_line_becomes_the_pair_of_its_text_and_test(expect):
    got = _record(_line())
    expect.equal("a rule nobody divided has one part", got.changed, {RULE: _whole()})
    expect.equal("nothing is refused", got.refused, [])
    noted = _record(_line(note="the control lacks the clause"))
    expect.equal("a reader's note is taken and not kept", (noted.refused, noted.changed), ([], {RULE: _whole()}))
    expect.equal("a reading that shows nothing is kept", _record(_line(shows=[])).changed, {RULE: _whole(())})
    expect.equal("the same text at another edition is the same pair", _record(_line(), _line("2023", "n")).changed, {RULE: _whole()})
    expect.equal("a new reading of the test takes the older one's place",
                 _record(_line(shows=[]), held={RULE: _whole()}).changed, {RULE: _whole(())})
    expect.equal("the reading of another test stays", len(_record(_line(), held={RULE: _whole(test="t-ref")}).changed[RULE].pairs), 2)
    expect.equal("a restriction shown by a refused program", _record(_line(test="t-ref"), restricts=True).changed,
                 {RULE: _whole(test="t-ref", restricts=True)})
    hidden = _record(_line("85", "old", "t-85", parts=[_part(**HIDDEN)], shows=["a"]), restricts=True)
    expect.equal("the legal form shows at 85 a restriction whose violation the text does not show", hidden.refused, [])


def case_05_readings_that_differ_show_what_both_say(expect):
    got = _record(_line(), _line("2023", "n", shows=[]))
    expect.equal("the pair shows nothing", got.changed[RULE].pairs[0].shows, ())
    expect("a note says so", any("the pair shows what both say" in n for n in got.notes), str(got.notes))


def case_06_a_text_a_test_claims_at_several_rows_counts_the_rows_read(expect):
    one, both = _record(_line(row="twin")), _record(_line(row="twin"), _line(row="twin2"))
    expect.equal("one of two rows", one.changed[OTHER].pairs[0].places, 1)
    expect("a note says that it does not count", any("claims 2 rows of one text at 2002 and 1 of them read" in n for n in one.notes), str(one.notes))
    expect.equal("both rows", (both.changed[OTHER].pairs[0].places, both.notes), (2, []))


def case_07_parts_divide_a_rule(expect):
    parts = [_part(), _part(id="b", **CLOSED), _part(id="c")]
    got = _record(_line(shows=["a"], parts=parts))
    expect.equal("the pair shows the part it names", (got.refused, got.changed[RULE].pairs[0].shows), ([], ("a",)))
    expect.equal("`all` is every observable part, though the parts stand on a later line",
                 _record(_line(), {"edition": "2023", "row": "n", "parts": parts}).changed[RULE].pairs[0].shows, ("a", "c"))
    expect.equal("a reading of the whole rule is of each part", _record({"edition": "2002", "row": "r", "parts": parts},
                 held={RULE: _whole()}).changed[RULE].pairs[0].shows, ("a", "c"))
    expect.equal("a case added to the whole rule is shown by no test read before", _record({"edition": "2002", "row": "r", "parts": [
                 _part(id="rule"), _part(id="c")]}, held={RULE: _whole()}).changed[RULE].pairs[0].shows, ("rule",))
    alone = _record({"edition": "2002", "row": "r", "parts": [{"id": "rule", "text": "it permits", "restricts": "no"}]}, restricts=True)
    expect.equal("a line without a test says that a rule restricts nothing", (alone.refused, alone.changed[RULE].parts[0].restricts), ([], False))


def case_08_a_line_is_refused(expect):
    divided = [_part(), _part(id="b")]
    for name, (lines, said, options) in {
            "a line that is no JSON": (["{"], "is a JSON object", {}),
            "an unknown key": ([_line(verdict="SHOWN")], "unknown key verdict", {}),
            "neither a test nor parts": ([{"edition": "2002", "row": "r"}], "names a `test`, or gives the rule's `parts`", {}),
            "an edition not held": ([_line("1974")], "is no held edition", {}),
            "a row of another edition": ([_line("2023", "r")], "is no row of the 2023 catalog", {}),
            "a test that does not claim the row": ([_line(test="t-85")], "is no cleared test of r at 2002", {}),
            "a row no cleared test witnesses": ([_line(row="bare")], "is no cleared test of bare at 2002", {}),
            "a test that has changed since it was read": ([_line(**{"test-digest": NEW})], "has changed since it was read", {}),
            "no reader": ([_line(reader=None)], "names no reader", {}),
            "no `shows`": ([{k: v for k, v in _line().items() if k != "shows"}], "shows is a list of part ids", {}),
            "a part the rule does not have": ([_line(shows=["z"])], "does not define", {}),
            "a screen that shows": ([_line(how="screen:x@1")], "a screen says only", {}),
            "a restriction read as shown by an accepted test": ([_line()], "a restriction is shown by a refused program", {"restricts": True}),
            "a restriction read as shown by the legal form at 85": (
                [_line("85", "old", "t-85")], "a restriction is shown by a refused program", {"restricts": True}),
            "a restriction no later edition leaves unflagged": (
                [_line(parts=[_part(**HIDDEN)], shows=["a"])], "a restriction is shown by a refused program", {"restricts": True}),
            "a reading given twice": ([_line(), _line()], "is given twice", {}),
            "a rule divided in two ways": ([_line(parts=divided), _line("2023", "n", parts=[_part()])], "is divided in two ways", {}),
            "parts that are no list": ([_line(parts={"id": "a"})], "`parts` is a list", {}),
            "a malformed part": ([_line(parts=[_part(text="")])], "states no text", {}),
            "a divided restriction whose parts do not say which restrict": (
                [_line(parts=[{"id": "a", "text": "x"}, {"id": "b", "text": "y"}])], "each of its parts says `restricts`", {"restricts": True}),
            "parts that a reading on file does not fit": (
                [_line(parts=[_part(id="c")], shows=["c"])], "are of other parts",
                {"held": {RULE: T.Reading((T.Part("a", "x", "yes", False),), (T.Pair("t-ref", OLD, ("a",), "read", "opus"),))}})}.items():
        got = _record(*lines, **options)
        expect(f"{name} is refused", any(said in why for why in got.refused), str(got.refused))


def case_09_a_written_file_reads_back(expect):
    root = scratch_dir("readings-")
    parts = (T.Part("a", "x", "yes", False), T.Part("b", "y", "implementor", False, "§2023:4.2.2", "words"),
             T.Part("c", "z", "yes", True, "§1985:I.1.5.2.5.2", "words", distinguishable=False),
             T.Part("d", "w", "no", False, "§2023:4.2.2", "words", reason="No format of the text shows it."),
             T.Part("e", "v", "yes", False, "§2002:4.2.2", "words", reason="Its items have one length.", open_at=("2002",)))
    held = {RULE: T.Reading(parts, (T.Pair("t-acc", OLD, ("a",), "mutation", "opus", 2), T.Pair("t-ref", NEW, (), "read", "sonnet")))}
    expect.equal("one file is written", T.write(root, held), 1)
    expect.equal("and reads back as it was", T.load(root), (held, []))
    text = (root / T.DIRECTORY / f"{RULE}.json").read_text(encoding="utf-8")
    expect.equal("each part and pair has a line of its own", len(text.splitlines()), 10)
    T.write(root, {RULE: None})
    expect.equal("None deletes the file", list((root / T.DIRECTORY).iterdir()), [])


def case_10_a_prune_takes_what_no_longer_stands(expect):
    pairs = (T.Pair("t-acc", OLD, ("rule",), "read", "opus"), T.Pair("t-gone", OLD, (), "read", "opus"), T.Pair("t-ref", OLD, (), "read", "opus"))
    readings = {RULE: T.Reading(T.whole(True), pairs), OTHER: T.Reading(T.whole(False)), NEW: _whole()}
    got = T.pruned(readings, {RULE, OTHER, NEW}, {"t-acc": OLD, "t-ref": NEW})
    expect.equal("a missing and a changed test's pair go; what stands is not written again", got, {RULE: T.Reading(T.whole(True), pairs[:1])})
    expect.equal("a file of no rule text goes", T.pruned(readings, {RULE, NEW}, {t: OLD for t in ("t-acc", "t-gone", "t-ref")}), {OTHER: None})
    root = scratch_dir("readings-")
    (root / "cases" / "a").mkdir(parents=True)
    for name, header in (("one", "      *> id: t-acc\n"), ("two", "*>--- conformance-case\n*> id: t-ref\n")):
        (root / "cases" / "a" / f"{name}.cob").write_text(header, encoding="utf-8")
    expect.equal("the pair of a removed test goes before the suite is read", T.without_removed(readings, T.test_ids(root)),
                 {RULE: T.Reading(T.whole(True), (pairs[0], pairs[2]))})


def case_11_every_bad_line_is_named(expect):
    bad = ["{", "no json", _line(["2002"]), _line(row={"r": 1}), _line("1974"), _line(test=["t"]), _line(shows=["z"]), 7, None]
    got = _record(_line(), *bad, _line("2023", "n"))
    expect.equal("each bad line is named with its place", sorted({why.split(": ")[0] for why in got.refused}, key=lambda at: int(at[2:])),
                 [f"f:{n}" for n in range(2, 2 + len(bad))])
    expect.equal("the good lines are taken", got.changed, {RULE: _whole()})
    got = _record(_line(parts=[_part(text="")], shows=["a"]), _line("2023", "n", shows=["a"]), _line(shows=["a"], verdict="x"))
    expect.equal("a refused division is named once, the readings of its parts are not blamed for it, and another defect of theirs is",
                 [(w.split(": ")[0], "states no text" in w or "verdict" in w) for w in got.refused], [("f:1", True), ("f:3", True)])
    expect.equal("nothing of a rule whose division is refused is taken", got.changed, {})
    root = scratch_dir("readings-")
    (root / "a.jsonl").write_bytes(b'{"x": 1}\n\n\xff\xfe\n{"y": "\xe2\x80\xa8"}\r\n[')
    expect.equal("a line that is no UTF-8 is a bad line, and a line separator in a text ends none",
                 [(at.rsplit(":", 1)[1], isinstance(line, dict)) for at, line in T.lines_of([root / "a.jsonl"])],
                 [("1", True), ("3", False), ("4", True), ("5", False)])


def case_12_a_file_that_says_it_already_is_not_written(expect):
    root = scratch_dir("readings-")
    expect.equal("written, then left alone", (T.write(root, {RULE: _whole()}), T.write(root, {RULE: _whole()})), (1, 0))
    expect.equal("a changed one is written", T.write(root, {RULE: _whole(())}), 1)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
