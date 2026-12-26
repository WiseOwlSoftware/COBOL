// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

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
/// that never becomes true → <c>while(true)</c>). Escape is the programmer's responsibility — an inline loop by
/// EXIT PERFORM, an out-of-line loop by GOBACK/STOP RUN (NOTE 4).</summary>
public sealed record PerformForever : BoundPerformControl;

/// <summary>The COBOL KIND of a varying-phrase FROM/BY operand — the brace group §2023:14.9.28.2's varying-phrase
/// prints: <c>{identifier-3 | index-name-2 | literal-1}</c> for FROM, <c>{identifier-4 | literal-2}</c> for BY
/// (rendered from the printed page 683 / PDF 713).
/// <para>⛔ IT EXISTS SO NO LATER PASS RE-DERIVES THE KIND FROM A BOUND-NODE C# TYPE. The
/// §2023:14.9.28.4 GR3 EC-RANGE-PERFORM-VARYING guard must not ask <c>From is BoundNumRef</c> — one identifier SHAPE
/// where the rule says "an identifier" — or a FUNCTION-IDENTIFIER FROM operand would take the unchecked path and a
/// FATAL exception condition would never be set to exist. The kind is decided ONCE where the operand is bound, and
/// every consumer (the §2023:14.9.28.3 SR4/SR5/SR6 screens and the GR3 guard) asks the same question.</para></summary>
public enum VaryingOperandKind
{
    /// <summary>literal-1 / literal-2 (§2023:14.9.28.3 SR3 — numeric; a leading sign is part of the literal,
    /// §2023:8.3.3.3.2 SR2; the figurative ZERO is one, §2023:8.3.3.6.3 SR1).</summary>
    Literal,
    /// <summary>index-name-2 / index-name-4 — legal in the FROM slot only; §2023:14.9.28.4 GR12 takes its OCCURRENCE
    /// NUMBER as the initialization value, and §2023:14.9.28.4 GR3 is expressly NOT about it.</summary>
    IndexName,
    /// <summary>identifier-3 / identifier-4 — EVERY §2023:8.4.3.1.2 identifier format: a (qualified, subscripted,
    /// reference-modified) data reference, a function-identifier, and a user-function result.</summary>
    Identifier,
    /// <summary>A shape the brace group does not print (a compound arithmetic expression, a signed identifier) —
    /// COBOL2119, or already diagnosed upstream.</summary>
    Invalid,
}

/// <summary>One VARYING/AFTER level of a PERFORM Format 4 (ISO §2023:14.9.28): the induction variable (an index-name or
/// data item — SET-style target), its FROM initialization, BY augment (1 when the phrase is omitted, GR12), and
/// UNTIL condition. FROM/BY stay EXPRESSIONS — they are re-evaluated at every setting/augmenting operation and the
/// conditions at every test (GR12 item identification; changes inside the body have immediate effect).
/// <para><paramref name="FromKind"/> is the FROM operand's §2023:14.9.28.2 brace-group kind, decided by the binder so
/// the emitter's §2023:14.9.28.4 GR3 guard asks the rule's question instead of a node's C# type.</para></summary>
public sealed record VaryingLevel(BoundSetTarget Var, BoundExpr From, BoundExpr By, BoundCondition Until,
    VaryingOperandKind FromKind);

/// <summary><c>PERFORM … VARYING v FROM f BY b UNTIL c [AFTER …]…</c> (ISO §2023:14.9.28, the VARYING phrase of
/// Formats 1 and 2 — §2023:14.9.28.4 GR13): nested
/// induction loops, leftmost level outermost.
/// <para><paramref name="AugmentOuterFirst"/> is the EDITION's order of the two operations of a TEST BEFORE AFTER step
/// when the inner condition is true: <c>true</c> at 1985, whose §1985:VI.6.21.4 GR10d 1 augments the
/// outer variable and THEN sets the inner one to its from-value; <c>false</c> from 2002, whose §2023:14.9.28.4 GR13
/// e) 2 a–c resets the inner variable FIRST. Decided by the binder so the emitter asks the rule's question, not the edition.</para></summary>
public sealed record PerformVarying(IReadOnlyList<VaryingLevel> Levels, bool TestAfter,
    bool AugmentOuterFirst, bool CheckIndexRange = false) : BoundPerformControl;
