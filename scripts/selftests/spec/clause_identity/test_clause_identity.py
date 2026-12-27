#!/usr/bin/env python3
"""Whether a clause of one edition is the clause of another, on planted editions: by the same path, by a path with a level
left out, by the lines of a clause that was renamed or moved; and refused by name where only the title is equal, where the
better candidate is another clause, and where two candidates are equally good."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

M = selftest_cases.subject(__file__)   # scripts/spec/clause_identity.py

#: The earlier edition: one title under two parents, a clause under a level the later one lacks, and one that moves.
OLD = {"8": ("Fundamentals", []), "8.1": ("Alphanumeric operands", []), "8.1.1": ("Standard comparison", ["Compared by character.", "A."]),
       "8.2": ("National operands", []), "8.2.1": ("Standard comparison", ["Compared by character.", "N."]),
       "8.3": ("Character-strings", ["Text."]), "8.3.1": ("Literals", ["A literal is a value."]),
       "8.4": ("Tables", ["A table."]), "8.4.1": ("Rules", ["One.", "Two.", "Three."]),
       "8.5": ("Locks", ["A lock.", "It is held."])}


def _edition(year, clauses):
    return M.Clauses(year, {c: t for c, (t, _) in clauses.items()}, {c: frozenset(ls) for c, (_, ls) in clauses.items()})


def case_01_the_path_decides_between_equal_titles(expect):
    old = _edition(2002, OLD)
    new = _edition(2014, {c.replace("8", "9", 1): v for c, v in OLD.items()})
    for clause in ("1.1", "2.1", "3.1", "4.1"):
        expect.equal(f"9.{clause} is 8.{clause}", M.refusal(new, f"9.{clause}", old, f"8.{clause}"), None)
    expect.equal("and not the clause of its title under the other parent", M.refusal(new, "9.2.1", old, "8.1.1"),
                 "§2002:8.1.1 is not §2014:9.2.1: equal in title alone, §2014:9.2.1 is §2002:8.2.1")
    expect("a clause of another title is another subject", "another subject" in M.refusal(new, "9.5", old, "8.4"))


def case_02_a_level_left_out_and_the_text_of_a_moved_clause(expect):
    old = _edition(2002, OLD)
    new = _edition(2014, {"9": ("Fundamentals", []), "9.1": ("Literals", ["A literal is a constant."]),
                          "10": ("Files", []), "10.1": ("Locks", ["A lock.", "It is new."]), "10.2": ("Waits", ["A wait."])})
    expect.equal("a level left out is the same clause whatever its words", M.refusal(new, "9.1", old, "8.3.1"), None)
    expect.equal("a moved clause is known by half its lines", M.refusal(new, "10.1", old, "8.5"), None)
    other = _edition(2014, {"10": ("Files", []), "10.1": ("Locks", ["A key.", "It is new.", "A lock is not held."])})
    expect("with fewer it is another clause of that title", "fewer than half its lines" in M.refusal(other, "10.1", old, "8.5"))


def case_03_two_equal_candidates_are_ambiguous(expect):
    old = _edition(2002, OLD)
    merged = _edition(2014, {"9": ("Fundamentals", []), "9.1": ("Standard comparison", ["Compared by character.", "A.", "N."])})
    for theirs in ("8.1.1", "8.2.1"):
        expect.equal(f"the one clause two were merged into is not {theirs} by identity", M.refusal(merged, "9.1", old, theirs),
                     "§2014:9.1 is ambiguous: §2002:8.1.1 and §2002:8.2.1 share as much with it")
    expect("nor from the other side", "ambiguous" in M.refusal(old, "8.1.1", merged, "9.1"))


def case_04_the_titles_every_construct_has(expect):
    expect.equal("the argument rules of §2023:15 have the subject of an earlier edition's Arguments",
                 M.subject({"15.3": "E function", "15.3.3": "Argument rules"}, "15.3.3"),
                 M.subject({"15.2": "E function", "15.2.2": "Arguments"}, "15.2.2"))
    titles = {"12": "Files", "12.1": "File control entry", "12.1.1": "General", "12.1.2": "General", "12.1.2.1": "General format"}
    expect.equal("a General is its parent's text", M.path(titles, "12.1.1"), M.path(titles, "12.1"))
    expect.equal("one with subclauses is a clause of its own", M.path(titles, "12.1.2"), ("files", "file control entry", "general"))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
