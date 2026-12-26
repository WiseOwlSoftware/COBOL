// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The range of a segment-number, which the SEGMENT-LIMIT clause (<see cref="EnvironmentConstructGate"/>) and a section
/// header (<see cref="ProcedureConstructGate"/>) both write.</summary>
internal static class SegmentNumberScreen
{
    /// <summary>The longest spelling of a segment-number: one or two digits (§1985:III.2).</summary>
    private const int MaxSegmentNumberDigits = 2;

    /// <summary>⛔ THE SEGMENTATION MODULE'S RANGES: §1985:XVI.2.3.3 SR1 (SEGMENT-LIMIT, 1 through 49),
    /// §1985:XVI.3.2.3 SR1 (a section's segment-number, 0 through 99) and SR3 (a declarative section's, less than 50).
    /// Asked only where the construct row is available (COBOL-85), and for a section's number where --permissive keeps its
    /// meaning (<see cref="Segmentation.MeaningKept"/>): from 2002 the clause and the number are removed (COBOL0902), which
    /// is the whole answer there. The number is an <c>integerLiteral</c>, so it is unsigned and
    /// integral by the grammar; zero is §2023:5.5 SR1's question for SEGMENT-LIMIT (<c>IntegerOperandRules.Slots</c>),
    /// so only the upper bound can be broken there.</summary>
    public static void Check(EditionInfo edition, IDiagnosticSink sink, CobolParserCore.IntegerLiteralContext? number, int min, int max,
        string construct, string where, string rule)
    {
        if (number is null) return;
        // A section's number is also screened where --permissive keeps its COBOL-85 meaning (Segmentation.MeaningKept):
        // the emitter's per-pc table holds the number itself, so a number the module has no meaning for must be refused.
        bool asked = construct == Constructs.SegmentNumbersRemoved2002
            ? Segmentation.MeaningKept(edition) : ConstructRegistry.IsAvailable(edition, construct);
        if (!asked) return;
        string text = number.Digits();
        // THE SPELLING IS PART OF THE RULE: §1985:III.2 "A segment-number may be expressed either as a one or
        // two digit number", so 010, 001 and 000000000000000010 are no segment-number though their VALUE is in range; the
        // level-number's form rule (LevelNumberPass.OnLevelNumber, COBOL1746) is the model. One place for the SEGMENT-LIMIT
        // clause and both section-header forms.
        if (text.Length > MaxSegmentNumberDigits)
        {
            using var _form = sink.At(number);
            sink.Report(new EditionDiagnostic(DiagnosticCatalog.SegmentNumberOutOfRange.Code, DiagnosticSeverity.Error,
                DiagnosticCatalog.SegmentNumberOutOfRange.Id,
                $"{where}: the segment-number {text} is not a one or two digit number — §1985:III.2: \"A segment-number may be "
                + "expressed either as a one or two digit number\"", where,
                DiagnosticCatalog.SegmentNumberOutOfRange.IsoSection));
            return;
        }
        int value = Segmentation.ValueOf(number);
        if (value <= max && (value >= min || value == 0)) return;   // a zero below min is the SEGMENT-LIMIT slot's COBOL2386
        using var _ = sink.At(number);
        sink.Report(new EditionDiagnostic(DiagnosticCatalog.SegmentNumberOutOfRange.Code, DiagnosticSeverity.Error,
            DiagnosticCatalog.SegmentNumberOutOfRange.Id,
            $"{where}: the segment-number {text} is not in the range {min} through {max} — {rule}", where,
            DiagnosticCatalog.SegmentNumberOutOfRange.IsoSection));
    }
}
