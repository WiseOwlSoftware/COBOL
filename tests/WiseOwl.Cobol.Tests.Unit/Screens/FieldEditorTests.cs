// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Runtime.Screens.ScreenBehavior;
using static WiseOwl.Cobol.Runtime.Screens.ScreenFieldCategory;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The field editor of ACCEPT screen (docs/rearchitecture/DESIGN-screen-facility.md section 4.4): each rule is a list of keys and
/// the state they leave. The editor performs no input or output, so the tests need no terminal. Consistency is the argument rule
/// of NUMVAL that the transfer applies (ISO/IEC 1989:2023 §2023:14.9.1.4 GR20).
/// </summary>
public sealed class FieldEditorTests
{
    private static EditorField Field(int column, string content, ScreenFieldCategory category = Alphanumeric,
        ScreenBehavior behavior = None, int line = 1) => new(line, column, category, behavior | Input, content);

    /// <summary>The program's answer for a field: the argument rule of NUMVAL for a numeric field, and no rule for another.</summary>
    private static Func<int, string, bool> Consistency(EditorField[] fields) =>
        (field, text) => fields[field].Category != Numeric || CobolIntrinsics.TestNumval(text) == 0;

    /// <summary>Press the keys and answer the editor and what it said to the last key.</summary>
    private static (FieldEditor Editor, EditorAnswer Last) Press(string keys, params EditorField[] fields)
    {
        var editor = new FieldEditor(fields, Consistency(fields), decimalPointIsComma: false, currencySigns: "$");
        EditorAnswer last = EditorAnswer.Applied;
        foreach (TerminalKey key in ScriptedTerminal.Keys(keys)) last = editor.Apply(key);
        return (editor, last);
    }

    // §2023:14.9.1.4 GR18 a: "the initial cursor position during the execution of an ACCEPT screen statement is the start of the
    // first input field described within screen-name-1".
    [Fact]
    public void TheCursorStartsAtTheFirstInputField()
    {
        var (editor, _) = Press("", Field(10, "AAA", line: 4), Field(20, "BBB", line: 5));
        Assert.Equal((4, 10), (editor.CursorLine, editor.CursorColumn));
    }

    // §2023:14.9.1.4 GR18 b: the cursor locator places the cursor when it names a position within an input field; "If the cursor
    // locator does not indicate a position within an input field, the cursor shall be positioned as if the CURSOR clause had not
    // been specified".
    [Theory]
    [InlineData(5, 21, 5, 21)]
    [InlineData(5, 23, 4, 10)]   // one column after the second field
    [InlineData(9, 9, 4, 10)]
    public void TheCursorLocatorPlacesTheCursorOnlyWithinAnInputField(int line, int column, int expectedLine, int expectedColumn)
    {
        EditorField[] fields = [Field(10, "AAA", line: 4), Field(20, "BBB", line: 5)];
        var editor = new FieldEditor(fields, Consistency(fields), false, "$");
        editor.PlaceCursor(line, column);
        Assert.Equal((expectedLine, expectedColumn), (editor.CursorLine, editor.CursorColumn));
        Assert.Equal(expectedLine == 4, fields[0].Entered);
        Assert.Equal(expectedLine == 5, fields[1].Entered);
    }

    // Overtype is the initial mode: a character replaces the one at the cursor and the cursor moves right. At the last position
    // of a field without AUTO the character replaces the last position and the cursor stays (row U9).
    [Fact]
    public void ACharacterReplacesTheOneAtTheCursorAndTheCursorStaysAtTheLastPosition()
    {
        EditorField field = Field(1, "abc");
        var (editor, last) = Press("XYZW", field);
        Assert.Equal("XYW", field.Text);
        Assert.Equal(2, editor.Offset);
        Assert.Equal(EditorAnswer.Applied, last);
        Assert.True(field.Changed);
        Assert.Null(editor.CrtStatus);
    }

    // Insert toggles the mode: an inserted character moves the rest right and the last position falls off.
    [Fact]
    public void InsertModeMovesTheRestRight()
    {
        EditorField field = Field(1, "abcd");
        var (editor, _) = Press("{Insert}XY", field);
        Assert.Equal("XYab", field.Text);
        Assert.True(editor.Insert);
        EditorField again = Field(1, "abcd");
        Press("{Insert}{Insert}X", again);
        Assert.Equal("Xbcd", again.Text);
    }

