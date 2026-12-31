// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>What a listing-control line asks of the source listing.</summary>
public enum ListingControl
{
    /// <summary>EJECT: the next line starts a page.</summary>
    Eject,

    /// <summary>SKIP1, SKIP2, SKIP3: that many blank rows before the next line.</summary>
    Skip,

    /// <summary>TITLE literal: a page starts, and the literal heads it and every later page until another TITLE.</summary>
    Title,
}

/// <summary>One listing-control line.</summary>
/// <param name="Line">Its 1-based resultant line.</param>
/// <param name="Column">The 0-based column of its word.</param>
/// <param name="Control">What it asks for.</param>
/// <param name="Rows">The blank rows of a SKIP line, 0 for the others.</param>
/// <param name="Title">The literal of a TITLE line, null for the others.</param>
/// <param name="Written">The word as written, and the literal of a TITLE line.</param>
/// <param name="ReadAsParagraph">The line is <c>EJECT.</c> or <c>SKIPn.</c> before a statement of the Procedure Division, which is the header of a
/// paragraph of that name in the standard's text, and so it was read: it controls nothing.</param>
public sealed record ListingControlLine(int Line, int Column, ListingControl Control, int Rows, string? Title, string Written, bool ReadAsParagraph = false);

/// <summary>
/// The lines EJECT, SKIP1, SKIP2, SKIP3 and TITLE literal, with or without a period (IBM Enterprise COBOL and Micro Focus;
/// <c>ExtensionIds.ListingControlLine</c>), which stand anywhere in a source text and act on the listing alone. They are found on the tokens of the
/// whole text, before any parse, and taken out of the text, so nothing after this reads them.
/// <para>None of the words is reserved, and the standard's programs come first. A line is a control line only when it holds nothing but the word (and
/// TITLE's literal, and a period), and only where the program cannot mean a name of its own by it:</para>
/// <list type="bullet">
/// <item>after a separator period, where no format begins with a user-defined word but a paragraph's or a section's header: the word is a header when
/// SECTION or a period on another line follows. <c>EJECT.</c> in the Procedure Division is a header when the program writes the name anywhere else.
/// Before a statement it is one too, of a paragraph nothing refers to: read as one, with a warning, because the paragraph before it ends there;</item>
/// <item>after the header of a paragraph that names something (PROGRAM-ID, SOURCE-COMPUTER and their like), never;</item>
/// <item>inside an entry or a statement of the Data or the Procedure Division, when the text writes the word nowhere but on control lines, so it declares
/// nothing by that name, and the word before is not one a name follows.</item>
/// </list>
/// <para>Two such lines can declare and use one name between them: <c>SKIP1</c> in a list of procedure-names and the header <c>SKIP1.</c> of that Procedure
/// Division, or an index-name in an INDEXED BY list and a statement. Neither shows by itself that the word is the program's, both together do
/// (<see cref="NamePairs"/>), so both are read as its own.</para>
/// </summary>
internal static class ListingControlLines
{
    private const string TitleWord = "TITLE";

    private static readonly Dictionary<string, (ListingControl Control, int Rows)> Words = new(CobolKeywords.Comparer)
    {
        ["EJECT"] = (ListingControl.Eject, 0), ["SKIP1"] = (ListingControl.Skip, 1), ["SKIP2"] = (ListingControl.Skip, 2),
        ["SKIP3"] = (ListingControl.Skip, 3), [TitleWord] = (ListingControl.Title, 0),
    };

    /// <summary>A line of the text that holds a control line's words and nothing else: its first and last visible token.</summary>
    private readonly record struct Candidate(int First, int Last, bool HasPeriod);

    /// <summary>How a candidate is read.</summary>
    private enum Reading { OwnWord, ControlLine, Paragraph }

    /// <summary>The lines of one reading that could declare a name of the program (<see cref="DeclaresParagraph"/>, <see cref="DeclaresIndex"/>) and those that could refer to one
    /// (<see cref="Refers"/>), and the first word that has both: it is the program's own.</summary>
    private sealed class NamePairs
    {
        /// <summary>The Procedure Division a name declared in the Data Division is not limited to.</summary>
        private const int AnyProcedureDivision = 0;

        private readonly HashSet<(string Word, int Procedure)> _declared = [], _referred = [];

        /// <summary>The header of a paragraph, which only the Procedure Division it stands in (counted from 1) can refer to.</summary>
        public bool DeclaresParagraph(string word, int procedure) => Pairs(_declared, _referred, word, procedure);

        /// <summary>An index-name, which the statements of this program and of those it contains can refer to.</summary>
        public bool DeclaresIndex(string word)
        {
            _declared.Add((Key(word), AnyProcedureDivision));
            return _referred.Any(r => r.Word == Key(word));
        }

