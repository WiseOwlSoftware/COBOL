// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The one place a fixed-form DEBUGGING line becomes SOURCE or comment.
/// <para>The COBOL-85 debug module compiles an indicator-<c>D</c> line only when the program's SOURCE-COMPUTER paragraph
/// says <c>WITH DEBUGGING MODE</c>; otherwise it is a comment line. The reference-format stage that reads the
/// indicator runs before any clause is bound, and before the clause is even in the text it has read, so it cannot
/// decide: it carries the line (<see cref="TextCarrier.DebugLine"/>),
/// the lexer turns the carrier into a hidden <c>DEBUG_LINE</c> marker and lexes the line's text as ordinary tokens, and
/// this pass, which sees the whole token stream, the clause included, keeps those tokens (the line is source) or moves
/// them to the <see cref="CobolLexer.ABSENT_DEBUG_LINE"/> channel the parser, the §2023:8.3.5 separator rules and every
/// other reader of the default channel never see (the line is a comment).</para>
/// <para><b>Per source unit.</b> ISO §2023:12.3.5.4 GR1: "All clauses of the SOURCE-COMPUTER paragraph apply to the source
/// unit in which they are explicitly or implicitly specified and to any source unit contained within that source
/// unit", so a debugging line is source when its own unit, or a unit that contains
/// it (the one decision, which the binder reads as <see cref="DebuggingModeUnits"/>), declares the mode. A unit is the
/// run of tokens from its <c>PROGRAM-ID</c>/<c>FUNCTION-ID</c>/<c>CLASS-ID</c>/<c>INTERFACE-ID</c>/<c>METHOD-ID</c>
/// paragraph header to its <c>END PROGRAM/FUNCTION/CLASS/INTERFACE/METHOD</c> header, nesting as the source nests.
/// The clause itself is read from the tokens of the unit's SOURCE-COMPUTER paragraph, never from a debugging line
/// (a mode switch written on a debugging line would decide its own line).</para>
/// <para><b>A debugging section is a comment by the same switch</b>. §1985:XV.2.1.3 GR2: without WITH DEBUGGING MODE "any
/// USE FOR DEBUGGING statements and all associated debugging sections are compiled as if they were comment lines", so a
/// declarative section whose first sentence is a USE FOR DEBUGGING statement leaves the default channel with the rest of the
/// unit's comment text, a body line that is not COBOL syntax, which a comment line may hold, never reaches the parser. Asked where
/// the unit's mode is decided, only where the facility exists (<c>debuggingSectionsAreComments</c>: COBOL-85; a later edition, under --permissive
/// too, recognizes the section as the removed construct and says so, COBOL0902), and when every section of a DECLARATIVES portion is one the portion's own header and END DECLARATIVES leave
/// with them, since the format admits no empty portion.</para>
/// <para>A debugging line's tokens are those after its marker on the marker's own line; a fixed continuation line
/// is joined to its line by the logical conversion (§2023:6.5 GR6), so it is part of the line.</para>
/// <para><b>A line inside an open PICTURE or subscript region</b> is the one shape this pass cannot
/// settle by moving tokens. The lexer is in PICMODE or subscript there, and which of "source" and "comment" the line's
/// text is decides whether the text moves the lexer's own mode (a <c>)</c> that closes the subscript, the PICTURE
/// string that ends PICMODE), so the region modes skip the text and leave a
/// <see cref="CobolLexer.DEBUG_LINE_IN_REGION"/> marker. <see cref="Rewrite"/> then names the first such line whose unit
/// declares the mode, and the frontend blanks that line's carrier (<see cref="WithCarriersBlanked"/>) and lexes the text
/// again: the line is plain source the second time. Only the first, because every later token of the first lex came
/// from a lexer that skipped a line which is in fact source, so a decision about a later line read off those tokens may
/// be wrong; the tokens up to and including the first kept line are exact (an earlier region line was a comment, and a
/// comment skipped in the region is what the lexer did). A region sits in the DATA or PROCEDURE DIVISION, after the
/// unit's SOURCE-COMPUTER paragraph, which is why the clause the decision reads is on the exact side.</para>
/// </summary>
public static class DebuggingLineRewriter
{
    /// <summary>Keep or hide every debugging line of the filled token stream per its source unit's
    /// <c>WITH DEBUGGING MODE</c> clause. Byte-identical (no token touched) when the text holds no debugging line.
    /// Must run before every other rewriter and every reader of the token list, and after
    /// <see cref="BufferedTokenStream.Fill"/>.
    /// <para>Returns what this pass read of this stream, built fresh per call (<see cref="DebuggingLineReading"/>), so a caller that lexes again replaces one reading with the next and no marker of a discarded lex survives.</para>
    /// <para><paramref name="placement"/>: the paragraph a debugging line must follow (<see cref="DebuggingLinePlacements.At"/>),
    /// which decides <see cref="DebuggingLineReading.MisplacedLines"/>; null at an edition that has no debugging lines, where no
    /// line is misplaced (the line itself is the removed construct).</para></summary>
    public static DebuggingLineReading Rewrite(CommonTokenStream tokenStream, DebuggingLinePlacement? placement,
        bool debuggingSectionsAreComments = false)
    {
        tokenStream.Fill();
        var tokens = tokenStream.GetTokens();
        if (tokens is null) return DebuggingLineReading.None;
        var lines = DebugLines(tokens);
        // A DEBUGGING word is where the mode can matter: a debugging line, the clause, a USE FOR DEBUGGING section.
        if (lines.Count == 0 && !tokens.Any(t => t.Type == CobolLexer.DEBUGGING))
            return DebuggingLineReading.None;

        var visible = VisibleIndices(tokens, lines);
        var units = new Stack<UnitFrame>();
        var outside = new UnitFrame(inheritedMode: false, headerOffset: -1);   // debugging lines before any unit header: no clause can govern them
        var kept = new List<int>();                          // the region lines that are source (token indices)
        var misplaced = new List<int>();                     // the lines that stand where no debugging line may (token indices)
        var keptSource = new List<int>();                    // the other lines that are source (token indices)
        var comment = new HashSet<int>();                    // the text lines this pass makes comment
        var hidden = new List<int>();                        // the lines that are comment (token indices)
        var hiddenSections = new List<IToken>();             // the USE FOR DEBUGGING section headers this pass makes comment
        var modeUnits = new HashSet<int>();                  // the header offsets of the units whose mode is on (DebuggingModeUnits)
        int nextLine = 0;
        for (int v = 0; v < visible.Count; v++)
        {
            int at = visible[v];
            // Attach every debugging line that begins before this token to the unit it sits in.
            while (nextLine < lines.Count && lines[nextLine].Start < at)
                (units.Count > 0 ? units.Peek() : outside).Lines.Add(lines[nextLine++]);

            switch (tokens[at].Type)
            {
                case CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID or CobolLexer.CLASS_ID
                    or CobolLexer.INTERFACE_ID or CobolLexer.METHOD_ID:
                    units.Push(units.Count > 0
                        ? new UnitFrame(units.Peek().Mode, tokens[at].StartIndex) { PermittedFrom = units.Peek().PermittedFrom }   // a contained program is in the same separately compiled program (§1985:VI.7.3) and compilation unit (§2002:6.2.7): the container's paragraph already precedes it
                        : new UnitFrame(inheritedMode: false, tokens[at].StartIndex));
                    break;
                case CobolLexer.END when v + 1 < visible.Count && IsUnitKind(tokens[visible[v + 1]].Type):
                    if (units.Count > 0) Resolve(tokens, units.Pop(), kept, keptSource, misplaced, comment, hidden, hiddenSections, modeUnits);
                    break;
                case CobolLexer.DECLARATIVES when debuggingSectionsAreComments && units.Count > 0
                    && v + 1 < visible.Count && tokens[visible[v + 1]].Type == CobolLexer.DOT
                    && (v == 0 || tokens[visible[v - 1]].Type != CobolLexer.END):
                    units.Peek().DebuggingSections.AddRange(DebuggingSections(tokens, visible, v));
                    break;
                case CobolLexer.SOURCE_COMPUTER when units.Count > 0:
                    if (DeclaresMode(tokens, visible, v)) units.Peek().DeclaresMode = true;
                    if (placement == DebuggingLinePlacement.AfterSourceComputer && units.Peek().PermittedFrom < 0)
                        units.Peek().PermittedFrom = visible[ParagraphEnd(tokens, visible, v)];
                    break;
                case CobolLexer.OBJECT_COMPUTER
                    when placement == DebuggingLinePlacement.AfterObjectComputer && units.Count > 0 && units.Peek().PermittedFrom < 0:
                    units.Peek().PermittedFrom = visible[ParagraphEnd(tokens, visible, v)];
                    break;
                case CobolLexer.DATA or CobolLexer.PROCEDURE
                    when units.Count > 0 && units.Peek().PermittedFrom < 0 && v + 1 < visible.Count
                        && tokens[visible[v + 1]].Type == CobolLexer.DIVISION:
                    units.Peek().PermittedFrom = at - 1;   // no such paragraph in the Environment Division: the Data Division is the first place left
                    break;
            }
        }
        while (nextLine < lines.Count) (units.Count > 0 ? units.Peek() : outside).Lines.Add(lines[nextLine++]);
        while (units.Count > 0) Resolve(tokens, units.Pop(), kept, keptSource, misplaced, comment, hidden, hiddenSections, modeUnits);
        Resolve(tokens, outside, kept, keptSource, misplaced, comment, hidden, hiddenSections, modeUnits);
        tokenStream.Seek(0);
        return new DebuggingLineReading(
            kept.Count == 0 ? null : tokens[kept.Min()],
            [.. keptSource.Select(i => tokens[i])],
            placement is null ? [] : [.. misplaced.Order().Select(i => tokens[i])],
            comment,
            [.. hidden.Order().Select(i => tokens[i])],
            hiddenSections,
            new DebuggingModeUnits(modeUnits));
    }

