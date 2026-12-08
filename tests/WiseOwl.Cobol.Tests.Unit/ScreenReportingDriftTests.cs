// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A TOKEN SCREEN'S CODE TRAVELS AS DATA (kb/Work PB6254). The screens yield <see cref="ScreenViolation"/> and the
/// listener reports it through <see cref="CobolErrorListener.Report(ScreenViolation)"/>. The <c>[COBOLxxxx]</c> message
/// prefix exists only because <c>CobolErrorStrategy</c> reaches a listener through ANTLR's string message; no other
/// front-end file writes one, and nothing forges a syntax error by calling <c>SyntaxError</c> itself.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ScreenReportingDriftTests
{
    private static IEnumerable<(string File, string Text)> FrontendSources()
        => Directory.GetFiles(TestRepo.Src("WiseOwl.Cobol.Frontend"), "*.cs", SearchOption.AllDirectories)
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")
                        && !f.Contains($"{Path.DirectorySeparatorChar}Generated{Path.DirectorySeparatorChar}"))
            .Select(f => (Path.GetFileName(f), File.ReadAllText(f)));

    /// <summary>⛔ NO FRONT-END SOURCE SPELLS A DIAGNOSTIC CODE INTO A MESSAGE as a <c>[code]</c> prefix (kb/Work PB6461): the
    /// error strategy hands its code typed (<see cref="ParseError"/>, <see cref="CobolParserCoreBase.NotifyParseError"/>),
    /// and no listener parses one back out of a message.</summary>
    [Fact]
    public void NoFrontendSource_WritesACodePrefix()
    {
        var prefix = new Regex(@"\$""\[\{[^}]*\}\]|""\[COBOL\d{4}\]");
        var offenders = FrontendSources().Where(s => prefix.IsMatch(s.Text)).Select(s => s.File).ToList();
        Assert.True(offenders.Count == 0, $"a [code] message prefix: [{string.Join(",", offenders)}]");
    }

    /// <summary>The cascade cap is the parse's: a listener drops the parse's syntax errors past
    /// <see cref="CobolErrorListener.MaxErrors"/>, and reports every screen violation, each its own rule's (the 21st
    /// separator violation of a unit was dropped silently while the screens rode the syntax-error path).</summary>
    [Fact]
    public void TheCascadeCap_IsTheParsesOnly()
    {
        int written = CobolErrorListener.MaxErrors + 5;
        var parse = new Frontend.Diagnostics.DiagnosticBag();
        var parseListener = new CobolErrorListener(parse, "p.cob");
        var screens = new Frontend.Diagnostics.DiagnosticBag();
        var screenListener = new CobolErrorListener(screens, "p.cob");
        for (int i = 0; i < written; i++)
        {
            var token = new Antlr4.Runtime.CommonToken(CobolLexer.IDENTIFIER, "W") { Line = i + 1, Column = 7 };
            parseListener.ParseError(null!, token, new ParseError("COBOL0001", "cannot parse"));
            screenListener.Report(new ScreenViolation(token, Editions.Diagnostics.DiagnosticCatalog.PictureTrailingSymbolNotLast, "SR7"));
        }
        Assert.Equal(CobolErrorListener.MaxErrors, parse.Diagnostics.Count);
        Assert.Equal(written, screens.Diagnostics.Count);
        Assert.All(screens.Diagnostics, d => Assert.Equal("COBOL2419", d.Code));
    }

    /// <summary>No front-end file calls a listener's <c>SyntaxError</c> with no recognizer: a screen reports through
    /// <see cref="CobolErrorListener.Report(ScreenViolation)"/>.</summary>
    [Fact]
    public void NoFile_ForgesASyntaxError()
    {
        var forged = new Regex(@"\.SyntaxError\([^;]*null!");
        var offenders = FrontendSources().Where(s => forged.IsMatch(s.Text)).Select(s => s.File).ToList();
        Assert.True(offenders.Count == 0, $"a forged syntax error: [{string.Join(",", offenders)}]");
    }
}