        /// <summary>A line inside a statement of Procedure Division <paramref name="procedure"/>.</summary>
        public bool Refers(string word, int procedure) =>
            Pairs(_referred, _declared, word, procedure) || _declared.Contains((Key(word), AnyProcedureDivision));

        private static bool Pairs(HashSet<(string, int)> to, HashSet<(string, int)> with, string word, int procedure)
        {
            to.Add((Key(word), procedure));
            return with.Contains((Key(word), procedure));
        }

        private static string Key(string word) => word.ToUpperInvariant();
    }

    /// <summary>The control lines of <paramref name="stream"/> in order, none in nearly every text.</summary>
    public static List<ListingControlLine> Find(CommonTokenStream stream)
    {
        stream.Fill();
        var found = new List<ListingControlLine>();
        var tokens = stream.GetTokens();
        if (!tokens.Any(IsWord)) return found;

        var visible = tokens.Where(static t => t.Channel == TokenConstants.DefaultChannel && t.Type != TokenConstants.EOF).ToList();
        var candidates = new List<Candidate>();
        var elsewhere = new HashSet<string>(CobolKeywords.Comparer);   // the words the text writes anywhere but alone on a line
        for (int i = 0; i < visible.Count; i++)
        {
            if (!IsWord(visible[i])) continue;
            if (CandidateAt(visible, i) is { } candidate) candidates.Add(candidate);
            else elsewhere.Add(visible[i].Text);
        }
        // A line on which the program can only mean its own word shows that it has one of that name, which decides the other lines: read again.
        while (Read(visible, candidates, elsewhere, found) is { } own)
        {
            elsewhere.Add(own);
            found.Clear();
        }
        stream.Seek(0);
        return found;
    }

    /// <summary>Read <paramref name="candidates"/> in order into <paramref name="found"/>, and answer the first word one of them writes as the program's own
    /// that <paramref name="elsewhere"/> does not hold yet, or null when there is none.</summary>
    private static string? Read(List<IToken> visible, List<Candidate> candidates, HashSet<string> elsewhere, List<ListingControlLine> found)
    {
        int division = 0, at = 0, procedures = 0;
        var names = new NamePairs();
        IToken? before = null, beforeThat = null;   // the last two tokens that are no control line's
        for (int c = 0; c < candidates.Count; c++)
        {
            for (; at < candidates[c].First; at++)
            {
                if (visible[at].Type == CobolLexer.DIVISION && before is not null)
                {
                    division = before.Type;
                    if (division == CobolLexer.PROCEDURE) procedures++;
                }
                (beforeThat, before) = (before, visible[at]);
            }
            var word = visible[candidates[c].First];
            bool startsSentence = before is null || before.Type == CobolLexer.DOT;
            var reading = startsSentence
                ? AtSentenceStart(word, candidates[c].HasPeriod, beforeThat, Following(visible, candidates, c), elsewhere.Contains(word.Text), division)
                : InsideASentence(candidates[c].HasPeriod, before!, Following(visible, candidates, c).First, elsewhere.Contains(word.Text), division);
            if (reading == Reading.OwnWord)
            {
                if (!elsewhere.Contains(word.Text)) return word.Text;
                continue;
            }
            bool isOwn = (startsSentence, division) switch
            {
                (true, CobolLexer.PROCEDURE) => candidates[c].HasPeriod && !CobolKeywords.Same(word.Text, TitleWord) && names.DeclaresParagraph(word.Text, procedures),
                (false, CobolLexer.PROCEDURE) => names.Refers(word.Text, procedures),
                (false, _) => IsInIndexList(visible, candidates[c].First) && names.DeclaresIndex(word.Text),
                _ => false,
            };
            if (isOwn) return word.Text;
            found.Add(LineOf(visible, candidates[c].First, reading == Reading.Paragraph));
            if (reading == Reading.ControlLine) at = candidates[c].Last + 1;
        }
        return null;
    }

    /// <summary><paramref name="text"/> with each control line among <paramref name="lines"/> replaced by as many spaces, so every other line, column and
    /// offset stays.</summary>
    public static string Blanked(string text, IEnumerable<ListingControlLine> lines)
    {
        var wanted = lines.Where(static l => !l.ReadAsParagraph).Select(static l => l.Line).ToHashSet();
        char[] blanked = text.ToCharArray();
        int line = 1;
        for (int i = 0; i < blanked.Length; i++)
        {
            if (blanked[i] == '\n') line++;
            else if (wanted.Contains(line)) blanked[i] = ' ';
        }
        return new string(blanked);
    }

    /// <summary>Is <paramref name="token"/> one of the words? Each is as long as TITLE, so a text's other words are passed over at once.</summary>
    private static bool IsWord(IToken token) =>
        token.Type == CobolLexer.IDENTIFIER && token.StopIndex - token.StartIndex + 1 == TitleWord.Length && Words.ContainsKey(token.Text);

