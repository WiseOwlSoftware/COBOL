// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>COPY/REPLACE replacement scope: a whole text-word sequence, or the LEADING/TRAILING characters of
/// a single text-word (ISO §2023:7.2.3.4 GR 9 b / §2023:7.2.4.4 GR8b).</summary>
internal enum ReplaceKind { Whole, Leading, Trailing }

/// <summary>One REPLACING-phrase operand pair of a COPY (§2023:7.2.3) or REPLACE (§2023:7.2.4) statement: pseudo-text-1 or
/// partial-word-1 as the text-words it is compared by, the replacement text exactly as written with the origins of the
/// place it was written at (<see cref="To"/>), whether it is pseudo-text (<see cref="ToIsPseudoText"/>),
/// and — for a whole pseudo-text-2 — what its replacing action would introduce that its statement's rule forbids
/// (<see cref="Introduces"/>; null when nothing), and the literals the replacement text holds (<see cref="Literals"/>),
/// each with the area it begins in, for the COBOL-85 continued-literal rule.</summary>
internal readonly record struct Replacement(IReadOnlyList<TextWord> From, MappedText To, bool ToIsPseudoText,
    ReplaceKind Kind, ForbiddenResult? Introduces = null, IReadOnlyList<IntroducedLiteral>? Literals = null);

/// <summary>What a replacing action produces that its statement's result rule forbids (§2023:7.2.3.4 GR13, §2023:7.2.4.4 GR9;
/// §1985:XII.2.4 GR12, §1985:XII.3.4 GR5): <see cref="What"/> names it for the COBOL2574 message, and <see cref="IsStatement"/>
/// says it is a COPY or REPLACE statement — text the rule forbids AND no later step can read: COPY statements were processed
/// before replacement and a REPLACE statement's own text is not processed again, so the parser would meet the statement as a
/// stray verb (kb/Work PB7380). Such a product is reported and LEFT OUT of the resultant text; a comment or a SOURCE FORMAT
/// directive is reported and kept, since the text after it still reads as written.</summary>
internal readonly record struct ForbiddenResult(string What, bool IsStatement);

/// <summary>A literal a replacement places into the resultant text: its value as written, the character positions it
/// takes, and whether it begins in area A — known for a literal of pseudo-text-2, which "begins in the same area of the
/// resultant program as it appears in pseudo-text-2" (§1985:XII.2.4 GR9), and null for literal-2, which begins in the area
/// of the leftmost text-word it replaces (the same rule).</summary>
internal readonly record struct IntroducedLiteral(string Value, int Positions, bool? BeginsInAreaA);

/// <summary>The rule on the text a replacing action produces — §2023:7.2.3.4 GR13 for COPY, §2023:7.2.4.4
/// GR9 for REPLACE, which differ only in that a COPY replacing action MAY produce a REPLACE statement (REPLACE
/// statements "shall be syntactically correct after the action of the replacing phrase of the COPY statement",
/// §2023:7.2.1). Which lines of the produced text are debugging lines is the same for both (<see cref="IntroducedText"/>).</summary>
internal sealed record ResultRule(string Statement, bool ForbidsReplaceStatement, string Rule, string Rule2002,
    string Rule2014, string Quoted, string Rule1985, string Quoted1985)
{
    /// <summary>The rule and its words in the edition in force: COBOL-85 states what the processed text may not contain in
    /// XII.2.4 GR12 (COPY) and XII.3.4 GR5 (REPLACE), which name the statements and no directive, comment or blank line;
    /// 2002 and 2014 print 2023's words under their own numbers.</summary>
    public (string Rule, string Quoted) In(EditionInfo edition) =>
        (edition.Cite(Rule1985, Rule, y2002: Rule2002, y2014: Rule2014), edition.Choose(Quoted1985, Quoted));
}

