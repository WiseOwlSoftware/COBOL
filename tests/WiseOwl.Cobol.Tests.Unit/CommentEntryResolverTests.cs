// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// kb/Work PB4281 (docs/CONFORMANCE.md D-CE2): a COBOL-85 comment-entry paragraph is decided on the division the COMPILED
/// text stands in. The §2023:6.5 conversion runs before conditional compilation, COPY, REPLACE and the <c>&gt;&gt;COBOL-WORDS</c>
/// stage, so where its own reading of the division is not certain (a conditional group whose branches disagree, a
/// <c>&gt;&gt;COBOL-WORDS</c> directive) it CARRIES the candidate (<see cref="CommentEntryCarrier"/>) and
/// <see cref="CommentEntryResolver"/> decides it after those stages. These tests drive the stages in their order:
/// conversion, conditional compilation, resolver.
/// </summary>
public sealed class CommentEntryResolverTests
{
    /// <summary>The decision on a FREE-form <paramref name="source"/>: converted, conditional compilation applied, comment-entry
    /// candidates decided through <paramref name="words"/>.</summary>
    private static CommentEntryResolver.Resolution Resolved(string source, CobolWordsMap? words = null, DiagnosticBag? bag = null)
    {
        var gates = new ReferenceFormatDiagnostics(2023, true, bag ?? new DiagnosticBag());
        var converted = LogicalLineConverter.NormalizeToFreeFormMapped(source, gates, "t.cob",
            initialFixed: false, out _);
        string compiled = ConditionalCompilationProcessor.Process(converted.Text, LeftDirectives, dialectLevel: 2023, permissive: true);
        return CommentEntryResolver.Resolve(new MappedText(compiled, converted.Lines), words ?? CobolWordsMap.Empty, EditionInfo.Of(2023), gates);
    }

    /// <summary>The finished text of a FREE-form <paramref name="source"/> (see <see cref="Resolved"/>).</summary>
    private static string[] Finished(string source, CobolWordsMap? words = null, DiagnosticBag? bag = null)
        => Resolved(source, words, bag).Text.Text.Split('\n');

    private static readonly IReadOnlySet<string> LeftDirectives = WiseOwl.Cobol.Frontend.Pipeline.FrontendDriver.LeftDirectives;

