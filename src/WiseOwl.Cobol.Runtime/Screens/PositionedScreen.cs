// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Intrinsics;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// One execution of the vendors' ACCEPT or DISPLAY at a screen position (docs/conformance §3.2). The generated code states the position, the colors and the characters of
/// each operand in the order written, and then runs the statement. The operands become the entries of a screen record that lasts for the statement, so the one engine
/// (<see cref="CobolScreen"/>) places, draws and edits them as it does those of a SCREEN SECTION, with its conditions, its CRT status and its rules for a terminal that
/// cannot show a screen.
/// </summary>
[GeneratedCodeCallable]
public sealed class PositionedScreen
{
    private readonly bool _decimalPointIsComma;
    private readonly string _currencySigns;
    private readonly List<Item> _items = [];
    private Item _next = new();

    /// <summary>One operand: its position and colors, null for one the statement does not write, and what the engine is given.</summary>
    private sealed class Item
    {
        public long? Line, Column, Foreground, Background;
        public string Text = "";
        public ScreenAttributes Attributes;
        public ScreenBehavior Behavior;
    }

    /// <summary>The start of a statement.</summary>
    /// <param name="decimalPointIsComma">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="currencySigns">The currency symbols the program declares, one character each.</param>
    [GeneratedCodeCallable]
    public PositionedScreen(bool decimalPointIsComma, string currencySigns)
    {
        ArgumentNullException.ThrowIfNull(currencySigns);
        _decimalPointIsComma = decimalPointIsComma;
        _currencySigns = currencySigns;
    }

    /// <summary>The line of the next operand, when the statement writes one.</summary>
    /// <param name="line">The line, from 1; its sign is ignored.</param>
    [GeneratedCodeCallable]
    public void AtLine(long line) => _next.Line = Unsigned(line);

    /// <summary>The column of the next operand, when the statement writes one.</summary>
    /// <param name="column">The column, from 1; its sign is ignored.</param>
    [GeneratedCodeCallable]
    public void AtColumn(long column) => _next.Column = Unsigned(column);

    /// <summary>The position of the next operand as one number: the line, then the column in its last two or three digits.</summary>
    /// <param name="position">The number.</param>
    /// <param name="columns">100 for a number of four digits, 1000 for one of six.</param>
    [GeneratedCodeCallable]
    public void AtCell(long position, int columns)
    {
        position = Unsigned(position);
        (_next.Line, _next.Column) = (position / columns, position % columns);
    }

    /// <summary>A position has no sign, and one no screen has is as good as the largest.</summary>
    private static long Unsigned(long position) => Math.Min(Math.Abs(Math.Max(position, -int.MaxValue)), int.MaxValue);

    /// <summary>The foreground color of the next operand, when the statement writes one.</summary>
    /// <param name="color">The number of the color.</param>
    [GeneratedCodeCallable]
    public void Foreground(long color) => _next.Foreground = color;

    /// <summary>The background color of the next operand, when the statement writes one.</summary>
    /// <param name="color">The number of the color.</param>
    [GeneratedCodeCallable]
    public void Background(long color) => _next.Background = color;

    /// <summary>An operand of a DISPLAY, at the position and in the colors stated since the last one.</summary>
    /// <param name="text">The characters the operand shows; none for ERASE alone.</param>
    /// <param name="attributes">The attributes written for it.</param>
    /// <param name="behavior">What it blanks and erases before its characters are shown.</param>
    [GeneratedCodeCallable]
    public void Show(string text, ScreenAttributes attributes, ScreenBehavior behavior)
    {
        ArgumentNullException.ThrowIfNull(text);
        _next.Text = text;
        _next.Attributes = attributes;
        _next.Behavior = behavior | ScreenBehavior.Output;
        _items.Add(_next);
        _next = new Item();
    }

    /// <summary>Run the DISPLAY.</summary>
    [GeneratedCodeCallable]
    public ScreenOutcome Display()
    {
        (int line, int column) = Place(out ScreenFieldSpec[] layout, static item => item.Text.Length, ScreenFieldCategory.Alphanumeric, 0);
        ScreenOutcome outcome = Engine(layout, index => _items[index - 1].Text, static _ => ScreenConditions.None, static _ => true).Display(0, 1, 1);
        LeaveCursor(line, column);
        return outcome;
    }

    /// <summary>The characters to transfer to the receiving item after <see cref="Accept"/>, or null when nothing is transferred: no key ended the statement, or
    /// they are no number and the item is numeric.</summary>
    [GeneratedCodeCallable]
    public string? Entered { get; private set; }

    /// <summary>Whether <see cref="Accept"/> gave characters to transfer.</summary>
    [GeneratedCodeCallable]
    public bool Transfers => Entered is not null;

