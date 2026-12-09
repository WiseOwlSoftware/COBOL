## Entry 4582 — 2026-12-09 11:33 PST — PB6902: the program shell's residue as emit-tree nodes (PB6939 prerequisite package 2)

Wave 20262408 group A, on base e6e62ffe48. PB6939's addendum `2026-12-08-prerequisites-filed.md` gives PB6902 package (2):
convert the shell's residue, or move it by shape to the families that own it. Package (1), moving the hatch's door out of the
shell's files, stays with PB6906 and PB6954.

**Re-probe.** At base, `UnconvertedCSharpSites.json` listed seven ProgramShell members. `ProgramClassEmitter.EmitProgramClass`
wrote these as text through door runs: the OBJECT-COMPUTER carriers (`ObjectComputerEmit.EmitMembers`), `NonfatalDispatch`,
the formal carrier fields and presence properties, the GLOBAL presence bridges, and `Activate`'s unbound-AREA adaptation. A
probe program (an OBJECT-COMPUTER reversed collating sequence, a contained program, an OMITTED argument) compiled and ran
correctly before and after the change.

**Mechanisms converted.**
- `CollationEmit.Node` builds the collation constructors as `RuntimeRefs` nodes. Its text form `New` is that node as a hole.
- `ObjectComputerEmit.Members` returns `FieldDecl`s. Both the program class and `OoEmitter` take them.
- `EcEmitter.EcDispatchNode` is the node twin of `EcDispatchExpr`; both read the one `Selector`. `NonfatalDispatch` is a
  `MethodDecl` that names its explicit interface.
- The formal carrier fields are `ManagedPointer<T>.Cell.On(seed)`, over `SeedNodes.DefaultOf`, `CobolVarGroup.Empty` or
  `DataEmitter.UnboundFormalCarrierNode`, the new node twin of `UnboundFormalCarrier`.
- The presence properties use an explicit reference conversion, because rule B2 refuses an implicit one at a receiver.
- The GLOBAL presence bridge walks the `__outer` chain.
- The unbound-AREA adaptation is a `CobolArgAdapt.Unbound` call over `DataEmitter.AreaFormalShape`'s nodes.
- `RuntimeApi.ArgAdaptUnboundArea`, `INonfatalSelectorNonfatalDispatch` and `Access.CharacterClassificationNone` are deleted.
- GR-12.3.6.4-10 and -12 re-site their witness from `ObjectComputerEmit.cs#EmitMembers` to `#Members` (a
  `record_verdicts` retirement batch: rows changed 2, GAP 0 to 0). The first preflight found both this and the dead constant.

**A printer rule the oracle found.** The first `--conversion` run changed the IL of 503 cases. The C# printer wrote
`global::WiseOwl.Cobol.Runtime.INonfatalSelector.NonfatalDispatch`, and C# names an explicit implementation by its specifier
as written. `CSharpExprPrinter.InterfaceSpecifier` now writes the simple name when the module imports the namespace.

**Proof.**
- `compare_oracle.py --conversion --families ProgramShell --base e6e62ffe48`: `=== ARCH-ORACLE: CONVERSION — 1629 of 24451
  cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical ===`.
- Targeted tests: Unit (Lowering.Tree, the drift classes, collation) Passed 828/828; RepoDrift (the ratchet, families,
  RuntimeRefs, CsName, ConvertedFamily) Passed 4/4; Characterization `EmittedCSharpSnapshotTests` Passed 14/14.
- No snapshot was re-recorded.

**Ratchet.** `ObjectComputerEmit.EmitMembers` left `UnconvertedCSharpSites.json`.

**Still text, with owners (kb/Work PB6902 addendum 2026-12-09):**
- the class-body door and the retire and `CloseFiles` runs (PB6906, PB6954);
- the GLOBAL Cell and `ref` bridges (they wait on a by-ref property node);
- the registrar's `AsText` (PB6882 decision 8).

No conformance row moves (`closes_rows: []`, its reason unchanged).

