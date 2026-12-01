// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions.Diagnostics;

/// <summary>⛔ THE ONE WORDING of a word a <c>&gt;&gt;COBOL-WORDS</c> UNDEFINE or SUBSTITUTE withdrew
/// (<see cref="CobolWordsMap.RemovedBy"/>; kb/Work PB4573, PB6422). Every diagnostic that names a withdrawn word (the
/// syntax-error note of <c>CobolErrorListener</c>, the DECIMAL-POINT and CURRENCY SIGN binders) composes its cause here, so
/// the cause reads alike; the operation (<see cref="CobolWordsOp"/>) stays a data carrier and holds no message prose.
/// It lives beside <see cref="DiagnosticCatalog"/> and not in it: the catalog is the descriptor rows
/// (docs/rearchitecture/DESIGN-architecture-review.md §8.3 (2)), and this is the one sentence builder those rows' messages
/// embed.</summary>
public static class WithdrawnWordNote
{
    /// <summary>The directive as written, the word it withdrew as the source writes it (<paramref name="word"/>) and the
    /// rule. UNDEFINE: the word "shall no longer be reserved or restricted in any way" (§2023:7.3.10.4 GR3). SUBSTITUTE:
    /// literal-5 "shall be used in any syntax where" literal-4 "is documented as required or optional", and literal-4
    /// "shall no longer be a reserved word, a context-sensitive word, nor an intrinsic function name" (GR4).</summary>
    public static string Cause(CobolWordsOp op, string word) => op.Action == CobolWordsAction.Undefine
        ? $"{op.AsWritten} withdrew {word} (ISO §2023:7.3.10.4 GR3)"
        : $"{op.AsWritten} withdrew {word}, and {op.New} now stands for it (ISO §2023:7.3.10.4 GR4)";

    /// <summary>The cause (<see cref="Cause"/>) and what the withdrawal leaves of <paramref name="syntax"/>, a phrase of the
    /// standard's general formats that requires <paramref name="word"/>: under UNDEFINE it "shall not be available for use
    /// in this compilation group" (§2023:7.3.10.4 GR3); under SUBSTITUTE literal-5 "shall be used in any syntax where" the
    /// word "is documented as required" (GR4), so the phrase is written with literal-5 and is available.</summary>
    public static string OfSyntax(CobolWordsOp op, string syntax, string word) => op.Action == CobolWordsAction.Undefine
        ? $"{Cause(op, word)}; {syntax} requires the word {word}, so it is not available in this compilation group"
        : $"{Cause(op, word)}; {syntax} requires the word {word}, so it is written with {op.New} in this compilation group";
}
