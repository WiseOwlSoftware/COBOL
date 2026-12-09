// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Text;
using WiseOwl.Cobol.Analyzers;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary><see cref="ConvertedFamilyRawTextAnalyzer"/> (WOCA0006, WOCA0007, WOCA0008; kb/Work PB6857, PB6954) refuses a call or a method group of a
/// text-recording type, a hatch door and a hatch node in a member the table lists as a Converted emit family's (a whole file, or a member of a
/// shared one), accepts the same code in any other file and in the members of a shared file no entry owns, and every non-recording call in a
/// listed member, refuses the lowering compilation without the table (and no other), and refuses a table entry that names no source file or
/// owns no member of its file. The analyzer runs over the real compilation of every <c>src/</c> project at build time against
/// <c>ConvertedFamilySources.txt</c>, an additional file of the lowering project alone; these tests plant each shape over a test-only table.</summary>
public sealed class ConvertedFamilyRawTextAnalyzerTests
{
    private const string Writer = """
        namespace WiseOwl.Cobol.Lowering
        {
            public sealed class CodeWriter
            {
                public void Line(string text) { }
                public static void Helper() { }
                public void Node(object statement) { }
                public void Member(object member) { }
                public void Declare(object type) { }
                public void DeclareModule(object module) { }
                public sealed class MemberRun { public int Close() => 0; }
            }
            public sealed class CSharpRecorder { public void Line(string text) { } }
            public sealed class EmitBuilder { public void Line(string text) { } }
        }
        namespace WiseOwl.Cobol.Lowering.Tree
        {
            public sealed class EmitBuilder { public object Text(string text) => text; public object Constant(int value) => value; }
            public sealed record UnconvertedStatements(string Site);
        }
        """;

    /// <summary>The diagnostics over <paramref name="files"/> (path, source) with the planted table <paramref name="table"/> (null: no table file),
    /// compiled as the lowering assembly.</summary>
    private static IReadOnlyList<string> Analyze(string? table, params (string Path, string Source)[] files) =>
        AnalyzeAs(ConvertedFamilyRawTextAnalyzer.LoweringAssembly, table, files);