/// <summary>The replacing action of a COPY REPLACING phrase (§2023:7.2.3.4 GR9) and of a REPLACE statement
/// (§2023:7.2.4.4 GR8): the operand pairs applied over the text-words of a text, what the action produces screened by
/// its statement's result rule, and the layout and debugging-line indicator of the text it places
/// (DESIGN-architecture-review §8.3). One matcher for both statements, so the two can never disagree about
/// what matches.</summary>
internal static class ReplacingMatcher
{
    internal static readonly ResultRule CopyResultRule = new("COPY", false, "§2023:7.2.3.4 GR13", "§2002:7.1.2.3 GR15", "§2014:7.2.2.3 GR14",
        "The replacing action of a COPY statement shall not introduce a COPY statement, a SOURCE FORMAT directive, a "
        + "comment, or a blank line.", "§1985:XII.2.4 GR12",
        "The text produced as a result of the complete processing of a COPY statement must not contain a COPY statement.");

    internal static readonly ResultRule ReplaceResultRule = new("REPLACE", true, "§2023:7.2.4.4 GR9", "§2002:7.1.3.3 GR9", "§2014:7.2.3.3 GR9",
        "The text produced as a result of processing a REPLACE statement shall not contain a COPY statement, a REPLACE "
        + "statement, a SOURCE FORMAT directive, a comment, or a blank line.", "§1985:XII.3.4 GR5",
        "The text produced as a result of the processing of a REPLACE statement must contain neither a COPY statement nor a "
        + "REPLACE statement.");

    /// <summary>The text a whole replacement writes in place of the matched text, its lines carrying the
    /// debugging-line indicator the standard gives them. The first line of <paramref name="to"/> lands on the line the
    /// replaced text begins on, so it is that line's; a carrier written at its start is dropped where the line decides
    /// alone. Every further line is a line the replacement INTRODUCES: when the replaced text begins on a debugging line
    /// it is a debugging line ("the resultant text is on a debugging line", §2002:7.1.3.3 GR11; "When a text word specified
    /// in the BY phrase is introduced, it appears on a debugging line if the first library text word being replaced is
    /// specified on a debugging line", §1985:XII.2.4 GR9), and otherwise it is what pseudo-text-2 wrote: a debugging line of
    /// pseudo-text-2 stays a debugging line, for COPY and REPLACE alike and at every edition ("only those text words that are
    /// specified on debugging lines where the debugging line is within pseudo-text-2 appear on debugging lines in the resultant
    /// program", §1985:XII.2.4 GR9; §2002:7.1.2.3 GR13). ⚖ For COBOL-85's REPLACE the text is OPEN: its GR11,
    /// "the indicator area of the introduced lines contains the same character as the line on which the text being replaced
    /// begins" (§1985:XII.3.4 GR11), can be read to give such a line the replaced line's indicator
    /// or, as the same sentence must be read in COPY beside GR9 (§1985:XII.2.4 GR11), to speak only of the additional lines a
    /// placement creates; REPLACE's own "Debugging lines are permitted in pseudo-text" (§1985:XII.3.4 GR8) does not choose.
    /// CLAUDE.md rule 1's precedence decides it: GnuCOBOL keeps the line a debugging line, so REPLACE takes COPY's rule here
    /// (determination D-85-REPLACE-DEBUGGING-LINES, docs/conformance/3/). <paramref name="takesReplacedIndicator"/> makes every
    /// line a source line for an operand that is not pseudo-text: only debugging lines "within pseudo-text-2" stay debugging
    /// lines, so identifier-2 written over a debugging line does not. The text keeps the origins
    /// <paramref name="to"/> was written at, which lay out the words a replacement places.</summary>
    private static MappedText IntroducedText(MappedText to, bool onDebuggingLine, bool takesReplacedIndicator)
    {
        bool decided = onDebuggingLine || takesReplacedIndicator;   // every line's indicator is the replaced line's
        string text = to.Text;
        if (!decided || (text.IndexOf('\n') < 0 && !TextCarrier.DebugLine.IsAt(text, 0))) return to;
        string carrier = TextCarrier.DebugLine.Text;
        var w = new OriginWriter();
        int start = 0;
        for (bool first = true; ; first = false)
        {
            int end = text.IndexOf('\n', start);
            int bodyStart = TextCarrier.DebugLine.IsAt(text, start) ? start + carrier.Length : start;
            if (!first && onDebuggingLine) w.Append(carrier.AsSpan(), to.PointAt(start));
            w.AppendSlice(to, bodyStart, (end < 0 ? text.Length : end) - bodyStart);
            if (end < 0) return w.Finish();
            w.NewLine(to.PointAt(end));
            start = end + 1;
        }
    }

