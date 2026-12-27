// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>What the generated code of a screen statement asks about a <see cref="ScreenOutcome"/> and about the cursor locator.
/// The engine does not know which conditions checking enables; the
/// statement passes that set, which the compiler decided.</summary>
[GeneratedCodeCallable]
public static class ScreenStatement
{
    /// <summary>The order in which one condition is chosen when the statement's first detected one is not enabled: the placement
    /// conditions, then overlap, then the implementor's (docs/conformance, D-SCREEN-FIRST-CONDITION).</summary>
    private static readonly ScreenConditions[] Order =
    [
        ScreenConditions.LineNumber, ScreenConditions.StartingColumn, ScreenConditions.ItemTruncated, ScreenConditions.FieldOverlap,
        ScreenConditions.Implementor,
    ];

    /// <summary>The condition the statement raises; 0 when no enabled condition happened. A condition exists only under
    /// checking (§2023:14.6.13.1.1). The two fatal conditions come before every other, so that a nonfatal EC-SCREEN condition of
    /// the same statement does not stand in the place of one. EC-SIZE-TRUNCATION is first: no phrase of the ACCEPT takes a size
    /// error of a field's transfer, which "proceeds as specified in 14.6.13.1.3, Fatal exception conditions" (§2023:14.7.5).
    /// Then EC-DATA-INCOMPATIBLE: an ACCEPT without an exception phrase and without an exception processing procedure ends by it
    /// alone, "If the EC-DATA-INCOMPATIBLE exception condition exists, execution continues as specified in 14.6.13.1.3, Fatal
    /// exception conditions" (§2023:14.9.1.4 GR25 c). Then the condition detected first when checking enables it, else the first
    /// of <see cref="Order"/> that happened and is enabled.</summary>
    /// <param name="outcome">What the screen statement did.</param>
    /// <param name="enabled">The conditions whose checking is on at the statement.</param>
    [GeneratedCodeCallable]
    public static int Raised(ScreenOutcome outcome, ScreenConditions enabled)
    {
        ArgumentNullException.ThrowIfNull(outcome);
        var exist = outcome.Conditions & enabled;
        if (exist == ScreenConditions.None) return 0;
        if ((exist & ScreenConditions.SizeTruncation) != ScreenConditions.None) return (int)ScreenConditions.SizeTruncation;
        if ((exist & ScreenConditions.DataIncompatible) != ScreenConditions.None) return (int)ScreenConditions.DataIncompatible;
        if ((outcome.First & exist) != ScreenConditions.None) return (int)(outcome.First & exist);
        foreach (var condition in Order)
            if ((exist & condition) != ScreenConditions.None) return (int)condition;
        return 0;
    }

    /// <summary>Whether the statement takes its ON EXCEPTION phrase: an ACCEPT whose completion is unsuccessful or that a function
    /// key terminated, which is every CRT status but 0000 (§2023:9.2.3), or a statement in which a condition of
    /// <paramref name="enabled"/> exists (§2023:14.9.1.4 GR25, §2023:14.9.11.4 GR18 and GR19). The caller leaves
    /// EC-SIZE-TRUNCATION out of <paramref name="enabled"/>: the phrase does not take it.</summary>
    /// <param name="outcome">What the screen statement did.</param>
    /// <param name="enabled">The conditions whose checking is on at the statement.</param>
    [GeneratedCodeCallable]
    public static bool IsException(ScreenOutcome outcome, ScreenConditions enabled)
    {
        ArgumentNullException.ThrowIfNull(outcome);
        return !string.Equals(outcome.CrtStatus, "0000", StringComparison.Ordinal) || (outcome.Conditions & enabled) != ScreenConditions.None;
    }

    /// <summary>The characters of a field as the content of an alphanumeric or national item of <paramref name="size"/> positions:
    /// aligned at the left, filled with spaces, the excess dropped.</summary>
    /// <param name="text">The characters of the field.</param>
    /// <param name="size">The number of positions of the receiving item.</param>
    [GeneratedCodeCallable]
    public static string Characters(string text, int size)
    {
        ArgumentNullException.ThrowIfNull(text);
        return text.Length == size ? text : text.Length > size ? text[..size] : text.PadRight(size);
    }

    /// <summary>Whether the cursor locator is stored (§2023:14.9.1.4 GR23).</summary>
    /// <param name="outcome">What the screen statement did.</param>
    [GeneratedCodeCallable]
    public static bool StoresCursor(ScreenOutcome outcome)
    {
        ArgumentNullException.ThrowIfNull(outcome);
        return outcome.CursorLine > 0;
    }

    /// <summary>The cursor locator of the outcome as a number: the line, then the column in three digits (§2023:9.2.5).</summary>
    /// <param name="outcome">What the screen statement did.</param>
    [GeneratedCodeCallable]
    public static long CursorLocator(ScreenOutcome outcome)
    {
        ArgumentNullException.ThrowIfNull(outcome);
        return outcome.CursorLine * 1000L + outcome.CursorColumn;
    }

    /// <summary>The cursor locator of the outcome as the six characters of a group of two three-digit items.</summary>
    /// <param name="outcome">What the screen statement did.</param>
    [GeneratedCodeCallable]
    public static string CursorLocatorText(ScreenOutcome outcome) =>
        CursorLocator(outcome).ToString("D6", System.Globalization.CultureInfo.InvariantCulture);

    /// <summary>The number six characters of a cursor locator stand for; 0, which is no position, when one of them is not a digit.</summary>
    /// <param name="locator">The characters of the cursor item.</param>
    [GeneratedCodeCallable]
    public static long CursorLocatorOf(string locator)
    {
        ArgumentNullException.ThrowIfNull(locator);
        long value = 0;
        foreach (char c in locator)
        {
            if (c is < '0' or > '9') return 0;
            value = value * 10 + (c - '0');
        }
        return value;
    }
}
