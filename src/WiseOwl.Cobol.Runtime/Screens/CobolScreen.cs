// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The engine of one screen record: it places the record, draws its fields
/// on the terminal's <see cref="VirtualScreen"/>, runs the field editor, and answers what happened. The program's callbacks are the only
/// code that touches COBOL data. An item number is the entry's index in the layout; occurrence numbers count from 1, and are 0 for a
/// dimension the item does not have.
/// </summary>
/// <remarks>
/// The terminal and the screen are the current run unit's (<see cref="RunUnit.Terminal"/>), found at each statement as the other
/// runtime verbs find the run unit's clock. The engine does not know whether checking is on: it answers every condition whose event
/// happened, and the generated code raises those that checking enables.
/// </remarks>
[GeneratedCodeCallable]
public sealed class CobolScreen
{
    private const string NormalTermination = "0000";
    private const string NoInputItem = "8000";          // §2023:9.2.3 item 3 a
    private const string InconsistentData = "8001";     // §2023:9.2.3 item 3 b
    private const string NoKeyboard = "9001";           // the terminal has no keyboard
    private const string NoScreenMode = "9002";         // the terminal does not show the screen

    private readonly ScreenFieldSpec[] _layout;
    private readonly ScreenAttributeSettings _attributes;
    private readonly Func<int, int, int, string> _load;
    private readonly Func<int, int, int, string, ScreenConditions> _store;
    private readonly Func<int, string, bool> _consistent;
    private readonly Func<int, long> _operand;
    private readonly Func<int, string> _unchanged;
    private readonly bool _decimalPointIsComma;
    private readonly string _currencySigns;

    /// <summary>The engine of a layout. <paramref name="attributes"/> holds what the SET ATTRIBUTE statements changed for the
    /// record's entries: it is the generated code's, which keeps it where the source element's static items are, because several
    /// engines of one record (an activation each of a function or of a recursive program) share the one copy
    /// (<see cref="ScreenAttributeSettings"/>). <paramref name="load"/> (item, occurrence 1, occurrence 2) runs the item's MOVE from its source,
    /// or for an item without a source the fill of its category (§2023:14.9.1.4 GR13), and returns the whole device form;
    /// <paramref name="store"/> transfers the field's characters to the receiving item and answers what happened: no condition
    /// when the field is transferred, <see cref="ScreenConditions.DataIncompatible"/> when the argument rule of NUMVAL or NUMVAL-C
    /// refuses the characters, <see cref="ScreenConditions.SizeTruncation"/> when the transfer has a size error where checking for
    /// it is on, and in both of these the receiving item is unchanged; <paramref name="consistent"/> is the argument rule alone,
    /// for the editor; <paramref name="operand"/>
    /// reads an identifier operand of LINE, COLUMN or a color clause; <paramref name="unchanged"/> (item) is asked in ACCEPT right
    /// after <paramref name="load"/> of the same input field and answers what <paramref name="store"/> receives when the operator
    /// does not change the field: for a numeric-edited item the numeric form of its de-edited value, for every other
    /// item the device form <paramref name="load"/> returned.</summary>
    /// <param name="layout">The entries of the screen record in the order of the source, groups included.</param>
    /// <param name="attributes">What the SET ATTRIBUTE statements changed, shared by every engine of this record.</param>
    /// <param name="load">Gives the characters an item shows, from the item index and two occurrence numbers.</param>
    /// <param name="store">Stores the characters of a field in its receiving item and gives the conditions that
    /// arose.</param>
    /// <param name="consistent">Whether the characters are admitted in the item with the given index.</param>
    /// <param name="operand">Gives the value of the identifier operand with the given index.</param>
    /// <param name="unchanged">Gives the characters to store for an item that the operator did not change.</param>
    /// <param name="decimalPointIsComma">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="currencySigns">The currency symbols the program declares, one character each.</param>
    [GeneratedCodeCallable]
    public CobolScreen(ScreenFieldSpec[] layout, ScreenAttributeSettings attributes, Func<int, int, int, string> load,
        Func<int, int, int, string, ScreenConditions> store, Func<int, string, bool> consistent, Func<int, long> operand,
        Func<int, string> unchanged, bool decimalPointIsComma, string currencySigns)
    {
        ArgumentNullException.ThrowIfNull(layout);
        ArgumentNullException.ThrowIfNull(attributes);
        ArgumentNullException.ThrowIfNull(load);
        ArgumentNullException.ThrowIfNull(store);
        ArgumentNullException.ThrowIfNull(consistent);
        ArgumentNullException.ThrowIfNull(operand);
        ArgumentNullException.ThrowIfNull(unchanged);
        ArgumentNullException.ThrowIfNull(currencySigns);
        _layout = layout;
        _attributes = attributes;
        _load = load;
        _store = store;
        _consistent = consistent;
        _operand = operand;
        _unchanged = unchanged;
        _decimalPointIsComma = decimalPointIsComma;
        _currencySigns = currencySigns;
    }

