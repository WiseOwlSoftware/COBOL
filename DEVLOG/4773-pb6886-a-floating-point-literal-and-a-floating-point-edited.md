## Entry 4773 — 2026-12-14 18:50 PST — PB6886: a floating-point literal and a floating-point edited sender of a MOVE as emit-tree nodes

Wave 20262487 B took the decimal-lane shapes of kb/Work PB6886, the numeric MOVE shapes the fixed-point conversion (PB6872) left on `ElementaryMoveConverter.ConvertSource`'s text.

**Re-probe.** On main b0f215360d, a floating-point literal (`MOVE 1.5E2 TO B`, `MOVE -2.5E-1 TO E`, `MOVE 3.5E0 TO F1`) and a floating-point edited sender
(`MOVE FE TO A`, `TO E`, `TO F2`, `TO F1`, FE `PIC +9.99E+99`) were text: `CobolNum.Store(CobolDec.FromParsed(15L, 1, …), _P_9, CobolRounding.Truncation)`,
`CobolEdit.Format((CobolEdit.DeEditFloat(FE, "+9.99E+99")).ToUnscaled(2, …), 2, "ZZZ9.99-")`, `(float)(CobolFloat.StoreChecked(…, true))`. The image-stored floating-point
sender the note also lists turned out to arise only in a REDEFINES window or view (`StorageFormPass.IsImagePromotable` keeps every other float native), which is
kb/Work PB6878's place work, so it stays text.

**Fix.** `NumericMove.DecimalSent` builds the sender's exact standard decimal value: `CobolDec.FromParsed(significand, exponent, mode)` for the literal (§2023:8.3.3.3.3 GR5)
and `CobolEdit.DeEditFloat` for the edited item, with its configuration as typed constants (§2023:14.9.25.4 GR6d.1). The decimal engine's mode is now one typed rule,
`NumericRenderer.IntermediateRoundingOf`, which the text's `IntermediateMode` spells and the node states. Each receiver class takes it on its own decimal overload:
`DecimalStored` (`CobolNum.Store`, narrowed through the `Narrowed` it now shares with `Stored`), `DecimalLanded` (`CobolDec.ToUnscaled` at the edited receiver's scale,
§2023:14.6.8.2 GR4) and `DecimalStoredAsFloat` (`CobolFloat.StoreChecked`, §2023:14.9.25.4 GR6d.4.a). `FloatingPointLiteral` is the one decimal-lane literal test and
`IntegerConstant` the one `long`/`Int128.Parse` constant that `Literal` and `DecimalSent` share.

**Proof.** `compare_oracle.py --conversion --families Move --base b0f215360d`: 19 of 25014 cases moved their tree or C# text and nothing else; the Roslyn IL and
diagnostics are identical. The probes' run output is byte-identical before and after. `NumericMoveTests` holds the seven decimal shapes (a new test) and the class
test's literal (32 nodes); the targeted unit set (NumericMoveTests, the Move, SetNodes and emit-tree tests, the RuntimeRefs, EmitFamilies, unconverted-C# ratchet,
image-decode, float-lift and extract drift tests) printed `Passed!  - Failed: 0, Passed: 112`.

**Rows.** None: a behaviour-neutral conversion (the note's `closes_rows_reason`). PB6886 stays open for PICTURE EDITING senders and receivers, a floating-point edited
receiver, the window-held floating-point item (PB6878) and every computed sender.