    /// <summary>Run the ACCEPT of one field, at the position and in the colors stated.</summary>
    /// <param name="initial">The characters the field starts with: the value of the item under UPDATE, else none.</param>
    /// <param name="unchanged">The characters to transfer when the operator changes none.</param>
    /// <param name="size">The number of positions of the field.</param>
    /// <param name="category">The category of the item.</param>
    /// <param name="fullDigits">The number of digit positions of a numeric item, <see cref="ScreenFieldSpec.FullDigits"/>.</param>
    /// <param name="attributes">The attributes written.</param>
    /// <param name="behavior">The input options and what is blanked and erased first.</param>
    /// <param name="cursorLocator">The value of the CURSOR item, or 0 when the program has none.</param>
    [GeneratedCodeCallable]
    public ScreenOutcome Accept(string initial, string unchanged, int size, ScreenFieldCategory category, int fullDigits, ScreenAttributes attributes, ScreenBehavior behavior,
        long cursorLocator)
    {
        ArgumentNullException.ThrowIfNull(initial);
        ArgumentNullException.ThrowIfNull(unchanged);
        const ScreenBehavior clearing = ScreenBehavior.BlankLine | ScreenBehavior.BlankScreen | ScreenBehavior.EraseLine | ScreenBehavior.EraseScreen;
        if ((behavior & clearing) != 0 || (attributes & ScreenAttributes.Bell) != 0)
        {
            // An ACCEPT of the engine neither clears nor sounds the bell (§2023:13.18.7.3 GR5), so a DISPLAY of no characters does it first.
            var clear = new PositionedScreen(_decimalPointIsComma, _currencySigns) { _next = new Item { Line = _next.Line, Column = _next.Column, Foreground = _next.Foreground, Background = _next.Background } };
            clear.Show("", attributes & ScreenAttributes.Bell, behavior & clearing);
            clear.Display();
        }
        _next.Attributes = attributes & ~ScreenAttributes.Bell;
        _next.Behavior = (behavior & ~clearing) | ScreenBehavior.Input | ScreenBehavior.Output;
        _items.Add(_next);
        (int line, int column) = Place(out ScreenFieldSpec[] layout, _ => size, category, fullDigits);
        Entered = null;
        ScreenOutcome outcome = Engine(layout, _ => initial, text =>
        {
            if (!IsNumber(text)) return ScreenConditions.DataIncompatible;
            Entered = category is ScreenFieldCategory.Numeric or ScreenFieldCategory.NumericEdited && string.IsNullOrWhiteSpace(text) ? "0" : text;
            return ScreenConditions.None;
        }, IsNumber, unchanged).Accept(0, 1, 1, cursorLocator);
        // No key ended the statement (CRT status 9xxx: no keyboard, or the end of its input), so the operator answered nothing and the item keeps its value.
        if (outcome.CrtStatus[0] == '9') Entered = null;
        LeaveCursor(line, column);
        return outcome;

        // An empty field is zero, as in GnuCOBOL.
        bool IsNumber(string text) => category switch
        {
            ScreenFieldCategory.Numeric => string.IsNullOrWhiteSpace(text) || NumvalFunctions.TestNumval(text, _decimalPointIsComma) == 0,
            ScreenFieldCategory.NumericEdited => string.IsNullOrWhiteSpace(text)
                || NumvalFunctions.TestNumvalC(text, _currencySigns.Length > 0 ? _currencySigns[..1] : "$", _decimalPointIsComma) == 0,
            _ => true,
        };
    }

    private CobolScreen Engine(ScreenFieldSpec[] layout, Func<int, string> load, Func<string, ScreenConditions> store, Func<string, bool> consistent, string unchanged = "") =>
        new(layout, new ScreenAttributeSettings(), (item, _, _) => load(item), (_, _, _, text) => store(text), (_, text) => consistent(text), static _ => 0, _ => unchanged,
            _decimalPointIsComma, _currencySigns);

    /// <summary>The operands as entries at absolute positions, and the position after the last one. An operand with no position follows the one before it, and the first
    /// the cursor. A line of 0 is the next line and a column of 0 the next column, Micro Focus' rule; an unwritten line is line 1, and an unwritten column column 1.</summary>
    private (int Line, int Column) Place(out ScreenFieldSpec[] layout, Func<Item, int> sizeOf, ScreenFieldCategory category, int fullDigits)
    {
        RunUnit.Current.Screen.Begin(out VirtualScreen screen, out _);
        long line = screen.CursorLine, column = screen.CursorColumn;
        // Entry 0 is the record the operands are subordinate to.
        layout = new ScreenFieldSpec[_items.Count + 1];
        layout[0] = new ScreenFieldSpec(-1, isGroup: true, 0, ScreenFieldCategory.Alphanumeric, ScreenAttributes.None, ScreenBehavior.None, default, default, default, default, occurs: 0);
        for (int i = 0; i < _items.Count; i++)
        {
            Item item = _items[i];
            bool follows = item is { Line: null, Column: null } or { Line: 0, Column: 0 };
            if (!follows)
            {
                line = item.Line switch { null => 1, 0 => line + 1, { } written => written };
                column = item.Column switch { null => 1, 0 => column, { } written => written };
            }
            int size = sizeOf(item);
            layout[i + 1] = new ScreenFieldSpec(0, isGroup: false, size, category, item.Attributes, item.Behavior, Absolute(line), Absolute(column), Color(item.Foreground),
                Color(item.Background), occurs: 0, fullDigits);
            column += size;
        }
        return ((int)Math.Clamp(line, 1, int.MaxValue), (int)Math.Clamp(column, 1, int.MaxValue));
    }

    private static ScreenOperand Absolute(long value) => new(ScreenPositionKind.Absolute, value, -1);

    private static ScreenOperand Color(long? value) => value is { } color ? Absolute(color) : default;

    /// <summary>Leave the cursor after the last operand, where the next one with no position goes.</summary>
    private static void LeaveCursor(int line, int column)
    {
        RunUnit.Current.Screen.Begin(out VirtualScreen screen, out _);
        screen.CursorLine = Math.Clamp(line, 1, screen.Size.Lines);
        screen.CursorColumn = Math.Clamp(column, 1, screen.Size.Columns);
    }
}