    /// <summary>DISPLAY of the entry <paramref name="item"/> and its subordinates (§2023:14.9.11 format 2). The line and column are
    /// those of the AT phrase, 1 when it does not write them.</summary>
    /// <param name="item">The 0-based index of the entry in the layout.</param>
    /// <param name="line">The line of the AT phrase, from 1; 1 when it is not written.</param>
    /// <param name="column">The column of the AT phrase, from 1; 1 when it is not written.</param>
    [GeneratedCodeCallable]
    public ScreenOutcome Display(int item, long line, long column)
    {
        Statement statement = Begin(item, line, column, IsReferencedByDisplay);
        VirtualScreen screen = statement.Screen;

        // §2023:13.18.6.3 GR1: "The audio tone sounds once at the start of the execution of the DISPLAY screen statement regardless
        // of how many entries specify the clause".
        foreach (PlacedField field in statement.Fields)
        {
            if (!field.Participates || (Attributes(field.Item) & ScreenAttributes.Bell) == 0) continue;
            statement.Bell();
            break;
        }

        // §2023:14.9.11.4 GR13: the items are shown "in the order that the screen items are specified within screen-name-1". For
        // each: BLANK, then ERASE, then the data of an output item. An item that is only an input item is not shown.
        var cleared = new bool[_layout.Length];
        foreach (PlacedField field in statement.Fields)
        {
            if (!field.Participates) continue;
            Clear(statement, item, field, cleared);
            ScreenFieldSpec entry = _layout[field.Item];
            if ((entry.Behavior & ScreenBehavior.Output) == 0 || entry.Size == 0) continue;
            Shown shown = Show(statement, field);
            Draw(screen, shown, shown.Fitted);
            // The cursor is left after the last character drawn.
            statement.PlaceCursor(field.Line, field.Column + field.VisibleLength);
        }

        statement.TestOverlap(_layout, ScreenBehavior.Output);
        return statement.End(NormalTermination, cursor: false);
    }