    /// <summary>The line the word at <paramref name="at"/> stands alone on, or null where the line holds anything else.</summary>
    private static Candidate? CandidateAt(List<IToken> tokens, int at)
    {
        int line = tokens[at].Line, last = at;
        bool IsOnLine(int index) => index < tokens.Count && tokens[index].Line == line;
        if (at > 0 && tokens[at - 1].Line == line) return null;
        if (CobolKeywords.Same(tokens[at].Text, TitleWord))
        {
            if (!IsOnLine(at + 1) || tokens[at + 1].Type is not (CobolLexer.STRINGLIT or CobolLexer.NATLIT)) return null;
            last++;
        }
        bool hasPeriod = IsOnLine(last + 1) && tokens[last + 1].Type == CobolLexer.DOT;
        if (hasPeriod) last++;
        return IsOnLine(last + 1) ? null : new Candidate(at, last, hasPeriod);
    }

    /// <summary>Does the token at <paramref name="at"/> follow the first name of an INDEXED BY list? BY is optional (§2023:13.18.38.2).</summary>
    private static bool IsInIndexList(List<IToken> tokens, int at)
    {
        int first = at;
        while (first > 0 && tokens[first - 1].Type == CobolLexer.IDENTIFIER) first--;
        return first > 0 && (tokens[first - 1].Type == CobolLexer.INDEXED
            || tokens[first - 1].Type == CobolLexer.BY && first > 1 && tokens[first - 2].Type == CobolLexer.INDEXED);
    }

    /// <summary>The first two tokens after candidate <paramref name="of"/> that stand on no other candidate line.</summary>
    private static (IToken? First, IToken? Second) Following(List<IToken> tokens, List<Candidate> candidates, int of)
    {
        IToken? first = null;
        int next = of + 1;
        for (int i = candidates[of].Last + 1; i < tokens.Count; i++)
        {
            if (next < candidates.Count && candidates[next].First == i)
            {
                i = candidates[next++].Last;
                continue;
            }
            if (first is not null) return (first, tokens[i]);
            first = tokens[i];
        }
        return (first, null);
    }

    /// <summary>The reading of a candidate after a separator period, or at the start of the text.</summary>
    private static Reading AtSentenceStart(IToken word, bool hasPeriod, IToken? headerWord, (IToken? First, IToken? Second) next, bool isUsed, int division)
    {
        // The header of a paragraph a name follows.
        if (headerWord?.Type is CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID or CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID or CobolLexer.METHOD_ID
            or CobolLexer.SOURCE_COMPUTER or CobolLexer.OBJECT_COMPUTER) return Reading.OwnWord;
        if (CobolKeywords.Same(word.Text, TitleWord)) return Reading.ControlLine;   // nothing begins with a name and a literal
        if (!hasPeriod) return next.First?.Type is CobolLexer.SECTION or CobolLexer.DOT ? Reading.OwnWord : Reading.ControlLine;
        if (division != CobolLexer.PROCEDURE) return Reading.ControlLine;
        if (isUsed) return Reading.OwnWord;
        // Before another header, or at the end, the paragraph would be empty and nothing refers to it: it does nothing either way.
        bool isEmpty = next.First is null || next.First.Type is CobolLexer.END or CobolLexer.IDENTIFICATION
            || next.First.Type == CobolLexer.IDENTIFIER && next.Second?.Type is CobolLexer.DOT or CobolLexer.SECTION;
        return isEmpty ? Reading.ControlLine : Reading.Paragraph;
    }

    /// <summary>The reading of a candidate inside an entry or a statement. A period of its own would end the sentence, so with one it is no control line.</summary>
    private static Reading InsideASentence(bool hasPeriod, IToken before, IToken? next, bool isUsed, int division) =>
        !hasPeriod && !isUsed && division is CobolLexer.PROCEDURE or CobolLexer.DATA
            && before.Type is not (CobolLexer.FD or CobolLexer.SD or CobolLexer.RD or CobolLexer.INTEGERLIT or CobolLexer.OF or CobolLexer.IN
                or CobolLexer.TO or CobolLexer.IS or CobolLexer.BY)
            && next?.Type is not (CobolLexer.SECTION or CobolLexer.OF or CobolLexer.IN)
            ? Reading.ControlLine : Reading.OwnWord;

    private static ListingControlLine LineOf(List<IToken> tokens, int at, bool isParagraph)
    {
        var word = tokens[at];
        var (control, rows) = Words[word.Text];
        bool isTitle = control == ListingControl.Title;
        return new ListingControlLine(word.Line, word.Column, control, rows, isTitle ? Common.CobolLiteral.Decode(tokens[at + 1].Text) : null,
            isTitle ? $"{word.Text} {tokens[at + 1].Text}" : word.Text, isParagraph);
    }
}
