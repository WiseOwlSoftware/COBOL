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
/// one recorded run, for a place it does not (here a native numeric record, whose decode is <c>NumericRenderer.CarrierOfImage</c>'s). The sending half, the image a WRITE
/// sends (<c>RecordAreaImage.Of</c>), is a node of the same family carried in the statement's text as a hole, and its text where the place has no tree. The Roslyn IL of every program of the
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

    /// <summary>The file input-output statements of <paramref name="module"/> that store into a place: an assignment, or a call of a member of the receiving item (a group's
    /// <c>FromImage</c>). The OPEN and CLOSE scope's statements call static runtime members and store nothing.</summary>
    private static List<EmitStmt> FileStores(EmitModule module) =>
        [.. EmitTreeSamples.StatementsIn(module).Where(s => s.Origin == EmitFamily.FileInputOutput && s is ExprStmt { Expr: WiseOwl.Cobol.Lowering.Tree.Store or Call { Receiver: not null } })];

    /// <summary>Every FILE STATUS store and the record-area store of each character record is one statement node of the file input-output family, with no run of text (the
    /// image a READ passes as text is the expression door's operand): for each of the two files that declare a FILE STATUS item, the program's implicit CLOSE (§2023:14.9.5.4 GR9), the OPEN, the READ's two arms and the CLOSE (ten);
    /// and the group, the alphanumeric, the national, the boolean and the native numeric record (five). A store is found wherever it stands: a run of text records the READ's, the OPEN's and
    /// CLOSE's mode scope holds theirs (kb/Work PB6975), and the program class's <c>CloseFiles</c> member holds the implicit CLOSE's.</summary>
    [Fact]
    public void EveryStoreWhosePlaceBuilds_IsOneFileInputOutputStatementNode()
    {
        var stores = FileStores(EmitTreeLoweringTests.Lowered(Source, 2023));
        Assert.True(stores.Count == 15, string.Join("\n---\n", stores.Select(s => EmitTreeDump.Dump(s))));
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

    /// <summary>A native numeric record decodes its carrier from the record's bytes fitted to its own (§2023:14.9.30.4 GR13c) through the one crossing decode, a node
    /// (<c>NumValue.CarrierOfImage</c>, kb/Work PB6894): no run of text stores into it.</summary>
    [Fact]
    public void ANativeNumericRecord_DecodesItsCarrier_AsANode()
    {
        var (recorded, printed) = Lower();
        var runs = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node is UnconvertedStatements).Select(o => (UnconvertedStatements)o.Node!).ToList();
        Assert.DoesNotContain(runs, r => r.Recording.Any(op => op.Kind == RecordedKind.Line && op.Text!.StartsWith("RC = ", StringComparison.Ordinal)));
        Assert.Contains("RC = CobolNum.StoreImage(CobolString.Store(", printed, StringComparison.Ordinal);
    }

    private const string WriteSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. RASEND.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT FG ASSIGN TO "g.dat".
                   SELECT FA ASSIGN TO "a.dat".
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
               01 RN PIC N(2).
               FD FB.
               01 RB PIC 1(8) USAGE BIT.
               FD FC.
               01 RC PIC 9(4) COMP.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   OPEN OUTPUT FG FA FN FB FC.
                   WRITE RG.
                   WRITE RA.
                   WRITE RN.
                   WRITE RB.
                   WRITE RC.
                   CLOSE FG FA FN FB FC.
                   STOP RUN.
        """;

    /// <summary>The recorded line of the WRITE of file <paramref name="file"/> (<c>CobolFile.WriteShared</c>).</summary>
    private static RecordedOperation WriteLine(IReadOnlyList<RecordedOperation> recorded, string file) =>
        Assert.Single(recorded, o => o.Kind == RecordedKind.Line && o.Text!.Contains($"WriteShared(\"RASEND::{file}\"", StringComparison.Ordinal));

    /// <summary>⛔ THE SENDING HALF OF THE RECORD-AREA CHANNEL IS A NODE (kb/Work PB6999): the image a WRITE sends (<c>RecordAreaImage.Of</c>: §2023:14.9.51.4 GR4's "logical record
    /// released by the successful execution of the WRITE statement", the record area's storage) is a file input-output expression, carried in the WRITE's text as a hole, wherever <c>PlaceTree</c> builds the record's place:
    /// the group record's image, the alphanumeric record's characters, the national record's UTF-16BE pairs (docs/CONFORMANCE.md D-N1) and the usage-bit record's packed bits.
    /// A native numeric record's bytes are <c>NumericRenderer</c>'s text (no hole), and print as they always did.</summary>
    [Fact]
    public void TheImageAWriteSends_IsAFileInputOutputNode_WhereThePlaceBuilds()
    {
        var module = EmitTreeLoweringTests.Lowered(WriteSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        foreach (string file in new[] { "FG", "FA", "FN", "FB" })
        {
            var line = WriteLine(recorded, file);
            Assert.True(!line.Holes.IsDefaultOrEmpty && line.Holes.Any(h => h is EmitExpr && h.Origin == EmitFamily.FileInputOutput),
                $"the WRITE of {file} carries no file input-output image node: {line.Text}");
        }
        var numeric = WriteLine(recorded, "FC");
        Assert.True(numeric.Holes.IsDefaultOrEmpty, $"a native numeric record's image has no tree yet, but the WRITE of FC carries a node: {numeric.Text}");
        string printed = CSharpPrinter.Print(module);
        string[] expected =
        [
            "WriteShared(\"RASEND::FG\", RG.AsImage(),",
            "WriteShared(\"RASEND::FA\", RA,",
            "WriteShared(\"RASEND::FN\", NationalImage.Bytes(RN),",
            "WriteShared(\"RASEND::FB\", CobolBits.Pack(RB, 8),",
            "WriteShared(\"RASEND::FC\", CobolNum.FormatImage(RC,",
        ];
        foreach (string text in expected)
            Assert.Contains(text, printed, StringComparison.Ordinal);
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

    /// <summary>The scan sees each discarding shape: <c>if (…) io.EmitImageInto(…);</c> and a void <c>=&gt; seqIo.EmitImageInto(…);</c>,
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
