// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Listing;

/// <summary>
/// One index places every position: a resultant line (a token's line, a statement's cursor)
/// becomes a listing line through this index and nowhere else. A resultant line lies in the innermost inclusion whose
/// resultant range holds it (<see cref="TextInclusion.Holds"/>), so a copybook copied twice is two blocks with a right answer
/// for "which one"; its origin (<see cref="SourceLineMap.Origin"/>) names the physical line within that inclusion.
/// <para>One resultant line can hold the text of several library texts, none of them inside another: a REPLACE match that begins in one and ends in
/// a later one joins their lines (§2023:7.2.4.4 GR8). The line then lies in each of them, and a position of it in the one whose file its
/// origin names.</para>
/// </summary>
internal sealed class ListingLineIndex
{
    private readonly Dictionary<(int Inclusion, int FileLine), int> _listingLine = [];
    private readonly Dictionary<int, TextInclusion> _inclusions;
    private readonly int[] _innermost;   // per 1-based resultant line: the innermost inclusion holding it, 0 for none
    private readonly Dictionary<int, List<int>> _before = [];   // of a resultant line several texts share: those before the last, in the order of the text
    private readonly string _sourceFile;
    private readonly SourceLineMap _lineMap;

    public ListingLineIndex(IReadOnlyList<LineDraft> drafts, IReadOnlyList<TextInclusion> inclusions, string sourceFile,
        SourceLineMap lineMap)
    {
        foreach (var draft in drafts) _listingLine[(draft.Inclusion ?? 0, draft.FileLine)] = draft.Number;
        _inclusions = inclusions.ToDictionary(i => i.Id);
        _sourceFile = sourceFile;
        _lineMap = lineMap;
        _innermost = new int[lineMap.Count + 1];
        foreach (var inclusion in inclusions.Where(i => i.ResultantFirst > 0).OrderBy(i => i.Depth))
            for (int r = inclusion.ResultantFirst; r <= Math.Min(inclusion.ResultantLast, lineMap.Count); r++)
            {
                if (_innermost[r] is not 0 and var held && !IsAround(held, inclusion))
                {
                    if (!_before.TryGetValue(r, out var before)) _before[r] = before = [];
                    before.Add(held);
                }
                _innermost[r] = inclusion.Id;
            }
    }

    /// <summary>Whether inclusion <paramref name="id"/> is one <paramref name="inclusion"/> stands in.</summary>
    private bool IsAround(int id, TextInclusion inclusion)
    {
        for (int? at = inclusion.Parent; at is { } parent; at = _inclusions[parent].Parent)
            if (parent == id) return true;
        return false;
    }

    /// <summary>How many resultant lines there are.</summary>
    public int ResultantLines => _lineMap.Count;

    /// <summary>The listing line of 1-based resultant <paramref name="line"/>, or null when it names no listed physical line.</summary>
    public int? Of(int line) => _lineMap.Origin(line) is { } origin ? Of(line, origin, first: true) : null;

    /// <summary>The listing line of physical <paramref name="origin"/> in the text resultant <paramref name="line"/> belongs to:
    /// the innermost inclusion holding the line whose file is the origin's, else the source; null when that text lists no such
    /// line. A resultant line's own origin is the physical line of its first stretch; a position further along it (a continuation
    /// line's text, joined onto it) may name another physical line of the same text, and is placed in the same inclusion.</summary>
    public int? Of(int line, SourceOrigin origin) => Of(line, origin, first: _lineMap.Origin(line) == origin);

    /// <summary>The same, <paramref name="first"/> saying which text answers when one library text copied twice gives the line twice: the earlier for the line's
    /// first stretch, the later for a position further along.</summary>
    private int? Of(int line, SourceOrigin origin, bool first)
    {
        if (line < 1 || line >= _innermost.Length) return null;
        if (!_before.TryGetValue(line, out var before)) return Within(_innermost[line], origin);
        var texts = before.Append(_innermost[line]);
        foreach (int text in first ? texts : texts.Reverse())
            if (Within(text, origin) is { } placed) return placed;
        return null;
    }

    /// <summary>The listing line of physical <paramref name="origin"/> in the text of <paramref name="innermost"/> (null: the source)
    /// or, when that is another file, in the nearest text around it that is the origin's file.</summary>
    public int? Within(int? innermost, SourceOrigin origin)
    {
        int inclusion = innermost ?? 0;
        // A line inside an inclusion's range whose origin is another file (a framing line of a nested COPY) belongs to the
        // nearest enclosing text that is that file.
        while (inclusion != 0 && _inclusions[inclusion].File != origin.File) inclusion = _inclusions[inclusion].Parent ?? 0;
        if (inclusion == 0 && origin.File != _sourceFile) return null;
        return _listingLine.TryGetValue((inclusion, origin.Line), out int number) ? number : null;
    }

    /// <summary>The place of a diagnostic's location: the listing line of the physical line
    /// <paramref name="at"/> names. A location located from a resultant line of this index's frame (<see cref="SourceLocation.Frame"/>,
    /// the map the listed pass's parse and bind located through) is placed in the inclusion that resultant line belongs to, so a
    /// diagnostic in the second copy of a copybook copied twice is placed in the second block; any other (a text stage's own
    /// numbering, or none) in the first text that lists that physical line. Null when no listed text holds it.</summary>
    public int? Place(SourceLocation at)
    {
        var origin = new SourceOrigin(at.FileName, at.Line + 1);
        if (at.Frame == _lineMap.Frame && at.ResultantLine > 0 && Of(at.ResultantLine, origin) is { } placed) return placed;
        if (origin.File == _sourceFile && Of(null, origin.Line) is { } inSource) return inSource;
        foreach (var inclusion in _inclusions.Values.Where(i => i.File == origin.File).OrderBy(i => i.Id))
            if (Of(inclusion.Id, origin.Line) is { } inCopy) return inCopy;
        return null;
    }

    /// <summary>The listing line of 1-based <paramref name="fileLine"/> of <paramref name="inclusion"/> (null: the source).</summary>
    public int? Of(int? inclusion, int fileLine) =>
        _listingLine.TryGetValue((inclusion ?? 0, fileLine), out int number) ? number : null;

    /// <summary>The physical point of resultant <paramref name="line"/> and 0-based <paramref name="column"/>: where a token
    /// was laid out, in its file's own column (<see cref="OriginSpan.LaidOutAt"/>).</summary>
    public SourcePoint? PointAt(int line, int column) => _lineMap.PointAt(line, column)?.LaidOutAt;

    /// <summary>Whether a text stage omitted resultant <paramref name="line"/> (a false conditional-compilation branch).</summary>
    public bool IsOmitted(int line) => _lineMap.IsOmitted(line);
}
