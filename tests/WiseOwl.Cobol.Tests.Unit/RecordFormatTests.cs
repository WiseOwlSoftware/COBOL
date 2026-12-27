// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ISO §2023:13.18.24.4 GR4 - GR11 (the FORMAT clause) and §2023:13.18.51.4 GR3, GR4 (SELECT WHEN), pinned on
/// <see cref="RecordFormat"/>, the engine every connector shares. The goldens <c>conformance:wiseowl/cases/13.18.24-FORMAT-clause/format_clause_*</c> and
/// <c>conformance:cases/*/select_when_*</c> drive the same rules through generated programs; these tests hold the engine's contract
/// where a golden cannot see it: the exact external text of each item class, which record description entry a selector
/// picks, and that reading restores what writing formatted (GR11).
/// </summary>
public sealed class RecordFormatTests
{
    private static NumProfile Zoned(int digits, bool signed = false, NumericSign sign = NumericSign.TrailingOverpunch) => new()
    {
        Digits = digits, FractionDigits = 0, Signed = signed, SignKind = sign,
        Truncation = NumericTruncation.DigitCount, ByteForm = NumericByteForm.Zoned,
    };

    private static NumProfile Packed(int digits, int bytes) => new()
    {
        Digits = digits, FractionDigits = 0, Signed = true, Truncation = NumericTruncation.PackedDecimal,
        ByteForm = NumericByteForm.Packed, StorageLength = bytes,
    };

    private static NumProfile Binary(int digits, int bytes) => new()
    {
        Digits = digits, FractionDigits = 0, Signed = true, Truncation = NumericTruncation.DigitCount,
        ByteForm = NumericByteForm.Binary, StorageLength = bytes,
    };

    private static NumProfile Float64() => new()
    {
        Digits = 0, FractionDigits = 0, Signed = true, Truncation = NumericTruncation.DigitCount,
        ByteForm = NumericByteForm.Ieee64, StorageLength = 8,
    };

    private static string Image(Int128 value, NumProfile p) => NumericImage.FormatImage(value, p);

    [Fact]
    public void CharacterAndNumeric_FormatEveryNumericItemAsASignAndItsDigits()
    {
        // GR8: "Signs are presented as SIGN IS LEADING SEPARATE"; GR4 selects display numeric, GR6 binary and packed.
        var zoned = Zoned(4, signed: true);
        var packed = Packed(5, 3);
        var binary = Binary(4, 2);
        var plan = new RecordPlan(1 + 4 + 3 + 2,
            new RecordStep(RecordStepKind.Display, 0, 1),
            new RecordStep(RecordStepKind.Zoned, 1, 4, zoned),
            new RecordStep(RecordStepKind.Numeric, 5, 3, packed),
            new RecordStep(RecordStepKind.Numeric, 8, 2, binary));
        string image = "A" + Image(-12, zoned) + Image(34567, packed) + Image(-300, binary);

        var format = new RecordFormat(RecordFormatKinds.Character | RecordFormatKinds.Numeric, [plan], -1);
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
        // The binary item holds 16 bits, so its digits are those of 32768: five, one more than its picture's four.
        Assert.Equal("A-0012+34567-00300", external);

        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
        Assert.Equal(image, restored);   // GR11
    }

    [Fact]
    public void AnItemNoKindSelects_IsTransferredAsIs()
    {
        // GR7: FORMAT CHARACTER alone leaves a packed item as it is.
        var packed = Packed(5, 3);
        var plan = new RecordPlan(3, new RecordStep(RecordStepKind.Numeric, 0, 3, packed));
        string image = Image(12345, packed);

        var format = new RecordFormat(RecordFormatKinds.Character, [plan], -1);
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
        Assert.Equal(image, external);
    }

    [Fact]
    public void Bit_FormatsEachBitOfARunAsOneCharacter()
    {
        // GR5: usage bit. Two items share a byte (§2023:8.5.1.6.3): 3 bits at bit 0 and 4 bits at bit 3, then the filler bit.
        var plan = new RecordPlan(1, new RecordStep(RecordStepKind.BitRun, 0, 1, Bits: [0, 3, 3, 4]));
        string image = CobolBits.Pack("10101101", 8);   // 1010 1101 : 101 + 0110 + filler 1
        var format = new RecordFormat(RecordFormatKinds.Bit, [plan], -1);

        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
        Assert.Equal("1010110", external);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
        // Annex A.1 item 85, the exclusion: the filler bit that completes the byte is restored as zero.
        Assert.Equal(CobolBits.Pack("10101100", 8), restored);
    }

    [Fact]
    public void Float_FormatsAFixedWidthTextThatRestoresTheValueExactly()
    {
        var p = Float64();
        var plan = new RecordPlan(8, new RecordStep(RecordStepKind.Float, 0, 8, p));
        string image = NumericImage.FormatImageFloat(-0.1, p);
        var format = new RecordFormat(RecordFormatKinds.Numeric, [plan], -1);

        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
        Assert.Equal(24, external.Length);
        Assert.Equal('-', external[0]);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
        Assert.Equal(image, restored);
    }

    /// <summary>The selector whose condition is true of the entry <paramref name="entryOf"/> gives an image.</summary>
    private static Func<string?, int, bool> Selector(Func<string, int> entryOf)
    {
        string held = "";
        return (image, entry) => entryOf(held = image ?? held) == entry;
    }

    private static RecordFormat TwoRecords(RecordFormatKinds kinds, char[]? codeSet = null)
    {
        // 01 R-A. 05 TAG PIC X. 88 IS-A VALUE "A". 05 N PIC S9(3).   01 R-B. 05 TAG PIC X. 05 TEXT PIC X(4).
        var n = Zoned(3, signed: true);
        var a = new RecordPlan(5, new RecordStep(RecordStepKind.Display, 0, 1), new RecordStep(RecordStepKind.Zoned, 1, 4, Zoned(4, true)));
        var b = new RecordPlan(5, new RecordStep(RecordStepKind.Display, 0, 1), new RecordStep(RecordStepKind.Display, 1, 4));
        _ = n;
        return new RecordFormat(kinds, [a, b], selectorOffset: 0, codeSet)
        {
            Select = Selector(image => image[0] == 'A' ? 0 : image[0] == 'B' ? 1 : -1),
        };
    }

