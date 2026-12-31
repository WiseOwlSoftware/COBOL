// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The words the program names something with, asked where a word of another compiler stands that no edition of the standard reserves (docs/conformance §3.2): such a word has the vendors'
/// meaning only where the program gives it none, so no conforming program changes. It is one question for every such word (<see cref="AreTheProgramsOwn"/>), and it is asked while the text is
/// read, before the binder has declarations to ask; the words the binder reads ask <c>Declarations.GivesMeaning</c>, and <c>ProgramWordsDriftTests</c> holds both to one answer.
/// <para>A word is the program's own when the source element that holds it declares it as any type of user-defined word (ISO §2023:8.3.2.2): a data item, condition, constant,
/// index, file, report, type, screen, paragraph or section, or a name of its SPECIAL-NAMES or REPOSITORY paragraph (a mnemonic-name, class, function, program, property). Of an element around
/// it the global names count, and those of its configuration section (§2023:12.3.4 GR1); a method sees every name of its object and class. Another program of the text gives the word no
/// meaning. The declarations are read off the tokens: a reference comes before the paragraph it names as often as after it.</para>
/// </summary>
internal sealed class ProgramWords
{
    /// <summary>A program, function, class, object, method or interface: the names it declares, and those of them that reach the elements in it.</summary>
    private sealed class Element(int kind, Element? around)
    {
        public int Kind { get; } = kind;
        public Element? Around { get; } = around;
        public HashSet<string> Own { get; } = new(CobolNames.Comparer);
        public HashSet<string> Reaching { get; } = new(CobolNames.Comparer);

        public bool Declares(string word)
        {
            if (Own.Contains(word)) return true;
            for (var element = Around; element is not null; element = element.Around)
                if (element.Reaching.Contains(word)) return true;
            return false;
        }
    }

    private enum Part { Elsewhere, SpecialNames, Repository, FileControl, Data, Screens, Reports, Procedure }

    private readonly EditionInfo _edition;

    /// <summary>Where each element's text begins, or goes on after an element it holds, in the order of the text.</summary>
    private readonly List<(int Start, Element Element)> _extents = [];

    internal ProgramWords(ITokenStream stream, EditionInfo edition)
    {
        _edition = edition;
        Read(TokenSpan.DefaultChannelTokens(stream));
    }

    /// <summary>Does the source element that holds <paramref name="word"/> name something with it, or an element around it whose name reaches it?</summary>
    internal bool AreTheProgramsOwn(IToken word) => CanBeAName(word) && Declares(word.StartIndex, word.Text);

    /// <summary>Does the source element that holds the character <paramref name="position"/> of the text name something with <paramref name="word"/>, or an element around it whose name
    /// reaches it?</summary>
    internal bool Declares(int position, string word) => At(position).Declares(word);

    private bool CanBeAName(IToken word) => word.Type == CobolLexer.IDENTIFIER || ReservedWordSet.Default.AdmitsAsUserWord(CobolNames.UpperFold(word.Text), _edition);

    private Element At(int position)
    {
        int low = 0, high = _extents.Count - 1;
        while (low < high)
        {
            int middle = (low + high + 1) / 2;
            if (_extents[middle].Start <= position) low = middle;
            else high = middle - 1;
        }
        return _extents[low].Element;
    }

