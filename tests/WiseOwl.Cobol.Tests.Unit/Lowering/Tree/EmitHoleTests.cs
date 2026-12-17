// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// Converted nodes inside unconverted text, and the C# printer's arms for the nodes a family builds (kb/Work PB6863; DESIGN-emit-tree.md section 5). The oracle holds the whole
/// population byte-identical; these hold each rule of the mechanism alone: a hole's marker, its resolution into a line's operation, the statement node a writer records, the text the
/// printer gives each node, and the checker's fragment mode.
/// </summary>
public sealed class EmitHoleTests
{
    private static readonly EmitType NumT = new RuntimeType(new TypeRef("WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime", "CobolNum", 0));
    private static readonly EmitType RoundingT = new RuntimeType(new TypeRef("WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime", "CobolRounding", 0));
    private static readonly EmitType ProfileT = new RuntimeType(new TypeRef("WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime", "NumProfile", 0));
    private static readonly MethodRef Store = new(NumT, "Store", [Long, Int, ProfileT, RoundingT], Long, true, 0);
    private static readonly EmitType Program = new ModuleType("_PRG_M1");

    private static FieldRef Field(string name, EmitType type, bool isStatic = false) => new(Program, name, type, isStatic);

    /// <summary>The fragment printed as one unit that stands in the program class, as the program class's unit does.</summary>
    private static string Printed(RecordedFragment f) => CSharpPrinter.Print(f.Module("program _PRG_M1", "_PRG_M1"));

    /// <summary><c>B = (long)(CobolNum.Store(A, 0, _P_1, CobolRounding.Truncation));</c>, built from nodes: the statement a MOVE of a DISPLAY item to another is.</summary>
    private static ExprStmt MoveStatement(EmitBuilder b)
    {
        var self = b.Load(b.ThisAt(Program));
        var a = b.Load(b.FieldAt(self, Field("A", Long)));
        var profile = b.Load(b.FieldAt(null, Field("_P_1", ProfileT, isStatic: true)));
        var call = b.Call(Store, null, a, b.Constant(Int, 0), profile, b.Constant(RoundingT, 0));
        var narrowed = b.Convert(call, Long, ConversionKind.NumericNarrowUnchecked);
        return b.Do(b.Store(b.FieldAt(self, Field("B", Long)), narrowed));
    }

    [Fact]
    public void AHole_IsAMarkerInTheText_ResolvedIntoTheOperationThatRecordsTheLine()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var read = b.Load(b.LocalAt(b.NewLocal("x", Long)));
        string text = $"B = {EmitHole.Text(read)} + {EmitHole.Text(read)};";

        var f = new RecordedFragment();
        var w = f.Writer;
        w.Line(text);