    // §2023:13.18.3.3 GR4: AUTO moves the cursor "to the next input field declared for the screen item when the last character
    // of the input field whose definition contains this clause has data entered into it".
    [Fact]
    public void AutoMovesToTheNextInputFieldAfterTheLastCharacter()
    {
        EditorField first = Field(1, "  ", behavior: Auto), second = Field(10, "   ");
        var (editor, _) = Press("ABC", first, second);
        Assert.Equal("AB", first.Text);
        Assert.Equal("C  ", second.Text);
        Assert.Equal((1, 1), (editor.Current, editor.Offset));
        Assert.Null(editor.CrtStatus);
    }

    // §2023:13.18.3.3 GR5: with "no logical next field", data entered into the last character gives "successful completion with
    // normal termination"; §2023:9.2.3 item 1 gives it CRT status 0000.
    [Fact]
    public void AutoOnTheLastFieldTerminatesNormally()
    {
        EditorField first = Field(1, "  "), second = Field(10, "  ", behavior: Auto);
        var (editor, last) = Press("{Tab}AB", first, second);
        Assert.Equal(EditorAnswer.Terminated, last);
        Assert.Equal("0000", editor.CrtStatus);
        Assert.Equal("AB", second.Text);
    }

    // §2023:9.2.3 item 1: "Termination was achieved by the operator pressing the enter key": CRT status 0000. §2023:9.2.5: the
    // cursor locator gives "the position of the visible cursor at the time the operator presses the terminator key".
    [Fact]
    public void EnterTerminatesWithStatus0000AndTheCursorWhereItStood()
    {
        var (editor, last) = Press("AB{Enter}", Field(7, "     ", line: 3));
        Assert.Equal(EditorAnswer.Terminated, last);
        Assert.Equal("0000", editor.CrtStatus);
        Assert.Equal((3, 9), (editor.CursorLine, editor.CursorColumn));
    }

    // §2023:9.2.3 item 2: a function key gives 1xxx, "The number of the function key that was pressed is given by the numeric
    // value of xxx"; a context-dependent key gives 2xxx. Row I9 numbers them.
    [Theory]
    [InlineData("{F1}", "1001")]
    [InlineData("{F12}", "1012")]
    [InlineData("{F24}", "1024")]
    [InlineData("{PageUp}", "2001")]
    [InlineData("{PageDown}", "2002")]
    [InlineData("{Escape}", "2005")]
    public void AFunctionKeyTerminatesWithItsNumber(string key, string crtStatus)
    {
        var (editor, last) = Press(key, Field(1, "   "));
        Assert.Equal(EditorAnswer.Terminated, last);
        Assert.Equal(crtStatus, editor.CrtStatus);
    }

    [Theory]
    [InlineData("{F25}")]
    [InlineData("{F0}")]
    [InlineData("{Other}")]
    public void AKeyTheEditorDoesNotKnowIsRefused(string key)
    {
        var (editor, last) = Press(key, Field(1, "   "));
        Assert.Equal(EditorAnswer.Refused, last);
        Assert.Null(editor.CrtStatus);
    }

    // The key table (row I8): Left and Right move one position and cross to the neighbouring field at the field's edge; Home and
    // End; Tab and Down go to the next field and wrap; Shift+Tab and Up go to the previous field and wrap.
    [Theory]
    [InlineData("{Right}", 0, 1)]
    [InlineData("{Right}{Right}{Right}", 1, 0)]
    [InlineData("{Right}{Right}{Right}{Left}", 0, 2)]
    [InlineData("{Left}", 0, 0)]
    [InlineData("{Tab}", 1, 0)]
    [InlineData("{Down}", 1, 0)]
    [InlineData("{Tab}{Tab}", 0, 0)]
    [InlineData("{BackTab}", 1, 0)]
    [InlineData("{Up}", 1, 0)]
    [InlineData("{Tab}{Right}{BackTab}", 0, 0)]
    [InlineData("{End}", 0, 2)]
    [InlineData("{Tab}{End}", 1, 0)]
    [InlineData("{Right}{Right}{Home}", 0, 0)]
    [InlineData("{Tab}{Right}{Right}{Right}", 1, 2)]
    public void TheCursorKeysMoveAsTheKeyTableSays(string keys, int field, int offset)
    {
        var (editor, _) = Press(keys, Field(1, "ab "), Field(10, "   "));
        Assert.Equal((field, offset), (editor.Current, editor.Offset));
    }