    [Fact]
    public void SelectWhen_PicksTheEntryWhoseConditionIsTrue_AndNoEntryIsStatus45()
    {
        var format = TwoRecords(RecordFormatKinds.Character);
        var signed = Zoned(4, true);

        // WRITE: the first entry is selected by its tag and formats its numeric item (GR3).
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("A" + Image(7, signed), out string a));
        Assert.Equal("A+0007", a);
        // The second entry's item is text and crosses as it is.
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("BHEY!", out string b));
        Assert.Equal("BHEY!", b);

        // READ: the selector sees the tag restored from the medium (SR4, SR5), then the whole record is restored by that entry.
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(a, out string readA));
        Assert.Equal("A" + Image(7, signed), readA);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(b, out string readB));
        Assert.Equal("BHEY!", readB);

        // GR4: no entry selected, a record identification failure — I-O status 45 — on both directions.
        Assert.Equal(RecordFormat.Failure.NoRecordSelected, format.ToExternal("ZHEY!", out _));
        Assert.Equal(RecordFormat.Failure.NoRecordSelected, format.ToInternal("ZHEY!", out _));
    }

    [Fact]
    public void SelectWhen_OfTheOnlyEntry_SelectsItWhenItsConditionIsTrue_AndNoEntryIsStatus45()
    {
        // 01 R. 05 TAG PIC X. 88 IS-A VALUE "A". 05 TEXT PIC X(4). The number of entries does not matter: §2023:13.18.51.4 GR3 selects the entry whose condition is
        // true, and GR4 gives a record without one I-O status 45. GR2: a WRITE of the record-name does not evaluate the condition.
        var plan = new RecordPlan(5, new RecordStep(RecordStepKind.Display, 0, 1), new RecordStep(RecordStepKind.Display, 1, 4));
        var format = new RecordFormat(RecordFormatKinds.Character, [plan], selectorOffset: 0) { Select = Selector(image => image[0] == 'A' ? 0 : -1) };

        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("AHEY!", out string written));
        Assert.Equal("AHEY!", written);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(written, out string read));
        Assert.Equal("AHEY!", read);
        Assert.Equal(RecordFormat.Failure.NoRecordSelected, format.ToExternal("ZHEY!", out _));
        Assert.Equal(RecordFormat.Failure.NoRecordSelected, format.ToInternal("ZHEY!", out _));
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("ZHEY!", out _, namedEntry: 0));
    }

    [Fact]
    public void ToExternal_WithANamedEntry_FormatsByThatEntryAndNeverEvaluatesTheSelector()
    {
        // §2023:13.18.51.4 GR2: a WRITE or REWRITE of record-name-1 is formatted by the entry it names; the clauses have no effect, so a tag no clause selects is no status 45.
        var format = TwoRecords(RecordFormatKinds.Character);
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("ZHEY!", out string named, namedEntry: 1));
        Assert.Equal("ZHEY!", named);
        // The named entry decides the format whatever the tag says: entry 0 formats bytes 1-4 as a signed number, and "B" would have selected entry 1.
        var signed = Zoned(4, true);
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("B" + Image(7, signed), out string asFirst, namedEntry: 0));
        Assert.Equal("B+0007", asFirst);
        Assert.Equal(RecordFormat.Failure.NoRecordSelected, format.ToExternal("ZHEY!", out _, RecordFormat.BySelectWhen));
    }

    [Fact]
    public void CodeSet_ConvertsDisplayItemsAndTheTextFormattingMade_FormattingFirstOnOutput()
    {
        // GR5 of the CODE-SET clause: formatting first, then conversion on output; conversion first, then formatting on input.
        Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
        char[] ebcdic = Encoding.GetEncoding(37).GetChars([.. Enumerable.Range(0, 256).Select(b => (byte)b)]);
        var p = Zoned(3, signed: true);
        var plan = new RecordPlan(4, new RecordStep(RecordStepKind.Display, 0, 1), new RecordStep(RecordStepKind.Zoned, 1, 3, p));
        var format = new RecordFormat(RecordFormatKinds.Character, [plan], -1, ebcdic);
        string image = "A" + Image(-42, p);

        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
        // EBCDIC 'A' = C1, '-' = 60, '0' = F0, '4' = F4, '2' = F2: the sign and the digits are converted too.
        Assert.Equal("Á`ðôò", external);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
        Assert.Equal(image, restored);
    }

    [Fact]
    public void ByStatementOperand_TranslatesByTheEntryEachStatementNames_AndAStatementNamingNoneIsAnError()
    {
        // §2002:13.16.22.3 GR2 c: a file with no record description entry formats the entry of the READ INTO or WRITE FROM operand, so the same file translates two
        // descriptions by the entry each statement names, and a record is no one entry's by its tag.
        var signed = Zoned(4, true);
        var counted = new RecordPlan(5, new RecordStep(RecordStepKind.Zoned, 0, 4, signed), new RecordStep(RecordStepKind.Display, 4, 1));
        var text = new RecordPlan(3, new RecordStep(RecordStepKind.Display, 0, 3));
        var format = RecordFormat.ByStatementOperand(RecordFormatKinds.Character, ["counted", "text"], [counted, text]);

        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(Image(-7, signed) + "Z", out string first, operandEntry: "counted"));
        Assert.Equal("-0007Z", first);
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("ABC", out string second, operandEntry: "text"));
        Assert.Equal("ABC", second);

        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(first, out string restoredFirst, "counted"));
        Assert.Equal(Image(-7, signed) + "Z", restoredFirst);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal("ABC", out string restoredSecond, "text"));
        Assert.Equal("ABC", restoredSecond);

        Assert.Throws<InvalidOperationException>(() => format.ToExternal("ABC", out _));
        Assert.Throws<InvalidOperationException>(() => format.ToInternal("ABC", out _));
        // A key no program registered is the compiler's defect, named, never an index past another program's list.
        Assert.Throws<InvalidOperationException>(() => format.ToExternal("ABC", out _, operandEntry: "unregistered"));
        Assert.Throws<InvalidOperationException>(() => format.ToInternal("ABC", out _, "unregistered"));
    }

    [Fact]
    public void ByStatementOperand_AnotherProgramsRegistration_AddsItsPlans_AndKeepsEveryPlanHeld()
    {
        // An EXTERNAL file's connector is one for the run unit (§2023:13.18.22.4 GR4a) and each program that describes it with no record description entry
        // registers its own operands' plans (§2002:13.16.22.3 GR12): a statement of the first program still names its own plan after the second registered.
        var signed = Zoned(4, true);
        var first = RecordFormat.ByStatementOperand(RecordFormatKinds.Character, ["counted"], [new RecordPlan(4, new RecordStep(RecordStepKind.Zoned, 0, 4, signed))]);
        var second = RecordFormat.ByStatementOperand(RecordFormatKinds.Character, ["text"], [new RecordPlan(3, new RecordStep(RecordStepKind.Display, 0, 3))]);

        first.AdoptOperandPlans(second);

        Assert.Equal(RecordFormat.Failure.None, first.ToExternal(Image(-1234, signed), out string counted, operandEntry: "counted"));
        Assert.Equal("-1234", counted);
        Assert.Equal(RecordFormat.Failure.None, first.ToInternal(counted, out string restored, "counted"));
        Assert.Equal(Image(-1234, signed), restored);
        Assert.Equal(RecordFormat.Failure.None, first.ToExternal("ABC", out string text, operandEntry: "text"));
        Assert.Equal("ABC", text);
    }

    [Fact]
    public void ByStatementOperand_AWholeItemEntry_IsItsOwnRepresentationWhateverItsLength()
    {
        // §2023:8.4.3.3.4 GR5, GR6: a reference-modified operand is an elementary alphanumeric or national item of the slice's length (§2023:13.18.24.4 GR2 c
        // selects its entry). CHARACTER selects it for formatting (GR4) and its representation is the item itself (GR10); its one step stretches over the
        // record, so a record of any length crosses the medium unchanged when the file has no CODE-SET.
        var format = RecordFormat.ByStatementOperand(RecordFormatKinds.Character, ["slice", "national"],
            [new RecordPlan(0, new RecordStep(RecordStepKind.Display, 0, 0)) { WholeItem = true },
             new RecordPlan(0, new RecordStep(RecordStepKind.Raw, 0, 0)) { WholeItem = true, National = true }]);

        foreach (string image in new[] { "", "A", "BCDEF" })
        {
            Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external, operandEntry: "slice"));
            Assert.Equal(image, external);
            Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored, "slice"));
            Assert.Equal(image, restored);
        }
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("xAxB", out string pair, operandEntry: "national"));
        Assert.Equal("xAxB", pair);
    }

    [Fact]
    public void ByStatementOperand_AWholeItemEntry_UnderACodeSet_IsConvertedRestoredAndRefusedLikeAnyCharacterItem()
    {
        // §2023:13.18.13.4 GR6: the alphabet converts the record's characters to its coded character set on output (a) and back on input (b); a character
        // it has no code for makes the WRITE unsuccessful (status 91 / 71). A whole-item entry is one alphanumeric item over the record, so every character
        // of it, at whatever length, takes both arms; a national whole item keeps its byte pairs (both alphabets are identity over the national positions).
        Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
        char[] ebcdic = Encoding.GetEncoding(37).GetChars([.. Enumerable.Range(0, 256).Select(b => (byte)b)]);
        RecordPlan[] Plans() =>
            [new RecordPlan(0, new RecordStep(RecordStepKind.Display, 0, 0)) { WholeItem = true },
             new RecordPlan(0, new RecordStep(RecordStepKind.Raw, 0, 0)) { WholeItem = true, National = true }];
        var converting = RecordFormat.ByStatementOperand(RecordFormatKinds.Character, ["slice", "national"], Plans(), ebcdic);

        Assert.Equal(RecordFormat.Failure.None, converting.ToExternal("A-0", out string external, operandEntry: "slice"));
        Assert.Equal("Á`ð", external);   // EBCDIC 'A' = C1, '-' = 60, '0' = F0
        Assert.Equal(RecordFormat.Failure.None, converting.ToInternal(external, out string restored, "slice"));
        Assert.Equal("A-0", restored);
        Assert.Equal(RecordFormat.Failure.None, converting.ToExternal("\0W\0X", out string pairs, operandEntry: "national"));
        Assert.Equal("\0W\0X", pairs);
        Assert.Equal(RecordFormat.Failure.None, converting.ToInternal(pairs, out string restoredPairs, "national"));
        Assert.Equal("\0W\0X", restoredPairs);

        // A seven-bit alphabet (ISO/IEC 646) has no code for E9 hex: the record is refused whole, at any position and any length.
        char[] iso646 = [.. Enumerable.Range(0, 128).Select(i => (char)i)];
        var sevenBit = RecordFormat.ByStatementOperand(RecordFormatKinds.Character, ["slice", "national"], Plans(), iso646);
        Assert.Equal(RecordFormat.Failure.CharacterWithoutImage, sevenBit.ToExternal("AéB", out _, operandEntry: "slice"));
        Assert.Equal(RecordFormat.Failure.CharacterWithoutImage, sevenBit.ToExternal("é", out _, operandEntry: "slice"));
        Assert.Equal(RecordFormat.Failure.None, sevenBit.ToExternal("ABC", out string plain, operandEntry: "slice"));
        Assert.Equal("ABC", plain);
    }

    [Fact]
    public void ByStatementOperand_WithNoFormatKind_ConvertsTheDisplayItemsOfTheNamedOperandAndNoOther()
    {
        // §2023:13.18.13.4 GR4: with no record description entry the FROM operand's description says what the alphabet converts, "each data item described with usage
        // display", and its NOTE: "There is no conversion of data items described with other usages unless a FORMAT clause applies".
        Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
        var ebcdic = new CodeSetConversion(Encoding.GetEncoding(37).GetChars([.. Enumerable.Range(0, 256).Select(b => (byte)b)]));
        var mixed = new RecordPlan(5, new RecordStep(RecordStepKind.Display, 0, 1), new RecordStep(RecordStepKind.Raw, 1, 4));
        var national = new RecordPlan(4, new RecordStep(RecordStepKind.Raw, 0, 4));
        var entries = RecordFormat.ByStatementOperand(RecordFormatKinds.None, ["mixed", "national"], [mixed, national]);
        Assert.True(entries.OnlyConverts);
        Assert.Same(mixed, entries.PlanToConvert("mixed", "BCD23", null, fixedForm: false));

        // EBCDIC 'B' = C2; the four bytes CD23 of the binary item stay, and the fill past the operand is the medium's space, 40.
        Assert.Equal("\u00C2CD23", RecordFormat.ItemsToMedium(mixed, "BCD23", national: false, ebcdic));
        Assert.Equal("\u00C2CD23\u0040\u0040", RecordFormat.ItemsToMedium(mixed, "BCD23  ", national: false, ebcdic));
        Assert.Equal("\u00C2CD", RecordFormat.ItemsToMedium(mixed, "BCD", national: false, ebcdic));   // the record is shorter than the operand
        Assert.Equal("\0x\0 ", RecordFormat.ItemsToMedium(national, "\0x\0 ", national: true, ebcdic));

        Assert.False(RecordFormat.ItemsHoldCharacterWithoutImage(mixed, "BCD23", national: false, ebcdic));
        Assert.True(RecordFormat.ItemsHoldCharacterWithoutImage(mixed, "\u0391CD23", national: false, ebcdic));
    }

    [Fact]
    public void ByStatementOperand_ATableWhoseCountIsOutsideTheEntry_HasTheOccurrencesOfTheOperandsLength()
    {
        // §2002:13.16.36.3 GR7, GR8 a: the operand is sent at the size its data item gives it at the start of the statement, so the plan asks for no count.
        var table = new RecordPlan(6, new RecordStep(RecordStepKind.Display, 0, 2), new RecordStep(RecordStepKind.Display, 2, 2), new RecordStep(RecordStepKind.Display, 4, 2));
        var format = RecordFormat.ByStatementOperand(RecordFormatKinds.Character, ["table"], [table]);

        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("AABB", out string two, operandEntry: "table"));
        Assert.Equal("AABB", two);
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("AABBCC", out string three, operandEntry: "table"));
        Assert.Equal("AABBCC", three);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal("AABB", out string read, "table"));
        Assert.Equal("AABB", read);
    }

    /// <summary>A signed two-digit item, a dynamic-length item of at most six characters, a DISPLAY character, a dynamic-length item of at most four and another character.</summary>
    private static RecordPlan TwoVaryingItems() => new(4, new RecordStep(RecordStepKind.Zoned, 0, 2, Zoned(2, true)), new RecordStep(RecordStepKind.Display, 2, 1), new RecordStep(RecordStepKind.Display, 3, 1))
    {
        Parts = [new RecordPart(2, RecordStepKind.Display, 0, 6), new RecordPart(3, RecordStepKind.Display, 0, 4)],
    };

    [Fact]
    public void AnItemOfVaryingSize_StandsWhereTheRecordsExtentTableSays()
    {
        // §2023:13.18.24.4 GR3, GR8, GR9 over a record whose items of varying size are contiguous with their neighbours (§2023:8.5.1.11.2).
        var format = new RecordFormat(RecordFormatKinds.Character, [TwoVaryingItems()], -1);
        string image = Image(-12, Zoned(2, true)) + "abc" + "K" + "de" + "Z";
        var extents = new RecordExtents([2, 3], [3, 2]);
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external, extents: extents));
        Assert.Equal("-12abcKdeZ", external);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored, extents: extents));
        Assert.Equal(image, restored);
    }

    /// <summary>§2023:13.18.43.4 GR13a: the record of <see cref="AnItemOfVaryingSize_StandsWhereTheRecordsExtentTableSays"/> cut to a size, or made longer. The text holds what the record
    /// holds, and the table of those characters restores it.</summary>
    [Theory]
    [InlineData(11, "-12abcKdeZ  ")]
    [InlineData(8, "-12abcKde")]
    [InlineData(7, "-12abcKd")]
    [InlineData(6, "-12abcK")]
    [InlineData(4, "-12ab")]
    [InlineData(2, "-12")]
    public void ARecordOfAnotherSize_IsRestoredByTheTableOfTheCharactersItHolds(int size, string text)
    {
        var format = new RecordFormat(RecordFormatKinds.Character, [TwoVaryingItems()], -1);
        string image = Image(-12, Zoned(2, true)) + "abc" + "K" + "de" + "Z";
        var extents = new RecordExtents([2, 3], [3, 2]);
        string sent = image.PadRight(11)[..size];
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(format.EntryToWrite(image, extents: extents)!, sent, out string external));
        Assert.Equal(text, external);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored, extents: extents.Of(size)));
        Assert.Equal(sent, restored);
    }

    [Fact]
    public void ASelectWhenCondition_IsAskedOfTheRecordAsItsOwnEntryDividesIt()
    {
        // §2023:13.18.51.4 GR3. 01 A. D X dynamic (2). K X. T X(3).   01 B. D X dynamic (5). K X. E X dynamic (5). The variable K is the byte after D in both (SR4).
        var a = new RecordPlan(4, new RecordStep(RecordStepKind.Display, 0, 1), new RecordStep(RecordStepKind.Display, 1, 3)) { Parts = [new RecordPart(0, RecordStepKind.Display, 0, 2)] };
        var b = new RecordPlan(1, new RecordStep(RecordStepKind.Display, 0, 1)) { Parts = [new RecordPart(0, RecordStepKind.Display, 0, 5), new RecordPart(1, RecordStepKind.Display, 0, 5)] };
        var asked = new List<string?>();
        string held = "";
        var format = new RecordFormat(RecordFormatKinds.None, [a, b], selectorOffset: 0)
        {
            Select = (image, entry) => { asked.Add(image); held = image ?? held; return held[0] == "AB"[entry]; },
        };
        // The extent table says where D ends whichever entry wrote the record, so both conditions are asked of K, the image the second time that of the first.
        var extents = new RecordExtents([0, 1], [3, 2]);
        Assert.Equal(b.Width + 5, format.EntryToWrite("AxxBAA", extents: extents)!.Width);
        Assert.Equal(["B", null], asked);
        Assert.Equal(RecordFormat.Failure.None, format.EntryRead("AxxBAA", null, extents, fixedForm: false, out var read));
        Assert.Equal(b.Width + 5, read.Width);
        // Without a table each entry divides the record by its own items: six characters are D of two and K "x" for the first, D of five and K "B" for the second.
        asked.Clear();
        Assert.Equal(RecordFormat.Failure.None, format.EntryRead("AAxxxB", null, null, fixedForm: false, out read));
        Assert.Equal(["x", "B"], asked);
        Assert.Equal(b.Width + 5, read.Width);
    }

    [Fact]
    public void ARecordWithNoExtentTable_GivesItsExcessToTheFirstItemOfVaryingSize()
    {
        // Determination D-FRA's take step, over the text on the medium: its fixed items are 3 + 1 + 1 characters, so 7 are left, 6 for the first item and 1 for the second.
        var format = new RecordFormat(RecordFormatKinds.Character, [TwoVaryingItems()], -1);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal("+07abcdefKgZ", out string restored));
        Assert.Equal(Image(7, Zoned(2, true)) + "abcdef" + "K" + "g" + "Z", restored);
        // A table that describes another record is no table of this one: the positions of its components differ.
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal("+07abcdefKgZ", out string other, extents: new RecordExtents([2, 4], [3, 4])));
        Assert.Equal(restored, other);
    }

    [Fact]
    public void AFixedLengthRecord_HoldsEveryVaryingItemAtItsLargestSize()
    {
        var format = new RecordFormat(RecordFormatKinds.Character, [TwoVaryingItems()], -1);
        string image = Image(-12, Zoned(2, true)) + "abc   " + "K" + "de  " + "Z";
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external, fixedForm: true));
        Assert.Equal("-12abc   Kde  Z", external);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored, fixedForm: true));
        Assert.Equal(image, restored);
    }

    [Fact]
    public void ATableWhoseOccurrencesVaryInSize_IsPlacedByItsOccurrences()
    {
        // One occurrence: a dynamic-length item and a signed digit. The record: a character and the table (§2023:8.5.1.9, §2023:8.5.1.12.3).
        var element = new RecordPlan(1, new RecordStep(RecordStepKind.Zoned, 0, 1, Zoned(1, true))) { Parts = [new RecordPart(0, RecordStepKind.Display, 0, 5)] };
        var plan = new RecordPlan(1, new RecordStep(RecordStepKind.Display, 0, 1)) { Parts = [new RecordPart(1, RecordStepKind.Raw, 0, 4, element)] };
        var format = RecordFormat.ByStatementOperand(RecordFormatKinds.Character, ["t"], [plan]);
        string one = Image(-1, Zoned(1, true)), two = Image(2, Zoned(1, true));
        CobolVarGroup[] occurrences = [new(one, ["ab"]), new(two, [""])];
        var extents = new RecordExtents([1], [0]) { Elements = _ => occurrences };
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal("Hab" + one + two, out string external, operandEntry: "t", extents: extents));
        Assert.Equal("Hab-1+2", external);
    }

    [Theory]
    [InlineData(1, "101001")]      // 6 bits: the second occurrence, which starts at bit 6 of the byte, is cut by its end
    [InlineData(2, "101001010011100")]   // 9 bits of the count, 16 of the record: the fourth occurrence is whole in them, the fifth is not
    public void ABitOccurrenceCutByTheEndOfTheRecord_IsFiller(int bytes, string text)
    {
        // Three bits, then a table of up to six occurrences of three bits. The size of a record is in bytes (§2023:13.18.43.4 GR13).
        int[] bits = [0, 3, 3, 3, 6, 3, 9, 3, 12, 3, 15, 3, 18, 3];
        var plan = new RecordPlan(3, new RecordStep(RecordStepKind.BitRun, 0, 3, default, bits) { VariableItems = 6 });
        var format = new RecordFormat(RecordFormatKinds.Bit, [plan], -1);
        string image = CobolBits.WriteWindow(Bytes(0, 0, 0), 0, "101001010011100101110")[..bytes];
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
        Assert.Equal(text, external);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
        Assert.Equal(bytes, restored.Length);
        Assert.Equal(text, CobolBits.ReadWindow(restored, 0, text.Length));

        // The same bits in items of a fixed layout: the record ends inside one of them.
        var whole = new RecordFormat(RecordFormatKinds.Bit, [new RecordPlan(3, new RecordStep(RecordStepKind.BitRun, 0, 3, default, bits))], -1);
        Assert.Equal(RecordFormat.Failure.PartOfItem, whole.ToExternal(image, out _));
    }

    [Fact]
    public void SelectedIsNational_AsksTheEntryTheClausesSelect()
    {
        // §2023:14.9.40.4 GR7 b: with several entries and SELECT WHEN clauses, the short-record fill is the SELECTED entry's.
        var national = new RecordPlan(4, new RecordStep(RecordStepKind.Raw, 0, 4)) { National = true };
        var plain = new RecordPlan(4, new RecordStep(RecordStepKind.Raw, 0, 4));
        var format = new RecordFormat(RecordFormatKinds.None, [national, plain], selectorOffset: 0)
        {
            Select = Selector(image => image[0] == 'N' ? 0 : image[0] == 'P' ? 1 : -1),
        };
        Assert.True(format.SelectedIsNational(TransferRecord.Undivided("N...")));
        Assert.False(format.SelectedIsNational(TransferRecord.Undivided("P...")));
        Assert.False(format.SelectedIsNational(TransferRecord.Undivided("?...")));   // none selected: the statement that writes it is refused with 45
    }

    /// <summary>The image that holds <paramref name="bytes"/>.</summary>
    private static string Bytes(params byte[] bytes) => string.Concat(bytes.Select(StorageByte.ToChar));

    private static RecordFormat OneItem(RecordStepKind kind, int length, NumProfile p) =>
        new(RecordFormatKinds.Character | RecordFormatKinds.Numeric, [new RecordPlan(length, new RecordStep(kind, 0, length, p))], -1);

    private static NumProfile Of(NumericByteForm form, int digits, int bytes, bool signed) => new()
    {
        Digits = digits, FractionDigits = 0, Signed = signed, ByteForm = form, StorageLength = bytes,
        Truncation = form is NumericByteForm.Binary ? NumericTruncation.BinaryCapacity : NumericTruncation.PackedDecimal,
    };

    /// <summary>The two-byte numeric items: each kind of sign, each byte form, each sign convention.</summary>
    public static TheoryData<string, RecordStepKind, NumProfile, int> TwoByteItems()
    {
        var items = new TheoryData<string, RecordStepKind, NumProfile, int>
        {
            // The width of the text: the item's characters, a sign position where the item has none of its own; two half-bytes a byte; the digits of the largest magnitude.
            { "PIC 99", RecordStepKind.Zoned, Zoned(2), 2 },
            { "PIC S9 SIGN LEADING SEPARATE", RecordStepKind.Zoned, Zoned(1, true, NumericSign.LeadingSeparate), 2 },
            { "PIC S9 SIGN TRAILING SEPARATE", RecordStepKind.Zoned, Zoned(1, true, NumericSign.TrailingSeparate), 2 },
            { "PIC S9(3) PACKED-DECIMAL", RecordStepKind.Numeric, Of(NumericByteForm.Packed, 3, 2, true), 4 },
            { "PIC 9(3) PACKED-DECIMAL", RecordStepKind.Numeric, Of(NumericByteForm.Packed, 3, 2, false), 4 },
            { "PIC 9(3) PACKED-DECIMAL WITH NO SIGN", RecordStepKind.Numeric, Of(NumericByteForm.PackedNoSign, 3, 2, false), 4 },
            { "PIC S9(4) BINARY", RecordStepKind.Numeric, Of(NumericByteForm.Binary, 4, 2, true), 6 },
            { "PIC 9(4) BINARY", RecordStepKind.Numeric, Of(NumericByteForm.Binary, 4, 2, false), 5 },
        };
        foreach (var encoding in Enum.GetValues<SignEncoding>())
            foreach (var sign in new[] { NumericSign.TrailingOverpunch, NumericSign.LeadingOverpunch })
                items.Add($"PIC S99 {sign} {encoding}", RecordStepKind.Zoned, Zoned(2, true, sign) with { SignEncoding = encoding }, 3);
        return items;
    }

    [Theory]
    [MemberData(nameof(TwoByteItems))]
    public void EveryContentOfANumericItem_IsRestored(string name, RecordStepKind kind, NumProfile item, int width)
    {
        // §2023:13.18.24.4 GR11: "restored to the same internal representation". It excepts no content, so all 65,536 are asked.
        var format = OneItem(kind, 2, item);
        for (int content = 0; content <= ushort.MaxValue; content++)
        {
            string image = Bytes((byte)(content >> 8), (byte)content);
            Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
            Assert.True(external.Length == width, $"{name} {content:X4}: [{external}]");
            Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
            Assert.True(image == restored, $"{name} {content:X4}: [{external}]");
        }
    }

    [Theory]
    [InlineData(NumericByteForm.Zoned)]
    [InlineData(NumericByteForm.Packed)]
    public void EveryContentOfANumericItem_IsRestoredThroughACodeSet(NumericByteForm form)
    {
        // §2023:13.18.13.4 GR5: formatting then conversion on output, conversion then formatting on input. EBCDIC has a code for each of the 256 characters.
        Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
        char[] ebcdic = Encoding.GetEncoding(37).GetChars([.. Enumerable.Range(0, 256).Select(b => (byte)b)]);
        bool zoned = form is NumericByteForm.Zoned;
        var step = new RecordStep(zoned ? RecordStepKind.Zoned : RecordStepKind.Numeric, 0, 2, zoned ? Zoned(2, true) : Of(form, 3, 2, true));
        var format = new RecordFormat(RecordFormatKinds.Character | RecordFormatKinds.Numeric, [new RecordPlan(2, step)], -1, ebcdic);
        for (int content = 0; content <= ushort.MaxValue; content++)
        {
            string image = Bytes((byte)(content >> 8), (byte)content);
            Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
            Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
            // DOC-A.1-85 (b): U+009F is the character of the alphabet's highest code unit, which reads back as HIGH-VALUE. A packed item's text never holds it.
            string expected = zoned ? image.Replace('\u009F', NativeCollatingSequence.HighValue) : image;
            Assert.True(expected == restored, $"{form} {content:X4}");
        }
    }

    [Fact]
    public void EveryContentOfANationalNumericItem_IsRestored()
    {
        // The same text in national positions; a character no digit is, in either position, is kept.
        foreach (var sign in new[] { NumericSign.LeadingSeparate, NumericSign.TrailingSeparate, NumericSign.TrailingOverpunch })
        {
            var format = OneItem(RecordStepKind.NationalNumeric, 4, Zoned(sign is NumericSign.TrailingOverpunch ? 2 : 1, true, sign));
            foreach (string content in new[] { "+1", "1-", "-0", "  ", "\0\0", "\u4E2D1", "1}", "12", "\uD83D\uDE00" })
            {
                string image = NationalImage.Bytes(content);
                Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
                Assert.Equal(sign is NumericSign.TrailingOverpunch ? 6 : 4, external.Length);
                Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
                Assert.Equal(image, restored);
            }
        }
    }

    [Theory]
    [InlineData(16, true)]
    [InlineData(16, false)]
    [InlineData(8, true)]
    [InlineData(8, false)]
    public void TheLimitsOfABinaryItem_AreRestored(int bytes, bool signed)
    {
        var format = OneItem(RecordStepKind.Numeric, bytes, Of(NumericByteForm.Binary, bytes == 16 ? 31 : 18, bytes, signed));
        foreach (byte first in new byte[] { 0x00, 0x7F, 0x80, 0xFF })
            foreach (byte rest in new byte[] { 0x00, 0x01, 0xFF })
            {
                string image = Bytes([first, .. Enumerable.Repeat(rest, bytes - 1)]);
                Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
                Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
                Assert.Equal(image, restored);
            }
    }

    public static TheoryData<RecordStepKind, NumProfile, string, string> Texts()
    {
        var zoned = Zoned(2, true);
        var packed = Of(NumericByteForm.Packed, 3, 2, true);
        var unsigned = Of(NumericByteForm.Packed, 3, 2, false);
        return new()
        {
            // docs/conformance/7/DOC-A.1-84.md (b): what each sign position says.
            { RecordStepKind.Zoned, zoned, "1B", "+12" },
            { RecordStepKind.Zoned, zoned, "1K", "-12" },
            { RecordStepKind.Zoned, zoned, "0}", "-00" },
            { RecordStepKind.Zoned, zoned, "12", " 12" },
            { RecordStepKind.Zoned, zoned, "  ", "   " },
            { RecordStepKind.Zoned, Zoned(1, true, NumericSign.TrailingSeparate), "1-", "-1" },
            { RecordStepKind.Numeric, packed, Bytes(0x12, 0x3C), "+123" },
            { RecordStepKind.Numeric, packed, Bytes(0x00, 0x0D), "-000" },
            { RecordStepKind.Numeric, packed, Bytes(0x12, 0x3F), " 123" },
            { RecordStepKind.Numeric, packed, Bytes(0x20, 0x20), "0202" },
            { RecordStepKind.Numeric, packed, Bytes(0xAB, 0xCE), "EABC" },
            { RecordStepKind.Numeric, unsigned, Bytes(0x12, 0x3F), " 123" },
            { RecordStepKind.Numeric, unsigned, Bytes(0x12, 0x3C), "+123" },
        };
    }

    [Theory]
    [MemberData(nameof(Texts))]
    public void TheSignPosition_SaysWhichRepresentationTheItemHolds(RecordStepKind kind, NumProfile item, string image, string text)
    {
        Assert.Equal(RecordFormat.Failure.None, OneItem(kind, 2, item).ToExternal(image, out string external));
        Assert.Equal(text, external);
    }

    [Theory]
    [InlineData(RecordStepKind.Zoned, "+1X")]    // a sign is followed by digits
    [InlineData(RecordStepKind.Zoned, "123")]    // no sign position
    [InlineData(RecordStepKind.Numeric, "C123")] // C is written +
    [InlineData(RecordStepKind.Numeric, "+12G")] // no half-byte
    public void AnExternalNumberNoContentHas_IsNotRepresentable(RecordStepKind kind, string text)
    {
        var item = kind is RecordStepKind.Zoned ? Zoned(2, signed: true) : Of(NumericByteForm.Packed, 3, 2, true);
        Assert.Equal(RecordFormat.Failure.NotRepresentable, OneItem(kind, 2, item).ToInternal(text, out _));
    }

    [Theory]
    [InlineData("+32768")] // the item holds -32768 to +32767
    [InlineData("-32769")]
    [InlineData("-00000")] // two's complement has one zero
    [InlineData(" 00001")]
    public void ABinaryTextOutsideTheItem_IsNotRepresentable(string text) =>
        Assert.Equal(RecordFormat.Failure.NotRepresentable, OneItem(RecordStepKind.Numeric, 2, Of(NumericByteForm.Binary, 4, 2, true)).ToInternal(text, out _));

    private static NumProfile Floating(NumericByteForm form, bool littleEndian) =>
        Float64() with { ByteForm = form, StorageLength = form is NumericByteForm.Ieee32 ? 4 : 8, FloatLittleEndian = littleEndian };

    /// <summary>The bits of a binary64 or binary32 number, and the text DOC-A.1-84 (c) gives it.</summary>
    public static TheoryData<NumericByteForm, ulong, string> FloatContents() => new()
    {
        { NumericByteForm.Ieee64, 0x7FF0_0000_0000_0000, "+Infinity               " },
        { NumericByteForm.Ieee64, 0xFFF0_0000_0000_0000, "-Infinity               " },
        { NumericByteForm.Ieee64, 0x7FF8_0000_0000_0000, "+NaN(8000000000000)     " },
        { NumericByteForm.Ieee64, 0xFFF8_0000_0000_0001, "-NaN(8000000000001)     " },
        { NumericByteForm.Ieee64, 0x7FF0_0000_0000_0001, "+NaN(0000000000001)     " },   // signaling
        { NumericByteForm.Ieee64, 0xFFFF_FFFF_FFFF_FFFF, "-NaN(FFFFFFFFFFFFF)     " },
        { NumericByteForm.Ieee64, 0x8000_0000_0000_0000, "-0.0000000000000000E+000" },
        { NumericByteForm.Ieee64, 0x7FEF_FFFF_FFFF_FFFF, "+1.7976931348623157E+308" },
        { NumericByteForm.Ieee32, 0x7F80_0000, "+Infinity       " },
        { NumericByteForm.Ieee32, 0xFF80_0000, "-Infinity       " },
        { NumericByteForm.Ieee32, 0x7FC0_0000, "+NaN(400000)    " },
        { NumericByteForm.Ieee32, 0x7F80_0001, "+NaN(000001)    " },   // signaling
        { NumericByteForm.Ieee32, 0xFFFF_FFFF, "-NaN(7FFFFF)    " },
        { NumericByteForm.Ieee32, 0x8000_0000, "-0.00000000E+000" },
    };

    [Theory]
    [MemberData(nameof(FloatContents))]
    public void EveryContentOfAFloatingPointItem_HasAText_AndIsRestored(NumericByteForm form, ulong bits, string text)
    {
        int length = form is NumericByteForm.Ieee32 ? 4 : 8;
        foreach (bool littleEndian in new[] { false, true })
        {
            var format = OneItem(RecordStepKind.Float, length, Floating(form, littleEndian));
            string image = Bytes([.. Enumerable.Range(0, length).Select(i => (byte)(bits >> (8 * (littleEndian ? i : length - 1 - i))))]);
            Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
            Assert.Equal(text, external);
            Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
            Assert.Equal(image, restored);
            // A line sequential record loses the spaces at its end.
            Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external.TrimEnd(' '), out string trimmed, spacesLost: true));
            Assert.Equal(image, trimmed);
        }
    }

    [Theory]
    [InlineData("+1.0000000000000000E+999")] // beyond binary64
    [InlineData("+NaN(0000000000000)")]      // a zero fraction is an infinity's
    [InlineData("+NaN(800000000000)")]       // twelve digits
    [InlineData("+NaN")]
    [InlineData("+Infinite")]
    [InlineData(" Infinity")]                // no sign
    public void AFloatingPointTextNoContentHas_IsNotRepresentable(string text) =>
        Assert.Equal(RecordFormat.Failure.NotRepresentable, OneItem(RecordStepKind.Float, 8, Float64()).ToInternal(text.PadRight(24), out _));

    [Fact]
    public void ABinary32NaNText_HoldsTwentyThreeBits() =>
        Assert.Equal(RecordFormat.Failure.NotRepresentable, OneItem(RecordStepKind.Float, 4, Floating(NumericByteForm.Ieee32, false)).ToInternal("+NaN(800000)    ", out _));

    /// <summary>A DISPLAY digit, then a table of up to three occurrences of one two-digit item.</summary>
    private static RecordPlan TableAfterADigit()
    {
        RecordStep Occurrence(int k) => new(RecordStepKind.Zoned, 1 + 2 * (k - 1), 2, Zoned(2));
        return new RecordPlan(7, new RecordStep(RecordStepKind.Zoned, 0, 1, Zoned(1)), Occurrence(1), Occurrence(2), Occurrence(3));
    }

    [Fact]
    public void OccursDependingOn_FormatsTheOccurrencesTheCountReaches_AndRestoresThem()
    {
        // §2002:13.16.36.3 GR7: the count's value is the number of occurrences; §2002:13.16.22.3 GR3, GR9, GR11.
        var format = new RecordFormat(RecordFormatKinds.Character, [TableAfterADigit()], -1);
        string image = Image(2, Zoned(1)) + Image(11, Zoned(2)) + Image(22, Zoned(2));
        Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
        Assert.Equal(1 + 2 + 2, external.Length);   // the third occurrence is not on the medium

        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
        Assert.Equal(image, restored);   // the record area's record ends with the last occurrence it has
    }

    [Theory]
    [InlineData(1)]   // fewer occurrences than the record has
    [InlineData(2)]
    [InlineData(3)]   // more
    public void ARecordWritten_HasTheBytesOfItsImage_WhateverTheCountSays(int count)
    {
        // §2023:13.18.43.4 GR13: the RECORD clause gives the record its size; §2023:14.9.40.4 GR15 b: a sorted record's is "regardless of the content of the data item referenced
        // by the DEPENDING ON phrase".
        string image = Image(count, Zoned(1)) + Image(11, Zoned(2)) + Image(22, Zoned(2));
        foreach (var plan in new[] { TableAfterADigit() })
        {
            var format = new RecordFormat(RecordFormatKinds.Character, [plan], -1);
            Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image, out string external));
            Assert.Equal(image, external);
            Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
            Assert.Equal(image, restored);
            Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image[..1], out external));
            Assert.Equal(1, external.Length);
            Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image[..2], out external));
            Assert.Equal(image[..2], external);   // an unsigned number is its own characters, so the record ends among them (GR13)
            Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out restored));
            Assert.Equal(image[..2], restored);
            Assert.Equal(RecordFormat.Failure.None, format.ToExternal(image + "33XY", out external));
            Assert.Equal(image + "33XY", external);
        }
    }

    [Theory]
    [InlineData(RecordFormatKinds.Character)]
    [InlineData(RecordFormatKinds.None)]
    public void ARecordReadThatIsLongerThanItsEntry_KeepsTheBytesPastIt(RecordFormatKinds kinds)
    {
        // §2002:14.8.29.3 GR13: such a READ is successful; the file's maximum size, not the table's, is where the connector truncates the record.
        var format = new RecordFormat(kinds, [TableAfterADigit()], -1);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal("7112233XY", out string restored));
        Assert.Equal("7112233XY", restored);
    }

    [Theory]
    [InlineData("+1+02", 3)]
    [InlineData("+1", 1)]
    [InlineData("", 0)]
    [InlineData("+1+02+345", -1)]   // the text of the last number is not whole
    [InlineData("+1+0", -1)]
    [InlineData("+", -1)]
    public void ARecordReadThatIsShorterThanItsEntry_HasTheItemsItReaches_AndNoPartOfAReformattedOne(string external, int held)
    {
        // §2023:14.9.30.4 GR14: "the portion of the record area that is to the right of the last valid character read is undefined"; §2023:13.18.24.4 GR9: the items are restored,
        // and a part of the text of a signed number is the text of none (docs/conformance/7/DOC-A.1-84.md).
        var format = new RecordFormat(RecordFormatKinds.Character, [SignedNumbers()], -1);
        Assert.Equal(held < 0 ? RecordFormat.Failure.NotRepresentable : RecordFormat.Failure.None, format.ToInternal(external, out string restored));
        Assert.Equal(Math.Max(held, 0), restored.Length);
    }

    /// <summary>Three signed DISPLAY numbers of one, two and four digits.</summary>
    private static RecordPlan SignedNumbers() => new(7, new RecordStep(RecordStepKind.Zoned, 0, 1, Zoned(1, signed: true)),
        new RecordStep(RecordStepKind.Zoned, 1, 2, Zoned(2, signed: true)), new RecordStep(RecordStepKind.Zoned, 3, 4, Zoned(4, signed: true)));

    [Theory]
    [InlineData(0, "")]
    [InlineData(1, "+1")]
    [InlineData(2, null)]
    [InlineData(3, "+1+02")]
    [InlineData(6, null)]
    [InlineData(7, "+1+02+3456")]
    public void ARecordWrittenThatEndsInsideAReformattedItem_HasNoText(int size, string? text)
    {
        // §2023:13.18.43.4 GR13: the record has the size its RECORD clause gives; no part of a signed number has a representation (GR10, DOC-A.1-84).
        var format = new RecordFormat(RecordFormatKinds.Character, [SignedNumbers()], -1);
        string image = Image(1, Zoned(1, signed: true)) + Image(2, Zoned(2, signed: true)) + Image(3456, Zoned(4, signed: true));
        Assert.Equal(text is null ? RecordFormat.Failure.PartOfItem : RecordFormat.Failure.None, format.ToExternal(image[..size], out string external));
        Assert.Equal(text ?? "", external);
    }

    [Theory]
    [InlineData(0, "")]
    [InlineData(1, "10110011")]
    [InlineData(2, null)]          // the second item is twelve bits
    [InlineData(3, "10110011111000001111")]
    public void ARecordThatEndsBetweenTheItemsOfABitRun_HasTheItemsBeforeItsEnd(int size, string? text)
    {
        var format = new RecordFormat(RecordFormatKinds.Bit, [new RecordPlan(3, new RecordStep(RecordStepKind.BitRun, 0, 3, Bits: [0, 8, 8, 12]))], -1);
        string image = Bytes([0b1011_0011, 0b1110_0000, 0b1111_0000]);
        Assert.Equal(text is null ? RecordFormat.Failure.PartOfItem : RecordFormat.Failure.None, format.ToExternal(image[..size], out string external));
        Assert.Equal(text ?? "", external);
        if (text is null) return;
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(external, out string restored));
        Assert.Equal(image[..size], restored);
        if (text.Length > 0) Assert.Equal(RecordFormat.Failure.NotRepresentable, format.ToInternal(text[..^1], out _));
    }

    [Theory]
    [InlineData(1, "+1", 1)]             // the maximum falls in the first number: its text is whole in the record
    [InlineData(4, "+1+02", 3)]
    [InlineData(5, "+1+02", 3)]
    public void ARecordCutAtTheMaximumSize_HasTheItemsItReaches(int maximum, string read, int held)
    {
        // §2023:14.9.30.4 GR14: the record "is truncated on the right to the maximum size", and the READ is successful.
        var plan = SignedNumbers();
        var format = new RecordFormat(RecordFormatKinds.Character, [plan], -1);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal(plan, read + "+3456", maximum, spacesLost: false, out string restored));
        Assert.Equal(held, restored.Length);
    }

    [Fact]
    public void ALineThatLostSpaces_HasTheCharactersItHolds()
    {
        // §2023:14.9.30.4 GR15: the record area is padded with spaces; the record is what the line holds, as in a file without a FORMAT clause.
        var format = new RecordFormat(RecordFormatKinds.Character, [new RecordPlan(6, new RecordStep(RecordStepKind.Zoned, 0, 2, Zoned(2)), new RecordStep(RecordStepKind.Display, 2, 4))], -1);
        Assert.Equal(RecordFormat.Failure.None, format.ToInternal("12ab", out string restored, spacesLost: true));
        Assert.Equal("12ab", restored);
    }
}

/// <summary>The steps of a record's translation as <c>SequentialConnector.ExternalRecord</c> and <c>InternalRecord</c> take them.</summary>
file static class TranslatedRecord
{
    public static RecordFormat.Failure ToExternal(this RecordFormat format, string image, out string external, int namedEntry = RecordFormat.BySelectWhen,
        string? operandEntry = null, RecordExtents? extents = null, bool fixedForm = false)
    {
        external = "";
        return format.EntryToWrite(image, namedEntry, operandEntry, extents, fixedForm) is not { } entry ? RecordFormat.Failure.NoRecordSelected
            : format.ToExternal(entry, image, out external);
    }

    public static RecordFormat.Failure ToInternal(this RecordFormat format, string external, out string image, string? operandEntry = null, bool spacesLost = false,
        RecordExtents? extents = null, bool fixedForm = false)
    {
        image = "";
        return format.EntryRead(external, operandEntry, extents, fixedForm, out var entry) is not RecordFormat.Failure.None and var refused ? refused
            : format.ToInternal(entry, external, external.Length, spacesLost, out image);
    }
}
