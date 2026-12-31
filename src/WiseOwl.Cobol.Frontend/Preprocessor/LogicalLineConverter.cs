// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The ISO §2023:6.5 logical conversion: reads fixed-form and free-form reference format and produces the logical
/// free-form text every later stage reads. Fixed-form: columns 1-6 sequence, 7 indicator, 8-72 program text, 73+
/// outside margin R. Free-form: no column restrictions. A compilation group starts in fixed form unless the
/// <see cref="InitialReferenceFormat"/> selection says otherwise (§2023:7.3.24.3 GR2).
/// </summary>
public static class LogicalLineConverter
{
    /// <summary>Whether a logical line (as <see cref="TextCarrier.DebugLine"/> and the §2023:6.5 conversion leave it) holds no
    /// program text: it is empty, spaces, or the bare carrier of a blank debugging line (which keeps its slot so
    /// <c>DebuggingLineRewriter</c> can decide it). §2023:6.5 GR2: a blank line is one with nothing but spaces
    /// in its program-text area, whichever indicator it carries, so a stage that asks "is there text on this line" asks it
    /// here.</summary>
    public static bool HoldsNoProgramText(string line)
        => CobolSpace.IsBlank(TextCarrier.DebugLine.Strip(line));

    /// <summary>Minimum percentage of lines that must match fixed-form pattern for detection.</summary>
    private const int FixedFormThresholdPercent = 60;

    /// <summary>
    /// The obsolete IDENTIFICATION DIVISION "comment-entry" paragraphs (ISO 1989:1985 §III; obsolete,
    /// removed in COBOL-2002). Their content is free-form commentary: any characters, including embedded
    /// periods, reserved words, numbers and quoted strings, spanning one or more lines until the next
    /// Area-A header. That free text cannot be reliably bounded by a token grammar (e.g. the FCTC address
    /// in RW101A's INSTALLATION contains "...AUTOMATED DATA AND..." and "5203 LEESBURG PIKE"), so we treat
    /// the comment-entry as commentary in the logical conversion, in both reference formats: discard the entry and keep
    /// the paragraph header, written <c>AUTHOR. .</c> (the paragraph's terminating period standing for the entry), so the
    /// parser and the one removal gate (<c>VersionConformancePass</c>, COBOL0902 from 2002) see the same paragraph in
    /// either format and no comment-entry text reaches the lexer, no embedded-period,
    /// terminating-period or unclosed-quotation-mark edge cases reach the grammar or the token rules. In
    /// fixed form the entry is the rest of the header line and its content up to the next Area-A header (COBOL-85); in free
    /// form it is the rest of the header line (GnuCOBOL 3.2's <c>-free</c> reading; docs/conformance D-CE1).
    /// </summary>
    private static readonly HashSet<string> CommentEntryParagraphs = new(CobolKeywords.Comparer)
    {
        "AUTHOR", "INSTALLATION", "DATE-WRITTEN", "DATE-COMPILED", "SECURITY", "REMARKS",
    };

    /// <summary>Whether <paramref name="word"/>, the first word of an Area-A line, names a comment-entry paragraph in the text the
    /// line becomes: <paramref name="asReplaced"/> is the spelling a COPY statement's REPLACING phrase gives the word when the
    /// text is library text (null for none), COBOL-85 reads a comment-entry in the text a COPY statement produces, so a word the
    /// phrase turns into <c>AUTHOR</c> heads one and an <c>AUTHOR</c> it turns into something else does not
    /// (§1985:XII.2.3 SR10).</summary>
    internal static bool IsCommentEntryParagraph(string word, Func<string, string>? asReplaced)
        => CommentEntryParagraphs.Contains(asReplaced is null ? word : asReplaced(word));

    /// <summary>The compiler-directive word this stage owns (ISO §2023:7.3.24; the <c>source-format-directive-2002</c>
    /// registry row's single <c>directiveWords</c> entry; FORMAT and IS are §2023:5.2.3 optional words, not part of
    /// the word).</summary>
    internal const string SourceFormatWord = "SOURCE";

