// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Runtime.Screens.ScreenBehavior;
using static WiseOwl.Cobol.Runtime.Screens.ScreenFieldCategory;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The engine of a screen record over the scripted terminal (docs/rearchitecture/DESIGN-screen-facility.md sections 4.3 and 6.1): a
/// layout, the program's callbacks and a list of keys go in; the presented screens, the outcome and the transferred values come
/// out. The expected values are those of ISO/IEC 1989:2023 §2023:14.9.1.4 (ACCEPT), §2023:14.9.11.4 (DISPLAY), §2023:9.2.3 (CRT
/// status), §2023:9.2.5 (cursor locator) and the design's rows for what the standard leaves to the implementor.
/// </summary>
public sealed class CobolScreenTests
{
    private static ScreenOperand At(long number) => new(ScreenPositionKind.Absolute, number, -1);

    private static ScreenOperand Operand(int index) => new(ScreenPositionKind.Absolute, 0, index);

    private static ScreenFieldSpec Group(int parent = -1, ScreenBehavior behavior = None, ScreenAttributes attributes = default,
        ScreenOperand foreground = default, ScreenOperand background = default, int occurs = 0) =>
        new(parent, isGroup: true, 0, Alphanumeric, attributes, behavior, default, default, foreground, background, occurs);

    private static ScreenFieldSpec Item(int line, int column, int size, ScreenBehavior behavior, ScreenFieldCategory category = Alphanumeric,
        ScreenAttributes attributes = default, ScreenOperand foreground = default, ScreenOperand background = default, int parent = 0,
        int fullDigits = 0) =>
        new(parent, isGroup: false, size, category, attributes, behavior, At(line), At(column), foreground, background, 0, fullDigits);

    /// <summary>The program of a test: the data its screen items load and store, in place of generated code.</summary>
    private sealed class Program
    {
        private readonly ScreenFieldSpec[] _layout;

        public Program(params ScreenFieldSpec[] layout)
            : this(new ScreenAttributeSettings(), layout)
        {
        }

        /// <summary>A program whose engine is built over <paramref name="attributes"/>: another activation of the source element
        /// that holds them.</summary>
        public Program(ScreenAttributeSettings attributes, params ScreenFieldSpec[] layout)
        {
            _layout = layout;
            Attributes = attributes;
            Engine = new CobolScreen(layout, attributes, Load, Store, Consistent, index => { OperandReads++; return Operands[index]; },
                item => NumericForms.TryGetValue(item, out string? form) ? form : _loaded, decimalPointIsComma: false,
                currencySigns: "$");
        }

        public CobolScreen Engine { get; }

        /// <summary>The items whose receiving item is too small for every value: their transfer has a size error under checking.</summary>
        public HashSet<int> SizeErrors { get; } = [];

        /// <summary>What SET ATTRIBUTE changed for the record.</summary>
        public ScreenAttributeSettings Attributes { get; }

        /// <summary>The device form each item loads, by item and occurrence numbers.</summary>
        public Dictionary<(int Item, int Occurrence1, int Occurrence2), string> Data { get; } = [];

        /// <summary>Every transfer, in order.</summary>
        public List<(int Item, int Occurrence1, int Occurrence2, string Text)> Stores { get; } = [];

        /// <summary>The numeric form of a numeric-edited item's value, by item.</summary>
        public Dictionary<int, string> NumericForms { get; } = [];

        public Dictionary<int, long> Operands { get; } = [];

        public int OperandReads { get; private set; }

        public int Loads { get; private set; }

        // §2023:14.9.1.4 GR13: an item with no source is filled with spaces, or zeros for a numeric or boolean item.
        private string Load(int item, int occurrence1, int occurrence2)
        {
            Loads++;
            return _loaded = Data.TryGetValue((item, occurrence1, occurrence2), out string? form) ? form : Fill(item);
        }

        private string _loaded = "";

        private string Fill(int item)
        {
            return new string(_layout[item].Category is Numeric or NumericEdited or ScreenFieldCategory.Boolean ? '0' : ' ', _layout[item].Size);
        }

        private ScreenConditions Store(int item, int occurrence1, int occurrence2, string text)
        {
            if (!Consistent(item, text)) return ScreenConditions.DataIncompatible;
            if (SizeErrors.Contains(item)) return ScreenConditions.SizeTruncation;
            Stores.Add((item, occurrence1, occurrence2, text));
            return ScreenConditions.None;
        }

        private bool Consistent(int item, string text) => _layout[item].Category switch
        {
            Numeric => NumvalFunctions.TestNumval(text) == 0,
            NumericEdited => NumvalFunctions.TestNumvalC(text, "$") == 0,
            _ => true,
        };
    }

    /// <summary>Run a statement in a run unit of its own whose terminal is <paramref name="terminal"/>.</summary>
    private static T Run<T>(ITerminal terminal, Func<T> statements)
    {
        T result = default!;
        RunUnit.Run(runUnit =>
        {
            runUnit.Terminal = terminal;
            result = statements();
        });
        return result;
    }

    // ── DISPLAY ─────────────────────────────────────────────────────────────────────────────

