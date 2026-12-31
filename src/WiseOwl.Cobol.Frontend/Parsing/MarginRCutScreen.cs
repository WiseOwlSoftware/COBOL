// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// A token the margin cut in two is named whether or not the parse fails (ISO §2023:6.3.1 "Margin R is
/// immediately to the right of the rightmost character position of the program-text area", Annex a.1 item 158). Text past
/// margin R is not program text and the reference format drops it, so a word, a literal or a number that runs across the
/// margin is read short. When the shortened token still parses, nothing is wrong to the grammar and the program means
/// something else: <c>Y ** 0.7</c> with its <c>7</c> at position 73 reads <c>Y ** 0.</c>. <see cref="CobolErrorListener"/>'s
/// note (COBOL5788) is given only beside a syntax error, so this screen is the other arm of the one question "was this line's
/// program text cut where it may have been program text?": it asks it of every token of the compiled text, through the same
/// <see cref="IMarginRCutLocator"/> and the same <see cref="LocatedMarginRCut.EndsAtMarginR"/> decision (the token's last
/// character stands at position 72 and the cut text begins at position 73 with no space between them), never a second scan.
/// <para>What stays silent is what <c>ReferenceFormatMap</c> already decided is no cut (a blank tail, a comment line, an inline
/// comment's rest, a tag that recurs: the locator answers null), a token the parse tree gives to a comment-entry (AUTHOR, REMARKS and the other
/// identification paragraphs hold arbitrary commentary, <see cref="CommentEntryTokens"/>) and a line whose text past margin R begins after a space,
/// the ordinary sequence number or identification tag. A token on a line the compiler never read (a false conditional-compilation
/// branch, a debugging line without debugging mode) is no token of the stream's default channel, so it is not asked about.</para>
/// </summary>
public static class MarginRCutScreen
{
    /// <summary>The warnings for every token of <paramref name="tokens"/> that ends at margin R with cut text right after it,
    /// except on a line <paramref name="reported"/> already holds a COBOL5788 for: the syntax-error note names that cut, and
    /// one cut is named once. In source order.</summary>
    public static IReadOnlyList<Diagnostic> Warnings(IEnumerable<IToken> tokens, IParseTree tree, IMarginRCutLocator cuts, IReadOnlyList<Diagnostic> reported, EditionInfo edition)
    {
        var warnings = new List<Diagnostic>();
        HashSet<int>? commentEntries = null;   // a walk of the whole tree, made for the first cut token: the ordinary program has none
        foreach (var token in tokens)
        {
            if (token.Channel != TokenConstants.DefaultChannel || token.Type == TokenConstants.EOF
                || token.StopIndex < token.StartIndex)
                continue;
            // A token continued across lines (ISO §2023:6.3.5) is one token of the resultant line whose characters stand on
            // several physical lines, and any segment may end at margin R: every character is asked about, not only the last.
            for (int offset = 0; offset <= token.StopIndex - token.StartIndex; offset++)
            {
                if (cuts.MarginRCutAt(token.Line, token.Column + offset) is not { EndsAtMarginR: true } cut)
                    continue;
                if ((commentEntries ??= CommentEntryTokens.Of(tree)).Contains(token.TokenIndex)) break;
                var at = cut.CutLocation;
                if (Holds(reported, DiagnosticCatalog.ProgramTextPastMarginR.Code, at)
                    || Holds(warnings, DiagnosticCatalog.TokenCutAtMarginR.Code, at)) continue;
                string position = $"position {cut.Cut.LastProgramTextPosition}";
                // Only the token's last segment ends it; the program-text area of an earlier one runs to margin R and the next
                // line goes on with the token (§2023:6.3.5).
                string reading = offset == token.StopIndex - token.StartIndex
                    ? $"ends at {position} with the cut text right after it and no space between, so the compiler read the token as far "
                        + "as it was written within the program-text area"
                    : $"runs to {position} of this line with the cut text right after it and goes on in the continuation line, so the "
                        + "compiler read the token without the cut text";
                warnings.Add(new Diagnostic(DiagnosticCatalog.TokenCutAtMarginR.Code, DiagnosticSeverity.Warning,
                    $"{cut.Cut.AccountAt(edition)} The token '{WrittenSource.Of(token)}' {reading}, which may not be the token meant. "
                    + cut.Cut.Remedy, at, TextSpan.Empty));
            }
        }
        return warnings;
    }

    /// <summary>The third arm of the question, asked of a compilation that SUCCEEDS: fixed form drops what lies past margin R
    /// without a word, rightly where the format was stated, but where <c>--source-format auto</c> only guessed it
    /// (<see cref="ReferenceFormatDetector"/>) program text there may be part of the program the user wrote. One COBOL9850
    /// for each source or library text that has such a line. What was cut is the map's own answer
    /// (<see cref="ReferenceFormatMap.CutAt"/>: no comment, and no tag that recurs), and as beside a syntax error a sequence
    /// number is no statement. A line is not counted either when its cut text is a floating comment, when it is no program
    /// text (a comment-entry or debugging line), when a text stage omitted it, or when <paramref name="reported"/> already
    /// names its cut (COBOL6688).</summary>
    public static IReadOnlyList<Diagnostic> DroppedUnderDetectedFormat(IReadOnlyDictionary<string, ReferenceFormatMap> formats,
        FixedFormAreas areas, IReadOnlyList<Diagnostic> reported)
    {
        var warnings = new List<Diagnostic>();
        HashSet<(string File, int Line)>? omitted = null;
        foreach (var (file, map) in formats)
        {
            int count = 0, first = 0;
            MarginRCut firstCut = default;
            for (int line = 1; line <= map.PhysicalText.Count; line++)
            {
                if (map.CutAt(line) is not { IsSequenceNumber: false } cut || !map.IsDetectedFixedAt(line)
                    || cut.Text.AsSpan().TrimSpacesStart().StartsWith("*>", StringComparison.Ordinal)
                    || map.KindAt(line) is not (PhysicalLineKind.Source or PhysicalLineKind.Continuation or PhysicalLineKind.NotAnIndicator)
                    || (omitted ??= areas.OmittedPhysicalLines()).Contains((file, line))
                    || Holds(reported, DiagnosticCatalog.TokenCutAtMarginR.Code, new SourceLocation(file, 0, line - 1, cut.Column)))
                    continue;
                if (count++ == 0) (first, firstCut) = (line, cut);
            }
            if (count > 0)
                warnings.Add(new Diagnostic(DiagnosticCatalog.SourceFormatDetected.Code, DiagnosticSeverity.Warning,
                    ReferenceFormatEvidence.AccountOfDroppedText(count, first, firstCut.Text.AsSpan().TrimSpacesStart().ToString()),
                    new SourceLocation(file, 0, first - 1, firstCut.Column), TextSpan.Empty));
        }
        return warnings;
    }

    /// <summary>Whether <paramref name="diagnostics"/> holds a <paramref name="code"/> at <paramref name="at"/>. A loop, not a
    /// lambda: <see cref="Warnings"/> runs its body once per character of every token, and a lambda capturing the cut's location
    /// there would allocate a closure per character, even when no cut is found (about 112,000 per compile of NIST IX113A,
    /// 5.4 MB).</summary>
    private static bool Holds(IReadOnlyList<Diagnostic> diagnostics, string code, SourceLocation at)
    {
        foreach (var d in diagnostics)
            if (d.Code == code && d.Location is { } location && location.Equals(at)) return true;
        return false;
    }
}