    /// <summary>The one §2023:6.5 logical-conversion walker, for source text and library text (§2023:6.5 applies to both "in
    /// the order that lines of source text and library text are obtained"), also reporting the reference format it
    /// read each physical line in (<paramref name="formats"/>).
    /// <para>Each <c>&gt;&gt;SOURCE FORMAT [IS] {FIXED|FREE}</c> directive (ISO §2023:7.3.24) switches the reference format of the
    /// text that follows it, up to the next directive: the source is partitioned into homogeneous-format segments
    /// (§2023:7.3.24.3 GR1) and each is converted in its own format. The directive line is discarded (§2023:6.5 logical
    /// conversion, step 1) and left as a blank line so downstream source-line numbers stay aligned.</para>
    /// <para>The result carries, per output line, the physical lines and columns of <paramref name="sourcePath"/> it came from, a
    /// fixed-form continuation joins lines and the conversion drops positions 1-7, so without the map every later stage (COPY, the
    /// parser, the binder) would name lines and columns the user cannot find.</para></summary>
    /// <param name="sourceText">The text of one file, its line terminators and tabs as the file holds them.</param>
    /// <param name="gates">The compilation's reference-format diagnostics, the one instance the main source and every
    /// copybook share. They are also the conversion's EDITION (whether fixed form reads <c>*&gt;</c> as a
    /// comment and a <c>&gt;&gt;</c> line as a directive) so there is no conversion without them. Fixed-form
    /// continuation carries two per-edition obligations the column-blind path cannot see downstream:
    /// the col-7 hyphen indicator itself is obsolete at 2023 (Annex F.2 item 4 → COBOL0903, once per
    /// compilation), and continuing a COBOL word across lines is removed at 2023 (Annex E.2 item 1 bullet 2
    /// → COBOL0902, error strict / warning permissive, the pre-removal join semantics preserved).</param>
    /// <param name="sourcePath">The file's path, which the origin of every output line names.</param>
    /// <param name="initialFixed">The format the text starts in: for a compilation group, its
    /// <see cref="InitialReferenceFormat"/> selection (fixed form by default, §2023:7.3.24.3 GR2); for
    /// library text, the format in effect for its COPY statement (§2023:7.3.24.3 GR3). Null detects it
    /// (<see cref="IsFixedForm"/>), the documented <see cref="InitialReferenceFormat.Auto"/> extension, and the library
    /// text of a COPY statement read in a detected-free text (<see cref="ReferenceFormatMap.LibraryTextDefaultAt"/>).</param>
    /// <param name="formats">The reference format each physical line was read in.</param>
    /// <param name="ccvsIndicators">Honor the NIST CCVS column-7 conventions (S/Y debugging lines, P/J/H/E/U excluded
    /// alternates, any other letter a primary-configuration line), the <c>--nist</c> dialect only;
    /// otherwise a character that is not a fixed indicator (§2023:6.2.2) is diagnosed.</param>
    /// <param name="implicitOps">The §2023:14.9.28.4 GR14 implicit PUSH ALL / POP ALL written in this text, at its physical
    /// lines (<see cref="ImplicitFormatOps.In"/>), the format state they save and restore is this walker's.
    /// Null or empty for every text without an exception-checking PERFORM that holds a format
    /// directive in a handler.</param>
    /// <param name="startsInIdentificationDivision">Whether the text starts in an IDENTIFICATION DIVISION, the only
    /// division with comment-entry paragraphs: true for a source text, which begins with one; for library
    /// text, whether its COPY statement stands in one (<see cref="DivisionCursor"/>), or null when that is not known, then
    /// a comment-entry candidate is carried, not decided (<see cref="CommentEntryCarrier"/>).</param>
    /// <param name="pins">The candidates an earlier run of the text stages proved to be program text, which this walker then
    /// reads as the program text they are, not as candidates (<see cref="CommentEntryPins"/>); null for none.</param>
    /// <param name="inclusion">Which text of the run this is (<see cref="CommentEntryPin.Inclusion"/>): the pins it reads
    /// and the candidates it carries are this inclusion's.</param>
    /// <param name="savedFormats">The formats PUSH directives saved before this inclusion, and what each COPY statement it writes
    /// did to them, as the run before found them (<see cref="SavedFormatFlow"/>); null for none.</param>
    /// <param name="paragraphWordAsReplaced">For library text a REPLACING phrase will change: the spelling the phrase gives a
    /// word (<see cref="IsCommentEntryParagraph"/>); null for source text and for library text copied unchanged.</param>
    /// <param name="recordsDiscarded">Whether to record the comments and comment-entries the conversion discards, which a
    /// source listing prints.</param>
    public static MappedText NormalizeToFreeFormMapped(string sourceText, ReferenceFormatDiagnostics gates, string sourcePath,
        bool? initialFixed, out ReferenceFormatMap formats, bool ccvsIndicators = false,
        IReadOnlyList<DirectiveStackOp>? implicitOps = null, bool? startsInIdentificationDivision = true,
        CommentEntryPins? pins = null, int inclusion = CommentEntryPins.SourceText, Func<string, string>? paragraphWordAsReplaced = null,
        bool recordsDiscarded = false, SavedFormatFlow? savedFormats = null)
    {
        // The line-entry stage: every line below is read from here, terminators, tabs and (under
        // --nist) archive markers are settled, so no consumer splits, trims or expands anything itself.
        var written = PhysicalLines.Read(sourceText, ccvsIndicators).Lines;

        // IBM's CBL and PROCESS lines (an extension) stand before a unit's text in any position, so they are taken out before the format is
        // asked for: every step below reads a blank line in the place of each. A source text's alone, never a library text's.
        var optionLines = inclusion == CommentEntryPins.SourceText ? CompilerOptionLines.In(written, initialFixed) : [];
        var lines = written;
        if (optionLines.Count > 0)
        {
            var without = written.ToArray();
            foreach (var line in optionLines) without[line.Index] = without[line.Index] with { Text = "" };
            lines = without;
            var first = optionLines[0];
            gates.OnCompilerOptionLines(sourcePath, first.Index + 1, PhysicalLine.ColumnOf(written[first.Index].Columns, first.WordAt),
                [.. optionLines.SelectMany(static l => l.Options)]);
        }

        // The initial format: the one the caller selected (fixed form by default, §2023:7.3.24.3 GR2) or inherited from the
        // COPY statement (§2023:7.3.24.3 GR3), or, only under the documented Auto extension, the one IsFixedForm detects in the text
        // before the first line that could be a >>SOURCE directive in either reading.
        bool firstFixed = initialFixed ?? IsFixedForm(lines[..FirstSourceDirectiveCandidate(lines)]);
        var (segments, directiveLines, saved) = FormatSegments(lines, firstFixed, gates, sourcePath, implicitOps ?? [],
            savedFormats ?? SavedFormatFlow.None, inclusion);
        // What each physical line is, recorded where the conversion decides it; where it discards a line's text as a
        // comment or a comment-entry is recorded too, for a source listing only.
        var kinds = new PhysicalLineRecord(lines.Length, recordsDiscarded);

        // No format boundary → the whole text is one segment in its initial format.
        if (segments.Count == 0)
        {
            bool? inIdentificationDivision = startsInIdentificationDivision;
            var (wl, wo) = ConvertSegment(lines, firstFixed, gates, sourcePath, ccvsIndicators, pins, inclusion, gatesLineLength: true, paragraphWordAsReplaced, kinds, ref inIdentificationDivision);
            MarkOptionLines();
            formats = ReferenceFormatMap.Create(firstFixed, detected: initialFixed is null, [], directiveLines, written, kinds.Kinds,
                kinds.Discarded, saved);
            return Mapped(wl, wo, sourcePath);
        }

        // Per-segment. The initial segment (before the first boundary) is in the initial format; each subsequent
        // segment is in the format its boundary left in force (GR4 bootstrap: a leading directive makes the initial
        // segment empty, so its format governs from the next line). Emit one output line per source line, the
        // directive lines blanked: a fixed segment's continuation joins reduce its line count exactly as the
        // whole-file path already does.
        // A segment boundary at 0-based line i changes the format from the NEXT line: 1-based line i + 2.
        var outLines = new List<string>();
        var outOrigins = new List<LineOrigin>();   // where each output line came from
        bool segFixed = firstFixed;
        bool? inIdentification = startsInIdentificationDivision;   // carried across the text's segments, in either format
        int segStart = 0;
        for (int s = 0; s <= segments.Count; s++)
        {
            // A >>POP boundary keeps its line (DirectiveSiteProcessor consumes it after COPY) so the line closes
            // the segment it ends, in that segment's format; a >>SOURCE line is discarded here (§2023:6.5 step 1).
            bool keepsLine = s < segments.Count && segments[s].KeepsLine;
            int segEnd = s < segments.Count ? segments[s].Index + (keepsLine ? 1 : 0) : lines.Length;   // exclusive
            if (segEnd > segStart)
            {
                var (sl, so) = ConvertSegment(lines[segStart..segEnd], segFixed, gates, sourcePath, ccvsIndicators, pins, inclusion, gatesLineLength: true, paragraphWordAsReplaced, kinds, ref inIdentification);
                outLines.AddRange(sl);
                outOrigins.AddRange(so);
            }
            if (s < segments.Count)
            {
                if (!keepsLine)
                {
                    kinds.Kinds[segments[s].Index] = PhysicalLineKind.Directive;   // a >>SOURCE FORMAT line, discarded here (§2023:6.5 GR1)
                    outLines.Add("");                 // the discarded directive line → a blank line (slot preserved)
                    outOrigins.Add(new LineOrigin(new SourceOrigin(sourcePath, segments[s].Index + 1)));
                }
                segFixed = segments[s].Fixed;
                segStart = segments[s].Index + 1;
            }
        }
        MarkOptionLines();
        formats = ReferenceFormatMap.Create(firstFixed, detected: initialFixed is null,
            segments.Select(s => (s.Index + 2, s.Fixed)), directiveLines, written, kinds.Kinds, kinds.Discarded, saved);
        return Mapped(outLines, outOrigins, sourcePath);

        void MarkOptionLines()
        {
            foreach (var line in optionLines) kinds.Kinds[line.Index] = PhysicalLineKind.CompilerOptions;
        }
    }

