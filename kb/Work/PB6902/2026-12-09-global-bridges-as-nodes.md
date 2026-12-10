# PB6902 addendum (wave 20262433 group A, 2026-12-09, base 8f203549b4): the GLOBAL bridges as emit-tree nodes

This file stands beside the note (CLAUDE.md rule 8). It finishes the part of the open half that is this row's own: the GLOBAL bridges
(`kb/Work/PB6902/2026-12-09-reprobe-w20262428a.md`, first bullet). The note stays `half`: the rest of `EmitProgramClass`'s text is
other families' producers (below).

**Re-probe.** On 8f203549b4 the ratchet (`UnconvertedCSharpSites.json`) still lists `ProgramClassEmitter.EmitProgramClass`, and its only
text of its own was the two bridge lines (`CallBridgeKind.Cell` and the `ref` form). The producers named as blockers had not changed:
`OoEmitter.EmitExternalBackings`/`EmitPointerBackings` (text), `SequentialIoEmitter.EmitImplicitClose`, `TransactionEmitter.EmitRetire`.

**Decision 7 (2026-12-09): a bridge reads its target as the declaring program's binding model says it is declared, not by waiting for the
text that declares it.** The blocker was "the member's kind is declared by text". The kind is a fact of the container's data: the backing
renderers declare a Tier-B root's backing as a property exactly when its class is cell-backed (`OoEmitter.BackingIsProperty`), and its cell
as a property unless the class is ADDRESS-OF-taken, whose cell is a field holding its storage (`OoEmitter.CellIsProperty`, read off
`StorageTier.AddressableCellOf`); every other bridged member is a field. The binder hands a Backing or Cell bridge its root
(`CallBridge.Item`), so the emitter asks the root's class, never compares a name. The answer lives beside the
two renderers, so a renderer that changes a member's form changes it in one file.

