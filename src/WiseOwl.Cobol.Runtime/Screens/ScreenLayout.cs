// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>The display attributes of a screen item: the attribute clauses of the screen description entry (ISO/IEC 1989:2023
/// §2023:13.18.6 BELL, §2023:13.18.9 BLINK, §2023:13.18.30 HIGHLIGHT, §2023:13.18.36 LOWLIGHT, §2023:13.18.48 REVERSE-VIDEO,
/// §2023:13.18.59 UNDERLINE), which are also the attributes SET names (§2023:14.9.39 format 6).</summary>
[Flags]
[GeneratedCodeCallable]
public enum ScreenAttributes
{
    /// <summary>No attribute.</summary>
    None = 0,
    /// <summary>BELL.</summary>
    Bell = 1,
    /// <summary>BLINK.</summary>
    Blink = 2,
    /// <summary>HIGHLIGHT.</summary>
    Highlight = 4,
    /// <summary>LOWLIGHT.</summary>
    Lowlight = 8,
    /// <summary>REVERSE-VIDEO.</summary>
    ReverseVideo = 16,
    /// <summary>UNDERLINE.</summary>
    Underline = 32,
}

/// <summary>What a screen item does in a statement: whether it is an output or an input item (§2023:13.18.25.4 GR1,
/// §2023:13.18.56.4 GR1), its input clauses, and its clearing clauses.</summary>
[Flags]
[GeneratedCodeCallable]
public enum ScreenBehavior
{
    /// <summary>Neither input nor output.</summary>
    None = 0,
    /// <summary>FROM, USING or VALUE.</summary>
    Output = 1,
    /// <summary>TO or USING.</summary>
    Input = 2,
    /// <summary>AUTO (§2023:13.18.3).</summary>
    Auto = 4,
    /// <summary>FULL (§2023:13.18.26), already withheld from an item with JUSTIFIED (GR1).</summary>
    Full = 8,
    /// <summary>REQUIRED (§2023:13.18.47).</summary>
    Required = 16,
    /// <summary>SECURE (§2023:13.18.50).</summary>
    Secure = 32,
    /// <summary>BLANK LINE (§2023:13.18.7).</summary>
    BlankLine = 64,
    /// <summary>BLANK SCREEN.</summary>
    BlankScreen = 128,
    /// <summary>ERASE EOL (§2023:13.18.21).</summary>
    EraseLine = 256,
    /// <summary>ERASE EOS.</summary>
    EraseScreen = 512,
}

/// <summary>The category that decides which characters the operator may key and when a field is consistent (§2023:14.9.1.4 GR20).</summary>
[GeneratedCodeCallable]
public enum ScreenFieldCategory
{
    /// <summary>Alphanumeric or alphanumeric-edited.</summary>
    Alphanumeric,
    /// <summary>Alphabetic.</summary>
    Alphabetic,
    /// <summary>National or national-edited.</summary>
    National,
    /// <summary>Boolean.</summary>
    Boolean,
    /// <summary>Numeric: the entered data is an argument of NUMVAL.</summary>
    Numeric,
    /// <summary>Numeric-edited: the entered data is an argument of NUMVAL-C.</summary>
    NumericEdited,
}

/// <summary>How one LINE or COLUMN clause places its item (§2023:13.18.35.4 GR10 to GR13, §2023:13.18.14.4 GR13 to GR17).</summary>
[GeneratedCodeCallable]
public enum ScreenPositionKind
{
    /// <summary>The clause is not written: the default rule applies.</summary>
    Absent,
    /// <summary>Relative to the start of the screen record.</summary>
    Absolute,
    /// <summary>PLUS: after the end of the preceding item.</summary>
    Plus,
    /// <summary>MINUS.</summary>
    Minus,
}

