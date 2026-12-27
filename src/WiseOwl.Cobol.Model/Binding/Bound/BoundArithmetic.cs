// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// The arithmetic verbs, each a small explicit node: the source operands are bound numeric expressions, the
// receivers are resolved Places paired with a rounding mode (the ROUNDED phrase, ISO §2023:14.7.4). The in-place forms
// (TO/FROM/BY/INTO) read+write each target; the GIVING forms only write. The backend renders the value at the
// target's scale and stores via FixedPointStore, rounding per the receiver's mode.

/// <summary>An arithmetic resultant identifier: the receiving <see cref="Place"/> and the rounding mode its ROUNDED
/// phrase selects (ISO §2023:14.7.4, no phrase → <see cref="CobolRounding.Truncation"/>; bare <c>ROUNDED</c> →
/// <see cref="CobolRounding.NearestAwayFromZero"/>; <c>ROUNDED MODE IS x</c> → the named mode). <paramref name="Rounded"/> says
/// whether the ROUNDED phrase is written, which the mode alone cannot say: <c>ROUNDED MODE IS TRUNCATION</c> (and a bare ROUNDED
/// under <c>DEFAULT ROUNDED MODE IS TRUNCATION</c>) has the mode of no phrase, and under ARITHMETIC IS STANDARD only a resultant
/// "for which the ROUNDED phrase has not been specified" takes the 31-digit rounding first (§2014:8.8.1.3.1.3.1 situation 3).</summary>
public sealed record Receiver(Place Place, CobolRounding Rounding, bool Rounded);

/// <summary>An ON SIZE ERROR phrase on an arithmetic statement (ISO §2023:14.7.5): the imperative run when a size error
/// occurs (<paramref name="OnError"/>) and/or the imperative run when none does (<paramref name="NotOnError"/>);
/// either may be absent. A null <c>SizeError</c> on an arithmetic node means the statement has no phrase (the checked
/// path is not emitted, its behavior is unchanged).</summary>
public sealed record SizeErrorPhrase(IReadOnlyList<BoundStatement>? OnError, IReadOnlyList<BoundStatement>? NotOnError);

/// <summary>An ARITHMETIC statement (ISO §2023:14.7.5's ADD / COMPUTE / DIVIDE / MULTIPLY / SUBTRACT, incl. CORRESPONDING),
/// the statements that own their size error condition: <c>SizeErrorScope.EmitArith</c> wraps their evaluation
/// and stores in the §2023:14.7.5 shape (the SIZE ERROR phrase, the EC-SIZE handling, the fatal default), so the generic
/// EC-SIZE statement guard skips them (otherwise a size error dispatched by the statement would be
/// dispatched again by the guard). A structural marker, not a name list: a new arithmetic statement declares it beside
/// its <see cref="SizeErrorPhrase"/> member and is excluded by construction. <c>EcSizeGuardDriftTests</c> holds
/// marker and phrase in step in both directions.</summary>
public interface IArithmeticStatement
{
    /// <summary>The statement's SIZE ERROR phrase, ON, NOT or both; null when it has none.</summary>
    SizeErrorPhrase? SizeError { get; }
}

/// <summary><c>ADD addends TO targets</c> - each target ← target + Σ addends.</summary>
public sealed record BoundAddTo(IReadOnlyList<BoundExpr> Addends, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>ADD addends GIVING targets</c> - each target ← Σ addends.</summary>
public sealed record BoundAddGiving(IReadOnlyList<BoundExpr> Addends, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>SUBTRACT minuends FROM targets</c> - each target ← target − Σ minuends.</summary>
public sealed record BoundSubtractFrom(IReadOnlyList<BoundExpr> Minuends, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>SUBTRACT minuends FROM from GIVING targets</c> - each target ← from − Σ minuends.</summary>
public sealed record BoundSubtractGiving(IReadOnlyList<BoundExpr> Minuends, BoundExpr From, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>MULTIPLY a BY targets</c> - each target ← target × a.</summary>
public sealed record BoundMultiplyBy(BoundExpr A, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>MULTIPLY a BY b GIVING targets</c> - each target ← a × b.</summary>
public sealed record BoundMultiplyGiving(BoundExpr A, BoundExpr B, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>DIVIDE divisor INTO targets</c> - each target ← target ÷ divisor.</summary>
public sealed record BoundDivideInto(BoundExpr Divisor, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>DIVIDE divisor INTO dividend GIVING targets</c> / <c>DIVIDE dividend BY divisor GIVING targets</c>:
/// each target ← dividend ÷ divisor. The operands are evaluated in the order written (§2023:14.6.4), which <paramref name="DivisorFirst"/>, the INTO form's, states.</summary>
public sealed record BoundDivideGiving(BoundExpr Dividend, BoundExpr Divisor, bool DivisorFirst, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;

/// <summary><c>DIVIDE … GIVING quotient REMAINDER remainder</c> (ISO §2023:14.9.12 Formats 4-5): one quotient receiver;
/// the remainder = dividend − (intermediate quotient × divisor), where the intermediate quotient is truncated at
/// the quotient receiver's scale even when the stored quotient is ROUNDED (GR7). <paramref name="DivisorFirst"/> is <see cref="BoundDivideGiving"/>'s.</summary>
public sealed record BoundDivideRemainder(
    BoundExpr Dividend, BoundExpr Divisor, bool DivisorFirst, Receiver Quotient, Place Remainder, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;

/// <summary><c>COMPUTE targets = rhs</c>.</summary>
public sealed record BoundCompute(BoundExpr Rhs, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;

/// <summary>The statement pre-operation that evaluates a subscript or reference-modifier bound written as an
/// arithmetic expression (or a floating-point item) and stores the ordinal position it denotes in
/// <paramref name="Temp"/>, an integer compiler temporary the reference reads back. The
/// integrality rule, §2023:8.4.2.3.4 GR1b for a subscript (<paramref name="RefMod"/> false), §2023:8.4.3.3.4 GR5)c) for a
/// leftmost-position or length, is asked of <paramref name="Value"/> on the carrier it evaluates on, before the
/// store, so no fixed fraction width can turn a non-integer into an integer.</summary>
public sealed record BoundPositionValue(BoundExpr Value, Place Temp, bool RefMod) : BoundStatement;

/// <summary><c>COMPUTE boolean-targets = boolean-expression</c> (ISO §2023:14.9.8 Format 2). Each receiver is an
/// elementary boolean item; the stored value has the length of the expression, "the number of boolean positions in the
/// largest boolean item referenced in the expression" (§2023:14.9.8.4 GR3), which is that of §2023:8.8.2 GR9 and GR10: a literal
/// counts. It is left-aligned / right-zero-filled / right-truncated (§2023:14.6.8.6). No ROUNDED, no SIZE ERROR (Format 2). The length
/// is not a member: an operand's length can be a run-time quantity (a reference-modified slice, a boolean function's temporary item).</summary>
public sealed record BoundComputeBoolean(BoundBoolExpr Rhs, IReadOnlyList<Place> Targets) : BoundStatement;
