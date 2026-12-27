// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// kb/Work PB6379: an invocation through a formal-typed receiver of a parameterized class selects its method in each expansion, so the binder
/// asks only the rules that do not read the method, among them that each identifier argument resolves: an undefined name is §2023:8.4.2.2.3
/// SR1's refusal in every expansion. §2023:8.4.3.4.4 GR1 makes the inline form's arguments those of an INVOKE statement, so
/// <c>X :: "M" (NO-SUCH-NAME)</c> is refused exactly as <c>INVOKE X "M" USING NO-SUCH-NAME</c> is. The inline reader never reduced a sole
/// identifier argument, so the inline form was accepted with no diagnostic.
/// </summary>
public sealed class InlineInvocationArgumentResolutionTests
{
    private static string Source(string statement) => string.Join("\n",
        "       IDENTIFICATION DIVISION.",
        "       CLASS-ID. NPB6379 USING T.",
        "       ENVIRONMENT DIVISION.",
        "       CONFIGURATION SECTION.",
        "       REPOSITORY.",
        "           CLASS T.",
        "       OBJECT.",
        "       PROCEDURE DIVISION.",
        "       METHOD-ID. PUT.",
        "       DATA DIVISION.",
        "       LOCAL-STORAGE SECTION.",
        "       01 W PIC X(8).",
        "       LINKAGE SECTION.",
        "       01 X USAGE OBJECT REFERENCE T.",
        "       PROCEDURE DIVISION USING X.",
        "           " + statement + ".",
        "       END METHOD PUT.",
        "       END OBJECT.",
        "       END CLASS NPB6379.");

    [Theory]
    [InlineData("INVOKE X \"M\" USING NO-SUCH-NAME")]
    [InlineData("MOVE X :: \"M\" (NO-SUCH-NAME) TO W")]
    public void AnUndefinedIdentifierArgument_ThroughAFormalTypedReceiver_IsRefused(string statement)
    {
        var errors = Bind(Source(statement)).Where(d => d.Contains("error", StringComparison.OrdinalIgnoreCase)).ToList();
        var error = Assert.Single(errors);
        Assert.Contains("COBOL1639", error, StringComparison.Ordinal);
        Assert.Contains("NO-SUCH-NAME", error, StringComparison.Ordinal);
    }

    private static IReadOnlyList<string> Bind(string source, int dialect = 2023)
    {
        string path = Path.Combine(Path.GetTempPath(), $"pb6379_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(dialect) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(EditionInfo.Of(dialect));
            new CompilationGroupBinder().Bind(tree!, edition);
            return [.. edition.Diagnostics.Select(d => d.ToString())];
        }
        finally { FileHarness.TryDelete(path); }
    }
}