    /// <summary>The text with the carrier of every one of <paramref name="lines"/> (a <see cref="CobolLexer.DEBUG_LINE_IN_REGION"/>
    /// marker <see cref="Rewrite"/> read as <see cref="DebuggingLineReading.FirstSourceRegionLine"/>, or any <see cref="CobolLexer.DEBUG_LINE"/> marker it kept or hid) replaced by as many
    /// spaces, so each line becomes plain source at the same columns and every line, column and offset is unchanged. A marker's
    /// text starts with the carrier. A carrier already blank is left as it stands: <paramref name="text"/> may be one this method
    /// has already worked on.</summary>
    public static string WithCarriersBlanked(string text, IEnumerable<IToken> lines)
    {
        string carrier = TextCarrier.DebugLine.Text;
        char[]? blanked = null;
        foreach (var line in lines)
        {
            int at = line.StartIndex;
            if (line.Type is not (CobolLexer.DEBUG_LINE_IN_REGION or CobolLexer.DEBUG_LINE))
                throw new InvalidOperationException($"DebuggingLineRewriter.WithCarriersBlanked: line {line.Line} is not a debugging line marker");
            if (!TextCarrier.DebugLine.IsAt(text, at))
            {
                if (CobolSpace.IsBlank(text.AsSpan(at, carrier.Length))) continue;
                throw new InvalidOperationException(
                    $"DebuggingLineRewriter.WithCarriersBlanked: line {line.Line} has no debugging-line carrier at offset {at}");
            }
            blanked ??= text.ToCharArray();
            blanked.AsSpan(at, carrier.Length).Fill(' ');
        }
        return blanked is null ? text : new string(blanked);
    }