    /// <summary>
    /// The reference-format segment boundaries of a text, found by reading it IN ORDER with the format in effect as
    /// state (§2023:6.5: "the reference format mode is determined" by each SOURCE FORMAT directive line as the lines are
    /// obtained): a &gt;&gt;SOURCE line (discarded, §2023:6.5 GR1) resolved to the format it leaves in force (a malformed
    /// operand selects none and carries the current one on), and every &gt;&gt;POP that restores a
    /// different format than the one in force (it keeps its line; §2023:7.3.20 / §2023:7.3.22). The format is
    /// carried by the one <see cref="DirectiveStateStack"/> (<see cref="SavedFormatWalk"/>, which begins with what the texts before
    /// this one saved): this stage's share of the directive state, as the
    /// conditional-compilation driver holds the compilation variables.
    /// <para>A line is a directive line only in the program-text area of the format in effect
    /// (<see cref="DirectiveText"/>): character positions 8-72 of a source line in fixed form (the
    /// sequence area may hold any character, §2023:6.3.2), and the whole line in free form.</para>
    /// <para>Where the edition has compiler directives (<c>HasCompilerDirectives</c>, 2002 on) this stage consumes the
    /// &gt;&gt;SOURCE FORMAT line (it must, the following segment's reference format depends on it), so the line never
    /// reaches the shared directive-recognition point in TextManipulationRun, and the operand check
    /// (COBOL1911) is asked here. Where it has none (--std 85) no directive line is recognized at all:
    /// the line stays text and the driver emits the COBOL0900 introduction gate
    /// (source-format-directive-2002), once, with the operand check.</para>
    /// <para>A PUSH or POP of the SOURCE FORMAT directive acts here, and in the false path of an if or EVALUATE directive too.
    /// "SOURCE FORMAT directives in the false path shall be processed to correctly interpret input lines" (§2023:7.2.1 step 1), and which
    /// format the lines after a POP are in is that same question: <c>&gt;&gt;PUSH SOURCE</c>, <c>&gt;&gt;SOURCE FREE</c>,
    /// <c>&gt;&gt;POP SOURCE</c> in a false path leaves the format as it was only if all three are processed. The conversion is
    /// before the selection of lines (step 2), so this stage does not ask which path a line is in. It alone knows what is saved
    /// for the directive, so it alone warns of a POP SOURCE that finds nothing (COBOL2297); the ALL form saves and restores the
    /// format here, and every other directive's state in the stages that read the selected lines.</para>
    /// <para>Recognition is by the directive word through the one compiler-directive line parse
    /// (<see cref="CompilerDirectiveLine"/>), never by the whole line's shape, so a legal
    /// <c>&gt;&gt;SOURCE FORMAT FIXED *&gt; switch</c> with its inline comment is recognized.</para>
    /// </summary>
    private static (List<(int Index, bool Fixed, bool KeepsLine)> Segments, List<int> DirectiveLines, SavedFormatWalk Saved) FormatSegments(
        ReadOnlySpan<PhysicalLine> lines, bool initialFixed, ReferenceFormatDiagnostics gates, string file,
        IReadOnlyList<DirectiveStackOp> implicitOps, SavedFormatFlow savedFormats, int inclusion)
    {
        bool current = initialFixed;
        var state = new SavedFormatWalk(new DirectiveValueCarrier<bool>(() => current, saved => current = saved),
            savedFormats.Before(inclusion));
        var copies = savedFormats.CopiesIn(inclusion);
        int nextCopy = 0;
        var segments = new List<(int Index, bool Fixed, bool KeepsLine)>();
        var directiveLines = new List<int>();   // every written SOURCE FORMAT / PUSH / POP line (ReferenceFormatMap.DirectiveLines)
        // §2023:14.9.28.4 GR14's implicit ops, as boundaries between physical lines (see ImplicitBoundaries).
        var boundaries = ImplicitBoundaries(implicitOps);
        int nextBoundary = 0;
        for (int i = 0; i < lines.Length; i++)
        {
            // A COPY statement that ends before this line: what its library text saved and restored.
            for (; nextCopy < copies.Count && copies[nextCopy].FromLine <= i + 1; nextCopy++)
                state.Apply(copies[nextCopy].Change, i + 1);
            // The implicit PUSH ALL / POP ALL boundaries that fall before this line apply before it is read: through the
            // same stack the written >>PUSH / >>POP use, so they nest with them and restore whatever format is in force.
            // A POP that restores a different format closes the previous line's segment: the restored format governs this
            // line itself ("immediately preceding the END PERFORM phrase"), and the line before it is kept (it is not a
            // directive line, so nothing of it is discarded), the shape of a written POP's boundary one line earlier.
            while (nextBoundary < boundaries.Count && boundaries[nextBoundary].BeforeLine <= i + 1)
            {
                bool before = current;
                state.Apply(new DirectiveStackOp(i + 1, boundaries[nextBoundary++].Kind, null), i + 1);
                if (current != before) segments.Add((i - 1, current, true));
            }
            CompilerDirectiveLine d = default;
            bool readFixed = current;   // the form the directive line was read in: its column depends on it
            bool isDirective = DirectiveText(lines[i].Text, current) is { } text && CompilerDirectiveLine.TryParse(text, out d);
            // §2023:7.3.24.3 GR4: "A SOURCE FORMAT directive that is the first line of a compilation group or library text
            // may be in either fixed form or free form": so `>>SOURCE FORMAT FREE` in column 1 of line 1 is a
            // directive even though the text starts in fixed form, where column 1 is the sequence area.
            if (!isDirective && i == 0 && DirectiveText(lines[0].Text, !current) is { } other
                && CompilerDirectiveLine.TryParse(other, out d) && d.Word == SourceFormatWord)
            {
                isDirective = true;
                readFixed = !current;
            }
            // COBOL-85 has no compiler directive lines (§1985:III.2 GRL4.3): a line there that begins `>>` is
            // text-words, so it switches no format and is not discarded here. Where it is a directive the conditional-compilation
            // loop still gates it; inside COPY/REPLACE pseudo-text it stays the text it is.
            if (!isDirective || !gates.HasCompilerDirectives) continue;
            if (DirectiveStackOp.TryParse(d, i + 1, out var op))
            {
                directiveLines.Add(i + 1);
                bool before = current;
                if (!state.Apply(op, i + 2)) gates.OnUnsuccessfulPopSource(file, i + 1, d.Operand, DirectiveIndicatorIndex(lines[i], readFixed));
                if (current != before) segments.Add((i, current, true));
            }
            else if (d.Word == SourceFormatWord)
            {
                directiveLines.Add(i + 1);
                gates.OnSourceFormatDirective(file, i + 1, d, DirectiveIndicatorIndex(lines[i], readFixed));
                if (CompilerDirectiveCatalog.TryOperandWord(SourceFormatWord, d.Operand, out string w) && w is "FIXED" or "FREE")
                    current = w == "FIXED";
                segments.Add((i, current, false));
            }
        }
        // A COPY statement on the last line.
        for (; nextCopy < copies.Count; nextCopy++) state.Apply(copies[nextCopy].Change, copies[nextCopy].FromLine);
        return (segments, directiveLines, state);
    }

