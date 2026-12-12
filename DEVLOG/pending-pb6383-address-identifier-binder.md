## PB6383: one binder owns the three address-identifier formats, one screen owns the pointer-store restriction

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
