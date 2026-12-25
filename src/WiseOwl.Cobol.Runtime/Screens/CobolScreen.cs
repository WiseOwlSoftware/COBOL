// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The engine of one screen record (docs/rearchitecture/DESIGN-screen-facility.md section 4.3): it places the record, draws its fields
/// on the run unit's <see cref="VirtualScreen"/>, runs the field editor, and answers what happened. The program's callbacks are the only
/// code that touches COBOL data. An item number is the entry's index in the layout; occurrence numbers count from 1, and are 0 for a
/// dimension the item does not have.
/// </summary>
[GeneratedCodeCallable]
public sealed class CobolScreen
{
    /// <summary>The engine of a layout. <paramref name="load"/> (item, occurrence 1, occurrence 2) runs the item's MOVE from its source,
    /// or for an item without a source the fill of its category (§2023:14.9.1.4 GR13), and returns the whole device form (row I4);
    /// <paramref name="store"/> transfers the field's characters to the receiving item and answers false when the argument rule of
    /// NUMVAL or NUMVAL-C refuses them; <paramref name="consistent"/> is that rule alone, for the editor; <paramref name="operand"/>
    /// reads an identifier operand of LINE, COLUMN or a color clause.</summary>
    [GeneratedCodeCallable]
    public CobolScreen(ScreenFieldSpec[] layout, Func<int, int, int, string> load, Func<int, int, int, string, bool> store,
        Func<int, string, bool> consistent, Func<int, long> operand, bool decimalPointIsComma, string currencySigns) =>
        throw new NotImplementedException();

    /// <summary>DISPLAY of the entry <paramref name="item"/> and its subordinates (§2023:14.9.11 format 2). The line and column are
    /// those of the AT phrase, 1 when it does not write them.</summary>
    [GeneratedCodeCallable]
    public ScreenOutcome Display(int item, long line, long column) => throw new NotImplementedException();

    /// <summary>ACCEPT (§2023:14.9.1 format 3). <paramref name="cursorLocator"/> is the value of the CURSOR item, line * 1000 +
    /// column, or 0 when the program has none.</summary>
    [GeneratedCodeCallable]
    public ScreenOutcome Accept(int item, long line, long column, long cursorLocator) => throw new NotImplementedException();

    /// <summary>SET screen-name ATTRIBUTE (§2023:14.9.39.4 GR11).</summary>
    [GeneratedCodeCallable]
    public void SetAttribute(int item, ScreenAttributes attributes, bool on) => throw new NotImplementedException();
}
