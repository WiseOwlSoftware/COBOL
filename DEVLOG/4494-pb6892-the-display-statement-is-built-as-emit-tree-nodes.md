## Entry 4494 — 2026-12-07 15:06 PST — PB6892: the DISPLAY statement is built as emit-tree nodes

The DISPLAY half of plan P1b (kb/Work PB6838). `Verbs/DisplayNodes.cs` builds a DISPLAY whose every operand is a literal, an ALL
literal, a figurative constant or an elementary item held in its own carrier as one node: `Console.Write`/`WriteLine`, or
`Console.Error`'s under SYSERR, of the operands' characters concatenated, each in DISPLAY's GR1 device form (`CobolNum.DisplayDecimal`
or `FormatDisplay`, `CobolBool.Sending`, `CobolFloat.Display`). The statement is built whole or not at all; a DISPLAY with a function,
group, window, register, expression or current-record operand keeps its text, and kb/Work PB6895 owns each of those shapes with its
reason (`FunctionDeviceText` reads every value from `NumericRenderer`'s text lanes, which convert with the arithmetic families). The
Console and TextWriter members join `Tree/base-library.members.txt`; `RuntimeRefsDriftTests` now resolves a base-library type by the
assembly its line names, and `EmitTreeLoweringTests.ThePrintedText_IsTheReplayOfTheRecording` reads a converted statement as its
printed line. `DisplayNodesTests` holds the shape. Review round 1: the folded-literal arm of `FunctionDeviceText` (the ALGEBRAIC
family, `FUNCTION HIGHEST-ALGEBRAIC (S)`) converts too, as `CobolNum.DeviceFunctionText` of `NumericMove.Literal`'s value; the
`--numeric-display` form is read once by `EmitDisplay` and handed to both paths (`NumericDisplayFormDriftTests`); the SYSERR citation
is §2023:14.9.11.3 SR2.

Proof: `python scripts/arch/compare_oracle.py --conversion --families Display` printed `=== ARCH-ORACLE: CONVERSION — 7607 of 24324
cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 70b5f0184e5e, new
c86316a69c05) ===`, exit 0 (7,607 CONVERTED, no IL or diagnostics change).

Re-recorded after the oracle showed the Roslyn IL identical (DESIGN-test-build-ci section 3.3), each moved only by the explicit
`(Int128)(…)` widening B2 writes into `CobolNum.DisplayDecimal`'s argument (and one subscript's `(Occurrence)` cast):
`tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/` `char_arithmetic.85`, `char_initialize.85`, `char_intrinsics.85`,
`char_move_basic.85`, `char_occurs.85`, `char_perform.85`, `char_redefines.85`, `char_string_ops.85` and `char_typedef.2002`
(`.g.cs.txt`), with `WISEOWL_COBOL_UPDATE_SNAPSHOTS=1` on `EmittedCSharpSnapshotTests` alone.