    /// <summary>What <paramref name="produced"/> — text a replacing action places into the resultant text — holds that
    /// <paramref name="rule"/> forbids: a COPY statement, a REPLACE statement (REPLACE's rule only), a SOURCE FORMAT
    /// directive or a comment; null when nothing. Comments and blank lines were removed from pseudo-text before text
    /// manipulation began — §2023:6.5 GR2 "If the line is a comment line or a blank line, that line is logically discarded"
    /// — so a comment can arrive only as the <c>*&gt;</c> a partial-word result spells (<c>LEADING ==Q== BY ==*==</c>
    /// on <c>Q&gt;1</c>), which is asked of the TEXT: the text-word scanner skips a comment, so no word ever starts with
    /// its indicator. A blank line cannot arrive at all: an empty line inside a written pseudo-text-2 (NIST SM208A) is
    /// the line-count-preserving trace of a discarded blank line, not a blank line of the resultant text.</summary>
    /// <remarks>⛔ The comment and SOURCE FORMAT arms are the 2002 rule's: COBOL-85 names only the COPY (and, for REPLACE, the REPLACE)
    /// statement (§1985:XII.2.4 GR12, §1985:XII.3.4 GR5) and has neither an in-line comment nor a compiler directive, so at
    /// COBOL-85 a "*&gt;" or "&gt;&gt;SOURCE" in replacement text is ordinary text and no rule of the edition is broken
    ///.</remarks>
    /// <summary>Does replacement text <paramref name="produced"/> write its own separator period (a produced statement ends inside it)?</summary>
    private static bool EndsItsStatement(string produced, EditionInfo edition)
    {
        int pos = 0;
        while (TextWordScanner.TryNext(produced, ref pos, out var w, edition.HasCompilerDirectives))
            if (w.IsSeparatorPeriod) return true;
        return false;
    }

    internal static ForbiddenResult? ForbiddenIn(string produced, ResultRule rule, EditionInfo edition)
    {
        bool laterArms = edition.HasCompilerDirectives;   // the 2002 rule's comment and directive arms
        if (laterArms && TextWordScanner.HoldsComment(produced, edition.HasCompilerDirectives)) return new("a comment", false);
        int pos = 0;
        bool directiveNext = false;
        while (TextWordScanner.TryNext(produced, ref pos, out var w, edition.HasCompilerDirectives))
        {
            if (w.IsWord("COPY")) return new("a COPY statement", true);
            if (rule.ForbidsReplaceStatement && w.IsWord("REPLACE")) return new("a REPLACE statement", true);
            var span = w.Span;
            if (laterArms && (directiveNext && CobolKeywords.StartsWith(span, "SOURCE")
                || span.StartsWith(">>") && CobolKeywords.StartsWith(span[2..].TrimStart(CobolSpace.Separators), "SOURCE")))
                return new("a SOURCE FORMAT directive", false);
            directiveNext = span.SequenceEqual(">>");
        }
        return null;
    }

