# PB6902 addendum (wave 20262408 group A, 2026-12-09): the shell's residue as nodes

PB6939's prerequisite package (2) (`kb/Work/PB6939/2026-12-08-prerequisites-filed.md`): convert the shell's residue, or move
it by shape to the families that own it. Measured on base e6e62ffe48.

**Now nodes:**
- The OBJECT-COMPUTER carriers: `ObjectComputerEmit.Members(EmitBuilder, ...)` returns `__COLLATE`, `__CLASSIFY`,
  `__COLLATE_NAT` and the range-collation carriers as `FieldDecl`s, over `CollationEmit.Node` (the collation constructors as
  `RuntimeRefs` constructor nodes; its text form `New` is now that node as a hole, for the SORT and indexed-file emitters).
  `OoEmitter` writes the same members with `CodeWriter.Member`. `ObjectComputerEmit.EmitMembers` left the ratchet's site list.
- `INonfatalSelector.NonfatalDispatch`: a `MethodDecl` with its explicit interface over `EcEmitter.EcDispatchNode`, the node
  twin of `EcDispatchExpr`. Both read the one selector choice (`EcEmitter.Selector`). `EcRaiseSelectionDriftTests` counts both forms.
- Each formal's carrier field (`ManagedPointer<T>.Cell.On(seed)`, its seed `SeedNodes.DefaultOf`, `CobolVarGroup.Empty` or
  `DataEmitter.UnboundFormalCarrierNode`), each omitted-argument presence property (an explicit reference conversion to
  `ManagedPointer`, because rule B2 refuses an implicit conversion at a receiver), a GLOBAL formal's presence bridge (over the
  `__outer` chain), and `Activate`'s adaptation of an unbound AREA formal (`CobolArgAdapt.Unbound` over
  `DataEmitter.AreaFormalShape`'s nodes; `RuntimeApi.ArgAdaptUnboundArea` and the unused `INonfatalSelectorNonfatalDispatch`
  are deleted, and so is `RuntimeApi.Access.CharacterClassificationNone`, whose one reader became
  `RuntimeRefs.CharacterClassification.None`).
- The witnesses of GR-12.3.6.4-10 and GR-12.3.6.4-12 move from `ObjectComputerEmit.cs#EmitMembers` to `#Members` (a
  `record_verdicts` batch, a retirement with its reason: rows changed 2, GAP 0 to 0).
- The C# printer writes an explicit-interface specifier as the interface's simple name when the module imports its
  namespace (`CSharpExprPrinter.InterfaceSpecifier`). C# names the implementing method by the specifier as written, so
  `global::` changed the IL of 503 cases in the first `--conversion` run. It also spells a `ushort` constant.

**Proof:** `compare_oracle.py --conversion --families ProgramShell --base e6e62ffe48`: `=== ARCH-ORACLE: CONVERSION — 1629 of
24451 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical ===`. The
emitted-C# snapshots did not change (`EmittedCSharpSnapshotTests` 14/14 with no re-record).

**Still text in `ProgramClassEmitter.EmitProgramClass`, and its owner:**
- The class-body door and the retire and `CloseFiles` statement runs: package (1), PB6906 plus PB6954.
- The GLOBAL Cell and `ref` bridges: they need a by-ref property node, and their targets' member kinds are declared by
  `DataEmitter`/`OoEmitter` text (this row, after those producers).
- The registrar's `AsText` (`MovedRecordBuilder.MovedRecord`): PB6882 decision 8, PB6886/PB6894.

**Measure** (plan r2 section 4.2), `git diff -w` of `src` against e6e62ffe48: converted 260 (`ProgramClassEmitter` 101,
`CollationEmit` 55, `ObjectComputerEmit` 33, `DataEmitter` 24, `EcEmitter` 18, `ActivatedFormalEmitter` 10, `OoEmitter` 2,
`CsNames` 4, `RuntimeApi` 8 deleted); printer 22 (`CSharpExprPrinter` 12, `CSharpPrinter` 6, `CSharpDeclPrinter` 4); fix-lane: none.

**Blocked (wave 20262408, 2026-12-09, at 83fa220917):** the branch is not READY. `gate.py --audits-only` is RED on
CODE READ LANDING alone: the 1985 code reads 1985-GR-VI.4.4.4-4 to -7 name `ObjectComputerEmit.cs#EmitMembers`, which
this branch rewrote as `#Members`. An implementer cannot dispatch the reader and refuter that a changed member needs. The
re-read input is built at `E:\COBOL-coord\scratch\w20262408a\reread\in\1985-pb6902.json`. To unblock it, a finisher runs
the reader and refuter on that input, then `code_reads.py import --edition 1985 --reads <out> --pin <head> --replace`,
commits, and re-runs `gate.py --audits-only`. Preflight is GREEN (690 classes). The conversion oracle shows the Roslyn IL
and diagnostics unchanged over 24451 cases.
