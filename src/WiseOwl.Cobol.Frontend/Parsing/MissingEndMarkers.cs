// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The end markers of class, factory, object, interface and method definitions that a source text forgot, as a fact of the token stream. The general formats (ISO §2023:10.6.1)
/// say which definition can hold which: a class definition a factory and an object definition, each of those and an interface definition methods, and a method none. So where a
/// header stands that an open definition cannot hold (<c>METHOD-ID. M2.</c> or <c>OBJECT.</c> inside a method, <c>PROGRAM-ID.</c> inside a class), where the end marker of a
/// definition around it stands, or where the text ends, the open definition's own marker is missing. The stream then carries that marker (<see cref="VirtualTokens"/>), so the
/// parse reads the text as its author meant it, and the fault is reported once, at that place (<see cref="Report"/>).
/// <para>A program can hold the program written after it, so where the marker of one is missing only the markers further on say. The marker of a program that holds others, with none of theirs
/// after it, says that they lack theirs (§2023:10.7.3 SR3), and the stream carries those too: a program has then the place in the nest that its text gives it. <c>EndMarkerPass</c>, which
/// screens the markers of programs and functions in the tree, reports them at the program.</para>
/// </summary>
/// <param name="At">The token the markers are missing before: the first of the header or marker that follows, or the end of the text.</param>
/// <param name="Missing">The markers, innermost first, as the source would write them.</param>
/// <param name="Before">What stands there, as the source writes it.</param>
/// <param name="Alone">The one definition without a marker holds no other and none follows it, so only its general format asks for the marker.</param>
internal sealed record MissingEndMarkers(IToken At, IReadOnlyList<string> Missing, string Before, bool Alone)
{
    /// <summary>A definition the text has opened and not ended: the word its end marker names, and the name it declares, null for a definition or a marker without one.</summary>
    private sealed class Open(int kind, IToken? name)
    {
        public int Kind => kind;
        public IToken? Name => name;

        /// <summary>It has held another definition.</summary>
        public bool Holds { get; set; }

        public string Marker => $"END {WordOf(kind)}" + (name is null ? "" : $" {WrittenSource.Of(name)}");
    }

    /// <summary>A token of a virtual end marker, told by its type from a virtual separator period that stands alone.</summary>
    internal sealed class MarkerToken(IToken before) : CommonToken(before);

