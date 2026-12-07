// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp;

/// <summary>
/// ⛔ THE C# PRINTER (kb/Work PB6838, PB6839, PB6863; DESIGN-backend-abstraction.md §3.2): prints the lowering's <see cref="EmitModule"/> as the
/// program's C# source, the text Roslyn compiles and the <c>.g.cs</c> a person reads. While the emitters still write text through the
/// <see cref="CodeWriter"/>, a unit is <see cref="UnconvertedStatements"/>, and printing it is the REPLAY of the recorded calls into
/// the line-directive writer (<see cref="CSharpDirectiveWriter"/>), which writes the lines, the <c>#line</c> directives and the sequence points the
/// listing and the PDB read (DESIGN-listing.md section 6.9). A converted family's nodes stand in the recording (<see cref="RecordedKind.Statement"/>, and the holes of a line,
/// <see cref="EmitHole"/>) and print through <see cref="CSharpStmtPrinter"/> and <see cref="CSharpExprPrinter"/>. The replay adds and drops nothing of its own: the text equals the
/// text the emitters' calls built when they wrote the writer directly (the PB2116 oracle holds it byte-identical).
/// </summary>
internal static class CSharpPrinter
{
    /// <summary>The C# source of <paramref name="module"/>.</summary>
    public static string Print(EmitModule module)
    {
        var writer = new CSharpDirectiveWriter();
        foreach (var unit in module.Units)
            Replay(unit.Body is UnconvertedStatements recorded ? recorded.Recording
                : throw new NotSupportedException($"unit '{unit.Name}' holds a {unit.Body.GetType().Name}: the C# printer prints a unit's body as a recording until the program shell converts (kb/Work PB6838 P2)"),
                writer, new CSharpExprPrinter(unit.SelfType));
        return writer.ToString();
    }

    /// <summary>Replay <paramref name="recording"/> into <paramref name="writer"/>.</summary>
    internal static void Replay(ImmutableArray<RecordedOperation> recording, CSharpDirectiveWriter writer, CSharpExprPrinter expressions)
    {
        // Every RecordedKind is named: CodeWriterTests.EveryRecordedKind_HasAReplayArm pins the enum, so a new kind is a red test, not a skipped call.
        foreach (var operation in recording)
            switch (operation.Kind)
            {
                case RecordedKind.Indent: writer.Indent(); break;
                case RecordedKind.Outdent: writer.Outdent(); break;
                case RecordedKind.Line: writer.Line(HolePrinter.Splice(operation, expressions)); break;
                case RecordedKind.HideUnmappedLines: writer.HideUnmappedLines(operation.Text); break;
                case RecordedKind.BeginStatement: writer.BeginStatement(operation.Span!); break;
                case RecordedKind.EndStatement: writer.EndStatement(); break;
                case RecordedKind.Statement: CSharpStmtPrinter.Print(operation.Node!, writer, expressions); break;
            }
    }
}