    // Backspace removes the character before the cursor and Delete the one at it; the rest moves left and a space enters at the
    // right, for a boolean field a zero.
    [Theory]
    [InlineData("{Right}{Right}{Backspace}", Alphanumeric, "abcd", "acd ", 1)]
    [InlineData("{Right}{Delete}", Alphanumeric, "abcd", "acd ", 1)]
    [InlineData("{Delete}", ScreenFieldCategory.Boolean, "1011", "0110", 0)]
    [InlineData("{Right}{Right}{Delete}", Numeric, "  123", "  23 ", 2)]
    public void BackspaceAndDeleteRemoveACharacter(string keys, ScreenFieldCategory category, string before, string after, int offset)
    {
        EditorField field = Field(1, before, category);
        var (editor, last) = Press(keys, field);
        Assert.Equal(after, field.Text);
        Assert.Equal(offset, editor.Offset);
        Assert.Equal(EditorAnswer.Applied, last);
        Assert.True(field.Changed);
    }

    [Fact]
    public void BackspaceAtTheFirstPositionIsRefused()
    {
        EditorField field = Field(1, "abc");
        var (_, last) = Press("{Backspace}", field);
        Assert.Equal(EditorAnswer.Refused, last);
        Assert.False(field.Changed);
    }

    // The characters a category admits: a numeric field those of an argument of NUMVAL (§2023:15.67.3 AR1), a numeric-edited
    // field also the grouping separator and the currency sign of NUMVAL-C, an alphabetic field letters and the space, a boolean
    // field 0 and 1.
    [Theory]
    [InlineData(Numeric, "7", true)]
    [InlineData(Numeric, "-", true)]
    [InlineData(Numeric, ".", true)]
    [InlineData(Numeric, " ", true)]
    [InlineData(Numeric, ",", false)]
    [InlineData(Numeric, "$", false)]
    [InlineData(Numeric, "X", false)]
    [InlineData(NumericEdited, ",", true)]
    [InlineData(NumericEdited, "$", true)]
    [InlineData(NumericEdited, "X", false)]
    [InlineData(Alphabetic, "x", true)]
    [InlineData(Alphabetic, " ", true)]
    [InlineData(Alphabetic, "1", false)]
    [InlineData(ScreenFieldCategory.Boolean, "1", true)]
    [InlineData(ScreenFieldCategory.Boolean, "2", false)]
    [InlineData(Alphanumeric, "#", true)]
    [InlineData(National, "é", true)]
    public void ACategoryAdmitsItsCharacters(ScreenFieldCategory category, string key, bool admitted)
    {
        EditorField field = Field(1, category is ScreenFieldCategory.Boolean or Numeric or NumericEdited ? "000" : "   ", category);
        var (_, last) = Press(key, field);
        Assert.Equal(admitted ? EditorAnswer.Applied : EditorAnswer.Refused, last);
        Assert.Equal(admitted, field.Changed);
    }

    // §2023:15.67.3 AR5: with DECIMAL-POINT IS COMMA "the character comma shall be used in argument-1 instead of the character
    // period to represent the decimal separator".
    [Fact]
    public void DecimalPointIsCommaExchangesTheSeparators()
    {
        EditorField field = Field(1, "    ", Numeric);
        var editor = new FieldEditor([field], Consistency([field]), decimalPointIsComma: true, currencySigns: "");
        Assert.Equal(EditorAnswer.Refused, editor.Apply(TerminalKey.Of('.')));
        Assert.Equal(EditorAnswer.Applied, editor.Apply(TerminalKey.Of(',')));
    }

