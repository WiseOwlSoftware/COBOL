// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>What one operand of the vendors' ACCEPT or DISPLAY at a screen position writes beside its value: the position, as one number (<paramref name="Cell"/>, whose column is its
/// last digits: <paramref name="CellColumns"/> is 100 or 1000) or as a line and a column, the attributes and the colors. An operand the statement does not write is null.</summary>
public sealed record ScreenPlacing(BoundOperand? Cell, int CellColumns, BoundOperand? Line, BoundOperand? Column, ScreenAttributes Attributes, ScreenBehavior Behavior,
    BoundOperand? Foreground, BoundOperand? Background);

/// <summary>One operand of a DISPLAY at a screen position. <paramref name="Operand"/> is null for ERASE alone.</summary>
public sealed record PositionedOperand(BoundOperand? Operand, ScreenPlacing Placing);

/// <summary>The vendors' DISPLAY at a screen position (docs/conformance §3.2): literals and data items on the terminal's screen, each with its place and attributes.</summary>
public sealed record BoundPositionedDisplay(IReadOnlyList<PositionedOperand> Operands, IReadOnlyList<BoundStatement>? OnException, IReadOnlyList<BoundStatement>? NotOnException)
    : BoundStatement, IProfiledStatement
{
    /// <inheritdoc/>
    public EcCheckingProfile CheckingProfile { get; init; } = EcCheckingProfile.None;

    /// <inheritdoc/>
    public BoundStatement WithCheckingProfile(EcCheckingProfile profile) => this with { CheckingProfile = profile };
}

/// <summary>The vendors' ACCEPT at a screen position (docs/conformance §3.2): one field of the terminal's screen, described as <paramref name="Target"/> is. <paramref name="Load"/> gives
/// the characters the field starts with under UPDATE, and is null without it; <paramref name="Store"/> transfers the characters the operator leaves, by the rules of an
/// ACCEPT of a screen item (§2023:14.9.1.4 GR22).</summary>
public sealed record BoundPositionedAccept(Place Target, ScreenPlacing Placing, int Size, ScreenFieldCategory Category, int FullDigits, ScreenLoad? Load, ScreenStore Store,
    IReadOnlyList<BoundStatement>? OnException, IReadOnlyList<BoundStatement>? NotOnException) : BoundStatement, IProfiledStatement, IBoundImplicitOperands
{
    /// <summary>The temporaries of the transfers and the items of the CRT STATUS and CURSOR clauses, which the statement does not write.</summary>
    public IEnumerable<object> ImplicitOperands => Load is null ? [Store, SpecialNames] : [Load, Store, SpecialNames];

    /// <inheritdoc/>
    public EcCheckingProfile CheckingProfile { get; init; } = EcCheckingProfile.None;

    /// <inheritdoc/>
    public BoundStatement WithCheckingProfile(EcCheckingProfile profile) => this with { CheckingProfile = profile };

    /// <inheritdoc cref="BoundAcceptScreen.SpecialNames"/>
    public ScreenSpecialNames SpecialNames { get; init; } = ScreenSpecialNames.None;
}