    /// <summary>ISO §2023:14.9.28.4 GR14's implicit PUSH ALL / POP ALL as boundaries between physical lines,
    /// in the order they apply (<paramref name="ops"/> are at this text's physical lines and in token order, which nests
    /// each PERFORM's pair, <see cref="ImplicitFormatOps"/>). A reference format is read per line, so an op is a position
    /// between two lines, and the two ops of a pair sit on opposite sides of the lines they bracket:
    /// <list type="bullet">
    /// <item>the PUSH, "assumed at the end of imperative-statement-1", after the physical line P that ends it, so it
    /// takes effect before line P + 1;</item>
    /// <item>the POP, "immediately preceding the END PERFORM phrase", before the physical line L that holds the phrase,
    /// so the restored format governs END-PERFORM's own line (§2023:7.3.24.3 1: the format governs "the source text … following"
    /// the directive, and the phrase follows the POP).</item>
    /// </list>
    /// Ties keep token order, so an inner PERFORM's POP precedes an outer one's. <see cref="ImplicitFormatOps.Place"/> hands a
    /// text no pair that brackets none of its lines, and one op of a pair whose other op stands in another text: what is saved
    /// passes between the two through <see cref="SavedFormatFlow"/>.</summary>
    private static List<(int BeforeLine, DirectiveStackKind Kind)> ImplicitBoundaries(IReadOnlyList<DirectiveStackOp> ops)
    {
        if (ops.Count == 0) return [];
        // OrderBy is stable, so ties keep token order.
        return [.. ops.Select(op => (BeforeLine: op.Kind == DirectiveStackKind.Push ? op.Line + 1 : op.Line, op.Kind))
            .OrderBy(b => b.BeforeLine)];
    }

