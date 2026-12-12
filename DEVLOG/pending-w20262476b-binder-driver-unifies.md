## Six R2 restructurings around the binder driver: one file-key rule over runtime bands, the pre-bind screens as ValidationSchedule.Screen, the locale vocabulary below values, the repository provider split, area formals by reference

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
