## Entry 4426 — 2026-12-05 10:48 PST — PB6448: the stateless data-item and clause-subject rules leave DataBinder

**What.** kb/Work PB6448 (R2 finding `data-binding-2--architecture--f1#4`, cluster PB1754) named twelve `DataBinder` members
that read no binder state yet were asked from passes and sibling binders, so each asker kept a compile-time dependency on the
god class. Re-probed on this tree: all twelve still on `DataBinder`, with the callers the note lists (and three more:
`DataBinder.SynchronizedClause.cs`, `DataBinder.NameUniqueness.cs`, `AddressOfOperandScreen`).

**The moves.** The data item's own questions are `DataItem` members: `IsWithinConstantRecord` (was the instance method
`IsConstantRecordItem`, a `Parent` walk), `IsUnderStrongTypeDeclaration`, `IsPictureLessLeaf`, `HasGroupValue`,
`ViaReference`. The duplication lens found `HasNoSubordinates` to be a second copy of `DataItem.HasSubordinates`; it is
deleted and its §2023:8.5.1.3.1 remark joins the one that stays. The BLANK WHEN ZERO, JUSTIFIED, SYNCHRONIZED and SIGN
subject rules are one static `ClauseSubjectRules`, asked by the data description passes and the report entry walk alike.
`SectionWords` is `EntrySection.Words()`. `ConstantStoreProhibition` went to its one caller's type, `ExpressionBinder`
(the receiving chokepoint), and DESIGN-architecture-review §8.3's CONSTANT RECORD sentence says so now. The four partials
left empty (`DataBinder.ConstantRecord/GroupValue/PictureRequired/UsageDeclaration.cs`) are deleted and their rule prose
moved onto the passes that enforce the rules.

**Declined: the file split.** `ClausePlacementRules`, `ClausePlacementRule` and the new `ClauseSubjectRules` stay in
`DataBinder.ClausePlacement.cs`. The rule the finding cites is about the type a member lives on, and no asker names
`DataBinder` for them now. Moving the file would change no dependency, and it would leave 22 stored 1985 code reads that
name members in that file each owing a reader-and-refuter re-read. The moves to `DataItem` do owe two re-reads:
`code_read_landing.py` refuses `1985-SR-VI.5.9.3-1` (HasNoSubordinates) and `1985-GR-VI.5.15.6-4` (HasGroupValue),
and the train's landing carries them.

**Evidence.** `compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline a14a9e360221)`. Inventory
code-locations moved by three `record_verdicts` batches (2023: 8 rows, 2002: 3, 1985: 9; GAP 0→0, 1127→1127, 0→0).
`BackendContract` gains two diagnostic-text rows (`EntrySectionWords.Words()`, `DataItem.ViaReference`), which
`BackendContractDriftTests` required. Tests: Unit whole project `Passed! - Failed: 0, Passed: 43434`; RepoDrift whole
project `Passed! - Failed: 0, Passed: 264`; targeted Conformance `Passed! - Failed: 0, Passed: 99`; `work.py check` ✓;
`semgrep/verify.py` PASS (no rule count rose). No goldens: behavior-neutral restructuring, no inventory row.

**Replayed on main 9da03345c3 (wave 20262277 group B).** The branch's three commits were cherry-picked onto current main.
Two conflicts: main had moved the VALUE-literal screen out of `DataBinder.cs` into `ValueLiteralScreen` (PB6464), so the
comment that names the group-level VALUE's home now changes there; and `binder-member-readers.json` was rebuilt from main's
copy less the twelve moved members. Train 20261129T232916Z had gone RED on CITATIONS for this note: line 77 cited
DESIGN-architecture-review's §8.3 and §5.1 without naming the document. The citations now name it. Main had also gained the
2002 row `2002-SR-13.16.58.2-13`, which names the deleted `DataBinder.UsageDeclaration.cs`. A 2002 batch re-sites it to
`DataItem.IsUnderStrongTypeDeclaration` (rows changed 1, GAP 1025 → 1025). Evidence at the replayed head:
`=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 9da03345c337, new 768b511d4892) ===`; Unit
`Passed! - Failed: 0, Passed: 44055`; RepoDrift `Passed! - Failed: 0, Passed: 271`; targeted Conformance
`Passed! - Failed: 0, Passed: 198`; semgrep PASS. `gate.py --audits-only` is RED only on CODE READ LANDING: the two 1985
reads named above still need their reader-and-refuter re-read before the branch can land.

