// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>A real program lowered (kb/Work PB6848): the module the lowering returns while every emitter still writes text is a sound tree, its units are the hatch, its dump
/// and hash are stable, and the C# printed from it is the text the recording replays, with each converted statement it holds printed where it stands.</summary>
public sealed class EmitTreeLoweringTests
{
    private const string Source =
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. TREEPROBE.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
        + "       01 N PIC 9(3) VALUE 7.\n       PROCEDURE DIVISION.\n       MAIN-PARA.\n           ADD 1 TO N.\n           DISPLAY \"N=\" N.\n           STOP RUN.\n";

    internal static EmitModule Lowered(string source = Source, int dialect = 85)
    {
        string path = Path.Combine(Path.GetTempPath(), $"treeprobe_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver { InitialFormat = TestSourceFormat.Inline, DialectLevel = dialect };
            var tree = frontend.Parse(path, diags);
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(dialect);
            var bound = new BinderDriver().Bind(tree!, edition, frontend.Directives);
            Assert.False(edition.HasErrors, string.Join("\n", edition.Diagnostics));
            return Lowerer.Lower(bound, "TREEPROBE");
        }
        finally { FileHarness.TryDelete(path); }
    }

    [Fact]
    public void TheLoweredModule_IsSound_AndEveryUnitIsTheHatch()
    {
        var module = Lowered();
        Assert.Empty(EmitTreeChecker.Check(module));
        EmitTreeChecker.CheckOrThrow(module);
        Assert.Equal("TREEPROBE", module.Declaration.Name);
        Assert.Empty(module.Declaration.Types);
        Assert.Contains(module.Units, u => u.Name == "program TREEPROBE" || u.Name.StartsWith("program ", StringComparison.Ordinal));
        foreach (var unit in module.Units)
        {
            var hatch = Assert.IsType<UnconvertedStatements>(unit.Body);
            Assert.Equal(EmitFamily.Unconverted, hatch.Origin);
            Assert.Matches(@"^WiseOwl\.Cobol\.Lowering/ProgramEmitter\.cs#\w+$", hatch.Site);
        }
    }

    [Fact]
    public void TheTreeHash_IsStable_AndTheDumpIsTheRecordingInOrder()
    {
        string a = EmitTreeDump.Dump(Lowered()), b = EmitTreeDump.Dump(Lowered());
        Assert.Equal(a, b);
        Assert.Equal(EmitTreeDump.Hash(Lowered()), EmitTreeDump.Hash(Lowered()));
        Assert.Contains("- Line \"namespace ", a, StringComparison.Ordinal);
        Assert.Contains("DISPLAY", a.ToUpperInvariant(), StringComparison.Ordinal);
    }

    [Fact]
    public void ThePrintedText_IsTheReplayOfTheRecording()
    {
        // The printer replays the recording and adds and drops nothing: the lines it prints are the lines the dump lists, in order, minus the directives it adds; a converted
        // statement the recording holds (a DISPLAY, kb/Work PB6892; a STOP RUN, kb/Work PB6893) prints where it stands as the lines the printer prints for it alone.
        var module = Lowered();
        string printed = CSharpPrinter.Print(module);
        var recording = module.Units.SelectMany(u => ((UnconvertedStatements)u.Body).Recording.Select(o => (o, u.SelfType))).ToList();
        Assert.Contains(recording, r => r.o.Kind == RecordedKind.Statement);
        var expected = recording.Where(r => r.o.Kind is RecordedKind.Line or RecordedKind.Statement).SelectMany(r => Expected(r.o, r.SelfType, module)).ToList();
        var printedLines = Lines(printed).ToList();
        Assert.Equal(expected.Count, printedLines.Count);
        for (int i = 0; i < expected.Count; i++)
            Assert.Matches(expected[i], printedLines[i]);

        // a line that holds a node (a field's initializer, kb/Work PB6882) prints the node where its marker stood: the line's literal parts are the printed line's, the node's text is the gap
        static IEnumerable<string> Expected(RecordedOperation o, string? selfType, EmitModule module) =>
            o.Kind == RecordedKind.Line
                ? o.Text!.Trim() is { Length: > 0 } line ? ["^" + string.Concat(EmitHole.Split(line).Select(part => Regex.Escape(part.Literal) + (part.Hole is null ? "" : ".+"))) + "$"] : []
                : Lines(Alone(o, selfType, module)).Select(l => "^" + Regex.Escape(l) + "$");
        static string Alone(RecordedOperation statement, string? selfType, EmitModule module) =>
            CSharpPrinter.Print(new EmitModule([new EmitUnit("u", new UnconvertedStatements([statement], "test") { Origin = EmitFamily.Unconverted }, selfType)], module.Declaration));
        static IEnumerable<string> Lines(string text) => text.Split('\n').Select(l => l.Trim()).Where(l => l.Length > 0 && !l.StartsWith("#line", StringComparison.Ordinal));
    }

    [Fact]
    public void TheTreeFile_CarriesTheCheckersVerdictThenTheDump()
    {
        string file = RoslynBackend.TreeFile(Lowered(), documentRoot: null);
        Assert.StartsWith("# tree check: clean\nEmitModule\n", file, StringComparison.Ordinal);
        var hand = new EmitModule([new EmitUnit("u", new UnconvertedStatements([], "s"))], new ModuleDecl("M", [], []));
        string defective = RoslynBackend.TreeFile(hand, documentRoot: null);
        Assert.StartsWith("# tree check: 2 finding(s)\n", defective, StringComparison.Ordinal);
        Assert.Contains("#   [None] module M: a ModuleDecl was built outside every EmitBuilder.Family scope\n", defective, StringComparison.Ordinal);
    }

    /// <summary>A tree whose node types cannot be computed (an element of a non-array, a dereference of a non-by-ref, under an operator) and whose constant the dump has
    /// no spelling for: <c>--emit-tree</c> writes the findings and says the dump refused, and throws nothing (finding R1-3).</summary>
    [Fact]
    public void TheTreeFile_OfATreeWhoseTypesCannotBeComputed_WritesItsFindings()
    {
        var module = EmitTreeSamples.Wrap(b => b.Block(
            b.Do(b.Binary(BinaryOp.Add, b.Load(b.ElementAt(b.Constant(EmitTreeSamples.Int, 1), b.Constant(EmitTreeSamples.Int, 0))), b.Constant(EmitTreeSamples.Int, 1))),
            b.Do(b.Constant(EmitTreeSamples.Self, new System.Text.StringBuilder("new Rec { A = 1 }")))));
        string file = RoslynBackend.TreeFile(module, documentRoot: null);
        Assert.StartsWith("# tree check: 3 finding(s)\n", file, StringComparison.Ordinal);     // the element, the operator over its unknown type, the constant
        Assert.Contains("an element of a value that is no array", file, StringComparison.Ordinal);
        Assert.Contains("a constant of type this:Prog holds a StringBuilder", file, StringComparison.Ordinal);
        Assert.Contains("# the dump cannot print this tree: the dump has no canonical text for a StringBuilder\n", file, StringComparison.Ordinal);
    }
}
