// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ When a statement's NOT phrase runs (<see cref="ConditionalPhrase.Pair"/>): three facts, each a boolean expression: <paramref name="Success"/> (null when reaching the NOT phrase is the success), whether it <paramref name="ComplementsPhrase"/>, and the
/// verb's own <paramref name="Gate"/>, a CALL's propagated condition (§2023:14.9.4.4 GR3 i)); the gate of §2023:14.6.13.1.4 3) is added by <see cref="ConditionalPhrase"/>.</summary>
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
    /// and an <c>else if</c> otherwise. The imperative statements are the ones the statement sink lowers.</summary>
    public static ImmutableArray<EmitStmt> Pair(EmitBuilder b, IStatementSink statements, EmitExpr phraseCond,
        IReadOnlyList<BoundStatement>? phrase, IReadOnlyList<BoundStatement>? notPhrase, NotPhraseNodes not)
    {
        if (phrase is null) return notPhrase is null ? [] : Not(b, statements, notPhrase, not);
        var then = b.Block(Imperative(statements, phrase));
        if (notPhrase is null) return [b.If(phraseCond, then)];
        not = Gated(b, statements, not);
        if (not is { ComplementsPhrase: true, Gate: null })
            return [b.If(phraseCond, then, b.Block(Imperative(statements, notPhrase)))];
        if (not.Test(b) is not { } test)
            throw new InvalidOperationException("a NOT phrase beside its conditional phrase needs a success test that is not the complement");
        return [b.If(phraseCond, then, b.Block(b.If(test, b.Block(Imperative(statements, notPhrase)))))];
    }

    /// <summary>A NOT phrase alone as nodes: its body under its test, or bare when the test is empty, so a statement nothing can interrupt has no branch.</summary>
    public static ImmutableArray<EmitStmt> Not(EmitBuilder b, IStatementSink statements, IReadOnlyList<BoundStatement> notPhrase, NotPhraseNodes not) =>
        Gated(b, statements, not).Test(b) is not { } test
            ? Imperative(statements, notPhrase)
            : [b.If(test, b.Block(Imperative(statements, notPhrase)))];

    /// <summary>⛔ §2023:14.6.13.1.4 3) FOR EVERY STATEMENT: <paramref name="not"/> behind the test that no nonfatal condition of the statement, of an operand it evaluated or of
    /// its own operation, has been handled by a procedure (<see cref="IStatementSink.NothingHandled"/>). Added here, where every NOT phrase is rendered, so no verb can omit it.</summary>
    private static NotPhraseNodes Gated(EmitBuilder b, IStatementSink statements, NotPhraseNodes not) =>
        statements.NothingHandled() is not { } nothingHandled ? not
        : not with { Gate = not.Gate is { } gate ? b.Logical(LogicalOp.AndAlso, gate, nothingHandled) : nothingHandled };

    private static ImmutableArray<EmitStmt> Imperative(IStatementSink statements, IReadOnlyList<BoundStatement> list) => statements.EmitStatementList(list).Statements;

    /// <summary>⛔ THE PAIR AS NODES, for a statement whose NOT phrase runs exactly when its conditional phrase does not (STRING and UNSTRING ON OVERFLOW,
    /// <see cref="NotPhraseNodes.ComplementsPhrase"/>): <see cref="Pair"/> with the complement of <paramref name="flag"/> as the NOT phrase's test. <paramref name="b"/> stands in
    /// a family scope.</summary>
    public static ImmutableArray<EmitStmt> ComplementaryPair(EmitBuilder b, IStatementSink statements, Func<EmitExpr> flag,
        IReadOnlyList<BoundStatement>? phrase, IReadOnlyList<BoundStatement>? notPhrase) =>
        Pair(b, statements, flag(), phrase, notPhrase, new NotPhraseNodes(b.Unary(UnaryOp.Not, flag()), ComplementsPhrase: true, Gate: null));
}
