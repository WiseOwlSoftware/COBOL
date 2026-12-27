// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>One per-position predicate: its <see cref="Kind"/>, the clause it was read from, the width
/// operand for the width kinds, and <see cref="Since"/>, the first edition whose rule states it.</summary>
/// <param name="Kind">Which test the operand undergoes.</param>
/// <param name="Clause">The §15.x.3 rule the test is read from, which a violation cites.</param>
/// <param name="N">The number of character positions a width kind asks for; 0 and unread for every other kind.</param>
/// <param name="Since">the edition the predicate's wording starts in. A function's argument rule can say
/// less in an earlier edition than the clause it was read from: §1989:A.2.31.3 AR1 asks of ORD's argument "class alphabetic or
/// alphanumeric", and the 1985 alphanumeric class holds the numeric edited and alphanumeric edited categories (§1985:IV.4.3.3),
/// where the 2002 text and §2023:15.70.3 AR1 say "category". The screen asks a predicate only at an edition at or after
/// <see cref="Since"/> (<c>IntrinsicCallTail.CheckArgumentClasses</c>), and <c>IntrinsicArgumentClassDriftTests</c> holds each
/// CharacterCategory row's edition to the 1989 module's own wording, so a row cannot carry the later wording backwards.
/// 85 for a predicate every edition that has the function states.</param>
public readonly record struct ArgPredicate(ArgPredicateKind Kind, string Clause, int N = 0, int Since = 85)
{
    public static ArgPredicate MinWidth(int n, string clause) => new(ArgPredicateKind.MinWidth, clause, n);
    public static ArgPredicate ExactWidth(int n, string clause) => new(ArgPredicateKind.ExactWidth, clause, n);
    public static ArgPredicate DataItemOrLiteralOnly(string clause) => new(ArgPredicateKind.DataItemOrLiteralOnly, clause);
    public static ArgPredicate IntegerDataItemOrLiteralOnly(string clause) => new(ArgPredicateKind.IntegerDataItemOrLiteralOnly, clause);
    public static ArgPredicate DataItemOnly(string clause) => new(ArgPredicateKind.DataItemOnly, clause);
    public static ArgPredicate NotStrongGroup(string clause) => new(ArgPredicateKind.NotStrongGroup, clause);
    public static ArgPredicate CharacterCategory(string clause, int since = 85) =>
        new(ArgPredicateKind.CharacterCategory, clause, Since: since);

    /// <summary>Does the rule of <paramref name="editionYear"/> (85, 2002, 2014, 2023) state this predicate?</summary>
    public bool AppliesAt(int editionYear) => new EditionWindow(Since).IsInForceAt(editionYear);

    /// <summary>A message's words where they follow whether the edition states this predicate: <paramref name="stated"/> from
    /// <see cref="Since"/> on, <paramref name="otherwise"/> before it.</summary>
    public string Words(EditionInfo edition, string stated, string otherwise) => edition.Cite(
        AppliesAt(85) ? stated : otherwise, stated, AppliesAt(2002) ? stated : otherwise, AppliesAt(2014) ? stated : otherwise);
}
