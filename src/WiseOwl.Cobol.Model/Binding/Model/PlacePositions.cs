// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>Where the reference that names a place is written (kb/Work PB9225). The binder's half of the rule, which places the operands it binds and
/// positions a rule at them, is <c>WrittenPositions</c>.</summary>
public static class PlacePositions
{
    /// <summary>The position of <paramref name="place"/>: its own, or that of the place it decorates; unset for a place the compiler made.</summary>
    public static DiagnosticCursor CursorOf(Place? place) => place switch
    {
        null => default,
        { WrittenAt.Cursor: { IsSet: true } own } => own,
        PlaceDecorator decorated => CursorOf(decorated.Inner),
        _ => default,
    };

    /// <summary><paramref name="place"/>, which the statement reaches through <paramref name="operand"/>, at the position of that operand: a subordinate
    /// item of a group the program wrote stands at the group.</summary>
    public static T PlacedAs<T>(this T place, Place operand) where T : Place =>
        CursorOf(operand) is { IsSet: true } at ? (T)(place with { WrittenAt = new(at) }) : place;
}
