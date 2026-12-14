## The landing pipeline: the red train's search reads ABSENT, a Linux host outage waits, a red self-test is said at once, the compile's completion record, a verdict that names an assertion's cause, and the merge group's self-test legs

The fifth integration of the landing pipeline's work: the items the fourth filed open, and three found while it was
gated and queued. Each was built on its own branch by a builder and merged here once.

### The red train's search reads the probe's ABSENT (PB7161)

A check the probed tree does not have counted as a probe that observed nothing. The base was probed twice, then gated
whole, to learn that a self-test a member adds is not main's. `train.locate` now reads ABSENT as an observation: at the
base it leaves the check to the members and asks for no control; with a member or a prefix of the merge, that tree does
not fail it. A red on a self-test the second member adds is located from three probes and no gate. On the code before,
the same replay answered the base's two probes with a request for the control, and the recorded incident cost three
whole-population gates and two probes.

MAIN RED reads a newer main the same way. A check passing or absent there leaves the record, and the record clears
when none is left. A record that moves with main keeps only the checks still main's: those failing there and those no
probe observed. Before, it moved with every check once one failed, so the health line, later briefs and the fix's train
carried checks main passes. A finisher already at work sees no change: its brief was written at its own base, where
each of those checks fails.

The replays are `test_train_lane.py` cases 0916, 065, 0650 and 0651 and the incident
`red-on-a-self-test-a-member-adds.json`. Each is red on the commit before its fix and green after:
`=== SELF-TESTS: RED — 2 of 2 failed ===` on the search before, `FAIL (111 cases, 420 expectations, 2 failed)` on the
record before, `=== SELF-TESTS: GREEN — 5 ran in 194s ===` on the branch.

### A red preflight names what a failed assertion compared (PB7163)

The fourth integration's first gate ended `PREFLIGHT RED ... no failed case's message names its cause` over a message
whose expected and actual lists named it. `failure_cause` took a failed case's first line and answered nothing when
that line was an assertion's header. It now returns the header and the labelled lines under it (`Expected:` and
`Actual:`, `Collection:` and `Not found:`) in one line, padding collapsed, cut by fair share so every part keeps its
start. For an `Assert.All` it returns the first failing item's index, value and error. A header that stands alone
still names none: `Assert.True()` and `Assert.False()` say nothing their header does not.

The message that filed the note now reads `Assert.Equal() Failure: Collections differ | Expected: string[]
["IlDisassembler.cs", ...] | Actual: OrderedIterator<string, string> ["AssemblyPackager.cs", "IlDisassembler.cs",
...]`. The recorded messages are xunit.assert 2.9.2's own, produced by the pinned package. No drift test holds them to
the package: when a new xunit changes a message's shape the rule answers nothing, the verdict says what it said
before, and the leg's output still carries the message.