    /// <summary>
    /// Apply COPY REPLACING / REPLACE substitutions (ISO §2023:7.2.3.4 GR 9 / §2023:7.2.4.4 GR 8) over the §2023:7.2.2.5 text-words
    /// of the text: at each leftmost text-word the operands are tried in the order written and the first match wins
    /// (d)); an unmatched word is copied (e)); after a match the word following the rightmost matched word is the new
    /// leftmost, so inserted text is never rescanned (f)). Two text-words compare by
    /// <see cref="TextWord.MatchesForReplacing"/> (c) 3.–4.). A match's source span is replaced verbatim by the
    /// replacement text, so white space and line breaks between the matched words vanish with them; the unmatched
    /// text keeps its origins and a replacement takes the origin of the line its match started on.
    /// </summary>
    /// <para><paramref name="rule"/> screens what each replacing action produces (§2023:7.2.3.4 GR13 / §2023:7.2.4.4 GR9):
    /// a forbidden result is reported (COBOL2574, once per operand pair per call). A comment or a SOURCE FORMAT directive is
    /// still produced, so the downstream parse stays coherent; a COPY or REPLACE statement is left out
    /// (<see cref="ForbiddenResult.IsStatement"/>), because no later step reads it and the parser would refuse it a second time.
    /// The diagnostic is the verdict.</para>
    /// <para>A whole replacement's lines carry the debugging-line indicator <see cref="IntroducedText"/> gives them
    ///, decided by the line the match begins on: <paramref name="firstLineIsDebugging"/> says whether the
    /// text's first line is (the rest of) a debugging line, for a slice that begins inside a line. When the replacement
    /// ends on a debugging line the replaced line is not, the text after the match starts a line of its own, so it keeps
    /// its own line's indicator. <paramref name="edition"/> decides whether the resultant text is laid out in fixed-form
    /// lines (<see cref="EditionInfo.ReplacedTextIsLaidOutInFixedForm"/>), which is when the COBOL-85 rules of introduced
    /// lines and continued literals apply.</para>
    /// <para><paramref name="substituted"/>, when given, names the offsets of the words step 2b of text manipulation
    /// substituted before REPLACE runs — the FROM operands of constant entries (<see cref="ConstantEntryFromPhrase"/>):
    /// no operand matches one, whole or partial. COPY's replacing actions run in step 2 itself and pass none.</para>
    /// <para><paramref name="onMatch"/>, when given, is told the offset in <paramref name="mapped"/> at which each match begins
    /// (the source listing's record of a changed line, DESIGN-listing.md section 4.4); a compilation without a listing passes
    /// none.</para>
    internal static MappedText ApplyReplacements(MappedText mapped, IReadOnlyList<Replacement> replacements,
        ResultRule rule, EditionInfo edition, bool firstLineIsDebugging, DiagnosticBag? diagnostics,
        IReadOnlyDictionary<string, ReferenceFormatMap>? formats, Action<int>? onMatch = null, Func<int, bool>? substituted = null)
    {
        bool fixedForm = edition.ReplacedTextIsLaidOutInFixedForm;
        var active = replacements.Where(r => r.From.Count > 0).ToList();   // an empty operand cannot match
        if (active.Count == 0) return mapped;
        HashSet<int>? reported = null;
        void Forbidden(int operand, int at, ForbiddenResult what)
        {
            if (diagnostics is null || !(reported ??= []).Add(operand)) return;
            diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.ReplacingResultForbidden.Code,
                $"the replacing action of a {rule.Statement} statement produces {what.What} — {rule.In(edition).Rule}: \"{rule.In(edition).Quoted}\"",
                mapped.LocateAt(at), default);
        }

