// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ⛔ THE ELEMENTS A REPLACING ACTION WOULD ALTER, JUDGED AS THEY ARE WRITTEN. Alphanumeric, boolean and national literals and
/// constant entries specifying a FROM phrase "shall be syntactically correct in the initial source text and library text"
/// (§2002:7.1; §2014:7.2; §2023:7.2.1), so COPY REPLACING and REPLACE cannot make one correct: <c>01 D CONSTANT FROM :V:.</c> is
/// refused though the phrase would write a compilation-variable-name for <c>:V:</c>.
/// <see cref="ReplacingMatcher.ApplyReplacements"/> asks this of each match before it writes the replacement; an incorrect
/// element no match touches is still there for the parse, which reports it. The false path's elements are
/// <see cref="FalsePathSyntax"/>'s. COBOL-85 has neither the rule nor the constant entry.
/// </summary>
internal sealed class ReplacedElementSyntax(MappedText text, IReadOnlyList<TextWord> words, string statement, EditionInfo edition,
    DiagnosticBag diagnostics)
{
    /// <summary>The incorrect constant entries of the text, in text order, less those the matches have passed; built at the
    /// first match.</summary>
    private Queue<IncorrectEntry>? _entries;

    private readonly record struct IncorrectEntry(int First, int End, string Complaint, int At);

    /// <summary>Judge the elements that hold a word of <c>words[first..end]</c>, which a replacing action matched. The matches of
    /// one text are judged in text order.</summary>
    public void Judge(int first, int end)
    {
        for (int i = first; i < end; i++)
        {
            if (words[i].Kind != TextWordKind.Literal) continue;
            int at = words[i].Start;
            Parsing.LiteralScreen.ReportIncorrect(words[i].Value, edition,
                (code, severity, message, flag) => diagnostics.Report(code, severity, message + " — " + Rule, text.LocateAt(at), default, flag));
        }
        _entries ??= IncorrectEntries();
        while (_entries.TryPeek(out var entry) && entry.First < end)
        {
            _entries.Dequeue();
            if (entry.End <= first) continue;
            diagnostics.ReportError(DiagnosticDescriptors.COBOL0001.Code,
                $"the constant entry is not syntactically correct as it is written: {entry.Complaint} "
                + $"({ConstantEntryFromPhrase.FormatCitation(edition)}) — " + Rule, text.LocateAt(words[entry.At].Start), default);
        }
    }

    private string Rule => FalsePathSyntax.InitialTextRule(edition) + $", before the replacing action of a {statement} statement";

    private Queue<IncorrectEntry> IncorrectEntries()
    {
        var entries = new Queue<IncorrectEntry>();
        for (int i = 0; i < words.Count; i++)
        {
            if (ConstantEntryFromPhrase.At(words, i) is not { } entry
                || ConstantEntryFromPhrase.Incorrect(words, entry, textMayGoOn: true) is not { } incorrect) continue;
            int end = Math.Min(entry.Operand, words.Count);
            while (end < words.Count && !words[end].IsSeparatorPeriod) end++;
            entries.Enqueue(new IncorrectEntry(entry.First, end, incorrect.Complaint, incorrect.At));
        }
        return entries;
    }
}