    private void Read(IReadOnlyList<IToken> tokens)
    {
        var element = new Element(0, null);
        _extents.Add((0, element));
        var part = Part.Elsewhere;
        List<string> record = [];                                   // the names of the record description entry, or of the file and its records
        bool recordIsGlobal = false, fileIsGlobal = false;

        void Declare(IToken word, bool reaching)
        {
            element.Own.Add(word.Text);
            // A method refers to the names of its object and class, whatever they name.
            if (reaching || element.Kind is CobolLexer.CLASS or CobolLexer.FACTORY or CobolLexer.OBJECT or CobolLexer.INTERFACE) element.Reaching.Add(word.Text);
        }
        void DeclareInRecord(IToken word)
        {
            Declare(word, reaching: false);
            record.Add(word.Text);
        }
        void EndRecord()
        {
            if (recordIsGlobal || fileIsGlobal) element.Reaching.UnionWith(record);
            record.Clear();
            recordIsGlobal = false;
        }
        void EndSection()
        {
            EndRecord();
            fileIsGlobal = false;
        }

        for (int i = 0; i < tokens.Count; i++)
        {
            var token = tokens[i];
            int previous = i > 0 ? tokens[i - 1].Type : CobolLexer.DOT, next = i + 1 < tokens.Count ? tokens[i + 1].Type : TokenConstants.EOF;
            bool begins = previous == CobolLexer.DOT;

            if ((begins || previous == CobolLexer.DIVISION) && next == CobolLexer.DOT && DefinitionExtents.KindOpenedBy(token.Type) is { } kind
                && (kind is not (CobolLexer.FACTORY or CobolLexer.OBJECT) || element.Kind == CobolLexer.CLASS))
            {
                EndSection();
                part = Part.Elsewhere;
                var header = i >= 3 && tokens[i - 2].Type == CobolLexer.DIVISION ? tokens[i - 3] : token;      // IDENTIFICATION DIVISION. is of the element
                _extents.Add((header.StartIndex, element = new(kind, element)));
                if (kind is CobolLexer.FACTORY or CobolLexer.OBJECT) continue;
                // PROGRAM-ID. name; METHOD-ID. GET PROPERTY name; CLASS-ID. name USING parameter: the words between them are none the vendors' words are written as.
                for (i += 2; i < tokens.Count && tokens[i].Type != CobolLexer.DOT; i++) Declare(tokens[i], reaching: true);
                continue;
            }
            if (previous == CobolLexer.END && DefinitionExtents.KindEndedBy(token, CobolWordsMap.Empty) is { } ended && Open(element, ended) is { Around: { } around })
            {
                EndSection();
                part = Part.Elsewhere;
                while (i < tokens.Count - 1 && tokens[i].Type != CobolLexer.DOT) i++;
                _extents.Add((tokens[i].StartIndex, element = around));      // the name in the marker is of the element it ends
                continue;
            }
            if (token.Type == CobolLexer.DIVISION)
            {
                EndSection();
                part = previous switch { CobolLexer.PROCEDURE => Part.Procedure, CobolLexer.DATA => Part.Data, _ => Part.Elsewhere };
                continue;
            }
            if (token.Type == CobolLexer.SECTION && part != Part.Procedure)
            {
                EndSection();
                part = part is not (Part.Data or Part.Screens or Part.Reports) ? Part.Elsewhere
                    : previous switch { CobolLexer.SCREEN => Part.Screens, CobolLexer.REPORT => Part.Reports, _ => Part.Data };
                continue;
            }
            switch (part)
            {
                case Part.Elsewhere or Part.SpecialNames or Part.Repository or Part.FileControl when begins && next == CobolLexer.DOT:
                    part = token.Type switch
                    {
                        CobolLexer.SPECIAL_NAMES => Part.SpecialNames,
                        CobolLexer.REPOSITORY => Part.Repository,
                        CobolLexer.FILE_CONTROL => Part.FileControl,
                        _ => Part.Elsewhere,
                    };
                    break;
                case Part.SpecialNames or Part.Repository when token.Type != CobolLexer.DOT:
                    Declare(token, reaching: true);
                    break;
                // SELECT [OPTIONAL] file-name; RECORD KEY record-key-name SOURCE
                case Part.FileControl when previous == CobolLexer.SELECT && token.Type != CobolLexer.OPTIONAL || previous == CobolLexer.OPTIONAL || next == CobolLexer.SOURCE:
                    Declare(token, reaching: false);
                    break;
                case Part.Data or Part.Screens or Part.Reports when begins && token.Type == CobolLexer.INTEGERLIT:
                    // An entry of level 1, 77 or 78 begins a record, and the entries after it are of the record.
                    if (int.TryParse(token.Text, out int level) && level is 1 or 77 or 78) EndRecord();
                    // In the screen and report sections a word after the level-number begins a clause where it can (HIGHLIGHT, COL 5).
                    if (next == CobolLexer.IDENTIFIER || part == Part.Data && next != CobolLexer.DOT) DeclareInRecord(tokens[++i]);
                    break;
                case Part.Data or Part.Reports when begins && token.Type is CobolLexer.FD or CobolLexer.SD or CobolLexer.RD or CobolLexer.CD && next != CobolLexer.DOT:
                    EndSection();
                    DeclareInRecord(tokens[++i]);
                    for (int at = i + 1; at < tokens.Count && tokens[at].Type != CobolLexer.DOT; at++)
                        if (token.Type == CobolLexer.CD) Declare(tokens[at], reaching: false);      // the data items the entry names
                        else fileIsGlobal |= tokens[at].Type == CobolLexer.GLOBAL;
                    break;
                case Part.Data or Part.Screens or Part.Reports when token.Type == CobolLexer.GLOBAL:
                    recordIsGlobal = true;
                    break;
                case Part.Data when token.Type == CobolLexer.INDEXED:
                    // Every word that can be a name is an index-name, one a vendor has for a usage too: the clause after the list begins with a word that cannot.
                    if (next == CobolLexer.BY) i++;
                    while (i + 1 < tokens.Count && (tokens[i + 1].Type == CobolLexer.COMMA || CanBeAName(tokens[i + 1]) && char.IsLetter(tokens[i + 1].Text[0]))) DeclareInRecord(tokens[++i]);
                    break;
                case Part.Procedure when begins && next is CobolLexer.DOT or CobolLexer.SECTION:
                    Declare(token, reaching: false);
                    break;
            }
        }
        EndRecord();
    }

    /// <summary>The innermost element of <paramref name="kind"/> that is open, or null.</summary>
    private static Element? Open(Element element, int kind)
    {
        for (var open = element; open is { Around: not null }; open = open.Around)
            if (open.Kind == kind) return open;
        return null;
    }
}