        // COBOL7039: the replacement is placed on a debugging line, and the program-text area from the
        // margin of the area a literal begins in (§1985:XII.2.4 GR9) to margin R cannot hold it, so it would have to be
        // continued on a debugging line.
        void ContinuedLiterals(IReadOnlyList<IntroducedLiteral>? literals, int at)
        {
            if (diagnostics is null || literals is null) return;
            bool replacedInAreaA = FixedFormLine.IsAreaAOffset(ProgramTextOffsetAt(formats, mapped.LocateAt(at)));
            foreach (var literal in literals)
            {
                int room = (literal.BeginsInAreaA ?? replacedInAreaA)
                    ? FixedFormLine.SourceAreaWidth : FixedFormLine.SourceAreaWidth - FixedFormLine.AreaAWidth;
                if (literal.Positions <= room) continue;
                diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.ContinuedLiteralOnDebuggingLine.Code,
                    $"the replacing action of a {rule.Statement} statement places the {literal.Positions}-character literal "
                    + $"{literal.Value} on a debugging line, where it would have to be continued — "
                    + (rule.Statement == "COPY"
                        ? "§1985:XII.2.4 GR9: \"If replacement requires that the continued literal be continued on a debugging line, the program is in error\""
                        : "§1985:XII.3.4 GR11: \"If replacement requires the continued literal to be continued on a debugging line, the program is in error\""),
                    mapped.LocateAt(at), default);
                return;
            }
        }

        string text = mapped.Text;
        // The words compared, and — apart — the lines no replacing action joins into its replacement. A compiler directive
        // line is "a single space" for matching (c) 5.), so a match runs across it, but "A compiler directive line is not
        // affected by the replacing action" (§2023:7.3.4 GR1); the driver leaves an empty line for each directive it consumed
        // and for each line of a false path it omitted (LineOrigin.StandsAlone). Each one lying inside a matched span is
        // written back, on its own line, after the replacement.
        var words = new List<TextWord>();
        var aloneLines = new List<(int Start, int End, int Piece)>();
        foreach (var t in TextWordScanner.Scan(text, edition.HasCompilerDirectives))
        {
            if (t.Kind == TextWordKind.DirectiveLine) aloneLines.Add((t.Start, t.End, mapped.LineIndexAt(t.Start)));
            else if (!t.IsSpaceForMatching) words.Add(t);
        }
        int unconsumed = aloneLines.Count;
        for (int piece = 0; piece < mapped.Lines.Length; piece++)
            if (mapped.Lines[piece].StandsAlone) aloneLines.Add((mapped.LineStart(piece), mapped.LineStart(piece), piece));
        if (unconsumed > 0 && unconsumed < aloneLines.Count) aloneLines.Sort((a, b) => a.Piece.CompareTo(b.Piece));
        int nextAlone = 0;
        var sb = new OriginWriter();
        int copiedUpTo = 0; // chars of `text` already emitted
        // A COPY or REPLACE statement a replacing action produced is left out WHOLE: the statement runs to its separator period
        // (§2023:7.2.3.2, §2023:7.2.4.2 print the period as part of each), so the source text after the match, through that
        // period, is the produced statement's tail and goes with it — `END-OF-NAMES.` replaced by `REPLACE OFF` leaves no stray '.'.
        void SkipThroughPeriod(ref int next)
        {
            while (next < words.Count && !words[next].IsSeparatorPeriod) next++;
            if (next < words.Count) { copiedUpTo = words[next].End; next++; }
        }

        var written = diagnostics is not null && edition.HasCompilerDirectives
            ? new ReplacedElementSyntax(mapped, words, rule.Statement, edition, diagnostics) : null;
        int w = 0;
        while (w < words.Count)
        {
            bool matched = false;
            for (int operand = 0; operand < active.Count; operand++)
            {
                var (from, to, toIsPseudoText, kind, introduces, literals) = active[operand];
                if (kind == ReplaceKind.Whole)
                {
                    if (w + from.Count > words.Count) continue;
                    bool eq = true;
                    for (int k = 0; k < from.Count; k++)
                        if (!words[w + k].MatchesForReplacing(from[k]) || substituted?.Invoke(words[w + k].Start) == true)
                        { eq = false; break; }
                    if (!eq) continue;

                    int matchStart = words[w].Start;
                    int matchEnd = words[w + from.Count - 1].End;
                    onMatch?.Invoke(matchStart);
                    written?.Judge(w, w + from.Count);
                    sb.AppendSlice(mapped, copiedUpTo, matchStart - copiedUpTo);
                    int lineStart = matchStart == 0 ? 0 : text.LastIndexOf('\n', matchStart - 1) + 1;
                    bool onDebuggingLine = lineStart == 0 ? firstLineIsDebugging : TextCarrier.DebugLine.IsAt(text, lineStart);
                    // Only pseudo-text-2 keeps the debugging lines written inside it (§1985:XII.2.4 GR9, §2002:7.1.2.3 GR13:
                    // "only those text-words that are specified on debugging lines where the debugging line is within
                    // pseudo-text-2 appear on debugging lines"): an identifier-2 the COPY statement writes over a
                    // debugging line takes the replaced line's indicator on every line it introduces (§1985:XII.2.4
                    // GR11).
                    var introducedText = IntroducedText(to, onDebuggingLine,
                        takesReplacedIndicator: !toIsPseudoText);
                    string introduced = introducedText.Text;
                    // A replacement that BEGINS on a debugging line of its own (pseudo-text-2 written with its D indicator, which COPY
                    // and REPLACE keep) starts a line: the carrier makes every text word after it on the resultant line debugging text, so
                    // library text ahead of the match on the same line would be hidden with it and the program with the debugging lines
                    // "considered as comment lines" (§1985:VI.7.3) would lose words that are not on one.
                    if (TextCarrier.DebugLine.IsAt(introduced, 0) && !CobolSpace.IsBlank(text.AsSpan(lineStart, matchStart - lineStart)))
                        sb.NewLine(mapped.PointAt(matchStart));
                    // The replacement is written here, so it stands at the position of the text it replaced.
                    // A word of pseudo-text-2 "begins in the same area of the resultant program as it appears in
                    // pseudo-text-2", and identifier-2, literal-2 and word-2 in that of the leftmost word replaced
                    // (§1985:XII.2.4 GR9; REPLACE's pseudo-text-2 the same, §1985:XII.3.4 GR10): pseudo-text-2 is laid out
                    // where it was written.
                    bool leftOut = introduces is { IsStatement: true };
                    if (introduces is { IsStatement: true } statement) Forbidden(operand, matchStart, statement);   // reported, and left out
                    else if (toIsPseudoText) sb.AppendLaidOut(introducedText, mapped.PointAt(matchStart));
                    else sb.Append(introduced.AsSpan(), mapped.PointAt(matchStart));
                    if (introduces is { IsStatement: false } kept) Forbidden(operand, matchStart, kept);
                    if (onDebuggingLine && fixedForm) ContinuedLiterals(literals, matchStart);
                    while (nextAlone < aloneLines.Count && aloneLines[nextAlone].Start < matchStart) nextAlone++;
                    bool keptLine = false;
                    for (; nextAlone < aloneLines.Count && aloneLines[nextAlone].Start < matchEnd; nextAlone++)
                    {
                        var (start, end, piece) = aloneLines[nextAlone];
                        if (!keptLine) sb.NewLine(mapped.PointAt(matchStart));   // ends the replacement's own line
                        sb.AppendSlice(mapped, start, end - start);
                        sb.NewLine(mapped.Lines[piece]);   // an empty line keeps its origin and what became of it
                        keptLine = true;
                    }
                    // The text after the match keeps the indicator of the line the match ENDS on (§1985:XII.3.4 GR11 decides
                    // the introduced lines only): when the replacement ends on a line of the other kind, or a line that
                    // stands alone intervenes, the rest starts a line of its own, with its own line's indicator.
                    int lastLine = introduced.LastIndexOf('\n') + 1;
                    bool resultEndsDebugging = lastLine > 0 || TextCarrier.DebugLine.IsAt(introduced, 0)
                        ? TextCarrier.DebugLine.IsAt(introduced, lastLine) : onDebuggingLine;
                    int endLineStart = text.LastIndexOf('\n', matchEnd - 1) + 1;
                    bool endLineDebugging = endLineStart == 0 ? firstLineIsDebugging : TextCarrier.DebugLine.IsAt(text, endLineStart);
                    if (keptLine || resultEndsDebugging != endLineDebugging)
                    {
                        if (!keptLine) sb.NewLine(mapped.PointAt(matchEnd));
                        if (endLineDebugging && matchEnd < text.Length && text[matchEnd] != '\n')
                            sb.Append(TextCarrier.DebugLine.Text.AsSpan(), mapped.PointAt(matchEnd));
                    }
                    copiedUpTo = matchEnd;
                    w += from.Count;
                    if (leftOut && !EndsItsStatement(to.Text, edition)) SkipThroughPeriod(ref w);
                    matched = true;
                    break;
                }

                // LEADING / TRAILING (b)): partial-word-1 is equal "character for character" to the leftmost /
                // rightmost characters of ONE source text-word. The comparison is case-insensitive (c) 3.) without
                // exception: partial-word-1 is not a literal (§2023:7.2.3.3 SR13 / §2023:7.2.4.3 SR7), so it holds no quotation
                // symbol and can never reach the case-significant CONTENT of a literal text-word — a literal both
                // begins (after an optional prefix) and ends with its quotation symbol.
                if (substituted?.Invoke(words[w].Start) == true) continue;
                var part = from[0].Span;
                var word = words[w].Span;
                bool leading = kind == ReplaceKind.Leading && CobolNames.StartsWith(word, part);
                bool trailing = kind == ReplaceKind.Trailing && CobolNames.EndsWith(word, part);
                if (!leading && !trailing) continue;

                onMatch?.Invoke(words[w].Start);
                written?.Judge(w, w + 1);
                sb.AppendSlice(mapped, copiedUpTo, words[w].Start - copiedUpTo);
                var at = mapped.PointAt(words[w].Start);
                string produced = leading ? string.Concat(to.Text.AsSpan(), word[part.Length..])
                    : string.Concat(word[..^part.Length], to.Text.AsSpan());
                var forbidden = ForbiddenIn(produced, rule, edition);
                if (forbidden is not { IsStatement: true }) sb.Append(produced.AsSpan(), at);   // a produced COPY or REPLACE word is left out
                if (forbidden is { } what) Forbidden(operand, words[w].Start, what);
                copiedUpTo = words[w].End;
                w++;
                if (forbidden is { IsStatement: true }) SkipThroughPeriod(ref w);
                matched = true;
                break;
            }
            if (!matched) w++;
        }
        sb.AppendSlice(mapped, copiedUpTo, text.Length - copiedUpTo);
        var result = sb.Finish();
        if (diagnostics is not null) InitialTextLiterals.ReportReplaced(mapped, result, edition, diagnostics);
        return result;
    }

    /// <summary>Where each line of <paramref name="text"/> lands in the text <paramref name="replacing"/> makes of it:
    /// element <c>i</c> is the 0-based RESULTANT line holding input line <c>i</c>. A kept line maps to itself shifted by the
    /// lines removed or introduced above it; a line removed or joined into a replacement maps to the resultant line where that
    /// text now stands. A compiler directive line and an omitted line always have a line of their own
    /// (<see cref="LineOrigin.StandsAlone"/>), so what was recorded at one keeps its place exactly. The replacing action
    /// itself, run over numbered lines and without diagnostics (<paramref name="replacing"/>), answers it, so the map can
    /// never disagree with the text.</summary>
    internal static int[] LineMap(MappedText text, Func<MappedText, MappedText> replacing)
    {
        var numbered = new LineOrigin[text.Lines.Length];
        for (int i = 0; i < numbered.Length; i++) numbered[i] = text.Lines[i].Renumbered(new SourceOrigin("", i + 1));
        var resultant = replacing(new MappedText(text.Text, numbered)).Lines;
        var map = new int[numbered.Length];
        int j = 0;
        for (int i = 0; i < map.Length; i++)
        {
            while (j + 1 < resultant.Length && resultant[j + 1].Origin.Line - 1 <= i) j++;
            map[i] = j;
        }
        return map;
    }

    /// <summary>The offset into the program-text area (position 8 is offset 0) of the character written at <paramref name="at"/>,
    /// every tab expanded — what area A and the room before margin R are measured in. The file's physical column counts a tab
    /// as one position, so it is never the offset (which shares its root with
    /// <see cref="ReferenceFormatMap.PlacementAt"/>'s caller). A text <paramref name="formats"/> does not hold is read
    /// as written.</summary>
    internal static int ProgramTextOffsetAt(IReadOnlyDictionary<string, ReferenceFormatMap>? formats, SourceLocation at)
        => formats is not null && formats.TryGetValue(at.FileName, out var map)
            ? map.ProgramTextOffsetAt(at.Line + 1, at.Column)
            : at.Column - FixedFormLine.SourceAreaStart;
}