    // §2023:13.18.47.3 GR3: REQUIRED rejects "the terminator keystroke and any other cursor-moving keystrokes that would cause
    // the cursor to move to another screen item unless the required termination condition is satisfied": at least one non-space
    // character, a nonzero value for a numeric or boolean item.
    [Theory]
    [InlineData(Alphanumeric, "   ", "{Enter}", false)]
    [InlineData(Alphanumeric, "   ", "{Tab}", false)]
    [InlineData(Alphanumeric, "   ", "{Down}", false)]
    [InlineData(Alphanumeric, "   ", "{BackTab}", false)]
    [InlineData(Alphanumeric, "   ", "{Right}{Right}{Right}", false)]
    [InlineData(Alphanumeric, "   ", "A{Tab}", true)]
    [InlineData(Alphanumeric, "   ", "A{Enter}", true)]
    [InlineData(Numeric, "000", "{Enter}", false)]
    [InlineData(Numeric, "000", "{Tab}", false)]
    [InlineData(Numeric, "000", "5{Enter}", true)]
    [InlineData(ScreenFieldCategory.Boolean, "00", "{Enter}", false)]
    [InlineData(ScreenFieldCategory.Boolean, "00", "1{Enter}", true)]
    public void RequiredRejectsTheTerminatorAndLeavingTheField(ScreenFieldCategory category, string content, string keys, bool allowed)
    {
        var (_, last) = Press(keys, Field(1, content, category, Required), Field(10, "   "));
        Assert.Equal(allowed, last != EditorAnswer.Refused);
    }

    // §2023:13.18.47.3 GR4: "the REQUIRED clause may be satisfied by the contents of the identifier or literal referenced in the
    // FROM or USING clause". GR2: it "has no effect until the cursor enters a screen item subject to the REQUIRED clause". GR5: it
    // "is not effective if a function key is used to terminate".
    [Fact]
    public void RequiredCountsTheInitialContentsAndOnlyAnEnteredFieldAndNoFunctionKey()
    {
        Assert.Equal("0000", Press("{Enter}", Field(1, "abc", behavior: Required)).Editor.CrtStatus);
        Assert.Equal("0000", Press("{Enter}", Field(1, "   "), Field(10, "   ", behavior: Required)).Editor.CrtStatus);
        Assert.Equal("1002", Press("{F2}", Field(1, "   ", behavior: Required)).Editor.CrtStatus);
    }

    // §2023:13.18.26.3 GR3: FULL rejects "the normal termination key unless that clause is satisfied": an alphanumeric item all
    // spaces or with non-space first and last positions; a numeric item zero or with no zero-suppressed digit position; a boolean
    // item holding only 0 and 1.
    [Theory]
    [InlineData(Alphanumeric, "    ", "", true)]
    [InlineData(Alphanumeric, "    ", "A", false)]
    [InlineData(Alphanumeric, "    ", "A{Right}{Right}Z", true)]
    [InlineData(Alphanumeric, "ab d", "", true)]
    [InlineData(Alphanumeric, " bcd", "", false)]
    [InlineData(Numeric, "0000", "", true)]
    [InlineData(Numeric, "  12", "", false)]
    [InlineData(Numeric, "0012", "", true)]
    [InlineData(NumericEdited, "  1.50", "", false)]
    [InlineData(NumericEdited, "**1.50", "", false)]
    [InlineData(NumericEdited, "$21.50", "", true)]
    [InlineData(NumericEdited, "   .00", "", true)]
    [InlineData(ScreenFieldCategory.Boolean, "0101", "", true)]
    public void FullRejectsTheNormalTerminationKeyUnlessSatisfied(ScreenFieldCategory category, string content, string keys, bool allowed)
    {
        var (editor, last) = Press(keys + "{Enter}", Field(1, content, category, Full));
        Assert.Equal(allowed ? EditorAnswer.Terminated : EditorAnswer.Refused, last);
        Assert.Equal(allowed ? "0000" : null, editor.CrtStatus);
    }

    // §2023:13.18.26.3 GR2: FULL is effective "provided the cursor enters the screen item at some time"; GR3 names only the
    // normal termination key, so the cursor may leave the field; GR5: it "shall not be effective if a function key is used".
    [Fact]
    public void FullActsOnlyOnAnEnteredFieldAndOnlyOnTheNormalTerminationKey()
    {
        Assert.Equal("0000", Press("{Enter}", Field(1, "   "), Field(10, " bc", behavior: Full)).Editor.CrtStatus);
        var (editor, last) = Press("{Tab}{Tab}", Field(1, "   "), Field(10, " bc", behavior: Full));
        Assert.Equal(EditorAnswer.Applied, last);
        Assert.Equal(0, editor.Current);
        Assert.Equal(EditorAnswer.Refused, editor.Apply(new TerminalKey(TerminalKeyKind.Enter)));
        Assert.Equal(EditorAnswer.Terminated, editor.Apply(TerminalKey.Function(3)));
        Assert.Equal("1003", editor.CrtStatus);
    }

