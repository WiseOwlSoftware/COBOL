// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ THE CURSOR STANDS AT THE THING BEING JUDGED (kb/Work PB9225). Two halves of one rule:
/// <list type="bullet">
/// <item><b>The funnels place an operand</b> (<c>PlacedAt</c>): the binder of an operand positions the edition context at the operand while it
/// binds it, and the node it returns keeps that position. The first funnel to place a node decides, so <c>(A)</c> stands on A.</item>
/// <item><b>A method that judges a bound operand says so once, at its head</b>: <c>using var _ = edition.On(operand);</c>, as one that has the parse
/// context says <c>edition.At(context)</c>. Its reports name no position. An operand the compiler made leaves the position standing, at
/// the statement.</item>
/// </list></summary>
internal static class WrittenPositions
{
    /// <summary><paramref name="operand"/>, written at <paramref name="written"/> unless a funnel inside placed it.</summary>
    internal static BoundOperand PlacedAt(this BoundOperand operand, ParserRuleContext? written) =>
        Unplaced(CursorOf(operand), written) is { } at ? operand with { WrittenAt = at } : operand;

    /// <summary><paramref name="expression"/>, written at <paramref name="written"/> unless a funnel inside placed it.</summary>
    internal static BoundExpr PlacedAt(this BoundExpr expression, ParserRuleContext? written) =>
        Unplaced(CursorOf(expression), written) is { } at ? expression with { WrittenAt = at } : expression;

    /// <summary><paramref name="expression"/>, written at <paramref name="written"/> unless a funnel inside placed it.</summary>
    internal static BoundBoolExpr PlacedAt(this BoundBoolExpr expression, ParserRuleContext? written) =>
        Unplaced(CursorOf(expression), written) is { } at ? expression with { WrittenAt = at } : expression;

    /// <summary><paramref name="place"/> as the reference that begins at <paramref name="head"/> names it. The place of an item with no subscript is one object
    /// for all its references (<see cref="PlaceTable"/>), so a reference always takes a copy of its own.</summary>
    internal static T PlacedAt<T>(this T place, IToken head) where T : Place =>
        ExpansionToken.CursorOf(head) is { IsSet: true } at ? (T)(place with { WrittenAt = new(at) }) : place;

    /// <summary><paramref name="replacement"/>, which stands for <paramref name="operand"/> from here on, at the position of that operand.</summary>
    internal static BoundOperand PlacedAs(this BoundOperand replacement, BoundOperand operand) =>
        CursorOf(operand) is { IsSet: true } at ? replacement with { WrittenAt = new(at) } : replacement;

    /// <summary><paramref name="place"/>, which the statement reaches through <paramref name="operand"/>, at the position of that operand: a subordinate
    /// item of a group the program wrote stands at the group.</summary>
    internal static T PlacedAs<T>(this T place, Place operand) where T : Place =>
        CursorOf(operand) is { IsSet: true } at ? (T)(place with { WrittenAt = new(at) }) : place;

    /// <summary>Position <paramref name="edition"/> at <paramref name="operand"/> while a rule about it is asked.</summary>
    internal static DiagnosticCursorScope On(this EditionContext edition, BoundOperand? operand) => edition.At(CursorOf(operand));

    /// <summary>Position <paramref name="edition"/> at <paramref name="expression"/> while a rule about it is asked.</summary>
    internal static DiagnosticCursorScope On(this EditionContext edition, BoundExpr? expression) => edition.At(CursorOf(expression));

    /// <summary>Position <paramref name="edition"/> at <paramref name="expression"/> while a rule about it is asked.</summary>
    internal static DiagnosticCursorScope On(this EditionContext edition, BoundBoolExpr? expression) => edition.At(CursorOf(expression));

    /// <summary>Position <paramref name="edition"/> at the reference that names <paramref name="place"/> while a rule about it is asked.</summary>
    internal static DiagnosticCursorScope On(this EditionContext edition, Place? place) => edition.At(CursorOf(place));

    /// <summary>Position <paramref name="edition"/> at the operand of <paramref name="argument"/> while a rule about it is asked.</summary>
    internal static DiagnosticCursorScope On(this EditionContext edition, BoundCallArg argument) =>
        edition.At(argument switch
        {
            { Place: { } place } => CursorOf(place),
            { Address: { } address } => CursorOf(address),
            { ContentBool: { } boolean } => CursorOf(boolean),
            _ => CursorOf(argument.Value),
        });

    private static WrittenAt? Unplaced(DiagnosticCursor known, ParserRuleContext? written) =>
        !known.IsSet && ExpansionToken.CursorOf(written?.Start) is { IsSet: true } at ? new WrittenAt(at) : null;

    /// <summary>The position of a node: its own, or that of the one operand it wraps.</summary>
    private static DiagnosticCursor CursorOf(BoundOperand? operand) => operand switch
    {
        null => default,
        { WrittenAt.Cursor: { IsSet: true } own } => own,
        BoundFieldOperand field => CursorOf(field.Place),
        BoundComputedOperand computed => CursorOf(computed.Expr),
        BoundBoolOperand boolean => CursorOf(boolean.Expr),
        _ => default,
    };

    private static DiagnosticCursor CursorOf(BoundExpr? expression) => expression switch
    {
        null => default,
        { WrittenAt.Cursor: { IsSet: true } own } => own,
        BoundNumRef reference => CursorOf(reference.Place),
        BoundHeldValue held => CursorOf(held.Source),
        _ => default,
    };

    private static DiagnosticCursor CursorOf(BoundBoolExpr? expression) => expression switch
    {
        null => default,
        { WrittenAt.Cursor: { IsSet: true } own } => own,
        BoundBoolRef reference => CursorOf(reference.Place),
        BoundBoolCall call => CursorOf(call.Call),
        _ => default,
    };

    private static DiagnosticCursor CursorOf(Place? place) => place switch
    {
        null => default,
        { WrittenAt.Cursor: { IsSet: true } own } => own,
        PlaceDecorator decorated => CursorOf(decorated.Inner),
        _ => default,
    };
}
