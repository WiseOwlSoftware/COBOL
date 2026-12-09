// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ISO §2023:7.3.25.3 SR2 — "Exception-name-1 shall be one of the exception names listed in 14.6.13.1, Exception
/// conditions" — is a syntax rule of the <c>&gt;&gt;TURN</c> directive, so it is asked by the directive stage, once, for
/// a COMPILED line (<see cref="TurnDirectiveProcessor.Process"/>) and an OMITTED-branch line
/// (<see cref="TurnDirectiveProcessor.CheckOperand"/>, §2023:7.2.1) alike (kb/Work PB2740). The binder fold used to be the
/// rule's only home and reads compiled events alone, so an omitted branch compiled clean.
/// </summary>
public sealed class TurnDirectiveExceptionNameTests
{
    private static readonly SourceLocation Loc = new("t.cob", 0, 0, 0);

    private static List<string> Compiled(string operand, int dialectLevel, out IReadOnlyList<(string Ec, string? File)> names)
    {
        var bag = new DiagnosticBag();
        var events = TurnDirectiveProcessor.Process(DirectiveLines.Read(">>TURN " + operand + "\n"), dialectLevel, bag, "t.cob");
        names = events.Count == 0 ? [] : events.Single().Names;
        return [.. bag.Diagnostics.Select(d => d.Code)];
    }

    private static List<string> Omitted(string operand, int dialectLevel)
    {
        var bag = new DiagnosticBag();
        TurnDirectiveProcessor.CheckOperand(operand, dialectLevel, bag, Loc);
        return [.. bag.Diagnostics.Select(d => d.Code)];
    }

    [Theory]   // SR2: unknown name, the EC-IMP- family this implementation does not define, a 2023-only family at 2002/2014
    [InlineData("EC-NOSUCH CHECKING ON", 2023, "COBOL0711")]
    [InlineData("EC-IMP-WIBBLE CHECKING ON", 2023, "COBOL0711")]
    [InlineData("EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON", 2002, "COBOL0878")]
    [InlineData("EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON", 2014, "COBOL0878")]
    [InlineData("EC-SIZE EC-NOSUCH CHECKING OFF", 2023, "COBOL0711")]
    public void CompiledAndOmitted_ReportTheSameSr2Diagnostic(string operand, int dialectLevel, string code)
    {
        Assert.Equal([code], Compiled(operand, dialectLevel, out _));
        Assert.Equal([code], Omitted(operand, dialectLevel));
    }

    /// <summary>A name ending on a hyphen is two faults, each its own rule: it is no COBOL word (§2023:8.3.2.1: "The hyphen or
    /// underscore shall not appear as the first or last character in such words", COBOL2773, asked of every directive-carried
    /// word by <c>CobolWordRule.DirectiveWordViolations</c>, kb/Work PB4234) and, spelled so, no exception name (SR2, COBOL0711).</summary>
    [Fact]
    public void ANameEndingOnAHyphen_IsNoWord_AndNoExceptionName_InBothStages()
    {
        string[] expected = ["COBOL2773", "COBOL0711"];
        Assert.Equal(expected, Compiled("EC-USER-BAD- CHECKING ON", 2023, out _));
        Assert.Equal(expected, Omitted("EC-USER-BAD- CHECKING ON", 2023));
    }

    [Theory]   // a name the edition has is accepted by both, including the open EC-USER- family and an EC-I-O file-name
    [InlineData("EC-ALL CHECKING ON", 2002)]
    [InlineData("EC-USER-MINE CHECKING ON", 2002)]
    [InlineData("EC-I-O-AT-END F1 CHECKING ON WITH LOCATION", 2002)]
    [InlineData("ec-size CHECKING OFF", 2014)]
    [InlineData("EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON", 2023)]
    public void CompiledAndOmitted_AcceptANameTheEditionHas(string operand, int dialectLevel)
    {
        Assert.Empty(Compiled(operand, dialectLevel, out _));
        Assert.Empty(Omitted(operand, dialectLevel));
    }

    [Fact]   // the event carries only the resolved names, in the catalog's spelling; the refused one contributes no toggle
    public void RefusedName_ContributesNoToggle_AndTheOthersStay()
    {
        var codes = Compiled("ec-size EC-NOSUCH EC-ALL CHECKING ON", 2023, out var names);
        Assert.Equal(["COBOL0711"], codes);
        Assert.Equal(["EC-SIZE", "EC-ALL"], names.Select(n => n.Ec));
    }

    [Fact]   // every name refused: SR2 says so once, and the directive is not ALSO called malformed (COBOL0718)
    public void EveryNameRefused_IsNotAlsoMalformed()
    {
        Assert.Equal(["COBOL0711"], Compiled("EC-NOSUCH CHECKING ON", 2023, out var names));
        Assert.Empty(names);
        Assert.Equal(["COBOL0711", "COBOL0711"], Compiled("EC-NOSUCH EC-OTHER CHECKING ON", 2023, out _));
    }

