## Entry 4751 — 2026-12-13 15:11 PST — Six R2 restructurings around the binder driver: one file-key rule over runtime bands, the pre-bind screens as ValidationSchedule.Screen, the locale vocabulary below values, the repository provider split, area formals by reference; PB6679: the FLAG-14 data-description detectors read the bound item, not the written clauses; PB6383: one binder owns the three address-identifier formats, one screen owns the pointer-store restriction

### Six R2 restructurings around the binder driver: one file-key rule over runtime bands, the pre-bind screens as ValidationSchedule.Screen, the locale vocabulary below values, the repository provider split, area formals by reference

Wave 20262476 group B, kb/Work PB6445, PB6660, PB6390, PB6246, PB6676 and PB6339. Every change is behavior-neutral: no emitted
C# and no diagnostic changes, which the DESIGN-architecture-review §4 oracle checks against the base. PB6432 and PB6523 are not
landed here (see the end).

**File-connector keys (PB6445, PB6660).** Re-read on the base: `BinderDriver.Bind`'s unit loop and the two `QualifyClassFiles`
loops each spelled the EXTERNAL, sort-merge and ordinary arms, the OBJECT loop with a literal `"::SORT::"`, and the runtime matched
`"::EXT::"` with four literals of its own in `FileRegistry`. The bands are now constants of one runtime type,
`Runtime.IO.FileRegistryKey` (`ExternalFileBand`, `InstanceFileBand`, `FactoryFileBand`, `SortFileBand`,
`ExternalRecordAreaPrefix`, `Separator`, `IsExternal`). The members keep the compiler constants' names, so the stored 1985 read of
§1985:X.1.3.7 GR1 re-sites as a pure move (`code_reads.py resite`). The one rule is `FileConnectorKey.Qualify(file, ownerKey,
FileKeyOwner)`. `FileKeyOwner` is a closed set of three owners, each holding its own bands, so the asymmetry between an OBJECT SD
(`::SORT::`) and a FACTORY SD (`::FACT::`) is data on the owner and no switch is needed. `FileRegistryKeyDriftTests` refuses a band
literal anywhere else under `src/` and pins the six internal keys and the EXTERNAL key for each owner.

**Pre-bind screens (PB6390).** The six raw-tree screens (the fused walk of the level-number, area, integer-n and procedure-format
screens, then the end-marker and directive-placement screens) are now `Validation.ValidationSchedule.Screen(tree, edition, sites)`.
`BinderDriver.Bind` calls it first, in the same order and with the same replays. DESIGN-architecture-review §8.1 layer 10 and the
§8.3 BinderDriver row give ValidationSchedule two phases. kb/Work PB2320's addendum records the amended target. The edges file
replaces six BinderDriver → Validation pairs with one.

**Locale vocabulary (PB6246).** `LocaleCategory`, `LocaleCategorySet` and `LocaleIdentification` moved from `Control/LocaleState.cs`
into `Runtime/Globalization/` with their bodies and namespace unchanged. Five inventory rows were re-pointed through two
record_verdicts batches: the new location first, then the old one retired. The run-unit read in `LocaleCollation` stays where it
is: DESIGN-architecture-review §8.3 (7) assigns it to the values-layer raise contract (Cut 3, kb/Work PB6247).

**External repository provider (PB6676).** `MetadataRepositoryProvider` (790 lines, two interfaces) is split into three types in
`Binding/Repository`. `RepositoryIndexCache` (`IRepositoryProvider`) holds the search and the caches. `ImportedOoSymbols`
(`IOoImporter`) holds the class, interface and method import. `ExpansionFileInspector` covers the output directory's expansion
files. `RepositorySearchSpace`, `RepositoryFamily` and `RepositoryEntryOrigin` moved into the same folder. The registrar-to-namespace
rule was written twice; it is now `ModuleNamespace.OfRegistrar`, and the output assembly's name is
`RepositorySearchSpace.OutputAssemblyName`. Seventeen inventory rows (11 for 2023, 6 for 2002) and the two listing census files
now name the new types.

