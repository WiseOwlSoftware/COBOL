#!/usr/bin/env python3
"""The first words of a token trigger (reach.first_words): which tokens state them, and that a trigger with them finds exactly what its
pattern finds, for every token the repository records."""
import json
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/reach.py


def case_00_the_first_words_a_token_states(expect):
    for token, words in (("GO TO", {"GO"}), ("SEARCH", {"SEARCH"}), ("(?:AND|OR) NOT", {"AND", "OR"}),
                         ("COMP-1|FLOAT", {"COMP-1", "FLOAT"}), ("ALL <A:[^>]*>", {"ALL"}), ("MOVE (?:ALL|SPACE)", {"MOVE"})):
        expect.equal(f"{token}: every match begins with one of these words", T.first_words(token), frozenset(words))


def case_01_a_token_that_does_not_state_them_is_searched(expect):
    for token in ("GROUP INDICATE|INDICATE", "(?:NOT )?EOP", "COLUMNS?", "NUMVAL(?:-C)?", "SEARCH(?! ALL)", "^(?=.* INSPECT )",
                  "<[#A]:X>", r"\*\*", "ALL <A:[^>]*>|ZERO", "GO(?: TO)? X"):
        expect.equal(f"{token}: no first word is read", T.first_words(token), None)


def case_02_a_trigger_finds_what_its_pattern_finds(expect):
    tokens = set()
    for entry in json.loads(T.paths("85|2002")[0].read_text(encoding="utf-8"))["reach"].values():
        tokens.update((*entry.get("tokens", ()), *entry.get("written", ())))
    triggers = [T.trigger(t) for t in sorted(tokens)]
    firsts = sorted({w for t in triggers for w in t.first or ()})
    expect.equal("the repository's tokens state first words", len(firsts) > 20, True)
    texts = [f"A {w} NOT = <#:1> ." for w in firsts] + [f"X-{w} {w}-X" for w in firsts] + [" ".join(firsts), ""]
    wrong = [(t.pattern.pattern, text) for t in triggers for text in texts
             if t.found_in(text, T.words_of(text)) != (t.pattern.search(text) is not None)]
    expect.equal("over streams that write each word, and each only as a part of another word", wrong, [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
