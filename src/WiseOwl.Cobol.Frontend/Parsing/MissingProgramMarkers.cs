// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Where a program or function definition ends whose end marker the source text forgot. A program can hold the program written after it, so the grammar gives a unit without a
/// marker every unit that follows, and the rules of contained programs then refuse what is right in them. The markers further on say more (ISO §2023:10.7.3 SR1: "An end marker
/// shall be present in every source unit that contains, is contained in, or precedes another source unit"): a unit that no later marker ends contains nothing, for its marker
/// would stand after what it contains. So it ends before the next unit's header, or before the marker of the program that contains it, and the stream carries its marker there
/// (<see cref="VirtualTokens"/>).
/// <para>What a source writes for contained programs alone says that the unit without a marker does contain them, and only its marker at the end is missing: in it, the GLOBAL
/// clause or phrase, and where nothing contains it the NESTED phrase of a CALL (ISO §2023:14.9.4.3 SR15); in a program that nothing else can contain, the COMMON phrase, the
/// ANY LENGTH clause (§2023:13.18.2.3 SR2) and the NESTED keyword of FUNCTION MODULE-NAME (§2023:15.65.3 AR1).</para>
/// <para>The fault is reported by the passes that judge the units (<c>EndMarkerPass</c>, <c>SourceUnitShape</c>), to which a marker the source does not write is none
/// (<see cref="Cst.EndMarkerCst"/>).</para>
/// </summary>
internal static class MissingProgramMarkers
{
    /// <summary>A program or function definition of the text.</summary>
    /// <param name="Header">The first token of its header: of its IDENTIFICATION DIVISION where it writes that.</param>
    /// <param name="Name">The name it declares.</param>
    /// <param name="Kind">The word of its end marker, PROGRAM or FUNCTION.</param>
    /// <param name="Container">The definition open where it begins, the innermost; null for none.</param>
    /// <param name="IsContained">Its text says that a program contains it.</param>
    private sealed record Unit(IToken Header, IToken Name, int Kind, Unit? Container, bool IsContained)
    {
        public string Key { get; } = CobolNames.UpperFold(Name.Text);

        /// <summary>A written marker ends it.</summary>
        public bool IsEnded { get; set; }

        /// <summary>No written marker ends a definition it stands in.</summary>
        public bool IsInUnendedOnly { get; set; }

        /// <summary>It is written as the container of the units after it.</summary>
        public bool Contains { get; set; }

        /// <summary>The first token of the text it cannot hold: the header after it, or the END of its container's marker; null where the text ends.</summary>
        public IToken? EndsBefore { get; set; }
    }

    /// <summary>One header (<paramref name="Opens"/>) or one end marker, by its END, with the name it writes, null for none.</summary>
    private readonly record struct Step(IToken At, IToken? Name, int Kind, bool Opens, bool IsContained = false, bool IsGlobal = false, bool CallsNested = false);

    /// <summary>Inserts the markers into <paramref name="stream"/>, a filled stream that no parse has consumed. A text that has its markers gets none.</summary>
    internal static void InsertInto(CommonTokenStream stream, CobolWordsMap words)
    {
        var inserted = new List<(int Before, IToken Token)>();
        foreach (var run in Runs(stream, words))
            foreach (var unit in Units(run))
                if (!unit.IsEnded && unit.EndsBefore is { } next)
                    inserted.AddRange(MissingEndMarkers.Marker(next, unit.Kind, unit.Name));
        // Units that end at one place: the innermost, which is the last written, ends first.
        VirtualTokens.Insert(stream, [.. inserted.OrderBy(static i => i.Before)]);
    }