    /// <summary>Hide every debugging line, as a comment: the reading of a re-lexed fragment of source text
    /// (<see cref="FragmentParse"/>), whose text is a slice of the text the main lexer finally read. A debugging line that
    /// is SOURCE had its carrier blanked before that lex (<see cref="WithCarriersBlanked"/>), so the carriers that remain
    /// in the slice are exactly the lines that are comments: the one reading both lexes of the text agree on.</summary>
    public static void HideAll(CommonTokenStream tokenStream)
    {
        tokenStream.Fill();
        var tokens = tokenStream.GetTokens();
        if (tokens is null) return;
        foreach (var line in DebugLines(tokens)) Hide(tokens, line);
        tokenStream.Seek(0);
    }

    /// <summary>The tokens a debugging line owns: its marker at <see cref="Start"/> and every following token on the
    /// marker's line, to <see cref="End"/> exclusive. A region line (<see cref="Region"/>) owns the marker alone: its
    /// text was skipped, not lexed. <see cref="Blank"/>: the line holds nothing but spaces from margin A to margin R, so
    /// §1985:VI.7.3 makes it "the same as a blank line", one that may stand anywhere (so COBOL7060 does not apply to it).</summary>
    private readonly record struct Extent(int Start, int End, bool Region, bool Blank = false);

