# PB6470 step 1 on current main: 7 of its 27 stored 1985 reads re-site, 20 still owe a re-read (wave 20262256 group A)

**Where it is.** The local branch `pb6470-step1-on-5c6064908b-w20262256a` (d9b2764f21) carries step 1 re-applied onto main
5c6064908b. It sits on top of this wave's PB6520 commits; its own commits start after b7abf0ed08. Three conflicts were resolved:
- DESIGN-architecture-review §8.3's binder list now names seven binders and keeps the later services line.
- PB6473's Sites now name `IoControlBinder.cs`.
- PB6497's `ResolveRerunConditions()` call moved out of `FileControlBinder.ResolveFiles` with `ResolveApplyCommit()`.
  `ResolveFilesPass.Run` calls `IoControl.ResolveRerunConditions()` and then `IoControl.ResolveApplyCommit()` right after
  `FileControl.ResolveFiles()`. This keeps the order in which ResolveFiles called them, and both are now `internal`.

The build was clean (`0 Error(s)`, `0 Warning(s)`).

**Why it is not on the wave's branch.** `code_read_landing.py --rev HEAD --base origin/main` named 27 stored 1985 reads.
- 8 are pure moves (`BindIoControl`, `LinkSameRecordArea`). `code_reads.py resite` confirmed 7 of them, and the branch
  carries those 7.
- 1985-SR-XI.4.1.3-8 would not re-site. Its other entry, `SortBinder.cs#ScreenSameClauses`, already differs from its pin.
- 19 are RE-READ rows: their entries `ScreenSameOperands`, `ScreenSameClauses` and `SameOccurrenceRule` have changed since
  the reads' pin 1df234fa72. For example, `resite --from …IoControl.cs#ScreenSameClauses --to IoControlBinder.cs#ScreenSameClauses`
  answers `the member's text there (6ac5107d9a29) is not the text the read saw at the pin 1df234fa72 (b20bc4251bab)`.

On main those reads are already stale, but they still resolve, so nothing counts them. The move is what makes them owed.

**To land it.**
1. Re-read the 20 rows on that branch: `code_reads.py plan --edition 1985`, a reader and a refuter, then `import --replace`.
   This is the 1985 code-read lane's work.
2. Merge main, run `gate.py --audits-only`, then the train's gate.

The rows are 1985-FMT-VII.2.13.2, 1985-SR-VII.2.13.3-1 to -4, 1985-GR-VII.2.13.4-1, 1985-GR-VIII.2.6.3-2, 1985-GR-IX.2.8.3-2,
1985-SR-X.4.6.3-3, 1985-FMT-XI.2.4.2, 1985-GR-XI.2.4.4-1, 1985-FMT-XI.2.5.2, 1985-SR-XI.2.5.3-1/-2/-3/-4/-6, 1985-GR-XI.2.5.4-2,
1985-GR-XIII.2.4.4-2 and 1985-SR-XI.4.1.3-8.

The older branch `pb6470-step1-iocontrolbinder-w20262218c` is superseded by this one.