    /// <summary>The headers and end markers of each run of programs and functions, which a class or an interface ends: it stands in no program.</summary>
    private static List<List<Step>> Runs(CommonTokenStream stream, CobolWordsMap words)
    {
        var runs = new List<List<Step>> { new() };
        var declared = new HashSet<string>(StringComparer.OrdinalIgnoreCase);   // the names the headers of the last run write
        IToken? before = null, previous = null;
        IToken? division = null;   // the IDENTIFICATION of a division header that ends at the previous token
        for (var token = TokenSpan.NextDefault(stream, -1); token is { Type: not TokenConstants.EOF }; token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            var run = runs[^1];
            bool begins = previous is null or { Type: CobolLexer.DOT };
            if (begins && token.Type is (CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID))
            {
                runs.Add([]);
                declared.Clear();
            }
            // FUNCTION-ID is a user-defined word before COBOL-2002.
            else if (DefinitionExtents.IsAProgramId(token, previous) || begins && token.Type == CobolLexer.FUNCTION_ID)
            {
                division ??= previous is { Type: CobolLexer.DIVISION } && before is { Type: CobolLexer.IDENTIFICATION } ? before : null;
                var name = TokenSpan.NextDefault(stream, token.TokenIndex);
                if (name is { Type: CobolLexer.DOT }) name = TokenSpan.NextDefault(stream, name.TokenIndex);
                run.Add(new(division ?? token, name, token.Type == CobolLexer.PROGRAM_ID ? CobolLexer.PROGRAM : CobolLexer.FUNCTION, Opens: true));
                if (name is not null) declared.Add(name.Text);
            }
            // A marker with a wrong word in it ends the definition whose name it writes: it is another fault, and the marker is not missing.
            else if (previous is { Type: CobolLexer.END } && DefinitionExtents.LastWordOfABrokenMarker(stream, previous, words) is { } broken)
            {
                if (declared.Contains(broken.Text)) run.Add(new(previous, broken, CobolLexer.PROGRAM, Opens: false));
            }
            else if (previous is { Type: CobolLexer.END } && token.Type is (CobolLexer.PROGRAM or CobolLexer.FUNCTION))
            {
                if (!DefinitionExtents.NamesNoDefinition(stream, token))
                    run.Add(new(previous, TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: not CobolLexer.DOT } name ? name : null, token.Type, Opens: false));
            }
            // The marker of a program with the word of another definition.
            else if (previous is { Type: CobolLexer.END } && DefinitionExtents.KindEndedBy(token, words) is not null
                     && TokenSpan.NextDefault(stream, token.TokenIndex) is { } named && declared.Contains(named.Text))
                run.Add(new(previous, named, CobolLexer.PROGRAM, Opens: false));
            else if (token.Type is (CobolLexer.COMMON or CobolLexer.GLOBAL) && run is [.., { Opens: true } unit])
                run[^1] = token.Type == CobolLexer.COMMON ? unit with { IsContained = true } : unit with { IsGlobal = true };
            else if (token.Type == CobolLexer.LENGTH && previous is { Type: CobolLexer.ANY } && run is [.., { Opens: true, Kind: CobolLexer.PROGRAM } receiver])
                run[^1] = receiver with { IsContained = true };
            // NESTED is no reserved word (§2023:8.10): it is one after AS, and as the argument of MODULE-NAME.
            else if (previous is { Type: CobolLexer.AS } or { Text: "(" } && token.Text.Equals("NESTED", StringComparison.OrdinalIgnoreCase) && run is [.., { Opens: true } caller])
            {
                if (previous.Type == CobolLexer.AS) run[^1] = caller with { CallsNested = true };
                else if (before is not null && before.Text.Equals("MODULE-NAME", StringComparison.OrdinalIgnoreCase)) run[^1] = caller with { IsContained = true };
            }
            division = token.Type == CobolLexer.DOT && previous is { Type: CobolLexer.DIVISION } && before is { Type: CobolLexer.IDENTIFICATION } ? before : null;
            (before, previous) = (previous, token);
        }
        return runs;
    }

    /// <summary>The definitions of <paramref name="run"/>, the innermost of those that end at one place first. The end markers are read as <c>EndMarkerPass</c> judges them: a marker
    /// ends the innermost open unit of its name, and those inside it whose own markers do not follow have none; a marker that names no open unit is the innermost one's, misspelt.</summary>
    private static List<Unit> Units(List<Step> run)
    {
        var units = new List<Unit>();
        // A header without a name is another fault, and what the markers after it end is not known.
        if (run.Exists(static s => s.Opens && s.Name is (null or { Type: TokenConstants.EOF or CobolLexer.DOT }))) return units;
        var lastMarker = new Dictionary<string, int>(StringComparer.Ordinal);
        for (int i = 0; i < run.Count; i++)
            if (run[i] is { Opens: false, Name: { } name }) lastMarker[CobolNames.UpperFold(name.Text)] = i;
        var open = new List<Unit>();   // the innermost last
        for (int i = 0; i < run.Count; i++)
        {
            var step = run[i];
            if (step.Opens)
            {
                if (units is [.., { EndsBefore: null } last]) last.EndsBefore = step.At;
                var unit = new Unit(step.At, step.Name!, step.Kind, open.LastOrDefault(), step.IsContained) { Contains = step.IsGlobal || step.CallsNested && open.Count == 0 };
                units.Add(unit);
                open.Add(unit);
                continue;
            }
            if (open.Count == 0) continue;
            string? key = step.Name is { } named ? CobolNames.UpperFold(named.Text) : null;
            int ended = open.FindLastIndex(u => u.Key == key);
            if (ended >= 0 && !open.Skip(ended + 1).Any(u => lastMarker.TryGetValue(u.Key, out int later) && later > i))
            {
                foreach (var inner in open.Skip(ended + 1))
                    if (inner.Contains || inner.EndsBefore is null) inner.EndsBefore = step.At;
                open.RemoveRange(ended + 1, open.Count - ended - 1);
            }
            open[^1].IsEnded = true;
            open.RemoveAt(open.Count - 1);
        }
        foreach (var unit in units)   // a container comes before what it contains
        {
            unit.IsInUnendedOnly = unit.Container is null or { IsEnded: false, IsInUnendedOnly: true };
            if (unit is { IsContained: true, IsInUnendedOnly: true, Container: { } container }) container.Contains = true;
        }
        // What contains the units after it, and is not in another program, ends where the text does.
        foreach (var unit in open)
            if (unit.Contains) unit.EndsBefore = null;
        units.Reverse();
        return units;
    }
}