    /// <summary>A stretch of a DECLARATIVES portion that is comment text: the tokens <see cref="First"/> to <see cref="Last"/>
    /// (hidden-channel text between them included) and the last line of the text it covers, which also holds what the lexer
    /// skipped (a floating comment) after the last token.</summary>
    /// <param name="First">The index in the token stream of the stretch's first token.</param>
    /// <param name="Last">The index of its last token, inclusive.</param>
    /// <param name="LastLine">The 1-based line the comment text ends on, inclusive.</param>
    /// <param name="IsSection">True for a USE FOR DEBUGGING section itself, false for the DECLARATIVES portion's own header and END DECLARATIVES
    /// that leave with the last of them: only a section is a use of the obsolete Debug module's declarative (§1985:p.XVII-86 (obsolete list item 18)).</param>
    private readonly record struct HiddenSection(int First, int Last, int LastLine, bool IsSection = true);

    private static List<Extent> DebugLines(IList<IToken> tokens)
    {
        var lines = new List<Extent>();
        for (int i = 0; i < tokens.Count; i++)
        {
            if (tokens[i].Type == CobolLexer.DEBUG_LINE_IN_REGION) { lines.Add(new Extent(i, i + 1, Region: true)); continue; }
            if (tokens[i].Type != CobolLexer.DEBUG_LINE) continue;
            int line = tokens[i].Line, end = i + 1;
            while (end < tokens.Count && tokens[end].Type != TokenConstants.EOF && tokens[end].Line == line) end++;
            bool blank = true;
            for (int t = i + 1; t < end && blank; t++) blank = CobolSpace.IsBlank(tokens[t].Text);
            lines.Add(new Extent(i, end, Region: false, Blank: blank));
            i = end - 1;
        }
        return lines;
    }

    /// <summary>The indices of the tokens the unit and clause scan reads: default channel, outside every debugging line.</summary>
    private static List<int> VisibleIndices(IList<IToken> tokens, List<Extent> lines)
    {
        var visible = new List<int>(tokens.Count);
        int line = 0;
        for (int i = 0; i < tokens.Count; i++)
        {
            while (line < lines.Count && lines[line].End <= i) line++;
            if (line < lines.Count && i >= lines[line].Start) continue;
            if (tokens[i].Channel == TokenConstants.DefaultChannel && tokens[i].Type != TokenConstants.EOF) visible.Add(i);
        }
        return visible;
    }

    private static bool IsUnitKind(int type)
        => type is CobolLexer.PROGRAM or CobolLexer.FUNCTION or CobolLexer.CLASS or CobolLexer.INTERFACE or CobolLexer.METHOD;

    /// <summary>Whether the SOURCE-COMPUTER paragraph whose header word is <paramref name="visible"/>[<paramref name="at"/>]
    /// holds <c>DEBUGGING MODE</c> (the <c>WITH</c> is optional in the clause, and the clause follows the computer-name or,
    /// from 2002, stands without one, §2002:12.2.4.1). The paragraph ends at its period; the empty form
    /// <c>SOURCE-COMPUTER. OBJECT-COMPUTER. …</c> (§2023:12.3.5.3 SR1 lets the second period go) ends at the next paragraph's
    /// header word.</summary>
    private static bool DeclaresMode(IList<IToken> tokens, List<int> visible, int at)
    {
        int i = at + 1;
        if (i >= visible.Count || tokens[visible[i]].Type != CobolLexer.DOT) return false;
        for (i++; i < visible.Count; i++)
        {
            int type = tokens[visible[i]].Type;
            if (type == CobolLexer.DOT || EndsAnEmptyParagraph(type))
                return false;
            if (type == CobolLexer.DEBUGGING && i + 1 < visible.Count && tokens[visible[i + 1]].Type == CobolLexer.MODE)
                return true;
        }
        return false;
    }