    /// <summary>ACCEPT (§2023:14.9.1 format 3). <paramref name="cursorLocator"/> is the value of the CURSOR item, line * 1000 +
    /// column, or 0 when the program has none.</summary>
    /// <param name="item">The 0-based index of the entry in the layout.</param>
    /// <param name="line">The line of the AT phrase, from 1; 1 when it is not written.</param>
    /// <param name="column">The column of the AT phrase, from 1; 1 when it is not written.</param>
    /// <param name="cursorLocator">The value of the CURSOR item: the line times 1000 plus the column, or 0 when the program
    /// has none.</param>
    [GeneratedCodeCallable]
    public ScreenOutcome Accept(int item, long line, long column, long cursorLocator)
    {
        Statement statement = Begin(item, line, column, static _ => true);
        VirtualScreen screen = statement.Screen;
        if (!statement.Showing) return statement.End(NoScreenMode, cursor: false);

        // §2023:9.2.3 item 3 a: "no input screen item was located at a valid screen position".
        bool hasInput = false;
        foreach (PlacedField field in statement.Fields)
            hasInput |= field.Participates && _layout[field.Item].Size > 0 && (_layout[field.Item].Behavior & ScreenBehavior.Input) != 0;
        if (!hasInput) return statement.End(NoInputItem, cursor: false);

        // The fields of the statement that have character positions, and for each the number of its input field or -1.
        var inputs = new List<Shown>();
        var shownFields = new List<(Shown Shown, int Input)>();
        foreach (PlacedField field in statement.Fields)
        {
            if (!field.Participates || _layout[field.Item].Size == 0) continue;
            Shown shown = Show(statement, field);
            bool input = (_layout[field.Item].Behavior & ScreenBehavior.Input) != 0;
            if (input) shown = shown with { Unchanged = _unchanged(field.Item) };
            shownFields.Add((shown, input ? inputs.Count : -1));
            if (input) inputs.Add(shown);
        }

        // §2023:14.9.1.4 GR13 and GR19: every item shows its initial value with its attributes. BLANK and ERASE do nothing here
        // (§2023:13.18.7.3 GR5, §2023:13.18.21.4 GR2), and a SECURE field leaves its screen location as it is (§2023:13.18.50.3 GR3).
        foreach ((Shown shown, _) in shownFields)
        {
            if (!shown.Secure) Draw(screen, shown, shown.Fitted);
        }
        statement.TestOverlap(_layout, ScreenBehavior.Input);

        if (!statement.HasKeyboard) return statement.End(NoKeyboard, cursor: false);
        RunUnit.Current.Files.ReleaseWaitingRecords();   // the run unit waits here for as long as its operator does (AcceptSource.NextLine)

        var fields = new EditorField[inputs.Count];
        for (int i = 0; i < fields.Length; i++)
        {
            Shown shown = inputs[i];
            ScreenFieldSpec entry = _layout[shown.Field.Item];
            int visible = shown.Field.VisibleLength;
            fields[i] = new EditorField(shown.Field.Line, shown.Field.Column, entry.Category, entry.Behavior,
                shown.Fitted[..visible], shown.Fitted[visible..], entry.FullDigits, shown.Unchanged);
        }
        var editor = new FieldEditor(fields, (number, text) => _consistent(inputs[number].Field.Item, text), _decimalPointIsComma,
            _currencySigns);
        // §2023:14.9.1.4 GR18 b: the cursor locator, line then column, three digits each (§2023:9.2.5).
        if (cursorLocator > 0) editor.PlaceCursor((int)(cursorLocator / 1000), (int)(cursorLocator % 1000));

        // §2023:9.2.4: while the keyboard is enabled "the cursor shall be visible and shall indicate the position on the screen at
        // which keyboard input will be displayed".
        screen.CursorVisible = true;
        while (editor.CrtStatus is null)
        {
            statement.PlaceCursor(editor.CursorLine, editor.CursorColumn);
            statement.Present();
            // The device failed, so the operator sees nothing of what the keys do. Nothing is transferred.
            if (!statement.Showing) return statement.End(NoScreenMode, cursor: false);
            if (statement.ReadKey() is not { } key)
            {
                editor.EndOfInput();
                break;
            }
            if (editor.Apply(key) == EditorAnswer.Refused) statement.Bell();
            // The later field shows over the earlier where two overlap, so every field is drawn again in order.
            foreach ((Shown shown, int input) in shownFields)
            {
                if (!shown.Secure) Draw(screen, shown, input < 0 ? shown.Fitted : fields[input].Content);
            }
        }
        statement.PlaceCursor(editor.CursorLine, editor.CursorColumn);

        // §2023:14.9.1.4 GR22: each input field is transferred to its TO or USING item, in declaration order. A field the
        // operator changed gives its characters; any other gives the whole device form of its value, for a numeric-edited item
        // the numeric form of that value, so it returns the value even when its positions could not show it
        // (EditorField.Transfer). GR21: "the fields with inconsistent data are not transferred", and the completion is unsuccessful:
        // CRT status 8001. A numeric field is transferred as a COMPUTE of its NUMVAL (GR22 a; b with NUMVAL-C), and "if the result
        // of the arithmetic statement is a value further from zero than permitted for the associated resultant data item, the
        // EC-SIZE-TRUNCATION exception condition is set to exist" (§2023:14.7.5). That field is not transferred either, every
        // other one is, and the completion stays what the key made it: no rule of §2023:9.2.3 gives a size error a CRT status.
        string crtStatus = editor.CrtStatus!;
        bool terminatorPressed = crtStatus[0] is '0' or '1' or '2';
        for (int i = 0; i < fields.Length; i++)
        {
            PlacedField field = inputs[i].Field;
            ScreenConditions answer = _store(field.Item, field.Occurrence1, field.Occurrence2, fields[i].Transfer);
            if (answer is not (ScreenConditions.None or ScreenConditions.DataIncompatible or ScreenConditions.SizeTruncation))
            {
                throw new InvalidOperationException($"The store of a screen record answered {answer} for item {field.Item}.");
            }
            statement.Log.Add(answer);
            if (answer == ScreenConditions.DataIncompatible) crtStatus = InconsistentData;
        }

        // The cursor locator is stored as the cursor stood, except after 8000 and 9xxx.
        return statement.End(crtStatus, cursor: terminatorPressed || crtStatus == InconsistentData);
    }

