// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The words of other compilers that stand where a COBOL keyword stands and are no keyword of the standard: the British spellings of six words
/// (GnuCOBOL; <c>ExtensionIds.BritishSpelling</c>: every edition of the standard spells the words one way, §2023:8.9) and the usages no reserved word
/// names (<see cref="NonstandardExtensionRegister.ContextualUsages"/>). The token becomes the keyword's own token, still spelled as the program spells
/// it, so every reader reads one word.
/// <para>No edition reserves such a word, so a program may name something with it, and one word has one meaning in a program: it is the keyword only
/// where every occurrence of it in the text stands where the keyword can. One occurrence elsewhere (the entry that declares a data item, a
/// paragraph's header, a program-name) makes every occurrence the program's own word.</para>
/// </summary>
public static class VendorWordRewriter
{
    /// <summary>The place of a token in the text, as far as these words ask.</summary>
    private readonly record struct Place(int Division, bool InSelect, bool InScreens, bool InDynamicTable, bool InAllocate, int BeforePrevious, int Previous, bool AfterLevel, int Next);

    private static readonly Dictionary<string, (int Word, Func<Place, bool> Fits)> British = new(CobolKeywords.Comparer)
    {
        ["ORGANISATION"] = (CobolLexer.ORGANIZATION, static at => at.InSelect && !TakesName(at.Previous)
            && at.Next is CobolLexer.IS or CobolLexer.LINE or CobolLexer.RECORD or CobolLexer.SEQUENTIAL or CobolLexer.RELATIVE or CobolLexer.INDEXED),
        ["INITIALISE"] = (CobolLexer.INITIALIZE, static at => at.Division == CobolLexer.PROCEDURE
            && (at.Next == CobolLexer.IDENTIFIER || CobolLexerWordSet.IsReservationGated(at.Next))),
        ["INITIALISED"] = (CobolLexer.INITIALIZED, static at => at.InAllocate || at.InDynamicTable && !at.AfterLevel),
        ["SYNCHRONISED"] = (CobolLexer.SYNCHRONIZED, static at => at.Division == CobolLexer.DATA && !at.AfterLevel && !TakesName(at.Previous)),
        ["FOREGROUND-COLOUR"] = (CobolLexer.FOREGROUND_COLOR, static at => at.InScreens && !at.AfterLevel && !TakesName(at.Previous)),
        ["BACKGROUND-COLOUR"] = (CobolLexer.BACKGROUND_COLOR, static at => at.InScreens && !at.AfterLevel && !TakesName(at.Previous)),
    };

    /// <summary>The words of both kinds. A usage becomes COMP-5's token, the grammar's nonstandard usage word: the binder reads the usage off the text.</summary>
    private static readonly Dictionary<string, (int Word, Func<Place, bool> Fits)> Words = new(British
        .Concat(NonstandardExtensionRegister.ContextualUsages.Select(static usage => KeyValuePair.Create(usage, (CobolLexer.COMP_5, (Func<Place, bool>)UsageFits)))),
        CobolKeywords.Comparer);

    private static bool UsageFits(Place at) => at.Division == CobolLexer.DATA && !at.AfterLevel
        && (at.Previous == CobolLexer.IS && at.BeforePrevious == CobolLexer.USAGE || !TakesName(at.Previous));

    /// <summary>Retypes the words of <paramref name="tokens"/>, the whole text no parse has read.</summary>
    public static void Rewrite(CommonTokenStream tokens)
    {
        tokens.Fill();
        List<(IToken Token, Place At)>? found = null;
        var words = tokens.GetTokens();
        int division = 0, beforePrevious = 0, previous = CobolLexer.DOT;
        bool select = false, screens = false, dynamicTable = false, allocate = false, afterLevel = false;
        for (int i = 0; i < words.Count; i++)
        {
            var token = words[i];
            if (token.Channel != TokenConstants.DefaultChannel) continue;
            switch (token.Type)
            {
                case CobolLexer.DOT: select = dynamicTable = allocate = false; break;
                case CobolLexer.DIVISION: (division, screens) = (previous, false); break;
                case CobolLexer.SECTION: screens = previous == CobolLexer.SCREEN && division == CobolLexer.DATA; break;
                case CobolLexer.SELECT: select = division == CobolLexer.ENVIRONMENT; break;
                case CobolLexer.DYNAMIC: dynamicTable = division == CobolLexer.DATA && previous == CobolLexer.OCCURS; break;
                case CobolLexer.ALLOCATE: allocate = division == CobolLexer.PROCEDURE; break;
                case CobolLexer.IDENTIFIER when Words.ContainsKey(token.Text):
                    (found ??= []).Add((token, new(division, select, screens, dynamicTable, allocate, beforePrevious, previous, afterLevel, NextType(words, i))));
                    break;
            }
            afterLevel = token.Type == CobolLexer.INTEGERLIT && previous == CobolLexer.DOT;
            (beforePrevious, previous) = (previous, token.Type);
        }
        tokens.Seek(0);
        if (found is null) return;
        foreach (var word in found.GroupBy(static f => f.Token.Text, CobolKeywords.Comparer))
        {
            var (type, fits) = Words[word.Key];
            if (word.All(f => fits(f.At)))
                foreach (var (token, _) in word) ((IWritableToken)token).Type = type;
        }
    }

    /// <summary>The standard's spelling of <paramref name="token"/> when it is one of the six words in the British one, or null.</summary>
    public static string? StandardSpellingOf(IToken token) =>
        British.TryGetValue(token.Text, out var row) && row.Word == token.Type ? CobolLexer.DefaultVocabulary.GetSymbolicName(row.Word).Replace('_', '-') : null;

    /// <summary>Is the word after <paramref name="type"/> a name, whatever it is?</summary>
    private static bool TakesName(int type) => type is CobolLexer.SELECT or CobolLexer.ASSIGN or CobolLexer.TO or CobolLexer.USING or CobolLexer.IS or CobolLexer.KEY
        or CobolLexer.STATUS or CobolLexer.OPTIONAL or CobolLexer.EXTERNAL or CobolLexer.DYNAMIC or CobolLexer.REDEFINES or CobolLexer.BY or CobolLexer.OF
        or CobolLexer.IN or CobolLexer.ON or CobolLexer.FROM or CobolLexer.FD or CobolLexer.SD or CobolLexer.THRU or CobolLexer.RENAMES
        or CobolLexer.VALUE or CobolLexer.TYPE or CobolLexer.AS;

    private static int NextType(IList<IToken> words, int at)
    {
        for (int i = at + 1; i < words.Count; i++)
            if (words[i].Channel == TokenConstants.DefaultChannel) return words[i].Type;
        return TokenConstants.EOF;
    }
}