    /// <summary>The program-text area in which a compiler directive line is recognized, in the reference format in
    /// effect (§2023:7.3.3 SR3: "When the reference format is fixed-form, a compiler directive shall be written in the
    /// program-text area"; SR2: "A compiler directive shall be preceded only by zero, one, or more space
    /// characters"), character positions 8 through margin R of a SOURCE line in fixed form (a comment, debugging or
    /// continuation line holds no directive), the whole line in free form, or null when the line holds none.</summary>
    private static string? DirectiveText(string line, bool fixedForm)
    {
        if (!fixedForm) return line;
        var fixedLine = new FixedFormLine(line);
        return fixedLine.HasProgramText && fixedLine.Indicator.Value == ' ' ? fixedLine.ProgramText : null;
    }

    /// <summary>The 0-based physical column (a character position of the line as the file holds it) of
    /// the directive indicator of a line <see cref="DirectiveText"/> read as a directive in the given form, where a
    /// diagnostic about the line points, as every other directive's does
    /// (<see cref="CompilerDirectiveLine.IndicatorIndex"/>): the program-text area's start in fixed form (0 in free
    /// form) plus the spaces before the indicator, mapped back through the line's column map.</summary>
    private static int DirectiveIndicatorIndex(PhysicalLine line, bool fixedForm)
    {
        int start = fixedForm ? new FixedFormLine(line.Text).ProgramTextIndex : 0;
        int expanded = start + CompilerDirectiveLine.IndicatorIndex(DirectiveText(line.Text, fixedForm)!);
        return line.Columns is null ? expanded : line.Columns.ToPhysical(expanded);
    }

    /// <summary>For the <see cref="InitialReferenceFormat.Auto"/> detector only: the index of the first line that is a
    /// &gt;&gt;SOURCE directive in either reading (the format is not known yet, it is what is being detected), or
    /// the line count. The detector classifies the text before it.</summary>
    private static int FirstSourceDirectiveCandidate(ReadOnlySpan<PhysicalLine> lines)
    {
        for (int i = 0; i < lines.Length; i++)
            foreach (bool fixedForm in (ReadOnlySpan<bool>)[true, false])
                if (DirectiveText(lines[i].Text, fixedForm) is { } text
                    && CompilerDirectiveLine.TryParse(text, SourceFormatWord, out _))
                    return i;
        return lines.Length;
    }

