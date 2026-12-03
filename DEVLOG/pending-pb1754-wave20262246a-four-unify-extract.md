## PB1754 wave 20262246 A: one mcs.json reader, one emitter wiring rule, the dead throw arms, the SR5 resolver (PB6553, PB6264, PB6169, PB6252)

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
