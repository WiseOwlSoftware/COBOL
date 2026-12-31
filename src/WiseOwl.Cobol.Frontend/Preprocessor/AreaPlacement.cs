// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Frozen;
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>Where a text stands with respect to the areas of a fixed-form line. ANSI X3.23-1985 split
/// the program-text area into area A (positions 8-11, <see cref="FixedFormLine.AreaAWidth"/>) and area B (positions 12 to
/// margin R) and placed every item by where it begins (an area-A item by the area it starts in, other text by the line it begins); ISO/IEC 1989:2002 removed the split (ISO §2023:6.3.1), so only
/// a COBOL-85 reading asks.</summary>
public enum AreaPlacement
{
    /// <summary>The text has no area: its line was read in free form (§2023:6.4.1), or no source line holds it.</summary>
    None,

    /// <summary>The text is the first text of its fixed-form line, and it begins in area A.</summary>
    BeginsLineInAreaA,

    /// <summary>The text is the first text of its fixed-form line, and it begins in area B.</summary>
    BeginsLineInAreaB,

    /// <summary>The text follows other text of its fixed-form line, and it begins in area A (positions 8-11): the
    /// standard says where an area-A item "starts", not that it begins the line (§1985:IV.7.3.3), so `X. Y.` with Y in
    /// position 11 places Y in area A.</summary>
    WithinLineInAreaA,

    /// <summary>The text follows other text of its fixed-form line, and it begins in area B.</summary>
    WithinLineInAreaB,
}

/// <summary>The COBOL-85 area of a fixed-form position (<see cref="ReferenceFormatMap.AreaAt"/>).</summary>
public enum FixedFormArea
{
    /// <summary>The position has no area: its line was read in free form (§2023:6.4.1), or no source line holds it.</summary>
    None,

    /// <summary>Area A, positions 8-11.</summary>
    A,

    /// <summary>Area B, position 12 to margin R.</summary>
    B,
}