    /// <summary>Assemble output lines and their origins into a <see cref="MappedText"/> of <paramref name="file"/>.</summary>
    private static MappedText Mapped(List<string> outLines, List<LineOrigin> outOrigins, string file)
    {
        var origins = new LineOrigin[outLines.Count == 0 ? 1 : outLines.Count];
        for (int i = 0; i < origins.Length; i++) origins[i] = i < outOrigins.Count ? outOrigins[i] : new LineOrigin(new SourceOrigin(file, 1));
        return new MappedText(string.Join('\n', outLines), origins);
    }

    /// <summary>
    /// The <see cref="InitialReferenceFormat.Auto"/> extension's detector, never the default (it reads
    /// conforming fixed-form source with a non-numeric or blank sequence area and text past margin R as free form).
    /// Heuristic detection of fixed-form. Text is taken as fixed form when more than
    /// <see cref="FixedFormThresholdPercent"/> percent of its non-blank lines have a fixed indicator in column 7
    /// (space, *, /, D or -) after a sequence area of digits or spaces, and either some such line has a digit in
    /// columns 1-6, or some has a non-space indicator and no line runs past margin R.
    /// </summary>
    public static bool IsFixedForm(ReadOnlySpan<PhysicalLine> lines)
    {
        // NOTE: do not treat the presence of a *> floating comment (COBOL-2002, ISO §2023:6.2.3) as proof of
        // free-form. *> is legal in both fixed and free reference format; a file with a genuine fixed-format
        // column structure (numeric sequence area + consistent column-7 indicators) is fixed-format that merely
        // uses inline comments, and must still be column-normalized. Classification is therefore driven purely
        // by the structural heuristic below; the fixed-form converter strips any inline *> from the source area.
        int fixedIndicators = 0;
        int totalLines = 0;
        bool hasNumericSequence = false;
        bool hasFixedIndicatorGlyph = false;
        bool hasContentPastSourceArea = false;

        foreach (var physical in lines)
        {
            string line = physical.Text;
            if (CobolSpace.IsBlank(line)) continue;
            totalLines++;

            // A detection heuristic, not a spec rule: do not restate it as one.
            // ISO §2023:6.3.1: "The rightmost character position of the program-text area is a fixed position
            // defined by the IMPLEMENTOR" (margin R). The standard does not mandate column 72, and characters
            // beyond margin R are not an error: they are simply outside the program-text area (§2023:6.3.4;
            // comment-text likewise runs only "up to margin R"). ISO 2023 has no "identification area"; that
            // was a COBOL-85 card-image convention.
            // What this flag captures: our margin R is column 72 (Annex A item 158, a required documented
            // item, recorded in docs/conformance/7). Source with real text past column 72 is therefore
            // source we would truncate if we treated it as fixed, so (absent a numeric sequence area proving
            // card-image origin) it is far likelier to be free-form. NIST/CCVS fills 73-80 with its member tag
            // ("IX2164.2") and is fixed-form, which is why a numeric sequence area overrides this signal.
            var fixedLine = new FixedFormLine(line);
            if (!CobolSpace.IsBlank(fixedLine.BeyondMarginR))
                hasContentPastSourceArea = true;

            if (fixedLine.HasIndicator)
            {
                int indicator = fixedLine.Indicator.Value;
                if (indicator is ' ' or '*' or '/' or 'D' or 'd' or FixedFormLine.ContinuationIndicator)
                {
                    bool seqOk = true;
                    foreach (var c in fixedLine.SequenceArea.EnumerateRunes())
                    {
                        if (!Rune.IsDigit(c) && c.Value != ' ')
                        {
                            seqOk = false;
                            break;
                        }
                    }
                    if (seqOk)
                    {
                        fixedIndicators++;
                        foreach (var c in fixedLine.SequenceArea.EnumerateRunes())
                        {
                            if (Rune.IsDigit(c))
                            {
                                hasNumericSequence = true;
                                break;
                            }
                        }
                        // A non-space indicator in column 7 is independent positive evidence of fixed format.
                        // The sequence area is OPTIONAL (ISO §2023:6.2.1, it "may be used to label a source line"),
                        // so a great deal of real-world COBOL leaves columns 1-6 blank and is still fixed-form.
                        // Requiring a numeric sequence area would misclassify every such file as FREE-form, where a
                        // '*' in column 7 is a stray token, not a comment indicator, so an ordinary
                        // comment line would become a syntax error. NIST/CCVS programs always
                        // fill the sequence area; real-world files often do not.
                        if (indicator is not ' ') hasFixedIndicatorGlyph = true;
                    }
                }
            }
        }

        // Either signal suffices: a numeric sequence area, or a real column-7 indicator glyph. Both are
        // gated behind the same structural ratio (columns 1-6 digits-or-blank and a valid indicator on most
        // lines), which is what keeps genuinely free-form source (whose code starts at column 1, so columns
        // 1-6 hold letters and seqOk fails) from being dragged into the fixed branch.
        // A numeric sequence area is decisive on its own (the NIST/CCVS shape).
        // Failing that, a real column-7 indicator glyph means fixed-form only if nothing runs past column 72:
        // free-form source is not column-bounded, so text in 73+ is proof the file is not fixed. Without this
        // veto free-form programs would be taken as fixed, and truncation at column 72 would silently cut their code.
        bool fixedShape = hasNumericSequence || (hasFixedIndicatorGlyph && !hasContentPastSourceArea);
        return totalLines > 0 && fixedShape &&
               fixedIndicators * 100 / totalLines > FixedFormThresholdPercent;
    }

