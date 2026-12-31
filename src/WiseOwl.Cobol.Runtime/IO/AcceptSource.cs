// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The ACCEPT system sources (ISO/IEC 1989:2023 §2023:14.9.1): the Format 1 hardware-device read (an 80-character
/// card-image transfer from standard input, GR1-GR5) and the Format 2 temporal readings (DATE / DAY /
/// DAY-OF-WEEK / TIME as the conceptual unsigned-integer values of GR7-GR12). The compiled program calls these;
/// the emitter then stores the result per the statement's rules (device = aligned-left by size, GR3/GR4;
/// temporal = the MOVE rules, GR6).
/// </summary>
[GeneratedCodeCallable]
public static class AcceptSource
{
    /// <summary>The Format 1 transfer size (ISO §2023:14.9.1.4 GR2, implementor-defined per device): one
    /// 80-character card-image record, the NIST-proven convention.</summary>
    public const int RecordSize = 80;

    /// <summary>The one clock read every temporal source makes (once per ACCEPT statement): the run unit's
    /// injectable <see cref="IClock"/>. The default <see cref="SystemClock"/> consults the
    /// <c>WISEOWL_COBOL_CLOCK</c> environment variable so a test run can pin the clock across processes (the
    /// deterministic-clock path), falling back to the local system clock (§2023:14.9.1.4 GR7: "the hardware clock
    /// provides the current date and time"). An in-process test sets <c>RunUnit.Current.Clock</c> instead.</summary>
    private static DateTime Now() => RunUnit.Current.Clock.Now().DateTime;

    /// <summary>DATE: the conceptual 6-digit unsigned integer YYMMDD (ISO §2023:14.9.1.4 GR7).</summary>
    [GeneratedCodeCallable]
    public static long Date()
    {
        DateTime n = Now();
        return n.Year % 100 * 10000L + n.Month * 100L + n.Day;
    }

    /// <summary>DATE YYYYMMDD: the conceptual 8-digit unsigned integer with a four-digit year
    /// (ISO §2023:14.9.1.4 GR8; COBOL-2002+, edition-gated at bind time).</summary>
    [GeneratedCodeCallable]
    public static long DateYYYYMMDD()
    {
        DateTime n = Now();
        return n.Year * 10000L + n.Month * 100L + n.Day;
    }

    /// <summary>DAY, the conceptual 5-digit unsigned integer YYDDD, DDD the day of year 001-366
    /// (ISO §2023:14.9.1.4 GR9, the Julian-style date).</summary>
    [GeneratedCodeCallable]
    public static long Day()
    {
        DateTime n = Now();
        return n.Year % 100 * 1000L + n.DayOfYear;
    }

    /// <summary>DAY YYYYDDD: the conceptual 7-digit unsigned integer with a four-digit year
    /// (ISO §2023:14.9.1.4 GR10; COBOL-2002+, edition-gated at bind time).</summary>
    [GeneratedCodeCallable]
    public static long DayYYYYDDD()
    {
        DateTime n = Now();
        return n.Year * 1000L + n.DayOfYear;
    }

    /// <summary>TIME, the conceptual 8-digit unsigned integer HHMMSScc on the 24-hour clock: hours 00-23,
    /// minutes, seconds, and hundredths of a second (ISO §2023:14.9.1.4 GR11, a system unable to provide fractional
    /// seconds would supply 00; this one derives them from the millisecond reading).</summary>
    [GeneratedCodeCallable]
    public static long Time()
    {
        DateTime n = Now();
        return n.Hour * 1000000L + n.Minute * 10000L + n.Second * 100L + n.Millisecond / 10;
    }

    /// <summary>DAY-OF-WEEK: the conceptual 1-digit unsigned integer where 1 is Monday … 7 is Sunday
    /// (ISO §2023:14.9.1.4 GR12); .NET's <c>DayOfWeek</c> starts at Sunday=0, hence the +6 mod 7 remap.</summary>
    [GeneratedCodeCallable]
    public static long DayOfWeek() => ((int)Now().DayOfWeek + 6) % 7 + 1;