**Area formals (PB6339).** Which formal owns an area class's pointer is now the reference `RedefinesClass.AreaFormal`.
`FormalCarrier.IsAreaFormal` and `LinkageBinder.GlobalBridgeMembersOf` compare identity and no longer compare `__lnk` text. The
carrier and argument-area text joins the L4 row of DESIGN-backend-abstraction §1.3 and kb/Work PB4584's sites (an addendum), so
the L4 wave removes it.

**Not landed.** PB6523 remains blocked: five stored 1985 reads name the `FileRegistry` switches it deletes, and re-reading them is
the 1985 code-read lane's job. PB6432's remaining step (the kept state as `KeptAttachment`) needs a design decision about where
`Attach` and `Detach` belong before the extraction, and needs a host-I/O Linux gate. It is left for a slice of its own.

**Verification.** Targeted unit, RepoDrift and conformance classes covering every changed file passed, along with preflight and
the gate audits; the report quotes each verdict line.

**Finish (wave 20262480 C).** A train dropped the branch for a conflict with main. The finisher merged origin/main (04286c739e). Five inventory rows conflicted: GR-11.6.4-1, GR-12.3.8.4-6, -9, -10 and -11. Each kept this branch's re-sited witness (the MetadataRepositoryProvider split) and gained main's new `facility` field; main changed no other key in those rows. DESIGN-architecture-review.md merged cleanly. Build 0/0. `=== ARCH-ORACLE: IDENTICAL — 24756 cases (baseline 04286c739e31, new 9953d21ae278) ===`.

### PB6679: the FLAG-14 data-description detectors read the bound item, not the written clauses