**What changed.**
- `PropertyDecl` may return by reference (`Type` a `ByRefType` of kind `Ref`; D10 checks the variable's type). Rule B12 holds its getter to a
  place that outlives the call (a static field, a field of an object, an array element, the variable a by-reference getter returns), red on
  a local (CS8168), a field of a struct's `this` (CS8170) and a value (CS8150). The C# printer writes `ref` before the type.
- `ProgramClassEmitter.GlobalBridge`: `private ref T X { get { return ref anchor.X; } }` for every member but a cell, and
  `private StorageCell X { get { return anchor.X; } }` for a cell; `ProgramClassEmitter.Anchored` is the one form of a `ContainerAnchor`
  (the `__outer` chain, or the container's class for a static member), a switch over the closed `ContainerAnchor`. `ContainerAnchor.Static`
  carries the container's depth, as `Instance` does, never its class's name, so the emitter walks `Parent` to the container and compares no
  name (`StorageTierSlice.AnchorOf`, `InheritStep`). `PlaceRenderer.Anchored`, its text twin, had no other caller and is deleted.
- The binder hands a Backing or Cell bridge its root (`LinkageBinder.GlobalBridgeMembersOf`, `CallBridge.Item`), so the emitter reads the
  member's form off the root's class (decision 7).
- `PlaceTree` reads a bridged root or index cell (`ProgramClassEmitter.ReferenceBridges`) as the `DerefPlace` of its bridge's getter, never as a
  field of the class. The first capture showed why: a contained program whose bridges were its only text now had no class-body door, so B1
  checked its references, and 110 cases failed (`B1: … declares no field 'R'`, from the Move, Display and Set families).
- The C# printer printed a nested type's members with the TOP type as the type being printed, so a static member of the top type printed
  bare. In a contained program of a RECURSIVE program, the bridge `ref long S => ref S;` bound to itself and the program hung (probe
  `recf.cob` in the wave's scratch: exit 124 on this branch before the fix, `0042 07 HELLO GRP SBAS` on main's build and after it).
  `CSharpExprPrinter.Nested` prints a nested type's members with it as their type, and a static of another module type named from inside a
  nested type is rooted at the module's namespace (`global::Cobol.X.Top.S`): a member of the nested type spelled like the top class would
  capture its name (the PB6919 capture from the other side; `HostEntryTests.AHost_KeepsAMemberNamedLikeTheEntryClass_UnrenamedInThePublishedRecord`
  went red without it, CS0120 on the published record's member `CobolNum_2`).

**Proof.** `compare_oracle.py --conversion --families ProgramShell --base 8f203549b4`: `=== ARCH-ORACLE: CONVERSION — 388 of 24471 cases moved
their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 8f203549b4ad, new e26252a465a8-dirty) ===`.

**Still text in `EmitProgramClass`, and its owner** (the ratchet entry stays):
- `OoEmitter.EmitExternalBackings`, `EmitPointerBackings`, `EmitExternalDescribes` (the backings' renderers, shared with the OO type half).
- `ActivatedFormalEmitter.EmitCallMethod` (the parameters family), `TransactionEmitter.EmitRetire`/`EmitMembers`, `CommunicationEmitter.EmitMembers`,
  `SequentialIoEmitter.EmitImplicitClose`, `ReportWriterEmitter.EmitBeforeReportingSelectors`, `DispatchEmitter.EmitDispatcher` (PB6906's doors).
- The class-body run itself (`CodeWriter.OpenMembers`), which stays while any of those writes text.

**Measure** (plan r2 section 4.2), `git diff -w --numstat` of `src` against 8f203549b4 (added/removed): converted 85/35 (`ProgramClassEmitter`);
printer 16/5 (`CSharpDeclPrinter` 6/3, `CSharpExprPrinter` 10/2); infrastructure 79/29 (`EmitBodyChecker` 28/1, `EmitDeclarationChecker` 7/3,
`PlaceTree` 16/10, `TreeEmission` 5/2, `UnitEmitters` 2/2, `ProgramEmitter` 2/2, `OoEmitter` 11/0, `PlaceRenderer` 0/9); binding model 17/15
(`AccessPath`, `StorageTierSlice`, `InheritStep`, `LinkageBinder`, `BoundUnit`); fix-lane: none.

**Sites:** `src/WiseOwl.Cobol.Lowering/ProgramClassEmitter.cs` (`GlobalBridge`, `Anchored`, `ReferenceBridges`, `IsByReference`, `GlobalPresence`),
`src/WiseOwl.Cobol.Lowering/Verbs/OoEmitter.cs` (`BackingIsProperty`, `CellIsProperty`), `src/WiseOwl.Cobol.Lowering/Roslyn/PlaceTree.cs` (`Member`, `RootField`,
`IndexCellPlace`), `src/WiseOwl.Cobol.Lowering/Emit/TreeEmission.cs`, `src/WiseOwl.Cobol.Lowering/UnitEmitters.cs`, `src/WiseOwl.Cobol.Lowering/ProgramEmitter.cs`
(`BeginUnit`), `src/WiseOwl.Cobol.Lowering/Roslyn/PlaceRenderer.cs` (`Anchored` deleted), `src/WiseOwl.Cobol.Lowering/Tree/EmitBodyChecker.cs` (B12),
`src/WiseOwl.Cobol.Lowering/Tree/EmitDeclarationChecker.cs` (D10, B12), `src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpDeclPrinter.cs`,
`src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpExprPrinter.cs` (`Nested`, `StaticQualifier`), `src/WiseOwl.Cobol.Compiler/Binding/Model/AccessPath.cs`
(`ContainerAnchor.Static`), `src/WiseOwl.Cobol.Compiler/Binding/Model/StorageTierSlice.cs` (`AnchorOf`), `src/WiseOwl.Cobol.Compiler/Binding/InheritStep.cs`,
`src/WiseOwl.Cobol.Compiler/Binding/LinkageBinder.cs` (`GlobalBridgeMembersOf`), `src/WiseOwl.Cobol.Compiler/Binding/Model/BoundUnit.cs` (`CallBridge`),
`docs/rearchitecture/DESIGN-emit-tree.md`, `docs/INTERPROGRAM_DESIGN.md`,
`docs/rearchitecture/DESIGN-backend-abstraction.md`, `tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/EmitDeclarationRulesTests.cs`,
`tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/PlaceTreeTests.cs`, `tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/PlaceTreeDriftTests.cs`,
`tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/EmitTreeLoweringTests.cs`, `tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/NumericMoveTests.cs`,
`tests/WiseOwl.Cobol.Tests.Unit/ModelAccessStructureTests.cs`, `tests/WiseOwl.Cobol.Tests.Unit/ThrowArmRatchetDriftTests.cs`,
`tests/WiseOwl.Cobol.Tests.Unit/Listing/string-parameter-members.json`.