    /// <summary>
    /// The Format 1 device transfer (ISO §2023:14.9.1.4 GR1-GR5): one transfer is one line of standard input, its size
    /// a whole number of 80-character card-image records (GR2, docs/conformance/7 DOC-A.1-5): a line of up to 80
    /// characters is one space-padded record, a longer line consecutive records, each padded. Transfers are read until
    /// <paramref name="width"/> characters are available, and exactly <paramref name="width"/> characters return. A
    /// receiver smaller than a transfer keeps its leftmost characters and the rest of that transfer, the line's later
    /// records included, is ignored (GR4b), so the next ACCEPT begins at a new line; a larger receiver stores the
    /// transfer aligned left and requests the next line for its unoccupied positions (GR4a); end-of-input leaves the
    /// unfilled remainder as spaces. A zero-length receiver still consumes one line and ignores all of its
    /// characters (GR4b's closing sentence).
    /// The standard input is the device for both the FROM-omitted default (GR5) and the CONSOLE / SYSIN
    /// mnemonics (§2023:12.3.7, the implementor's device set; stdin redirection is the process-level seam).
    /// </summary>
    /// <param name="width">The size of the receiver, in characters.</param>
    [GeneratedCodeCallable]
    public static string Device(int width)
    {
        if (width <= 0)
        {
            // GR4b's closing sentence: "If identifier-1 references a zero-length item, all the characters of
            // the transferred data are ignored": the transfer happens (one record is consumed) and every
            // character of it is ignored. Returning without reading would leave the record for the next
            // ACCEPT.
            NextLine();
            return "";
        }
        var sb = new StringBuilder(Math.Max(width, RecordSize));
        while (sb.Length < width)
        {
            string transfer = RecordTransfer();
            if (transfer.Length == 0) break;                               // end of input: the tail space-fills (GR4a)
            sb.Append(transfer);   // the transfer's characters beyond the receiver's remaining need are ignored below (GR4b)
        }
        return sb.Length >= width ? sb.ToString(0, width) : sb.ToString().PadRight(width);
    }

    /// <summary>ACCEPT OMITTED (GnuCOBOL's, an extension): the run unit waits for the next line of the standard input, which is discarded. At the end of the
    /// input nothing is left to wait for and the program goes on.</summary>
    [GeneratedCodeCallable]
    public static void Discard() => NextLine();

    /// <summary>The next line of standard input. The run unit may wait here as long as its operator does, so the records in its files'
    /// input-output areas go to the operating environment first. A Unix terminal gets its own echo and line editing back when a signal ends that
    /// wait only in a process that watches the signal (<see cref="UnwoundlessEnds"/>).</summary>
    private static string? NextLine()
    {
        RunUnit.Current.Files.ReleaseWaitingRecords();
        if (!Console.IsInputRedirected) UnwoundlessEnds.Watch();
        return Console.In.ReadLine();
    }

    /// <summary>
    /// One Format 1 device transfer to a receiver of fixed size (ISO §2023:14.9.1.4 GR2, docs/conformance DOC-A.1-5): the next line of standard
    /// input, padded with spaces to a whole number of 80-character card-image records, at least one; the empty string at the end of the input,
    /// where nothing is transferred. <see cref="Device"/> repeats it until the receiver is full (GR4a).
    /// </summary>
    private static string RecordTransfer()
    {
        string? line = NextLine();
        if (line is null) return "";
        int records = Math.Max(1, (line.Length + RecordSize - 1) / RecordSize);
        return line.PadRight(records * RecordSize);
    }

    /// <summary>
    /// The new content of a dynamic-length receiver of Format 1, whose current length is <paramref name="length"/>. Its transfer is the characters of the next
    /// line as entered, with no padding (ISO §2023:14.9.1.4 GR2, docs/conformance DOC-A.1-5), and the item's length is that content's (§2023:8.5.1.10.4,
    /// §2014:8.5.1.7.3): zero for an empty line, and at the end of the input, where nothing is transferred. It never requests a second line (D-DL2). A transfer
    /// that exceeds the item's <paramref name="maximum"/> size is GR4b's (§2014:14.9.1.3 GR4b): an item of length zero is a zero-length item (§2023:8.5.4 item 4)
    /// and "all the characters of the transferred data are ignored"; any other keeps the leftmost characters, which the dynamic-length store cuts at the maximum
    /// (<c>CobolDynString.Store</c>).
    /// </summary>
    /// <param name="length">The receiver's current length, in characters.</param>
    /// <param name="maximum">The receiver's maximum length, in characters.</param>
    [GeneratedCodeCallable]
    public static string DeviceContent(int length, int maximum)
    {
        string line = NextLine() ?? "";
        return line.Length > maximum && length == 0 ? "" : line;
    }