    /// <summary>Convert one text, or one SOURCE FORMAT segment of it, in its reference format: the fixed-form or the
    /// free-form classifier, each feeding the one <see cref="LogicalLineBuilder"/>. <paramref name="inIdentificationDivision"/>
    /// is the division the segment starts in (null: not known), and on return the one it ends in: the next segment starts
    /// there, whatever its format. <paramref name="gatesLineLength"/> is false only for the lines of a carried comment-entry
    /// candidate (<see cref="ConvertCommentEntryCandidate"/>), which the conversion that carried them has gated already.</summary>
    private static (List<string> Lines, List<LineOrigin> Origins) ConvertSegment(ReadOnlySpan<PhysicalLine> lines, bool isFixed,
        ReferenceFormatDiagnostics gates, string file, bool ccvsIndicators, CommentEntryPins? pins, int inclusion, bool gatesLineLength,
        Func<string, string>? asReplaced, PhysicalLineRecord? kinds, ref bool? inIdentificationDivision)
    {
        if (isFixed)
        {
            var fixedForm = new FixedFormConverter(gates, file, ccvsIndicators, inIdentificationDivision, pins, inclusion, asReplaced, kinds);
            var converted = fixedForm.Convert(lines);
            inIdentificationDivision = fixedForm.InIdentificationDivision;
            return converted;
        }
        var freeForm = new FreeFormConverter(gates, file, inIdentificationDivision, pins, inclusion, gatesLineLength, asReplaced, kinds);
        var result = freeForm.Convert(lines);
        inIdentificationDivision = freeForm.InIdentificationDivision;
        return result;
    }

    /// <summary>The free-form line-length gate (a free-form line holds at most <see cref="FreeFormMaxPositions"/> character
    /// positions) for one physical line, reported through the compilation's reference-format diagnostics.</summary>
    internal static void ReportLineLength(ReferenceFormatDiagnostics gates, string file, in PhysicalLine line)
    {
        int positions = CharacterPositions.Count(line.Text);
        if (positions > FreeFormMaxPositions) gates.OnFreeFormLineTooLong(file, line.Number, positions);
    }

    /// <summary>The most character positions a free-form line may have (§2023:6.1 SR3a): "ranging from a minimum of 0 to a
    /// maximum of 255"), positions as DOC-A.1-157 counts them, so on the expanded line. Asked in the free-form arm
    /// because a fixed-form line may run past margin R and only its program-text area counts.</summary>
    internal const int FreeFormMaxPositions = 255;

    /// <summary>
    /// If the line's program text begins in area A (<see cref="FixedFormLine.BeginsInAreaA"/>, the one definition of
    /// the area), return the word it begins with (the run of non-space, non-period characters), else null. Used for the
    /// COBOL-85 comment-entry paragraph, which begins and ends at an Area-A word (<c>CommentEntryOf</c>); which DIVISION
    /// the text is in is never decided by the area a word begins in (<see cref="DivisionCursor"/>).
    /// </summary>
    internal static string? FirstAreaAWord(FixedFormLine line, string programText)
    {
        if (!line.BeginsInAreaA) return null;   // blank line, or text begins in area B (not a header)
        int start = line.ProgramTextStart;
        return programText[start..WordEnd(programText, start)];
    }

    /// <summary>The logical-conversion text of a comment-entry paragraph's header line, in either reference format: the
    /// paragraph word at its own position, its period, and the explicit terminating period that stands for the discarded
    /// comment-entry. <paramref name="programText"/> begins with the word, after any spaces.
    /// <para>A paragraph header is "A reserved word, followed by the separator period" (§1985:III), and the Identification
    /// Division's format prints the period of each comment-entry paragraph, which "has the status of a required word"
    /// (§1985:IV.2.1.6): when <paramref name="periodRequired"/> (fixed form, COBOL-85's own reference format) and no separator
    /// period follows the word, COBOL7166 is reported at the word and the header is written as if it had
    /// one, so the parse recovers without a cascade. Free form is the extension of docs/conformance D-CE1, whose period
    /// is optional.</para></summary>
    internal static string CommentEntryHeader(string programText, TextSite site, string file, ReferenceFormatDiagnostics gates,
        bool periodRequired)
    {
        int wordStart = LogicalLineBuilder.FirstNonSpace(programText);
        int wordEnd = WordEnd(programText, wordStart);
        if (periodRequired && !SeparatorPeriodFollows(programText, wordEnd))
            gates.OnCommentEntryHeaderWithoutPeriod(file, site.Line, site.Col(wordStart), programText[wordStart..wordEnd]);
        return programText[..wordEnd] + ". .";
    }

