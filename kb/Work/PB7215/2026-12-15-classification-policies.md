---
title: "PB7215 decision — the three policies of the 85|2002 register and how a program reaches a variant"
id: PB7215
kind: decision
status: open
area: tests/conformance-suite
process_only: true
related: [PB7210, PB7212, PB7213, PB7214]
filed: 2026-12-15
tags: [suite02, harness]
editions: [2002]
---
# The classification policies (PB7215)

A test accepted at 1985 is classed by what its PROGRAM writes and observes, never by the rules it names. A register item says what
reaches it (`tests/version-matrix/variants/85-2002-reach.json`: format points, tokens, reserved words or a judged question).

**P0, a relaxation reaches no accepted test.** A test accepted at 1985 is legal at 1985, so it cannot write a form 1985 refuses. A
`relaxes` item (2002 accepts what 1985 refused) is reached only by a test 1985 REFUSES: that test is accepted at 2002 and keeps its 1985
flag (the class `relaxation`). It never classes a test accepted at 1985 a flagged twin.

**P1, an optional phrase or order 2002 adds to a format is `relaxes`.** The 1985 brackets state the whole legal set (§1985:IV.2.1.4 p1:
"When brackets, [ ] , enclose a portion of a general format, one of the options contained within the brackets may be explicitly specified or
that portion of the general format may be omitted."); a phrase 2002 adds, or a fixed order it frees, is illegal at 1985 and legal at 2002, so
the 1985 format row is a `relaxes` variant, always, whatever the facility the phrase belongs to. A not-variant item that kept such a row
`same-rule` or `new-facility` is re-verdicted `relaxes`. It reaches no test accepted at 1985 (P0), so the class of no such test changes.

**P2, an effect 1985 leaves undefined and 2002 defines is not `alters`.** §1985:VI.6.4.5 p1: "the result of the execution of such a
statement is undefined". No 1985 test can rest its expected output on an undefined effect, so there is no 1985 effect for 2002's to differ
from: the item is a not-variant of class `undefined-in-85` (or `implementor-defined` when 1985 left it to the implementor). The converse, an
effect 1985 defines and 2002 leaves undefined, is `removed` (the 2002 text states no effect a test can expect, so the test is accepted at
1985 only).

**P3, a rule that lost a removed member is reached through the member.** §2002:F.1 item 1: "have been removed from this International
Standard". A 1985 rule that lists the removed member (the ALTER statement, the segment-number, a LABEL RECORDS clause) with others stays
`same-rule` for what remains; the removed member is the item, and a test is a flagged twin of it only when its program writes the member (a
token or a format point), not when it cites the rule.

**Reach.** `points` are catalog point ids a test credits (`coverage.py`); `tokens` are patterns over the program's words with COPY text
expanded; `reserved` is the words 2002 reserves and 1985 does not (§2002:F.1 item 6); `judged` is a question answered per test in
`85-2002-judgments.json`, each judgment with its reason, one refuter attacking all of them together
(`85-2002-judgment-refutations.jsonl`). A candidate with no judgment is `unresolved` and blocks placement across the edge.
