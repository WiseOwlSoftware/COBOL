// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>What a binary floating-point value is, which decides the decimal value it has where it is stored in a fixed-point or fixed-point numeric-edited
/// receiver (<see cref="CobolFloat.ToScaled"/>, docs/conformance/3/D-FLOAT-TO-FIXED.md). Arithmetic and comparison read the binary value and
/// do not ask.</summary>
[GeneratedCodeCallable]
public enum FloatKind
{
    /// <summary>The content of a FLOAT-LONG or FLOAT-EXTENDED item (COMP-2), or the value of a native expression evaluated in binary64. The
    /// implementor defines its conversion (§2023:14.6.8.2 GR2): the exact value where the receiver has a position for every fraction digit of it, which a
    /// whole number always finds, and else its shortest decimal, the decimal of fewest digits that reads back as the value.</summary>
    Long = 0,
    /// <summary>The content of a FLOAT-SHORT item (COMP-1), held widened, whose sign alone an operation has changed: the rule of <see cref="Long"/> with
    /// the shortest decimal of the binary32 value.</summary>
    Short = 1,
    /// <summary>The content of a FLOAT-BINARY-32 or FLOAT-BINARY-64 item, or the value of a native expression with such an operand: "the value is treated as
    /// if it had been converted to a fixed-point value" (§2023:14.6.8.2 GR1), the exact value.</summary>
    Standard = 2,
    /// <summary>An engine's approximation, the returned value of a function or of a power (§2023:15.4.1): the shortest decimal is the value.</summary>
    Approximation = 3,
}

/// <summary>The kind of a value an operation forms (<see cref="FloatKind"/>).</summary>
public static class FloatKinds
{
    /// <summary>The kind of the binary64 value an operation over operands of these kinds forms. A standard floating-point operand makes it
    /// <see cref="FloatKind.Standard"/>, and approximations alone make it one. An operand that is no binary floating-point value is stated as
    /// <see cref="FloatKind.Approximation"/> beside one that is.</summary>
    public static FloatKind OfOperation(FloatKind a, FloatKind b) =>
        a == FloatKind.Standard || b == FloatKind.Standard ? FloatKind.Standard
        : a == FloatKind.Approximation && b == FloatKind.Approximation ? FloatKind.Approximation
        : FloatKind.Long;
}
