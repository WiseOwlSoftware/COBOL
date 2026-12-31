// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The names the program declares that a predicate decides by: those the grammar's actions record while the parse goes on, and the
/// constant-names and procedure-names, read off the whole token stream. A predicate type of the parser (<see cref="CobolParserCoreBase.Declared"/>); the
/// grammar's predicate and declaration actions call it.</summary>
internal sealed class DeclaredNames(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>A new pass declares its names again. The names read off the token stream stay: the text is the same.</summary>
    internal void Reset()
    {
        _declaredNames = null;
        _communicationNames.Clear();
        _interfaceNames.Clear();
    }

    /// <summary>The interface-names the REPOSITORY paragraphs parsed so far declare (the action of <c>repositoryEntry</c>).</summary>
    private readonly HashSet<string> _interfaceNames = new(StringComparer.Ordinal);

    internal void declareInterfaceName(IToken? name)
    {
        if (name?.Text is { } text) _interfaceNames.Add(CobolNames.UpperFold(text));
    }

    /// <summary>The left edge of the object-view's ONLY. The format prints only after object-class-name-1 and not after
    /// interface-name-1 (§2023:8.4.3.5.2), and the grammar reads both as one word, so after a declared interface-name a program's own
    /// data item named ONLY is the next argument (§2023:8.10). Where the program declares no such item the word stays with the view, and the
    /// binder refuses it by name.</summary>
    internal bool objectViewOnlyHere()
        => !(_declaredNames?.Contains("ONLY") ?? false) || TokenStream.LT(-1)?.Text is not { } viewed
           || !_interfaceNames.Contains(CobolNames.UpperFold(viewed));

    /// <summary>The cd-names the communication sections parsed so far declare. A data division precedes its
    /// procedure division, and an action never runs during prediction, so a name is here by the time a statement can name it.</summary>
    private readonly HashSet<string> _communicationNames = new(StringComparer.Ordinal);

    /// <summary>The action of the <c>cdName</c> rule: record the name it just matched.</summary>
    internal void declareCommunicationName(IToken? name)
    {
        if (name?.Text is { } text) _communicationNames.Add(CobolNames.UpperFold(text));
    }

    /// <summary>Whether the word after the current token (SEND or RECEIVE) is a declared cd-name, the one reading of <c>SEND x FROM y</c>
    /// no parse alternative can make: it is ISO/IEC 1989:2002 A.2.6.1 Format 1 when x is a cd-name and the 2023 format
    /// (§2023:14.9.38.2) otherwise. A literal left-edge predicate over LT(2), so ANTLR may evaluate it from an enclosing rule.</summary>
    internal bool communicationNameFollows() =>
        _communicationNames.Count > 0 && TokenStream.LT(2)?.Text is { } word && _communicationNames.Contains(CobolNames.UpperFold(word));

    private HashSet<string>? _declaredNames;

    /// <summary>Is the lookahead the next operand of a SPECIAL-NAMES class clause's value list? The
    /// left-edge predicate of the list's loop body. An operand may be a constant-name (§2023:13.10.3 SR2, "constant-name-1
    /// may be used anywhere that a format specifies a literal of the class and category of constant-name-1"), so the
    /// list admits a word; but a switch or device entry written after the clause with no separator period begins with
    /// words too, and an unrecognized word run is the paragraph's last alternative, so a word continues the list only
    /// when the compilation unit declares it a constant-name, and every other token is left to the grammar. The
    /// declaration stands later, in the DATA DIVISION, which the parser has not reached: it is read off the token
    /// stream (<see cref="ConstantEntryNames"/>). The binder still decides what the word names
    /// (<c>DataBinder.SpecialNamesConstant</c>); this only keeps a word that names no constant out of the list.</summary>
    internal bool classOperandAhead()
    {
        var t = TokenStream.LT(TokenStream.LA(1) == CobolLexer.COMMA ? 2 : 1);
        return t is null || t.Type != CobolLexer.IDENTIFIER || ConstantEntryNames.Contains(t.Text);
    }

    private HashSet<string>? _constantEntryNames;

    /// <summary>The constant-names the compilation unit's constant entries declare, read off the whole token stream once:
    /// the word between a level-number 1 or 01 and the keyword CONSTANT (§2023:13.10.2: <c>{1 | 01} constant-name-1
    /// CONSTANT …</c>), excluding the CONSTANT RECORD clause of a data description entry (§2023:13.18.15), whose CONSTANT
    /// is followed by RECORD. Default-channel tokens only, so a comment never contributes.</summary>
    internal HashSet<string> ConstantEntryNames
    {
        get
        {
            if (_constantEntryNames is not null) return _constantEntryNames;
            var names = new HashSet<string>(CobolNames.Comparer);
            var tokens = TokenSpan.DefaultChannelTokens(TokenStream);
            for (int i = 2; i < tokens.Count; i++)
                if (tokens[i].Type == CobolLexer.CONSTANT
                    && (i + 1 >= tokens.Count || tokens[i + 1].Type != CobolLexer.RECORD)
                    && tokens[i - 2] is { Type: CobolLexer.INTEGERLIT, Text: "1" or "01" })
                    names.Add(tokens[i - 1].Text);
                else if (tokens[i].Type == CobolLexer.VALUE && Level78NameBefore(tokens, i) is { } name78) names.Add(name78);
            return _constantEntryNames = names;
        }
    }

    /// <summary>The name of the level-number 78 constant entry whose word VALUE is <c>tokens[value]</c>, or null when that word is of no such
    /// entry: <c>78 name [IS] [GLOBAL] VALUE</c> after a separator period.</summary>
    private static string? Level78NameBefore(IReadOnlyList<IToken> tokens, int value)
    {
        int name = value - 1;
        if (name > 1 && tokens[name].Type == CobolLexer.GLOBAL)
            name -= tokens[name - 1].Type == CobolLexer.IS ? 2 : 1;
        return name > 1 && tokens[name - 1] is { Type: CobolLexer.INTEGERLIT, Text: "78" } && tokens[name - 2].Type == CobolLexer.DOT
            ? tokens[name].Text : null;
    }

    /// <summary>Is the body of a data description entry read here, after its level-number and its name if it writes one, that of a
    /// level-number 78 entry (<c>constantEntryBody</c>)?</summary>
    internal bool level78Here() =>
        TokenStream.LT(-1) is { } last
        && (IsLevel78(last) || TokenStream.LT(-2) is { } first && IsLevel78(first));

    /// <summary>Does a constant entry begin here, at its level-number: the word CONSTANT after it or after the name, or the level-number 78?</summary>
    internal bool constantEntryHere() =>
        TokenStream.LA(2) == CobolLexer.CONSTANT || TokenStream.LA(3) == CobolLexer.CONSTANT || IsLevel78(TokenStream.LT(1));

    private static bool IsLevel78(IToken token) => token is { Type: CobolLexer.INTEGERLIT, Text: "78" };

    private Dictionary<string, List<IToken>>? _procedureHeaders;

    /// <summary>Does the text have a paragraph or a section of the name <paramref name="word"/>? A reference comes before the header as often as
    /// after it, so the headers are read off the whole token stream once: a word between two separator periods, or between one and SECTION. A verb alone between two
    /// periods is a statement unless the program refers to it as a procedure (<see cref="ProcedureNameReadings.SentenceIsTheVerbsStatement"/>).</summary>
    internal bool NamesAProcedure(string word)
    {
        if (_procedureHeaders is null)
        {
            _procedureHeaders = new(CobolNames.Comparer);
            var tokens = TokenSpan.DefaultChannelTokens(TokenStream);
            for (int i = 1; i + 1 < tokens.Count; i++)
                if (tokens[i - 1].Type == CobolLexer.DOT && tokens[i + 1].Type is CobolLexer.DOT or CobolLexer.SECTION)
                {
                    if (!_procedureHeaders.TryGetValue(tokens[i].Text, out var headers)) _procedureHeaders[tokens[i].Text] = headers = [];
                    headers.Add(tokens[i]);
                }
        }
        return _procedureHeaders.TryGetValue(word, out var found) && found.Exists(header => !parser.ProcedureNames.SentenceIsTheVerbsStatement(header));
    }

    private HashSet<string>? _procedureReferences;

    /// <summary>Does a PERFORM or a GO TO of the text name <paramref name="word"/> as its first procedure, or a PERFORM as its second? Read off the whole token stream once. The
    /// integer of <c>PERFORM 3 TIMES</c> is no procedure-name.</summary>
    internal bool ReferredToAsAProcedure(string word)
    {
        if (_procedureReferences is null)
        {
            _procedureReferences = new(CobolNames.Comparer);
            var tokens = TokenSpan.DefaultChannelTokens(TokenStream);
            for (int i = 1; i + 1 < tokens.Count; i++)
            {
                bool performed = tokens[i - 1].Type == CobolLexer.PERFORM && tokens[i + 1].Type != CobolLexer.TIMES;
                if (performed || tokens[i - 1].Type == CobolLexer.GO || i > 1 && tokens[i - 1].Type == CobolLexer.TO && tokens[i - 2].Type == CobolLexer.GO)
                    _procedureReferences.Add(tokens[i].Text);
                if (performed && i + 2 < tokens.Count && tokens[i + 1].Type is CobolLexer.THRU or CobolLexer.THROUGH) _procedureReferences.Add(tokens[i + 2].Text);
            }
        }
        return _procedureReferences.Contains(word);
    }

    /// <summary>Records a user-defined word the program declares (a data-name, an index-name, a file-name): called by grammar
    /// actions, which never run during prediction. Read by <see cref="EditionWordPredicates.IsKeywordReadingHere"/>.</summary>
    internal void declareName(IToken? name)
    {
        if (name?.Text is { Length: > 0 } t) (_declaredNames ??= new(StringComparer.Ordinal)).Add(CobolNames.UpperFold(t));
    }

    /// <summary>Does the program declare <paramref name="word"/> (<see cref="declareName"/>), as the parse has read it so far?</summary>
    internal bool Contains(string word) => _declaredNames?.Contains(word) ?? false;
}