/// <summary>One LINE or COLUMN clause, or one color clause: a constant, or the index of an identifier operand that the engine asks
/// the program for when a statement needs it. The default value is a clause that is not written.</summary>
[GeneratedCodeCallable]
public readonly record struct ScreenOperand
{
    /// <summary>A written clause; <paramref name="operand"/> is the operand index, or -1 for the constant.</summary>
    /// <param name="kind">How the value gives a position: as an absolute one, or relative to the one before.</param>
    /// <param name="constant">The value when the clause has a literal, else 0.</param>
    /// <param name="operand">The index of the identifier operand, or -1 for a literal.</param>
    [GeneratedCodeCallable]
    public ScreenOperand(ScreenPositionKind kind, long constant, int operand)
    {
        Kind = kind;
        Constant = constant;
        Operand = operand;
    }

    /// <summary>The kind; a color clause that is written is <see cref="ScreenPositionKind.Absolute"/>.</summary>
    public ScreenPositionKind Kind { get; }

    /// <summary>The integer, when <see cref="Operand"/> is negative.</summary>
    public long Constant { get; }

    /// <summary>The operand index for the program's operand callback, or -1.</summary>
    public int Operand { get; }
}

/// <summary>
/// One entry of a screen record's layout, in declaration order, groups included (a group's LINE and COLUMN set the running position
/// once: docs/conformance, D-SCREEN-GROUP-POSITION). Immutable: SET ATTRIBUTE changes the record's
/// <see cref="ScreenAttributeSettings"/>, not this.
/// </summary>
[GeneratedCodeCallable]
public sealed class ScreenFieldSpec
{
    /// <summary>One entry. <paramref name="parent"/> is the index of the containing entry, or -1; <paramref name="size"/> is the
    /// number of character positions, 0 for a group or an item without data; <paramref name="fullDigits"/> is
    /// <see cref="FullDigits"/>; <paramref name="attributes"/>,
    /// <paramref name="foreground"/> and <paramref name="background"/> hold only what this entry itself writes, because the engine
    /// resolves their hierarchy (§2023:13.17.4 GR1 and GR2) after SET ATTRIBUTE; <paramref name="behavior"/> is already resolved
    /// through the hierarchy by the compiler; <paramref name="occurs"/> is the integer of the OCCURS clause this entry itself writes,
    /// or 0 when it writes none. An entry that writes the clause is one dimension of a table, <c>OCCURS 1 TIMES</c> too, and each
    /// of its occurrences has a number from 1.</summary>
    /// <param name="parent">The index of the group the entry belongs to, or -1 for the record itself.</param>
    /// <param name="isGroup">Whether the entry is a group.</param>
    /// <param name="size">The number of character positions of the field; 0 for a group and for an entry without
    /// data.</param>
    /// <param name="category">The category of the entry's data.</param>
    /// <param name="attributes">The attributes this entry itself specifies.</param>
    /// <param name="behavior">What the entry does in DISPLAY and in ACCEPT, clauses of its groups included.</param>
    /// <param name="line">The LINE clause of the entry.</param>
    /// <param name="column">The COLUMN clause of the entry.</param>
    /// <param name="foreground">The FOREGROUND-COLOR clause of the entry.</param>
    /// <param name="background">The BACKGROUND-COLOR clause of the entry.</param>
    /// <param name="occurs">The number of occurrences the entry's own OCCURS clause gives, or 0 without the clause.</param>
    /// <param name="fullDigits">The value of <see cref="FullDigits"/>.</param>
    [GeneratedCodeCallable]
    public ScreenFieldSpec(int parent, bool isGroup, int size, ScreenFieldCategory category, ScreenAttributes attributes,
        ScreenBehavior behavior, ScreenOperand line, ScreenOperand column, ScreenOperand foreground, ScreenOperand background,
        int occurs, int fullDigits = 0)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(fullDigits);
        Parent = parent;
        IsGroup = isGroup;
        Size = size;
        FullDigits = fullDigits;
        Category = category;
        Attributes = attributes;
        Behavior = behavior;
        Line = line;
        Column = column;
        Foreground = foreground;
        Background = background;
        ArgumentOutOfRangeException.ThrowIfNegative(occurs);
        Occurs = occurs;
    }

    /// <summary>The containing entry's index, or -1.</summary>
    public int Parent { get; }

    /// <summary>A group entry.</summary>
    public bool IsGroup { get; }

    /// <summary>Character positions.</summary>
    public int Size { get; }

    /// <summary>For a numeric or numeric-edited item, the number of character positions of its PICTURE that hold a digit character
    /// when zero suppression takes effect in none of them: every digit position (<c>9</c>, <c>Z</c>, <c>*</c>, and all but the
    /// first symbol of a floating insertion string) on both sides of the decimal point, and every <c>0</c> insertion position.
    /// <c>-9(3)</c> has 3, <c>99B99</c> 4, <c>ZZ9.99</c> and <c>$$$9.99</c> 5, <c>ZZ00</c> 4, <c>S9(3)V99</c> 5. 0 for every
    /// other entry. The FULL clause is tested with it (§2023:13.18.26.3 GR3 c): a digit position in which zero suppression has
    /// taken effect shows no digit, so a number that shows fewer digits than this is not full.</summary>
    public int FullDigits { get; }

    /// <summary>The category.</summary>
    public ScreenFieldCategory Category { get; }

    /// <summary>The attributes this entry writes.</summary>
    public ScreenAttributes Attributes { get; }

    /// <summary>The behavior, resolved.</summary>
    public ScreenBehavior Behavior { get; }

    /// <summary>LINE.</summary>
    public ScreenOperand Line { get; }

    /// <summary>COLUMN.</summary>
    public ScreenOperand Column { get; }

    /// <summary>FOREGROUND-COLOR as this entry writes it.</summary>
    public ScreenOperand Foreground { get; }

    /// <summary>BACKGROUND-COLOR as this entry writes it.</summary>
    public ScreenOperand Background { get; }

    /// <summary>The integer of the entry's own OCCURS clause, or 0 when the entry writes none.</summary>
    public int Occurs { get; }
}

