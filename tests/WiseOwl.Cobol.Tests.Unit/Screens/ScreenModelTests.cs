// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.ScreenSection;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// What the binder makes of a screen record (docs/rearchitecture/DESIGN-screen-facility.md sections 2.2 to 2.6, 3.1 to 3.3): the
/// entry tree, each entry's layout row with the clause hierarchy resolved, the transfers of each elementary item, and the items a
/// qualified-screen-name names.
/// </summary>
public sealed class ScreenModelTests
{
    private static (BoundUnit[] Units, EditionContext Edition) Bind(string source, bool warnings = false)
    {
        string path = Path.Combine(ScratchDirectory.Create("screenmodel"), "SCRMODEL.cob");
        File.WriteAllText(path, source);
        try
        {
            var diagnostics = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) }).Parse(path, diagnostics).Tree;
            Assert.False(diagnostics.HasErrors, string.Join("\n", diagnostics.Diagnostics));
            var edition = new EditionContext(EditionInfo.Of(2023));
            var bound = new CompilationGroupBinder().Bind(tree!, edition);
            Assert.True(warnings ? !edition.HasErrors : edition.Diagnostics.Count == 0, string.Join("\n", edition.Diagnostics));
            return ([.. bound.Units], edition);
        }
        finally { ScratchDirectory.Remove(Path.GetDirectoryName(path)!); }
    }

    private static ScreenScope Screens(string data, string screen) => Bind($"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SCRMODEL.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
        {data}
               SCREEN SECTION.
        {screen}
               PROCEDURE DIVISION.
                   STOP RUN.
        """).Units[0].Data.Screens;

    /// <summary>The screen records of a program that may draw a warning (a numeric field too narrow for some value).</summary>
    private static ScreenScope ScreensWithWarnings(string data, string screen) => Bind($"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SCRMODEL.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
        {data}
               SCREEN SECTION.
        {screen}
               PROCEDURE DIVISION.
                   STOP RUN.
        """, warnings: true).Units[0].Data.Screens;

    private const string Data = """
               01 WS-A PIC X(5).
               01 WS-N PIC 9(3).
               01 WS-S PIC S9(3)V99.
               01 WS-AMT PIC 9(4)V99.
               01 WS-LINE PIC 99.
               01 WS-COLOR PIC 9.
               01 WS-T.
                 02 WS-ROW OCCURS 2 TIMES.
                   03 WS-CELL PIC X(4) OCCURS 3 TIMES.
        """;

    private static ScreenItemModel Item(ScreenScope scope, string name) => Assert.Single(ScreenNames.Resolve(scope, name, []));

    /// <summary>§2023:13.17.3 SR4 and SR6: an entry with subordinates is a group; "it is as if the FILLER format of the entry-name
    /// clause were specified" for an entry without a name (SR1). The entries stand in declaration order (§2023:9.2.1).</summary>
    [Fact]
    public void TheEntryTree_HasEachEntryInDeclarationOrderUnderItsGroup()
    {
        var scope = Screens(Data, """
               01 S1.
                 02 FILLER LINE 1 COLUMN 1 VALUE "TITLE".
                 02 G1 LINE 3.
                   03 F1 COLUMN 3 PIC X(5) USING WS-A.
                   03 COLUMN PLUS 2 PIC 9(3) TO WS-N.
                 02 F3 LINE PLUS 1 PIC X(5) FROM WS-A.
        """);
        var record = Assert.Single(scope.Declared);
        Assert.Equal("S1", record.Name);
        Assert.Equal(0, record.Ordinal);
        Assert.Equal(["S1", null, "G1", "F1", null, "F3"], record.Items.Select(i => i.Name));
        Assert.Equal([-1, 0, 0, 2, 2, 0], record.Items.Select(i => i.Spec.Parent));
        Assert.Equal([true, false, true, false, false, false], record.Items.Select(i => i.Spec.IsGroup));
        Assert.Equal([0, 1, 2, 3, 4, 5], record.Items.Select(i => i.Index));
    }

    /// <summary>The size is the PICTURE's character positions, and a VALUE literal implies 'PICTURE X(length)' (§2023:13.17.3
    /// SR10); the category is the PICTURE's.</summary>
    [Fact]
    public void AnElementaryItem_HasTheSizeAndCategoryOfItsPicture()
    {
        var scope = Screens(Data, """
               01 S1.
                 02 T1 LINE 1 VALUE "TITLE".
                 02 A1 LINE 2 PIC X(5) FROM WS-A.
                 02 N1 LINE 3 PIC 9(3) TO WS-N.
                 02 E1 LINE 4 PIC Z,ZZ9.99 FROM WS-AMT.
                 02 L1 LINE 5 PIC A(4) FROM WS-A.
                 02 B1 LINE 6 BELL.
        """);
        Assert.Equal((5, ScreenFieldCategory.Alphanumeric), (Item(scope, "T1").Spec.Size, Item(scope, "T1").Spec.Category));
        Assert.Equal((5, ScreenFieldCategory.Alphanumeric), (Item(scope, "A1").Spec.Size, Item(scope, "A1").Spec.Category));
        Assert.Equal((3, ScreenFieldCategory.Numeric), (Item(scope, "N1").Spec.Size, Item(scope, "N1").Spec.Category));
        Assert.Equal((8, ScreenFieldCategory.NumericEdited), (Item(scope, "E1").Spec.Size, Item(scope, "E1").Spec.Category));
        Assert.Equal((4, ScreenFieldCategory.Alphabetic), (Item(scope, "L1").Spec.Size, Item(scope, "L1").Spec.Category));
        Assert.Equal(0, Item(scope, "B1").Spec.Size);   // §2023:13.17.3 SR7 admits an item with a BELL clause alone
        Assert.Equal(ScreenAttributes.Bell, Item(scope, "B1").Spec.Attributes);
    }

    /// <summary>A national literal without a PICTURE and a USAGE clause implies 'PICTURE N(length)' (§2023:13.17.3 SR10), and the
    /// symbol N implies usage national (§2023:13.18.60.3 SR13 a): the item is national, one character position for each
    /// character of the literal, also for one outside the basic Latin letters.</summary>
    [Fact]
    public void ANationalLiteralWithoutAPicture_MakesANationalItemOfItsLength()
    {
        var scope = Screens(Data, """
               01 S1.
                 02 N1 LINE 1 COLUMN 1 VALUE N"NÄT".
                 02 N2 LINE 2 COLUMN 1 PIC N(4) FROM WS-A.
        """);
        Assert.Equal((3, ScreenFieldCategory.National), (Item(scope, "N1").Spec.Size, Item(scope, "N1").Spec.Category));
        Assert.Equal((4, ScreenFieldCategory.National), (Item(scope, "N2").Spec.Size, Item(scope, "N2").Spec.Category));
    }

    /// <summary>§2023:13.18.26.3 GR3 c: a numeric or numeric-edited item satisfies the FULL clause when "either the value shall be
    /// zero, or there shall be no digit position in which zero suppression has taken effect". The layout holds the number the
    /// test needs: the character positions of the PICTURE that show a digit when no zero is suppressed. Those are the digit
    /// positions 9, Z and *, every symbol but the first of a floating insertion string (the leftmost symbol of the string is
    /// the sign or the currency symbol), and each 0 insertion position; a sign, B, comma, point, CR or P is none. An item
    /// that is no number has 0.</summary>
    [Theory]
    [InlineData("PIC 9(3)", 3)]
    [InlineData("PIC 9(3)V99", 5)]
    [InlineData("PIC S9(3)V99 SIGN IS LEADING SEPARATE", 5)]
    [InlineData("PIC -9(3)", 3)]
    [InlineData("PIC 99B99", 4)]
    [InlineData("PIC ZZ9.99", 5)]
    [InlineData("PIC $$$9.99", 5)]
    [InlineData("PIC $$,$$9.99", 6)]
    [InlineData("PIC +++9", 3)]
    [InlineData("PIC **9.99CR", 5)]
    [InlineData("PIC ZZ00", 4)]
    [InlineData("PIC ZZ9PP", 3)]
    [InlineData("PIC 9(3) BLANK WHEN ZERO", 3)]
    [InlineData("PIC X(5)", 0)]
    [InlineData("PIC A(5)", 0)]
    public void ANumber_HasTheDigitPlacesOfItsPictureForTheFullClause(string picture, int fullDigits)
    {
        string operand = picture is "PIC X(5)" or "PIC A(5)" ? "WS-A" : "WS-BIG";
        var scope = ScreensWithWarnings("""
               01 WS-A PIC X(5).
               01 WS-BIG PIC S9(7)V99.
        """, $"""
               01 S1.
                 02 F1 LINE 1 COLUMN 1 {picture} FULL USING {operand}.
        """);
        Assert.Equal(fullDigits, Item(scope, "F1").Spec.FullDigits);
    }

    /// <summary>A constant-name stands for its literal (§2023:13.10.3 SR2, §2023:13.10.4 GR1, "as if literal-1 … were written where
    /// constant-name-1 is written"): the model holds the integer of LINE, COLUMN and a color, and the VALUE literal gives the
    /// implied PICTURE its size (§2023:13.17.3 SR10) and the load its sending operand.</summary>
    [Fact]
    public void AConstantName_IsTheIntegerOrTheLiteralItStandsFor()
    {
        var scope = Screens(Data + "\n       01 ROW-K CONSTANT AS 5.\n       01 CLR-K CONSTANT AS 3.\n       01 TITLE-K CONSTANT AS \"HELLO\".", """
               01 S1.
                 02 K0 LINE 1 COLUMN 1 VALUE "A".
                 02 K1 LINE ROW-K COLUMN PLUS ROW-K FOREGROUND-COLOR CLR-K VALUE TITLE-K.
        """);
        static (ScreenPositionKind, long, int) Of(ScreenOperand o) => (o.Kind, o.Constant, o.Operand);
        var item = Item(scope, "K1");
        Assert.Equal((ScreenPositionKind.Absolute, 5, -1), Of(item.Spec.Line));
        Assert.Equal((ScreenPositionKind.Plus, 5, -1), Of(item.Spec.Column));
        Assert.Equal((ScreenPositionKind.Absolute, 3, -1), Of(item.Spec.Foreground));
        Assert.Empty(item.Record.Operands);
        Assert.Equal(5, item.Spec.Size);
        Assert.Equal(ScreenFieldCategory.Alphanumeric, item.Spec.Category);
        Assert.Equal("HELLO", Assert.IsType<BoundStringLiteral>(Assert.IsType<BoundMove>(item.Load!.Steps[0]).Source).Value);
    }

    /// <summary>LINE and COLUMN format 2 (§2023:13.18.35.2, §2023:13.18.14.2): an integer, PLUS or + and MINUS or - before it, or an
    /// identifier, which becomes the next operand of the record in the order written.</summary>
    [Fact]
    public void LineAndColumn_KeepTheirKindAndTheirIntegerOrOperand()
    {
        var scope = Screens(Data, """
               01 S1 FOREGROUND-COLOR WS-COLOR.
                 02 P1 LINE 3 COLUMN 7 PIC X(5) FROM WS-A.
                 02 P2 LINE PLUS 2 COLUMN + 4 PIC X(5) FROM WS-A.
                 02 P3 LINE MINUS 1 COLUMN - 2 PIC X(5) FROM WS-A.
                 02 P4 LINE WS-LINE COLUMN PLUS WS-N PIC X(5) FROM WS-A BACKGROUND-COLOR 4.
                 02 P5 PIC X(5) FROM WS-A.
        """);
        static (ScreenPositionKind, long, int) Of(ScreenOperand o) => (o.Kind, o.Constant, o.Operand);
        Assert.Equal((ScreenPositionKind.Absolute, 3, -1), Of(Item(scope, "P1").Spec.Line));
        Assert.Equal((ScreenPositionKind.Absolute, 7, -1), Of(Item(scope, "P1").Spec.Column));
        Assert.Equal((ScreenPositionKind.Plus, 2, -1), Of(Item(scope, "P2").Spec.Line));
        Assert.Equal((ScreenPositionKind.Plus, 4, -1), Of(Item(scope, "P2").Spec.Column));
        Assert.Equal((ScreenPositionKind.Minus, 1, -1), Of(Item(scope, "P3").Spec.Line));
        Assert.Equal((ScreenPositionKind.Minus, 2, -1), Of(Item(scope, "P3").Spec.Column));
        Assert.Equal((ScreenPositionKind.Absolute, 0, 1), Of(Item(scope, "P4").Spec.Line));
        Assert.Equal((ScreenPositionKind.Plus, 0, 2), Of(Item(scope, "P4").Spec.Column));
        Assert.Equal((ScreenPositionKind.Absolute, 4, -1), Of(Item(scope, "P4").Spec.Background));
        Assert.Equal((ScreenPositionKind.Absent, 0, 0), Of(Item(scope, "P5").Spec.Line));
        Assert.Equal((ScreenPositionKind.Absolute, 0, 0), Of(Item(scope, "S1").Spec.Foreground));
        // The record's operands, in the order of their indexes: the color of S1, then LINE and COLUMN of P4.
        var record = scope.Declared[0];
        Assert.Equal(["WS-COLOR", "WS-LINE", "WS-N"],
            record.Operands.Select(o => Assert.IsType<BoundFieldOperand>(o.Operand).Place.DescribedItem!.CobolName));
    }

    /// <summary>An output item has FROM, USING or VALUE (§2023:13.18.25.4 GR1, §2023:13.18.61.4 GR1); an input item TO or USING
    /// (§2023:13.18.56.4 GR1). A group's AUTO, REQUIRED and SECURE reach each input item under it (§2023:13.18.3.3 GR1,
    /// §2023:13.18.47.3 GR7, §2023:13.18.50.3 GR1), and its FULL each input item "that does not have the JUSTIFIED clause specified"
    /// (§2023:13.18.26.3 GR1).</summary>
    [Fact]
    public void TheBehaviorOfAnItem_IsResolvedThroughItsGroups()
    {
        var scope = Screens(Data, """
               01 S1 AUTO FULL.
                 02 G1 LINE 1 REQUIRED SECURE.
                   03 I1 COLUMN 1 PIC X(5) TO WS-A.
                   03 U1 COLUMN 10 PIC X(5) USING WS-A JUSTIFIED.
                   03 O1 COLUMN 20 PIC X(5) FROM WS-A.
                 02 V1 LINE 2 VALUE "TEXT".
                 02 I2 LINE 3 PIC 9(3) TO WS-N.
        """);
        const ScreenBehavior Group = ScreenBehavior.Auto | ScreenBehavior.Full | ScreenBehavior.Required | ScreenBehavior.Secure;
        Assert.Equal(ScreenBehavior.Input | Group, Item(scope, "I1").Spec.Behavior);
        Assert.Equal(ScreenBehavior.Input | ScreenBehavior.Output | (Group & ~ScreenBehavior.Full), Item(scope, "U1").Spec.Behavior);
        Assert.Equal(ScreenBehavior.Output, Item(scope, "O1").Spec.Behavior);
        Assert.Equal(ScreenBehavior.Output, Item(scope, "V1").Spec.Behavior);
        Assert.Equal(ScreenBehavior.Input | ScreenBehavior.Auto | ScreenBehavior.Full, Item(scope, "I2").Spec.Behavior);
    }

    /// <summary>The clearing clauses act where they are written: a group's BLANK SCREEN clears once (§2023:13.18.7.3 GR2), so it is
    /// not copied to the items; the attributes and colors of an entry are those it writes itself, because the engine resolves
    /// their hierarchy after SET ATTRIBUTE (§2023:13.17.4 GR1, GR2).</summary>
    [Fact]
    public void ClearingAttributesAndColors_StayOnTheEntryThatWritesThem()
    {
        var scope = Screens(Data, """
               01 S1 BLANK SCREEN HIGHLIGHT FOREGROUND-COLOR 2 BACKGROUND-COLOR 0.
                 02 C1 LINE 1 PIC X(5) FROM WS-A BLANK LINE UNDERLINE.
                 02 C2 LINE 2 PIC X(5) FROM WS-A ERASE EOL LOWLIGHT BLINK REVERSE-VIDEO.
                 02 C3 LINE 3 PIC X(5) FROM WS-A ERASE END OF SCREEN.
                 02 C4 LINE 4 PIC X(5) FROM WS-A ERASE EOS.
                 02 C5 LINE 5 PIC X(5) FROM WS-A ERASE LINE.
        """);
        Assert.Equal(ScreenBehavior.BlankScreen, Item(scope, "S1").Spec.Behavior);
        Assert.Equal(ScreenAttributes.Highlight, Item(scope, "S1").Spec.Attributes);
        Assert.Equal((ScreenPositionKind.Absolute, 2L), (Item(scope, "S1").Spec.Foreground.Kind, Item(scope, "S1").Spec.Foreground.Constant));
        Assert.Equal((ScreenPositionKind.Absolute, 0L), (Item(scope, "S1").Spec.Background.Kind, Item(scope, "S1").Spec.Background.Constant));
        Assert.Equal(ScreenBehavior.Output | ScreenBehavior.BlankLine, Item(scope, "C1").Spec.Behavior);
        Assert.Equal(ScreenAttributes.Underline, Item(scope, "C1").Spec.Attributes);
        Assert.Equal(ScreenPositionKind.Absent, Item(scope, "C1").Spec.Foreground.Kind);
        Assert.Equal(ScreenBehavior.Output | ScreenBehavior.EraseLine, Item(scope, "C2").Spec.Behavior);
        Assert.Equal(ScreenAttributes.Lowlight | ScreenAttributes.Blink | ScreenAttributes.ReverseVideo, Item(scope, "C2").Spec.Attributes);
        Assert.Equal(ScreenBehavior.Output | ScreenBehavior.EraseScreen, Item(scope, "C3").Spec.Behavior);
        Assert.Equal(ScreenBehavior.Output | ScreenBehavior.EraseScreen, Item(scope, "C4").Spec.Behavior);   // §2023:13.18.21.3 SR2
        Assert.Equal(ScreenBehavior.Output | ScreenBehavior.EraseLine, Item(scope, "C5").Spec.Behavior);
    }

    /// <summary>The transfer into an item is the MOVE of its source to the conceptual item (§2023:14.9.11.4 GR13), and a numeric
    /// item then moves to its device item, whose characters are the device form. The transfer out is the MOVE of the screen item,
    /// or COMPUTE of NUMVAL for a numeric item and of NUMVAL-C for a numeric-edited one (§2023:14.9.1.4 GR22).</summary>
    [Fact]
    public void TheTransfers_AreTheStatementsTheStandardNames()
    {
        var scope = Screens(Data, """
               01 S1.
                 02 A1 LINE 1 PIC X(5) USING WS-A.
                 02 N1 LINE 2 PIC S9(3)V99 USING WS-S SIGN LEADING SEPARATE.
                 02 E1 LINE 3 PIC Z,ZZ9.99 USING WS-AMT.
                 02 O1 LINE 4 PIC X(5) FROM "ABC".
                 02 I1 LINE 5 PIC X(5) TO WS-A.
                 02 V1 LINE 6 VALUE "TEXT".
        """);
        // Alphanumeric: one MOVE in, and the conceptual item holds the field's characters both ways.
        var a1 = Item(scope, "A1");
        var a1Move = Assert.IsType<BoundMove>(Assert.Single(a1.Load!.Steps));
        Assert.Equal("WS-A", Assert.IsType<BoundFieldOperand>(a1Move.Source).Place.DescribedItem!.CobolName);
        Assert.Same(a1.Load.DeviceForm, Assert.Single(a1Move.Targets));
        Assert.Same(a1.Load.DeviceForm, a1.Store!.Text);
        Assert.Equal("WS-A", Assert.Single(Assert.IsType<BoundMove>(Assert.Single(a1.Store.Steps)).Targets).DescribedItem!.CobolName);
        Assert.Null(a1.Load.NumericForm);

        // Numeric: the device item is -9(3).9(2), seven character positions, and the store is COMPUTE WS-S = FUNCTION NUMVAL (text).
        var n1 = Item(scope, "N1");
        Assert.Equal(2, n1.Load!.Steps.Count);
        var device = n1.Load.DeviceForm.DescribedItem!.Pic!;
        Assert.Equal((PicCategory.NumericEdited, 7), (device.Category, device.Length));
        Assert.Equal(6, n1.Spec.Size);   // five digit positions and the separate sign (§2023:13.18.52.4 GR6a)
        var compute = Assert.IsType<BoundCompute>(Assert.Single(n1.Store!.Steps));
        var numval = Assert.IsType<BoundIntrinsicCall>(compute.Rhs);
        Assert.Equal("NUMVAL", numval.Sig.Name);
        Assert.Same(n1.Store.Text, Assert.IsType<BoundFieldOperand>(Assert.Single(numval.Args)).Place);
        Assert.Equal("WS-S", Assert.Single(compute.Targets).Place.DescribedItem!.CobolName);
        Assert.Equal((PicCategory.Alphanumeric, 7), (n1.Store.Text.DescribedItem!.Pic!.Category, n1.Store.Text.DescribedItem.Pic.Length));

        // Numeric-edited: the item appears as its edited characters; the numeric form stands for an unchanged field; NUMVAL-C.
        var e1 = Item(scope, "E1");
        Assert.Equal(PicCategory.NumericEdited, e1.Load!.DeviceForm.DescribedItem!.Pic!.Category);
        Assert.Equal(8, e1.Load.DeviceForm.DescribedItem.Pic.Length);
        Assert.Equal(7, e1.Load.NumericForm!.DescribedItem!.Pic!.Length);   // 9(4).9(2): the PICTURE has no sign symbol
        var numvalC = Assert.IsType<BoundIntrinsicCall>(Assert.IsType<BoundCompute>(Assert.Single(e1.Store!.Steps)).Rhs);
        Assert.Equal("NUMVAL-C", numvalC.Sig.Name);
        // §2023:15.68.3 AR3: with no argument-2 the currency string is the one of the compilation unit, here the default sign.
        Assert.Equal(2, numvalC.Args.Count);
        Assert.Same(e1.Store.Text, Assert.IsType<BoundFieldOperand>(numvalC.Args[0]).Place);
        Assert.Equal("$", Assert.IsType<BoundStringLiteral>(numvalC.Args[1]).Value);

        // A literal source, an item with a destination alone, and a VALUE.
        Assert.IsType<BoundMove>(Assert.Single(Item(scope, "O1").Load!.Steps));
        Assert.Null(Item(scope, "O1").Store);
        Assert.NotNull(Item(scope, "I1").Store);
        Assert.IsType<BoundMove>(Assert.Single(Item(scope, "V1").Load!.Steps));
    }

    /// <summary>§2023:14.9.1.4 GR13: an item with no FROM, USING or VALUE clause has in an ACCEPT the initial value "as if a MOVE
    /// statement were executed with the screen item as the receiving field", the sending item SPACES for an alphabetic,
    /// alphanumeric, alphanumeric-edited, national or national-edited item and ZEROS for a boolean, numeric or numeric-edited
    /// one.</summary>
    [Theory]
    [InlineData("PIC X(5) TO WS-A", 'S')]
    [InlineData("PIC A(5) TO WS-A", 'S')]
    [InlineData("PIC XXBXX TO WS-A", 'S')]
    [InlineData("PIC N(5) TO WS-NAT", 'S')]
    [InlineData("PIC 9(3) TO WS-N", 'Z')]
    [InlineData("PIC ZZ9.99 TO WS-AMT", 'Z')]
    [InlineData("PIC 1(4) TO WS-BIT", 'Z')]
    public void AnItemWithoutASource_HasTheInitialValueOfItsCategory(string clauses, char constant)
    {
        var scope = Screens(Data + "\n       01 WS-NAT PIC N(5).\n       01 WS-BIT PIC 1(4).", $"       01 S1.\n         02 I1 LINE 1 {clauses}.");
        var item = Item(scope, "I1");
        var move = Assert.IsType<BoundMove>(item.Load!.Steps[0]);
        Assert.Equal(constant, Assert.IsType<BoundFigurative>(move.Source).Kind);
        Assert.NotNull(item.Store);
        Assert.Equal(ScreenBehavior.Input, item.Spec.Behavior);   // the item is no output item: DISPLAY does not show it
    }

    /// <summary>§2023:13.18.56.3 SR1 admits every operand the screen item can be moved to, and §2023:14.9.1.4 GR22 stores a numeric
    /// item by COMPUTE, whose receiving field is numeric or numeric-edited (§2023:14.9.8.3 SR1). For an alphanumeric operand the
    /// value of NUMVAL is stored in the screen item, which is then moved to the operand.</summary>
    [Fact]
    public void ANumericItemWithAnAlphanumericDestination_IsComputedAndThenMoved()
    {
        var scope = Screens(Data, "       01 S1.\n         02 N1 LINE 1 PIC 9(3) TO WS-A.\n         02 N2 LINE 2 PIC 9(3) TO WS-AMT.");
        var n1 = Item(scope, "N1");
        Assert.Equal(2, n1.Store!.Steps.Count);
        var compute = Assert.IsType<BoundCompute>(n1.Store.Steps[0]);
        Assert.Equal("NUMVAL", Assert.IsType<BoundIntrinsicCall>(compute.Rhs).Sig.Name);
        var screenItem = Assert.Single(compute.Targets).Place;
        var move = Assert.IsType<BoundMove>(n1.Store.Steps[1]);
        Assert.Same(screenItem, Assert.IsType<BoundFieldOperand>(move.Source).Place);
        Assert.Equal("WS-A", Assert.Single(move.Targets).DescribedItem!.CobolName);
        // A numeric operand is the receiving field of the COMPUTE itself.
        var direct = Assert.IsType<BoundCompute>(Assert.Single(Item(scope, "N2").Store!.Steps));
        Assert.Equal("WS-AMT", Assert.Single(direct.Targets).Place.DescribedItem!.CobolName);
    }

    /// <summary>§2023:13.18.38.3 SR13 and §2023:13.18.38.4 GR5: an item in a table has one occurrence number per dimension, and its
    /// operand, written without subscripts (§2023:13.18.25.3 SR3), is the corresponding table element.</summary>
    [Fact]
    public void AnItemInATable_IsBoundOnceAgainstItsOccurrenceNumbers()
    {
        var scope = Screens(Data, """
               01 S1.
                 02 FILLER LINE 1 VALUE "TABLE".
                 02 R1 LINE PLUS 1 OCCURS 2 TIMES.
                   03 C1 COLUMN PLUS 2 PIC X(4) OCCURS 3 TIMES USING WS-CELL.
        """);
        var cell = Item(scope, "C1");
        Assert.Equal(2, Item(scope, "R1").Spec.Occurs);
        Assert.Equal(3, cell.Spec.Occurs);
        Assert.Equal(2, cell.Occurrences.Count);
        Assert.All(cell.Occurrences, o => Assert.Equal(PicCategory.Numeric, o.DescribedItem!.Pic!.Category));
        var source = Assert.IsType<BoundFieldOperand>(Assert.IsType<BoundMove>(cell.Load!.Steps[^1]).Source).Place;
        Assert.Equal("WS-CELL", source.DescribedItem!.CobolName);
        Assert.Equal("WS-CELL", Assert.Single(Assert.IsType<BoundMove>(cell.Store!.Steps[^1]).Targets).DescribedItem!.CobolName);
    }

    /// <summary>A screen-name is made unique by qualification with the screen-names of the entries that contain it
    /// (§2023:8.4.2.2.2 format 5).</summary>
    [Fact]
    public void AQualifiedScreenName_NamesTheItemUnderItsQualifiers()
    {
        var scope = Screens(Data, """
               01 S1.
                 02 G1 LINE 1.
                   03 F1 COLUMN 1 PIC X(5) FROM WS-A.
                 02 G2 LINE 2.
                   03 F1 COLUMN 1 PIC X(5) FROM WS-A.
               01 S2.
                 02 F2 LINE 1 PIC X(5) FROM WS-A.
        """);
        Assert.Equal(2, scope.Declared.Count);
        Assert.Equal(1, scope.Declared[1].Ordinal);
        Assert.Equal(2, ScreenNames.Resolve(scope, "F1", []).Count);
        Assert.Equal(2, ScreenNames.Resolve(scope, "F1", ["S1"]).Count);
        Assert.Equal(4, Assert.Single(ScreenNames.Resolve(scope, "F1", ["G2"])).Index);
        Assert.Equal(2, Assert.Single(ScreenNames.Resolve(scope, "f1", ["g1", "s1"])).Index);
        Assert.Empty(ScreenNames.Resolve(scope, "F1", ["S2"]));
        Assert.Empty(ScreenNames.Resolve(scope, "F1", ["S1", "G1"]));   // the qualifiers are written from the innermost outward
        Assert.Same(scope.Declared[1], Assert.Single(ScreenNames.Resolve(scope, "F2", ["S2"])).Record);
        Assert.Empty(ScreenNames.Resolve(scope, "WS-A", []));
    }

    /// <summary>§2023:13.18.27.4 GR1 and §2023:8.4.6.2.2: a contained program names a GLOBAL screen record of its container and the
    /// screen-names subordinate to it; a record without GLOBAL is the container's alone.</summary>
    [Fact]
    public void AContainedProgram_NamesTheGlobalScreenRecordsOfItsContainer()
    {
        var units = Bind("""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OUTER.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 WS-A PIC X(5).
               SCREEN SECTION.
               01 SG GLOBAL.
                 02 FG LINE 1 PIC X(5) FROM WS-A.
               01 SL.
                 02 FL LINE 1 PIC X(5) FROM WS-A.
               PROCEDURE DIVISION.
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. INNER.
               PROCEDURE DIVISION.
                   EXIT PROGRAM.
               END PROGRAM INNER.
               END PROGRAM OUTER.
        """).Units;
        var outer = units.Single(u => u.Data.Screens.Declared.Count == 2).Data.Screens;
        var inner = units.Single(u => u.Data.Screens.Declared.Count == 0).Data.Screens;
        Assert.True(outer.Declared[0].IsGlobal);
        Assert.False(outer.Declared[1].IsGlobal);
        var named = Assert.Single(ScreenNames.Resolve(inner, "FG", ["SG"]));
        Assert.Same(outer.Declared[0], named.Record);
        Assert.Equal(1, inner.Depth(named.Record));
        Assert.Equal(0, outer.Depth(named.Record));
        Assert.Empty(ScreenNames.Resolve(inner, "FL", []));
    }

    /// <summary>docs/rearchitecture/DESIGN-screen-facility.md section 2.13. "If two or more of these elementary screen items
    /// overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist" speaks of the items a statement references, those
    /// subordinate to its screen-name-1: the output items for DISPLAY (§2023:14.9.11.4 GR13), the input items for ACCEPT
    /// (§2023:14.9.1.4 GR22). With every position an integer the statement that names an entry holding two such items draws the
    /// warning; a record no statement names whole, a statement that names one of the two, items side by side, and a record with
    /// an identifier operand draw none.</summary>
    [Theory]
    // Two output items at one position: the DISPLAY of the record, of the group that holds both, and no other statement.
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n         02 A2 LINE 1 COLUMN 5 PIC X(5) FROM WS-A.", "DISPLAY S1", "§2023:14.9.11.4 GR13")]
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n         02 A2 LINE 1 COLUMN 5 PIC X(5) FROM WS-A.", "DISPLAY A1\n           DISPLAY A2", null)]
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n         02 A2 LINE 1 COLUMN 5 PIC X(5) FROM WS-A.", "CONTINUE", null)]
    [InlineData("02 G1.\n           03 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n           03 A2 LINE 1 COLUMN 5 PIC X(5) FROM WS-A.\n         02 A3 LINE 3 COLUMN 1 PIC X(5) FROM WS-A.", "DISPLAY G1", "§2023:14.9.11.4 GR13")]
    [InlineData("02 G1.\n           03 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n         02 A2 LINE 1 COLUMN 5 PIC X(5) FROM WS-A.", "DISPLAY G1", null)]
    // Two messages for one place, each shown by its own statement.
    [InlineData("02 MSG-OK LINE 3 COLUMN 1 VALUE \"ALL IS WELL\".\n         02 MSG-BAD LINE 3 COLUMN 1 HIGHLIGHT VALUE \"FAILED     \".", "DISPLAY MSG-OK\n           DISPLAY MSG-BAD", null)]
    // Items side by side, and on two lines.
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n         02 A2 LINE 1 COLUMN 6 PIC X(5) FROM WS-A.", "DISPLAY S1", null)]
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n         02 A2 LINE 2 COLUMN 5 PIC X(5) FROM WS-A.", "DISPLAY S1", null)]
    // Two input items: the ACCEPT references them, the DISPLAY does not.
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) TO WS-A.\n         02 A2 LINE 1 COLUMN 3 PIC 9(3) TO WS-N.", "ACCEPT S1", "§2023:14.9.1.4 GR22")]
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) TO WS-A.\n         02 A2 LINE 1 COLUMN 3 PIC 9(3) TO WS-N.", "DISPLAY S1", null)]
    // An output item over an input item: neither statement references both.
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n         02 A2 LINE 1 COLUMN 3 PIC 9(3) TO WS-N.", "DISPLAY S1\n           ACCEPT S1", null)]
    // An identifier operand: the compiler knows no layout.
    [InlineData("02 A1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n         02 A2 LINE WS-LINE COLUMN 5 PIC X(5) FROM WS-A.", "DISPLAY S1", null)]
    public void AStatementThatReferencesTwoItemsAtOnePosition_DrawsTheOverlapWarning(string items, string statements, string? rule)
    {
        var (_, edition) = Bind($"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SCRMODEL.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
        {Data}
               SCREEN SECTION.
               01 S1.
                 {items}
               PROCEDURE DIVISION.
                   {statements}
                   STOP RUN.
        """);
        var warnings = edition.Warnings.Where(w => w.Contains("COBOL9795", StringComparison.Ordinal)).ToList();
        if (rule is null) Assert.Empty(warnings);
        else Assert.Contains(rule, Assert.Single(warnings), StringComparison.Ordinal);
    }
}
