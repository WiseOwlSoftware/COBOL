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
/// <para>No edition reserves such a word, so a program may name something with it: the word is the keyword only where the keyword can stand and the program
/// names nothing with it (<see cref="ProgramWords"/>).</para>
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

    /// <summary>The words this class reads as keywords.</summary>
    internal static IEnumerable<string> Spellings => Words.Keys;

    /// <summary>Do other compilers begin a clause of a data description entry with <paramref name="word"/>, a usage or SYNCHRONISED?</summary>
    internal static bool BeginsAnEntrysClause(string word) => Words.TryGetValue(word, out var row) && row.Word is CobolLexer.COMP_5 or CobolLexer.SYNCHRONIZED;

    private static bool UsageFits(Place at) => at.Division == CobolLexer.DATA && !at.AfterLevel
        && (at.Previous == CobolLexer.IS && at.BeforePrevious == CobolLexer.USAGE || !TakesName(at.Previous));

    /// <summary>Retypes the words of <paramref name="tokens"/>, the whole text no parse has read.</summary>
    internal static void Rewrite(CommonTokenStream tokens, Lazy<ProgramWords> own)
    {
        tokens.Fill();
        tokens.Seek(0);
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
                case CobolLexer.IDENTIFIER when Words.TryGetValue(token.Text, out var row)
                    && row.Fits(new(division, select, screens, dynamicTable, allocate, beforePrevious, previous, afterLevel, NextType(words, i))) && !own.Value.AreTheProgramsOwn(token):
                    ((IWritableToken)token).Type = row.Word;
                    break;
            }
            afterLevel = token.Type == CobolLexer.INTEGERLIT && previous == CobolLexer.DOT;
            (beforePrevious, previous) = (previous, token.Type);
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