    /// <summary>Inserts the missing end markers into <paramref name="stream"/> (a filled stream that no parse has consumed) and answers them in source order. A text that has its
    /// markers gets none. At an edition without classes their words are user-defined and only programs are looked for.</summary>
    internal static IReadOnlyList<MissingEndMarkers> InsertInto(CommonTokenStream stream, EditionInfo edition, CobolWordsMap words)
    {
        InsertProgramMarkers(stream, words);
        if (!ConstructRegistry.IsAvailable(edition, Constructs.ClassDefinition2002)) return [];
        var found = new List<MissingEndMarkers>();
        var inserted = new List<(int Before, IToken Token)>();
        var open = new List<Open>();   // the innermost last
        IToken? previous = null;
        IToken? division = null;   // the IDENTIFICATION of a division header that ends at the previous token
        for (var token = TokenSpan.NextDefault(stream, -1); token is not null; token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            if (token.Type == TokenConstants.EOF)
            {
                Close(open.Count, token, "the end of the source text", endsText: true);
                break;
            }
            if (previous is { Type: CobolLexer.END } end && DefinitionExtents.KindEndedBy(token, words) is { } kindEnded and not CobolLexer.PROGRAM)
            {
                int ended = open.FindLastIndex(d => d.Kind == kindEnded);
                if (ended >= 0)
                {
                    Close(open.Count - ended - 1, end, $"END {WordOf(kindEnded)}", endsText: false);
                    open.RemoveAt(ended);
                }
            }
            else if (previous is { Type: CobolLexer.END } && DefinitionExtents.LastWordOfABrokenMarker(stream, previous, words) is { } broken)
            {
                int ended = open.FindLastIndex(d => string.Equals(d.Name?.Text, broken.Text, StringComparison.OrdinalIgnoreCase));
                if (ended >= 0)
                {
                    Close(open.Count - ended - 1, previous, open[ended].Marker, endsText: false);
                    open.RemoveAt(ended);
                }
            }
            else if (previous is null or { Type: CobolLexer.DOT } && DefinitionExtents.KindOpenedBy(token.Type) is { } kind
                     && TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: CobolLexer.DOT } period && IsHeader(stream, period, kind, out var name))
            {
                // The definition that can hold the one this header opens. A unit of the compilation group stands in none, and a header with no place in what is open is
                // another fault.
                bool isUnit = DefinitionExtents.IsAUnit(kind);
                int holder = isUnit ? -1 : open.FindLastIndex(d => DefinitionExtents.Holds(d.Kind, kind));
                if (isUnit || holder >= 0)
                {
                    Close(open.Count - holder - 1, division ?? token, WrittenSource.Of(token) + (name is null ? "" : $" {WrittenSource.Of(name)}"), endsText: false);
                    if (holder >= 0) open[holder].Holds = true;
                    if (kind != CobolLexer.PROGRAM) open.Add(new Open(kind, name));
                }
            }
            division = token.Type == CobolLexer.DOT && previous is { Type: CobolLexer.DIVISION } header
                && TokenSpan.PreviousDefault(stream, header.TokenIndex) is { Type: CobolLexer.IDENTIFICATION } identification ? identification : null;
            previous = token;
        }
        VirtualTokens.Insert(stream, inserted);
        return found;

