// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>How a PERFORM repeats its body.</summary>
[BoundNode]
public closed record BoundPerformControl;
/// <summary>Run the body once.</summary>
public sealed record PerformOnce : BoundPerformControl;
/// <summary>Run the body <paramref name="Count"/> times.</summary>
public sealed record PerformTimes(BoundOperand Count) : BoundPerformControl;
/// <summary>Run the body until <paramref name="Until"/> (TEST BEFORE → while; <paramref name="TestAfter"/> → do/while).</summary>
public sealed record PerformUntil(BoundCondition Until, bool TestAfter) : BoundPerformControl;
/// <summary>PERFORM … UNTIL EXIT (ISO §2023:14.9.28.4 GR11, COBOL-2023): an unconditional infinite loop (a condition
/// that never becomes true → <c>while(true)</c>). Escape is the programmer's responsibility: an inline loop by
/// EXIT PERFORM, an out-of-line loop by GOBACK/STOP RUN (NOTE 4).</summary>
public sealed record PerformForever : BoundPerformControl;

/// <summary>The COBOL KIND of a varying-phrase FROM/BY operand, the brace group §2023:14.9.28.2's varying-phrase
/// prints: <c>{identifier-3 | index-name-2 | literal-1}</c> for FROM, <c>{identifier-4 | literal-2}</c> for BY.
/// <para>It exists so no later pass re-derives the KIND from a bound-node C# TYPE. The
/// §2023:14.9.28.4 GR3 EC-RANGE-PERFORM-VARYING guard must not ask <c>From is BoundNumRef</c> (one identifier shape
/// where the rule says "an identifier") or a function-identifier FROM operand would take the unchecked path and the
/// fatal exception condition would never be set to exist. The kind is decided once where the operand is bound, and
/// every consumer (the §2023:14.9.28.3 SR4/SR5/SR6 screens and the GR3 guard) asks the same question.</para></summary>
public enum VaryingOperandKind
{
    /// <summary>literal-1 / literal-2 (§2023:14.9.28.3 SR3, numeric; a leading sign is part of the literal,
    /// §2023:8.3.3.3.2 SR2; the figurative ZERO is one, §2023:8.3.3.6.3 SR1).</summary>
    Literal,
    /// <summary>index-name-2 / index-name-4: legal in the FROM slot only; §2023:14.9.28.4 GR12 takes its occurrence
    /// number as the initialization value, and §2023:14.9.28.4 GR3 is expressly NOT about it.</summary>
    IndexName,
    /// <summary>identifier-3 / identifier-4: every §2023:8.4.3.1.2 identifier format: a (qualified, subscripted,
    /// reference-modified) data reference, a function-identifier, and a user-function result.</summary>
    Identifier,
    /// <summary>A shape the brace group does not print (a compound arithmetic expression, a signed identifier):
    /// COBOL2119, or already diagnosed upstream.</summary>
    Invalid,
}

/// <summary>One VARYING/AFTER level of a PERFORM Format 4 (ISO §2023:14.9.28): the induction variable (an index-name or
/// data item, SET-style target), its FROM initialization, BY augment (1 when the phrase is omitted, GR12), and
/// UNTIL condition. FROM/BY stay expressions: they are re-evaluated at every setting/augmenting operation and the
/// conditions at every test (GR12 item identification; changes inside the body have immediate effect).
/// <para><paramref name="FromKind"/> is the FROM operand's §2023:14.9.28.2 brace-group kind, decided by the binder so
/// the emitter's §2023:14.9.28.4 GR3 guard asks the rule's question instead of a node's C# type.</para></summary>
public sealed record VaryingLevel(BoundSetTarget Var, BoundExpr From, BoundExpr By, BoundCondition Until,
    VaryingOperandKind FromKind)
{
    /// <summary>The MOVE that sets the numeric induction variable <paramref name="variable"/> to the FROM operand. §2023:14.9.28.4 GR12 makes the initialization value of an identifier "the
    /// content of the data item referenced by that identifier" and GR13 a sets the variable to it (§1985:VI.6.21.4 GR10d: "is set to literal-1 or the current value of the data item"): one item
    /// takes the content of another and nothing is computed, so it is the elementary MOVE (§2023:14.9.25.4 GR6) at every edition and in every arithmetic mode, the sender's sign over a value that
    /// truncates to zero included. The storage analysis and the lowering both ask it here. The activations of the operand are the setting operation's own statements and precede the MOVE.</summary>
    public BoundMove InitialMove(Place variable) => new(InitialValue(From is BoundPerEvaluationExpr window ? window.Inner : From), [variable]);

    /// <summary>The FROM operand as a sending operand. A literal keeps the sign it is written with (§2023:8.3.3.3.2 SR2), <c>-0</c> and a value that truncates to zero included.</summary>
    private BoundOperand InitialValue(BoundExpr from) => from switch
    {
        BoundNumRef item => item.AsOperand(),
        BoundNumLiteral literal => literal.AsOperand(),
        BoundNegate { Operand: BoundNumLiteral literal } => literal.AsOperand() with { Text = "-" + literal.Text },
        _ => new BoundComputedOperand(from) { FunctionValue = FromKind is VaryingOperandKind.Identifier },
    };
}

/// <summary><c>PERFORM … VARYING v FROM f BY b UNTIL c [AFTER …]…</c> (ISO §2023:14.9.28, the VARYING phrase of
/// Formats 1 and 2, §2023:14.9.28.4 GR13): nested
/// induction loops, leftmost level outermost.
/// <para><paramref name="AugmentOuterFirst"/> is the edition's order of the two operations of a TEST BEFORE AFTER step
/// when the inner condition is true: <c>true</c> at 1985, whose §1985:VI.6.21.4 GR10d 1 augments the
/// outer variable and then sets the inner one to its from-value; <c>false</c> from 2002, whose §2023:14.9.28.4 GR13
/// e) 2 a-c resets the inner variable FIRST. Decided by the binder so the emitter asks the rule's question, not the edition.</para></summary>
public sealed record PerformVarying(IReadOnlyList<VaryingLevel> Levels, bool TestAfter,
    bool AugmentOuterFirst, bool CheckIndexRange = false) : BoundPerformControl;