    [Theory]   // kb/Work PB5725: §2002:7.2.19.2 SR3 and §2014:7.3.20.2 SR3 refuse a repeated exception-NAME; SR4 a repeated file-name
    [InlineData("EC-I-O F1 EC-I-O F2 CHECKING ON", 2002, new[] { "COBOL0718" })]
    [InlineData("EC-I-O F1 EC-I-O F2 CHECKING ON", 2014, new[] { "COBOL0718" })]
    [InlineData("EC-SIZE EC-SIZE CHECKING ON", 2002, new[] { "COBOL0718" })]
    [InlineData("ec-size EC-SIZE CHECKING ON", 2014, new[] { "COBOL0718" })]
    [InlineData("EC-I-O F1 F1 CHECKING ON", 2002, new[] { "COBOL0718" })]
    [InlineData("EC-I-O F1 EC-I-O F1 CHECKING ON", 2002, new[] { "COBOL0718" })]
    [InlineData("EC-I-O F1 EC-SIZE EC-I-O-AT-END F1 CHECKING ON", 2002, new string[0])]
    public void BelowTheCombinationRule_ARepeatedExceptionNameIsRefused(string operand, int dialectLevel, string[] codes)
    {
        Assert.Equal(codes, Compiled(operand, dialectLevel, out _));
        Assert.Equal(codes, Omitted(operand, dialectLevel));
    }

    [Theory]   // §2023:7.3.25.3 SR3 refuses only a repeated name-and-file combination
    [InlineData("EC-I-O F1 EC-I-O F2 CHECKING ON", new string[0])]
    [InlineData("EC-I-O F1 EC-I-O F1 CHECKING ON", new[] { "COBOL0718" })]
    [InlineData("EC-SIZE EC-SIZE CHECKING ON", new[] { "COBOL0718" })]
    public void From2023_OnlyARepeatedCombinationIsRefused(string operand, string[] codes)
    {
        Assert.Equal(codes, Compiled(operand, 2023, out _));
        Assert.Equal(codes, Omitted(operand, 2023));
    }

    [Fact]   // below COBOL-2002 the directive itself is the refusal (COBOL0900); the name window adds nothing
    public void Below2002_TheNameWindowAddsNoSecondDiagnostic()
    {
        Assert.DoesNotContain("COBOL0878", Compiled("EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON", 85, out _));
        Assert.DoesNotContain("COBOL0878", Omitted("EC-SIZE CHECKING ON", 85));
    }

    /// <summary>kb/Work PB6175: below COBOL-2002 the repetition rules add no second diagnostic either (they printed an empty
    /// citation, "()", at --std 85), and from 2002 each cites its own edition's rule: SR3 of 2002 and 2014 refuses a repeated
    /// exception-name, 2023's SR3 a repeated exception-name/file-name combination.</summary>
    [Theory]
    [InlineData("EC-SIZE EC-SIZE CHECKING ON", 85, null)]
    [InlineData("EC-I-O F1 EC-I-O F1 CHECKING ON", 85, null)]
    [InlineData("EC-SIZE EC-SIZE CHECKING ON", 2002, "(ISO §2002:7.2.19.2 SR3)")]
    [InlineData("EC-SIZE EC-SIZE CHECKING ON", 2014, "(ISO §2014:7.3.20.2 SR3)")]
    [InlineData("EC-SIZE EC-SIZE CHECKING ON", 2023, "(ISO §2023:7.3.25.3 SR3)")]
    [InlineData("EC-I-O F1 F1 CHECKING ON", 2002, "(ISO §2002:7.2.19.2 SR4)")]
    [InlineData("EC-I-O F1 F1 CHECKING ON", 2014, "(ISO §2014:7.3.20.2 SR4)")]
    public void TheRepetitionRules_CiteTheEditionsOwnRule_AndAreSilentBelow2002(string operand, int dialectLevel, string? citation)
    {
        foreach (bool omitted in new[] { false, true })
        {
            var bag = new DiagnosticBag();
            if (omitted) TurnDirectiveProcessor.CheckOperand(operand, dialectLevel, bag, Loc);
            else TurnDirectiveProcessor.Process(DirectiveLines.Read(">>TURN " + operand + "\n"), dialectLevel, bag, "t.cob");
            var repeated = bag.Diagnostics.Where(d => d.Message.Contains("more than once", StringComparison.Ordinal)).ToList();
            if (citation is null) Assert.Empty(repeated);
            else Assert.EndsWith(citation, Assert.Single(repeated).Message, StringComparison.Ordinal);
        }
    }
}
