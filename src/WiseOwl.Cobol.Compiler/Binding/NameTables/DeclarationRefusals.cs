// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>A rule the one declaration funnel of a user-defined word (<see cref="UserWordDeclarations.DeclareUserWord(string, UserWordKind)"/>) refuses a word
/// by, and reports once per word in this binder's elements: a TYPE expansion re-registers a clone of its template's words.</summary>
internal enum DeclarationRefusal
{
    /// <summary>§2023:8.3.2.2: the word contains no basic letter or extended letter.</summary>
    Letterless,

    /// <summary>§2023:8.3.2.1 SR5 with §2023:12.3.8.3 SR12 / SR13: an intrinsic-function-name a REPOSITORY function-specifier
    /// identifies.</summary>
    RepositoryIntrinsic,
}

/// <summary>The declaration funnel's report-once sets (<see cref="UserWordDeclarations.DeclareUserWord(string, UserWordKind)"/>): one per
/// <see cref="DeclarationRefusal"/>, each holding the words already refused under it in one element's table, so a word refused
/// twice (a TYPE expansion re-registers a clone of its template's words) is reported once. The element's table holds one
/// (<see cref="SymbolTable.Refusals"/>).</summary>
internal sealed class DeclarationRefusals
{
    private readonly HashSet<CobolName> _letterlessRefused = [];
    private readonly HashSet<CobolName> _repositoryIntrinsicRefused = [];

    /// <summary>True the first time <paramref name="word"/> is refused under <paramref name="refusal"/> in this table, so the funnel
    /// reports it; false for a repeat of the same name.</summary>
    internal bool FirstRefusal(DeclarationRefusal refusal, string word) => (refusal switch
    {
        DeclarationRefusal.Letterless => _letterlessRefused,
        DeclarationRefusal.RepositoryIntrinsic => _repositoryIntrinsicRefused,
        _ => throw new ArgumentOutOfRangeException(nameof(refusal), refusal, "not a declaration refusal of the funnel"),
    }).Add(NameKeys.Key(word));
}
