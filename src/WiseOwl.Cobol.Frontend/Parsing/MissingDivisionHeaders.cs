// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// A division header that a source element forgot, as a fact of the token stream. The general formats print each section of the ENVIRONMENT and DATA DIVISION after the header of its
/// division (ISO §2023:12.2.1, §2023:13.2.1), and the statements of a program, function or method and the methods of a factory, object or interface after the PROCEDURE DIVISION header
/// (§2023:14.2.1, §2023:10.6.1). So where one of these stands and its division's header is not written, that header is missing there. The stream then carries it
/// (<see cref="VirtualTokens"/>), so the parse reads what follows as the author meant it, and the fault is reported once, at that place (<see cref="Report"/>).
/// <para>A section after a later division is one out of place, and what follows a header with a misspelt word is under that header (<see cref="DivisionHeaderReading"/>): neither lacks
/// one. In the PROCEDURE DIVISION the word before SECTION is a procedure-name. A section named inside an entry (INITIALIZE WORKING-STORAGE SECTION of the OPTIONS paragraph,
/// §2023:11.9.10.2) is no header: that one begins after a separator period.</para>
/// <para>In no other division does a verb, or a procedure-name before one, stand after a separator period, but for the first word of a paragraph's text (<c>PROGRAM-ID. FREE.</c> at an
/// edition where FREE is a user-defined word; <c>METHOD-ID. SET PROPERTY P.</c>): behind a paragraph header nothing is judged.</para>
/// </summary>
/// <param name="At">The first word of what the header is missing before.</param>
/// <param name="Division">The name of the division.</param>
/// <param name="Before">What stands there, and why it needs the header.</param>
internal sealed record MissingDivisionHeaders(IToken At, string Division, string Before)
{
    /// <summary>Inserts the missing headers into <paramref name="stream"/> (a filled stream that no parse has consumed) and answers them in source order.</summary>
    internal static IReadOnlyList<MissingDivisionHeaders> InsertInto(CommonTokenStream stream, EditionInfo edition, CobolWordsMap words)
    {
        bool hasClasses = ConstructRegistry.IsAvailable(edition, Constructs.ClassDefinition2002);
        var found = new List<MissingDivisionHeaders>();
        var inserted = new List<(int Before, IToken Token)>();
        int element = TokenConstants.InvalidType;   // the paragraph that began the source element the text is in
        int reached = CobolLexer.IDENTIFICATION;   // the last division of the source element whose header is written or inserted
        IToken? before = null, previous = null;
        for (var token = Next(null); token is { Type: not TokenConstants.EOF }; token = Next(token))
        {
            bool begins = previous is null or { Type: CobolLexer.DOT };
            if (BeginsElement(token, begins))
            {
                if (token.Type == CobolLexer.METHOD_ID && element is CobolLexer.OBJECT or CobolLexer.FACTORY or CobolLexer.INTERFACE_ID && reached != CobolLexer.PROCEDURE)
                    Add(token, CobolLexer.PROCEDURE, "the methods of a definition follow that header", at: OwnHeader(token));
                (element, reached) = (token.Type, CobolLexer.IDENTIFICATION);
            }
            else if (begins && token.Type == CobolLexer.END)
                (element, reached) = (TokenConstants.InvalidType, CobolLexer.PROCEDURE);
            // The header itself: its two words, whether or not a period stands before them, or one of them where the other is misspelt or absent. The header of the IDENTIFICATION
            // DIVISION begins an element with the paragraph after it.
            else if (token.Type is CobolLexer.ENVIRONMENT or CobolLexer.DATA or CobolLexer.PROCEDURE && (begins || Next(token) is { Type: CobolLexer.DIVISION }))
                reached = token.Type;
            else if (token.Type == CobolLexer.DIVISION && previous?.Type is not (CobolLexer.IDENTIFICATION or CobolLexer.ENVIRONMENT or CobolLexer.DATA))
                reached = CobolLexer.PROCEDURE;
            else if (token.Type == CobolLexer.SECTION && before is { Type: CobolLexer.DOT } && previous is { } section && DivisionHeaderReading.DivisionOfSection(section.Type) is { } division
                     && (reached == CobolLexer.IDENTIFICATION || reached == CobolLexer.ENVIRONMENT && division == CobolLexer.DATA))
            {
                Add(section, division, "the sections of a division follow its header", suffix: " SECTION");
                reached = division;
            }
            else if (begins && reached != CobolLexer.PROCEDURE && element is CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID or CobolLexer.METHOD_ID
                     && !(before is not null && HeadsParagraph(before.Type)) && OpensProcedure(token))
            {
                Add(token, CobolLexer.PROCEDURE, "the statements and procedures of a source element follow that header");
                reached = CobolLexer.PROCEDURE;
            }
            (before, previous) = (previous, token);
        }
        VirtualTokens.Insert(stream, inserted);
        return found;

        IToken? Next(IToken? token) => TokenSpan.NextDefault(stream, token?.TokenIndex ?? -1);

        void Add(IToken word, int division, string rule, string suffix = "", IToken? at = null)
        {
            string name = DivisionHeaderReading.NameOf(division);
            found.Add(new(word, name, $"{WrittenSource.Of(word)}{suffix}: {rule}"));
            Put(at ?? word, division, name);
            Put(at ?? word, CobolLexer.DIVISION, "DIVISION");
            Put(at ?? word, CobolLexer.DOT, ".");
        }

        void Put(IToken next, int type, string text) => inserted.Add((next.TokenIndex, VirtualTokens.At(new VirtualTokens.PhraseToken(next), type, text)));

        // The header of the paragraph that begins a source element, which stands between two periods.
        bool BeginsElement(IToken token, bool begins) => DefinitionExtents.IsAProgramId(token, previous)
            || hasClasses && begins && Next(token) is { Type: CobolLexer.DOT }
                && token.Type is CobolLexer.FUNCTION_ID or CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID or CobolLexer.METHOD_ID or CobolLexer.OBJECT or CobolLexer.FACTORY;

        // The IDENTIFICATION of the division header before the paragraph that begins an element, or that paragraph.
        IToken OwnHeader(IToken paragraph) =>
            TokenSpan.PreviousDefault(stream, paragraph.TokenIndex) is { Type: CobolLexer.DOT } period
                && TokenSpan.PreviousDefault(stream, period.TokenIndex) is { Type: CobolLexer.DIVISION } division
                && TokenSpan.PreviousDefault(stream, division.TokenIndex) is { Type: CobolLexer.IDENTIFICATION } identification
                ? identification : paragraph;

        // A word that begins a statement and that the edition reserves. A block for a precompiler (EXEC) and an entry without its level-number whose name is a verb of a later edition
        // (FREE PIC X. at COBOL-85) stand in the DATA DIVISION too.
        bool IsAVerb(IToken token) => token.Type != CobolLexer.IDENTIFIER && ParserGrammarFacts.StatementOpeners.Contains(token.Type)
            && CobolWordsRewriter.CanonicalWordOf(token, words) is { } word && ReservedWordSet.Default.RejectsAt(word, edition.Year);

        // A statement, the declaratives, or at most two headers, of a section and a paragraph, before one of these.
        bool OpensProcedure(IToken? token)
        {
            for (int headers = 0; token is not null; headers++)
            {
                if (IsAVerb(token)) return true;
                var next = Next(token);
                if (token.Type == CobolLexer.DECLARATIVES) return next is { Type: CobolLexer.DOT };
                if (headers == 2 || HeadsParagraph(token.Type) || !ParserGrammarFacts.IsProcedureNameToken(token.Type)) return false;
                if (next is { Type: CobolLexer.SECTION })
                {
                    next = Next(next);
                    if (next is { Type: CobolLexer.INTEGERLIT }) next = Next(next);
                }
                if (next is not { Type: CobolLexer.DOT }) return false;
                token = Next(next);
            }
            return false;
        }
    }

    /// <summary>Whether the word <paramref name="type"/> is the header of a paragraph of the IDENTIFICATION or ENVIRONMENT DIVISION.</summary>
    private static bool HeadsParagraph(int type) => type is CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID or CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID or CobolLexer.METHOD_ID
        or CobolLexer.FACTORY or CobolLexer.OBJECT or CobolLexer.OPTIONS or CobolLexer.AUTHOR or CobolLexer.INSTALLATION or CobolLexer.DATE_WRITTEN or CobolLexer.DATE_COMPILED
        or CobolLexer.SECURITY or CobolLexer.REMARKS or CobolLexer.SOURCE_COMPUTER or CobolLexer.OBJECT_COMPUTER or CobolLexer.SPECIAL_NAMES or CobolLexer.REPOSITORY
        or CobolLexer.FILE_CONTROL or CobolLexer.I_O_CONTROL;

    /// <summary>The one report of the fault, at <see cref="At"/>.</summary>
    internal ParseError Report(EditionInfo edition) => new(DiagnosticDescriptors.COBOL5506.Code, DiagnosticDescriptors.COBOL5506.Format(
        $"the {Division} DIVISION header is missing before {Before} ({EditionInfo.Designated(edition.FormatSequenceRule)})."));
}
