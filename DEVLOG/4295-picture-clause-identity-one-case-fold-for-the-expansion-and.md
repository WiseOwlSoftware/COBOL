## Entry 4295 — 2026-12-02 17:54 PST — PICTURE clause identity: one case fold for the expansion and the currency symbol (PB6663); One ODO walk, one offset walk per record, the record-geometry law on RecordLayout, and the FILE STATUS flag reads the binder's inserted subject (PB6658, PB6686, PB6661 in part, PB6679 in part); PB5459: the gate measures under the merged tree's toolchain; the uv 0.13.12 bump

### PICTURE clause identity: one case fold for the expansion and the currency symbol (PB6663)

`PictureClauseIdentity.Of` upper-cased the expansion a second time, after `PictureAnalyzer.FoldPictureCase` had folded it by the edition rule, then searched it for the currency symbol as written. Below COBOL-2014 a non-ASCII lowercase symbol (e-acute) is kept as written, so after the second fold the search missed it: the identity lost its currency string and kept the uppercase letter instead of `$`. Re-probe at --std 2002 (§2023:8.5.3.1 exception 1, currency symbols match iff their strings are the same): a prototype `PIC éé9` under `CURRENCY SIGN "$" WITH PICTURE SYMBOL "é"` and a caller `PIC $$9` (same string) was refused COBOL1688; it now compiles and prints `L=[$42]`, `A=[$42]`.

Fix: `Of` compares expansion and symbol as they stand (both already folded by `CurrencySymbolEquivalence.Fold`). Sibling sweep: the other `ToUpperInvariant` calls on the expansion in PictureAnalyzer compare edit-rule characters, not currency symbols; the one other caller of `Of` (ActivationDescriptions) passes `1`/`N`/`$`. Goldens: `pb6663-strong-type-currency-nonascii-lowercase-match` (2002, accepted) and the refused `-differs` twin. Targeted tests: unit 67 passed; conformance filter 40 passed (the added goldens passed in Conformance.trx).

### One ODO walk, one offset walk per record, the record-geometry law on RecordLayout, and the FILE STATUS flag reads the binder's inserted subject (PB6658, PB6686, PB6661 in part, PB6679 in part)

Wave 20262274, group C, four R2 findings of the PB1754 review around the occurs-depending and record-layout model. All four are
behavior-neutral restructurings; the oracle is the witness.

**PB6658, one walk to the OCCURS DEPENDING table beneath a group.** Re-probe: five walks answered it (`OdoModel.TableUnder`,
`FileModel.HasVaryingTableBeneath`, `DataItem.OdoTableOnOrBeneath`, `DataItem.HasOdoBeneath` with `HasOdoOnOrBeneath`, and
`DataItem.HasOdoTableOfVariableLengthElements`), plus an inline copy in the last arm of `CurrentExtentComposes`. `TableUnder` stepped
into a REDEFINES subtree and the others did not. §2023:13.18.44.3 SR5 refuses an occurs-depending table in either definition
(COBOL0855, an error at every edition), so the difference reached only refused programs. `DataItem.OdoTableBeneath` is now the walk,
REDEFINES aside, and every other question reads it; `TableUnder` and `HasVaryingTableBeneath` are deleted and their twelve callers
moved. `OdoTableWalkDriftTests` pins the answers and refuses a `.Children` scan for `DependingOperand` outside `DataItem.cs` (the scan
matched both deleted walks on the base tree).

**PB6686, the per-item offset walk.** `SymbolTableFinish.DataAttributesOf` and `RecordPlans.CollectOne` asked
`RecordLayout.OffsetInRootWithEveryIndexOne` once per item, a walk of the whole record each time. The new `RecordOffsets` memo reads
each record's offsets from PB6667's one walk (`OffsetsInRootWithEveryIndexOne`), and both answers share
`RecordLayout.PlacedSubject` (a level-66 alias at data-name-2) and `RecordOf`. Measured in process on a 6000-item record: 2626 ms
per-item against 2 ms per record, with equal sums. `RecordOffsetWalkDriftTests.TheRecordMemo_IsTheOneItemAnswer` pins them equal.

**PB6661, in part: the variable-length extent law is record geometry.** `IsVariableLengthRecord`, `MaxDynamicExtent`, the
dynamic-leaf walk, `StructureOf`, `LayoutCodeOf`, `StructureOverhead` and `CarriesStructure` moved from `FileModel` to `RecordLayout`.
`FileModel` asks them, and `RecordLayout` no longer calls `FileModel` (`RecordGeometryHomeDriftTests`). The file-key half (a
`FileKeyMatching` type) is not moved. Thirteen stored 1985 code reads name those members, and `code_read_landing.py` refuses moving
a named member. `KeyIndexOfKeyItem` and `IsInRecordOfFile` changed since their reads' pins, so `code_reads.py resite` cannot carry
them. The note records the rows owed a re-read.