    private static string[] Converted(string source, bool fixedForm = false)
        => LogicalLineConverter.NormalizeToFreeFormMapped(source, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob", initialFixed: fixedForm, out _).Text.Split('\n');

    [Fact] // the case the conversion is sure of is decided there, as before: agreeing branches leave no carrier
    public void AgreeingBranches_AreDecidedByTheConversion_NoCarrier()
    {
        string[] lines = Converted("ID DIVISION.\n>>IF X IS DEFINED\nPROGRAM-ID. P.\n>>ELSE\nPROGRAM-ID. P.\n>>END-IF\nAUTHOR. Pat O'Brien.\n");
        Assert.Equal("AUTHOR. .", lines[6]);
        Assert.DoesNotContain(lines, TextCarrier.CommentEntry.IsLine);
    }

    [Fact] // disagreeing branches: the conversion cannot tell, so it carries the candidate, its entry text with it
    public void DisagreeingBranches_CarryTheCandidate()
    {
        string[] lines = Converted("ID DIVISION.\n>>IF X IS DEFINED\nPROGRAM-ID. P.\n>>ELSE\nPROCEDURE DIVISION.\n>>END-IF\nAUTHOR. Pat O'Brien.\n");
        Assert.True(TextCarrier.CommentEntry.IsLine(lines[6]));
        var carried = CommentEntryCarrier.Decode(lines[6]);
        Assert.True(carried.IsHeader);
        Assert.False(carried.IsFixed);
        Assert.Equal("AUTHOR. Pat O'Brien.", carried.Line.Text);
        Assert.Equal(7, carried.Line.Number);
    }

    [Fact] // PB4281 item 1: the SELECTED branch enters the identification division, so the paragraph is a comment-entry
    public void SelectedBranchEnteringTheIdentificationDivision_MakesTheCandidateACommentEntry()
    {
        string[] lines = Finished(">>DEFINE X AS 1\nIDENTIFICATION DIVISION.\n>>IF X IS DEFINED\nPROGRAM-ID. P.\n>>ELSE\nPROCEDURE DIVISION.\n>>END-IF\n"
            + "AUTHOR. Pat O'Brien.\nPROCEDURE DIVISION.\n");
        Assert.Contains("AUTHOR. .", lines);            // the header, the apostrophe of the entry discarded
        Assert.DoesNotContain(lines, l => l.Contains("Brien", StringComparison.Ordinal));
    }

    [Fact] // … and the branch that leaves it makes the same words a paragraph of the program
    public void SelectedBranchLeavingTheIdentificationDivision_MakesTheCandidateAParagraph()
    {
        string[] lines = Finished("IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\n>>IF X IS DEFINED\nID DIVISION.\n>>ELSE\nPROCEDURE DIVISION.\n>>END-IF\n"
            + "REMARKS. DISPLAY \"HI\".\n");
        Assert.Contains("REMARKS. DISPLAY \"HI\".", lines);
        Assert.DoesNotContain(lines, TextCarrier.CommentEntry.IsLine);
    }

    [Fact] // PB4281 item 3: DIVISION respelled by >>COBOL-WORDS — the converter cannot read DIV, so it carries; the map decides
    public void RespelledDivisionWord_IsReadThroughTheWordMap()
    {
        const string source = ">>COBOL-WORDS EQUATE \"DIVISION\" WITH \"DIV\"\nIDENTIFICATION DIV.\nPROGRAM-ID. P.\nPROCEDURE DIV.\nREMARKS. DISPLAY \"HI\".\n";
        string[] converted = Converted(source);
        Assert.True(TextCarrier.CommentEntry.IsLine(converted[4]));
        var map = CobolWordsDirectiveProcessor.ReadRecorded(">>COBOL-WORDS EQUATE \"DIVISION\" WITH \"DIV\"\n")!;
        string[] lines = Finished(source, map);
        Assert.Contains("REMARKS. DISPLAY \"HI\".", lines);   // PROCEDURE DIV left the identification division
    }

    [Fact] // … and the same synonym keeps a real comment-entry a comment-entry
    public void RespelledDivisionWord_KeepsACommentEntryInTheIdentificationDivision()
    {
        const string source = ">>COBOL-WORDS EQUATE \"DIVISION\" WITH \"DIV\"\nIDENTIFICATION DIV.\nPROGRAM-ID. P.\nAUTHOR. Pat O'Brien.\nPROCEDURE DIV.\n";
        var map = CobolWordsDirectiveProcessor.ReadRecorded(">>COBOL-WORDS EQUATE \"DIVISION\" WITH \"DIV\"\n")!;
        string[] lines = Finished(source, map);
        Assert.Contains("AUTHOR. .", lines);
        Assert.DoesNotContain(lines, l => l.Contains("Brien", StringComparison.Ordinal));
    }

    /// <summary>The finished text of a FIXED-form <paramref name="source"/> (see <see cref="Finished"/>).</summary>
    private static (string[] Converted, string[] Lines, int ConvertedCount) FinishedFixed(string source)
    {
        var gates = new ReferenceFormatDiagnostics(85, true, new DiagnosticBag());
        var converted = LogicalLineConverter.NormalizeToFreeFormMapped(source, gates, "t.cob", initialFixed: true, out _);
        string compiled = ConditionalCompilationProcessor.Process(converted.Text, LeftDirectives, dialectLevel: 85, permissive: true);
        var resolved = CommentEntryResolver.Resolve(new MappedText(compiled, converted.Lines), CobolWordsMap.Empty, EditionInfo.Of(2023), gates);
        Assert.Equal(converted.Lines.Length, resolved.Text.Lines.Length);
        return (converted.Text.Split('\n'), resolved.Text.Text.Split('\n'), converted.Lines.Length);
    }

    private const string FixedGroup = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n       >>IF X IS DEFINED\n       ID DIVISION.\n"
        + "       >>ELSE\n       PROCEDURE DIVISION.\n       >>END-IF\n";

    [Fact] // a fixed-form candidate is a header and the Area-B lines of its entry (a continuation line included): decided together
    public void FixedFormCandidate_ThatIsACommentEntry_IsDiscardedWithItsEntry()
    {
        var (converted, lines, _) = FinishedFixed("       >>DEFINE X AS 1\n" + FixedGroup
            + "       AUTHOR. Pat O'Brien,\n           AND A \"SECOND LINE\n      -    OF IT.\n       INSTALLATION. SOMEWHERE.\n");
        Assert.Equal(5, converted.Count(TextCarrier.CommentEntry.IsLine));   // AUTHOR, its two further lines, INSTALLATION, and the blank line after the text's last newline
        Assert.Contains("AUTHOR. .", lines.Select(l => l.Trim()));
        Assert.Contains("INSTALLATION. .", lines.Select(l => l.Trim()));
        Assert.DoesNotContain(lines, l => l.Contains("Brien", StringComparison.Ordinal) || l.Contains("SECOND", StringComparison.Ordinal));
    }

    [Fact] // … and the same lines are the program's own where the division is none: converted as the ordinary lines they are
    public void FixedFormCandidate_ThatIsProgramText_IsConvertedLikeAnyOtherLine()
    {
        var (_, lines, _) = FinishedFixed(FixedGroup
            + "       REMARKS. DISPLAY \"A\".\n           DISPLAY \"B\"\n      -    .\n       INSTALLATION. DISPLAY \"C\".\n");
        string[] trimmed = [.. lines.Select(l => l.Trim())];
        Assert.Contains("REMARKS. DISPLAY \"A\".", trimmed);
        Assert.Contains("DISPLAY \"B\".", trimmed);   // the continuation line joined the line before it (§2023:6.5 GR6), its slot left empty
        Assert.Contains("INSTALLATION. DISPLAY \"C\".", trimmed);
        Assert.DoesNotContain(lines, TextCarrier.CommentEntry.IsLine);
    }

    [Fact] // a text with no carrier is the very text it was given
    public void NoCarrier_PassesThroughUntouched()
    {
        var text = MappedText.Identity("PROGRAM-ID. P.\nPROCEDURE DIVISION.\n", "t.cob");
        var resolved = CommentEntryResolver.Resolve(text, CobolWordsMap.Empty, EditionInfo.Of(2023), new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()));
        Assert.Same(text, resolved.Text);
        Assert.Null(resolved.ProgramText);
    }

