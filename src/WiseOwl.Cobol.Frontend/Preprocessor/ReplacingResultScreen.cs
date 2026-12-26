// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The result rule of one replacing action (<see cref="ResultRule"/>), asked of the RESULTANT text. The rule is about the text the
/// action gives ("The text produced as a result of the complete processing of a COPY statement", §1985:XII.2.4 GR12), and which
/// text-words that text holds is known only where the replacement stands beside the text around it: <c>CO(4)PY</c> becomes COPY
/// when <c>(4)</c> is replaced by nothing, and <c>X(4)Y</c> becomes the word XREPLACEY when it is replaced by REPLACE. So a whole, a
/// partial-word and a joined result have one test.
/// <para>The action INTRODUCED an element unless every character of it was copied from the text the action was applied to, where it
/// was already bounded as the same element. A COPY statement the library text itself holds is another rule's
/// (§2023:7.2.3.4 GR10; the edition gate of <see cref="CopyProcessor"/> at COBOL-85).</para>
/// <para><see cref="ReplacingMatcher.ApplyReplacements"/> tells it each stretch it copies and each match it replaces, in text
/// order.</para>
/// </summary>
internal sealed class ReplacingResultScreen(MappedText initial, IReadOnlyList<TextWord> initialWords, ResultRule rule,
    EditionInfo edition, DiagnosticBag? diagnostics)
{
    /// <summary>A stretch of the resultant text copied from offset <see cref="From"/> of the initial text.</summary>
    private readonly record struct Copied(int Start, int From, int Length);

    /// <summary>What the match at offset <see cref="At"/> of the initial text wrote: it ends at offset <see cref="End"/> of the
    /// resultant text, where the text before it ends too when the match was replaced by nothing.</summary>
    private readonly record struct Written(int End, int Operand, int At);

    private readonly List<Copied> _copied = [];
    private readonly List<Written> _written = [];

    /// <summary><paramref name="length"/> characters from offset <paramref name="from"/> of the initial text stand at
    /// <paramref name="start"/> of the resultant text.</summary>
    public void Copy(int start, int from, int length)
    {
        if (length > 0) _copied.Add(new Copied(start, from, length));
    }

    /// <summary>Operand pair <paramref name="operand"/> matched at offset <paramref name="at"/> of the initial text and wrote
    /// the resultant text that ends at <paramref name="end"/>.</summary>
    public void Write(int end, int operand, int at) => _written.Add(new Written(end, operand, at));

    /// <summary>
    /// Report what the action introduced into <paramref name="result"/> against its rule (COBOL2574, once per operand pair) and
    /// return the text without the COPY and REPLACE statements it introduced: COPY statements were processed before
    /// the action and a REPLACE statement's own text is not processed again, so no later step may read one, and the parser would
    /// refuse it a second time. A statement runs to its separator period (§2023:7.2.3.2, §2023:7.2.4.2), which goes with it. A
    /// comment and a SOURCE FORMAT directive are reported and kept: the text around them still reads as written.
    /// </summary>
    /// <remarks>
    /// ⛔ The comment and SOURCE FORMAT arms are the 2002 rule's. COBOL-85 names only the COPY (and, for REPLACE, the
    /// REPLACE) statement and has neither an in-line comment nor a compiler directive, so there a "*&gt;" or "&gt;&gt;SOURCE" in the
    /// resultant text is ordinary text. A blank line is not asked for: "If the line is a comment line or a blank line, that
    /// line is logically discarded" before text manipulation (§2023:6.5 GR2), so an empty line of a written pseudo-text-2 is
    /// the line-count-preserving trace of a discarded one.
    /// </remarks>
    public MappedText Judge(MappedText result)
    {
        if (_written.Count == 0) return result;
        string text = result.Text;
        bool laterArms = edition.HasCompilerDirectives;
        HashSet<int>? reported = null;
        OriginWriter? kept = null;
        int keptUpTo = 0;
        int indicatorAt = -1;   // where the word `>>` just before this one begins, or -1
        int pos = 0;
        while (TextWordScanner.TryNext(text, ref pos, out var word, laterArms))
        {
            int elementStart = word.Start;
            bool comment = false;
            string? statement = word.IsWord("COPY") ? "a COPY statement"
                : rule.ForbidsReplaceStatement && word.IsWord("REPLACE") ? "a REPLACE statement" : null;
            string? what = statement;
            if (laterArms && statement is null)
            {
                comment = word.HoldsCommentIndicator;
                if (comment) what = "a comment";
                else if (IsSourceDirective(word, afterIndicator: indicatorAt >= 0))
                {
                    what = "a SOURCE FORMAT directive";
                    if (indicatorAt >= 0) elementStart = indicatorAt;
                }
                indicatorAt = word.Span.SequenceEqual(CompilerDirectiveLine.Indicator) ? word.Start : -1;
            }
            if (what is null || WasThere(elementStart, word.End)) continue;

            Report(elementStart, what, ref reported);
            if (statement is not null)
            {
                pos = StatementEnd(text, word.End);
                (kept ??= new OriginWriter()).AppendSlice(result, keptUpTo, word.Start - keptUpTo);
                keptUpTo = pos;
            }
            else if (comment)
                while (pos < text.Length && text[pos] != '\n') pos++;   // the comment runs to the end of its line
        }
        if (kept is null) return result;
        kept.AppendSlice(result, keptUpTo, text.Length - keptUpTo);
        return kept.Finish();
    }

    /// <summary>Whether <paramref name="word"/> makes a SOURCE FORMAT directive: a directive line of it, its indicator and word
    /// written as one text-word, or its word after the indicator.</summary>
    private static bool IsSourceDirective(in TextWord word, bool afterIndicator)
    {
        var span = word.Span;
        return afterIndicator && CobolKeywords.StartsWith(span, "SOURCE")
            || span.StartsWith(CompilerDirectiveLine.Indicator)
                && CobolKeywords.StartsWith(span[CompilerDirectiveLine.Indicator.Length..].TrimStart(CobolSpace.Separators), "SOURCE");
    }

    /// <summary>Was the element at <c>[start, end)</c> of the resultant text in the initial text: copied in one stretch, from a
    /// place where a text-word began and one ended? A replacement that only takes away what bounded it introduces it
    /// (<c>COPY.(4) X</c>, where <c>COPY.</c> was the text-word).</summary>
    private bool WasThere(int start, int end)
    {
        foreach (var stretch in _copied)
        {
            if (start < stretch.Start || end > stretch.Start + stretch.Length) continue;
            int from = start - stretch.Start + stretch.From, to = end - stretch.Start + stretch.From;
            return initialWords.Any(w => w.Start == from) && initialWords.Any(w => w.End == to);
        }
        return false;
    }

    /// <summary>The end of the COPY or REPLACE statement whose keyword ends at <paramref name="keywordEnd"/>: just past its
    /// separator period, a period inside pseudo-text being its operand's; the end of the keyword when the text holds no such
    /// period.</summary>
    private int StatementEnd(string text, int keywordEnd)
    {
        bool inPseudoText = false;
        for (int pos = keywordEnd; TextWordScanner.TryNext(text, ref pos, out var word, edition.HasCompilerDirectives);)
        {
            if (word.Kind == TextWordKind.PseudoTextDelimiter) inPseudoText = !inPseudoText;
            else if (!inPseudoText && word.IsSeparatorPeriod) return word.End;
        }
        return keywordEnd;
    }

    /// <summary>Report at the match that made the element: the first whose text reaches it.</summary>
    private void Report(int elementStart, string what, ref HashSet<int>? reported)
    {
        if (diagnostics is null) return;
        var by = _written.First(w => w.End >= elementStart);
        if (!(reported ??= []).Add(by.Operand)) return;
        var (clause, quoted) = rule.In(edition);
        diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.ReplacingResultForbidden.Code,
            $"the replacing action of a {rule.Statement} statement produces {what} — {clause}: \"{quoted}\"",
            initial.LocateAt(by.At), default);
    }
}