        void Close(int count, IToken at, string before, bool endsText)
        {
            if (count == 0) return;
            var missing = open.GetRange(open.Count - count, count);
            missing.Reverse();
            open.RemoveRange(open.Count - count, count);
            found.Add(new(at, [.. missing.Select(static d => d.Marker)], before, Alone: endsText && missing is [{ Holds: false }]));
            foreach (var definition in missing) inserted.AddRange(Marker(at, definition.Kind, WordOf(definition.Kind)!, definition.Name));
        }
    }

    /// <summary>The tokens of the end marker of a definition, each before the token <paramref name="at"/>.</summary>
    private static IEnumerable<(int Before, IToken Token)> Marker(IToken at, int kind, string word, IToken? name)
    {
        yield return Put(CobolLexer.END, "END");
        yield return Put(kind, word);
        if (name is not null) yield return Put(name.Type, WrittenSource.Of(name));
        yield return Put(CobolLexer.DOT, ".");

        (int, IToken) Put(int type, string text) => (at.TokenIndex, VirtualTokens.At(new MarkerToken(at), type, text));
    }

    /// <summary>Inserts the marker of each program that a program ended after it holds, and that has none.</summary>
    private static void InsertProgramMarkers(CommonTokenStream stream, CobolWordsMap words)
    {
        var programs = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        var steps = new List<(IToken Word, IToken Name, bool Ends)>();     // each PROGRAM-ID, FUNCTION-ID and class or interface header, and each END PROGRAM and END FUNCTION
        IToken? previous = null;
        for (var token = TokenSpan.NextDefault(stream, -1); token is { Type: not TokenConstants.EOF }; token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            if (previous is { Type: CobolLexer.END } && token.Type is CobolLexer.PROGRAM or CobolLexer.FUNCTION)
            {
                if (TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: not CobolLexer.DOT } name && !DefinitionExtents.NamesNoDefinition(stream, token)) steps.Add((previous, name, true));
            }
            else if (previous is null or { Type: CobolLexer.DOT } && token.Type is CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID or CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID
                     && TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: CobolLexer.DOT } period && TokenSpan.NextDefault(stream, period.TokenIndex) is { } name)
            {
                steps.Add((token, name, false));
                programs.Add(name.Text);
            }
            else if (previous is { Type: CobolLexer.END } && DefinitionExtents.LastWordOfABrokenMarker(stream, previous, words) is { } broken && programs.Contains(broken.Text))
                steps.Add((previous, broken, true));
            previous = token;
        }
        var lastMarker = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);     // where the last marker of each name stands
        foreach (var step in steps)
            if (step.Ends) lastMarker[step.Name.Text] = step.Word.TokenIndex;
        var inserted = new List<(int Before, IToken Token)>();
        var open = new List<(IToken Word, IToken Name, bool Ends)>();   // the innermost last
        foreach (var step in steps)
        {
            if (!step.Ends)
            {
                if (step.Word.Type is CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID) open.Clear();
                else open.Add(step);
                continue;
            }
            int ended = open.FindLastIndex(d => string.Equals(d.Name.Text, step.Name.Text, StringComparison.OrdinalIgnoreCase));
            if (ended < 0) ended = open.Count - 1;     // a marker with a wrong name
            if (ended < 0) continue;
            var inside = open[(ended + 1)..];
            if (inside.TrueForAll(d => d.Word.Type == CobolLexer.PROGRAM_ID && !(lastMarker.TryGetValue(d.Name.Text, out int later) && later > step.Word.TokenIndex)))
                foreach (var program in Enumerable.Reverse(inside)) inserted.AddRange(Marker(step.Word, CobolLexer.PROGRAM, "PROGRAM", program.Name));
            else ended = open.Count - 1;     // the markers are in the wrong order, and the grammar pairs each with the innermost program
            open.RemoveRange(ended, open.Count - ended);
        }
        VirtualTokens.Insert(stream, inserted);
    }

    /// <summary>Whether the header word before <paramref name="period"/> opens a definition of <paramref name="kind"/>: a FACTORY or OBJECT paragraph as it stands, every other when
    /// a name follows. <paramref name="name"/> is the name the end marker repeats, none for a factory or object definition and for a method that is written with GET or SET
    /// PROPERTY (§2023:10.7.3 SR5).</summary>
    private static bool IsHeader(ITokenStream stream, IToken period, int kind, out IToken? name)
    {
        name = null;
        if (kind is CobolLexer.FACTORY or CobolLexer.OBJECT) return true;
        if (TokenSpan.NextDefault(stream, period.TokenIndex) is not { } word) return false;
        if (kind == CobolLexer.METHOD && TokenSpan.NextDefault(stream, word.TokenIndex) is { Type: CobolLexer.PROPERTY }) return true;
        if (!ParserGrammarFacts.IsProcedureNameToken(word.Type)) return false;
        name = word;
        return true;
    }

    /// <summary>The word that ends a definition of <paramref name="kind"/>, or null for a word that ends none of these.</summary>
    private static string? WordOf(int kind) => kind switch
    {
        CobolLexer.CLASS => "CLASS",
        CobolLexer.FACTORY => "FACTORY",
        CobolLexer.OBJECT => "OBJECT",
        CobolLexer.INTERFACE => "INTERFACE",
        CobolLexer.METHOD => "METHOD",
        _ => null,
    };

    /// <summary>The one report of the fault, at <see cref="At"/>.</summary>
    internal ParseError Report(EditionInfo edition) => new(DiagnosticDescriptors.COBOL2793.Code, DiagnosticDescriptors.COBOL2793.Format(
        $"{string.Join(" and ", Missing)} {(Missing.Count == 1 ? "is" : "are")} missing before {Before}: "
        + (Alone
            ? $"the general format of the definition prints its end marker without brackets ({edition.CiteRule("§2002:10.5.1", "§2023:10.6.1", "§2002:10.5.1", "§2014:10.6.1")})"
            : "an end marker shall be present in every source unit that contains, is contained in, or precedes another source unit "
              + $"({edition.CiteRule("§2002:10.6.2 SR1", "§2023:10.7.3 SR1", "§2002:10.6.2 SR1", "§2014:10.7.2 SR1")})")));
}
