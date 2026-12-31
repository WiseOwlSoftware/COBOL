// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The <see cref="InitialReferenceFormat.Auto"/> extension's detector (docs/conformance DOC-A.1-158), never the default.
/// The standard defines no detection: its default is fixed form (§2023:7.3.24.3 GR2).
/// <para><b>The one rule.</b> The detector asks of each line which format cannot read it, and the format fewer lines
/// refuse is chosen. A line both formats read says nothing, wherever its text begins: fixed form leaves positions 1-6
/// to anything (§2023:6.3.2) and free form has no columns. As many lines for each format is fixed form, the default.</para>
/// <para>What one format cannot read (§2023:6.3 fixed form, §2023:6.4 free form):</para>
/// <list type="bullet">
/// <item>not fixed: position 7, the indicator area, holds a character that is no indicator;</item>
/// <item>not free: positions 1-6 are a sequence number;</item>
/// <item>not free: the line begins, at position 7, with the comment indicator <c>*</c> or <c>/</c> and not with <c>*&gt;</c>;</item>
/// <item>not free: the positions past margin R hold card tags, a numbered word on two lines or more.</item>
/// </list>
/// <para><b>Margin R decides only what the lines leave open.</b> Program text past margin R is legal fixed form, which
/// ignores it (§2023:6.3.1), so a line that carries some is read by both formats, as two different statements. It is no
/// reason against a layout the lines above show. In a text where no line is refused by either format it is the only
/// difference between the two readings, and free form, which keeps the statement whole, is chosen. A text with no such
/// line either reads alike in both and takes the format its reader falls back on: fixed form for a compilation group, the
/// COPY statement's for library text.</para>
/// </summary>
public static class ReferenceFormatDetector
{
    /// <summary>The fewest digits that make a sequence number area without a space in it a sequence NUMBER. A level
    /// number indented in free-form text puts at most two digits there.</summary>
    private const int SequenceNumberDigits = 3;

    /// <summary>What the lines of one text say about its reference format.</summary>
    public static ReferenceFormatEvidence Examine(ReadOnlySpan<PhysicalLine> lines)
    {
        Tally fixedOnly = default, freeOnly = default, cut = default, tags = default;
        foreach (var physical in lines)
        {
            if (CobolSpace.IsBlank(physical.Text)) continue;
            switch (Read(physical.Text))
            {
                case LineEvidence.Fixed: fixedOnly.Add(physical.Number); break;
                case LineEvidence.Free: freeOnly.Add(physical.Number); break;
                case LineEvidence.Cut: cut.Add(physical.Number); break;
                case LineEvidence.Tag: tags.Add(physical.Number); break;
            }
        }
        // One numbered word past margin R may be the tail of a statement; a column of them is a column of tags
        // (the recurrence MarginRCut asks before it stays silent about one).
        if (tags.Lines >= MarginRCut.RecurrenceThatMakesATag)
            fixedOnly = new Tally
            {
                Lines = fixedOnly.Lines + tags.Lines,
                First = fixedOnly.Lines == 0 ? tags.First : Math.Min(fixedOnly.First, tags.First),
            };
        return new ReferenceFormatEvidence(fixedOnly.Lines, fixedOnly.First, freeOnly.Lines, freeOnly.First, cut.Lines, cut.First);
    }

    /// <summary>How many lines say one thing, and the number of the first.</summary>
    private struct Tally
    {
        public int Lines, First;

        public void Add(int number)
        {
            if (Lines++ == 0) First = number;
        }
    }

    private enum LineEvidence { None, Fixed, Free, Cut, Tag }

    private static LineEvidence Read(string text)
    {
        var line = new FixedFormLine(text);
        int indicator = line.Indicator.Value;
        // 'D' and 'd' are the debugging indicator.
        if (indicator is not (' ' or '*' or '/' or 'D' or 'd' or FixedFormLine.ContinuationIndicator))
            return LineEvidence.Free;
        if (IsSequenceNumber(line.SequenceArea)) return LineEvidence.Fixed;
        if (indicator is '*' or '/')
        {
            // A comment line. Free form reads it too only as a comment, `*>`; after program text in positions 1-6 the
            // asterisk is an operator of a free-form line that happens to stand in position 7, and says nothing.
            if (!CobolSpace.IsBlank(line.SequenceArea)) return LineEvidence.None;
            return text.AsSpan().TrimSpacesStart().StartsWith("*>", StringComparison.Ordinal) ? LineEvidence.None : LineEvidence.Fixed;
        }

        return PastMarginR(line);
    }

    /// <summary>Whether the sequence number area holds a sequence number: no space, and digits enough.</summary>
    private static bool IsSequenceNumber(ReadOnlySpan<char> area)
    {
        int digits = 0;
        foreach (var c in area.EnumerateRunes())
        {
            if (c.Value == ' ') return false;
            if (Rune.IsDigit(c)) digits++;
        }
        return digits >= SequenceNumberDigits;
    }

