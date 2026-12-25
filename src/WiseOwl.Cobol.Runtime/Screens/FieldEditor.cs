// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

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
    /// (docs/rearchitecture/DESIGN-screen-facility.md row U8).</summary>
    public EditorField(int line, int column, ScreenFieldCategory category, ScreenBehavior behavior, string content, string tail = "")
    {
        Line = line;
        Column = column;
        Category = category;
        Behavior = behavior;
        Content = content.ToCharArray();
        Tail = tail;
    }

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

    /// <summary>The number of positions the operator can key.</summary>
    public int Length => Content.Length;

    /// <summary>The cursor entered the field during this statement (§2023:13.18.26.3 GR2, §2023:13.18.47.3 GR2).</summary>
    public bool Entered { get; set; }

    /// <summary>The operator entered data in the field: the "entered data" of §2023:14.9.1.4 GR20.</summary>
    public bool Changed { get; set; }

    /// <summary>The characters of the whole field.</summary>
    public string Text => string.Concat(Content, Tail);

    /// <summary>The character that enters at the right when a character is removed: a boolean field holds only <c>0</c> and
    /// <c>1</c>; every other field takes a space, which the arguments of NUMVAL and NUMVAL-C admit after the number.</summary>
    public char Fill => Category == ScreenFieldCategory.Boolean ? '0' : ' ';

    private bool IsNumber => Category is ScreenFieldCategory.Numeric or ScreenFieldCategory.NumericEdited;

    /// <summary>The field's value is zero: no character position holds a digit other than zero.</summary>
    private bool IsZero => !Text.AsSpan().ContainsAnyInRange('1', '9');

    /// <summary>The FULL clause is satisfied (§2023:13.18.26.3 GR3). An alphabetic field is tested as an alphanumeric one. A number
    /// is tested on its characters: zero suppression has taken effect where a space or an asterisk stands.</summary>
    public bool FullSatisfied
    {
        get
        {
            string text = Text;
            if (Category == ScreenFieldCategory.Boolean) return !text.AsSpan().ContainsAnyExcept('0', '1');   // GR3 d
            if (IsNumber) return IsZero || !text.AsSpan().ContainsAny(' ', '*');                             // GR3 c
            return text.AsSpan().Trim(' ').IsEmpty || (text[0] != ' ' && text[^1] != ' ');                    // GR3 a and b
        }
    }

    /// <summary>The required termination condition is satisfied (§2023:13.18.47.3 GR3).</summary>
    public bool RequiredSatisfied => IsNumber || Category == ScreenFieldCategory.Boolean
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
            Enter(i, column - field.Column);
            return;
        }
    }

    /// <summary>Apply one key.</summary>
    public EditorAnswer Apply(TerminalKey key)
    {
        if (CrtStatus is not null) return EditorAnswer.Terminated;
        EditorField field = _fields[Current];
        switch (key.Kind)
        {
            case TerminalKeyKind.Character: return Key(field, key.Character);
            case TerminalKeyKind.Left:
                if (Offset > 0) { Offset--; return EditorAnswer.Applied; }
                return Current > 0 ? Leave(Current - 1, atEnd: true) : EditorAnswer.Refused;
            case TerminalKeyKind.Right:
                if (Offset < field.Length - 1) { Offset++; return EditorAnswer.Applied; }
                return Current < _fields.Count - 1 ? Leave(Current + 1, atEnd: false) : EditorAnswer.Refused;
            case TerminalKeyKind.Home:
                Offset = 0;
                return EditorAnswer.Applied;
            case TerminalKeyKind.End:
                Offset = Math.Min(field.Content.AsSpan().TrimEnd(' ').Length, field.Length - 1);
                return EditorAnswer.Applied;
            case TerminalKeyKind.Tab or TerminalKeyKind.Down:
                return Leave((Current + 1) % _fields.Count, atEnd: false);
            case TerminalKeyKind.BackTab or TerminalKeyKind.Up:
                return Leave((Current + _fields.Count - 1) % _fields.Count, atEnd: false);
            case TerminalKeyKind.Backspace:
                if (Offset == 0) return EditorAnswer.Refused;
                Offset--;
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

    private EditorAnswer Key(EditorField field, char character)
    {
        if (!Admits(field.Category, character)) return EditorAnswer.Refused;
        if (Insert) Array.Copy(field.Content, Offset, field.Content, Offset + 1, field.Length - Offset - 1);
        field.Content[Offset] = character;
        field.Changed = true;
        if (Offset < field.Length - 1) { Offset++; return EditorAnswer.Applied; }
        // Data entered the last character position. Without AUTO no rule moves the cursor (row U9).
        if ((field.Behavior & ScreenBehavior.Auto) == 0) return EditorAnswer.Applied;
        // §2023:13.18.3.3 GR4: the cursor moves to the next input field; GR5: with "no logical next field" the statement ends
        // with normal termination. The character stays where it was keyed when the movement is refused.
        return Current < _fields.Count - 1 ? Leave(Current + 1, atEnd: false) : Terminate("0000", normal: true);
    }

    /// <summary>The characters a category admits. A numeric field takes what an argument of NUMVAL holds (§2023:15.67.3 AR1), a
    /// numeric-edited one what an argument of NUMVAL-C holds: the grouping separator and the currency signs as well.</summary>
    private bool Admits(ScreenFieldCategory category, char character)
    {
        if (char.IsControl(character)) return false;
        return category switch
        {
            ScreenFieldCategory.Alphabetic => character == ' ' || char.IsLetter(character),
            ScreenFieldCategory.Boolean => character is '0' or '1',
            ScreenFieldCategory.Numeric => NumvalCharacter(character),
            ScreenFieldCategory.NumericEdited => NumvalCharacter(character) || character == _groupingSeparator
                || _currencySigns.Contains(character, StringComparison.Ordinal),
            _ => true,
        };
    }

    private bool NumvalCharacter(char character) =>
        char.IsAsciiDigit(character) || character == _decimalSeparator
        || character is ' ' or '+' or '-' or 'C' or 'R' or 'D' or 'B' or 'c' or 'r' or 'd' or 'b';

    /// <summary>Remove the character at the cursor: the rest of the field moves left and the fill enters at the right.</summary>
    private void Remove(EditorField field)
    {
        Array.Copy(field.Content, Offset + 1, field.Content, Offset, field.Length - Offset - 1);
        field.Content[^1] = field.Fill;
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
        Enter(target, atEnd ? _fields[target].Length - 1 : 0);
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