    /// <summary>The index in <paramref name="visible"/> of the last token of the paragraph whose header word is
    /// <paramref name="visible"/>[<paramref name="at"/>]: its period (the paragraph's own, after the header's), or, in the empty
    /// form <c>OBJECT-COMPUTER. SPECIAL-NAMES. …</c>, the header's period (<see cref="EndsAnEmptyParagraph"/>, the stops
    /// <see cref="DeclaresMode"/> uses).</summary>
    private static int ParagraphEnd(IList<IToken> tokens, List<int> visible, int at)
    {
        int i = at + 1;
        if (i >= visible.Count || tokens[visible[i]].Type != CobolLexer.DOT) return at;
        for (int j = i + 1; j < visible.Count; j++)
        {
            int type = tokens[visible[j]].Type;
            if (type == CobolLexer.DOT) return j;
            if (EndsAnEmptyParagraph(type))
                return j - 1;
        }
        return visible.Count - 1;
    }

    /// <summary>Whether a token of type <paramref name="type"/> after a CONFIGURATION SECTION paragraph's header period begins
    /// what follows the paragraph, so the paragraph had no entry (the empty form <c>SOURCE-COMPUTER. OBJECT-COMPUTER. …</c>, whose
    /// second period §2023:12.3.5.3 SR1 lets go): the next paragraph's header word, the INPUT-OUTPUT SECTION, or the next
    /// division or unit.</summary>
    private static bool EndsAnEmptyParagraph(int type) =>
        type is CobolLexer.SOURCE_COMPUTER or CobolLexer.OBJECT_COMPUTER or CobolLexer.SPECIAL_NAMES or CobolLexer.REPOSITORY
            or CobolLexer.INPUT_OUTPUT or CobolLexer.PROCEDURE or CobolLexer.DATA or CobolLexer.PROGRAM_ID or CobolLexer.END;

    /// <summary>The token extents (first and last token index, hidden-channel text between them included) of the USE FOR DEBUGGING sections of the DECLARATIVES
    /// portion whose header word is <paramref name="visible"/>[<paramref name="at"/>]: a section runs from its header (<c>name SECTION [n] .</c>;
    /// the SECTION of an <c>EXIT SECTION</c> statement is no header) to the next header or the portion's <c>END DECLARATIVES</c>, and is a debugging
    /// section when its first sentence begins <c>USE FOR DEBUGGING</c>. When no section of the portion is any other, the portion's own header and
    /// its END DECLARATIVES are returned too.</summary>
    private static List<HiddenSection> DebuggingSections(IList<IToken> tokens, List<int> visible, int at)
    {
        bool IsHeader(int i) => i + 1 < visible.Count && tokens[visible[i + 1]].Type == CobolLexer.SECTION && tokens[visible[i]].Type != CobolLexer.EXIT;
        bool IsEnd(int i) => i + 1 < visible.Count && tokens[visible[i]].Type == CobolLexer.END && tokens[visible[i + 1]].Type == CobolLexer.DECLARATIVES;
        var found = new List<HiddenSection>();
        int sections = 0, i = at + 2;
        while (i < visible.Count && !IsEnd(i))
        {
            if (!IsHeader(i)) { i++; continue; }
            sections++;
            int next = i + 2;
            while (next < visible.Count && !IsEnd(next) && !IsHeader(next)) next++;
            int period = i + 2;
            while (period < next && tokens[visible[period]].Type != CobolLexer.DOT) period++;
            if (period + 3 < next
                && tokens[visible[period + 1]].Type == CobolLexer.USE && tokens[visible[period + 2]].Type == CobolLexer.FOR
                && tokens[visible[period + 3]].Type == CobolLexer.DEBUGGING)
                found.Add(next < visible.Count
                    ? new HiddenSection(visible[i], visible[next] - 1, Math.Max(tokens[visible[next] - 1].Line, tokens[visible[next]].Line - 1))   // to the line before the next header: a comment line between sections is the section's
                    : new HiddenSection(visible[i], tokens.Count - 1, tokens[^1].Line));
            i = next;
        }
        if (found.Count > 0 && found.Count == sections && i < visible.Count)
        {
            int last = i + 1 < visible.Count && i + 2 < visible.Count && tokens[visible[i + 2]].Type == CobolLexer.DOT ? i + 2 : i + 1;
            found.Add(new HiddenSection(visible[at], visible[at + 1], tokens[visible[at + 1]].Line, IsSection: false));   // the portion's own header and END DECLARATIVES: their own lines
            found.Add(new HiddenSection(visible[i], visible[last], tokens[visible[last]].Line, IsSection: false));
        }
        return found;
    }

