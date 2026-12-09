// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Linq;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// The recorder and its replay (kb/Work PB6839; the plan's §2.5): the emitters' writer calls are recorded, the C# printer replays them into the
/// line-directive writer, and the two answers the emitters ask during emission (a deferred block's <c>Opened</c>, a captured text) come from the
/// recorder's own operations. The PB2116 oracle holds the whole population's text byte-identical; these tests hold each rule of the recorder alone.
/// </summary>
public sealed class CodeWriterTests
{
    private static string Print(CodeWriter w) => CSharpPrinter.Print(w.ToModule("test"));

    private static RecordedOperation Op(RecordedKind kind, string? text = null, StatementSpan? span = null) => new(kind, text, span);

    private static string Replayed(params RecordedOperation[] operations) =>
        CSharpPrinter.Print(new EmitModule([new EmitUnit("u", new UnconvertedStatements([.. operations], "test"))], new ModuleDecl("m", [], [])));

    /// <summary>Each <see cref="RecordedKind"/> has a replay arm in the printer, proved by replaying one operation sequence per kind and reading the effect only that
    /// kind can have: a kind the printer skips (its <c>switch</c> has no default, a hand throw arm over a closed enum being the shape kb/Work PB6169 forbids) leaves the
    /// text unchanged and fails here, and a kind with no probe fails the coverage assertion, so a new kind is a red test whichever file the person forgets.</summary>
    [Fact]
    public void EveryRecordedKind_HasAReplayArm()
    {
        var span = new StatementSpan("prog.cob", 12, 8, 12, 30, 15);
        var probes = new Dictionary<RecordedKind, Action>
        {
            [RecordedKind.Line] = () => Assert.Equal("x\n", Replayed(Op(RecordedKind.Line, "x"))),
            [RecordedKind.Indent] = () => Assert.Equal("    x\n", Replayed(Op(RecordedKind.Indent), Op(RecordedKind.Line, "x"))),
            [RecordedKind.Outdent] = () => Assert.Equal("    x\n",
                Replayed(Op(RecordedKind.Indent), Op(RecordedKind.Indent), Op(RecordedKind.Outdent), Op(RecordedKind.Line, "x"))),
            [RecordedKind.HideUnmappedLines] = () => Assert.StartsWith("#line hidden\n", Replayed(Op(RecordedKind.HideUnmappedLines), Op(RecordedKind.Line, "x"))),
            [RecordedKind.BeginStatement] = () => Assert.Contains("#line (12, 8) - (12, 29)",
                Replayed(Op(RecordedKind.HideUnmappedLines), Op(RecordedKind.BeginStatement, span: span), Op(RecordedKind.Line, "int a = 1;"), Op(RecordedKind.EndStatement)),
                StringComparison.Ordinal),
            // A converted statement is printed where the recording stands (kb/Work PB6863): `x = 1;` is the statement's own text, in no operation's.
            [RecordedKind.Statement] = () => Assert.Equal("    x = 1;\n", Replayed(Op(RecordedKind.Indent), new RecordedOperation(RecordedKind.Statement,
                Node: new ExprStmt(new WiseOwl.Cobol.Lowering.Tree.Store(new LocalPlace(new Local(0, "x", new PrimitiveType(Primitive.Int32))) { Origin = EmitFamily.Move },
                    new Constant(new PrimitiveType(Primitive.Int32), 1) { Origin = EmitFamily.Move }) { Origin = EmitFamily.Move }) { Origin = EmitFamily.Move }))),
            // An EndStatement with no statement open is the writer's refusal: a skipped kind would not throw.
            [RecordedKind.EndStatement] = () => Assert.ThrowsAny<System.Exception>(() => Replayed(Op(RecordedKind.EndStatement))),
            // A converted member in a type's text is printed where the recording stands, with its trivia (kb/Work PB6939).
            [RecordedKind.Member] = () => Assert.Equal("\n    private long N = 7L;   // N\n", Replayed(Op(RecordedKind.Indent), new RecordedOperation(RecordedKind.Member,
                Member: new FieldDecl("N", new PrimitiveType(Primitive.Int64), Nullability.Oblivious, false, false, Visibility.Private, [],
                    new Constant(new PrimitiveType(Primitive.Int64), 7L) { Origin = EmitFamily.ZonedIntegerData })
                { Origin = EmitFamily.ZonedIntegerData, BlankLinesBefore = 1, Comments = [new Comment("N", CommentPlacement.EndOfLine) { Origin = EmitFamily.ZonedIntegerData }] }))),
        };
        Assert.Equal(System.Enum.GetValues<RecordedKind>().Order(), probes.Keys.Order());
        foreach (var probe in probes.Values) probe();
    }

