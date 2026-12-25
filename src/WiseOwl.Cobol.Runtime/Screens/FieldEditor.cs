// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers;
using System.Text;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>What the field editor did with a key.</summary>
internal enum EditorAnswer
{
    /// <summary>The key acted.</summary>
    Applied,
    /// <summary>The key, or the cursor movement it asked for, is refused: the terminal sounds its bell.</summary>
    Refused,
    /// <summary>The ACCEPT ends: <see cref="FieldEditor.CrtStatus"/> holds its CRT status.</summary>
    Terminated,
}

/// <summary>One input field of an ACCEPT screen statement as the editor sees it: where it is, what its category admits, its clauses,
/// and the characters it holds. The editor changes <see cref="Content"/>, <see cref="Entered"/> and <see cref="Changed"/> only.</summary>
internal sealed class EditorField
{
    /// <summary>A field at a line and column. <paramref name="content"/> holds the characters of the positions the screen shows;
    /// <paramref name="tail"/> holds the positions beyond the end of the line, which no key reaches
    /// (docs/rearchitecture/DESIGN-screen-facility.md row U8). <paramref name="fullDigits"/> is the layout's
    /// <see cref="ScreenFieldSpec.FullDigits"/>. <paramref name="unchanged"/> is what the field transfers while the operator has not
    /// changed it (row I4): the whole device form of its value, which the field's positions may be too few to show; without it,
    /// the field's own characters.</summary>
    public EditorField(int line, int column, ScreenFieldCategory category, ScreenBehavior behavior, string content, string tail = "",
        int fullDigits = 0, string? unchanged = null)
    {
        // A surrogate pair that the end of the line cuts is beyond the operator's reach with both halves: a key that reached its
        // first half would leave the second alone in the tail, and half a character is no character.
        if (content.Length > 0 && tail.Length > 0 && char.IsHighSurrogate(content[^1]) && char.IsLowSurrogate(tail[0]))
        {
            tail = content[^1] + tail;
            content = content[..^1];
        }
        Line = line;
        Column = column;
        Category = category;
        Behavior = behavior;
        Content = content.ToCharArray();
        Tail = tail;
        FullDigits = fullDigits;
        _unchanged = unchanged ?? content + tail;
    }

    private readonly string _unchanged;

    /// <summary>The line.</summary>
    public int Line { get; }

    /// <summary>The column of the first character position.</summary>
    public int Column { get; }

    /// <summary>The category.</summary>
    public ScreenFieldCategory Category { get; }

    /// <summary>AUTO, FULL, REQUIRED and SECURE.</summary>
    public ScreenBehavior Behavior { get; }

    /// <summary>The characters of the positions the operator can key.</summary>
    public char[] Content { get; }

    /// <summary>The characters of the positions beyond the end of the line.</summary>
    public string Tail { get; }

    /// <summary>The number of digit characters a numeric or numeric-edited field shows when zero suppression has taken effect in
    /// none of its digit positions (<see cref="ScreenFieldSpec.FullDigits"/>).</summary>
    public int FullDigits { get; }

    /// <summary>The number of positions the operator can key.</summary>
    public int Length => Content.Length;

    /// <summary>The cursor entered the field during this statement (§2023:13.18.26.3 GR2, §2023:13.18.47.3 GR2).</summary>
    public bool Entered { get; set; }

    /// <summary>The operator entered data in the field: the "entered data" of §2023:14.9.1.4 GR20.</summary>
    public bool Changed { get; set; }

    /// <summary>The characters of the whole field.</summary>
    public string Text => string.Concat(Content, Tail);

    /// <summary>What the field transfers to its receiving item (§2023:14.9.1.4 GR22): its characters once the operator changed
    /// it, else the whole device form of the value it was given (row I4).</summary>
    public string Transfer => Changed ? Text : _unchanged;