    private static void Resolve(IList<IToken> tokens, UnitFrame unit, List<int> keptRegionLines, List<int> keptSourceLines,
        List<int> misplacedLines, HashSet<int> commentLines, List<int> hiddenLines, List<IToken> hiddenSections, HashSet<int> modeUnits)
    {
        if (unit.Mode && unit.HeaderOffset >= 0) modeUnits.Add(unit.HeaderOffset);
        if (!unit.Mode)
            foreach (var (first, last, lastLine, isSection) in unit.DebuggingSections)
            {
                if (isSection) hiddenSections.Add(tokens[first]);
                for (int i = first; i <= last; i++)
                    if (tokens[i].Channel == TokenConstants.DefaultChannel && tokens[i].Type != TokenConstants.EOF)
                        tokens[i] = new CommonToken(tokens[i]) { Channel = CobolLexer.ABSENT_DEBUG_LINE };
                for (int line = tokens[first].Line; line <= lastLine; line++) commentLines.Add(line);
            }
        // §1985:VI.7.3: "A debugging line is only permitted in the separately compiled program after the OBJECT-COMPUTER
        // paragraph"; §2002:6.2.7: "A debugging line is permitted anywhere in a compilation unit after the SOURCE-COMPUTER
        // paragraph" (DebuggingLinePlacement). Mode or no mode, a line that begins before that paragraph's end is misplaced;
        // the caller diagnoses it. A line of spaces from margin A to margin R "is considered the same as a blank line"
        // (the same clause), and a blank line may stand anywhere (§1985:IV.7.2.3), so it is never misplaced.
        foreach (var line in unit.Lines)
            if (!line.Blank && (line.Start <= unit.PermittedFrom || unit.PermittedFrom < 0)) misplacedLines.Add(line.Start);
        if (unit.Mode)                                  // the unit (or a container) declared the mode: its lines are source
        {
            foreach (var line in unit.Lines)
                (line.Region ? keptRegionLines : keptSourceLines).Add(line.Start);   // a region line's text was skipped: the caller lexes it again
            return;
        }
        foreach (var line in unit.Lines)
        {
            Hide(tokens, line);
            commentLines.Add(tokens[line.Start].Line);
            hiddenLines.Add(line.Start);
        }
    }

    /// <summary>A debugging line that is a comment: its marker and its text tokens leave for the
    /// <see cref="CobolLexer.ABSENT_DEBUG_LINE"/> channel. The marker moves too, so a line with no text token (one whose
    /// program-text area is blank) is still found absent in the stream: the stream is where the unit's
    /// <c>WITH DEBUGGING MODE</c> is decided, and <see cref="AbsentLines"/> reads the decision back.</summary>
    private static void Hide(IList<IToken> tokens, Extent line)
    {
        for (int i = line.Start; i < line.End; i++)
            if (i == line.Start || tokens[i].Channel == TokenConstants.DefaultChannel)
                tokens[i] = new CommonToken(tokens[i]) { Channel = CobolLexer.ABSENT_DEBUG_LINE };
    }

    /// <summary>The lines strictly between tokens <paramref name="after"/> and <paramref name="before"/> (indices into
    /// <paramref name="tokenStream"/> as <see cref="Rewrite"/> left it) that are debugging lines the unit does not compile:
    /// comment lines, however little text they hold. A text stage that omits a line marks the line map
    /// (<see cref="WiseOwl.Cobol.Frontend.Common.LineOrigin.Omitted"/>); this stage cannot, because whether a debugging line
    /// is source is decided here, on the tokens, after the line map is built. A diagnostic that must not ask of an omitted
    /// line therefore asks of both.</summary>
    public static IReadOnlySet<int> AbsentLines(ITokenStream tokenStream, int after, int before)
    {
        var lines = new HashSet<int>();
        for (int i = after + 1; i < before; i++)
            if (tokenStream.Get(i) is { Channel: CobolLexer.ABSENT_DEBUG_LINE, Type: CobolLexer.DEBUG_LINE or CobolLexer.DEBUG_LINE_IN_REGION } marker)
                lines.Add(marker.Line);
        return lines;
    }

