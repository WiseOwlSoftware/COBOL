// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The words that the COPY REPLACING phrases and REPLACE statements of a compilation group can make of a word of the text
/// (§2023:7.2.3.4 GR9, §2023:7.2.4.4 GR8), whatever part of the text each is in effect for: what a reader of a line that no replacing
/// action has seen yet may expect of it (<c>EndPerformLocator</c>). It is a bound and no answer: only the replacing actions
/// themselves (<see cref="ReplacingMatcher"/>) say what the word becomes.
/// </summary>
internal sealed class ReplacedWords(IReadOnlyList<Replacement> replacements, EditionInfo edition)
{
    /// <summary>Whether some of the text a replacing action writes for the match that begins at <paramref name="word"/>, or that a further
    /// one makes of that, is <paramref name="wanted"/>.</summary>
    public bool MayBecome(string word, Func<string, bool> wanted)
    {
        if (replacements.Count == 0) return false;
        // The text passes each statement's replacing action once, so no more rounds than there are operands add a word.
        var reached = new HashSet<string>(CobolKeywords.Comparer) { word };
        var last = new List<string> { word };
        for (int round = 0; round < replacements.Count && last.Count > 0; round++)
        {
            var next = new List<string>();
            foreach (string from in last)
                foreach (string to in replacements.SelectMany(r => MadeOf(from, r)))
                {
                    if (wanted(to)) return true;
                    if (reached.Add(to)) next.Add(to);
                }
            last = next;
        }
        return false;
    }

    /// <summary>The words <paramref name="replacement"/> writes for the match that begins at <paramref name="word"/>.</summary>
    private IEnumerable<string> MadeOf(string word, Replacement replacement)
    {
        if (replacement.From is not [var from, ..]) return [];
        string to = replacement.To.Text;
        return replacement.Kind switch
        {
            ReplaceKind.Leading when CobolNames.StartsWith(word, from.Span) => [to + word[from.Span.Length..]],
            ReplaceKind.Trailing when CobolNames.EndsWith(word, from.Span) => [word[..^from.Span.Length] + to],
            ReplaceKind.Whole when TextWordScanner.MatchWords(word, edition.HasCompilerDirectives) is [var written] && written.MatchesForReplacing(from)
                => TextWordScanner.MatchWords(to, edition.HasCompilerDirectives).Select(w => w.Value),
            _ => [],
        };
    }
}