        var operation = Assert.Single(f.Text.Recording);
        Assert.Same(read, Assert.Single(operation.Holes));             // the one node, however often the text names it
        Assert.StartsWith("B = ", operation.Text, StringComparison.Ordinal);
        Assert.DoesNotContain(text, operation.Text, StringComparison.Ordinal);   // renumbered, so the recording owes nothing to the table that made it
    }

    [Fact]
    public void ATextThatIsOneHole_IsTheNodeItself_AndOtherTextIsTheHatch()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var node = b.Constant(Long, 5L);
        Assert.Same(node, b.Text(EmitHole.Text(node), Long));
        var wrapped = Assert.IsType<UnconvertedExpr>(b.Text("Foo(" + EmitHole.Text(node) + ")", Long));
        Assert.Equal(EmitFamily.Move, wrapped.Origin);
        Assert.Contains("EmitHoleTests.cs#", wrapped.Site, StringComparison.Ordinal);
        Assert.Same(node, Assert.Single(wrapped.Recording).Holes.Single());
    }

    [Fact]
    public void AMarkerOutsideALowering_IsRefusedAtOnce()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        Assert.Throws<InvalidOperationException>(() => EmitHole.Text(b.Constant(Long, 1L)));
        using var table = EmitHole.Begin();
        string marker = EmitHole.Text(b.Constant(Long, 1L));
        table.Dispose();
        Assert.Throws<InvalidOperationException>(() => EmitHole.TryExpression(marker, out _));
    }

    [Fact]
    public void TheHatchOfAnExpression_PrintsItsTextWithItsHolesInPlace()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var f = new RecordedFragment();
        var w = f.Writer;
        w.Line($"B = Align({EmitHole.Text(MoveStatement(b).Expr)}, 0);");
        Assert.Equal("B = Align((B = (long)(CobolNum.Store(A, 0, _P_1, CobolRounding.Truncation))), 0);\n", Printed(f));
    }

    /// <summary>The text around a marker may be any operator, so a hole's expression prints as an operand. <c>{x + 1} * 2</c> is <c>(x + 1) * 2</c>, never
    /// <c>x + 1 * 2</c>; an atom (a place, a call, a constant) stays bare, and a negative constant is no atom.</summary>
    [Fact]
    public void AHolesExpression_InsideText_IsParenthesizedUnlessItIsAnAtom()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var x = b.Load(b.LocalAt(b.NewLocal("x", Long)));
        var f = new RecordedFragment();
        var w = f.Writer;
        w.Line($"t = {EmitHole.Text(b.Binary(BinaryOp.Add, x, b.Constant(Long, 1L)))} * 2;");
        w.Line($"u = {EmitHole.Text(x)} * 2;");
        w.Line($"v = -{EmitHole.Text(b.Constant(Long, -5L))};");
        Assert.Equal("t = (x + 1L) * 2;\nu = x * 2;\nv = -(-5L);\n", Printed(f));
    }

    [Fact]
    public void AConvertedStatement_PrintsWhereTheRecordingStands_AtItsIndentation()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var f = new RecordedFragment();
        var w = f.Writer;
        using (w.Block("void M()"))
        {
            w.Line("int before;");
            w.Node(MoveStatement(b));
            w.Line("int after;");
        }
        Assert.Equal("void M()\n{\n    int before;\n    B = (long)(CobolNum.Store(A, 0, _P_1, CobolRounding.Truncation));\n    int after;\n}\n", Printed(f));
    }

    [Fact]
    public void AStatementCapturedIntoText_IsAHoleThatPrintsAsItsOneLine()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var f = new RecordedFragment();
        var w = f.Writer;
        string captured = w.CaptureText(() => w.Node(MoveStatement(b)));
        w.Line($"run(() => {{ {captured.Trim()} }});");
        Assert.Equal("run(() => { B = (long)(CobolNum.Store(A, 0, _P_1, CobolRounding.Truncation)); });\n", Printed(f));
    }

    [Fact]
    public void ARecordingThatHoldsNodes_IsNotPlainText()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var f = new RecordedFragment();
        var w = f.Writer;
        w.Node(MoveStatement(b));
        Assert.Throws<InvalidOperationException>(w.ToString);
    }

    [Fact]
    public void AnIf_AComment_AndAStatementScope_PrintAsTheEmittersWroteThem()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var self = b.Load(b.ThisAt(Program));
        var flag = b.Load(b.FieldAt(self, Field("F", Bool)));
        var move = b.Commented(MoveStatement(b), "MOVE (ISO §2023:14.9.25.4 GR6)");
        var guarded = b.If(flag, b.Block(move), b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "no\"")))));
        var module = new EmitModule([new EmitUnit("u", new UnconvertedStatements(
            [new RecordedOperation(RecordedKind.HideUnmappedLines), new RecordedOperation(RecordedKind.Statement, Node: b.Statement(Span, b.Block(guarded)))], "test") { Origin = EmitFamily.Unconverted }, "_PRG_M1")], new ModuleDecl("m", [], []));
        string text = CSharpPrinter.Print(module).Replace("\r\n", "\n");
        string withoutDirectives = string.Join("\n", text.Split('\n').Where(line => !line.StartsWith("#line", StringComparison.Ordinal)));
        Assert.Equal("if (F)\n{\n    B = (long)(CobolNum.Store(A, 0, _P_1, CobolRounding.Truncation));   // MOVE (ISO §2023:14.9.25.4 GR6)\n}\nelse\n{\n"
            + "    global::System.Console.WriteLine(\"no\\\"\");\n}\n", withoutDirectives);
        Assert.Contains("#line (12, 8) - (12, 29)", text, StringComparison.Ordinal);
    }

    [Fact]
    public void ANodeKindNoFamilyBuildsYet_ThrowsRatherThanPrintingSomethingElse()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        // a checked operator: no family builds one yet, so the C# printer has no spelling of it
        var sum = b.NewLocal("sum", new PrimitiveType(Primitive.Int32));
        var unbuilt = b.LocalDecl(sum, b.Binary(BinaryOp.Add, b.Constant(new PrimitiveType(Primitive.Int32), 1), b.Constant(new PrimitiveType(Primitive.Int32), 2), isChecked: true));
        var module = new EmitModule([new EmitUnit("u", new UnconvertedStatements([new RecordedOperation(RecordedKind.Statement, Node: unbuilt)], "test")
            { Origin = EmitFamily.Unconverted })], new ModuleDecl("m", [], []));
        Assert.Throws<NotSupportedException>(() => CSharpPrinter.Print(module));
    }

    [Fact]
    public void TheCheckerReadsAFragment_ForItsTypes_AndNotForTheNamesTheTextAroundItDeclares()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var good = MoveStatement(b);
        var textLocal = b.Store(b.LocalAt(b.NewLocal("__t", Long)), b.Constant(Long, 1L));    // a local the text around the fragment declares
        var sound = new EmitModule([new EmitUnit("u", new UnconvertedStatements(
            [new RecordedOperation(RecordedKind.Statement, Node: good), new RecordedOperation(RecordedKind.Statement, Node: b.Do(textLocal))], "test")
            { Origin = EmitFamily.Unconverted })], new ModuleDecl("m", [], []) { Origin = EmitFamily.Unconverted });
        Assert.Empty(EmitTreeChecker.Check(sound));

        var self = b.Load(b.ThisAt(Program));
        var illTyped = b.Do(b.Store(b.FieldAt(self, Field("B", Long)), b.Constant(Str, "x")));
        var defective = new EmitModule([new EmitUnit("u", new UnconvertedStatements([new RecordedOperation(RecordedKind.Statement, Node: illTyped)], "test")
            { Origin = EmitFamily.Unconverted })], new ModuleDecl("m", [], []) { Origin = EmitFamily.Unconverted });
        var finding = Assert.Single(EmitTreeChecker.Check(defective));
        Assert.Contains("the value stored", finding.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void TheDump_ShowsTheNodesARecordingHolds_SoTheTreeHashMovesWithThem()
    {
        using var table = EmitHole.Begin();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        EmitModule Module(params RecordedOperation[] operations) =>
            new([new EmitUnit("u", new UnconvertedStatements([.. operations], "test") { Origin = EmitFamily.Unconverted })], new ModuleDecl("m", [], []) { Origin = EmitFamily.Unconverted });
        var plain = Module(new RecordedOperation(RecordedKind.Line, "x"));
        var withNode = Module(new RecordedOperation(RecordedKind.Statement, Node: MoveStatement(b)));
        Assert.NotEqual(EmitTreeDump.Hash(plain), EmitTreeDump.Hash(withNode));
        Assert.Contains("Statement ", EmitTreeDump.Dump(withNode), StringComparison.Ordinal);
        var again = new EmitBuilder();
        using var againFamily = again.Family(EmitFamily.Move);
        Assert.Equal(EmitTreeDump.Hash(withNode), EmitTreeDump.Hash(Module(new RecordedOperation(RecordedKind.Statement, Node: MoveStatement(again)))));
    }

    [Fact]
    public void ARecordedLine_ThatHoldsAMarkerCharacterOutsideAHoleItMade_IsRefused()
    {
        using var table = EmitHole.Begin();
        var f = new RecordedFragment();
        var w = f.Writer;
        Assert.Throws<InvalidOperationException>(() => w.Line("x = \u0001;"));                // an opening character with no marker
        Assert.Throws<InvalidOperationException>(() => w.Line("x = \u0002;"));                // a closing one alone
        Assert.Throws<InvalidOperationException>(() => w.Line("x = \u00017\u0002;"));         // a well-formed marker of a hole this lowering never made
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        Assert.Throws<InvalidOperationException>(() => b.Text("a\u0001b", Long));
        string made = EmitHole.Text(b.Constant(Long, 1L));
        w.Line($"x = {made};");                                                                 // a hole it made is accepted
        w.Line("x = \"\\u0001\";");                                                             // an escaped one is plain text
    }

    /// <summary>⛔ THE ESCAPE PROOF OVER A WHOLE COMPILE (<see cref="EmitHole.Check"/>): a program whose literals carry every control character, U+0000 to
    /// U+001F (a VALUE clause, a MOVE source, a comparison, a DISPLAY operand, a figurative ALL, INSPECT's operands), lowers with every recorded line checked for a stray marker
    /// character (a raw U+0001 or U+0002 would throw), and the C# it writes holds no control character other than a line break or a tab.</summary>
    [Fact]
    public void AProgramWhoseLiteralsCarryEveryControlCharacter_CompilesAndWritesNoneRaw()
    {
        string low = string.Concat(Enumerable.Range(0x00, 16).Select(i => i.ToString("X2", CultureInfo.InvariantCulture)));
        string high = string.Concat(Enumerable.Range(0x10, 16).Select(i => i.ToString("X2", CultureInfo.InvariantCulture)));
        string source = $$"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB6863ESC.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 W-LOW  PIC X(16) VALUE X"{{low}}".
            01 W-HIGH PIC X(16) VALUE X"{{high}}".
            01 W-T    PIC X(16).
            PROCEDURE DIVISION.
            MAIN.
                MOVE X"{{low}}" TO W-T
                IF W-T = X"{{high}}" DISPLAY "EQ" END-IF
                DISPLAY X"{{high}}" X"{{low}}"
                MOVE ALL X"01" TO W-T
                INSPECT W-T REPLACING ALL X"01" BY X"02"
                STOP RUN.
            """;
        string dir = ScratchDirectory.Create("pb6863esc");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.Combine(dir, "p.dll"), CheckOnly: false,
                SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Success, "the program must compile: " + string.Join("; ", r.Errors));
            string generated = File.ReadAllText(r.GeneratedCsPath!);
            var raw = generated.Where(c => c < ' ' && c is not ('\n' or '\r' or '\t')).Distinct().Select(c => $"U+{(int)c:X4}").ToList();
            Assert.True(raw.Count == 0, "the generated C# holds raw control characters: " + string.Join(", ", raw));
            Assert.Contains("\\u0001", generated, StringComparison.Ordinal);      // the literal reached the text, escaped
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void EveryControlCharacterOfALiteral_IsEscapedByTheLiteralRenderers_SoNoMarkerCanComeFromASource()
    {
        for (char c = '\0'; c < ' '; c++)
        {
            string text = "a" + c + "b";
            foreach (string rendered in new[] { CSharpLiteral.Format(text, quote: true), CSharpLiteral.Format(c, quote: true), CSharpLiteral.Format(text, quote: false) })
                Assert.DoesNotContain(c, rendered);
        }
    }
}