    [Fact] // the carrier keeps a line's tab-expanded text and its column map, so a diagnostic names the column the user edits
    public void Carrier_RoundTripsALineAndItsColumnMap()
    {
        var physical = PhysicalLines.Read("\tAUTHOR. X\n", ccvsIndicators: false).Lines[0];
        Assert.NotNull(physical.Columns);
        var back = CommentEntryCarrier.Decode(CommentEntryCarrier.Encode(isHeader: true, isFixed: true, ccvsIndicators: true, inclusion: 12, physical));
        Assert.True(back.IsHeader);
        Assert.True(back.IsFixed);
        Assert.True(back.CcvsIndicators);
        Assert.Equal(12, back.Inclusion);
        Assert.Equal(physical.Text, back.Line.Text);
        Assert.Equal(physical.Number, back.Line.Number);
        for (int i = 0; i <= physical.Text.Length + 2; i++)
            Assert.Equal(PhysicalLine.ColumnOf(physical.Columns, i), PhysicalLine.ColumnOf(back.Line.Columns, i));
    }

    [Theory] // a stage that damaged a carrier broke the contract: the compilation stops, it does not guess
    [InlineData("*>")]
    [InlineData("HF00:x;;text")]
    [InlineData("XF00:1;;text")]
    [InlineData("HF07;;text")]   // no inclusion
    [InlineData("HF0:7;;text")]  // an empty inclusion
    [InlineData("HF00:7")]
    public void DamagedCarrier_Throws(string damage)
    {
        string line = TextCarrier.CommentEntry.Text + damage;
        var text = MappedText.Identity(line, "t.cob");
        Assert.Throws<InvalidOperationException>(() => CommentEntryResolver.Resolve(text, CobolWordsMap.Empty, EditionInfo.Of(2023), new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag())));
    }

    private const string ProgramTextCandidateSource =
        "IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\n>>IF X IS DEFINED\nID DIVISION.\n>>ELSE\nPROCEDURE DIVISION.\n>>END-IF\n"
        + "REMARKS. DISPLAY \"A\".\n";

    [Fact] // review finding R1-1: a candidate that is program text is NAMED, so the text stages run again and read it
    public void CandidateThatIsProgramText_IsNamedByItsPhysicalLine()
    {
        Assert.Equal(new CommentEntryPin("t.cob", CommentEntryPins.SourceText, 8), Resolved(ProgramTextCandidateSource).ProgramText);
        // ... and a candidate that is a comment-entry is not
        Assert.Null(Resolved(">>DEFINE X AS 1\n" + ProgramTextCandidateSource.Replace("REMARKS. DISPLAY \"A\".", "REMARKS. Pat O'Brien.", StringComparison.Ordinal)).ProgramText);
    }

    [Fact] // kb/Work PB4487: only the EARLIEST program-text candidate is named; the later ones were decided with it hidden
    public void OfTwoProgramTextCandidates_OnlyTheEarliestIsNamed()
    {
        var resolved = Resolved(ProgramTextCandidateSource + "INSTALLATION. DISPLAY \"B\".\n");
        Assert.Equal(new CommentEntryPin("t.cob", CommentEntryPins.SourceText, 8), resolved.ProgramText);
        Assert.Contains("INSTALLATION. DISPLAY \"B\".", resolved.Text.Text.Split('\n'));   // the later one is still written so the cursor reads on
        // ... and a comment-entry before it does not stop the earliest PROGRAM-TEXT candidate being named
        string entryFirst = "IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\n>>IF X IS DEFINED\nPROCEDURE DIVISION.\n>>END-IF\nAUTHOR. Pat O'Brien.\n"
            + ">>IF Y IS DEFINED\nID DIVISION.\n>>ELSE\nPROCEDURE DIVISION.\n>>END-IF\nREMARKS. DISPLAY \"A\".\n";
        var both = Resolved(entryFirst);
        Assert.Contains("AUTHOR. .", both.Text.Text.Split('\n'));   // the earlier candidate is a comment-entry …
        Assert.Equal(new CommentEntryPin("t.cob", CommentEntryPins.SourceText, 12), both.ProgramText);   // … and the later one is named
    }

    [Fact] // … and the run that follows reads the pinned candidate as the program text it is: no carrier, the stages see its words
    public void APinnedCandidate_IsConvertedAsProgramText_ByTheConverter()
    {
        var pin = new CommentEntryPin("t.cob", CommentEntryPins.SourceText, 8);
        var pins = CommentEntryPins.None.With(pin);
        Assert.NotSame(CommentEntryPins.None, pins);
        Assert.Throws<InvalidOperationException>(() => pins.With(pin));   // a pinned candidate is never named again: no silent loop
        string[] lines = LogicalLineConverter.NormalizeToFreeFormMapped(ProgramTextCandidateSource, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob",
            initialFixed: false, out _, pins: pins).Text.Split('\n');
        Assert.Equal("REMARKS. DISPLAY \"A\".", lines[7]);
        Assert.DoesNotContain(lines, TextCarrier.CommentEntry.IsLine);
        // a pin names a file as well as a line, and applies only where the division is not known
        string[] other = LogicalLineConverter.NormalizeToFreeFormMapped(ProgramTextCandidateSource, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "other.cob",
            initialFixed: false, out _, pins: pins).Text.Split('\n');
        Assert.True(TextCarrier.CommentEntry.IsLine(other[7]));
        string[] known = LogicalLineConverter.NormalizeToFreeFormMapped("IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nREMARKS. Pat O'Brien.\n", new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob",
            initialFixed: false, out _, pins: CommentEntryPins.None.With(pin with { Line = 3 })).Text.Split('\n');
        Assert.Equal("REMARKS. .", known[2]);   // a division it knows is not asked of a pin
    }

    [Fact] // kb/Work PB4487: a pin names the INCLUSION it was proved in; another inclusion of the same lines is carried and decided anew
    public void APin_AppliesToItsInclusionOnly()
    {
        var pins = CommentEntryPins.None.With(new CommentEntryPin("b.cpy", 2, 8));
        string[] pinned = LogicalLineConverter.NormalizeToFreeFormMapped(ProgramTextCandidateSource, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "b.cpy",
            initialFixed: false, out _, pins: pins, inclusion: 2).Text.Split('\n');
        Assert.Equal("REMARKS. DISPLAY \"A\".", pinned[7]);
        string[] another = LogicalLineConverter.NormalizeToFreeFormMapped(ProgramTextCandidateSource, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "b.cpy",
            initialFixed: false, out _, pins: pins, inclusion: 1).Text.Split('\n');
        Assert.True(TextCarrier.CommentEntry.IsLine(another[7]));
        Assert.Equal(1, CommentEntryCarrier.Decode(another[7]).Inclusion);   // the carrier names the inclusion it was read in
    }

    [Fact] // kb/Work PB4487: a library text two COPY statements bring in, decided differently by the two, is pinned in the inclusion that is program text
    public void ALineTwoInclusionsDecideDifferently_IsPinnedInTheInclusionThatIsProgramText()
    {
        string Carrier(int inclusion) => CommentEntryCarrier.Encode(isHeader: true, isFixed: false, ccvsIndicators: false, inclusion, new PhysicalLine(1, "REMARKS. X.", null));
        string text = "PROGRAM-ID. P.\n" + Carrier(1) + "\nPROCEDURE DIVISION.\n" + Carrier(2) + "\n";
        var origins = new LineOrigin[]
        {
            new(new SourceOrigin("t.cob", 1)), new(new SourceOrigin("b.cpy", 1)),
            new(new SourceOrigin("t.cob", 3)), new(new SourceOrigin("b.cpy", 1)), new(new SourceOrigin("t.cob", 5)),
        };
        var resolved = CommentEntryResolver.Resolve(new MappedText(text, origins), CobolWordsMap.Empty, EditionInfo.Of(2023), new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()));
        Assert.Equal(new CommentEntryPin("b.cpy", 2, 1), resolved.ProgramText);
        Assert.Equal("REMARKS. .", resolved.Text.Text.Split('\n')[1]);   // the first inclusion is a comment-entry
    }

    [Fact] // review finding R2-1: a candidate inside an OMITTED branch is never decided, yet its line is gated like any other
    public void FreeFormLineTooLong_InACandidateOfAnOmittedBranch_IsReported()
    {
        string source = "IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\n>>IF B IS DEFINED\nENVIRONMENT DIVISION.\n>>END-IF\n"
            + ">>IF C IS DEFINED\nAUTHOR. " + new string('X', 300) + "\n>>END-IF\nPROCEDURE DIVISION.\n";
        var bag = new DiagnosticBag();
        var resolved = Resolved(source, bag: bag);
        Assert.DoesNotContain(resolved.Text.Text.Split('\n'), TextCarrier.CommentEntry.IsLine);   // the omitted branch, carrier and all, is gone
        Assert.Single(bag.Diagnostics, d => d.Code == "COBOL2653");
    }

    [Fact] // review findings R1-2 and R2-1: the free-form 255-position gate is asked once of EVERY physical line, a candidate's too
    public void FreeFormLineTooLong_IsReportedOnce_WhateverTheCandidateProvesToBe()
    {
        string padded = "REMARKS. DISPLAY \"B\"." + new string(' ', 260) + "*> long\n";
        string source = ProgramTextCandidateSource.Replace("REMARKS. DISPLAY \"A\".\n", padded, StringComparison.Ordinal);
        // (a) the converter carries the candidate and reports it; the resolver, deciding program text, converts it and adds nothing
        var bag = new DiagnosticBag();
        var gates = new ReferenceFormatDiagnostics(2023, true, bag);
        var converted = LogicalLineConverter.NormalizeToFreeFormMapped(source, gates, "t.cob", initialFixed: false, out _);
        Assert.Single(bag.Diagnostics, d => d.Code == "COBOL2653");
        string compiled = ConditionalCompilationProcessor.Process(converted.Text, LeftDirectives, dialectLevel: 2023, permissive: true);
        CommentEntryResolver.Resolve(new MappedText(compiled, converted.Lines), CobolWordsMap.Empty, EditionInfo.Of(2023), gates);
        Assert.Single(bag.Diagnostics, d => d.Code == "COBOL2653");
        // (b) the run that reads the candidate as program text reports it once, in the converter
        bag = new DiagnosticBag();
        gates = new ReferenceFormatDiagnostics(2023, true, bag);
        LogicalLineConverter.NormalizeToFreeFormMapped(source, gates, "t.cob", initialFixed: false, out _,
            pins: CommentEntryPins.None.With(new CommentEntryPin("t.cob", CommentEntryPins.SourceText, 8)));
        Assert.Single(bag.Diagnostics, d => d.Code == "COBOL2653");
        // (c) a candidate that is a comment-entry (the selected branch enters the division) is reported once, by the converter
        bag = new DiagnosticBag();
        var entry = Resolved(">>DEFINE X AS 1\n" + source, bag: bag);
        Assert.Null(entry.ProgramText);
        Assert.Single(bag.Diagnostics, d => d.Code == "COBOL2653");
    }

    [Fact] // a free-form candidate that is program text is read through the compilation's reference-format diagnostics
    public void CandidateThatIsProgramText_ReportsThroughTheGates()
    {
        var bag = new DiagnosticBag();
        string[] lines = Finished("IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\n>>IF X IS DEFINED\nID DIVISION.\n>>ELSE\nPROCEDURE DIVISION.\n>>END-IF\n"
            + "REMARKS. DISPLAY \"A\" *> trailing comment\n", bag: bag);
        Assert.Contains("REMARKS. DISPLAY \"A\"", lines.Select(l => l.TrimEnd()));   // the inline comment was removed, §2023:6.5 GR3
    }
}