    // §2023:14.9.11.4 GR13: the output items are shown at their positions; an item with only TO is not an output item
    // (§2023:13.18.25.4 GR1) and is not shown. Design section 2.9: the bell does not sound without BELL.
    [Fact]
    public void DisplayShowsTheOutputItemsAtTheirPositions()
    {
        var program = new Program(Group(), Item(2, 5, 5, Output), Item(3, 1, 4, Input), Item(4, 10, 3, Output | Input));
        program.Data[(1, 0, 0)] = "HELLO";
        program.Data[(2, 0, 0)] = "XXXX";
        program.Data[(3, 0, 0)] = "abc";
        var terminal = new ScriptedTerminal(6, 20);
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Display(0, 1, 1));

        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal(ScreenConditions.None, outcome.Conditions);
        Assert.Equal((0, 0), (outcome.CursorLine, outcome.CursorColumn));
        Assert.Single(terminal.Presented);
        Assert.Equal(["", "    HELLO", "", "         abc", "", ""], Enumerable.Range(1, 6).Select(terminal.Last.Line));
        Assert.Equal(0, terminal.Bells);
        Assert.Empty(program.Stores);
        // Row U4: the cursor is left after the last character drawn.
        Assert.Equal((4, 13), (terminal.Last.CursorLine, terminal.Last.CursorColumn));
    }

    // §2023:14.9.11.4 GR14: "Each subordinate elementary screen item is located relative to the start of the containing screen
    // record", which the AT phrase places.
    [Fact]
    public void TheAtPhrasePlacesTheRecord()
    {
        var program = new Program(Group(), Item(1, 1, 2, Output));
        program.Data[(1, 0, 0)] = "AB";
        var terminal = new ScriptedTerminal(6, 20);
        Run(terminal, () => program.Engine.Display(0, 3, 7));
        Assert.Equal("AB", terminal.Last.Text(3, 7, 2));
    }

    // §2023:13.18.6.3 GR1: "The audio tone sounds once at the start of the execution of the DISPLAY screen statement regardless of
    // how many entries specify the clause".
    [Fact]
    public void TheBellSoundsOnceHoweverManyItemsHaveBell()
    {
        var program = new Program(Group(), Item(1, 1, 2, Output, attributes: ScreenAttributes.Bell),
            Item(2, 1, 2, Output, attributes: ScreenAttributes.Bell));
        var terminal = new ScriptedTerminal(6, 20);
        Run(terminal, () => program.Engine.Display(0, 1, 1));
        Assert.Equal(1, terminal.Bells);
        Assert.Equal(ScreenAttributes.None, terminal.Last[1, 1].Attributes);
    }

    // §2023:13.18.7.3 GR2: BLANK SCREEN clears the screen before the data is transferred; written on a group it acts once, so
    // every item of the group is shown. GR3 and GR4: with a color clause in the hierarchy it sets the screen's default colors.
    [Fact]
    public void BlankScreenOnAGroupClearsOnceAndSetsTheDefaultColors()
    {
        var first = new Program(Group(), Item(5, 1, 3, Output));
        first.Data[(1, 0, 0)] = "OLD";
        var second = new Program(Group(behavior: BlankScreen, foreground: At(7), background: At(1)),
            Item(1, 1, 1, Output), Item(2, 1, 1, Output));
        second.Data[(1, 0, 0)] = "A";
        second.Data[(2, 0, 0)] = "B";
        var terminal = new ScriptedTerminal(6, 20);
        Run(terminal, () =>
        {
            first.Engine.Display(0, 1, 1);
            return second.Engine.Display(0, 1, 1);
        });
        Assert.Equal("OLD", terminal.Presented[0].Line(5));
        Assert.Equal(["A", "B", "", "", "", ""], Enumerable.Range(1, 6).Select(terminal.Last.Line));
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, 7, 1), terminal.Last[6, 20]);
        Assert.Equal(new ScreenCell('A', ScreenAttributes.None, 7, 1), terminal.Last[1, 1]);
    }

    // §2023:14.9.11.4 GR13: the statement references "each elementary screen item that is subordinate to screen-name-1". A group
    // above the entry it names is not referenced, and §2023:13.18.7.3 has no rule that a group's BLANK reaches its items, so
    // the group's BLANK SCREEN does not run: DISPLAY of one item refreshes that item and leaves the rest of the screen. The
    // group's color clause belongs to the item whichever statement shows it (§2023:13.18.4.4 GR3).
    [Fact]
    public void ADisplayOfASubordinateItemDoesNotRunTheBlankScreenOfTheGroupAboveIt()
    {
        var program = new Program(Group(behavior: BlankScreen, background: At(1)), Item(1, 1, 5, Output), Item(2, 1, 5, Output));
        program.Data[(1, 0, 0)] = "TITLE";
        program.Data[(2, 0, 0)] = "VALUE";
        var terminal = new ScriptedTerminal(4, 10);
        Run(terminal, () =>
        {
            program.Engine.Display(0, 1, 1);
            program.Data[(2, 0, 0)] = "OTHER";
            return program.Engine.Display(2, 1, 1);
        });
        Assert.Equal(["TITLE", "VALUE", "", ""], Enumerable.Range(1, 4).Select(terminal.Presented[0].Line));
        Assert.Equal(["TITLE", "OTHER", "", ""], Enumerable.Range(1, 4).Select(terminal.Last.Line));
        Assert.Equal(new ScreenCell('O', ScreenAttributes.None, -1, 1), terminal.Last[2, 1]);
    }

    // The same for a hierarchy of two groups that both write BLANK SCREEN: a statement that names the item runs neither clause. A
    // statement that names the inner group runs the inner group's clause, which takes its color from the outer group, "a screen
    // item to which it is subordinate" (§2023:13.18.7.3 GR4).
    [Theory]
    [InlineData(0, "", 2)]
    [InlineData(1, "", 2)]
    [InlineData(2, "OLD", -1)]
    public void OnlyTheBlankScreenOfTheNamedEntryAndItsSubordinatesRuns(int named, string line1, int defaultForeground)
    {
        var background = new Program(Group(), Item(1, 1, 3, Output));
        background.Data[(1, 0, 0)] = "OLD";
        var program = new Program(Group(behavior: BlankScreen, foreground: At(2)), Group(parent: 0, behavior: BlankScreen),
            Item(2, 1, 3, Output, parent: 1));
        program.Data[(2, 0, 0)] = "NEW";
        var terminal = new ScriptedTerminal(4, 10);
        Run(terminal, () =>
        {
            background.Engine.Display(0, 1, 1);
            return program.Engine.Display(named, 1, 1);
        });
        Assert.Equal([line1, "NEW"], Enumerable.Range(1, 2).Select(terminal.Last.Line));
        Assert.Equal(defaultForeground, terminal.Last[4, 10].Foreground);
    }

    // §2023:13.18.7.3 GR1 and §2023:13.18.21.4 GR1 clear "before data is transferred to the screen item" that writes the clause: an
    // item the statement does not reference clears nothing.
    [Theory]
    [InlineData(BlankLine)]
    [InlineData(BlankScreen)]
    [InlineData(EraseLine)]
    [InlineData(EraseScreen)]
    public void AClearingClauseOfAnItemTheStatementDoesNotNameDoesNothing(ScreenBehavior clause)
    {
        var program = new Program(Group(), Item(1, 1, 3, Output | clause), Item(1, 5, 3, Output), Item(2, 1, 3, Output));
        program.Data[(1, 0, 0)] = "ONE";
        program.Data[(2, 0, 0)] = "TWO";
        program.Data[(3, 0, 0)] = "END";
        var terminal = new ScriptedTerminal(4, 10);
        Run(terminal, () =>
        {
            program.Engine.Display(0, 1, 1);
            program.Data[(2, 0, 0)] = "2ND";
            return program.Engine.Display(2, 1, 1);
        });
        Assert.Equal(["ONE 2ND", "END"], Enumerable.Range(1, 2).Select(terminal.Last.Line));
    }

    // §2023:8.6.4: "screen item attributes in a source element that is not an initial program are treated as static items": one
    // copy in the run unit, whichever activation shows the record. Two engines of one record over the same settings (two
    // activations of a recursive program, each with callbacks over its own data) see each other's SET ATTRIBUTE; an engine
    // over new settings has every attribute "as specified in the screen description entry" (§2023:14.6.2.3.2).
    [Fact]
    public void TheEnginesOfARecordShareItsAttributeSettings()
    {
        ScreenFieldSpec[] layout = [Group(), Item(1, 1, 2, Output)];
        var first = new Program(layout);
        var second = new Program(first.Attributes, layout);
        var apart = new Program(layout);
        first.Data[(1, 0, 0)] = second.Data[(1, 0, 0)] = apart.Data[(1, 0, 0)] = "AB";
        var terminal = new ScriptedTerminal(4, 10);
        Run(terminal, () =>
        {
            first.Engine.SetAttribute(1, ScreenAttributes.Highlight, on: true);
            second.Engine.Display(0, 1, 1);
            return apart.Engine.Display(0, 2, 1);
        });
        Assert.Equal(ScreenAttributes.Highlight, terminal.Last[1, 1].Attributes);
        Assert.Equal(ScreenAttributes.None, terminal.Last[2, 1].Attributes);
    }

    // §2023:13.18.7.3 GR1: BLANK LINE clears "the entire line specified for the screen item"; §2023:13.18.21.4 GR1: ERASE clears
    // from the item's coordinates to the end of the line or of the screen; all before the item's data.
    [Theory]
    [InlineData(BlankLine, "    NEW", "zzzzzzzzzz")]
    [InlineData(EraseLine, "zzzzNEW", "zzzzzzzzzz")]
    [InlineData(EraseScreen, "zzzzNEW", "")]
    public void BlankLineAndEraseClearBeforeTheData(ScreenBehavior clause, string line2, string line3)
    {
        var background = new Program(Group(), Item(2, 1, 10, Output), Item(3, 1, 10, Output));
        background.Data[(1, 0, 0)] = background.Data[(2, 0, 0)] = "zzzzzzzzzz";
        var program = new Program(Group(), Item(2, 5, 3, Output | clause));
        program.Data[(1, 0, 0)] = "NEW";
        var terminal = new ScriptedTerminal(4, 10);
        Run(terminal, () =>
        {
            background.Engine.Display(0, 1, 1);
            return program.Engine.Display(0, 1, 1);
        });
        Assert.Equal(line2, terminal.Last.Line(2));
        Assert.Equal(line3, terminal.Last.Line(3));
    }

    // §2023:13.18.7.3 GR5 and §2023:13.18.21.4 GR2: BLANK and ERASE are "ignored during all phases of the execution of an ACCEPT
    // screen statement".
    [Fact]
    public void AcceptIgnoresBlankAndErase()
    {
        var background = new Program(Group(), Item(2, 1, 10, Output));
        background.Data[(1, 0, 0)] = "zzzzzzzzzz";
        var program = new Program(Group(behavior: BlankScreen), Item(2, 5, 3, Input | BlankLine | EraseScreen));
        var terminal = new ScriptedTerminal(4, 10, "{Enter}");
        Run(terminal, () =>
        {
            background.Engine.Display(0, 1, 1);
            return program.Engine.Accept(0, 1, 1, 0);
        });
        Assert.Equal("zzzz   zzz", terminal.Last.Line(2));
    }

    // The attributes and colors of an item are those of every character of it (design section 2.3); SET ATTRIBUTE changes them
    // for the next statement: "The latest settings of the attributes are used when screen-name-1 is referenced"
    // (§2023:14.9.39.4 GR11).
    [Fact]
    public void AnItemIsShownWithItsAttributesAndColorsAndSetAttributeChangesThem()
    {
        var program = new Program(Group(), Item(1, 1, 2, Output, attributes: ScreenAttributes.Underline, foreground: At(2),
            background: Operand(0)));
        program.Operands[0] = 4;
        var terminal = new ScriptedTerminal(2, 10);
        Run(terminal, () =>
        {
            program.Engine.Display(0, 1, 1);
            program.Engine.SetAttribute(1, ScreenAttributes.Blink, on: true);
            program.Engine.SetAttribute(1, ScreenAttributes.Underline, on: false);
            return program.Engine.Display(0, 1, 1);
        });
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.Underline, 2, 4), terminal.Presented[0][1, 2]);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.Blink, 2, 4), terminal.Presented[1][1, 2]);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, -1, -1), terminal.Presented[1][1, 3]);
    }

    // §2023:14.9.11.4 GR13: overlapping output items set EC-SCREEN-FIELD-OVERLAP to exist; the statement still shows every item,
    // the later over the earlier (design section 2.4 rule 5).
    [Fact]
    public void OverlappingOutputItemsSetFieldOverlapAndTheLaterShowsOverTheEarlier()
    {
        var program = new Program(Group(), Item(1, 1, 4, Output), Item(1, 3, 4, Output));
        program.Data[(1, 0, 0)] = "AAAA";
        program.Data[(2, 0, 0)] = "BBBB";
        var terminal = new ScriptedTerminal(2, 10);
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Display(0, 1, 1));
        Assert.Equal(ScreenConditions.FieldOverlap, outcome.Conditions);
        Assert.Equal(ScreenConditions.FieldOverlap, outcome.First);
        Assert.Equal("AABBBB", terminal.Last.Line(1));
    }

    // §2023:13.18.35.4 GR14: an item whose line is beyond the screen sets EC-SCREEN-LINE-NUMBER and takes no part. Row U7: the
    // first condition is the first detected, a placement condition before the overlap.
    [Fact]
    public void AnItemAtAnInvalidLineTakesNoPartAndItsConditionIsTheFirst()
    {
        var program = new Program(Group(), Item(9, 1, 2, Output), Item(1, 1, 4, Output), Item(1, 3, 4, Output));
        var terminal = new ScriptedTerminal(2, 10);
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Display(0, 1, 1));
        Assert.Equal(ScreenConditions.LineNumber | ScreenConditions.FieldOverlap, outcome.Conditions);
        Assert.Equal(ScreenConditions.LineNumber, outcome.First);
        Assert.Equal(2, program.Loads);
    }

    // Row I4: a numeric item's device form stands at the right of its field; leading zeros of the integer part are dropped only
    // as far as the form needs to fit; a form that still does not fit shows asterisks. Every other item shows its own characters.
    [Theory]
    [InlineData("00012", Numeric, 5, "00012")]
    [InlineData("0012.50", Numeric, 5, "12.50")]
    [InlineData("0012.50", Numeric, 6, "012.50")]
    [InlineData("-007", Numeric, 3, "-07")]
    [InlineData("-007", Numeric, 2, "-7")]
    [InlineData("-123", Numeric, 3, "***")]
    [InlineData("123.45", Numeric, 5, "*****")]
    [InlineData("0.50", Numeric, 3, ".50")]
    [InlineData("000", Numeric, 2, "00")]
    [InlineData(" 012", Numeric, 3, "012")]
    [InlineData("12", Numeric, 5, "   12")]
    [InlineData("AB ", Alphanumeric, 3, "AB ")]
    [InlineData("$1,234.50", NumericEdited, 9, "$1,234.50")]
    public void ADeviceFormIsFittedToTheFieldsPositions(string form, ScreenFieldCategory category, int size, string shown)
    {
        Assert.Equal(shown, CobolScreen.Fit(form, category, size, '.'));
    }

    // §2023:15.67.3 AR5: with DECIMAL-POINT IS COMMA the comma is the decimal separator of the argument of NUMVAL, so it ends the
    // integer part of a device form.
    [Theory]
    [InlineData("0012,50", ',', "12,50")]
    [InlineData("-0,5", ',', "-,5")]
    public void TheIntegerPartEndsAtTheProgramsDecimalSeparator(string form, char separator, string shown)
    {
        Assert.Equal(shown, CobolScreen.Fit(form, Numeric, shown.Length, separator));
    }

    // §2023:13.18.6.3 GR1: the tone sounds "when the screen item in which it is specified is processed during the execution of a
    // DISPLAY screen statement": not in an ACCEPT, and not for an item that takes no part (§2023:13.18.35.4 GR14).
    [Fact]
    public void TheBellDoesNotSoundInAcceptNorForAnItemThatTakesNoPart()
    {
        var program = new Program(Group(), Item(1, 1, 2, Input | Output, attributes: ScreenAttributes.Bell),
            Item(9, 1, 2, Output, attributes: ScreenAttributes.Bell));
        var terminal = new ScriptedTerminal(2, 10, "{Enter}");
        Run(terminal, () =>
        {
            program.Engine.Accept(0, 1, 1, 0);
            return program.Engine.Display(2, 1, 1);
        });
        Assert.Equal(0, terminal.Bells);
    }

    // ── ACCEPT ──────────────────────────────────────────────────────────────────────────────

    // §2023:14.9.1.4 GR13: the items show their initial values; GR22: at the terminator each input field is transferred to its
    // item; §2023:9.2.3 item 1: the enter key gives CRT status 0000; GR23: the cursor locator gives "the line and column position
    // of the cursor when the ACCEPT terminates".
    [Fact]
    public void AcceptShowsTheInitialValuesTransfersTheKeyedDataAndAnswersTheCursor()
    {
        var program = new Program(Group(), Item(1, 1, 5, Output), Item(2, 3, 4, Input), Item(3, 3, 6, Input | Output));
        program.Data[(1, 0, 0)] = "NAME:";
        program.Data[(3, 0, 0)] = "before";
        var terminal = new ScriptedTerminal(4, 20, "AB{Tab}xy{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));

        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal(ScreenConditions.None, outcome.Conditions);
        Assert.Equal((3, 5), (outcome.CursorLine, outcome.CursorColumn));
        Assert.Equal([(2, 0, 0, "AB  "), (3, 0, 0, "xyfore")], program.Stores);
        // The first presented screen is what the operator sees before a key: the initial values and the cursor at the first
        // input field (§2023:14.9.1.4 GR18 a), visible (§2023:9.2.4).
        PresentedScreen before = terminal.Presented[0];
        Assert.Equal(["NAME:", "", "  before", ""], Enumerable.Range(1, 4).Select(before.Line));
        Assert.Equal((2, 3, true), (before.CursorLine, before.CursorColumn, before.CursorVisible));
        Assert.Equal(["NAME:", "  AB", "  xyfore", ""], Enumerable.Range(1, 4).Select(terminal.Last.Line));
        Assert.Equal(0, terminal.KeysLeft);
    }

    // §2023:14.9.51.4 GR12: a successful WRITE "releases a logical record to the operating environment". The records that wait in
    // the areas of a sequential file go out before the run unit waits for its operator (docs/conformance/7/DOC-A.1-164.md): they
    // are in the file when the ACCEPT asks for its first key.
    [Fact]
    public void TheRecordsThatWaitAreInTheFileWhenTheOperatorIsAsked()
    {
        string directory = ScratchDirectory.Create("screen-accept-");
        try
        {
            string file = Path.Combine(directory, "F.DAT");
            var program = new Program(Group(), Item(1, 1, 3, Input));
            var keys = new Operator(() => new FileInfo(file).Length);
            ScreenOutcome outcome = Run(new StreamTerminal(keys, output: null, new TerminalSize(4, 20)), () =>
            {
                FileRegistry files = RunUnit.Current.Files;
                files.Registration.Register("F", file, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 85);
                files.OpenStatic("F", FileOpenMode.Output);
                Assert.Equal("00", files.WriteShared("F", TransferRecord.Undivided("R1"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
                Assert.Equal(0, new FileInfo(file).Length);   // the record waits: the case is the one the test is about
                return program.Engine.Accept(0, 1, 1, 0);
            });
            Assert.Equal("0000", outcome.CrtStatus);
            Assert.Equal(2, keys.AtTheFirstKey);
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    /// <summary>An operator who presses Enter, and what <paramref name="look"/> answered when the first key was asked for.</summary>
    private sealed class Operator(Func<long> look) : StringReader("\r")
    {
        public long? AtTheFirstKey { get; private set; }

        public override int Read()
        {
            AtTheFirstKey ??= look();
            return base.Read();
        }
    }

    // §2023:9.2.3 item 2 a: a function key gives 1xxx; §2023:14.9.1.4 GR22: the transfer occurs after "a terminator key or a
    // user-defined or context-dependent function key".
    [Fact]
    public void AFunctionKeyTerminatesAndTheFieldsAreTransferred()
    {
        var program = new Program(Group(), Item(1, 1, 3, Input));
        var terminal = new ScriptedTerminal(4, 20, "Q{F3}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("1003", outcome.CrtStatus);
        Assert.Equal([(1, 0, 0, "Q  ")], program.Stores);
        Assert.Equal((1, 2), (outcome.CursorLine, outcome.CursorColumn));
    }

    // §2023:14.9.1.4 GR22 a: "If the screen item is numeric, the data is transferred as though the following statement were
    // executed" (a COMPUTE), and §2023:14.7.5: "if the result of the arithmetic statement is a value further from zero than
    // permitted for the associated resultant data item, the EC-SIZE-TRUNCATION exception condition is set to exist". The
    // record's store answers that condition for the field. The statement has it among its conditions, the field is not
    // transferred and every other one is, and the CRT status and the cursor locator are those of the key that ended the
    // ACCEPT (§2023:9.2.3 gives a size error no status).
    [Theory]
    [InlineData("{Enter}", "0000")]
    [InlineData("{F3}", "1003")]
    [InlineData("{PageUp}", "2001")]
    public void ASizeErrorOfAFieldsTransferLeavesTheStatusOfTheKeyAndTransfersTheOtherFields(string terminator, string status)
    {
        var program = new Program(Group(), Item(1, 1, 3, Input, Numeric), Item(2, 1, 3, Input));
        program.SizeErrors.Add(1);
        var terminal = new ScriptedTerminal(4, 20, "12{Tab}AB" + terminator);
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal(status, outcome.CrtStatus);
        Assert.Equal((ScreenConditions.SizeTruncation, ScreenConditions.SizeTruncation), (outcome.Conditions, outcome.First));
        Assert.Equal([(2, 0, 0, "AB ")], program.Stores);
        Assert.Equal((2, 3), (outcome.CursorLine, outcome.CursorColumn));
    }

    // A size error in one field and inconsistent data in another (the input ended, row I3): both conditions, and the status is
    // 8001, the one of the two that makes the completion unsuccessful (§2023:14.9.1.4 GR21).
    [Fact]
    public void ASizeErrorBesideInconsistentDataGivesBothConditionsAndStatus8001()
    {
        var program = new Program(Group(), Item(1, 1, 3, Input, Numeric), Item(2, 1, 2, Input), Item(3, 1, 4, Input, Numeric));
        program.SizeErrors.Add(1);
        var terminal = new ScriptedTerminal(4, 20, "12{Tab}Z{Tab}1-2");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("8001", outcome.CrtStatus);
        Assert.Equal(ScreenConditions.SizeTruncation | ScreenConditions.DataIncompatible, outcome.Conditions);
        Assert.Equal(ScreenConditions.SizeTruncation, outcome.First);
        Assert.Equal([(2, 0, 0, "Z ")], program.Stores);
    }

    // Design section 2.8: a field the operator did not change transfers the whole device form of its value, also when its
    // positions cannot show that form (row I4); a changed numeric field transfers its characters, the argument of NUMVAL.
    [Fact]
    public void AnUnchangedFieldTransfersItsWholeDeviceFormAndAChangedOneItsCharacters()
    {
        var program = new Program(Group(), Item(1, 1, 5, Input | Output, Numeric), Item(2, 1, 5, Input | Output, Numeric));
        program.Data[(1, 0, 0)] = "123.45";
        program.Data[(2, 0, 0)] = "012.50";
        var terminal = new ScriptedTerminal(4, 20, "{Tab}-3   {Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal("*****", terminal.Presented[0].Line(1));
        Assert.Equal("12.50", terminal.Presented[0].Line(2));
        Assert.Equal([(1, 0, 0, "123.45"), (2, 0, 0, "-3   ")], program.Stores);
    }

    // Row I4: a numeric-edited field the operator did not change stands for the numeric form of its de-edited value, because
    // its edited characters need not be an argument of NUMVAL-C (§2023:14.9.1.4 GR22): a check-protected `**12.50` is not. A
    // changed field transfers its characters.
    [Fact]
    public void AnUnchangedNumericEditedFieldTransfersTheNumericFormOfItsValue()
    {
        var program = new Program(Group(), Item(1, 1, 7, Input | Output, NumericEdited), Item(2, 1, 7, Input | Output, NumericEdited));
        program.Data[(1, 0, 0)] = program.Data[(2, 0, 0)] = "**12.50";
        program.NumericForms[1] = program.NumericForms[2] = "12.50";
        var terminal = new ScriptedTerminal(4, 20, "{Tab}  {Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal("**12.50", terminal.Presented[0].Line(1));
        Assert.Equal([(1, 0, 0, "12.50"), (2, 0, 0, "  12.50")], program.Stores);
    }

    // §2023:13.18.26.3 GR3 c: a number is FULL when its value is zero or no digit position shows a suppressed zero. The item is
    // `-9(3) FULL USING N` with N = 123: its characters are a blank sign position and three digits, its PICTURE has three digit
    // positions (the layout's FullDigits), so Enter ends the statement; and GR4: the contents of the USING item satisfy the clause.
    [Fact]
    public void ABlankSignPositionDoesNotKeepANumericEditedFieldFromBeingFull()
    {
        var program = new Program(Group(), Item(1, 1, 4, Input | Output | Full, NumericEdited, fullDigits: 3));
        program.Data[(1, 0, 0)] = " 123";
        program.NumericForms[1] = "123";
        var terminal = new ScriptedTerminal(4, 20, "{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal(0, terminal.Bells);
        Assert.Equal([(1, 0, 0, "123")], program.Stores);
    }

    // The same item holding 12: zero suppression would not show the hundreds, the field shows two digits of three, and Enter is
    // refused until the operator keys the third.
    [Fact]
    public void AFullNumericEditedFieldThatShowsFewerDigitsThanItsPictureRefusesEnter()
    {
        var program = new Program(Group(), Item(1, 1, 4, Input | Output | Full, NumericEdited, fullDigits: 3));
        program.Data[(1, 0, 0)] = "  12";
        program.NumericForms[1] = "12";
        var terminal = new ScriptedTerminal(4, 20, "{Enter} 512{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal(1, terminal.Bells);
        Assert.Equal([(1, 0, 0, " 512")], program.Stores);
    }

    // Rows I11 and U8: a character of two positions that the end of the line cuts shows a space in its one visible position,
    // on a DISPLAY and in an ACCEPT, and the operator reaches neither half: the field is transferred with the pair whole.
    [Fact]
    public void ACharacterOfTwoPositionsCutByTheEndOfTheLineShowsASpaceAndStaysWhole()
    {
        var program = new Program(Group(), Item(1, 8, 5, Input | Output));
        program.Data[(1, 0, 0)] = "ab\uD83D\uDE00c";
        var terminal = new ScriptedTerminal(2, 10, "XYZ{Enter}");
        (ScreenOutcome display, ScreenOutcome accept) = Run(terminal,
            () => (program.Engine.Display(0, 1, 1), program.Engine.Accept(0, 1, 1, 0)));
        Assert.Equal(ScreenConditions.ItemTruncated, display.Conditions);
        Assert.Equal("       ab", terminal.Presented[0].Line(1));
        Assert.Equal(' ', terminal.Presented[0][1, 10].Character);
        Assert.Equal("0000", accept.CrtStatus);
        Assert.Equal("       XZ", terminal.Last.Line(1));
        Assert.Equal([(1, 0, 0, "XZ\uD83D\uDE00c")], program.Stores);
    }

    // Row I11: a character outside the basic plane has two character positions, and the keys take it whole. The operator keys
    // U+1F600 and Backspace in `PIC X(4) TO W`: the field is four spaces again, not half a character the MOVE cannot encode.
    [Fact]
    public void BackspaceAfterACharacterOfTwoPositionsLeavesNoHalfOfIt()
    {
        var program = new Program(Group(), Item(1, 1, 4, Input));
        var terminal = new ScriptedTerminal(4, 20, "\uD83D\uDE00{Backspace}{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal([(1, 0, 0, "    ")], program.Stores);
    }

    // §2023:9.2.3 item 3 a: CRT status 8000 when "no input screen item was located at a valid screen position". Row U5: the
    // cursor locator is not stored. No key is read.
    [Fact]
    public void NoInputItemAtAValidPositionGivesStatus8000()
    {
        var program = new Program(Group(), Item(1, 1, 3, Output), Item(9, 1, 3, Input));
        var terminal = new ScriptedTerminal(4, 20, "A{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("8000", outcome.CrtStatus);
        Assert.Equal(ScreenConditions.LineNumber, outcome.Conditions);
        Assert.Equal((0, 0), (outcome.CursorLine, outcome.CursorColumn));
        Assert.Equal(2, terminal.KeysLeft);
        Assert.Empty(program.Stores);
        Assert.Equal(0, program.Loads);
    }

    // Row I7: CRT status 9001 when the ACCEPT has no keyboard; EC-SCREEN-IMP. Nothing is transferred and the cursor locator is
    // not stored (row U5). A run unit with no terminal assigned has none (design section 5.2).
    [Fact]
    public void NoKeyboardGivesStatus9001()
    {
        var program = new Program(Group(), Item(1, 1, 3, Input | Output));
        program.Data[(1, 0, 0)] = "abc";
        var terminal = new ScriptedTerminal(4, 20, "A{Enter}", hasKeyboard: false);
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("9001", outcome.CrtStatus);
        Assert.Equal(ScreenConditions.Implementor, outcome.Conditions);
        Assert.Equal((0, 0), (outcome.CursorLine, outcome.CursorColumn));
        Assert.Empty(program.Stores);
        Assert.Equal("abc", terminal.Last.Line(1));

        ScreenOutcome embedded = default!;
        RunUnit.Run(runUnit =>
        {
            Assert.IsType<NoTerminal>(runUnit.Terminal);
            embedded = program.Engine.Accept(0, 1, 1, 0);
        });
        Assert.Equal("9001", embedded.CrtStatus);
    }

    // Rows I3 and I7: the input ends before a terminator. With consistent data the status is 9001; with inconsistent data in a
    // field it is 8001 and EC-DATA-INCOMPATIBLE exists, and "If consistent data was entered into one or more screen fields, these
    // fields are transferred ..., but the fields with inconsistent data are not transferred" (§2023:14.9.1.4 GR21).
    [Fact]
    public void TheEndOfTheInputGives9001Or8001AndTransfersTheConsistentFields()
    {
        var program = new Program(Group(), Item(1, 1, 3, Input), Item(2, 1, 4, Input, Numeric));
        var terminal = new ScriptedTerminal(4, 20, "AB{Tab}12");
        ScreenOutcome consistent = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("9001", consistent.CrtStatus);
        Assert.Equal(ScreenConditions.Implementor, consistent.Conditions);
        Assert.Equal((0, 0), (consistent.CursorLine, consistent.CursorColumn));
        Assert.Equal([(1, 0, 0, "AB "), (2, 0, 0, "1200")], program.Stores);

        program.Stores.Clear();
        terminal = new ScriptedTerminal(4, 20, "AB{Tab}1-2");
        ScreenOutcome inconsistent = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("8001", inconsistent.CrtStatus);
        Assert.Equal(ScreenConditions.DataIncompatible, inconsistent.Conditions);
        Assert.Equal([(1, 0, 0, "AB ")], program.Stores);
        // Row U5: after 8001 the cursor locator is stored as the cursor stood.
        Assert.Equal((2, 4), (inconsistent.CursorLine, inconsistent.CursorColumn));
    }

    // Row I3: with a keyboard, a key that would leave inconsistent data behind is refused and the bell sounds, until the data is
    // consistent.
    [Fact]
    public void ARefusedKeySoundsTheBell()
    {
        var program = new Program(Group(), Item(1, 1, 4, Input, Numeric));
        var terminal = new ScriptedTerminal(4, 20, "1-2{Enter}{Home} {Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal(1, terminal.Bells);
        Assert.Equal([(1, 0, 0, " -20")], program.Stores);
    }

    // §2023:14.9.1.4 GR18 b: the cursor starts where the cursor locator says, line then column in three digits each
    // (§2023:9.2.5), when that is a position within an input field; else at the first input field.
    [Theory]
    [InlineData(3005, 3, 5)]
    [InlineData(1001, 2, 3)]
    [InlineData(0, 2, 3)]
    public void TheCursorLocatorPlacesTheCursorAtTheStart(long locator, int line, int column)
    {
        var program = new Program(Group(), Item(1, 1, 5, Output), Item(2, 3, 4, Input), Item(3, 3, 6, Input));
        var terminal = new ScriptedTerminal(4, 20, "{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, locator));
        Assert.Equal((line, column), (terminal.Presented[0].CursorLine, terminal.Presented[0].CursorColumn));
        Assert.Equal((line, column), (outcome.CursorLine, outcome.CursorColumn));
    }

    // §2023:14.9.1.4 GR22: overlapping input items set EC-SCREEN-FIELD-OVERLAP to exist "and the result of the transfer of data
    // from the elementary screen items is defined by the implementor". Row I1: each field keeps its own content, every field is
    // transferred in declaration order, and the screen shows the later field over the earlier.
    [Fact]
    public void OverlappingInputItemsKeepTheirOwnContents()
    {
        var program = new Program(Group(), Item(1, 1, 4, Input), Item(1, 3, 4, Input | Output));
        program.Data[(2, 0, 0)] = "....";
        var terminal = new ScriptedTerminal(2, 10, "ABCD{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal(ScreenConditions.FieldOverlap, outcome.Conditions);
        Assert.Equal([(1, 0, 0, "ABCD"), (2, 0, 0, "....")], program.Stores);
        Assert.Equal("AB....", terminal.Last.Line(1));
    }

    // The later item shows over the earlier whatever their kinds: an output item declared after an input item that it overlaps
    // stays in front while the operator keys (design section 2.4 rule 5). Items of different kinds set no condition
    // (§2023:14.9.1.4 GR22 names the input items).
    [Fact]
    public void AnOutputItemDeclaredLaterStaysOverAnInputItemWhileTheOperatorKeys()
    {
        var program = new Program(Group(), Item(1, 1, 4, Input), Item(1, 3, 2, Output));
        program.Data[(2, 0, 0)] = "##";
        var terminal = new ScriptedTerminal(2, 10, "ABCD{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal(ScreenConditions.None, outcome.Conditions);
        Assert.All(terminal.Presented, screen => Assert.Equal("##", screen.Text(1, 3, 2)));
        Assert.Equal([(1, 0, 0, "ABCD")], program.Stores);
    }

    // §2023:13.18.50.3 GR3: with SECURE "any data keyed by the terminal operator will not be displayed", and for an item that
    // is also an output item the contents of its screen location "remain unchanged". Row I10: the cursor moves. The keyed data
    // is transferred.
    [Fact]
    public void ASecureFieldShowsNothingAndTransfersTheKeyedData()
    {
        var under = new Program(Group(), Item(1, 1, 6, Output));
        under.Data[(1, 0, 0)] = "~~~~~~";
        var program = new Program(Group(), Item(1, 1, 6, Input | Output | Secure));
        program.Data[(1, 0, 0)] = "secret";
        var terminal = new ScriptedTerminal(2, 10, "pw{Enter}");
        ScreenOutcome outcome = Run(terminal, () =>
        {
            under.Engine.Display(0, 1, 1);
            return program.Engine.Accept(0, 1, 1, 0);
        });
        Assert.All(terminal.Presented, screen => Assert.Equal("~~~~~~", screen.Line(1)));
        Assert.Equal([(1, 0, 0, "pwcret")], program.Stores);
        Assert.Equal((1, 3), (outcome.CursorLine, outcome.CursorColumn));
    }

    // §2023:13.18.14.4 GR19: an item that runs past the end of the line sets EC-SCREEN-ITEM-TRUNCATED and "the field is truncated
    // at the end of the line". Row U8: only the visible positions can be keyed and the whole field is transferred.
    [Fact]
    public void ATruncatedInputFieldTakesKeysInItsVisiblePositionsOnly()
    {
        var program = new Program(Group(), Item(1, 9, 5, Input | Output));
        program.Data[(1, 0, 0)] = "abcde";
        var terminal = new ScriptedTerminal(2, 10, "XYZ{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal(ScreenConditions.ItemTruncated, outcome.Conditions);
        Assert.Equal([(1, 0, 0, "XZcde")], program.Stores);
        Assert.Equal("        XZ", terminal.Last.Line(1));
    }

    // Row U6 (§2023:9.2.5: beyond 999 "the value of the cursor locator is undefined"): the cursor locator is not stored.
    [Fact]
    public void ACursorBeyondColumn999IsNotAnswered()
    {
        var program = new Program(Group(), Item(1, 1000, 3, Input));
        var terminal = new ScriptedTerminal(2, 1100, "A{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal((0, 0), (outcome.CursorLine, outcome.CursorColumn));
        Assert.Equal([(1, 0, 0, "A  ")], program.Stores);
    }

    // §2023:14.9.1.4 GR15: the operands "are evaluated once at the start of execution of the statement".
    [Fact]
    public void AnIdentifierOperandIsReadOnceInAStatement()
    {
        var program = new Program(Group(foreground: Operand(1)),
            new ScreenFieldSpec(0, false, 2, Alphanumeric, default, Output, Operand(0), At(1), default, default, 0),
            new ScreenFieldSpec(0, false, 2, Alphanumeric, default, Output, Operand(0), At(5), default, default, 0));
        program.Operands[0] = 2;
        program.Operands[1] = 6;
        var terminal = new ScriptedTerminal(4, 10);
        Run(terminal, () => program.Engine.Display(0, 1, 1));
        Assert.Equal(2, program.OperandReads);
        Assert.Equal(6, terminal.Last[2, 5].Foreground);
    }

    // The statement names one entry: its fields and those of its subordinates take part, at the places the whole record gives
    // them (design section 2.4 rule 1). The occurrence numbers of a field reach the program's callbacks (§2023:13.18.38.4 GR5).
    [Fact]
    public void AStatementOnASubordinateEntryUsesItsFieldsOnly()
    {
        var program = new Program(Group(),
            Item(1, 1, 2, Output),
            Group(parent: 0, occurs: 2),
            new ScreenFieldSpec(2, false, 2, Alphanumeric, default, Input | Output, new(ScreenPositionKind.Plus, 1, -1), At(4), default,
                default, 0),
            Item(4, 1, 2, Output));
        program.Data[(1, 0, 0)] = "AA";
        program.Data[(3, 1, 0)] = "o1";
        program.Data[(3, 2, 0)] = "o2";
        program.Data[(4, 0, 0)] = "ZZ";
        var terminal = new ScriptedTerminal(5, 10, "x{Tab}y{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(2, 1, 1, 0));
        Assert.Equal("0000", outcome.CrtStatus);
        Assert.Equal(["", "   x1", "   y2", "", ""], Enumerable.Range(1, 5).Select(terminal.Last.Line));
        Assert.Equal([(3, 1, 0, "x1"), (3, 2, 0, "y2")], program.Stores);
    }

    // ── The run unit's terminal ─────────────────────────────────────────────────────────────

    // Design section 4.2: the first screen statement of a run unit that has the terminal to itself puts it in screen mode, and
    // the run unit's end, normal or abnormal, takes it out. A run unit with no screen statement asks nothing of its terminal.
    [Fact]
    public void TheRunUnitEntersScreenModeAtItsFirstScreenStatementAndLeavesItAtItsEnd()
    {
        var program = new Program(Group(), Item(1, 1, 2, Output));
        var terminal = new ScriptedTerminal(2, 10);
        RunUnit.Run(runUnit =>
        {
            runUnit.Terminal = terminal;
            Assert.False(terminal.InScreenMode);
            program.Engine.Display(0, 1, 1);
            Assert.True(terminal.InScreenMode);
            program.Engine.Display(0, 1, 1);
        });
        Assert.False(terminal.InScreenMode);
        Assert.Equal(1, terminal.Left);

        Assert.Throws<InvalidOperationException>(() => RunUnit.Run(runUnit =>
        {
            runUnit.Terminal = terminal;
            program.Engine.Display(0, 1, 1);
            throw new InvalidOperationException("the run unit ends abnormally");
        }));
        Assert.False(terminal.InScreenMode);
        Assert.Equal(2, terminal.Left);

        RunUnit.Run(runUnit => runUnit.Terminal = terminal);
        Assert.Equal((2, 2), (terminal.Entered, terminal.Left));
    }

    // Design section 4.2: the terminal owns its screen and its screen mode. A run unit that another one starts has the same
    // terminal: it draws on the screen the operator sees, and its end takes nothing from the run unit that started it. The
    // terminal is entered once and left once, and is given the one screen throughout (the scripted terminal refuses another).
    [Fact]
    public void ARunUnitStartedByAnotherDrawsOnTheSameScreenAndItsEndLeavesTheTerminalInScreenMode()
    {
        var outer = new Program(Group(), Item(1, 1, 5, Output));
        outer.Data[(1, 0, 0)] = "OUTER";
        var inner = new Program(Group(), Item(2, 1, 5, Output));
        inner.Data[(1, 0, 0)] = "INNER";
        var terminal = new ScriptedTerminal(3, 10);
        RunUnit.Run(runUnit =>
        {
            runUnit.Terminal = terminal;
            outer.Engine.Display(0, 1, 1);
            RunUnit.Run(nested =>
            {
                Assert.Same(terminal, nested.Terminal);
                inner.Engine.Display(0, 1, 1);
            });
            Assert.True(terminal.InScreenMode);
            Assert.Equal(0, terminal.Left);
            outer.Data[(1, 0, 0)] = "AGAIN";
            outer.Engine.Display(0, 1, 1);
        });
        Assert.Equal((1, 1), (terminal.Entered, terminal.Left));
        Assert.Equal(["OUTER", "INNER", ""], Enumerable.Range(1, 3).Select(terminal.Presented[1].Line));
        Assert.Equal(["AGAIN", "INNER", ""], Enumerable.Range(1, 3).Select(terminal.Last.Line));
    }

    // The session ends with the last run unit that uses the screen. When the inner run unit is the only one that has shown a
    // screen, its end takes the terminal out of screen mode, and the outer one's first screen statement begins a new session
    // with a cleared screen.
    [Fact]
    public void TheLastRunUnitThatUsesTheScreenTakesTheTerminalOutOfScreenMode()
    {
        var outer = new Program(Group(), Item(1, 1, 5, Output));
        outer.Data[(1, 0, 0)] = "OUTER";
        var inner = new Program(Group(), Item(2, 1, 5, Output));
        inner.Data[(1, 0, 0)] = "INNER";
        var terminal = new ScriptedTerminal(3, 10);
        RunUnit.Run(runUnit =>
        {
            runUnit.Terminal = terminal;
            RunUnit.Run(_ => inner.Engine.Display(0, 1, 1));
            Assert.False(terminal.InScreenMode);
            Assert.Equal((1, 1), (terminal.Entered, terminal.Left));
            outer.Engine.Display(0, 1, 1);
        });
        Assert.Equal((2, 2), (terminal.Entered, terminal.Left));
        Assert.Equal(["", "INNER", ""], Enumerable.Range(1, 3).Select(terminal.Presented[0].Line));
        Assert.Equal(["OUTER", "", ""], Enumerable.Range(1, 3).Select(terminal.Last.Line));
    }

    // A run unit that was given no terminal has a NoTerminal of its own, so two such run units share no screen; one that another
    // starts has the terminal of the one that started it (the host configuration, as the clock).
    [Fact]
    public void EachRunUnitWithoutATerminalHasItsOwnAndAStartedOneInheritsIt()
    {
        var first = new RunUnit();
        var second = new RunUnit();
        Assert.IsType<NoTerminal>(first.Terminal);
        Assert.NotSame(first.Terminal, second.Terminal);
        RunUnit.Run(outer => RunUnit.Run(nested => Assert.Same(outer.Terminal, nested.Terminal)));
    }

    // Design section 4.1: every screen record draws on the one screen of the terminal. Row I12: the terminal's size is read at
    // the start of each statement.
    [Fact]
    public void TheScreenRecordsOfARunUnitShareOneScreenOfTheTerminalsSize()
    {
        var first = new Program(Group(), Item(1, 1, 2, Output));
        first.Data[(1, 0, 0)] = "AA";
        var second = new Program(Group(), Item(3, 1, 2, Output));
        second.Data[(1, 0, 0)] = "BB";
        var terminal = new ScriptedTerminal(2, 10);
        ScreenOutcome outcome = default!;
        Run(terminal, () =>
        {
            first.Engine.Display(0, 1, 1);
            outcome = second.Engine.Display(0, 1, 1);
            terminal.Size = new TerminalSize(4, 10);
            return second.Engine.Display(0, 1, 1);
        });
        Assert.Equal(ScreenConditions.LineNumber, outcome.Conditions);
        Assert.Equal(["AA", "", "BB", ""], Enumerable.Range(1, 4).Select(terminal.Last.Line));
    }

    // Design section 4.2: a host may assign another terminal. The screen belongs to the terminal: the run unit leaves the one it
    // was shown on, which leaves screen mode, and draws on the screen of the new one.
    [Fact]
    public void ARunUnitGivenAnotherTerminalDrawsOnThatTerminalsScreen()
    {
        var program = new Program(Group(), Item(1, 1, 2, Output));
        program.Data[(1, 0, 0)] = "AA";
        var first = new ScriptedTerminal(2, 10);
        var second = new ScriptedTerminal(2, 10);
        RunUnit.Run(runUnit =>
        {
            runUnit.Terminal = first;
            program.Engine.Display(0, 1, 1);
            runUnit.Terminal = second;
            program.Engine.Display(0, 2, 1);
            Assert.False(first.InScreenMode);
            Assert.True(second.InScreenMode);
        });
        Assert.Equal((1, 1), (first.Left, second.Left));
        Assert.Equal(["AA", ""], Enumerable.Range(1, 2).Select(first.Last.Line));
        Assert.Equal(["", "AA"], Enumerable.Range(1, 2).Select(second.Last.Line));
    }

    // Row I7: CRT status 9002 when the terminal could not be put in screen mode; EC-SCREEN-IMP. No key is read.
    [Fact]
    public void ATerminalThatCannotEnterScreenModeGivesStatus9002()
    {
        var program = new Program(Group(), Item(1, 1, 2, Input | Output));
        var terminal = new RefusingTerminal();
        (ScreenOutcome accept, ScreenOutcome display) = Run(terminal,
            () => (program.Engine.Accept(0, 1, 1, 0), program.Engine.Display(0, 1, 1)));
        Assert.Equal("9002", accept.CrtStatus);
        Assert.Equal(ScreenConditions.Implementor, accept.Conditions);
        Assert.Equal(ScreenConditions.Implementor, display.Conditions);
        Assert.Equal(0, terminal.Asked);
        Assert.Empty(program.Stores);
    }

    // Row I7: the device fails while a statement shows the screen (an IOException of Present: a closed pipe, a console that is
    // gone). The statement stops showing and EC-SCREEN-IMP is among its conditions; the terminal is taken out of screen mode once,
    // and the next screen statement asks it to enter again. Nothing escapes the statement as an exception.
    [Fact]
    public void ADisplayWhoseDeviceFailsHasTheImplementorConditionAndTheNextStatementEntersAgain()
    {
        var program = new Program(Group(), Item(1, 1, 2, Output));
        var terminal = new FailingTerminal(goodPresents: 1);
        ScreenOutcome first = default!, second = default!, third = default!;
        RunUnit.Run(runUnit =>
        {
            runUnit.Terminal = terminal;
            first = program.Engine.Display(0, 1, 1);
            second = program.Engine.Display(0, 1, 1);
            third = program.Engine.Display(0, 1, 1);
        });
        Assert.Equal(ScreenConditions.None, first.Conditions);
        Assert.Equal(("0000", ScreenConditions.Implementor), (second.CrtStatus, second.Conditions));
        Assert.Equal(("0000", ScreenConditions.Implementor), (third.CrtStatus, third.Conditions));
        Assert.Equal(["enter", "present", "present fails", "leave", "enter", "present fails", "leave"], terminal.Calls);
    }

    // The same during an ACCEPT: CRT status 9002, no key is read and nothing is transferred, because the operator saw nothing.
    [Fact]
    public void AnAcceptWhoseDeviceFailsGivesStatus9002AndTransfersNothing()
    {
        var program = new Program(Group(), Item(1, 1, 2, Input | Output));
        var terminal = new FailingTerminal(goodPresents: 0, "A{Enter}");
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal(("9002", ScreenConditions.Implementor), (outcome.CrtStatus, outcome.Conditions));
        Assert.Equal((0, 0), (outcome.CursorLine, outcome.CursorColumn));
        Assert.Empty(program.Stores);
        Assert.Equal(["enter", "present fails", "leave"], terminal.Calls);
    }

    // The device fails after the operator keyed a character: the bell of a refused key is the call that finds it out. The
    // statement ends with 9002 before the next key is read, and the keyed character is not transferred.
    [Fact]
    public void ADeviceThatFailsAtTheBellEndsTheAcceptBeforeTheNextKey()
    {
        var program = new Program(Group(), Item(1, 1, 2, Input | Output, Numeric));
        var terminal = new FailingTerminal(goodPresents: 9, "5x{Enter}") { BellFails = true };
        ScreenOutcome outcome = Run(terminal, () => program.Engine.Accept(0, 1, 1, 0));
        Assert.Equal(("9002", ScreenConditions.Implementor), (outcome.CrtStatus, outcome.Conditions));
        Assert.Empty(program.Stores);
        Assert.Equal(["enter", "present", "key", "present", "key", "bell fails", "leave"], terminal.Calls);
    }

    // The device fails once and works again (a console that was detached and attached). The terminal that enters screen mode
    // again shows nothing of the screen, so the next statement shows the whole of it and not only what changed since the last
    // good present: line 1, which no statement touched after it was first shown, is changed in every column again.
    [Fact]
    public void AfterADeviceFailureTheWholeScreenIsShownAgain()
    {
        var program = new Program(Group(), Item(1, 1, 2, Output), Item(2, 1, 2, Output));
        var terminal = new FailingTerminal(goodPresents: 1) { Recovers = true };
        ScreenOutcome failed = default!, shown = default!;
        RunUnit.Run(runUnit =>
        {
            runUnit.Terminal = terminal;
            program.Engine.Display(1, 1, 1);
            failed = program.Engine.Display(2, 1, 1);
            shown = program.Engine.Display(2, 1, 1);
        });
        Assert.Equal((ScreenConditions.Implementor, ScreenConditions.None), (failed.Conditions, shown.Conditions));
        Assert.Equal(["enter", "present", "present fails", "leave", "enter", "present", "leave"], terminal.Calls);
        Assert.Equal([(1, 20), (1, 20)], terminal.ChangedOfLine1);
    }

    /// <summary>A terminal whose device fails: its <paramref name="goodPresents"/> first presents succeed and every later one
    /// throws, as a closed pipe does; with <see cref="Recovers"/> only the next one does.</summary>
    private sealed class FailingTerminal(int goodPresents, string keys = "") : ITerminal
    {
        private readonly Queue<TerminalKey> _keys = new(ScriptedTerminal.Keys(keys));
        private int _presents;

        public List<string> Calls { get; } = [];

        public bool Recovers { get; init; }

        /// <summary>The first and the last changed column of line 1 at each present that succeeded; (0, 0) when none changed.</summary>
        public List<(int First, int Last)> ChangedOfLine1 { get; } = [];

        public bool BellFails { get; init; }

        public TerminalSize Size => new(4, 20);

        public bool HasKeyboard => true;

        public void EnterScreenMode(VirtualScreen screen) => Calls.Add("enter");

        public void Present(VirtualScreen screen)
        {
            int number = _presents++;
            if (number < goodPresents || (Recovers && number > goodPresents))
            {
                Calls.Add("present");
                screen.TryGetChanged(1, out int first, out int last);
                ChangedOfLine1.Add((first, last));
                screen.MarkPresented();
                return;
            }
            Calls.Add("present fails");
            throw new IOException("the pipe is closed");
        }

        public TerminalKey? ReadKey()
        {
            Calls.Add("key");
            return _keys.TryDequeue(out TerminalKey key) ? key : null;
        }

        public void Bell()
        {
            if (!BellFails)
            {
                Calls.Add("bell");
                return;
            }
            Calls.Add("bell fails");
            throw new IOException("the pipe is closed");
        }

        public void LeaveScreenMode() => Calls.Add("leave");
    }

    private sealed class RefusingTerminal : ITerminal
    {
        public int Asked { get; private set; }

        public TerminalSize Size => new(24, 80);

        public bool HasKeyboard => true;

        public void EnterScreenMode(VirtualScreen screen) => throw new IOException("the device refuses");

        public void Present(VirtualScreen screen) => Asked++;

        public TerminalKey? ReadKey()
        {
            Asked++;
            return null;
        }

        public void Bell() => Asked++;

        public void LeaveScreenMode() => Asked++;
    }
}
