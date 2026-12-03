## Entry 4294 — 2026-12-02 16:50 PST — PB6659, PB6685: the storage children of a group are one property, and the standard-data layout reads the one offset walk; PB6706: the test harness reads a child's output on threads of its own, not the thread pool; PB1754 wave 20262246 A: one mcs.json reader, one emitter wiring rule, the dead throw arms, the SR5 resolver (PB6553, PB6264, PB6169, PB6252); PB1754 wave 20262274 A: the report section's unit and context (PB6669 step 1, half), the access-blind member digest, MethodLocal reopened

### PB6659, PB6685: the storage children of a group are one property, and the standard-data layout reads the one offset walk

Two behaviour-neutral unifications of the data model's layout rules (PB1754 review, process-only).

**PB6659: "the children that occupy storage" was a lambda written about forty times.** Re-probed at 9c538e5688: `grep` for a
`Children` query or loop filtered by the REDEFINES clause found the filter in 20 queries across `DataBinder.Ptr`, `DataItem`,
`FileModel`, `ItemCategory`, `ItemLength`, `Place`, `TierCIsland`, `IntrinsicBinder`, `BitImageCodec`, `GroupImageCodec`,
`ImageInitializer`, `PublishedRecordEmitter` and `StrongGroupComparison`, plus `foreach … continue` copies in `RecordLayout`
(`OverStorageChildren`), `BitLayout` and `VariableLengthCompatibility`. All but one read `RedefinesTargetName`; `ItemLength.PartsOf`
read `RedefinesTarget`. The two differ only before the REDEFINES pass links the target, because an unresolved REDEFINES is demoted
by clearing the name (PB93). The fix is `DataItem.StorageChildren`, decided on the written clause (§2023:13.18.44.4 GR1: a redefiner
overlays its target and adds no storage), and every one of those sites reads it. `StrongGroupComparison`'s private
`StorageChildren(group)` had extra filters for level-66 entries and anything that is neither a group nor an elementary item, so
it is renamed `ComparedChildren` to avoid a second meaning for the name. The sites that stay on `Children` walk by index and look
past the redefiners that follow an entry (`RecordLayout.ExactExtent`'s overlay maximum and `BitLayout`'s run tail). One query
filters the entries after a sibling (`OdoResolvePass`'s §2023:13.18.38.3 SR22 test), which is not a filter over a group's children,
so it stays as well. `StorageChildrenDriftTests` covers the behaviour (a written redefiner is no storage child whether or not it is
linked, and a demoted one is a storage child) and the structure (no compiler source filters `Children` by the clause in a query or
a skipping `foreach`). Its regexes have fire tests and one quiet control.

**PB6685: `ItemLength.PartsOf` kept a third offset walk.** Re-probed: `PartsOf` advanced a local `offset` by each storage child's
`OccupiedBytes`, which is the sibling sum that PB6667 removed from the RENAMES tiler. `RecordLayout` now has
`OffsetsInGroupWithEveryIndexOne(group)`, the one `WalkEveryIndexOne` rooted at a group. `OffsetsInRootWithEveryIndexOne(record)`
calls it after its root check. `StandardLayout` walks once and places each part at its walk offset minus its enclosing group's.
The two bases agree for every program that compiles: the walk advances by `ExactPhysicalAdvance`, which differs from
`OccupiedBytes` only at a Tier-B class wider than its target, and §2023:13.18.44.3 SR8 forbids a redefiner larger than its target
below level 1. `RecordOffsetWalkDriftTests` gains a behaviour test (the standard-data parts sit at the walk's offsets: a redefiner
is no part, and a table's members are measured within its first occurrence) and a structure arm (no source outside `RecordLayout`
advances a running offset by `OccupiedBytes`). `DESIGN-data-model.md` §2.6 names both members.

**Self-review.** Architecture: one property and one walk, no forwarder, and every caller changed. Code: the cited GR1 is the rule
the property applies. Performance: the property is an iterator, the same per-call allocation as the `Where` it replaces;
`StandardLayout` walks the group once instead of recursing with its own sum. Duplication: the second meaning of
`StorageChildren` in `StrongGroupComparison` is renamed.

**Verdicts.** Targeted unit tests (StorageChildren, RecordOffsetWalk, PhysicalAdvance, SizeArithmetic, StandardDataFormat,
RecordSizeModel, DescriptionCopyCompleteness, GroupKind and the DataItem reflection drift tests):
`Passed!  - Failed:     0, Passed:    91`. Neutrality: `python scripts/arch/compare_oracle.py --base 9c538e5688` printed
`=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 9c538e5688a5, new 976596e8b1c8-dirty) ===`. `python scripts/semgrep/verify.py`:
`PASS`, with no rule's count changed.

### PB6706: the test harness reads a child's output on threads of its own, not the thread pool

Two red legs on 2026-12-02 had the same cause:
- RepoDrift in a branch gate, 56 tests.
- Unit in train 20261202T173939Z, 22 tests. The bisection blamed its only member, account 1's wave C.

Each was one `git ls-files -z` killed at 120 s after using no processor time. The harness drained the child's stdout with
`ReadAsync`, so each block waited for a pool thread. The tests waiting on the shared `TrackedTree.List()` held those threads,
so git blocked in a full pipe. A scratch program reproduced it: with 3,000 pool blockers queued, the pool read had not exited
after 30 s and had read 0 characters; read on its own thread it finished in 47 ms.

`tests/_shared/StreamPump.cs` now reads every child stream on a background thread of its own, in `ProcessObserver`,
`LiveProcess` and the grammar-diagram test. A non-parallel RepoDrift test starves the pool and observes `git ls-files -z`; it fails
with the old drain and passes with the pump. A drift test forbids pool reads of a child's stream in test sources.
It does not cure PB6641 (the AnalyzerBuildsOnce build): in this branch's gate that build was still killed at 360 s after
11-12 s of processor time, slow under host load rather than blocked, and that note stays open.

### PB1754 wave 20262246 A: one mcs.json reader, one emitter wiring rule, the dead throw arms, the SR5 resolver (PB6553, PB6264, PB6169, PB6252)

Group A carried nine PB1754 architecture notes. Four landed here, each its own mechanism, and each behavior-neutral by the
DESIGN-architecture-review §4 oracle: `=== ARCH-ORACLE: IDENTICAL — 24062 cases (baseline 6b9d926a635c, new fb777d3bf5bc) ===`.
PB2622, PB3231, PB6234, PB3252 and PB3289 were not started; each is a large mechanism of its own (see the report's next steps).

**PB6553: one reader of `mcs.json`.** `MessageStore.OpenAt` (the communication facility) and `ServerDefinitions.Read` (the
message control peer) each read the file with their own file-name constant, decode and JSON options: the store refused a
`//` comment (status 91 on every statement) and the peer skipped it. A member named twice inside `servers` threw an
`ArgumentException` that escaped the peer's start instead of the `IOException` (EC-MCS-IMP) its design names. Both now
call `McsDefinitionsFile.Read` (`Runtime/Mcs/`): one path, a BOM-aware decode, `CommentHandling.Skip` with
`AllowDuplicateProperties = false`, absent = null, not JSON or not an object = an `IOException` naming the file. The scenario's
own disagreement is the one behavior change: a commented file is usable for both halves. New tests:
`ServerDefinitionsTests.AFileWithComments_IsRead` and two duplicate-member cases, and `MessageControlTests.ADefinitionFileWithComments_IsUsable`.
Unit Mcs filter 213/213; Conformance messaging (MessagingProcessTests, ScheduledProgramTests, CommunicationCcvsTests) 40/40.

**PB6264: one wiring rule for the per-unit emitter graph.** `UnitEmitters` wired 26 settable `null!` back-references beside
the constructors. Only 16 closed a real cycle, and `ConditionRenderer.Calls` was written and never read. Now every
collaborator is a primary-constructor parameter. `StatementEmitter` is built first over the root, reads its collaborators
from it when it emits, and implements the new `IStatementSink`, which every emitter that nests statements takes at
construction. The SequentialIo/KeyedIo cycle was a single call, the registration sweep's keyed arm. The sweep now takes
the keyed emitter as an argument of the call, and stays in `SequentialIoEmitter`, where thirteen 1985 code reads cite it (a
first cut that moved it to a new emitter turned the CODE READ LANDING audit red). `EmitterWiringDriftTests` refuses a non-private settable `= null!` or emitter-typed
property under `CodeGen`. Four drift tests that pinned the old signatures follow the seam. §8.3 states the seam.

**PB6169: the dead throw arms and the closed hierarchies.** The compiler judged each arm. A script deleted every `_ => throw`
discard arm (169, single- and multi-line), built, and put the arm back wherever the build reported CS8509, CS8524, CS8655
or CS8846. Nine stayed removed: PlaceRenderer 5, LocalNames, PositionRenderer, CallEmitter's omitted probe and
SendingValueTemp.Model. A forgotten case there is now a compile error. Sixteen compiler and front-end hierarchies and eight
internal runtime ones are `closed`. Three stay open, each for a named compiler error or the ABI: `NameClassOf` (CS9383),
`RegionLocks` (test seams, CS9382) and the public runtime types. `ThrowArmRatchetDriftTests` pins the 323 remaining hand
throw arms in 95 files. Unit, whole project: 43664/43664.

**PB6252: the SR5 presented prototype is a resolution step.** `OoConformance.ValidateInterfaceInheritance`, a validation, wrote
`ObjectClassNames._conformingChoice` and `OoInterfaceSymbol.Present`. The IMPLEMENTS check, INVOKE binding and `StorageFormPass`
read the choice correctly only because of the text order of four statements. `OoClassTable.ResolveInheritedPrototypes` is now the
one writer. It chooses through the pure `OoConformance.InheritedPrototypeMismatches`, records the unresolved names in
`InheritedPrototypeConflicts` (which throws when read early), and the validation only reports them. `InheritedPrototypeOrderDriftTests`
pins the one writer and the order before every reader, and `PrototypePointerTypeDriftTests` pins it after the pointer
restrictions. pb1502 conformance cases 13/13; Unit Oo/MethodConformance/order filters 3519/3519.

**Self-review.** Architecture: one mechanism per job in each, no forwarders. The `StatementEmitter` collaborator reads are
property reads of the root, not a forwarding layer. Performance: those reads are a field load each, on no allocation path.
Duplication: the SR5 comparison is written once and asked by the resolver and the reporter.

### PB1754 wave 20262274 A: the report section's unit and context (PB6669 step 1, half), the access-blind member digest, MethodLocal reopened

Group A finished the branch of wave 20262246 A (PB6553, PB6264, PB6169, PB6252, cherry-picked onto main 5b8cd5d068) and merged
train-20261202T160442Z (PB6683, PB6641), then built the first step of the ReportSectionBinder decomposition
(DESIGN-architecture-review §8.3 (12)). Behavior-neutral by the §4 oracle over all of it:
`=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 5b8cd5d0684e, new e2064a4d7b9b-dirty) ===` (the dirty part was documents).

**Carried work, re-checked on main.** Main had grown two enum throw arms since PB6169 measured its pins
(`IntrinsicArgumentRules.Name`, `MetadataRepositoryProvider`'s RAISING import), so `ThrowArmRatchetDriftTests` was red; the pins
follow them. `ArchitectureEdgesDriftTests` was red on the carried PB6169 work itself: the closed `MethodLocal` (compiler.model)
names its codegen subtype `CSharpLocal`, a model -> codegen edge. `MethodLocal` is open by design (a backend derives its own
kind), so it is abstract again and `LocalNames` keeps its arm (pin 2); DESIGN §8.5 wave 2 and the PB6169 note say so.

**PB6669 step 1.** `Binding/ReportSection/` (namespace `WiseOwl.Cobol.Compiler.Binding.ReportSection`, in compiler.binding):
`ReportSectionPart`, the context the driver derives from, holds `_d`, `_scope`, `Edition`, `Since2002`, `NotInCobol85` and
`ExceedsThreeSignificantDigits85`; `ReportPageGeometry` (static) holds `RelativeFirstLineFloor` and the nominal horizontal walk with
its PRESENT WHEN sets. Every moved member keeps its text but its access. Twelve tests read the section through
`TestRepo.ReportSectionSources`/`ReportSectionText`, so later steps edit no test to follow a path. `ReportSectionDecompositionDriftTests`
pins the folder's file-per-type rule, the static geometry with no `EditionContext`, the driver's base, and a ratchet of the names
the driver declares (123; red at the planted 0).

**Two findings the step made.** (1) A move into a sibling type must widen a private member's access, and the re-site's text
digest counted the access modifier, so no step of the design could re-site a read. `code_location.member_digest` now leaves out
the accessibility words (the new `access` position of `scripts/csharp_modifiers.json`), with self-test case_34 and
DESIGN-spec-conformance-review 10.6.1; no stored re-site existed, so no recorded digest changed. (2) Nine stored 1985 reads name
`MinimumLastLine`, `RelativeGroupLowerLimit` and `GroupLimits` at a pin (d615406082) whose text main has since changed, so moving
them owes nine re-reads (`code_read_landing.py`: RE-READ 9 at the first cut). The vertical-limit chain, with
`Cobol85FinalLineCounter`, stays in the driver byte-identical to main until the 1985 lane redoes those reads; PB6669 is `half`.
After the cut-back the landing check named three pure moves (`RelativeFirstLineFloor`), re-sited with `code_reads.py resite`, and
prints `code_read_landing: no stored code read names code this change moves`. Twelve inventory rows took the new sites through
`record_verdicts` (4 at 2023, 8 at 1985; GAP 0 -> 0 both); two cite-resolve baseline entries were re-keyed by hand.

**What the audits found.** `gate.py --audits-only` was red three times before green: ARCH SUBSYSTEMS (the new folder was a hole in
the R2 partition: `r2_subsystems.py` puts `Binding/ReportSection/**` in data-binding, design block re-rendered), LINE ENDINGS (the
helper scripts wrote CRLF through Python's text mode; `line_endings.py --fix`) and RENDERED VIEWS (the drift-rule index could not
read `TestRepo.ReportSectionText`, and would have lost the twelve tests' claim on the report section: `drift_rules.test_repo` now
reads a no-argument helper naming a fixed set of sources, `SET_HELPER`, with a self-test check). Then
`=== GATE AUDITS: GREEN — the gate's 38 audit(s) (full lane, base 5b8cd5d0684e) in 404.5s; the whole population did NOT run ===`.

**PB6543** re-probed: Store still names `HostFile`, `FixedFileAttributes` and `KeySegment`; PB6520 and PB6519 are open, so the
open half waits as recorded. PB2622, PB3231, PB6234, PB3252 and PB3289 were not started.

