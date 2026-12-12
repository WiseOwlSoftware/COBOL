// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <b>The emitted size of a COBOL-85 arithmetic statement is what its dispositions need and no more.</b>
/// A statement without a SIZE ERROR phrase "continues" past a size error (§1985:VI.6.4.2 p3; the emitter's
/// <c>catchesEveryCondition</c>), so nothing reads its outcome: it is each receiver's own try and two catches. The statement's flag
/// (<c>bool __sizeErrN</c>) exists only where a store consults it (a REMAINDER store, a SIZE ERROR phrase), and its outer try only
/// where something is evaluated outside a receiver's own try (a materialized initial evaluation, ISO §2023:14.7.7 GR4 and NOTE 3).
/// These pins read the GENERATED C# of both arms of each choice side by side, so a fix that dropped the flag or the outer try
/// everywhere (a wrong answer for the statement that reads it) fails as surely as one that restored them everywhere.
/// </summary>
public sealed class ArithmeticEmittedShapeDriftTests
{
    private const string EmptyCatch = "catch (CobolSizeError) { }";

    private static string Program(string statement) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SHAPEPROBE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC 99 VALUE 5.
               01 B PIC 99 VALUE 6.
               01 C PIC 99 VALUE 7.
               01 Q PIC 99 VALUE 0.
               01 R PIC 99 VALUE 0.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   {statement}
                   STOP RUN.
        """;

    /// <summary>The common statement: one receiver, no phrase. Each of its evaluations is inside the receiver's own try, so the
    /// whole of it is that try and its two catches: no flag, no outer try.</summary>
    [Fact]
    public void OneReceiverWithoutAPhrase_IsOneTryAndTwoCatches_AndNoFlag()
    {
        string cs = Emit85(Program("ADD A TO B."));
        Assert.DoesNotContain("__sizeErr", cs);
        Assert.Equal(1, Count(cs, EmptyCatch));
        Assert.Equal(1, Count(cs, "catch (global::System.OverflowException) { }"));
    }

    /// <summary>The control of the one above: with several receivers the initial evaluation is materialized (a line outside any
    /// receiver's try), so the statement still carries its outer try (§2023:14.7.7 GR4a): a raise there ends the statement.</summary>
    [Fact]
    public void SeveralReceivers_KeepTheOuterTry_ThatTheMaterializedEvaluationNeeds()
    {
        string cs = Emit85(Program("ADD A TO B C."));
        Assert.DoesNotContain("__sizeErr", cs);
        Assert.Equal(3, Count(cs, EmptyCatch));   // two receivers' own, and the outer
        int snapshot = cs.IndexOf("Int128 __ie", StringComparison.Ordinal);
        int outerTry = cs.LastIndexOf("try", snapshot, StringComparison.Ordinal);
        Assert.True(snapshot > 0 && outerTry > 0, "the materialized initial evaluation is emitted");
        Assert.DoesNotContain("catch", cs[outerTry..snapshot]);   // no try before it has closed: the evaluation stands inside the statement's outer try
    }

    /// <summary>A SIZE ERROR phrase reads the flag (the imperative runs when it is set), so the statement keeps it.</summary>
    [Fact]
    public void ASizeErrorPhrase_KeepsTheFlag()
    {
        string cs = Emit85(Program("ADD A TO B ON SIZE ERROR DISPLAY \"E\" END-ADD."));
        Assert.Contains("bool __sizeErr0 = false;", cs);
        Assert.Contains("__sizeErr0 = true;", cs);
    }

    /// <summary>DIVIDE ... REMAINDER stores the remainder only "if the size error condition is not raised" (§2023:14.9.12.4 GR6c),
    /// so its statement reads the flag whatever phrase it has.</summary>
    [Fact]
    public void DivideRemainder_KeepsTheFlag_ItsRemainderStoreReads()
    {
        string cs = Emit85(Program("DIVIDE A BY B GIVING Q REMAINDER R."));
        Assert.Contains("bool __sizeErr0 = false;", cs);
        Assert.Contains("if (!__sizeErr0)", cs);
    }

    private static int Count(string text, string needle)
    {
        int n = 0;
        for (int at = text.IndexOf(needle, StringComparison.Ordinal); at >= 0; at = text.IndexOf(needle, at + needle.Length, StringComparison.Ordinal)) n++;
        return n;
    }

    private static string Emit85(string source)
    {
        string path = Path.Combine(Path.GetTempPath(), $"arithshape_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, DialectLevel = 85 });
            var parsed = frontend.Parse(path, diags);
            var tree = parsed.Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(85);
            var bound = new BinderDriver().Bind(tree!, edition, parsed.Directives);
            Assert.False(edition.HasErrors, string.Join("\n", edition.Diagnostics));
            return RoslynBackend.Render(bound, "SHAPEPROBE");
        }
        finally { FileHarness.TryDelete(path); }
    }
}
