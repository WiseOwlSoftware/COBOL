# PB6620 addendum, 2026-12-01: a stored 1985 read whose member's text changed IN PLACE is never counted as owed

**What PB6620 did not name.** PB6620 is about a PURE move (identical declaration, new file). Wave 20262256 group C found the
other half: a stored code read whose member was REWRITTEN in place (same file, new text) is owed a re-read, and nothing lists
it as owed until a later move trips `code_read_landing.py`.

**The case.** The 11 stored 1985 reads of `src/WiseOwl.Cobol.Compiler/Binding/FileControlKeyRules.cs#Screen` and
`#EntryClauses` (1985-SR-VII.2.3.3-3, 1985-GR-VII.2.8.4-2, 1985-SR-VIII.2.3.3-3, 1985-GR-VIII.2.3.4-5, 1985-SR-VIII.2.4.3-2,
1985-SR-IX.2.3.3-3, 1985-GR-IX.2.3.4-8, 1985-SR-IX.2.5.3-4, 1985-SR-IX.2.7.3-4, 1985-SR-XIII.2.3.3-3, 1985-SR-XIII.2.3.3-4)
describe code that PB6474 rewrote on main (the read of 1985-SR-VII.2.3.3-3 still describes the deleted `sortMerge1985`
switch). The extraction branch `worktree-wf_57dff069-506-3` (PB6502) moves `Screen` and `EntryClauses` to
`FileControlKeyScreen.cs` and `FileEntryFormats.cs`; `code_read_landing.py --rev HEAD --base origin/main` then refuses 11 rows
under RE-READ and none under PB6614's re-site, because no moved member carries the text those reads saw. The branch's own
account is `kb/Work/PB6502/2026-12-01-w20262256-resite-does-not-apply.md` (on branch `worktree-wf_57dff069-506-3`, not on
main when this was filed) and `E:/COBOL-coord/scratch/reports/w20262256c-PB6502-report.md`.

**Verified on main (this note's branch, cut from origin/main d06a1df8a3).** `python scripts/spec/code_reads.py plan --edition 1985`
printed 80 lines. `grep -c FileControlKeyRules` over that output printed `0`; the only `Screen` matches are the unrelated
`SortBinder.cs#Screen...` rows (1985-SR-XI.2.5.3-3 and seven more). So on main the planner does not list the 11 reads as owed:
they are owed in fact and invisible until a move reaches them. `plan` lists a read whose member MOVED since the pin
(`moved: code-location ... the member moved to another file`) and does not list a read whose member is still declared in its
file with different text.

**Sites.** `scripts/spec/code_reads.py#moved_since` (its answer is moved or not, never changed in place) and
`scripts/spec/code_read_landing.py#refusal` (it learns of the rewrite only when a change touches the member's file set). The
same root shows in PB6510: `plan_wave.py` plans a group for a plain implementer when a move owes re-reads, and cannot see the
reads a rewrite already owes.

**Fix direction.** `moved_since` (or a sibling beside it) also compares the member's normalized declaration text at the pin
with its text now, and `plan` lists a read whose member changed in place as owed (its own state, "changed"), so the owed set is
whole before any move. PB6620's re-site stays for the pure move; a rewrite always owes a re-read, and the plan says so up
front. Pair it with a self-test arm for each of moved, changed in place, and unchanged.