**Mechanism.** `FlagConformancePass.VisitDataDescriptionEntry` (FLAG-14 g, j, k, l; §2023:7.3.15.4 GR4) worked out the PICTURE
category, the length, group-ness and the level a second time from the entry's written clauses, after the data binder had already
worked them out. PB6715 had moved the TYPE arm onto the bound item. The untyped arm still called `PictureAnalyzer` a second time
with a discard edition and kept a usage-keyword test (`UsageGivesNoLength`), a level test and a next-sibling walk
(`HasSubordinates`/`NextEntry`). The FILE STATUS half of the note (the inserted abbreviation subject) landed earlier
(w20262274c); the re-probe confirmed it on this tree (`InsertedSubjectOf` is the pass's only subject source).

**Re-probe** (`E:/COBOL-coord/scratch/acct1-pre/w20262476/w20262476d/probes/flagdd.cob`, `flagdd2.cob`, `--std 2023`).
Before the change: TYPE and PICTURE numeric-edited items flagged g/l, a picture-less item and an `ALL "AB"` 77 flagged k, and a BWZ
numeric item flagged j. After the change the output was the same, with one difference: `01 N1 USAGE NATIONAL VALUE SPACE.` now
draws k. The written-clause reader counted every usage except DISPLAY as fixing a length. §2023:13.16.3 SR8 lets a PICTURE
be left out only for the usages that fix a length, and NATIONAL is not one of them, so N1 is "a data item with no specified
length".

**Fix.** The pass reads the written VALUE clause, the syntax it flags and the line it anchors to (`WrittenValue`), and asks
every description fact of the entry's item (`DescriptionDemand.ItemOf`): g/l/j read `Pic.Category`; k reads
`HasNoSpecifiedLength`, true when the item has no subordinates and either no PICTURE or only the one the VALUE implies
(§2023:13.16.3 SR9). Deleted: `TypedItem`, `Clauses`, `IsNumericEditedPicture`, `UsageGivesNoLength`, `IsRealDataLevel`, `Level`,
`HasSubordinates`, `NextEntry` and the discard `EditionContext`. `FlagPassResolutionDriftTests` now refuses a clause read
(`pictureClause()`, `usageClause()`, `blankWhenZeroClause()`, `levelNumber()`) or a `PictureAnalyzer.` call in the pass's
files. DESIGN-flag-directives.md increments 1a/1b and the g/j/k table rows now describe the bound read.

**Goldens.** `7.3.15-FLAG-14/pb6679-flag14-national-no-picture` (accept 2023, warn-at 2023 VALUE-FIG-CON-LENGTH, prints `[ ]`)
and `pb6679-flag14-national-no-picture-before-2023` (refuse-at 2014, COBOL0900). `FlagPopulationTests.ValueFigConLength_ReadsTheBoundDescriptionsLength`
has seven cases: picture-less, DISPLAY, NATIONAL (flagged); PICTURE, BINARY-LONG, COMP-1, group (not flagged).

**Inventory.** Row GR-7.3.15.4-4 (CONFORMS) re-sited by a `record_verdicts` batch: `#IsNumericEditedPicture` retired,
`#VisitDataDescriptionEntry` and `#HasNoSpecifiedLength` added with the new unit test and golden as witnesses; GAP 0 → 0. The
first preflight was RED on `SpecTraceabilityInventoryDriftTests.EveryCodeLocation_ResolvesInTheTree` for exactly that row.

**Sweep.** `grep PictureAnalyzer.Analyze(` outside `src/WiseOwl.Cobol.Compiler/Binding/` finds nothing, so no other pass
works out a picture category again after binding.

**Found, not fixed (lead).** `01 G USAGE BINARY-LONG. 05 H VALUE ZERO.` is refused with COBOL0870 (and under COMP-1 with
COBOL1521). `SynthesizeImpliedPicturesPass` implies an SR9 PICTURE for a leaf whose effective usage, which it inherits from the
group, is one SR8 forbids a PICTURE for.

**Tests.** Unit: `Passed!  - Failed: 0, Passed: 262` (FlagPopulation, FlagPassResolutionDrift, FlagDirective,
DiagnosticPosition, ImpliedPicture, ExtractBoundaryDrift). Conformance: `Passed!  - Failed: 0, Passed: 8` (pb6679, pb6715,
pb1374).

### PB6383: one binder owns the three address-identifier formats, one screen owns the pointer-store restriction

kb/Work PB6383 (R2 finding procedure-binding-7--architecture--f1#1, cluster PB1754) found that the SET family binders hosted
three services other verbs reached through `host.Set`: the §2023:8.4.3.13 program-address-identifier binder (CALL, INVOKE and
the relation operand reached it through `PtrBinder.BindAddressIdentifier`), INITIALIZE's implicit-SET screen and PERFORM
VARYING's index target. The function-address-identifier was bound inline in `SetAddressBinder.BindSetFunctionAddress`, and
the data-address-identifier lived in `PtrBinder`, so the three formats of one identifier family sat in three types.

**Re-probe.** On the base (e58c07ef6b) the members sat where the note's "Tree since the pin" paragraph says:
`SetAddressBinder.BindProgramAddressOperand`, `ProgramAddressLiteral`, `ScreenAddressName`, `AddressNameOfIdentifier` and the
inline operand half of `BindSetFunctionAddress`; `SetPointerBinder.ScreenImplicitSet` and `PointerAssignmentReason`;
`SetIndexBinder.SetTargetOf`; `PtrBinder.BindDataAddress`, `BindAddressIdentifier`, `AddressIdentifierOperand`. Callers:
`InitializeBinder.ElementaryAction` (`host.Set.Pointer.ScreenImplicitSet`), `ControlFlowBinder.BindVaryingLevel`
(`host.Set.Index.SetTargetOf`), `PtrBinder.BindAddressIdentifier` (`host.Set.Address.BindProgramAddressOperand`).

**Fix shape (the note's Target, DESIGN-architecture-review §8.3 SetBinder row amended).**
- `Binding/Procedure/Verbs/AddressIdentifierBinder.cs` (new) binds §2023:8.4.3.11, 8.4.3.12 and 8.4.3.13: `BindDataAddress` (with
  the `AddressOfOperandScreen` and the cell-backing check), `BindFunctionAddress` (the operand half of the old
  `BindSetFunctionAddress`; it returns a `FunctionAddressOperand`, and an identifier-1 whose shape the resolver has not built
  comes back as the resolution so the SET statement stays unsupported exactly as before), `BindProgramAddress`,
  `BindAddressIdentifier`, `AddressIdentifierOperand`, with the literal, the SR1 screen and the function-identifier arm private.
  Every surface asks it through `StatementBinder.AddressId`.
- `Binding/Procedure/Verbs/PointerStoreScreen.cs` (new) holds the §2023:14.9.39.3 restriction verdict of one pointer store:
  `ScreenPointerReceiverRestriction` (SR19, moved from PtrBinder so the implicit SET no longer reaches into PtrBinder),
  `RejectRestriction`, `PointerAssignmentReason` (SR20/SR22) and `ScreenImplicitSet` (§2023:14.9.20.4 GR4), asked through
  `StatementBinder.PointerStore` by the SET pointer binders, PtrBinder's Format 7 and ALLOCATE/FREE screens, and INITIALIZE.
- `ExpressionBinder.SetTargetOf`, beside the `IndexTargetOf` it wraps; SET Formats 1/2 and PERFORM VARYING call it there.
- No forwarder remains; every caller changed in this change.

**Neutrality.** `python scripts/arch/compare_oracle.py --no-build` at e6cb28093f:
`=== ARCH-ORACLE: IDENTICAL — 24756 cases (baseline e58c07ef6b87, new e6cb28093fc6) ===`.

**Pins re-pointed** (the moves are intended; no output changed): `AddressOfOperandScreenDriftTests` (owner
`AddressIdentifierBinder.cs#BindDataAddressOperand`), `DataPointerStoreDriftTests` and `ProgramPointerStoreDriftTests` (the
routes' new files), `InitializeLaneDriftTests` (message), `ThrowArmRatchetDriftTests` (the `AddressNameOfIdentifier` throw arm's
pin moves from SetAddressBinder.cs to AddressIdentifierBinder.cs), `PredefinedNullContextDriftTests` (AddressIdentifierBinder.cs
exempt for the same ProgramNameLiteral route), `Listing/string-parameter-members.json` (three entries renamed; one added for
`BindFunctionAddress`, whose `site` string words a diagnostic exactly as `BindProgramAddress`'s does; 127 of the 135 ceiling).

**Layering and the register.** The two types live in Binding/Procedure/Verbs: composed by `StatementBinder` (namespace Binding.Bound), a home in Binding.Procedure would add a pair to the tolerated Binding.Bound -> Binding.Procedure row, which never gains one. In Verbs they add two pairs to the tolerated Binding.Bound -> Binding.Procedure.Verbs row, admitted by hand under its remover PB2347 in `architecture-edges.json` (the walk 31 -> 33), as PB3223 and PB2312 did; `python scripts/arch/census.py` recorded a census at 039263668a (the edges landing audit requires it when a tolerated row gains pairs, kb/Work PB6991), and the row's `uses` is that census's 33. The inventory rows whose code-location named a moved member were re-sited by two record_verdicts batches (2023: 19 rows, 22 witnesses retired and re-added, GAP 0 -> 0; 2002: 6 rows, 7 witnesses, GAP 2548 -> 2548).

`ExpressionBinder.SetTargetOf` keeps the moved member's tokens (its two `host.Expr` reads are this binder), so the two 1985 code reads that cite it were re-sited by `python scripts/spec/code_reads.py resite --edition 1985 --all` (2 re-sited, 0 refused) rather than owed a re-read.

**Goldens.** None: an extract wave changes no behaviour (the oracle above is its witness); no inventory row (closes_rows: []).

**Lead found.** An identifier-1 of an unbuilt reference shape is a `BoundUnsupported` (the StatementNotImplemented warning)
on the function arm but the ReferenceShapeNotImplemented error (COBOL0899) on the program arm; kept as found, reported as a lead.

**Targeted tests.** The 16 drift classes over the moved members (106 tests), then the 7 re-pointed: `Passed! - Failed: 0,
Passed: 42`.