    [Fact]
    public void ABlock_IsItsHeader_ABrace_AnIndentedBody_AndTheClosingBrace()
    {
        var w = new CodeWriter();
        using (w.Block("class C"))
        {
            w.Line("int x;");
            w.Line();
            using (w.Block("void M()")) w.Line("x++;");
        }
        const string expected = "class C\n{\n    int x;\n\n    void M()\n    {\n        x++;\n    }\n}\n";
        Assert.Equal(expected, Print(w));
        Assert.Equal(expected, w.ToString());   // no directive was asked for: the plain text is the printed text
    }

    [Fact]
    public void TheRecording_ReplaysTheSameTextAsOneUnitOrMany()
    {
        var whole = new CodeWriter();
        var split = new CodeWriter();
        foreach (var w in new[] { whole, split })
        {
            if (w == split) w.StartUnit("a");
            w.Line("// header");
            if (w == split) w.StartUnit("b");
            using (w.Block("class C")) w.Line("int x;");
            if (w == split) w.StartUnit("c");
            w.Line("// trailer");
        }
        Assert.Equal(Print(whole), Print(split));
        Assert.Equal(["a", "b", "c"], split.ToModule("test").Units.Select(u => u.Name));
        Assert.Equal(["module"], whole.ToModule("test").Units.Select(u => u.Name));
        Assert.Equal(["module", "a"], Units(w => { w.Line("x"); w.StartUnit("a"); w.Line("y"); }));

        static string[] Units(System.Action<CodeWriter> write)
        {
            var w = new CodeWriter();
            write(w);
            return [.. w.ToModule("test").Units.Select(u => u.Name)];
        }
    }

    /// <summary>kb/Work PB6902: a nested recording holds what its action wrote, apart from the unit, and a declared type is printed by the unit that declared it, after its
    /// recording, in the order the units were written.</summary>
    [Fact]
    public void ANestedRecording_IsNotTheUnits_AndADeclaredTypePrintsAfterItsUnit()
    {
        var w = new CodeWriter();
        w.StartUnit("first");
        w.Line("// first;");
        var run = w.OpenMembers();
        using (w.Block("public void M()")) w.Line("return;");
        Assert.Throws<InvalidOperationException>(() => w.StartUnit("inside"));
        var inner = w.OpenMembers();
        Assert.Throws<InvalidOperationException>(() => run.Close());   // innermost first
        Assert.Empty(inner.Close());
        var door = Assert.IsType<UnconvertedMembers>(Assert.Single(run.Close()));
        Assert.Throws<InvalidOperationException>(() => run.Close());
        var b = new EmitBuilder();
        using (b.Family(EmitFamily.ProgramShell))
            w.Declare(b.Stamp(new TypeDecl("C", TypeDeclKind.SealedClass, Visibility.Internal, [], [door], [])));
        w.StartUnit("second");
        w.Line("// second;");
        var module = w.ToModule("M");
        Assert.Equal("C", Assert.Single(module.Declaration.Types).Name);
        Assert.Equal("C", Assert.Single(module.Units[0].Types));
        Assert.True(module.Units[1].Types.IsDefault);
        Assert.Equal(EmitFamily.Unconverted, door.Origin);
        Assert.Equal("// first;\ninternal sealed class C\n{\n    public void M()\n    {\n        return;\n    }\n}\n// second;\n", Print(w));
    }

    /// <summary>kb/Work PB6939: a run of members holds the member nodes written into it where they were written; the text between two of them is a door, unless it is only
    /// blank lines before a member, which become that member's trivia; a member cannot stand in a run of statements.</summary>
    [Fact]
    public void AMemberRun_SplitsAtItsMemberNodes_AndBlankLinesBeforeOneAreItsTrivia()
    {
        var w = new CodeWriter();
        w.StartUnit("u");
        var run = w.OpenMembers();
        var b = new EmitBuilder();
        FieldDecl Field(string name)
        {
            using (b.Family(EmitFamily.ProgramShell)) return b.Stamp(new FieldDecl(name, new PrimitiveType(Primitive.Boolean), Nullability.Oblivious, false, false, Visibility.Private, []));
        }
        w.Line("private int a;");
        w.Member(Field("b"));
        w.Line();
        w.Line();
        w.Member(Field("c"));
        w.Line();
        var statements = w.OpenStatements();
        Assert.Throws<InvalidOperationException>(() => w.Member(Field("d")));
        statements.Close();
        var members = run.Close();
        Assert.Collection(members,
            m => Assert.Equal("private int a;", Assert.Single(Assert.IsType<UnconvertedMembers>(m).Recording).Text),
            m => Assert.Equal(("b", 0), (Assert.IsType<FieldDecl>(m).Name, m.BlankLinesBefore)),
            m => Assert.Equal(("c", 2), (Assert.IsType<FieldDecl>(m).Name, m.BlankLinesBefore)),
            m => Assert.Equal(RecordedKind.Line, Assert.Single(Assert.IsType<UnconvertedMembers>(m).Recording).Kind));   // a blank line no member follows stays text
    }