    /// <summary>The diagnostics over <paramref name="files"/> compiled as the assembly <paramref name="assembly"/>.</summary>
    private static IReadOnlyList<string> AnalyzeAs(string assembly, string? table, params (string Path, string Source)[] files)
    {
        var trees = files.Select(f => CSharpSyntaxTree.ParseText(f.Source, EditionCiteAnalyzerTests.Parse, path: f.Path)).Append(
            CSharpSyntaxTree.ParseText(Writer, EditionCiteAnalyzerTests.Parse, path: "/repo/src/WiseOwl.Cobol.Lowering/CodeWriter.cs"));
        var compilation = CSharpCompilation.Create(assembly, trees, EditionCiteAnalyzerTests.Framework,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Enable));
        var errors = compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).ToList();
        Assert.True(errors.Count == 0, "the planted source does not bind:\n" + string.Join("\n", errors.Take(20)));
        ImmutableArray<AdditionalText> additional = table is null ? [] : [new PlantedText("/repo/src/WiseOwl.Cobol.Lowering/Tree/ConvertedFamilySources.txt", table)];
        return [.. compilation.WithAnalyzers([new ConvertedFamilyRawTextAnalyzer()], new AnalyzerOptions(additional)).GetAnalyzerDiagnosticsAsync().GetAwaiter().GetResult()
            .OrderBy(d => d.Location.GetLineSpan().Path, StringComparer.Ordinal).ThenBy(d => d.Location.GetLineSpan().StartLinePosition)
            .Select(d => $"{d.Id} {System.IO.Path.GetFileName(d.Location.GetLineSpan().Path)}:{d.Location.GetLineSpan().StartLinePosition.Line + 1}: {d.GetMessage(System.Globalization.CultureInfo.InvariantCulture)}")];
    }

    private static string Message(string id, string file, int line, string type, string method, string member = "Move.Emit(CodeWriter, CSharpRecorder, EmitBuilder)") =>
        $"{id} {file}:{line}: '{type}.{method}' records raw C# in '{member}', a member of a Converted emit family; build the nodes with EmitBuilder instead "
        + "(kb/Work PB6857, docs/rearchitecture/DESIGN-emit-tree.md section 9)";

    private const string Caller = """
        using WiseOwl.Cobol.Lowering;
        class Move
        {
            void Emit(CodeWriter w, CSharpRecorder r, EmitBuilder b)
            {
                w.Line("a");
                r.Line("b");
                CodeWriter.Helper();
                b.Line("c");
            }
        }
        """;

    /// <summary>Every recording call (an instance method of either recorder, and a static one) in a listed file is refused, by the path's
    /// repository-relative tail; the builder's own method of the same name is not.</summary>
    [Fact]
    public void ARecorderCallInAConvertedFile_IsRefused() =>
        Assert.Equal(
            [Message("WOCA0006", "MoveEmitter.cs", 6, "CodeWriter", "Line"), Message("WOCA0006", "MoveEmitter.cs", 7, "CSharpRecorder", "Line"),
             Message("WOCA0006", "MoveEmitter.cs", 8, "CodeWriter", "Helper")],
            Analyze("# converted\n\nsrc/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs\n", ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", Caller)));

    /// <summary>A table written with backslashes and a Windows path in the compilation name the same file.</summary>
    [Fact]
    public void BackslashPaths_NameTheSameFile() =>
        Assert.Equal(3, Analyze("src\\WiseOwl.Cobol.Lowering\\Verbs\\MoveEmitter.cs", (@"C:\repo\src\WiseOwl.Cobol.Lowering\Verbs\MoveEmitter.cs", Caller)).Count);

    /// <summary>The same calls in a file the table does not list (an Unconverted family, which the ratchet governs), and in a file whose name
    /// only ends in a listed one's, are accepted.</summary>
    [Fact]
    public void TheSameCallsElsewhere_AreAccepted() =>
        Assert.Empty(Analyze("src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs",
            ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/SetEmitter.cs", Caller),
            ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/OldMoveEmitter.cs", Caller.Replace("class Move", "class OldMove")),
            ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", "class MoveListed { }")));

    private const string MethodGroups = """
        using System;
        using System.Collections.Generic;
        using WiseOwl.Cobol.Lowering;
        class Move
        {
            void Emit(CodeWriter w, CSharpRecorder r, EmitBuilder b, List<string> lines)
            {
                lines.ForEach(w.Line);
                Action<string> e = r.Line;
                Action h = CodeWriter.Helper;
                lines.ForEach(b.Line);
            }
        }
        """;

    private const string MethodGroupMember = "Move.Emit(CodeWriter, CSharpRecorder, EmitBuilder, List<string>)";

    /// <summary>A recorder method taken as a method group (passed to a call, assigned to a delegate, an instance or a static one) in a listed
    /// file is refused like a call: the later call targets the delegate's Invoke, so only the method reference names the recorder.</summary>
    [Fact]
    public void ARecorderMethodGroupInAConvertedFile_IsRefused() =>
        Assert.Equal(
            [Message("WOCA0006", "MoveEmitter.cs", 8, "CodeWriter", "Line", MethodGroupMember), Message("WOCA0006", "MoveEmitter.cs", 9, "CSharpRecorder", "Line", MethodGroupMember),
             Message("WOCA0006", "MoveEmitter.cs", 10, "CodeWriter", "Helper", MethodGroupMember)],
            Analyze("src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", MethodGroups)));

    private static string Stale(int line, string entry, string what = "no source file of this compilation") =>
        $"WOCA0008 ConvertedFamilySources.txt:{line}: '{entry}' in ConvertedFamilySources.txt names {what} (renamed, "
        + "moved, or a letter-case difference), so WOCA0006 checks nothing for it; correct the entry (kb/Work PB6857, PB6855, PB6954)";

    /// <summary>An entry that names no source file of the compilation (the file renamed or moved) is refused at its line of the table, and the
    /// entries that do name one are not. The planted paths lie under a root no repository file has (the BUILD TARGETS audit reads a
    /// src/ path in a test as a repository read).</summary>
    [Fact]
    public void AnEntryNamingNoFile_IsRefused() =>
        Assert.Equal([Stale(3, "planted/Lowering/Verbs/RenamedEmitter.cs")],
            Analyze("# converted\nplanted/Lowering/Verbs/SetEmitter.cs\nplanted/Lowering/Verbs/RenamedEmitter.cs\n",
                ("/repo/planted/Lowering/Verbs/SetEmitter.cs", "class Set { }")));

    /// <summary>An entry that differs from its file only in letter case names no file: paths compare ordinally on every host, so the entry is
    /// refused rather than read as covering the file.</summary>
    [Fact]
    public void AnEntryDifferingInCase_IsRefused() =>
        Assert.Equal([Stale(1, "planted/Lowering/Verbs/moveEmitter.cs")],
            Analyze("planted/Lowering/Verbs/moveEmitter.cs", ("/repo/planted/Lowering/Verbs/MoveEmitter.cs", "class MoveListed { }")));

    /// <summary>A table of no entries (no family Converted yet) refuses nothing.</summary>
    [Fact]
    public void AnEmptyTable_RefusesNothing() =>
        Assert.Empty(Analyze("# no family is converted\n", ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", Caller)));

    /// <summary>The lowering compilation with no table is refused, not read as "nothing converted".</summary>
    [Fact]
    public void TheLoweringCompilationWithoutTheTable_IsRefused() =>
        Assert.Equal(["WOCA0007 : The compilation has no additional file 'ConvertedFamilySources.txt', so WOCA0006 cannot tell which members are Converted; add it to the project (kb/Work PB6857)"],
            Analyze(null, ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", Caller)).Select(m => m.Replace(":1: ", ": ")).ToList());

    /// <summary>Any other compilation (the runtime, the back ends) holds no emit family and carries no table, and is not refused for it.</summary>
    [Fact]
    public void AnotherCompilationWithoutTheTable_IsAccepted() =>
        Assert.Empty(AnalyzeAs("WiseOwl.Cobol.Runtime", null, ("/repo/src/WiseOwl.Cobol.Runtime/Move.cs", Caller)));

    private const string Shared = """
        using System;
        using WiseOwl.Cobol.Lowering;
        class AcceptDisplay
        {
            void EmitDisplay(CodeWriter w) => w.Line("d");
            void EmitDisplay(CodeWriter w, int n) { Action a = () => w.Line("o"); a(); }
            void EmitDisplayDevice(CodeWriter w) => w.Line("x");
            void EmitAccept(CodeWriter w) => w.Line("a");
            string Shown { get { new CodeWriter().Line("p"); return ""; } }
            sealed class Parts { void Part(CodeWriter w) { Local(); void Local() => w.Line("n"); } }
        }
        """;

    private const string SharedFile = "/repo/planted/Lowering/Verbs/AcceptDisplay.cs";

    /// <summary>⛔ THE UNIT IS THE MEMBER (kb/Work PB6954). A file several families share is partitioned by member: a member entry owns the member, every overload
    /// of it and every member of a nested type it names, and a raw-text site is judged by the member that holds it (a lambda's and a local function's by their
    /// member, an accessor's by its property). The members of the same file no entry owns (another family's, Unconverted; a member whose name only begins with
    /// an owned one's) write text as before.</summary>
    [Fact]
    public void AMemberEntry_RefusesTheMembersItOwns_AndNoOtherMemberOfTheFile() =>
        Assert.Equal(
            [Message("WOCA0006", "AcceptDisplay.cs", 5, "CodeWriter", "Line", "AcceptDisplay.EmitDisplay(CodeWriter)"),
             Message("WOCA0006", "AcceptDisplay.cs", 6, "CodeWriter", "Line", "AcceptDisplay.EmitDisplay(CodeWriter, int)"),
             Message("WOCA0006", "AcceptDisplay.cs", 9, "CodeWriter", "Line", "AcceptDisplay.Shown"),
             Message("WOCA0006", "AcceptDisplay.cs", 10, "CodeWriter", "Line", "AcceptDisplay.Parts.Part(CodeWriter)")],
            Analyze("planted/Lowering/Verbs/AcceptDisplay.cs#AcceptDisplay.EmitDisplay\nplanted/Lowering/Verbs/AcceptDisplay.cs#AcceptDisplay.Shown\n"
                + "planted/Lowering/Verbs/AcceptDisplay.cs#AcceptDisplay.Parts\n", (SharedFile, Shared)));

    /// <summary>What a member entry owns, stated once (<see cref="ConvertedFamilyRawTextAnalyzer.Owns"/>): the member, its overloads and its nested type's members,
    /// never a member whose name only begins with it.</summary>
    [Fact]
    public void AMemberEntry_OwnsTheMemberItsOverloadsAndItsNestedMembers()
    {
        Assert.True(ConvertedFamilyRawTextAnalyzer.Owns("PlaceRenderer.Index", "PlaceRenderer.Index(Place, int)"));
        Assert.True(ConvertedFamilyRawTextAnalyzer.Owns("PlaceRenderer.Index", "PlaceRenderer.Index.Nested(int)"));
        Assert.True(ConvertedFamilyRawTextAnalyzer.Owns("PlaceRenderer.Shown", "PlaceRenderer.Shown"));
        Assert.False(ConvertedFamilyRawTextAnalyzer.Owns("PlaceRenderer.Index", "PlaceRenderer.IndexOf(Place)"));
    }

    private const string Hatch = """
        using WiseOwl.Cobol.Lowering;
        using WiseOwl.Cobol.Lowering.Tree;
        class Move
        {
            object Emit(CodeWriter.MemberRun run, WiseOwl.Cobol.Lowering.Tree.EmitBuilder b)
            {
                run.Close();
                b.Text("t");
                b.Constant(1);
                return new UnconvertedStatements("s");
            }
        }
        """;

    /// <summary>Every way the ratchet counts as writing raw text is refused in a Converted member: closing a run of text (a method of a type nested in the writer),
    /// a hatch door of the builder, and a hatch node made by <c>new</c>; the builder's node-making methods are not.</summary>
    [Fact]
    public void ARunCloseAHatchDoorAndAHatchNode_AreRefused() =>
        Assert.Equal(
            [Message("WOCA0006", "MoveEmitter.cs", 7, "MemberRun", "Close", HatchMember), Message("WOCA0006", "MoveEmitter.cs", 8, "EmitBuilder", "Text", HatchMember),
             Message("WOCA0006", "MoveEmitter.cs", 10, "UnconvertedStatements", "new", HatchMember)],
            Analyze("src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", Hatch)));

    private const string NodeWriting = """
        using WiseOwl.Cobol.Lowering;
        class Move
        {
            void Emit(CodeWriter w)
            {
                w.Node("s");
                w.Member("m");
                w.Declare("t");
                w.DeclareModule("m");
                w.Line("text");
            }
        }
        """;

    /// <summary>The writer's members that take a node the builder made (<c>Node</c>, <c>Member</c>, <c>Declare</c>, <c>DeclareModule</c>) write no text, so a Converted member may call them
    /// (kb/Work PB6957, DESIGN-emit-tree.md section 9): only <c>Line</c> is refused.</summary>
    [Fact]
    public void TheWritersNodeMembers_AreNotRawText() =>
        Assert.Equal([Message("WOCA0006", "MoveEmitter.cs", 10, "CodeWriter", "Line", "Move.Emit(CodeWriter)")],
            Analyze("src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", ("/repo/src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs", NodeWriting)));

    private const string HatchMember = "Move.Emit(CodeWriter.MemberRun, EmitBuilder)";

    /// <summary>A member entry whose file exists but which owns no member of it (the member renamed) is refused at its line; one that owns a member is not.</summary>
    [Fact]
    public void AMemberEntryOwningNoMember_IsRefused() =>
        Assert.Equal([Stale(2, "planted/Lowering/Verbs/SetEmitter.cs#Set.Renamed", "no member of its file")],
            Analyze("planted/Lowering/Verbs/SetEmitter.cs#Set.Emit\nplanted/Lowering/Verbs/SetEmitter.cs#Set.Renamed\n",
                ("/repo/planted/Lowering/Verbs/SetEmitter.cs", "class Set { void Emit() { } }")));

    /// <summary>The rules are errors that no configuration lowers.</summary>
    [Fact]
    public void TheRules_AreUnconfigurableErrors() =>
        Assert.All(new ConvertedFamilyRawTextAnalyzer().SupportedDiagnostics, d =>
        {
            Assert.Equal(DiagnosticSeverity.Error, d.DefaultSeverity);
            Assert.Contains(WellKnownDiagnosticTags.NotConfigurable, d.CustomTags);
        });

    private sealed class PlantedText(string path, string text) : AdditionalText
    {
        public override string Path { get; } = path;
        public override SourceText GetText(CancellationToken cancellationToken = default) => SourceText.From(text);
    }
}