    /// <summary>What the text past margin R of a source line says: nothing when there is none or it is commentary; a card
    /// tag when it is one short word that is set apart from the program text by a space, or fills positions 73-80; and
    /// otherwise program text the margin would cut. A period or a quotation mark alone is
    /// program text: cut, it leaves a sentence or a literal open.</summary>
    private static LineEvidence PastMarginR(FixedFormLine line)
    {
        ReadOnlySpan<char> beyond = line.BeyondMarginR;
        var past = beyond.TrimSpacesStart().TrimEnd(CobolSpace.Separators);
        if (past.IsEmpty || past.StartsWith("*>", StringComparison.Ordinal)) return LineEvidence.None;
        string area = line.ProgramText;
        if (CobolSourceText.InlineCommentAt(area) < area.Length) return LineEvidence.None;

        int length = CharacterPositions.Count(past);
        bool setApart = CobolSpace.IsSeparator(area[^1]) || CobolSpace.IsSeparator(beyond[0]);
        bool tag = length <= MarginRCut.IdentificationAreaWidth && (setApart || length == MarginRCut.IdentificationAreaWidth)
            && past.IndexOfAny(CobolSpace.Separators) < 0 && past.IndexOfAny('"', '\'', '(') < 0 && past[^1] is not ('.' or ')');
        if (!tag) return LineEvidence.Cut;
        return past.IndexOfAnyInRange('0', '9') >= 0 ? LineEvidence.Tag : LineEvidence.None;
    }
}

/// <summary>What the lines of one text say about its reference format (<see cref="ReferenceFormatDetector"/>): how many
/// only fixed form can read, how many only free form can, and how many carry program text margin R would cut, with the
/// 1-based number of the first of each (0 when there is none).</summary>
/// <param name="FixedLines">Lines only fixed form can read.</param>
/// <param name="FirstFixedLine">The first of them.</param>
/// <param name="FreeLines">Lines only free form can read.</param>
/// <param name="FirstFreeLine">The first of them.</param>
/// <param name="CutLines">Lines both read, fixed form without the program text past margin R.</param>
/// <param name="FirstCutLine">The first of them.</param>
public readonly record struct ReferenceFormatEvidence(
    int FixedLines, int FirstFixedLine, int FreeLines, int FirstFreeLine, int CutLines, int FirstCutLine)
{
    /// <summary>Fixed form (true), free form (false), or null when the text reads alike in both. As many lines refused by
    /// each is fixed form, the standard's default (§2023:7.3.24.3 GR2).</summary>
    public bool? Verdict => FixedLines > 0 || FreeLines > 0 ? FreeLines <= FixedLines : CutLines > 0 ? false : null;

    /// <summary>The format a compilation group with this evidence starts in, and on what it rests, as the diagnostic of a
    /// refused source says it (COBOL9850).</summary>
    public string Account()
    {
        bool isFixed = Verdict ?? true;
        string basis = (FixedLines, FreeLines, CutLines) switch
        {
            (0, 0, 0) => "no line of it tells the two formats apart, so it took fixed form, the default",
            (0, 0, _) => $"both formats read every line, and {Lines(CutLines, FirstCutLine)} program text past column 72, "
                + "which fixed form would cut off",
            _ => $"{Count(FixedLines, FirstFixedLine, "fixed")}, {Count(FreeLines, FirstFreeLine, "free")}",
        };
        string other = isFixed ? "free" : "fixed";
        return $"--source-format auto read this source as {(isFixed ? "fixed" : "free")} form: {basis}. "
            + $"If it is written in {other} form, state it: --source-format {other}.";

        static string Count(int lines, int first, string form) => lines switch
        {
            0 => $"no line can be read only as {form} form",
            1 => $"1 line (line {first}) can be read only as {form} form",
            _ => $"{lines} lines (the first is line {first}) can be read only as {form} form",
        };
        static string Lines(int lines, int first)
            => lines == 1 ? $"1 line (line {first}) has" : $"{lines} lines (the first is line {first}) have";
    }

    /// <summary>What the diagnostic of a text that COMPILES under a detected fixed form says (COBOL9850): that the program
    /// text past margin R of <paramref name="lines"/> lines was ignored (§2023:6.3.1), the first of them
    /// <paramref name="firstLine"/> with <paramref name="firstText"/> past the margin, and the two options that settle it.</summary>
    public static string AccountOfDroppedText(int lines, int firstLine, string firstText)
    {
        string shown = CharacterPositions.Count(firstText) > MarginRCut.MaxDroppedShown
            ? firstText[..CharacterPositions.IndexAt(firstText, MarginRCut.MaxDroppedShown)] + "..."
            : firstText;
        string where = lines == 1
            ? $"1 line (line {firstLine}, '{shown}') has"
            : $"{lines} lines (the first is line {firstLine}, '{shown}') have";
        return $"--source-format auto read this text as fixed form, which ignores what lies past column 72: {where} "
            + "program text there that is not part of the program. If the text is written in fixed form, state it with "
            + "--source-format fixed, which draws no warning; --source-format free reads what lies there.";
    }

    /// <summary>The 0-based line of the first line that speaks against the format chosen, or 0 when none does.</summary>
    public int FirstDissentingLine
    {
        get
        {
            int line = Verdict ?? true ? (FreeLines > 0 ? FirstFreeLine : FirstCutLine) : FirstFixedLine;
            return Math.Max(line - 1, 0);
        }
    }
}