    /// <summary>The character that enters at the right when a character is removed: a boolean field holds only <c>0</c> and
    /// <c>1</c>; every other field takes a space, which the arguments of NUMVAL and NUMVAL-C admit after the number.</summary>
    public char Fill => Category == ScreenFieldCategory.Boolean ? '0' : ' ';

    /// <summary>The number of character positions the character at <paramref name="offset"/> takes: two for a surrogate pair, whose
    /// halves have one character position each (row I11), else one.</summary>
    public int UnitAt(int offset) =>
        offset + 1 < Content.Length && char.IsHighSurrogate(Content[offset]) && char.IsLowSurrogate(Content[offset + 1]) ? 2 : 1;

    /// <summary>The position where the character that holds <paramref name="offset"/> begins: the cursor never stands on the second
    /// half of a surrogate pair.</summary>
    public int StartOf(int offset) =>
        offset > 0 && char.IsLowSurrogate(Content[offset]) && char.IsHighSurrogate(Content[offset - 1]) ? offset - 1 : offset;

    /// <summary>The last position the cursor can stand on.</summary>
    public int LastStop => Content.Length == 0 ? 0 : StartOf(Content.Length - 1);

    /// <summary>The field's value is zero: what it transfers holds no digit other than zero. It is asked of the transferred form,
    /// so a value the field's positions cannot show (asterisks, row I4) is not taken for zero.</summary>
    private bool IsZero => !Transfer.AsSpan().ContainsAnyInRange('1', '9');

    /// <summary>The FULL clause is satisfied (§2023:13.18.26.3 GR3). An alphabetic field is tested as an alphanumeric one. For a
    /// number, GR3 c: "either the value shall be zero, or there shall be no digit position in which zero suppression has taken
    /// effect". A digit position in which it has taken effect shows no digit, so a number is full when it shows as many digits
    /// as its PICTURE has places for them (<see cref="FullDigits"/>): a space in a sign position, or of a <c>B</c> or a
    /// <c>CR</c>, is not a digit position. A numeric field holds free text (row I4), in which the decimal separator and the
    /// minus sign take positions the PICTURE does not have: it is full as well when no position is left blank, because it has
    /// no place for another digit.</summary>
    public bool FullSatisfied
    {
        get
        {
            ReadOnlySpan<char> text = Text;
            switch (Category)
            {
                case ScreenFieldCategory.Boolean:                                                            // GR3 d
                    return !text.ContainsAnyExcept('0', '1');
                case ScreenFieldCategory.NumericEdited:                                                      // GR3 c
                    return IsZero || Digits(text) >= FullDigits;
                case ScreenFieldCategory.Numeric:                                                            // GR3 c
                    return IsZero || Digits(text) >= FullDigits || !text.Contains(' ');
                default:                                                                                     // GR3 a and b
                    return text.Trim(' ').IsEmpty || (text[0] != ' ' && text[^1] != ' ');
            }
        }
    }

    private static int Digits(ReadOnlySpan<char> text)
    {
        int digits = 0;
        foreach (char character in text)
            if (char.IsAsciiDigit(character)) digits++;
        return digits;
    }

    /// <summary>The required termination condition is satisfied (§2023:13.18.47.3 GR3).</summary>
    public bool RequiredSatisfied =>
        Category is ScreenFieldCategory.Numeric or ScreenFieldCategory.NumericEdited or ScreenFieldCategory.Boolean
            ? !IsZero
            : !Text.AsSpan().Trim(' ').IsEmpty;
}

/// <summary>
/// The state machine of an ACCEPT screen statement (docs/rearchitecture/DESIGN-screen-facility.md section 4.4): it takes one key at a
/// time and changes the contents of the input fields and the cursor, or answers that the statement ends. It performs no input or
/// output. It works on characters alone: a numeric field holds its device form (row I4), which the operator edits as text, and
/// <c>consistent</c> (the field's number, its characters) is the argument rule of NUMVAL or NUMVAL-C that the transfer applies
/// (§2023:14.9.1.4 GR20), so the editor and the transfer cannot disagree.
/// </summary>
internal sealed class FieldEditor
{
    private readonly IReadOnlyList<EditorField> _fields;
    private readonly Func<int, string, bool> _consistent;
    private readonly char _decimalSeparator;
    private readonly char _groupingSeparator;
    private readonly string _currencySigns;

