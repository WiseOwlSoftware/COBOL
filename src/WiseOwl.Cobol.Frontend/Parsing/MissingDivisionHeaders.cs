// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// An ENVIRONMENT or DATA DIVISION header that a source element forgot, as a fact of the token stream. The general formats print each section of those divisions after the header of
/// its division (ISO §2023:12.2.1, §2023:13.2.1), so where a section header stands and its division's is not written, that header is missing there. The stream then carries it
/// (<see cref="VirtualTokens"/>), so the parse reads the sections as the author meant them, and the fault is reported once, at the section (<see cref="Report"/>).
/// <para>A section after a later division is one out of place, and a section after a header whose word names no division is under that header (<see cref="DivisionHeaderReading"/>):
/// neither lacks a header. In the PROCEDURE DIVISION the word before SECTION is a procedure-name. A section named inside an entry (INITIALIZE WORKING-STORAGE SECTION of the
/// OPTIONS paragraph, §2023:11.9.10.2) is no header: that one begins after a separator period.</para>
/// </summary>
/// <param name="At">The first word of the section header.</param>
/// <param name="Division">The name of the division.</param>
internal sealed record MissingDivisionHeaders(IToken At, string Division)
{
    /// <summary>Inserts the missing headers into <paramref name="stream"/> (a filled stream that no parse has consumed) and answers them in source order.</summary>
    internal static IReadOnlyList<MissingDivisionHeaders> InsertInto(CommonTokenStream stream, EditionInfo edition)
    {
        bool hasClasses = ConstructRegistry.IsAvailable(edition, Constructs.ClassDefinition2002);
        var found = new List<MissingDivisionHeaders>();
        var inserted = new List<(int Before, IToken Token)>();
        int reached = CobolLexer.IDENTIFICATION;   // the last division of the source element whose header is written or inserted
        IToken? before = null, previous = null;
        for (var token = TokenSpan.NextDefault(stream, -1); token is { Type: not TokenConstants.EOF }; token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            if (BeginsElement(token)) reached = CobolLexer.IDENTIFICATION;
            else if (token.Type == CobolLexer.DIVISION && previous is not null)
                reached = previous.Type is CobolLexer.IDENTIFICATION or CobolLexer.ENVIRONMENT or CobolLexer.DATA ? previous.Type : CobolLexer.PROCEDURE;
            else if (token.Type == CobolLexer.SECTION && previous is { } section && DivisionHeaderReading.DivisionOfSection(section.Type) is { } division
                     && before is { Type: CobolLexer.DOT } && (reached == CobolLexer.IDENTIFICATION || reached == CobolLexer.ENVIRONMENT && division == CobolLexer.DATA))
            {
                string name = DivisionHeaderReading.NameOf(division);
                found.Add(new(section, name));
                Put(section, division, name);
                Put(section, CobolLexer.DIVISION, "DIVISION");
                Put(section, CobolLexer.DOT, ".");
                reached = division;
            }
            (before, previous) = (previous, token);
        }
        VirtualTokens.Insert(stream, inserted);
        return found;

        void Put(IToken next, int type, string text) => inserted.Add((next.TokenIndex, VirtualTokens.At(new VirtualTokens.PhraseToken(next), type, text)));

        // The header of the paragraph that begins a source element, which stands between two periods.
        bool BeginsElement(IToken token) => token.Type == CobolLexer.PROGRAM_ID
            || hasClasses && token.Type is (CobolLexer.FUNCTION_ID or CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID or CobolLexer.METHOD_ID or CobolLexer.OBJECT or CobolLexer.FACTORY)
                && previous is (null or { Type: CobolLexer.DOT }) && TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: CobolLexer.DOT };
    }

    /// <summary>The one report of the fault, at <see cref="At"/>.</summary>
    internal ParseError Report(EditionInfo edition) => new(DiagnosticDescriptors.COBOL5506.Code, DiagnosticDescriptors.COBOL5506.Format(
        $"the {Division} DIVISION header is missing before {WrittenSource.Of(At)} SECTION: the sections of a division follow its header "
        + $"({EditionInfo.Designated(edition.FormatSequenceRule)})."));
}
