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
/// kb/Work PB6340: an INVOKE RETURNING operand the receiving chokepoint refuses draws that one diagnostic. Identifier-4 that names nothing is
/// §2023:8.4.2.2.3 SR1's undefined reference, which the resolver reports; through a typed receiver it drew a second error, COBOL0828 ("the receiving
/// identifier is not resolvable to storage"), which blamed §2023:14.8.3 conformance, and through a universal receiver COBOL0866, which blamed
/// §2023:14.9.23.3 SR6/SR7. Neither rule is broken by an undefined name. The NULL receiver and the standard-class arms already reported once.
/// </summary>
public sealed class InvokeReturningRefusalTests
{
    private static string Source(string receiver) => string.Join("\n",
        "       IDENTIFICATION DIVISION.",
        "       CLASS-ID. PB6340C INHERITS FROM BASE.",
        "       ENVIRONMENT DIVISION.",
        "       CONFIGURATION SECTION.",
        "       REPOSITORY.",
        "           CLASS BASE.",
        "       IDENTIFICATION DIVISION.",
        "       OBJECT.",
        "       PROCEDURE DIVISION.",
        "       METHOD-ID. GET-NAME.",
        "       DATA DIVISION.",
        "       LINKAGE SECTION.",
        "       01 R PIC X(8).",
        "       PROCEDURE DIVISION RETURNING R.",
        "           MOVE \"NAME\" TO R",
        "           GOBACK.",
        "       END METHOD GET-NAME.",
        "       END OBJECT.",
        "       END CLASS PB6340C.",
        "       IDENTIFICATION DIVISION.",
        "       PROGRAM-ID. PB6340P.",
        "       ENVIRONMENT DIVISION.",
        "       CONFIGURATION SECTION.",
        "       REPOSITORY.",
        "           CLASS PB6340C.",
        "       DATA DIVISION.",
        "       WORKING-STORAGE SECTION.",
        "       01 O USAGE OBJECT REFERENCE PB6340C.",
        "       01 U USAGE OBJECT REFERENCE.",
        "       PROCEDURE DIVISION.",
        "           INVOKE PB6340C \"NEW\" RETURNING O",
        "           SET U TO O",
        $"           INVOKE {receiver} \"GET-NAME\" RETURNING NO-SUCH-ITEM",
        "           STOP RUN.",
        "       END PROGRAM PB6340P.");

    [Theory]
    [InlineData("O", "COBOL0828")]   // a typed receiver: InvokeArgumentNotConforming
    [InlineData("U", "COBOL0866")]   // a universal receiver: InvokeUniversalReferenceRule
    public void AnUndefinedReturningOperand_DrawsOneDiagnostic_TheResolvers(string receiver, string secondCode)
    {
        var errors = Bind(Source(receiver)).Where(d => d.Contains("error", StringComparison.OrdinalIgnoreCase)).ToList();
        var error = Assert.Single(errors);
        Assert.Contains("NO-SUCH-ITEM", error, StringComparison.Ordinal);
        Assert.DoesNotContain(secondCode, error, StringComparison.Ordinal);
    }

    private static IReadOnlyList<string> Bind(string source, int dialect = 2023)
    {
        string path = Path.Combine(Path.GetTempPath(), $"pb6340_{Guid.NewGuid():N}.cob");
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
