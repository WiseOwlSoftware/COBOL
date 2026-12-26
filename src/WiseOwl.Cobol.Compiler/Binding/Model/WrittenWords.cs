// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The words an operand or a condition writes, every one of them, compared as COBOL words are (§2023:8.2, <see cref="CobolNames.Same(string?, string?)"/>):
/// the fact a rule asks that depends on whether the clause names something (a VARYING counter, §2023:13.18.64.3 SR2), kept on the model so
/// that no reader of the model needs the clause's parse tree.</summary>
/// <param name="words">The words in the order written; a repeated one counts once.</param>
public sealed class WrittenWords(IEnumerable<string> words)
{
    private readonly HashSet<string> _words = new(words, CobolNames.Comparer);

    /// <summary>Whether <paramref name="word"/> is written.</summary>
    public bool Contains(string word) => _words.Contains(word);
}
