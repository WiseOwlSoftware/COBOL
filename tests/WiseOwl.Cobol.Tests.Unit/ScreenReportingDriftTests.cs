// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A TOKEN SCREEN'S CODE TRAVELS AS DATA. The screens yield <see cref="ScreenViolation"/> and the
/// listener reports it through <see cref="CobolErrorListener.Report(ScreenViolation)"/>. The <c>[COBOLxxxx]</c> message
/// prefix exists only because <c>CobolErrorStrategy</c> reaches a listener through ANTLR's string message; no other
/// front-end file writes one, and nothing forges a syntax error by calling <c>SyntaxError</c> itself.
/// </summary>
public sealed class ScreenReportingDriftTests
{
    /// <summary>The cascade cap is the parse's: a listener gives one notice (COBOL0314) for all the parse's syntax errors past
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
        Assert.Equal(CobolErrorListener.MaxErrors + 1, parse.Diagnostics.Count);
        Assert.Equal("COBOL0314", parse.Diagnostics[^1].Code);
        Assert.Equal(written, screens.Diagnostics.Count);
        Assert.All(screens.Diagnostics, d => Assert.Equal("COBOL2419", d.Code));
    }
}