    /// <summary>SET screen-name ATTRIBUTE (§2023:14.9.39.4 GR11).</summary>
    /// <param name="item">The 0-based index of the entry in the layout.</param>
    /// <param name="attributes">The attributes the statement names.</param>
    /// <param name="on">True for ON, false for OFF.</param>
    [GeneratedCodeCallable]
    public void SetAttribute(int item, ScreenAttributes attributes, bool on)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(item);
        ArgumentOutOfRangeException.ThrowIfGreaterThanOrEqual(item, _layout.Length);
        _attributes.Set(_layout.Length, item, attributes, on);
    }

    private ScreenAttributes Attributes(int item) => ScreenAppearance.Attributes(_layout, item, _attributes.Entries);

    /// <summary>Whether a DISPLAY does anything with an elementary item. It transfers data "to each elementary screen item that is
    /// subordinate to screen-name-1 and is specified with the FROM, USING, or VALUE clause" and those are the items it references
    /// (§2023:14.9.11.4 GR13); BLANK, ERASE and BELL act in it too (§2023:13.18.7.3, §2023:13.18.21.4, §2023:13.18.6.3). An item
    /// with a TO phrase alone is an item of ACCEPT, and its position sets no condition here.</summary>
    private bool IsReferencedByDisplay(int item) =>
        (_layout[item].Behavior & (ScreenBehavior.Output | ScreenBehavior.BlankScreen | ScreenBehavior.BlankLine
            | ScreenBehavior.EraseScreen | ScreenBehavior.EraseLine)) != 0
        || (Attributes(item) & ScreenAttributes.Bell) != 0;

    /// <summary>The start of a screen statement: the run unit's screen and terminal, the operands read at most once, and the
    /// fields of the named entry placed (§2023:14.9.1.4 GR15: "evaluated once at the start of execution of the statement").
    /// <paramref name="isReferenced"/> says of an elementary item of the named entry whether its position can set a condition
    /// in this statement.</summary>
    private Statement Begin(int item, long line, long column, Func<int, bool> isReferenced)
    {
        RunUnitScreen owner = RunUnit.Current.Screen;
        bool showing = owner.Begin(out VirtualScreen screen, out ITerminal terminal);
        var values = new Dictionary<int, long>();
        long Operand(int index)
        {
            if (!values.TryGetValue(index, out long value)) values.Add(index, value = _operand(index));
            return value;
        }
        PlacedField[] fields = ScreenPlacement.Place(_layout, item, line, column, Operand, screen.Size);
        var statement = new Statement(owner, screen, terminal, showing, fields, Operand);
        foreach (PlacedField field in fields)
        {
            if (isReferenced(field.Item)) statement.Log.Add(field);
        }
        // The terminal could not be put in screen mode.
        if (!showing) statement.Log.Add(ScreenConditions.Implementor);
        return statement;
    }

    /// <summary>BLANK, then ERASE, before the data of a field (§2023:13.18.7.3 GR1 and GR2, §2023:13.18.21.4 GR1). The entries that
    /// act are those the statement references: <paramref name="named"/> and its subordinates (§2023:14.9.11.4 GR13). A group above
    /// the named entry is not referenced, and no rule of the BLANK clause carries a group's clause to its items, so its BLANK SCREEN
    /// does nothing in a statement that names an entry below it. A group writes BLANK SCREEN only (§2023:13.17.2 format 1): it acts
    /// once in the statement, at the first participating field of the group. A clause of the item acts for each of its fields, at
    /// the field's own line and column.</summary>
    private void Clear(Statement statement, int named, PlacedField field, bool[] cleared)
    {
        BlankGroups(statement, named, _layout[field.Item].Parent, cleared);
        ScreenBehavior behavior = _layout[field.Item].Behavior;
        VirtualScreen screen = statement.Screen;
        if ((behavior & ScreenBehavior.BlankScreen) != 0) BlankScreen(statement, field.Item);
        if ((behavior & ScreenBehavior.BlankLine) != 0) screen.ClearToEndOfLine(field.Line, 1);
        if ((behavior & ScreenBehavior.EraseScreen) != 0) screen.ClearToEndOfScreen(field.Line, field.Column);
        if ((behavior & ScreenBehavior.EraseLine) != 0) screen.ClearToEndOfLine(field.Line, field.Column);
    }

    /// <summary>The BLANK SCREEN of the groups from <paramref name="named"/> down to <paramref name="group"/>, the outer first, each
    /// once in the statement. An entry of the named entry's hierarchy has an index of at least <paramref name="named"/>.</summary>
    private void BlankGroups(Statement statement, int named, int group, bool[] cleared)
    {
        if (group < named || cleared[group]) return;
        cleared[group] = true;
        BlankGroups(statement, named, _layout[group].Parent, cleared);
        if ((_layout[group].Behavior & ScreenBehavior.BlankScreen) != 0) BlankScreen(statement, group);
    }

    /// <summary>§2023:13.18.7.3 GR3 and GR4: BLANK SCREEN "in combination with the BACKGROUND-COLOR clause for the same screen item, or
    /// for a screen item to which it is subordinate" sets the screen's default color, and the same for the foreground. The color is
    /// the one the whole hierarchy above <paramref name="entry"/> gives it, also above the entry the statement names: a color
    /// clause of a group belongs to every item of the group, whichever statement shows the item.</summary>
    private void BlankScreen(Statement statement, int entry) =>
        statement.Screen.BlankScreen(ScreenAppearance.Foreground(_layout, entry, statement.Operand),
            ScreenAppearance.Background(_layout, entry, statement.Operand));

    /// <summary>The device form of a field, whole and fitted to its character positions, and how the field looks.</summary>
    private Shown Show(Statement statement, PlacedField field)
    {
        ScreenFieldSpec entry = _layout[field.Item];
        string form = _load(field.Item, field.Occurrence1, field.Occurrence2);
        return new Shown(field, Fit(form, entry.Category, entry.Size, _decimalPointIsComma ? ',' : '.'), form,
            Attributes(field.Item) & ~ScreenAttributes.Bell,
            ScreenAppearance.Foreground(_layout, field.Item, statement.Operand),
            ScreenAppearance.Background(_layout, field.Item, statement.Operand),
            (entry.Behavior & (ScreenBehavior.Secure | ScreenBehavior.Input)) == (ScreenBehavior.Secure | ScreenBehavior.Input));
    }

    /// <summary>Put the characters of a field's visible positions on the screen. A surrogate pair that the end of the line cuts
    /// shows a space in its one visible position: half a character is none, and the field keeps the pair whole in the
    /// positions beyond the line.</summary>
    private static void Draw(VirtualScreen screen, Shown shown, ReadOnlySpan<char> characters)
    {
        PlacedField field = shown.Field;
        int visible = Math.Min(characters.Length, field.VisibleLength);
        bool cut = visible > 0 && visible < characters.Length && char.IsHighSurrogate(characters[visible - 1])
            && char.IsLowSurrogate(characters[visible]);
        if (cut) visible--;
        screen.Put(field.Line, field.Column, characters[..visible], shown.Attributes, shown.Foreground, shown.Background);
        if (cut) screen.Put(field.Line, field.Column + visible, " ", shown.Attributes, shown.Foreground, shown.Background);
    }

    /// <summary>
    /// Fit a device form to the character positions of its field. A numeric item's form is an argument of NUMVAL: its
    /// digits, the decimal separator when it has decimal places, a leading minus sign when it is negative. It stands at the right
    /// of the field; when it is longer than the field, leading zeros of its integer part are dropped as far as it needs to fit,
    /// and a form that still does not fit shows an asterisk in every position, which NUMVAL refuses. Every other item's form is
    /// its own characters, one for each position.
    /// </summary>
    internal static string Fit(string form, ScreenFieldCategory category, int size, char decimalSeparator)
    {
        if (category != ScreenFieldCategory.Numeric)
            return form.Length == size ? form : form.Length < size ? form.PadRight(size) : form[..size];
        ReadOnlySpan<char> number = form.AsSpan().Trim(' ');
        if (number.Length > size)
        {
            int sign = number.Length > 0 && number[0] is '-' or '+' ? 1 : 0;
            int integerEnd = number.IndexOf(decimalSeparator);
            // Without decimal places the last digit stays: a number has at least one digit.
            int last = integerEnd < 0 ? number.Length - 1 : integerEnd;
            int drop = 0;
            while (number.Length - drop > size && sign + drop < last && number[sign + drop] == '0') drop++;
            if (number.Length - drop > size) return new string('*', size);
            return string.Concat(number[..sign], number[(sign + drop)..]);
        }
        return number.ToString().PadLeft(size);
    }

    /// <summary>One field of a statement as it is shown: its place, the characters of its positions, what is transferred when the
    /// operator does not change it, its attributes and colors, and whether keyed data stays unseen (§2023:13.18.50.3 GR3).</summary>
    private readonly record struct Shown(PlacedField Field, string Fitted, string Unchanged, ScreenAttributes Attributes,
        int Foreground, int Background, bool Secure);

    /// <summary>One execution of a screen statement. Every call of the device goes through it.</summary>
    private sealed class Statement(RunUnitScreen owner, VirtualScreen screen, ITerminal terminal, bool showing, PlacedField[] fields,
        Func<int, long> operand)
    {
        public ScreenConditionLog Log;

        public VirtualScreen Screen => screen;

        /// <summary>The terminal shows the screen: it is in screen mode and its device has not failed in this statement.</summary>
        public bool Showing { get; private set; } = showing;

        public bool HasKeyboard => terminal.HasKeyboard;

        /// <summary>The next key, or null when the input has ended.</summary>
        public TerminalKey? ReadKey() => terminal.ReadKey();

        /// <summary>Make the device show the screen.</summary>
        public void Present() => Device(static (device, shown) => device.Present(shown));

        /// <summary>Sound the bell.</summary>
        public void Bell() => Device(static (device, _) => device.Bell());

        /// <summary>A call of the device. An <see cref="IOException"/> is the device failing (a closed pipe, a console that is
        /// gone): the statement stops showing, EC-SCREEN-IMP is among its conditions, and the terminal leaves screen
        /// mode until the next screen statement asks it to enter again.</summary>
        private void Device(Action<ITerminal, VirtualScreen> call)
        {
            if (!Showing) return;
            try
            {
                call(terminal, screen);
            }
            catch (IOException)
            {
                Showing = false;
                Log.Add(ScreenConditions.Implementor);
                owner.DeviceFailed();
            }
        }

        public Func<int, long> Operand => operand;

        /// <summary>The fields of the entry the statement names and of its subordinates, in declaration order.</summary>
        public ReadOnlySpan<PlacedField> Fields => fields;

        /// <summary>Put the cursor at a position of the statement's placement. The placement stands when the terminal's size
        /// changes during the statement (docs/conformance, D-SCREEN-RESIZE), so the position is brought into the screen as it is
        /// now.</summary>
        public void PlaceCursor(int line, int column)
        {
            screen.CursorLine = Math.Clamp(line, 1, screen.Size.Lines);
            screen.CursorColumn = Math.Clamp(column, 1, screen.Size.Columns);
        }

        /// <summary>§2023:14.9.11.4 GR13 and §2023:14.9.1.4 GR22: two overlapping items of the statement's kind set
        /// EC-SCREEN-FIELD-OVERLAP to exist. It is detected after the placement conditions.</summary>
        public void TestOverlap(ScreenFieldSpec[] layout, ScreenBehavior kind)
        {
            if (ScreenPlacement.FindOverlap(layout, fields, kind).Later >= 0) Log.Add(ScreenConditions.FieldOverlap);
        }

        /// <summary>Show the screen, hand it to the dump of the virtual screen, and answer the outcome. A CRT status
        /// 9xxx sets EC-SCREEN-IMP to exist. The cursor locator is answered only when <paramref name="cursor"/> and
        /// neither number is above 999 (docs/conformance, D-SCREEN-CURSOR-LOCATOR-RANGE).</summary>
        public ScreenOutcome End(string crtStatus, bool cursor)
        {
            if (crtStatus[0] == '9') Log.Add(ScreenConditions.Implementor);
            Present();
            ScreenDump.AfterStatement(screen);
            cursor = cursor && screen.CursorLine <= 999 && screen.CursorColumn <= 999;
            return new ScreenOutcome(crtStatus, Log.All, Log.First, cursor ? screen.CursorLine : 0, cursor ? screen.CursorColumn : 0);
        }
    }
}