    /// <summary>One source unit being walked: whether a container or the unit itself declared the mode (so its lines are
    /// source), and the debugging lines inside it that are not inside a unit it contains.</summary>
    private sealed class UnitFrame(bool inheritedMode, int headerOffset)
    {
        public bool DeclaresMode { get; set; }
        /// <summary>The offset of the unit's header token (<see cref="DebuggingModeUnits"/>); -1 for the text before any unit.</summary>
        public int HeaderOffset => headerOffset;
        /// <summary>The token index at or before which a debugging line is misplaced: where the unit's paragraph of the edition's
        /// <see cref="DebuggingLinePlacement"/> ends (OBJECT-COMPUTER, §1985:VI.7.3; SOURCE-COMPUTER, §2002:6.2.7) or, with none,
        /// where its Data or Procedure Division begins; -1 while neither has been met.</summary>
        public int PermittedFrom { get; set; } = -1;
        public bool Mode => inheritedMode || DeclaresMode;
        public List<Extent> Lines { get; } = [];
        /// <summary>The USE FOR DEBUGGING sections of the unit (token extents), comment text when the unit has no mode.</summary>
        public List<HiddenSection> DebuggingSections { get; } = [];
    }
}

/// <summary>What one debugging-line pass read of one token stream (<see cref="DebuggingLineRewriter.Rewrite"/>),
/// one immutable value built fresh per call, so each lex attempt's reading replaces the last and no caller clears a collector.
/// <para><paramref name="FirstSourceRegionLine"/>: the first debugging line inside a PICTURE or subscript region that is source,
/// the lexer skipped its text, so the caller must blank its carrier and lex again
/// (<see cref="DebuggingLineRewriter.WithCarriersBlanked"/>), then read again, or <see langword="null"/> when there is none,
/// which is when the token stream is final.</para>
/// <para><paramref name="SourceLines"/>: the marker of every other debugging line the stream keeps as source: the
/// lines the caller may still have to diagnose, because a source line is not a comment line and the logical conversion passed it
/// over as one. They are this stream's: the final one's are complete apart from the region lines the caller blanked on the way.</para>
/// <para><paramref name="MisplacedLines"/>: the lines that stand where no debugging line may, before the paragraph of the edition's
/// <see cref="DebuggingLinePlacement"/> (§1985:VI.7.3, §2002:6.2.7), in source order; none at an edition without debugging lines.</para>
/// <para><paramref name="CommentLines"/>: the line of the text (the lexer's, 1-based) of every line this pass makes comment:
/// each hidden debugging line, and each line of a hidden debugging section, "compiled as if they were comment lines"
/// (§1985:VI.4.3.4 GR5, §1985:XV.2.1.3 GR2). The lexer skips a floating comment, so no token says what a comment line held; a
/// reader of the TEXT that must not judge a comment line (the COBOL-85 gate of <c>*&gt;</c>, <c>SurvivingFloatingComments</c>)
/// asks this set, the one place that decides it.</para>
/// <para><paramref name="HiddenLines"/>: the marker of every debugging line this pass makes comment: the lines of a
/// unit without the mode, which the caller reads as source once more to show the program they would form (§1985:VI.7.3, "with or
/// without"). Region lines are among them; <see cref="DebuggingLineRewriter.WithCarriersBlanked"/> turns any marker into source
/// text.</para>
/// <para><paramref name="HiddenSections"/>: the header token of every USE FOR DEBUGGING section this pass makes comment, so the
/// caller can still say the program holds one: a comment-treated section is an element the obsolete Debug module has
/// (§1985:p.XVII-86 (obsolete list item 18)), and the warning mechanism of §1985:I.1.5.2.3 indicates its use whether or not the
/// mode compiles it.</para>
/// <para><paramref name="DebuggingModeUnits"/>: the units whose WITH DEBUGGING MODE is on, this pass's one decision, which
/// the binder reads instead of deciding again.</para></summary>
public sealed record DebuggingLineReading(
    IToken? FirstSourceRegionLine,
    IReadOnlyList<IToken> SourceLines,
    IReadOnlyList<IToken> MisplacedLines,
    IReadOnlySet<int> CommentLines,
    IReadOnlyList<IToken> HiddenLines,
    IReadOnlyList<IToken> HiddenSections,
    DebuggingModeUnits DebuggingModeUnits)
{
    /// <summary>The reading of a stream that holds no debugging line and no DEBUGGING word at all: no unit is in the mode.</summary>
    public static DebuggingLineReading None { get; } = new(null, [], [], new HashSet<int>(), [], [], DebuggingModeUnits.None);
}
