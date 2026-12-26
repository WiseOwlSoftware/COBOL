// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>⛔ A NUMERIC VALUE COMPUTED ONCE AND HELD WHOLE, for a statement that reads it later than the point it is evaluated at: an EVALUATE
/// selection subject "assigned a numeric value according to the rules for evaluating an arithmetic expression" at the beginning of the statement
/// (ISO §2023:14.9.13.4 GR3c), an argument a later argument's activation would overtake (§2023:8.4.3.2.4 GR2), a function-identifier read after
/// one. <see cref="BoundHoldValue"/> evaluates <paramref name="Source"/> into a local of the statement; this node, in the operand's stead, reads it.
/// <para>⛔ THE LOCAL HAS THE TYPE OF THE CARRIER THE VALUE WAS COMPUTED ON, NOT A PICTURE. The value of an expression or of a numeric function has no
/// data description: how many digits it has, and where its point falls, is known when it is computed (a quotient, a power, NUMVAL's parse, a
/// binary64, an SDIDI, an exact product of any size). A data item described at compile time is narrower than some value it would be given, so there is
/// none.</para>
/// <para>A question about the operand as written (its §2023:15.2 type, whether it is an integer for every valuation, the arithmetic that evaluated it)
/// is <see cref="Source"/>'s; only the value is the local's.</para></summary>
/// <param name="Source">The expression or function call evaluated.</param>
/// <param name="Ordinal">The unit's serial of this held value, which its step and every read of it name.</param>
/// <param name="AsText">True when the statement shows the value or measures it (DISPLAY, FUNCTION LENGTH): a quotient in it then has the digits the
/// same expression has where it is shown without being held.</param>
public sealed record BoundHeldValue(BoundExpr Source, int Ordinal, bool AsText) : BoundExpr
{
    /// <summary>⛔ THE WORKING SCALE A NATIVE QUOTIENT IN <see cref="Source"/> IS EVALUATED FOR. A quotient that does not terminate is cut at guard digits
    /// past its receiver's scale (docs/CONFORMANCE.md DOC-A.1-123), and a held value is computed before the scale of what reads it is known: it takes the largest
    /// scale a fixed-point receiver or comparand has, so no reader finds fewer digits than it would have asked for itself. A condition evaluates the
    /// quotients beside it for the same scale (<c>ConditionRenderer.HeldScaleOf</c>), so <c>EVALUATE A / B WHEN A / B</c> compares one value with itself.</summary>
    public int WorkingScale => AsText ? 0 : PicInfo.ScaledCarrierDigits;

    /// <summary>A floating-point receiver takes the value (one of several receivers of a MOVE): the arguments of the function held keep significance
    /// (<see cref="NumericLanes.ArgumentKeepsSignificance"/>), as they do where that receiver is the only one.</summary>
    public bool KeepsSignificance { get; init; }
}

/// <summary>The step that evaluates a held value (<see cref="BoundHeldValue"/>) into a local of the statement. The binder registers it as a pre-op of the
/// statement at the place the operand's evaluation owns (<c>SendingValueTemp.Hold</c>). <paramref name="Part"/> is what of the evaluation the step makes.</summary>
public sealed record BoundHoldValue(BoundHeldValue Held, HoldPart Part = HoldPart.Whole) : BoundStatement;

/// <summary>The part of an evaluation a <see cref="BoundHoldValue"/> makes. Values evaluated together have the operands of all evaluated, from left to right, before the
/// operators of any (docs/conformance/3/D-OPERAND-ORDER.md), so each has two steps.</summary>
public enum HoldPart
{
    /// <summary>The operands and then the operators.</summary>
    Whole,

    /// <summary>The operands, each into a local of the statement.</summary>
    Operands,

    /// <summary>The operators, over the locals of the <see cref="Operands"/> step.</summary>
    Operators,
}

/// <summary>⛔ THE COPY OF AN ITEM'S CONTENT, WITHOUT A READ OF ITS VALUE: <paramref name="Held"/>, a compiler temporary of <paramref name="Source"/>'s own
/// description, takes the characters or the native value <paramref name="Source"/> holds, whatever they are. A MOVE is not that copy: between two numeric items it
/// reads the value, which normalizes content that is no number and is the reference ISO §2023:14.6.13.2 GR1 and GR2 set EC-DATA-INCOMPATIBLE for, and between two
/// numeric-edited items it de-edits (§2023:14.9.25.4 GR5). Whatever reads the held item then refers to its content under that read's own rule: a class condition
/// tests it (§2023:14.6.13.2 GR2's exception), a comparison refers to its value.</summary>
public sealed record BoundHoldContent(Place Source, Place Held) : BoundStatement;