    /// <summary>The Format 1 device transfer into a FIXED-POINT numeric receiver under the decimal device form
    /// (<c>--numeric-display decimal</c>, the default): ISO §2023:14.9.1.4 GR1's implementor-defined conversion
    /// is <see cref="DeviceNumber.ParseDeviceDecimal"/>, the inverse of DISPLAY's. The transfer is the receiver's own
    /// <paramref name="size"/> characters whatever its usage (GR3 / GR4b, the leftmost <paramref name="size"/>
    /// characters of a longer record are converted and the rest ignored; the size is the characters in standard data
    /// format, §1985:IV.4.3.4: the digit positions plus a SIGN SEPARATE position, a binary or packed item's included).
    /// GR1 leaves the conversion to the implementor, never which characters are converted. Returns the item's unscaled value.</summary>
    /// <param name="receiver">The description of the receiver.</param>
    /// <param name="size">The size of the receiver, in characters.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA is in effect.</param>
    [GeneratedCodeCallable]
    public static Int128 DeviceNumeric(in NumProfile receiver, int size, bool commaMode) =>
        DeviceNumber.ParseDeviceDecimal(Device(size), receiver, commaMode);

    /// <summary>The Format 1 device transfer into a floating-point receiver (COMP-1 / COMP-2 / float-*): the
    /// ISO §2023:14.9.1.4 GR1 conversion ("Any conversion of data required between the device and the data item
    /// referenced by identifier-1 is defined by the implementor"), documented as docs/conformance/7 DOC-A.1-1.
    /// A float item has no character positions to size a window by (§2023:13.16.3 SR8, the PICTURE clause
    /// shall not be specified for a float-short / float-long / float-extended item), so the transfer is exactly one record (GR2, DOC-A.1-5, <see cref="RecordSize"/>), and its
    /// characters are read as the inverse of the DISPLAY conversion (DOC-A.1-56, the invariant-culture
    /// shortest-round-trip image), which is the NUMVAL-F argument format of the edition in effect: optional sign, digits with an
    /// optional period decimal point, an optional <c>E</c>±exponent, leading/trailing spaces ignored. The edition's rules are
    /// <paramref name="exponentDigits"/> and <paramref name="embeddedSpacesIgnored"/>, the same arguments the compiled
    /// FUNCTION NUMVAL-F and TEST-NUMVAL-F pass (§2002:15.56.2 AR1 at 2002: one to three exponent digits and no embedded
    /// space; §2014:15.64.2 AR1 and AR5 from 2014: one to four, and a space inside the exponent or before the first digit
    /// ignored). A record
    /// that does not conform (TEST-NUMVAL-F non-zero, an all-space record included) converts to zero and sets
    /// no exception condition, the float twin of the fixed-point arm's "a non-digit contributes no digit". The
    /// value is converted once into the receiver's own format (ISO §2023:14.6.8.3 GR2): the correctly
    /// rounded binary64 <see cref="NumvalFunctions.NumvalFDouble"/> returns, or for a binary32 receiver
    /// (<paramref name="single"/>) the correctly rounded binary32 <see cref="NumvalFunctions.NumvalFSingle"/> returns,
    /// widened exactly so the emitter's <c>(float)</c> cast is not a second rounding.</summary>
    /// <param name="single">Whether the receiver is a binary32 item; otherwise it is binary64.</param>
    /// <param name="exponentDigits">The most digits an exponent can have.</param>
    /// <param name="embeddedSpacesIgnored">Whether spaces inside the number are ignored.</param>
    [GeneratedCodeCallable]
    public static double DeviceFloat(bool single, int exponentDigits, bool embeddedSpacesIgnored)
    {
        string record = Device(RecordSize);
        if (NumvalFunctions.TestNumvalF(record, exponentDigits: exponentDigits, embeddedSpacesIgnored: embeddedSpacesIgnored) != 0) return 0d;
        return single
            ? NumvalFunctions.NumvalFSingle(record, exponentDigits: exponentDigits, embeddedSpacesIgnored: embeddedSpacesIgnored)
            : NumvalFunctions.NumvalFDouble(record, exponentDigits: exponentDigits, embeddedSpacesIgnored: embeddedSpacesIgnored);
    }

    /// <summary>The Format 1 device transfer into a BOOLEAN receiver (ISO §2023:14.9.1.4 GR1, conversion between
    /// the device and the data item is implementor-defined): each transferred character <c>'1'</c> converts to
    /// boolean one and every other character (a <c>'0'</c>, a pad space, any other device character) to
    /// boolean zero, so the receiver's §2023:13.18.40.4 GR14 <c>'0'</c>/<c>'1'</c> representation invariant holds
    /// for any input. SR1 does not exclude a boolean receiver, so this path is conforming source. The conversion is
    /// the one rule of <see cref="CobolBool.FromCharacters"/> (D-B5), the one every other store into a boolean item applies.</summary>
    /// <param name="width">The number of boolean positions of the receiver.</param>
    [GeneratedCodeCallable]
    public static string DeviceBoolean(int width) => CobolBool.FromCharacters(Device(width));
}
