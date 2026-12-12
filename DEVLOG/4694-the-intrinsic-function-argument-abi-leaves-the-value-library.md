## Entry 4694 — 2026-12-11 21:20 PST — The intrinsic-function argument ABI leaves the value library (PB6245)

The value library named the intrinsics layer: `FunctionValueField` (in `Values/Numeric/`) called `CobolIntrinsics.RequireArguments` and
`CobolIntrinsics.MedianReal`, and `CobolTable` held the `table(ALL)` argument-list ABI the intrinsic renderers emit (`AllArgs`, `ArgConcat`,
`With`, `RequireOccurrences`). The ISO 15.3 AR14 empty-argument-list rule was raised by two hand-written copies, `CobolTable.RequireOccurrences`
and `CobolIntrinsics.RequireArguments`, each composing the detail text and the EditionRule citation (the 1985 A.2.2 p5 arm) itself.

What changed (behavior-neutral; the emitted text differs only in the type name):
- `FunctionValueField.cs` moved verbatim to `Intrinsics/` (namespace unchanged, so no caller changes).
- New `Intrinsics/IntrinsicArguments.cs` holds `AllArgs`, `ArgConcat`, `With`, `RequireOccurrences` and `RequireArguments`. `AllArgs`, `ArgConcat`
  and `With` keep their text; `AllArgs` reaches the shared walk `CobolTable.EnumerateOccurrences` (now `internal`) through `using static`. `AllImage`
  (the debugging image of a whole table, no argument list) stays in `CobolTable` with the walk.
- ONE raise: `IntrinsicArguments.EmptyArgumentList(subject)` composes the AR14 text and the edition arm and returns the exception; `RequireOccurrences`
  (the table(ALL) lane, called by emitted code) and `RequireArguments` (every variadic body) differ only in the subject phrase they pass. The two
  copies of the sentence are one; the wording of the table(ALL) subject now reads "...the evaluation of an ALL subscript shall result in at least one
  argument", matching the variadic form. `CobolIntrinsics.RequireArguments` is deleted and its 38 call sites name `IntrinsicArguments.RequireArguments`.
- `RuntimeApi` names the moved members by `nameof(IntrinsicArguments...)`, so the emitted C# follows from one file. `runtime-member-names.txt`,
  `PublicAPI.Shipped.txt`/`Unshipped.txt` (one re-baseline) and the drift tests that quote the members move with them; `ValuesLayerRaiseDriftTests`
  lowers `Tables\CobolTable` from 4 to 2 ambient uses, the two that left with `RequireOccurrences`.
- Inventory witnesses: `record_verdicts` batches re-sited `AllArgs` (`CobolTable.cs#AllArgs` to `IntrinsicArguments.cs#AllArgs`) on seven 2023 rows
  and one 2002 row, and `FunctionValueField.cs#OfDigits` on one 1985 row.
- The four 1985 code reads that named `CobolTable.cs#AllArgs` (1989-RV-A.2.25.4-1, -2, 1989-RV-A.2.45.4-1, -3) cannot be re-sited: the stored read saw
  `AllArgs` before it carried `[GeneratedCodeCallable]` (PB6850), so the member text at the read's pin is not the text now. They are re-read by a reader
  and a refuter on this branch and imported with `import --replace`.
  Reader (cobol-adjudicator) and refuter (cobol-refuter) re-read the four rules on the moved code at `--std 85`: all CONFORMS; the refuter first
  held 1989-RV-A.2.45.4-3 DOUBTFUL (a zero-occurrence ALL beside a one-occurrence table terminates where RV3 might define zero), then upheld it on
  Amendment 2's A.2.2 sentence and its undefined-language-element item (36), which makes each ALL subscript that yields no argument undefined, so
  termination conforms. `code_reads.py import --replace` recorded 4 confirmed.

Neutrality proof: `python scripts/arch/compare_oracle.py --presentation` against 350130d9b213 reported 72 of 24698 cases different, every one a case
that emits one of the four moved members. Rewriting `CobolTable.{AllArgs,ArgConcat,With,RequireOccurrences}` to `IntrinsicArguments.` in the baseline's
emitted C# of those 72 cases gives the new capture's text byte for byte (72 of 72), and no case's diagnostic column differs. The IL and tree
hashes differ in the same 72 only because the emitted call names the moved type: the renamed runtime helper is the one expected class (compare_oracle's header).

`VariadicIntrinsicSpanDriftTests` scans `Intrinsics/`, so the moved file brought its `params FunctionValueField[]` entries (`Max`, `Min`, `Median`,
`MedianStandard`) under PB2636's rule; they now take `params ReadOnlySpan<FunctionValueField>` (callers are emitted C# text, the CIL writers name
none of them), the four catalogue lines of `runtime-member-names.txt` state the span signature and `PublicAPI.Unshipped.txt` follows. Removing
`CobolTable.AllArgs/ArgConcat/With/RequireOccurrences` from the public surface is an incompatible change, so the runtime major bumps 44 to 45
(`abi_pin.py bump --runtime-major`, the measuring test wrote the hash).

Review answers: `ValuesNamesNoIntrinsicsTypeDriftTests` derives the top-level type list from `Intrinsics/` and scans every Values/ code line for it
(with a planted-reference test proving it bites), so "Values/ names no type of Intrinsics/" is enforced; the `RequireArguments` remarks restate the
current behavior without history.

