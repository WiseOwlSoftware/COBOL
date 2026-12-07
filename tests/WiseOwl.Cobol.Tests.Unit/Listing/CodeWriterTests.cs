// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Linq;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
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

    /// <summary>The printer's replay names every <see cref="RecordedKind"/> in a <c>switch</c> with no default (a hand throw arm over a closed
    /// enum is the shape kb/Work PB6169 forbids): a seventh kind must be named there, and this pin is the red that says so.</summary>
    [Fact]
    public void EveryRecordedKind_HasAReplayArm()
    {
        Assert.Equal(
            ["Indent", "Outdent", "Line", "HideUnmappedLines", "BeginStatement", "EndStatement"],
            System.Enum.GetNames<RecordedKind>());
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
