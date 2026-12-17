// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ When a statement's NOT phrase runs (<see cref="ConditionalPhrase.Pair"/>): three facts, each a boolean expression: <paramref name="Success"/> (null when reaching the NOT phrase is the success), whether it <paramref name="ComplementsPhrase"/>, and the
/// <paramref name="Gate"/> of §2023:14.6.13.1.4 GR3.</summary>
internal readonly record struct NotPhraseNodes(EmitExpr? Success, bool ComplementsPhrase, EmitExpr? Gate)
{
    /// <summary>The NOT phrase's whole test, or null when it runs unconditionally.</summary>
    public EmitExpr? Test(EmitBuilder b) => (Success, Gate) switch
    {
        (null, null) => null,
        ({ } s, null) => s,
        (null, { } g) => g,
        ({ } s, { } g) => b.Logical(LogicalOp.AndAlso, s, g),
    };
}

/// <summary>
/// ⛔ THE ONE RENDERING OF A STATEMENT'S CONDITIONAL PHRASE AND ITS NOT PHRASE.
/// ON SIZE ERROR, ON OVERFLOW, INVALID KEY, AT END, ON EXCEPTION and their NOT twins all follow one rule: the conditional
/// phrase's imperative runs when the statement's condition holds, the NOT phrase's when the statement completes
/// successfully AND no handled nonfatal condition interrupted it (§2023:14.6.13.1.4 GR3). No verb emitter writes the
/// <c>if (on) { … } else …</c> shape itself: separate copies would compose the NOT test differently and one could lose its
/// gate. A verb says what its tests ARE (the phrase's condition, a
/// <see cref="NotPhraseNodes"/>) and this class renders them; <c>ConditionalPhraseDriftTests</c> refuses a NOT phrase's
/// body emitted anywhere else.
/// </summary>
internal static class ConditionalPhrase
{

    /// <summary>⛔ THE PAIR AS NODES (the one an arithmetic statement's ON SIZE ERROR uses): <paramref name="phrase"/> under
    /// <paramref name="phraseCond"/>, then <paramref name="notPhrase"/> under <paramref name="not"/>, an <c>else</c> when the NOT test is the bare complement of the phrase test
    /// and an <c>else if</c> otherwise. The imperative statements come from the statement sink, whatever family each still is (<see cref="StatementDoor"/>).</summary>
    public static ImmutableArray<EmitStmt> Pair(CodeWriter w, EmitBuilder b, IStatementSink statements, EmitExpr phraseCond,
        IReadOnlyList<BoundStatement>? phrase, IReadOnlyList<BoundStatement>? notPhrase, NotPhraseNodes not)
    {
        if (phrase is null) return notPhrase is null ? [] : Not(w, b, statements, notPhrase, not);
        var then = b.Block(Imperative(w, b, statements, phrase));
        if (notPhrase is null) return [b.If(phraseCond, then)];
        if (not is { ComplementsPhrase: true, Gate: null })
            return [b.If(phraseCond, then, b.Block(Imperative(w, b, statements, notPhrase)))];
        if (not.Test(b) is not { } test)
            throw new InvalidOperationException("a NOT phrase beside its conditional phrase needs a success test that is not the complement");
        return [b.If(phraseCond, then, b.Block(b.If(test, b.Block(Imperative(w, b, statements, notPhrase)))))];
    }

    /// <summary>A NOT phrase alone as nodes: its body under its test, or bare when the test is empty, so a statement nothing can interrupt has no branch.</summary>
    public static ImmutableArray<EmitStmt> Not(CodeWriter w, EmitBuilder b, IStatementSink statements, IReadOnlyList<BoundStatement> notPhrase, NotPhraseNodes not) =>
        not.Test(b) is not { } test
            ? Imperative(w, b, statements, notPhrase)
            : [b.If(test, b.Block(Imperative(w, b, statements, notPhrase)))];

    private static ImmutableArray<EmitStmt> Imperative(CodeWriter w, EmitBuilder b, IStatementSink statements, IReadOnlyList<BoundStatement> list) =>
        StatementDoor.Capture(w, b, () => statements.EmitStatementList(list));

    /// <summary>⛔ THE PAIR AS NODES, for a statement whose NOT phrase runs exactly when its conditional phrase does not (STRING and UNSTRING ON OVERFLOW,
    /// <see cref="NotPhraseNodes.ComplementsPhrase"/> with no gate): <c>if (flag) { phrase } else { notPhrase }</c>, or <c>if (!flag) { notPhrase }</c> with no conditional phrase, none
    /// when both are absent. The phrases' statements enter through <see cref="StatementDoor"/>, whatever their emitters still write. <paramref name="b"/> stands in a family scope.</summary>
    public static ImmutableArray<EmitStmt> ComplementaryPair(EmitBuilder b, CodeWriter w, IStatementSink statements, EmitExpr flag,
        IReadOnlyList<BoundStatement>? phrase, IReadOnlyList<BoundStatement>? notPhrase)
    {
        Block? Body(IReadOnlyList<BoundStatement>? list) => list is null ? null : b.Block(StatementDoor.Capture(w, b, () => statements.EmitStatementList(list)));
        if (phrase is null) return Body(notPhrase) is { } onlyNot ? [b.If(b.Unary(UnaryOp.Not, flag), onlyNot)] : [];
        return [b.If(flag, Body(phrase)!, Body(notPhrase))];
    }
}
