using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⭐ THE UNITS A DEBUGGING-LINE DIRECTION CAN CHANGE (§1985:VI.7.3, kb/Work PB6814). The "with or without" check
/// parses the program again with its debugging lines read the other way. A debugging line is part of one source unit's text,
/// and the other reading changes the tokens of that line only, so a source unit (a top-level program, class or interface of
/// the compilation group, with the programs nested in it) that holds none of those lines parses to the same tree in both
/// readings: it is the unit the main parse already accepted. Only the units that hold a debugging line of the direction are
/// parsed again, as a compilation group of their own, by the one whole-group pass
/// (<see cref="CobolTokenStream.ParsePass"/>), so a program of many units pays for the unit it changed, never for the others.
/// <para>A reading that cannot be placed answers the whole stream: a debugging line outside every unit's lines (between two
/// units, where the other reading puts tokens no unit holds), or a unit that shares a line with its neighbour, whose tokens a
/// line range would cut apart. Then the check parses the whole program as it always did, so the verdict is never taken from a
/// slice that left something out.</para></summary>
internal static class DebuggingLineUnits
{
    /// <summary>The tokens of <paramref name="stream"/> that belong to the units of <paramref name="tree"/> holding a line of
    /// <paramref name="debuggingLines"/>, in stream order, ended by the stream's own EOF; null when the whole stream must be
    /// parsed (see the type's remarks), or when the units holding a line are every unit, since a slice would save nothing.
    /// The unit's extent is its source LINES, so the same ranges slice a stream lexed again from other text with the same
    /// lines (the debugging lines taken as source).</summary>
    public static List<IToken>? Slice(CobolParserCore.CompilationUnitContext tree, IEnumerable<int> debuggingLines,
        IList<IToken> stream)
    {
        var units = Extents(tree);
        if (units is null || units.Count < 2) return null;
        var holding = new bool[units.Count];
        foreach (int line in debuggingLines)
        {
            int at = units.FindIndex(u => u.First <= line && line <= u.Last);
            if (at < 0) return null;
            holding[at] = true;
        }
        if (holding.All(h => h) || !holding.Any(h => h)) return null;
        var slice = new List<IToken>();
        foreach (var token in stream)
        {
            if (token.Type == TokenConstants.EOF
                || units.Where((u, i) => holding[i] && u.First <= token.Line && token.Line <= u.Last).Any())
                slice.Add(token);
        }
        return slice;
    }

    /// <summary>The first and last source line of each top-level unit of the group, in order; null when two units share a
    /// line (a line range could not tell their tokens apart) or a unit has no tokens.</summary>
    private static List<(int First, int Last)>? Extents(CobolParserCore.CompilationUnitContext tree)
    {
        var units = new List<(int First, int Last)>();
        foreach (var group in tree.compilationGroup())
            foreach (var child in group.children.OfType<ParserRuleContext>())
            {
                if (child.Start is null || child.Stop is null || child.Stop.Type == TokenConstants.EOF) return null;
                units.Add((child.Start.Line, child.Stop.Line));
            }
        for (int i = 1; i < units.Count; i++)
            if (units[i].First <= units[i - 1].Last) return null;
        return units;
    }
}