    // The first half of a surrogate pair, keyed and waiting for the second (a terminal delivers a pair as two keys); '\0' for none.
    private char _keyedHigh;

    /// <summary>The editor of the fields, in declaration order ("The order of fields is determined by the order of declaration of
    /// screen items in a screen description entry", §2023:9.2.1). The cursor stands at the start of the first field
    /// (§2023:14.9.1.4 GR18 a), in overtype mode.</summary>
    public FieldEditor(IReadOnlyList<EditorField> fields, Func<int, string, bool> consistent, bool decimalPointIsComma,
        string currencySigns)
    {
        ArgumentOutOfRangeException.ThrowIfZero(fields.Count);
        _fields = fields;
        _consistent = consistent;
        _decimalSeparator = decimalPointIsComma ? ',' : '.';
        _groupingSeparator = decimalPointIsComma ? '.' : ',';
        _currencySigns = currencySigns;
        Enter(0, 0);
    }

    /// <summary>The number of the current field.</summary>
    public int Current { get; private set; }

    /// <summary>The cursor's character position in the current field, from 0.</summary>
    public int Offset { get; private set; }

    /// <summary>Insert mode; overtype when false.</summary>
    public bool Insert { get; private set; }

    /// <summary>The CRT status of the termination (§2023:9.2.3); null while the statement runs.</summary>
    public string? CrtStatus { get; private set; }

    /// <summary>The cursor's line.</summary>
    public int CursorLine => _fields[Current].Line;

    /// <summary>The cursor's column.</summary>
    public int CursorColumn => _fields[Current].Column + Offset;

    /// <summary>Place the cursor where the cursor locator says. "If the cursor locator does not indicate a position within an input
    /// field, the cursor shall be positioned as if the CURSOR clause had not been specified" (§2023:14.9.1.4 GR18 b): it then
    /// stays at the start of the first field.</summary>
    public void PlaceCursor(int line, int column)
    {
        for (int i = 0; i < _fields.Count; i++)
        {
            EditorField field = _fields[i];
            if (field.Line != line || column < field.Column || column >= field.Column + field.Length) continue;
            _fields[Current].Entered = Current == i;
            Enter(i, field.StartOf(column - field.Column));
            return;
        }
    }

    /// <summary>Apply one key.</summary>
    public EditorAnswer Apply(TerminalKey key)
    {
        if (CrtStatus is not null) return EditorAnswer.Terminated;
        EditorField field = _fields[Current];
        if (key.Kind == TerminalKeyKind.Character) return Key(field, key.Character);
        _keyedHigh = '\0';   // half a character that no second half followed is no character
        switch (key.Kind)
        {
            // Left, Right, Backspace and Delete take a surrogate pair as the one character it is: the cursor never stands between
            // its halves, and a field never keeps one of them (row I11: the pair has two character positions).
            case TerminalKeyKind.Left:
                if (Offset > 0) { Offset = field.StartOf(Offset - 1); return EditorAnswer.Applied; }
                return Current > 0 ? Leave(Current - 1, atEnd: true) : EditorAnswer.Refused;
            case TerminalKeyKind.Right:
                if (Offset < field.LastStop) { Offset += field.UnitAt(Offset); return EditorAnswer.Applied; }
                return Current < _fields.Count - 1 ? Leave(Current + 1, atEnd: false) : EditorAnswer.Refused;
            case TerminalKeyKind.Home:
                Offset = 0;
                return EditorAnswer.Applied;
            case TerminalKeyKind.End:
                Offset = Math.Min(field.Content.AsSpan().TrimEnd(' ').Length, field.LastStop);
                return EditorAnswer.Applied;
            case TerminalKeyKind.Tab or TerminalKeyKind.Down:
                return Leave((Current + 1) % _fields.Count, atEnd: false);
            case TerminalKeyKind.BackTab or TerminalKeyKind.Up:
                return Leave((Current + _fields.Count - 1) % _fields.Count, atEnd: false);
            case TerminalKeyKind.Backspace:
                if (Offset == 0) return EditorAnswer.Refused;
                Offset = field.StartOf(Offset - 1);
                Remove(field);
                return EditorAnswer.Applied;
            case TerminalKeyKind.Delete:
                Remove(field);
                return EditorAnswer.Applied;
            case TerminalKeyKind.Insert:
                Insert = !Insert;
                return EditorAnswer.Applied;
            case TerminalKeyKind.Enter:
                return Terminate("0000", normal: true);
            case TerminalKeyKind.Function when key.Number is >= 1 and <= 24:
                return Terminate((1000 + key.Number).ToString(System.Globalization.CultureInfo.InvariantCulture), normal: false);
            case TerminalKeyKind.PageUp: return Terminate("2001", normal: false);
            case TerminalKeyKind.PageDown: return Terminate("2002", normal: false);
            case TerminalKeyKind.Escape: return Terminate("2005", normal: false);
            default: return EditorAnswer.Refused;
        }
    }

