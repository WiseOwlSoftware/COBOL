// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// THE LEFT PARENTHESIS AFTER A FUNCTION-NAME (ISO §2023:8.4.3.2.3 SR6, §2014:8.4.2.2.2 SR6, §2002:8.4.2.2.2 SR4): it is the function's
/// "if a function's definition permits arguments". After every other function it begins the next item of the list around it, and where no
/// list is around it, it is refused.
/// </summary>
public sealed class FunctionParenthesisTests
{
    /// <summary>The functions whose general format prints no arguments, by edition (clause 15's formats). EXCEPTION-FILE and
    /// EXCEPTION-FILE-N take a file-name from 2023 (§2023:15.28.2, §2023:15.29.2).</summary>
    public static TheoryData<int, string[]> WithoutArguments => new()
    {
        { 2002, ["CURRENT-DATE", "E", "EXCEPTION-FILE", "EXCEPTION-FILE-N", "EXCEPTION-LOCATION", "EXCEPTION-LOCATION-N", "EXCEPTION-STATEMENT", "EXCEPTION-STATUS", "PI", "WHEN-COMPILED"] },
        { 2014, ["CURRENT-DATE", "E", "EXCEPTION-FILE", "EXCEPTION-FILE-N", "EXCEPTION-LOCATION", "EXCEPTION-LOCATION-N", "EXCEPTION-STATEMENT", "EXCEPTION-STATUS", "PI", "SECONDS-PAST-MIDNIGHT", "WHEN-COMPILED"] },
        { 2023, ["CURRENT-DATE", "E", "EXCEPTION-LOCATION", "EXCEPTION-LOCATION-N", "EXCEPTION-STATEMENT", "EXCEPTION-STATUS", "PI", "SECONDS-PAST-MIDNIGHT", "WHEN-COMPILED"] },
    };

    [Theory]
    [MemberData(nameof(WithoutArguments))]
    public void AfterAFunctionThatPermitsNoArguments_TheParenthesisIsTheNextArgument(int year, string[] functions)
    {
        var edition = EditionInfo.Of(year);
        Assert.Equal(functions, IntrinsicCatalog.All.Where(sig => sig.IsDefinedAt(year)
            && !sig.PermitsArgumentsAt(edition)).Select(sig => sig.Name).Order(StringComparer.Ordinal));

        foreach (string name in functions)
        {
            Assert.True(IntrinsicCatalog.TryGet(name, out var sig));
            string pair = sig.Type switch { IntrinsicType.National => "PAIR-N", IntrinsicType.Alphanumeric => "PAIR-X", _ => "PAIR-9" };
            foreach (string word in new[] { "FUNCTION ", "" })
            {
                Assert.Empty(Errors($"MOVE FUNCTION {pair} ({word}{name} (A + 1)) TO N", year));
                Assert.Empty(Errors($"MOVE FUNCTION {pair} ({word}{name}, (A) * 2) TO N", year));
                // an empty list is the function's: the general format brackets the argument inside the parentheses
                Assert.Empty(Errors($"MOVE FUNCTION {pair} ({word}{name} () A) TO N", year));
                Assert.Empty(Errors($"MOVE FUNCTION {pair} ({word}{name} () (A)) TO N", year));
                // no list around it (EXCEPTION-FILE with an operand is COBOL 2023's form, and is refused as that)
                if (name.StartsWith("EXCEPTION-FILE", StringComparison.Ordinal))
                {
                    Assert.Contains(Errors($"MOVE {word}{name} (A) TO S", year), e => e.Contains("COBOL0900") && e.Contains("§2023:15.2"));
                    continue;
                }
                string alone = Assert.Single(Errors(sig.Type is IntrinsicType.National or IntrinsicType.Alphanumeric
                    ? $"MOVE {word}{name} (A) TO S" : $"COMPUTE N = {word}{name} (A)", year));
                Assert.Contains("COBOL1504", alone);
                Assert.Contains("definition permits no arguments", alone);
                Assert.Contains(year switch { 2002 => "§2002:8.4.2.2.2 SR4", 2014 => "§2014:8.4.2.2.2 SR6", _ => "§2023:8.4.3.2.3 SR6" }, alone);
            }
            // a parenthesis with a colon modifies the value, where the value has characters
            if (sig.Type is IntrinsicType.National or IntrinsicType.Alphanumeric)
                Assert.Empty(Errors($"MOVE FUNCTION {pair} (FUNCTION {name} (1:1) A) TO N", year));
        }
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AUserFunctionFollowsItsPrototype(int year)
    {
        Assert.Empty(Errors("MOVE FUNCTION PAIR-9 (NONE (A)) TO N", year));
        Assert.Empty(Errors("MOVE FUNCTION PAIR-9 (FUNCTION NONE (A) + 1) TO N", year));
        Assert.Empty(Errors("MOVE FUNCTION PAIR-9 (NONE () A) TO N", year));
        Assert.Empty(Errors("MOVE FUNCTION PAIR-9 (FUNCTION NONE () (A)) TO N", year));
        Assert.Contains("definition permits no arguments", Assert.Single(Errors("COMPUTE N = NONE (A)", year)));
        Assert.Contains("definition permits no arguments", Assert.Single(Errors("COMPUTE N = 1 + FUNCTION NONE (A)", year)));
        // its own: one argument each, so PAIR-9 lacks its second
        Assert.NotEmpty(Errors("MOVE FUNCTION PAIR-9 (ONE (A)) TO N", year));
        Assert.Empty(Errors("MOVE FUNCTION PAIR-9 (ONE (A) A) TO N", year));
    }

    private static List<string> Errors(string statement, int year)
    {
        string path = Path.Combine(Path.GetTempPath(), $"fnparen_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, Source(statement));
        try
        {
            var diagnostics = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(year) });
            var parsed = frontend.Parse(path, diagnostics);
            Assert.False(diagnostics.HasErrors, string.Join("\n", diagnostics.Diagnostics));
            var context = new EditionContext(EditionInfo.Of(year));
            new CompilationGroupBinder().Bind(parsed.Tree!, context, parsed.Directives);
            return [.. context.Diagnostics.Select(d => d.ToString()!)];
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static string Source(string statement) => $"""
        >>SOURCE FORMAT IS FREE
        {Function("NONE", "")}
        {Function("ONE", "01 X PIC 99.")}
        {Function("PAIR-9", "01 X PIC 99. 01 Y PIC 99.")}
        {Function("PAIR-X", "01 X PIC X ANY LENGTH. 01 Y PIC 99.")}
        {Function("PAIR-N", "01 X PIC N ANY LENGTH. 01 Y PIC 99.")}
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MAINP.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION NONE FUNCTION ONE FUNCTION PAIR-9 FUNCTION PAIR-X FUNCTION PAIR-N
            FUNCTION ALL INTRINSIC.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 99 VALUE 9.
        01 N PIC 99.
        01 S PIC N(40).
        PROCEDURE DIVISION.
        MAIN-P.
            {statement}
            STOP RUN.
        END PROGRAM MAINP.
        """;

    private static string Function(string name, string parameters) => $"""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. {name}.
        DATA DIVISION.
        LINKAGE SECTION.
        {parameters}
        01 R PIC 99.
        PROCEDURE DIVISION {(parameters.Length == 0 ? "" : parameters.Contains("01 Y") ? "USING X Y " : "USING X ")}RETURNING R.
        MAIN-P.
            MOVE 1 TO R
            GOBACK.
        END FUNCTION {name}.
        """;
}