**PB6679, in part: the FILE STATUS scan's abbreviation subject.** The condition binder's carry now holds the subject node it was
bound from, and it records that node against every object it is inserted before (`ResolvedOperands.RecordInsertedSubject`,
§2023:8.8.4.12.4 GR1, the EVALUATE splice of §2023:14.9.13.3 SR8). `FlagConformancePass.FileStatus` reads it and carries none of its
own. `FlagPopulationTests` gains four abbreviation cases, and `FlagPassResolutionDriftTests` refuses a carried subject. The
data-description half is not neutral. A probe of `05 A TYPE NE-T VALUE ZERO` under `>>FLAG-14 VALUE-ZERO ON` and
`VALUE-FIG-CON-LENGTH ON` showed it: the written-clause detectors flag VALUE-FIG-CON-LENGTH on an item whose length the type
specifies, and miss VALUE-ZERO on a numeric-edited one (§2023:13.18.57.4 GR1). Reading the binder's item fixes both and changes
the output, so it goes to the fix lane as a defect.

**Self-review.** Architecture: the model keeps its layering (no `Binding` type is called from `Binding.Model`; the key half's
placement is noted for whoever moves it). Full code: each moved body is token-identical apart from its type prefix. The new walk is
the old `OdoTableOnOrBeneath` recursion, and the carry records only where the binder inserts. Performance: the memo removes the
quadratic walk. `MinExtent` asks `OdoTableBeneath` twice on its bit arm, which is linear. Duplication: the sweep found the fifth
and sixth ODO walks and folded them.

**Verdicts.** Unit `Passed! - Failed: 0, Passed: 44063`. Drift and flag filters passed. Oracle
`=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 5b8cd5d0684e, new 65de3f1b566c) ===` before the PB6679 change. The report of
wave 20262274 C quotes the final run and the audits.

### PB5459: the gate measures under the merged tree's toolchain; the uv 0.13.12 bump

**The uv bump (cherry-picked from `toolchain-bump-uv-0.13.12`, 99d445ed61).** The nightly (run 46828093477) was red on
`latest` alone: `python scripts/toolchain.py latest` printed `BEHIND — uv 0.13.10 → 0.13.12`. `python
scripts/toolchain.py bump` moved toolchain.env and scripts/cloud/setup-env.sh together. The dev box followed in the same
change by `winget upgrade --id astral-sh.uv` (now `uv 0.13.12 (093e301bd 2026-12-01)`). uv is a host-only tool, so the
gate scope did not change.

**kb/Work PB5459: a toolchain bump stopped every gate in both directions.** The gate held the host to the worktree's
own `toolchain.env`. After the host update, every worktree still on the old manifest stopped `NOT RUN [toolchain]` until
it merged the bumped main, and the refusal told the worker to install the manifest's versions. Two workers doing that
would move a shared host back and forth. Re-probe on this tree: `toolchain.py check --scope gate` compared the host
with `toolchain.load()`, the tree's file; `Host.toolchain` did the same.

**Fix shape.** One rule, `toolchain.expected`: the gate measures under the manifest the change's MERGED tree carries,
because the merge group runs that tree. That is the change's own manifest when it moves the block against its merge
base with origin/main (a bump), else origin/main's. `gate_host.Host.toolchain` and `check --scope gate` (and so
linux-gate.sh) read it, and the readiness hook compares the host with it too. Every refusal now goes through
`toolchain.bump_advice`. It says a worker installs nothing and edits no manifest, because a host's tools move only in a
toolchain bump. That bump is one operator unit, run with the lane idle: bump branch, host update, gate, landing
(toolchain.env's header, DESIGN-test-build-ci.md §1.4). After the landing, no worktree needs to merge main before its
gate runs. The self-input tracer learned `git merge-base` and `git show <rev>:<path>` as history reads keyed by their
revisions (`self_test_inputs.GIT_GRAMMAR`), since the real-host self-test now runs them.

**Tests.** toolchain.py's self-test plants git for each arm. A change that leaves the block alone measures under
origin/main's manifest (a header edit does not count as moving it). A moved block is a bump. A merge base with no
manifest is a bump. No merge base means the tree's own manifest, and the source says why. An unreadable origin/main
raises. The advice differs for a bump. The gate's lanes case asserts the refusal tells no worker to install, the
real-host case asserts the source is named, and the hook's case asserts its ASK-OWNER line carries the same advice.