    /// <summary>The input ended before a terminator (rows I3 and I7): CRT status 8001 when a field holds inconsistent data, which
    /// then remains (§2023:14.9.1.4 GR21), else 9001.</summary>
    public void EndOfInput() => CrtStatus = AllConsistent() ? "9001" : "8001";

    /// <summary>The field holds data the operator entered that its PICTURE refuses (§2023:14.9.1.4 GR20). A field the operator
    /// did not change holds no entered data.</summary>
    public bool Inconsistent(int number) => _fields[number].Changed && !_consistent(number, _fields[number].Text);

    /// <summary>A graphic character key. A character outside the basic plane arrives as the two halves of its surrogate pair: the
    /// first waits for the second, and the pair is entered as one character of two character positions.</summary>
    private EditorAnswer Key(EditorField field, char character)
    {
        char high = _keyedHigh;
        _keyedHigh = '\0';
        if (char.IsHighSurrogate(character))
        {
            _keyedHigh = character;
            return EditorAnswer.Applied;
        }
        if (char.IsLowSurrogate(character))
            return high != '\0' ? Type(field, [high, character]) : EditorAnswer.Refused;
        return Type(field, [character]);
    }

    /// <summary>Enter one character, of one or two character positions, at the cursor.</summary>
    private EditorAnswer Type(EditorField field, ReadOnlySpan<char> character)
    {
        char[] content = field.Content;
        int width = character.Length;
        // A pair needs both of its positions: it does not enter the last position of a field.
        if (!Admits(field.Category, character) || Offset + width > content.Length) return EditorAnswer.Refused;
        if (Insert)
        {
            Array.Copy(content, Offset, content, Offset + width, content.Length - Offset - width);
            // The characters at the right fall off; a pair that loses its second half goes whole.
            if (char.IsHighSurrogate(content[^1])) content[^1] = field.Fill;
        }
        else
        {
            // Overtype: a pair that loses its first half to the new character gives up the second.
            int end = Offset + width;
            if (end < content.Length && field.StartOf(end) != end) content[end] = field.Fill;
        }
        character.CopyTo(content.AsSpan(Offset));
        field.Changed = true;
        if (Offset + width < content.Length) { Offset += width; return EditorAnswer.Applied; }
        // Data entered the last character position. Without AUTO no rule moves the cursor (row U9).
        if ((field.Behavior & ScreenBehavior.Auto) == 0) return EditorAnswer.Applied;
        // §2023:13.18.3.3 GR4: the cursor moves to the next input field; GR5: with "no logical next field" the statement ends
        // with normal termination. The character stays where it was keyed when the movement is refused.
        return Current < _fields.Count - 1 ? Leave(Current + 1, atEnd: false) : Terminate("0000", normal: true);
    }

