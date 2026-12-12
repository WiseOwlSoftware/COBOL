// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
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
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, DialectLevel = dialect });
            var parsed = frontend.Parse(path, diags);
            var tree = parsed.Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(dialect);
            var bound = new BinderDriver().Bind(tree!, edition, parsed.Directives);
            Assert.False(edition.HasErrors, string.Join("\n", edition.Diagnostics));
            return Lowerer.Lower(bound, "TREEPROBE");
        }
        finally { FileHarness.TryDelete(path); }
    }

    [Fact]
    public void TheLoweredModule_IsSound_EveryUnitIsTheHatch_AndTheProgramClassIsDeclared()
    {
        var module = Lowered();
        Assert.Empty(EmitTreeChecker.Check(module));
        EmitTreeChecker.CheckOrThrow(module);
        Assert.Equal("TREEPROBE", module.Declaration.Name);
        foreach (var unit in module.Units)
        {
            // a unit that recorded nothing is the empty block (the module header is the declaration's Namespace and Imports, no unit's text)
            if (unit.Body is Block empty)
            {
                Assert.Empty(empty.Statements);
                continue;
            }
            var hatch = Assert.IsType<UnconvertedStatements>(unit.Body);
            Assert.Equal(EmitFamily.Unconverted, hatch.Origin);
            Assert.Matches(@"^WiseOwl\.Cobol\.Lowering/ProgramEmitter\.cs#\w+$", hatch.Site);
        }
        Assert.Equal("Cobol.TREEPROBE", module.Declaration.Namespace);
        Assert.Contains(module.Declaration.Imports, i => i.Namespace == CsNames.RuntimeNamespace);
        // the program class is a declaration (kb/Work PB6902): its unit prints it, its shell fields are nodes and its other members a door recorded by the class emitter
        var program = Assert.Single(module.Units, u => u.Name.StartsWith("program ", StringComparison.Ordinal));
        var type = Assert.Single(module.Declaration.Types, t => t.Name == Assert.Single(program.Types));
        Assert.Equal(EmitFamily.ProgramShell, type.Origin);
        Assert.Contains(type.Fields, f => f.Name == "__asCalled");
        Assert.Contains(type.Methods, m => m.Name == "Activate" && m.ExplicitInterface is not null);
        Assert.All(type.Members.OfType<UnconvertedMembers>(), door => Assert.Equal("WiseOwl.Cobol.Lowering/ProgramClassEmitter.cs#EmitProgramClass", door.Site));
        // the module trailer declares the registrar and the entry (kb/Work PB6902): nodes with no door, the main program's run inside a try that catches StopRun
        var trailer = Assert.Single(module.Units, u => u.Name == "module trailer");
        Assert.Equal(["__CobolModule", "Program"], trailer.Types.ToArray());
        var registrar = Assert.Single(module.Declaration.Types, t => t.Name == "__CobolModule");
        Assert.False(registrar.HasUnconvertedMembers);
        Assert.Equal(["EnsureRegistered", "Register"], registrar.Methods.Select(m => m.Name));
        Assert.IsType<MethodGroup>(Assert.IsType<Call>(Assert.IsType<ExprStmt>(Assert.Single(registrar.Methods[0].Body.Statements)).Expr).Args[^1]);
        var register = Assert.IsType<Call>(Assert.IsType<ExprStmt>(Assert.Single(registrar.Methods[1].Body.Statements)).Expr);
        Assert.True(Assert.IsType<Lambda>(register.Args[6]).IsStatic);
        var main = Assert.Single(Assert.Single(module.Declaration.Types, t => t.Name == "Program").Methods);
        Assert.IsType<Try>(main.Body.Statements[^1]);
    }

    [Fact]
    public void TheTreeHash_IsStable_AndTheDumpIsTheRecordingInOrder()
    {
        string a = EmitTreeDump.Dump(Lowered()), b = EmitTreeDump.Dump(Lowered());
        Assert.Equal(a, b);
        Assert.Equal(EmitTreeDump.Hash(Lowered()), EmitTreeDump.Hash(Lowered()));
        Assert.Contains("Namespace = \"Cobol.TREEPROBE\"", a, StringComparison.Ordinal);
        Assert.Contains("DISPLAY", a.ToUpperInvariant(), StringComparison.Ordinal);
    }

    [Fact]
    public void ThePrintedText_IsTheReplayOfTheRecording()
    {
        // The printer replays the recording and adds and drops nothing: the lines it prints are the lines the dump lists, in order, minus the directives it adds; a converted
        // statement the recording holds (a DISPLAY, kb/Work PB6892; a STOP RUN, kb/Work PB6893) prints where it stands as the lines the printer prints for it alone.
        var module = Lowered();
        string printed = CSharpPrinter.Print(module);
        var recording = EmitTreeSamples.RecordedInOrder(module).ToList();
        Assert.Contains(recording, r => r.Op.Kind == RecordedKind.Statement);
        var types = module.Declaration.Types.ToDictionary(t => t.Name, StringComparer.Ordinal);
        // the header the printer writes from the declaration's Namespace and Imports, then each unit's statements and the types it prints
        var header = Lines(CSharpPrinter.Print(new EmitModule([], module.Declaration with { Types = [] }))).Select(l => "^" + Regex.Escape(l) + "$");
        var expected = header.Concat(module.Units.SelectMany(u => (u.Body is UnconvertedStatements run ? Recorded(run.Recording, u.SelfType, module) : Body((Block)u.Body, u.SelfType ?? "", module))
                .Concat(u.Types.IsDefaultOrEmpty ? [] : u.Types.SelectMany(name => Declared(types[name], name, module)))))
            .ToList();
        var printedLines = Lines(printed).ToList();
        for (int i = 0; i < Math.Min(expected.Count, printedLines.Count); i++)
            Assert.Matches(expected[i], printedLines[i]);
        Assert.Equal(expected.Count, printedLines.Count);

        // a line that holds a node (a field's initializer, kb/Work PB6882) prints the node where its marker stood: the line's literal parts are the printed line's, the node's text is the gap
        static IEnumerable<string> Expected(RecordedOperation o, string? selfType, EmitModule module) =>
            o.Kind == RecordedKind.Line
                ? o.Text!.Trim() is { Length: > 0 } line ? ["^" + string.Concat(EmitHole.Split(line).Select(part => Regex.Escape(part.Literal) + (part.Hole is null ? "" : ".+"))) + "$"] : []
                : Lines(Alone(o, selfType, module)).Select(l => "^" + Regex.Escape(l) + "$");
        static string Alone(RecordedOperation statement, string? selfType, EmitModule module) =>
            CSharpPrinter.Print(new EmitModule([new EmitUnit("u", new UnconvertedStatements([statement], "test") { Origin = EmitFamily.Unconverted }, selfType)], module.Declaration with { Namespace = null }));   // the statement alone: no header
        static IEnumerable<string> Recorded(IEnumerable<RecordedOperation> recording, string? selfType, EmitModule module) =>
            recording.Where(o => o.Kind is RecordedKind.Line or RecordedKind.Statement).SelectMany(o => Expected(o, selfType, module));
        // a body's statements print as each prints alone (a try is several lines, a run of text its replay)
        static IEnumerable<string> Body(Block body, string selfType, EmitModule module) =>
            body.Statements.SelectMany(st => Lines(Alone(new RecordedOperation(RecordedKind.Statement, Node: st), selfType, module)).Select(l => "^" + Regex.Escape(l) + "$"));
        // a declared type (kb/Work PB6902) prints its header, its braces and its node members around the doors it replays
        static IEnumerable<string> Declared(TypeDecl type, string selfType, EmitModule module) =>
            type.Attributes.Select(_ => "^\\[.+\\]$")   // the host entry class's repository attributes (kb/Work PB6912)
                .Concat([$"^(internal|public) (sealed|static) class {Regex.Escape(type.Name)}( : ICobolProgram)?$", "^\\{$"])
                .Concat(type.Members.SelectMany(m => m.Comments.Where(c => c.Placement != CommentPlacement.EndOfLine).Select(c => "^// " + Regex.Escape(c.Text) + "$").Concat(m switch
                {
                    // a field may carry its initializer and its end-of-line comment (the record's data fields and profiles)
                    FieldDecl f => [$"^(private|internal) (static )?(readonly )?\\S+ {Regex.Escape(f.Name)}( = .+)?;(   // .*)?$"],
                    ConstDecl c => [$"^private const \\S+ {Regex.Escape(c.Name)} = .+;$"],   // the dispatcher's __N (kb/Work PB6906)
                    MethodDecl method => new[] { $"^.*\\b{Regex.Escape(method.Name)}\\(.*\\)$", "^\\{$" }.Concat(Body(method.Body, selfType, module)).Append("^\\}$"),
                    PropertyDecl property => new[] { $"^.*\\b{Regex.Escape(property.Name)}$", "^\\{$", "^get$", "^\\{$" }.Concat(Body(property.Getter, selfType, module)).Concat(["^\\}$", "^\\}$"]),
                    ConstructorDecl ctor => new[] { $"^public {Regex.Escape(type.Name)}\\(.*\\)$", "^\\{$" }.Concat(Body(ctor.Body, selfType, module)).Append("^\\}$"),
                    UnconvertedMembers door => Recorded(door.Recording, selfType, module),
                    TypeDecl nested => Declared(nested, selfType + "." + nested.Name, module),   // a nested type's members print with it as their type (kb/Work PB6902)
                    _ => throw new InvalidOperationException($"the probe's class declares no {m.GetType().Name}"),
                })))
                .Append("^\\}$");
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
    /// no spelling for: <c>--emit-tree</c> writes the findings and says the dump refused, and throws nothing.</summary>
    [Fact]
    public void TheTreeFile_OfATreeWhoseTypesCannotBeComputed_WritesItsFindings()
    {
        var module = EmitTreeSamples.Wrap(b => b.Block(
            EmitTreeSamples.Use(b, b.Binary(BinaryOp.Add, b.Load(b.ElementAt(b.Constant(EmitTreeSamples.Int, 1), b.Constant(EmitTreeSamples.Int, 0))), b.Constant(EmitTreeSamples.Int, 1))),
            EmitTreeSamples.Use(b, b.Constant(EmitTreeSamples.Self, new System.Text.StringBuilder("new Rec { A = 1 }")))));
        string file = RoslynBackend.TreeFile(module, documentRoot: null);
        Assert.StartsWith("# tree check: 3 finding(s)\n", file, StringComparison.Ordinal);     // the element, the operator over its unknown type, the constant
        Assert.Contains("an element of a value that is no array", file, StringComparison.Ordinal);
        Assert.Contains("a constant of type this:Prog holds a StringBuilder", file, StringComparison.Ordinal);
        Assert.Contains("# the dump cannot print this tree: the dump has no canonical text for a StringBuilder\n", file, StringComparison.Ordinal);
    }
}
