// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp;

/// <summary>
/// ⛔ THE C# PRINTER (kb/Work PB6838, PB6839; DESIGN-backend-abstraction.md §3.2): prints the lowering's <see cref="EmitModule"/> as the
/// program's C# source, the text Roslyn compiles and the <c>.g.cs</c> a person reads. While the emitters still write text through the
/// <see cref="CodeWriter"/>, every unit is <see cref="UnconvertedStatements"/>, and printing it is the REPLAY of the recorded calls into
/// the line-directive writer (<see cref="CSharpDirectiveWriter"/>), which writes the lines, the <c>#line</c> directives and the sequence points the
/// listing and the PDB read (DESIGN-listing.md section 6.9). The replay adds and drops nothing of its own: the text equals the text the
/// emitters' calls built when they wrote the writer directly (the PB2116 oracle holds it byte-identical).
/// </summary>
internal static class CSharpPrinter
{
    /// <summary>The C# source of <paramref name="module"/>.</summary>
    public static string Print(EmitModule module)
    {
        var writer = new CSharpDirectiveWriter();
        foreach (var unit in module.Units)
            Replay(unit.Body is UnconvertedStatements recorded ? recorded
                : throw new NotSupportedException($"unit '{unit.Name}' holds a {unit.Body.GetType().Name}: the C# printer prints no converted node until its family package adds the arm (kb/Work PB6838)"), writer);
        return writer.ToString();
    }

    private static void Replay(UnconvertedStatements statements, CSharpDirectiveWriter writer)
    {
        // Every RecordedKind is named: CodeWriterTests.EveryRecordedKind_HasAReplayArm pins the enum, so a new kind is a red test, not a skipped call.
        foreach (var operation in statements.Recording)
            switch (operation.Kind)
            {
                case RecordedKind.Indent: writer.Indent(); break;
                case RecordedKind.Outdent: writer.Outdent(); break;
                case RecordedKind.Line: writer.Line(operation.Text!); break;
                case RecordedKind.HideUnmappedLines: writer.HideUnmappedLines(operation.Text); break;
                case RecordedKind.BeginStatement: writer.BeginStatement(operation.Span!); break;
                case RecordedKind.EndStatement: writer.EndStatement(); break;
            }
    }
}
