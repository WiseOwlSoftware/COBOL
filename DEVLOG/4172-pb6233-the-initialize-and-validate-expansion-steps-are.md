## Entry 4172 — 2026-11-30 04:02 PST — PB6233: the INITIALIZE and VALIDATE expansion steps are generated-visitor container roots

**Mechanism.** `InitializeAction` (seven leaves) and `ValidateStep` (two) were closed records the source generator did not
know, so four hand switches dispatched the INITIALIZE steps (`InitializeEmitter.EmitAction`, `UsageCollectionPass.InitAct`
with `default: break`, `BoundStores.InitStores`, `BoundInitialize.ReceivingPlaces`) and two the VALIDATE steps
(`BoundValidate.Flatten`, `ValidateEmitter.EmitFormat`). A regex drift test pinned only the emitter's, and its failure text
asked a person to edit the other two. The generated value walk (`OwnValueParts`) reached a VALIDATE element's test only
through the computed `BoundValidate.Elements` property, and it never entered a list of a container root's nodes.

**Re-probe.** On ee11a40ed0 the generated `BoundVisitors.g.cs` (emitted with `EmitCompilerGeneratedFiles`) had no
`Parts_InitializeAction` and no `Parts_ValidateStep`, and its `BoundInitialize` arm yielded only the REPLACING senders.
`BoundSetTo.Targets` and `BoundSetUpDown.Targets`, lists of the container root `BoundSetTarget`, were skipped the same way.

**Fix.** Both roots carry `[BoundNode]` as CONTAINER roots, so the generator emits `IInitializeActionVisitor<T>` and
`IValidateStepVisitor<T>`. `InitializeEmitter`, `UsageCollectionPass.Visitor` and the new `ValidateEmitter.FormatStage`
implement them, and a new step is a compile error in each. The receivers and elements are abstract methods every leaf
overrides: `InitializeAction.Receivers`, read through `BoundInitialize.Receivers` by `ImplicitOperands` and the
`BoundStores` storage view, and `ValidateStep.Elements`. They are methods so that no walk reads them as state. The
generator now walks a list of a container root's nodes, and a helper record holding one (`InitializeOccurrenceArm.Do`).
`StatementChildren` does not enter a container root, by decision: an `InitializeStore`'s `BoundMove` is the meaning of
the one INITIALIZE statement (§2023:14.9.20.4 GR4), and `VersionConformancePass.GateMove` would otherwise gate every
expanded receiver again, though SR4 asks that question of the REPLACING phrase. DESIGN-architecture-review §8.5 records
the decision.

**Tests.** `InitializeLaneDriftTests.NoCompilerSource_DispatchesOnAnExpansionStepByTypePattern` (with its witness
`TheStepScan_SeesTheLeavesAndTheShapeItRefuses`) replaces the regex emitter-arm test.
`EcArgumentFunctionGateDriftTests` gains `OwnValueParts_ReachesATestThroughAListOfContainerSteps` and
`StatementChildren_DoesNotEnterTheInitializeExpansion`, and the root partition lists the two new containers.
`StaleDeferralDriftTests` reads the emitter's visitor arm.

**Verdicts.** `dotnet build WiseOwl.Cobol.sln` 0 warnings, 0 errors. `compare_oracle.py`: IDENTICAL, 23833 cases
(baseline ee11a40ed040). Unit filter over INITIALIZE, VALIDATE, the walks, stores, debug and the listing: 1360 passed and
1 failed (the stale `case InitializeStore` regex, fixed), then 29/29 and the six named tests passed. Conformance
INITIALIZE/VALIDATE: 33/33. RepoDrift architecture: 19/19. `work.py check`: 5438 well-formed. No inventory row: a
behavior-neutral restructuring.

**Train red, fixed.** Train 20261129T044350Z's gate bisected to this branch: RENDERED VIEWS was RED before any test ran,
because `drift_rules.py --check` found `InitializeLaneDriftTests` a tree-wide sweep (the new type-pattern scan enumerates every
compiler source) without `[Trait("Sweep", "tree")]`. The successor cherry-picked both commits onto main dbfc558a41 (clean),
added the class trait, and re-ran: `drift_rules.py --check` "the Host and Sweep traits hold"; `rendered_views.py --check`
OK; build 0/0; unit filter 116/116; conformance INITIALIZE/VALIDATE 28/28; RepoDrift architecture 19/19; semgrep verify PASS.