    // §2023:13.18.26.3 GR6: "The specification of the FULL and REQUIRED clauses together requires that the field be entirely
    // filled before the normal termination key has any effect".
    [Theory]
    [InlineData("", false)]
    [InlineData("A", false)]
    [InlineData("ABC", true)]
    public void FullWithRequiredNeedsTheFieldEntirelyFilled(string keys, bool allowed)
    {
        var (_, last) = Press(keys + "{Enter}", Field(1, "   ", behavior: Full | Required));
        Assert.Equal(allowed ? EditorAnswer.Terminated : EditorAnswer.Refused, last);
    }

    // §2023:14.9.1.4 GR20: "If the screen item is numeric, the entered data shall be acceptable as an argument to the NUMVAL
    // function". Rows I2 and I3: the data is verified when the cursor is about to leave the field and at a terminator or function
    // key, and the key is refused until the data is consistent.
    [Theory]
    [InlineData("1-2{Enter}", false)]
    [InlineData("1-2{Tab}", false)]
    [InlineData("1-2{F1}", false)]
    [InlineData("1-2{Escape}", false)]
    [InlineData("1-2{Home} {Enter}", true)]    // " -2"
    [InlineData("-3{Enter}", true)]
    [InlineData("12.5{Tab}", true)]
    public void InconsistentNumericDataRefusesLeavingAndTerminating(string keys, bool allowed)
    {
        var (_, last) = Press(keys, Field(1, "     ", Numeric), Field(10, "   "));
        Assert.Equal(allowed, last != EditorAnswer.Refused);
    }

    // A field the operator did not change holds no entered data, so GR20 tests nothing: a field that shows asterisks (row I4)
    // does not stop the terminator.
    [Fact]
    public void AnUnchangedFieldIsNotVerified()
    {
        EditorField field = Field(1, "***", Numeric);
        var (editor, _) = Press("{Enter}", field);
        Assert.Equal("0000", editor.CrtStatus);
        Assert.False(field.Changed);
        Assert.False(editor.Inconsistent(0));
    }

    // AUTO does not move the cursor out of a field whose data is inconsistent: the character stays and the movement is refused.
    [Fact]
    public void AutoDoesNotLeaveAFieldWithInconsistentData()
    {
        EditorField field = Field(1, "  ", Numeric, Auto);
        var (editor, last) = Press("+-", field, Field(10, "   "));
        Assert.Equal(EditorAnswer.Refused, last);
        Assert.Equal("+-", field.Text);
        Assert.Equal((0, 1), (editor.Current, editor.Offset));
    }

    // Rows I3 and I7: when the input ends before a terminator the status is 9001; with inconsistent data in a field, which then
    // remains, it is 8001 (§2023:9.2.3 item 3 b: "inconsistent data was entered into a screen item and allowed to remain there").
    [Theory]
    [InlineData("12", "9001")]
    [InlineData("1-2", "8001")]
    public void TheEndOfTheInputTerminatesWith9001Or8001(string keys, string crtStatus)
    {
        var (editor, _) = Press(keys, Field(1, "     ", Numeric));
        editor.EndOfInput();
        Assert.Equal(crtStatus, editor.CrtStatus);
        Assert.Equal(crtStatus == "8001", editor.Inconsistent(0));
    }

    // Row U8: the positions beyond the end of the line take no key and stay part of the field's characters.
    [Fact]
    public void ThePositionsBeyondTheLineKeepTheirCharacters()
    {
        var field = new EditorField(1, 78, Alphanumeric, Input, "abc", "def");
        var (editor, _) = Press("XYZW", field);
        Assert.Equal("XYWdef", field.Text);
        Assert.Equal(2, editor.Offset);
    }

    // The cursor entering a field is what FULL and REQUIRED ask about; data the operator keys is what GR20 asks about.
    [Fact]
    public void EnteredAndChangedAreKeptPerField()
    {
        EditorField first = Field(1, "   "), second = Field(10, "   "), third = Field(20, "   ");
        Press("{Tab}X", first, second, third);
        Assert.Equal((true, false), (first.Entered, first.Changed));
        Assert.Equal((true, true), (second.Entered, second.Changed));
        Assert.Equal((false, false), (third.Entered, third.Changed));
    }
}