/// <summary>
/// The area of a resultant position: the one composition of the compilation's resultant-line map
/// with the reference-format map of every text it read. An item's place in the resultant program decides it, because the
/// syntactic correctness of the program "cannot be determined until all COPY and REPLACE statements have been completely
/// processed" (§1985:XII.2.4 GR8): whether a token begins its line is a fact of the resultant lines, which its asker reads
/// from the token stream, and the area it begins in is that of the place it was laid out at
/// (<see cref="OriginSpan.LaidOutAt"/>), where the user wrote it, through COPY, REPLACE and the fixed-form logical
/// conversion alike, except that a word of pseudo-text-2 a replacement places takes the area it was written in
/// (§1985:XII.2.4 GR9: it "begins in the same area of the resultant program as it appears in pseudo-text-2") while
/// identifier-2, literal-2 and word-2 take the area of the text they replace (the same rule). Built by the front end for
/// the parse it returns (<see cref="Pipeline.FrontendResult.Areas"/>); the COBOL-85 area-placement rules are its consumer.
/// </summary>
public sealed class FixedFormAreas(SourceLineMap lineMap, IReadOnlyDictionary<string, ReferenceFormatMap> formats)
    : IMarginRCutLocator
{
    /// <summary>The resultant-line → source-origin map of the pass these areas describe: built by the preprocessing chain (fixed-form
    /// continuation joins, conditional compilation, COPY, REPLACE, the stages that change line counts), consulted by every
    /// user-facing position of the parse (<see cref="Pipeline.FrontendResult.LineMap"/> is this value).</summary>
    public SourceLineMap LineMap => lineMap;

    /// <summary>No text has an area: the map of a compilation that read no fixed-form text.</summary>
    public static FixedFormAreas None { get; } = new(SourceLineMap.Identity("<source>", 0), new Dictionary<string, ReferenceFormatMap>());

    /// <summary>Where the text at 0-based resultant <paramref name="column"/> of 1-based resultant
    /// <paramref name="line"/> (an ANTLR token's position) stands with respect to COBOL-85's areas, given whether it
    /// <paramref name="beginsLine"/>: is the first text of its resultant line. <paramref name="writtenElsewhere"/> is the
    /// place the text was laid out at when that is not where it stands (<see cref="OriginSpan.Layout"/>), so a diagnostic
    /// can name the place whose area it judged.</summary>
    public AreaPlacement PlacementAt(int line, int column, bool beginsLine, out SourcePoint? writtenElsewhere)
    {
        writtenElsewhere = null;
        if (lineMap.PointAt(line, column) is not { } span) return AreaPlacement.None;
        var at = span.LaidOutAt;
        if (!formats.TryGetValue(at.Origin.File, out var map)) return AreaPlacement.None;
        writtenElsewhere = span.Layout;
        return map.AreaAt(at.Origin.Line, at.Column) switch
        {
            FixedFormArea.None => AreaPlacement.None,
            FixedFormArea.A => beginsLine ? AreaPlacement.BeginsLineInAreaA : AreaPlacement.WithinLineInAreaA,
            _ => beginsLine ? AreaPlacement.BeginsLineInAreaB : AreaPlacement.WithinLineInAreaB,
        };
    }

    /// <summary>The last resultant line <paramref name="token"/> occupies (a token may span lines): the line a token after it
    /// must stand below to begin its own line. The one reading of "begins its line" over tokens in text order, shared by the
    /// parse (<see cref="LineOpeningsInAreaA"/>) and the COBOL-85 area screen (<c>AreaPlacementPass</c>).</summary>
    public static int LastLineOf(IToken token)
        => token.Line + (token.Text is { } text ? text.AsSpan().Count('\n') : 0);

    /// <summary>The tokens that begin their fixed-form line in area A: the indexes of the default-channel
    /// tokens of <paramref name="tokens"/> (a filled stream, in text order) that no earlier program text precedes on their
    /// resultant line (§1985:XII.2.4 GR8, as <see cref="PlacementAt"/> reads it) and that begin in area A. The parse asks it:
    /// in the COBOL-85 reference format a text that begins its line in area A begins an area-A item or an entry, never the
    /// continuation of the entry before it, which goes on "in area B of the next nonblank line" (§1985:IV.7.3.3), so the
    /// parser's operand positions do not take such a token and a separator period forgotten before it is reported where it
    /// is missing. Empty when <paramref name="hasAreas"/> is false: from COBOL-2002 on the program-text area has no areas
    /// (§2023:6.3.1), and free form never had them (§2023:6.4.1).</summary>
    public IReadOnlySet<int> LineOpeningsInAreaA(IList<IToken> tokens, bool hasAreas)
    {
        if (!hasAreas || formats.Count == 0) return FrozenSet<int>.Empty;
        var openings = new HashSet<int>();
        int previousLine = 0;
        foreach (var token in tokens)
        {
            if (token.Channel != TokenConstants.DefaultChannel || token.Type == TokenConstants.EOF || VirtualTokens.IsVirtual(token)) continue;
            bool beginsLine = token.Line != previousLine;
            previousLine = LastLineOf(token);
            if (beginsLine && PlacementAt(token.Line, token.Column, beginsLine: true, out _) == AreaPlacement.BeginsLineInAreaA)
                openings.Add(token.TokenIndex);
        }
        return openings;
    }

    /// <summary>What the §2023:6.5 logical conversion recorded of physical line <paramref name="line"/> (1-based) of
    /// <paramref name="file"/> (<see cref="ReferenceFormatMap.KindAt"/>), or null when the pass read no such text or line. The
    /// COBOL-85 placement of comment lines (§1985:IV.7.2.4 p1) reads it: a comment line is no token, so only the
    /// conversion's record knows where one stands.</summary>
    public PhysicalLineKind? KindAt(string file, int line) =>
        formats.TryGetValue(file, out var map) && line >= 1 && line <= map.PhysicalText.Count ? map.KindAt(line) : null;

    /// <summary>The physical lines (file, 1-based line) a text stage omitted (<see cref="LineOrigin.Omitted"/>): the compiler
    /// never read what they hold.</summary>
    public HashSet<(string File, int Line)> OmittedPhysicalLines()
    {
        var omitted = new HashSet<(string File, int Line)>();
        foreach (var origin in lineMap.Origins)
            if (origin.Omitted) omitted.Add((origin.Origin.File, origin.Origin.Line));
        return omitted;
    }

    /// <inheritdoc cref="IMarginRCutLocator.MarginRCutAt"/>
    /// <remarks>The line's cut is its <see cref="ReferenceFormatMap.CutAt"/>; a line a text stage omitted
    /// (<see cref="SourceLineMap.IsOmitted"/>) has none: the compiler never read what it holds.</remarks>
    public LocatedMarginRCut? MarginRCutAt(int line, int column)
    {
        if (lineMap.IsOmitted(line)) return null;
        var at = lineMap.Locate(line, column, fallbackFile: "");
        return formats.TryGetValue(at.FileName, out var map) && map.CutAt(at.Line + 1) is { } cut
            ? new LocatedMarginRCut(at, cut)
            : null;
    }
}