/// <summary>The exception conditions that the events of one screen statement raise when checking enables them (§2023:14.9.1.4 GR25,
/// §2023:14.9.11.4 GR13 to GR19), and what the store of a screen record answers for one field. The engine does not know whether
/// checking is on.</summary>
[Flags]
[GeneratedCodeCallable]
public enum ScreenConditions
{
    /// <summary>None.</summary>
    None = 0,
    /// <summary>EC-SCREEN-FIELD-OVERLAP.</summary>
    FieldOverlap = 1,
    /// <summary>EC-SCREEN-ITEM-TRUNCATED.</summary>
    ItemTruncated = 2,
    /// <summary>EC-SCREEN-LINE-NUMBER.</summary>
    LineNumber = 4,
    /// <summary>EC-SCREEN-STARTING-COLUMN.</summary>
    StartingColumn = 8,
    /// <summary>EC-SCREEN-IMP.</summary>
    Implementor = 16,
    /// <summary>EC-DATA-INCOMPATIBLE.</summary>
    DataIncompatible = 32,
    /// <summary>EC-SIZE-TRUNCATION: the transfer of a numeric or numeric-edited field had a size error (§2023:14.9.1.4 GR22 a and
    /// b, §2023:14.7.5). The store of the record answers it, and only where checking for the condition is on.</summary>
    SizeTruncation = 64,
}

/// <summary>What a screen statement did.</summary>
[GeneratedCodeCallable]
public sealed class ScreenOutcome
{
    /// <summary>The outcome. <paramref name="first"/> is the condition detected first.</summary>
    /// <param name="crtStatus">The four characters of the CRT status.</param>
    /// <param name="conditions">All conditions that arose.</param>
    /// <param name="first">The condition that arose first.</param>
    /// <param name="cursorLine">The line of the cursor at the end of an ACCEPT, from 1; 0 when no cursor position is
    /// stored.</param>
    /// <param name="cursorColumn">The column of the cursor at the end of an ACCEPT, from 1; 0 when no cursor position is
    /// stored.</param>
    public ScreenOutcome(string crtStatus, ScreenConditions conditions, ScreenConditions first, int cursorLine, int cursorColumn)
    {
        CrtStatus = crtStatus;
        Conditions = conditions;
        First = first;
        CursorLine = cursorLine;
        CursorColumn = cursorColumn;
    }

    /// <summary>The four characters of the CRT status (§2023:9.2.3); "0000" for DISPLAY.</summary>
    [GeneratedCodeCallable]
    public string CrtStatus { get; }

    /// <summary>Every condition whose event happened.</summary>
    [GeneratedCodeCallable]
    public ScreenConditions Conditions { get; }

    /// <summary>The condition detected first.</summary>
    [GeneratedCodeCallable]
    public ScreenConditions First { get; }

    /// <summary>The cursor's line at termination; 0 when the cursor locator is not to be stored.</summary>
    [GeneratedCodeCallable]
    public int CursorLine { get; }

    /// <summary>The cursor's column at termination.</summary>
    [GeneratedCodeCallable]
    public int CursorColumn { get; }
}
