## Entry 4557 — 2026-12-09 00:49 PST — The CIL census no longer counts a compile with no image as a writer Success; PB6947: a reference to the standard class BASE is the runtime's type in the emit tree; PB6954: WOCA0006 judges members, the unit the family table owns

### The CIL census no longer counts a compile with no image as a writer Success

PB6953. The 319 "Success without image" compiles of the cold census are the nist-continuity population, which the census compiles check-only: the driver returns Success with an empty output path and no tree. The census read the status alone, inflating cecil's Success from 90 to 409. `WriterImage.Capture` now names such a compile `CheckOnly` (no output named) or `NoImage` (an output named and not written, a driver defect); `cil_census.py` tallies them apart and fails an admitted program whose writer reports `NoImage`. Tests: `ACompileThatWroteNoImage_IsNoWriterSuccess` (7 census/surface tests passed), self-test `case_a_compile_that_wrote_no_image_is_no_writer_success` (GREEN). No inventory row; process only.

### PB6947: a reference to the standard class BASE is the runtime's type in the emit tree

`CarrierTypes.Of` typed `OBJECT REFERENCE BASE` as `ModuleType("BASE")`, a type the module never declares; `EmitModule.OoTypes` listed BASE and `__FACTORY_BASE` to keep the checker quiet, and an IL printer could not have resolved either. Re-probe on this build: a STRONG typedef record with `OBJECT REFERENCE BASE` and `FACTORY OF BASE` fields compiled and ran (the latent defect: no IL printer reads OO types yet).

Fix at the one place: `ClassRef` gained `Standard` (set by `OoDataBinder` from `OoSymbolOrigin.Standard`, carried on `ObjectRefDescriptor`, outside `Carrier.KeyText`, the wire contract). `CarrierTypes.Of` returns `RuntimeRefs.Types.BASE` / `__FACTORY_BASE` for a standard class, and a `ModuleType` for a group's own class that shadows the name. BASE and its factory left `OoTypes`, so the checker now refuses a `ModuleType` naming them. Sibling sweep: the one `ClassRef` construction site is `PicInfo`; the other reference arms (universal, group, imported) are unchanged. The imported-class half stays open in PB6947 (needs a tree type naming the assembly, with the first converted OO family).

Golden: none (compiler-internal, no conformance row); unit test `PlaceTreeTests.AReferenceToTheStandardClassBase_IsTheRuntimesType`. Targeted: Unit filter (PlaceTree, OoClassReferenceClrNames, EmitTree, HostEntry, Carrier, Admission, StorageEmit, RuntimeRefs) 786 passed; Conformance (ExternalRepositoryClassImport, OoSpine, ByteWindowResidue) 126 passed.

### PB6954: WOCA0006 judges members, the unit the family table owns

**The mechanism.** The emit families own members (`FamilySource.Member`), but analyzer WOCA0006
(`ConvertedFamilyRawTextAnalyzer`, PB6857) judged whole files from `Tree/ConvertedFamilySources.txt`, while the ratchet's
`NoMemberOfAConvertedOrLoweredFamilyWritesRawText` re-judged the same rule per member at test time. Two mechanisms, two
granularities: a file that holds two families' members (`Verbs/AcceptDisplayEmitter.cs`, Display and Accept;
`DispatchEmitter.EmitDispatchMethod`, the ProgramShell member that opens every statement family's text run) could not
hold a Converted family beside an Unconverted member, and that blocked plan r2 P3's wiring (PB6939).

**The re-probe.** On this tree the old analyzer read a table line `path#Member` as a path and refused it as stale
(WOCA0008): the table could not name a member. With the fix, a planted table line
`src/WiseOwl.Cobol.Lowering/Verbs/AcceptDisplayEmitter.cs#AcceptDisplayEmitter.EmitDisplay` over the real lowering build
refused exactly `EmitDisplay`'s two raw calls (`AcceptDisplayEmitter.cs(55,13)` `CodeWriter.Node`, `(61,9)` `CodeWriter.Line`)
and none of `EmitAccept`, `EmitAcceptDevice` or `EmitAcceptTemporal`, and a line naming `#AcceptDisplayEmitter.EmitGone`
was refused WOCA0008 "names no member of its file". The probe line was removed.

**The fix.** One granularity, one mechanism. A table line is a path (the whole file) or `path#Type.Member`, written from
`FamilySource.TableEntry`; `ConvertedFamilyRawTextAnalyzer.Owns` states what a member entry owns (the member, its
overloads, a nested type's members), and `MemberKey` keys a raw-text site by the member that holds it (a lambda or local
function by its member, an accessor by its property or event) in the ratchet's key shape. WOCA0008 also refuses a member
entry that owns no member of its file. The analyzer now covers every raw-text form the ratchet counts (a run's `Close`, the
builder's hatch doors, a hatch node by `new`), so the ratchet's test-side copy (`SitesOfConvertedFamilies` and its two
tests) and `FamilySource.Owns` are deleted. `AcceptDisplayEmitter.cs` is partitioned by member between the Display and
Accept rows. DESIGN-emit-tree.md section 9 states the rule; DESIGN-backend-abstraction.md and the implementer's agent
definition follow.

**Tests.** `ConvertedFamilyRawTextAnalyzerTests` gains a shared-file test (owned overloads, a lambda, a property accessor,
a nested type's local function refused; another family's member and a name-prefix member accepted), the ownership rule,
the run/hatch-door/hatch-node forms and a stale member entry; `EmitFamiliesDriftTests` holds the table equal to
`TableEntry` of every Converted and Lowered source. No inventory row: process only.

