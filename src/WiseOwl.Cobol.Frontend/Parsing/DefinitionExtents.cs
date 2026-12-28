// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Where each definition of the text (a program, a function, a class, a factory, an object, an interface, a method) begins and ends, by its header and its end marker alone
/// (ISO §2023:10.7.4 GR1: "An end marker indicates the end of the specified source unit"), whatever stands between them. The parse reads the same nesting from the same words. Where a fault has
/// made it lose its place, this says which END is the end of the definition the fault is in, so a correct end marker is never the second fault of the text before it.
/// </summary>
internal sealed class DefinitionExtents
{
    /// <summary>One definition: its kind, by the word its end marker names (<see cref="KindEndedBy"/>), the index of the END of its end marker, and that of the marker's last token. A definition without a marker ends before
    /// <paramref name="Marker"/>, which is then what ends it: the marker of the definition around it, the header of the next unit, or the end of the text.</summary>
    internal readonly record struct Extent(int Kind, int Marker, int Last);

    private readonly record struct Open(int Start, int Kind, string? Name);

    private readonly Dictionary<int, Extent> _byStart = [];
    private readonly Dictionary<int, int> _kindsByMarker = [];

    public DefinitionExtents(ITokenStream stream, CobolWordsMap words)
    {
        var open = new List<Open>();     // the innermost last
        IToken? previous = null, division = null;     // division: the IDENTIFICATION of a division header that ends at the previous token
        for (var token = TokenSpan.NextDefault(stream, -1); token is { Type: not TokenConstants.EOF }; token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            var broken = previous is { Type: CobolLexer.END } ? LastWordOfABrokenMarker(stream, previous, words) : null;
            if (previous is { Type: CobolLexer.END } && broken is null && KindEndedBy(token, words) is { } ended && !NamesNoDefinition(stream, token))
            {
                var name = TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: not (CobolLexer.DOT or TokenConstants.EOF) } word ? word : null;
                // A program holds others, and its name tells its marker from theirs (§2023:10.7.3 SR3).
                int at = ended == CobolLexer.PROGRAM
                    ? open.FindLastIndex(d => d.Kind == ended && string.Equals(d.Name, name?.Text, StringComparison.OrdinalIgnoreCase)) : -1;
                if (at < 0) at = open.FindLastIndex(d => d.Kind == ended);
                // No definition of the kind is open: the name tells which one the marker ends (END METHOD P1 in a program P1).
                if (at < 0) at = open.FindLastIndex(d => string.Equals(d.Name, name?.Text, StringComparison.OrdinalIgnoreCase));
                if (at >= 0)
                {
                    var last = name ?? token;
                    if (TokenSpan.NextDefault(stream, last.TokenIndex) is { Type: CobolLexer.DOT } period) last = period;
                    End(at, previous, last);
                }
            }
            else if (broken is not null)
            {
                int at = open.FindLastIndex(d => string.Equals(d.Name, broken.Text, StringComparison.OrdinalIgnoreCase));
                if (at >= 0) End(at, previous!, TokenSpan.NextDefault(stream, broken.TokenIndex)!);
            }
            else if (previous is null or { Type: CobolLexer.DOT } && KindOpenedBy(token.Type) is { } kind && !IsTheNameOfAHeader(stream, token)
                     && TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: CobolLexer.DOT } period
                     && (IsAUnit(kind) || open is [.., var around] && Holds(around.Kind, kind)))
            {
                int start = (division ?? token).TokenIndex;
                if (kind is CobolLexer.CLASS or CobolLexer.INTERFACE) EndFrom(0, start);     // nothing holds one
                open.Add(new(start, kind, TokenSpan.NextDefault(stream, period.TokenIndex)?.Text));
            }
            division = token.Type == CobolLexer.DOT && previous is { Type: CobolLexer.DIVISION } header
                && TokenSpan.PreviousDefault(stream, header.TokenIndex) is { Type: CobolLexer.IDENTIFICATION } identification ? identification : null;
            previous = token;
        }
        EndFrom(0, stream.Size - 1);

        void End(int at, IToken end, IToken last)
        {
            EndFrom(at + 1, end.TokenIndex);
            _byStart[open[at].Start] = new(open[at].Kind, end.TokenIndex, last.TokenIndex);
            _kindsByMarker[end.TokenIndex] = open[at].Kind;
            open.RemoveAt(at);
        }

        void EndFrom(int first, int at)
        {
            for (int i = first; i < open.Count; i++) _byStart[open[i].Start] = new(open[i].Kind, at, at - 1);
            open.RemoveRange(first, open.Count - first);
        }
    }

    /// <summary>The kind of the definition that <paramref name="word"/> ends, where it is the END of an end marker, well formed or with a fault in it, or null.</summary>
    public int? KindEndedAt(IToken word) => _kindsByMarker.TryGetValue(word.TokenIndex, out int kind) ? kind : null;

    /// <summary>The extent of the innermost definition whose rule is open at <paramref name="context"/>, or null outside every definition.</summary>
    public Extent? Around(RuleContext? context)
    {
        for (var c = context; c is not null; c = c.Parent)
            if (IsADefinition(c.RuleIndex)) return c is ParserRuleContext { Start: { } start } && _byStart.TryGetValue(start.TokenIndex, out var extent) ? extent : null;
        return null;
    }

    /// <summary>Is the word after <paramref name="kind"/>, the second word of an end marker, no name of a definition: that of the section that follows (<c>END PROGRAM</c> alone on a line before
    /// <c>MM SECTION.</c>), or the word that ends the declarative portion it stands in (<c>END PROGRAM DECLARATIVES.</c>)? A marker without the name that its format prints (§2023:10.7.2) is one only where it begins its
    /// sentence and what may follow the end of a definition comes after it: the END of <c>PROGRAM-ID. P IS RECURSIVE END PROGRAM.</c> is a word too many.</summary>
    internal static bool NamesNoDefinition(ITokenStream stream, IToken kind) => TokenSpan.NextDefault(stream, kind.TokenIndex) is { } name
        && (name.Type == CobolLexer.DECLARATIVES && IsInTheDeclaratives(stream, kind) || TokenSpan.NextDefault(stream, name.TokenIndex) is { Type: CobolLexer.SECTION }
            || name.Type == CobolLexer.DOT && kind.Type is CobolLexer.PROGRAM or CobolLexer.FUNCTION or CobolLexer.CLASS or CobolLexer.INTERFACE
               && !(TokenSpan.PreviousDefault(stream, kind.TokenIndex) is { } end && TokenSpan.PreviousDefault(stream, end.TokenIndex) is { Type: CobolLexer.DOT }
                   && TokenSpan.NextDefault(stream, name.TokenIndex) is var after && (after is null or { Type: TokenConstants.EOF or CobolLexer.END } || BeginsADefinition(stream, after))));

    /// <summary>Does <paramref name="word"/> stand in a declarative portion: is the last DECLARATIVES before it in the definition one that no END is written before?</summary>
    private static bool IsInTheDeclaratives(ITokenStream stream, IToken word)
    {
        for (var at = TokenSpan.PreviousDefault(stream, word.TokenIndex); at is not null; at = TokenSpan.PreviousDefault(stream, at.TokenIndex))
            if (at.Type == CobolLexer.DECLARATIVES) return TokenSpan.PreviousDefault(stream, at.TokenIndex) is { Type: CobolLexer.DOT };
            else if (KindOpenedBy(at.Type) is not null && TokenSpan.PreviousDefault(stream, at.TokenIndex) is null or { Type: CobolLexer.DOT }) return false;
        return false;
    }

    /// <summary>The last word of a sentence that begins with <paramref name="end"/> and names no kind of definition after it, or two (<c>END CLASS PROGRAM P3.</c>), or one and DECLARATIVES
    /// (<c>END METHOD DECLARATIVES P3.</c>), or null where there is none. Where the word is the name of an open definition,
    /// the sentence is that definition's end marker with a fault in it (<c>END CALL P3.</c>), which the parse reports there: the marker is not missing.</summary>
    internal static IToken? LastWordOfABrokenMarker(ITokenStream stream, IToken end, CobolWordsMap words)
    {
        if (TokenSpan.PreviousDefault(stream, end.TokenIndex) is not { Type: CobolLexer.DOT } || TokenSpan.NextDefault(stream, end.TokenIndex) is not { Type: not CobolLexer.DOT } word
            || KindEndedBy(word, words) is not null && !(TokenSpan.NextDefault(stream, word.TokenIndex) is { } second && (second.Type == CobolLexer.DECLARATIVES || KindEndedBy(second, words) is not null)
                && TokenSpan.NextDefault(stream, second.TokenIndex) is { Type: not CobolLexer.DOT })) return null;
        for (int i = 0; i < MarkerWords; i++, word = TokenSpan.NextDefault(stream, word.TokenIndex) ?? word)
            if (TokenSpan.NextDefault(stream, word.TokenIndex) is { Type: CobolLexer.DOT }) return word.Type == CobolLexer.DECLARATIVES ? null : word;
        return null;
    }

    /// <summary>The kind and the name, and one word too many.</summary>
    private const int MarkerWords = 3;

    /// <summary>Does the header of a definition begin at <paramref name="word"/>, the first token of a sentence: its identification division header, or its header paragraph without one?</summary>
    public static bool BeginsADefinition(ITokenStream stream, IToken word) => TokenSpan.NextDefault(stream, word.TokenIndex) is { } next
        && (word.Type == CobolLexer.IDENTIFICATION ? next.Type == CobolLexer.DIVISION : KindOpenedBy(word.Type) is not null && next.Type == CobolLexer.DOT);

    /// <summary>Is <paramref name="token"/>, after <paramref name="previous"/>, the PROGRAM-ID of a header paragraph, with or without the period before it that ends its division header? Elsewhere
    /// the word is written for a name (<c>01 PROGRAM-ID PIC X.</c>), which is the fault there.</summary>
    internal static bool IsAProgramId(IToken token, IToken? previous) => token.Type == CobolLexer.PROGRAM_ID && previous is null or { Type: CobolLexer.DOT or CobolLexer.DIVISION };

    /// <summary>Is <paramref name="word"/>, the first after a period, written where a header names its definition (<c>METHOD-ID. FACTORY.</c>)? It opens none.</summary>
    internal static bool IsTheNameOfAHeader(ITokenStream stream, IToken word) => TokenSpan.PreviousDefault(stream, word.TokenIndex) is { Type: CobolLexer.DOT } period
        && TokenSpan.PreviousDefault(stream, period.TokenIndex) is { } header && KindOpenedBy(header.Type) is not (null or CobolLexer.FACTORY or CobolLexer.OBJECT);

    /// <summary>Is <paramref name="rule"/> one that reads a whole definition, its end marker included?</summary>
    public static bool IsADefinition(int rule) => rule is CobolParserCore.RULE_programUnit or CobolParserCore.RULE_nestedProgram or CobolParserCore.RULE_classDefinition
        or CobolParserCore.RULE_factoryParagraph or CobolParserCore.RULE_objectParagraph or CobolParserCore.RULE_interfaceDefinition or CobolParserCore.RULE_methodDefinition;

    /// <summary>Is a definition of <paramref name="kind"/> one that stands in no class or interface?</summary>
    internal static bool IsAUnit(int kind) => kind is CobolLexer.CLASS or CobolLexer.INTERFACE or CobolLexer.PROGRAM;

    /// <summary>Whether a definition of <paramref name="kind"/> can hold one of <paramref name="contained"/>, neither a unit of the compilation group.</summary>
    internal static bool Holds(int kind, int contained) => contained == CobolLexer.METHOD
        ? kind is CobolLexer.FACTORY or CobolLexer.OBJECT or CobolLexer.INTERFACE
        : kind == CobolLexer.CLASS;

    /// <summary>Can a definition of <paramref name="kind"/>, no unit of the compilation group, follow one of <paramref name="ended"/> in what holds both? A class has one factory and one instance
    /// definition, in that order (ISO §2023:10.6.1).</summary>
    internal static bool Follows(int ended, int kind) => (ended, kind) is (CobolLexer.METHOD, CobolLexer.METHOD) or (CobolLexer.FACTORY, CobolLexer.OBJECT);

    /// <summary>The kind of the definition the header word <paramref name="type"/> opens, by the word its end marker names, a program standing for a function too, or null for any other word.</summary>
    internal static int? KindOpenedBy(int type) => type switch
    {
        CobolLexer.CLASS_ID => CobolLexer.CLASS,
        CobolLexer.INTERFACE_ID => CobolLexer.INTERFACE,
        CobolLexer.METHOD_ID => CobolLexer.METHOD,
        CobolLexer.FACTORY or CobolLexer.OBJECT => type,
        CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID => CobolLexer.PROGRAM,
        _ => null,
    };

    /// <summary>The kind of the definition that END <paramref name="token"/> ends, a program standing for a function too, or null where it ends none. METHOD can be a user-defined word
    /// (it is not in the reserved words of §2023:8.9), and where it is declared as one the marker spells the same word (<c>methodKeyword</c>).</summary>
    internal static int? KindEndedBy(IToken token, CobolWordsMap words) => token.Type switch
    {
        CobolLexer.CLASS or CobolLexer.FACTORY or CobolLexer.OBJECT or CobolLexer.INTERFACE or CobolLexer.METHOD or CobolLexer.PROGRAM => token.Type,
        CobolLexer.FUNCTION => CobolLexer.PROGRAM,
        _ => CobolWordsRewriter.TokenIs(token, "METHOD", words) ? CobolLexer.METHOD : null,
    };
}
