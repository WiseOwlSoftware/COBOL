#!/usr/bin/env python3
"""Cases of measured_params.py (kb/Work PB6357): the train size N moves by the measured trains (shrink when more than half
red, grow when the last few all passed and the latest was full, hold until enough trains measured the N in force, never past
its bounds, never twice on the same trains), the owner's gates-per-fix model, and the group cap that follows the measured
tokens per fix (one more tried when the cap in force is the best, the best below it when one is, the rule's seed while
too few groups are recorded).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/measured_params/test_params.py"""
from __future__ import annotations

import sys

import selftest_cases
from standard_streams import ensure_utf8

mp = selftest_cases.subject(__file__)   # scripts/orchestrator/measured_params.py

RULES = {"n_start": 20, "n_min": 4, "n_max": 30, "window": 5, "min_samples": 3, "shrink_red_rate": 0.5}
WAVE = {"pack_notes_cap": 8, "pack_min_samples": 3}


def _t(outcome: str, n_cap: int = 20, size: int | None = None) -> dict:
    return {"train": "t", "n_cap": n_cap, "size": n_cap if size is None else size, "outcome": outcome, "fixes": 10, "gates": 1}


def case_010_n_starts_at_the_rule_and_holds_until_enough_trains_measured_it(expect):
    expect.equal("no trains: N is the rule's start", mp.train_n(RULES, [])[0], 20)
    n, why = mp.train_n(RULES, [_t("green"), _t("green")])
    expect.equal("two trains at N=20 (three needed): it holds, and says how many measured it", (n, "2 of 3" in why), (20, True))


def case_020_n_shrinks_a_quarter_when_more_than_half_the_trains_red(expect):
    expect.equal("3 of 4 red at N=20: N shrinks by a quarter to 15",
                 mp.train_n(RULES, [_t("red"), _t("red"), _t("green"), _t("red")])[0], 15)
    expect.equal("exactly half red does not shrink it (more than half does)",
                 mp.train_n(RULES, [_t("red"), _t("green"), _t("red"), _t("green")])[0], 20)
    expect.equal("N never shrinks below n_min", mp.train_n(RULES, [_t("red", 5), _t("red", 5), _t("red", 5)])[0], 4)


def case_025_a_train_with_no_outcome_is_no_sample(expect):
    nulls = [{"train": "t", "n_cap": 20, "size": 20, "outcome": None, "fixes": 10, "gates": 0} for _ in range(3)]
    n, why = mp.train_n(RULES, nulls)
    expect.equal("three full trains that never got a verdict (kb/Work PB6398 R1-1): no sample, N holds, never grows",
                 (n, "0 of 3" in why), (20, True))
    expect.equal("a red beside outcome-less records is still the only sample counted",
                 mp.train_n(RULES, [_t("red"), _t("red"), nulls[0], _t("red")])[0], 15)


def case_030_n_grows_a_quarter_when_every_recent_train_passed_and_the_latest_was_full(expect):
    full = [_t("green"), _t("green"), _t("green")]
    expect.equal("three green full trains at N=20: N grows by a quarter to 25", mp.train_n(RULES, full)[0], 25)
    expect.equal("the latest not full (fewer READY branches than N): the evidence says nothing about a larger train",
                 mp.train_n(RULES, [_t("green"), _t("green"), _t("green", size=6)])[0], 20)
    expect.equal("a red among them holds it (not more than half, not all green)",
                 mp.train_n(RULES, [_t("green"), _t("red"), _t("green"), _t("green")])[0], 20)
    expect.equal("N never grows past n_max", mp.train_n(RULES, [_t("green", 29), _t("green", 29), _t("green", 29)])[0], 30)


def case_040_a_new_n_has_no_trains_and_the_same_trains_never_move_it_twice(expect):
    old = [_t("red"), _t("red"), _t("red")]
    n1, _ = mp.train_n(RULES, old)
    after = old + [_t("green", n1, size=3)]   # built at the new N
    n2, why = mp.train_n(RULES, after)
    expect.equal("after the shrink one train at the new N: it holds there (the old reds are at another N)",
                 (n1, n2, "1 of 3" in why), (15, 15, True))
    expect.equal("only the trains at the N in force count, whatever came before",
                 mp.train_n(RULES, [_t("red", 20)] * 5 + [_t("green", 15), _t("green", 15), _t("green", 15)])[0], 18)


def case_050_gates_per_fix_is_total_gates_over_total_fixes(expect):
    expect.equal("1 gate for 10 fixes and 5 gates for 10 fixes: 6 gates per 20 fixes",
                 mp.gates_per_fix([{"fixes": 10, "gates": 1}, {"fixes": 10, "gates": 5}]), 0.3)
    expect.equal("no fix, no figure", mp.gates_per_fix([]), None)
    got = [round(mp.predicted_gates_per_fix(0.05, n), 2) for n in (12, 20, 30)]
    expect.equal("the owner's model at p = 5 %, a red costing its remainder's one gate (its attribution runs probes): "
                 "0.12 at N = 12, 0.08 at 20, 0.06 at 30 (kb/Work PB6357)", got, [0.12, 0.08, 0.06])


def _g(notes: int, tokens_per_fix: float, cap: int = 8) -> dict:
    return {"notes": notes, "tokens": tokens_per_fix * notes, "cap": cap}


def case_060_the_pack_cap_follows_the_lowest_median_tokens_per_fix(expect):
    expect.equal("too few groups at any size: the rule's seed, capped by what one implementer holds",
                 (mp.pack_cap(WAVE, [], 11)[0], mp.pack_cap(WAVE, [], 5)[0]), (8, 5))
    groups = [_g(2, 90_000)] * 3 + [_g(4, 60_000)] * 3 + [_g(6, 80_000)] * 3
    cap, why = mp.pack_cap(WAVE, groups, 11)
    expect.equal("size 4 is the cheapest per fix and below the cap in force (8): the cap is 4", (cap, "size 4" in why), (4, True))
    best_is_cap = [_g(2, 90_000)] * 3 + [_g(8, 50_000, cap=8)] * 3
    expect.equal("the cheapest size is the cap in force: one more is tried (nothing larger was ever measured)",
                 mp.pack_cap(WAVE, best_is_cap, 11)[0], 9)
    expect.equal("... and never past what one implementer holds", mp.pack_cap(WAVE, best_is_cap, 8)[0], 8)
    expect.equal("a size with fewer than pack_min_samples groups is no evidence",
                 mp.pack_cap(WAVE, [_g(3, 1.0)] * 2 + [_g(6, 70_000)] * 3, 11)[0], 6)
    expect.equal("a record with no tokens is no sample", mp.tokens_per_fix_by_size([{"notes": 3}, {"notes": 3, "tokens": 0}]), {})


def case_070_the_files_are_read_whole_and_a_bad_line_names_itself(expect):
    from scratch_repo import scratch_dir
    d = scratch_dir("measured-params-")
    p = d / "x.jsonl"
    p.write_text('{"a": 1}\n\n{"a": 2}\n', encoding="utf-8", newline="\n")
    expect.equal("the records of a JSONL file, blank lines skipped; a missing file is no record", (mp.read(p), mp.read(d / "no.jsonl")),
                 ([{"a": 1}, {"a": 2}], []))
    p.write_text('{"a": 1}\n{broken\n', encoding="utf-8", newline="\n")
    try:
        mp.read(p)
        said = ""
    except ValueError as e:
        said = str(e)
    expect.equal("a line that is not JSON is an error naming the file and the line, never skipped", ("x.jsonl:2" in said), True)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
