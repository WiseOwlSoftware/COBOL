## Entry 4102 — 2026-11-28 09:42 PST — A member that moved while its caller stayed is a move, and the SET design rows name the binder that declares each member

PB2314 split SetBinder into one binder per SET format family. Two stored 1985 code reads
(`1985-SR-VI.6.23.3-6`, `1985-GR-VI.6.23.4-8`) kept naming `SetBinder.cs#BindSetCondition`, `DESIGN-binder-bound-tree.md`
named `SetBinder.ScreenIndexAssignmentReceiver`, and two 2002 construct rows named `SetBinder.GateCobol85IndexAmount`; the
members are now on `SetConditionBinder` and `SetIndexBinder`. Nothing was red because `SetBinder.cs` still CALLS
`Condition.BindSetCondition(b)`, and the resolver (`code_location.Tree.symbol_resolves`, the Python twin of the inventory
gate's `SymbolResolves`) accepts any mention of an unqualified name in a C# file's code, a call site included.

**Re-probe.** Debug build 0/0. The reads' probes re-ran at `--std 85` and `--std 2023` on this tree and printed what the
reads recorded (`t5ok`: `T= YN CV=01`; `t6bad`: COBOL1757 for the switch-status name, COBOL1639 for X, G, NOSUCH, SW1 and
MAIN-PARA; `setcond`: `P1 A=AB / P1B A=EF / P2 S=2 TB=070 / P2B S=3 TB=007 / P3 TB=707 G1=OK | S=2`, MATCH at 2023;
`setcref`: COBOL0900 for the second TO phrase and for TO FALSE). `git log -S` places the move at 18b3d767a1 (PB2314).

**What the note asked, and what the measure said.** The note asked that `symbol_resolves` require a DECLARATION. Measured on
this tree, that rule flags 106 distinct `path#Symbol` locations in 506 inventory, construct and code-read files (127
occurrences in 106 code reads, 433 in inventory rows): `ExtremeIndex`, `StartFail`, `DaysBefore`, `ListingDirective2002`
and the like are cited at the file that CALLS them, which the inventory gate's docstring (kb/Work PB762) states is
legitimate ("the citing row names the file that USES it"), and the C# gate and this twin are held to one answer by the
parity fixture. Each of the 106 code reads is a reader plus a refuter; re-siting 433 inventory occurrences is a campaign, not
a slice, and tightening only the twin turns `TheCodeLocationResolver_AgreesWithTheFixtureAndWithPython` red. So the resolver
is unchanged, and the check that was missing is the one a LANDING needs: did this change take a declaration out of the file?

**The fix.** `Tree.symbol_declared(path, symbol)` is the declaration question (a C# name is a suffix of a declared scope
path; any other file's anchor is its mention). `location_moved(location, head, base, ...)` is the change's question: an
entry that resolved at the base and no longer resolves at the head, OR that the base DECLARED in its file and the head only
mentions there. `code_reads.moved_by` (the predicate of `code_read_landing.py`, PB6056) asks it, so a landing that moves a
member and leaves its caller is refused with the re-read as the remedy. An entry the base only called, or anchored in a
string, is no move while the file keeps mentioning it. Self-tests: `case_26` (the PB2314 shape: declared at the base, called at
the head) and `case_27` (a call-site-only entry, an entry unresolved at the base, a bare path and a string anchor are no
move) of `scripts/selftests/spec/code_reads/test_code_reads.py`.

**Re-pointed.** The two reads are re-read at `SetConditionBinder.cs#BindSetCondition` (`code_reads.py import --replace`, a
reader's file and a separate refuter's, slice `1985-c0a1-pb6212`). The design row, the two construct rows, nine inventory rows'
prose (`record_verdicts`, notes only, verdicts restated unchanged: GAP 1 -> 1 and 0 -> 0) and three PB548 goldens' comments
now name the binder that declares each member. The sweep for `SetBinder.<Member>` over the tracked tree (DEVLOG, kb/Work and
adjudication evidence aside) names every site; the members still on `SetBinder` (`BindSet`, `BindSetTo`, `BindSetToNull`,
`RefuseNonReceivable`) were left alone.

**Gate.** See the verdict line recorded in the branch's report.

**Branch review (R1-1, R1-2).** The review found that the landing check sees only FUTURE moves: of 119 C# entries in the
`code-reads-*` stores that their file only calls, 97 (83 reads) DECLARED the member in that file at the read's own pin (e.g.
`ProcedureTableBuilder.cs#DeclBindUse`, moved to `UseStatementBinder.cs`; `CobolIntrinsics.Exact.cs#ExtremeIndex`;
`CobolDate.cs#DaysBefore`), so they counted as confirmed with their code gone. The other 22 were call-site citations from the
start, which the resolver's documented rule allows (PB762). Root fix: `code_reads.moved_since`, the predicate the plan's re-read
group and `edition_status.py` count, now asks `code_location.location_moved(entry, working tree, the read's own pin)` besides
"does it resolve": an entry the pin declares and the tree only mentions has moved. Measured at this tree, `code_reads.py
--check 1985`: 82 reads owed a re-read, 0 before; `edition_status.py --edition 1985` reads NOT COMPLETE on them (the reads are
owed a reader and a refuter, which this change cannot give: they are the account that owns 1985's re-read campaign's work).
Self-test `case_28`. A pin absent from the repository fails loudly (a shallow checkout cannot say what the read saw; CI
fetches full history). R1-2: `SR-14.9.39.3-29`'s notes named the long-gone `SetBinder.cs#DynTryBindSetCapacity` as a location;
reworded to the former member (`record_verdicts`, notes only, GAP 1 -> 1).

