// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The guards that stand in front of a form the compiler has not built and that no source program is known to reach
/// (<c>DiagnosticCoverageDriftTests.NoSuiteTest</c>), each asked directly: it reports, with the severity its reader depends on. A
/// guard that says nothing would compile a program that aborts, or answers wrongly, when it runs.</summary>
public sealed class UnreachedGuardTests
{
    private static EditionContext Edition() => new(EditionInfo.Of(2023));

    [Fact]
    public void UnmappedUsageKeyword_IsAnError()
    {
        var edition = Edition();
        UsageKeywords.ParseUsage("NO-SUCH-USAGE", edition, "data item 'T'");
        Assert.Contains("COBOL0899", Assert.Single(edition.Diagnostics));
    }

    /// <summary>A position whose caller has no node that can carry a deferral reports the deferred reference as an error, so the
    /// null it answers always means "reported".</summary>
    [Fact]
    public void DeferredReference_WhereAPlaceIsNeeded_IsAnError()
    {
        foreach (var shape in Enum.GetValues<DeferredShape>())
        {
            var edition = Edition();
            Assert.Null(RefResolution.Deferred(shape, "T(N)").PlaceOrReported(edition));
            string error = Assert.Single(edition.Diagnostics);
            Assert.Contains("COBOL0899", error);
            Assert.Contains("T(N)", error);
        }
    }

    /// <summary>A deferral is a warning, never an error (the source is not at fault), and the statement it announces is the
    /// run-time refusal, at the position the statement was written.</summary>
    [Fact]
    public void UnbuiltOperand_IsAWarning_AndTheStatementBecomesTheDeferral()
    {
        var edition = Edition();
        BoundStatement statement = new BoundNop { At = new DiagnosticCursor(12, 8) };
        var deferral = StatementBinder.Deferral(edition, statement, "a probe form");
        Assert.False(edition.HasErrors);
        Assert.Contains("COBOL1756", Assert.Single(edition.Warnings));
        Assert.Equal("a probe form", deferral.Feature);
        Assert.Equal(statement.At, deferral.At);
        Assert.Same(deferral, StatementBinder.Deferral(edition, deferral, deferral.Feature));
    }

    /// <summary>A VALIDATE operand that cannot be validated whole is an error: a validation of part of it would report as valid a
    /// record the standard calls invalid (§2023:14.9.50.4 GR7).</summary>
    [Fact]
    public void ValidateOperandNotBuilt_IsAnError()
    {
        var edition = Edition();
        ValidateBinder.Unbuilt(edition, "R", "a probe form");
        string error = Assert.Single(edition.Diagnostics);
        Assert.Contains("COBOL7363", error);
        Assert.Contains("§2023:14.9.50.4 GR7", error);
    }

    /// <summary>A BASED record with an item the shared byte cell cannot carry is an error at the entry, not a record without a data
    /// address that fails at its first reference. No entry describes such an item, so one is made here: an item of
    /// category numeric and usage BIT, which no rule admits together.</summary>
    [Fact]
    public void BasedRecordWithoutAByteImage_IsAnError()
    {
        var edition = Edition();
        string dir = ScratchDirectory.Create("WiseOwlCobol_Guard_");
        try
        {
            string path = Path.Combine(dir, "guard.cob");
            File.WriteAllText(path, """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. T.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 B BASED.
                   05 L PIC X(4).
                PROCEDURE DIVISION.
                MAIN-PARA.
                    STOP RUN.
                """);
            var parsed = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) }).Parse(path, parsed).Tree;
            Assert.False(parsed.HasErrors, string.Join("\n", parsed.Diagnostics));
            var program = tree!.programUnit().First();
            var data = new DataBinder(edition);
            data.Bind(program);
            Assert.False(edition.HasErrors, string.Join("\n", edition.Diagnostics));

            var item = data.State.Forest.ItemNamed("L");
            item.Pic = item.Pic! with { Category = PicCategory.Numeric, Usage = Usage.Bit };
            new PtrBindBasedAndAddressablesPass(program).Run(data);
            string error = Assert.Single(edition.Diagnostics);
            Assert.Contains("COBOL1695", error);
            Assert.Contains("'B'", error);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