    /// <summary>The index in <paramref name="programText"/> (a comment-entry paragraph's header line, as
    /// <see cref="CommentEntryHeader"/> reads it) at which the comment-entry the conversion discards begins: the first character
    /// after the header word's separator period. The source listing's reading of the line, recorded
    /// for a header the conversion decides and for a candidate it carries alike, so the two never disagree.</summary>
    internal static int CommentEntryStart(string programText)
    {
        int entry = WordEnd(programText, LogicalLineBuilder.FirstNonSpace(programText));
        while (entry < programText.Length && programText[entry] == ' ') entry++;
        if (entry < programText.Length && programText[entry] == '.') entry++;
        while (entry < programText.Length && programText[entry] == ' ') entry++;
        return entry;
    }

    /// <summary>Whether the first non-space character at or after <paramref name="from"/> is a separator period: a period
    /// followed by a space or the end of the line (§1985:IV.2.1.6).</summary>
    private static bool SeparatorPeriodFollows(string text, int from)
    {
        int at = from;
        while (at < text.Length && text[at] == ' ') at++;
        return at < text.Length && text[at] == '.' && (at + 1 == text.Length || text[at + 1] == ' ');
    }

    /// <summary>The end (exclusive) of the word that begins at <paramref name="start"/>: the run of characters up to a
    /// space or a period. How a comment-entry paragraph's header word is read, in both reference formats.</summary>
    internal static int WordEnd(string text, int start)
    {
        int end = start;
        while (end < text.Length && text[end] is not (' ' or '.')) end++;
        return end;
    }

    /// <summary>The logical conversion of one carried comment-entry candidate (<see cref="CommentEntryCarrier"/>: the header
    /// line and the lines of its entry, in order) once <see cref="CommentEntryResolver"/> knows the division the compiled
    /// text stands in (docs/conformance D-CE2). The carried lines are physical lines of one text in one
    /// reference format, so the two outcomes are the ones the conversion would have produced had it known:
    /// <list type="bullet">
    /// <item><paramref name="inIdentificationDivision"/>: a comment-entry (docs/conformance D-CE1). The paragraph header
    /// stays program text, the parser and the one removal gate (<c>VersionConformancePass</c>, COBOL0902 from 2002) must
    /// see the paragraph in fixed form as they do in free form, and only the entry is
    /// discarded. The entry's end is implied by the next Area-A word (COBOL-85), so the paragraph's terminating period is
    /// written explicitly: <c>AUTHOR. .</c> is the paragraph <c>AUTHOR DOT DOT</c> with no content. No reference-format
    /// diagnostic is asked of text that is commentary.</item>
    /// <item>otherwise: a paragraph of the program, converted as the ordinary lines they are, through the same walker and
    /// the compilation's reference-format diagnostics.</item>
    /// </list>
    /// The free-form line-length gate is not asked here: the conversion that carried the candidate asked it of every physical
    /// line, an omitted conditional-compilation branch's too. The result has at most
    /// one line per carried line; the caller keeps the slots the carriers held.</summary>
    internal static (List<string> Lines, List<LineOrigin> Origins) ConvertCommentEntryCandidate(
        IReadOnlyList<CommentEntryCarrier.Carried> candidate, string file, bool inIdentificationDivision,
        ReferenceFormatDiagnostics gates)
    {
        bool isFixed = candidate[0].IsFixed;
        if (!inIdentificationDivision)
        {
            bool? noComments = false;   // the converter reads no comment-entry where the division is none
            return ConvertSegment([.. candidate.Select(c => c.Line)], isFixed, gates, file, candidate[0].CcvsIndicators, pins: null, candidate[0].Inclusion, gatesLineLength: false, asReplaced: null, kinds: null, ref noComments);
        }
        var builder = new LogicalLineBuilder(file, gates, isFixed, kinds: null);   // the kinds were recorded when the candidate was carried
        foreach (var carried in candidate)
        {
            var line = carried.Line;
            // The program text and where it begins in the line: a fixed-form line's program-text area, a free-form line whole.
            var (area, index) = isFixed ? FixedProgramText(line.Text) : (line.Text, 0);
            var site = new TextSite(line.Number, index, line.Columns);
            if (carried.IsHeader)
            {
                // Where its comment-entry begins was recorded when the candidate was carried (PhysicalLineRecord.Discarded).
                builder.Emit(CommentEntryHeader(area, site, file, gates, periodRequired: isFixed), site);
            }
            else
            {
                // §1985:VI.3.2.1.2 SR1: a body line with the continuation indicator, as the converter reports a certain entry's.
                if (isFixed && new FixedFormLine(line.Text).Indicator.Value == FixedFormLine.ContinuationIndicator)
                    gates.OnCommentEntryContinued(file, line.Number);
                builder.Discard(site);
            }
        }
        return builder.Result;
    }

    private static (string Area, int Index) FixedProgramText(string text)
    {
        var line = new FixedFormLine(text);
        return (line.ProgramText, line.ProgramTextIndex);
    }
}