    [Fact]
    public void ACapturedText_IsReturnedAtIndentZero_AndIsNotRecorded()
    {
        var w = new CodeWriter();
        w.Indent();
        w.Line("before;");
        string captured = w.CaptureText(() =>
        {
            w.Line("a;");
            using (w.Block("if (x)")) w.Line("b;");
            w.Indent();                    // the capture's own indentation: restored at its end
        });
        w.Line("after;");
        Assert.Equal("a;\nif (x)\n{\n    b;\n}\n", captured);
        Assert.Equal("    before;\n    after;\n", Print(w));
    }

    [Fact]
    public void ANestedCapture_HasItsOwnText_AndTheOuterContinuesAtItsOwnIndent()
    {
        var w = new CodeWriter();
        string inner = "";
        string outer = w.CaptureText(() =>
        {
            w.Indent();
            w.Line("o1;");
            inner = w.CaptureText(() => w.Line("i1;"));
            w.Line("o2;");
        });
        Assert.Equal("i1;\n", inner);
        Assert.Equal("    o1;\n    o2;\n", outer);
        Assert.Equal("", Print(w));
    }

    [Fact]
    public void ADeferredBlock_IsWrittenOnlyWhenALineOfCodeIsWrittenInsideIt()
    {
        var w = new CodeWriter();
        using (var unused = w.DeferBlock("try"))
            Assert.False(unused.Opened);
        Assert.Equal("", Print(w));

        var v = new CodeWriter();
        using (var used = v.DeferBlock("try"))
        {
            Assert.False(used.Opened);
            v.Line("x;");
            Assert.True(used.Opened);
        }
        Assert.Equal("try\n{\n    x;\n}\n", Print(v));
    }

    [Fact]
    public void ASuspendedDeferredBlock_DoesNotOpen_AndTheOuterOnesOpenInOrder()
    {
        var w = new CodeWriter();
        using (var outer = w.DeferBlock("try"))
        using (var inner = w.DeferBlock("lock (g)"))
        {
            using (inner.Suspend()) Assert.False(inner.Opened);
            Assert.False(outer.Opened);
            using (inner.Suspend()) w.Line("a;");
            Assert.True(outer.Opened);    // the enclosing block opens for code written inside its inner block's suspended stretch
            Assert.False(inner.Opened);
            w.Line("b;");
            Assert.True(inner.Opened);
        }
        Assert.Equal("try\n{\n    a;\n    lock (g)\n    {\n        b;\n    }\n}\n", Print(w));
    }

    [Fact]
    public void ANodeAtTheSameSpan_MapsNothingOfItsOwn_AndANodeWithNoSpanMapsNothing()
    {
        var span = new StatementSpan("a.cob", 3, 8, 3, 20, 12);
        var w = new CodeWriter();
        using (w.MapStatement(span))
        {
            using (w.MapStatement(span)) w.Line("F();");
            using (w.MapStatement(null)) w.Line("G();");
        }
        var kinds = w.ToModule("test").Units.SelectMany(u => ((WiseOwl.Cobol.Lowering.Tree.UnconvertedStatements)u.Body).Recording).Select(o => o.Kind).ToList();
        Assert.Equal([RecordedKind.BeginStatement, RecordedKind.Line, RecordedKind.Line, RecordedKind.EndStatement], kinds);
    }

    [Fact]
    public void AMappedStatement_IsPrintedWithItsLineDirective()
    {
        var span = new StatementSpan("a.cob", 3, 8, 3, 20, 12);
        var w = new CodeWriter();
        w.Line("// header");
        w.HideUnmappedLines(null);
        using (w.Block("class C"))
        using (w.Block("void M()"))
        using (w.MapStatement(span))
            w.Line("F();");
        string text = Print(w);
        Assert.StartsWith("// header\n#line hidden\n", text);
        Assert.Contains("#line (3, 8) - (3, 19) ", text);
        Assert.EndsWith("}\n", text);
        Assert.DoesNotContain("#line", w.ToString());   // the recorder's plain text carries no directive: the printer writes them
    }
}
