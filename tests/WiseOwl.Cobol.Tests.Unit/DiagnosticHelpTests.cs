// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <c>cobol --explain CODE</c> prints the code's reference page, and every diagnostic line the command prints carries the page's
/// address (<see cref="DiagnosticHelp"/>; DESIGN-USER-DOCUMENTATION section 4.5). The pages are the resources the CLI embeds from
/// <c>docs/manual/reference/diagnostics/</c>; these tests read them through the CLI, never the Markdown files.
/// </summary>
public sealed class DiagnosticHelpTests
{
    private static (int Exit, string Out, string Err) Explain(params string[] args)
    {
        using var output = new StringWriter { NewLine = "\n" };
        using var error = new StringWriter { NewLine = "\n" };
        int exit = DiagnosticHelp.BuildParser(output, error).Parse(args).Invoke();
        return (exit, output.ToString(), error.ToString());
    }

    [Fact]
    public void Explain_PrintsTheCodesPage_AndItsAddress()
    {
        var (exit, output, error) = Explain("--explain", "COBOL0809");
        Assert.Equal(0, exit);
        Assert.Equal("", error);
        Assert.StartsWith("COBOL0809\n", output);
        Assert.Contains("A MOVE operand is of class index, message-tag, object or pointer.", output);
        Assert.Contains("Online: https://www.wiseowlsoftware.com/cobol/docs/next/reference/diagnostics/cobol0809/", output);
        // the page's machinery is not the reader's: no writer markers, no frontmatter, no link targets
        Assert.DoesNotContain("<!--", output);
        Assert.DoesNotContain("---\n", output);
        Assert.DoesNotContain("](", output);
    }

    [Theory]
    [InlineData("cobol0809")]
    [InlineData("809")]
    [InlineData("0809")]
    public void Explain_ReadsTheCode_CaseIgnored_AndABareNumberAsACobolCode(string written) =>
        Assert.Equal(0, Explain("--explain", written).Exit);

    [Theory]
    [InlineData("COBOL9999")]
    [InlineData("CS0103")]
    [InlineData("hello")]
    public void Explain_RefusesACodeWithNoPage_AsAUsageError(string written)
    {
        var (exit, output, error) = Explain("--explain", written);
        Assert.Equal(DiagnosticHelp.UsageExitCode, exit);
        Assert.Equal("", output);
        Assert.Contains($"'{written}' is not a WiseOwl COBOL diagnostic code", error);
    }

    [Fact]
    public void TheCommandLine_ChoosesExplain_ByItsFirstWord() =>
        Assert.Equal("Print the reference page of a WiseOwl COBOL diagnostic.",
            Program.Parse(["--explain", "COBOL0809"]).RootCommandResult.Command.Description);

    /// <summary>Every code a descriptor carries has its page in the build: the embedded page set is the facts' code set, so a new
    /// descriptor without a page (scripts/docs/ref_diagnostics.py --write not run) fails here.</summary>
    [Fact]
    public void EveryDiagnosticCode_HasAnEmbeddedPage() =>
        Assert.Equal(DiagnosticReferenceFactsTests.Expected().Keys.Order(StringComparer.Ordinal),
            DiagnosticHelp.Codes.Order(StringComparer.Ordinal));

    [Fact]
    public void APrintedDiagnosticLine_CarriesItsPagesAddress()
    {
        var located = new Diagnostic("COBOL0809", DiagnosticSeverity.Error, "A MOVE operand is of class index.",
            new SourceLocation("hello.cob", 0, 6, 11), default);
        var backend = new Diagnostic("CS0103", DiagnosticSeverity.Error, "The name 'x' does not exist.", null, default);
        var warning = new Diagnostic("COBOL0903", DiagnosticSeverity.Warning, "An obsolete element.", null, default);
        var result = new CompilerDriver.Result(CompilerDriver.Outcome.FrontendError, "hello.dll", null,
            [located.ToString(), backend.ToString(), "error: the source file could not be read"], [warning.ToString()])
        {
            Diagnostics = [located, backend, warning],
        };
        using var output = new StringWriter { NewLine = "\n" };
        using var error = new StringWriter { NewLine = "\n" };
        Program.Report(result, output, error);
        Assert.Equal(
            "  warning COBOL0903: An obsolete element. (https://www.wiseowlsoftware.com/cobol/docs/next/reference/diagnostics/cobol0903/)\n"
            + "  hello.cob(7,12): error COBOL0809: A MOVE operand is of class index. (https://www.wiseowlsoftware.com/cobol/docs/next/reference/diagnostics/cobol0809/)\n"
            + "  error CS0103: The name 'x' does not exist.\n"
            + "  error: the source file could not be read\n",
            error.ToString());
    }
}
