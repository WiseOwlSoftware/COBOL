// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE INPUT-OUTPUT STORE PRIMITIVES RETURN STATEMENT NODES (kb/Work PB6999). <c>SequentialIoEmitter.EmitImageInto</c> (a READ distributing the record it made available into the
/// record area, §2023:14.9.30.4 GR13c) and <c>SequentialIoEmitter.EmitStoreFileStatus</c> (the I-O status stored into the FILE STATUS item, §2023:12.4.5.8.4 GR1) return the
/// statement instead of writing it: <c>RecordAreaStore</c>'s nodes of the file input-output family wherever <c>PlaceTree</c> builds the place, and the text they always wrote, as
/// one recorded run, for a place it does not (here a native numeric record, whose decode is <c>NumericRenderer.CarrierOfImage</c>'s). The Roslyn IL of every program of the
/// oracle is unchanged by the conversion (the oracle's <c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class RecordAreaStoreTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. RASTORE.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT FG ASSIGN TO "g.dat" FILE STATUS IS FSE.
                   SELECT FA ASSIGN TO "a.dat" FILE STATUS IS FSG.
                   SELECT FN ASSIGN TO "n.dat".
                   SELECT FB ASSIGN TO "b.dat".
                   SELECT FC ASSIGN TO "c.dat".
               DATA DIVISION.
               FILE SECTION.
               FD FG.
               01 RG.
                  05 RGA PIC X(3).
                  05 RGN PIC 9(3).
               FD FA.
               01 RA PIC X(6).
               FD FN.
               01 RN PIC N(4).
               FD FB.
               01 RB PIC 1(8) USAGE DISPLAY.
               FD FC.
               01 RC PIC 9(4) COMP.
               WORKING-STORAGE SECTION.
               01 FSE PIC XX.
               01 FSG.
                  05 FSG1 PIC X.
                  05 FSG2 PIC X.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   OPEN INPUT FG FA FN FB FC.
                   READ FG.
                   READ FA.
                   READ FN.
                   READ FB.
                   READ FC.
                   CLOSE FG FA FN FB FC.
                   STOP RUN.
        """;

    private static (IReadOnlyList<RecordedOperation> Recorded, string Printed) Lower()
    {
        var module = EmitTreeLoweringTests.Lowered(Source, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    private static List<EmitStmt> FileStores(IReadOnlyList<RecordedOperation> recorded) =>
        [.. recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.FileInputOutput).Select(o => o.Node!)];

    /// <summary>Every FILE STATUS store and the record-area store of each character record is one statement node of the file input-output family, with no run of text (the
    /// image a READ passes as text is the expression door's operand): for each of the two files that declare a FILE STATUS item, the program's implicit CLOSE (§2023:14.9.5.4 GR9), the OPEN, the READ's two arms and the CLOSE (ten);
    /// and the group, the alphanumeric, the national and the boolean record (four).</summary>
    [Fact]
    public void EveryStoreWhosePlaceBuilds_IsOneFileInputOutputStatementNode()
    {
        var (recorded, _) = Lower();
        var stores = FileStores(recorded);
        Assert.True(stores.Count == 14, string.Join("\n---\n", stores.Select(s => EmitTreeDump.Dump(s))));
        string dump = string.Join("\n", stores.Select(s => EmitTreeDump.Dump(s)));
        Assert.DoesNotContain("UnconvertedStatements", dump, StringComparison.Ordinal);
    }

    /// <summary>The printed stores are the stores the rules state. The status is fitted to the item's two positions (§2023:12.4.5.8.3 SR2) and a group item takes it as its
    /// image. A group record takes the record's image fitted to its bytes (§2023:14.9.30.4 GR14, GR15) through its <c>FromImage</c>; an elementary record decodes its
    /// bytes: a national record is not fitted first, its decode filling a short image with the national space (GR15), and a boolean record whose area has one description
    /// takes its characters as boolean positions (determination D-B5).</summary>
    [Fact]
    public void TheStores_PrintAsTheRulesState()
    {
        var (_, printed) = Lower();
        string[] expected =
        [
            "FSE = CobolString.Store(global::WiseOwl.Cobol.Runtime.IO.CobolFile.Status(\"RASTORE::FG\"), 2);",
            "FSG.FromImage(CobolString.Store(global::WiseOwl.Cobol.Runtime.IO.CobolFile.Status(\"RASTORE::FA\"), 2));",
            "RG.FromImage(CobolString.Store(",
            "RA = CobolString.Store(",
            "RN = NationalImage.ReadWindow(",
            "RB = CobolBool.FromCharacters(CobolString.Store(",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    /// <summary>A native numeric record has no tree yet (its decode is <c>NumericRenderer.CarrierOfImage</c>'s text): the primitive returns its text as one recorded run, which
    /// the caller places where the store stands, so the READ still stores into it.</summary>
    [Fact]
    public void ANativeNumericRecord_IsTheTextItAlwaysWrote_AsOneRun()
    {
        var (recorded, printed) = Lower();
        var runs = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node is UnconvertedStatements).Select(o => (UnconvertedStatements)o.Node!).ToList();
        Assert.Contains(runs, r => r.Recording.Any(op => op.Kind == RecordedKind.Line && op.Text!.StartsWith("RC = ", StringComparison.Ordinal)));
        Assert.Contains("RC = ", printed, StringComparison.Ordinal);
    }

    /// <summary>The two primitives write nothing, so a call whose statement no one places stores nothing, silently: no line of the lowering calls one as a bare statement
    /// (its result discarded): an invocation that is an expression statement (bare, or the one statement of an <c>if</c>, <c>else</c> or loop), or the body of a
    /// <c>void</c> member or local function written <c>=&gt; call</c>. The scan reads the syntax, so a line break or a nested statement cannot hide a call, and it is able to
    /// fail: it finds the primitives' callers.</summary>
    [Fact]
    public void NoCallerDiscardsTheStatementAPrimitiveReturns()
    {
        int calls = 0;
        var offenders = new List<string>();
        foreach (var file in Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Lowering"), "*.cs", SearchOption.AllDirectories))
        {
            var root = Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree.ParseText(File.ReadAllText(file)).GetRoot();
            foreach (var call in root.DescendantNodes().OfType<Microsoft.CodeAnalysis.CSharp.Syntax.InvocationExpressionSyntax>())
            {
                string? name = call.Expression switch
                {
                    Microsoft.CodeAnalysis.CSharp.Syntax.MemberAccessExpressionSyntax m => m.Name.Identifier.Text,
                    Microsoft.CodeAnalysis.CSharp.Syntax.IdentifierNameSyntax i => i.Identifier.Text,
                    _ => null,
                };
                if (name is not ("EmitImageInto" or "EmitStoreFileStatus")) continue;
                calls++;
                if (Discards(call))
                    offenders.Add($"{Path.GetFileName(file)}:{call.GetLocation().GetLineSpan().StartLinePosition.Line + 1}: {call.Parent!.ToString().Trim()}");
            }
        }
        Assert.True(calls >= 29, $"only {calls} calls of the primitives found: the scan no longer reads the lowering");
        Assert.True(offenders.Count == 0, "a call of an input-output store primitive discards the statement it returns (kb/Work PB6999):\n" + string.Join("\n", offenders));
    }

    /// <summary>The two discarding shapes the scan refuses (each planted below): a call that is its own statement, and the arrow body of a <c>void</c> method or local function.</summary>
    private static bool Discards(Microsoft.CodeAnalysis.CSharp.Syntax.InvocationExpressionSyntax call) => call.Parent switch
    {
        Microsoft.CodeAnalysis.CSharp.Syntax.ExpressionStatementSyntax => true,
        Microsoft.CodeAnalysis.CSharp.Syntax.ArrowExpressionClauseSyntax { Parent: Microsoft.CodeAnalysis.CSharp.Syntax.MethodDeclarationSyntax m } => IsVoid(m.ReturnType),
        Microsoft.CodeAnalysis.CSharp.Syntax.ArrowExpressionClauseSyntax { Parent: Microsoft.CodeAnalysis.CSharp.Syntax.LocalFunctionStatementSyntax f } => IsVoid(f.ReturnType),
        _ => false,
    };

    private static bool IsVoid(Microsoft.CodeAnalysis.CSharp.Syntax.TypeSyntax type) =>
        type is Microsoft.CodeAnalysis.CSharp.Syntax.PredefinedTypeSyntax p && p.Keyword.Text == "void";

    /// <summary>The scan sees both shapes the lowering once used (kb/Work PB6999 review R1-1): <c>if (…) io.EmitImageInto(…);</c> and a void <c>=&gt; seqIo.EmitImageInto(…);</c>,
    /// and passes a call whose statement is kept.</summary>
    [Theory]
    [InlineData("void M(bool c) { if (c) io.EmitImageInto(a, b); }", true)]
    [InlineData("void StoreArea() => seqIo.EmitImageInto(a, b);", true)]
    [InlineData("void M() { io.EmitStoreFileStatus(a); }", true)]
    [InlineData("EmitStmt StoreArea() => seqIo.EmitImageInto(a, b);", false)]
    [InlineData("void M() { w.Node(io.EmitImageInto(a, b)); }", false)]
    public void TheDiscardScan_SeesEachDiscardingShape(string member, bool discards)
    {
        var root = Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree.ParseText($"class C {{ {member} }}").GetRoot();
        var call = root.DescendantNodes().OfType<Microsoft.CodeAnalysis.CSharp.Syntax.InvocationExpressionSyntax>()
            .Single(c => c.Expression is Microsoft.CodeAnalysis.CSharp.Syntax.MemberAccessExpressionSyntax { Name.Identifier.Text: "EmitImageInto" or "EmitStoreFileStatus" });
        Assert.Equal(discards, Discards(call));
    }
}
