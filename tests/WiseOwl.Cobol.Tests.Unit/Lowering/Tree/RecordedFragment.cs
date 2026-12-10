// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>A fragment of the lowering a test writes and prints alone: the module's writer (<c>new CodeWriter(textInUnitsOnly: true)</c>) with one run of the module's
/// top-level text open, which <see cref="Module"/> closes into the one unit of a module that declares nothing, as the module's builder places a unit (kb/Work PB6980).</summary>
internal sealed class RecordedFragment
{
    private readonly CodeWriter.UnitRun _run;
    private UnconvertedStatements? _text;

    public RecordedFragment()
    {
        Writer = new CodeWriter(textInUnitsOnly: true);
        _run = Writer.OpenUnit();
    }

    /// <summary>The writer the test writes the fragment through.</summary>
    public CodeWriter Writer { get; }

    /// <summary>The fragment's text: its unit run, closed on the first call.</summary>
    public UnconvertedStatements Text => _text ??= _run.Close();

    /// <summary>The fragment as a module of one unit named <paramref name="unit"/>, which stands in <paramref name="selfType"/>.</summary>
    public EmitModule Module(string unit = "module", string? selfType = null, string module = "test") =>
        new([new EmitUnit(unit, Text, selfType)], new ModuleDecl(module, [], []) { Origin = EmitFamily.Unconverted });

    /// <summary>The fragment's C#, as the C# printer prints its module.</summary>
    public string Print() => CSharpPrinter.Print(Module());
}