    /// <summary>The characters a category admits. A numeric field takes what an argument of NUMVAL holds (§2023:15.67.3 AR1), a
    /// numeric-edited one what an argument of NUMVAL-C holds: the grouping separator and the currency signs as well.</summary>
    private bool Admits(ScreenFieldCategory category, ReadOnlySpan<char> character)
    {
        if (Rune.DecodeFromUtf16(character, out Rune rune, out _) != OperationStatus.Done || Rune.IsControl(rune)) return false;
        char unit = character[0];
        return category switch
        {
            ScreenFieldCategory.Alphabetic => unit == ' ' || Rune.IsLetter(rune),
            ScreenFieldCategory.Boolean => unit is '0' or '1',
            ScreenFieldCategory.Numeric => NumvalCharacter(unit),
            ScreenFieldCategory.NumericEdited => NumvalCharacter(unit) || unit == _groupingSeparator
                || _currencySigns.Contains(unit, StringComparison.Ordinal),
            _ => true,
        };
    }

    private bool NumvalCharacter(char character) =>
        char.IsAsciiDigit(character) || character == _decimalSeparator
        || character is ' ' or '+' or '-' or 'C' or 'R' or 'D' or 'B' or 'c' or 'r' or 'd' or 'b';

    /// <summary>Remove the character at the cursor, both halves of a surrogate pair: the rest of the field moves left and the fill
    /// enters at the right.</summary>
    private void Remove(EditorField field)
    {
        if (field.Length == 0) return;
        int width = field.UnitAt(Offset);
        Array.Copy(field.Content, Offset + width, field.Content, Offset, field.Length - Offset - width);
        field.Content.AsSpan(field.Length - width).Fill(field.Fill);
        field.Changed = true;
    }

    /// <summary>Move the cursor to another field. REQUIRED rejects "any other cursor-moving keystrokes that would cause the cursor to
    /// move to another screen item unless the required termination condition is satisfied" (§2023:13.18.47.3 GR3), and the entered
    /// data is verified when the cursor is about to leave its field (row I2).</summary>
    private EditorAnswer Leave(int target, bool atEnd)
    {
        if (target == Current)
        {
            Offset = 0;
            return EditorAnswer.Applied;
        }
        EditorField field = _fields[Current];
        if ((field.Behavior & ScreenBehavior.Required) != 0 && !field.RequiredSatisfied) return EditorAnswer.Refused;
        if (Inconsistent(Current)) return EditorAnswer.Refused;
        Enter(target, atEnd ? _fields[target].LastStop : 0);
        return EditorAnswer.Applied;
    }

    private void Enter(int number, int offset)
    {
        Current = number;
        Offset = offset;
        _fields[number].Entered = true;
    }

    /// <summary>End the statement. The normal termination key is rejected unless FULL and REQUIRED are satisfied for every field
    /// the cursor entered (§2023:13.18.26.3 GR2 and GR3, §2023:13.18.47.3 GR2 and GR3); a function key tests neither (GR5 of
    /// each). Both are refused while entered data is inconsistent (row I3).</summary>
    private EditorAnswer Terminate(string crtStatus, bool normal)
    {
        if (normal)
        {
            foreach (EditorField field in _fields)
            {
                if (!field.Entered) continue;
                if ((field.Behavior & ScreenBehavior.Full) != 0 && !field.FullSatisfied) return EditorAnswer.Refused;
                if ((field.Behavior & ScreenBehavior.Required) != 0 && !field.RequiredSatisfied) return EditorAnswer.Refused;
            }
        }
        if (!AllConsistent()) return EditorAnswer.Refused;
        CrtStatus = crtStatus;
        return EditorAnswer.Terminated;
    }

    private bool AllConsistent()
    {
        for (int i = 0; i < _fields.Count; i++)
            if (Inconsistent(i)) return false;
        return true;
    }
}
