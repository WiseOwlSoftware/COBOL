// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using static WiseOwl.Cobol.Runtime.Intrinsics.DateTimeFormat;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>The reading of a formatted date, time of day or both by its §2023:15.3 format: what INTEGER-OF-FORMATTED-DATE, SECONDS-FROM-FORMATTED-TIME
/// and TEST-FORMATTED-DATETIME ask (§2023:15.48, §2023:15.79, §2023:15.92). Its reverse is <see cref="DateTimeFormatter"/>.</summary>
internal static class DateTimeParser
{
    /// <summary>Walk <paramref name="data"/> against <paramref name="format"/>, validating every §2023:15.3 separator
    /// and range. Returns 0 when fully valid, else the 1-based position of the first character at which an error can
    /// be determined (§2023:15.92.4, per-digit range narrowing: "20051314"/YYYYMMDD ⇒ 6, "15990316" ⇒ 2). On success
    /// fills the integer date form + seconds×10^f + fraction digit count.</summary>
    /// <remarks><para>Two determinations apply to this method, both written down at
    /// <c>docs/conformance</c> §3 <b>D-TFD1</b> / <b>D-TFD2</b>.</para>
    /// <list type="bullet">
    /// <item><b>argument-2 shorter than the format.</b> Each <c>pos >= data.Length</c> exit answers
    /// <c>data.Length + 1</c>, one position past the last, the position AT which the error was detected.
    /// §2023:15.92.4 RV1 says "the ordinal character position at which the first error in argument-2 was detected",
    /// not "the position of the character in error" (which is how §2023:15.93.4 RV1b words the other case), and
    /// §2023:15.93.4 RV1c gives the standard's own answer for an argument that is valid but incomplete:
    /// <c>(FUNCTION LENGTH (argument-1) + 1)</c>. D-TFD1 adopts it so the two TEST- functions answer the same
    /// shape the same way.</item>
    /// <item><b>The §2023:15.92.4 NOTE's lowercase format.</b> The NOTE writes
    /// <c>FUNCTION TEST-FORMATTED-DATETIME ("yyyymmdd", A-DATE)</c>, which this implementation rejects at bind
    /// time: <see cref="DateTimeFormat.Tokenize"/> and <c>DateTimeFormatGrammar</c> are case-sensitive because §2023:15.3.1.2 is
    /// normative about case ("four uppercase 'Y' characters") and a NOTE is not. D-TFD2 records that the NOTE's
    /// own program does not compile here and that every fixture spells the format in uppercase.</item>
    /// </list></remarks>
    /// <param name="format">The date or time format.</param>
    /// <param name="data">The characters to read.</param>
    /// <param name="integerDate">The date in integer date form, or 0 when the format has no date or the data is not
    /// valid.</param>
    /// <param name="secondsScaled">The seconds past midnight, unscaled at <paramref name="fracDigits"/>.</param>
    /// <param name="fracDigits">The number of fraction digits the format has for the seconds.</param>
    /// <param name="dateRepresentable">False when the data is valid per the format but the date it denotes has no
    /// integer date form (§2023:15.5.2's 3,067,671 ceiling, see <see cref="IntegerDateForm.Max"/>). Distinct from the return
    /// value on purpose: only the caller that must produce an integer date form cares, so TEST-FORMATTED-DATETIME
    /// still answers 0 (§2023:15.92.4, it reports "the ordinal character position at which the first error … was
    /// detected", and no character of "9999W526" is in error; the identical '6' in "2009W526" is valid) and
    /// SECONDS-FROM-FORMATTED-TIME still returns its seconds.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    internal static int Analyze(string format, string data, out long integerDate, out Int128 secondsScaled,
                               out int fracDigits, out bool dateRepresentable, bool leapSecond = false)
    {
        integerDate = 0; secondsScaled = 0; fracDigits = 0; dateRepresentable = true;
        if (DateTimeFormat.Of(format) is not { } parsed) return 1;

        int pos = 0;
        int yy = 0, mo = 0, dm = 0, doy = 0, wk = 0, wd = 0, hh = 0, mi = 0, ss = 0;
        long frac = 0; bool offZero = false;

        foreach (var s in parsed.Segments)
        {
            if (!s.IsField)
            {
                if (!s.InData) continue;                              // phantom separator (basic decimal), no data char
                if (pos >= data.Length || data[pos] != s.Sep) return pos + 1;
                pos++; continue;
            }
            if (s.Field == Fld.OffSign)
            {
                if (pos >= data.Length) return pos + 1;
                char c = data[pos];
                if (c is not ('+' or '-')) { if (c == '0') offZero = true; else return pos + 1; }
                pos++; continue;
            }
            (int lo, int hi) = s.Field switch
            {
                Fld.Year       => (IntegerDateForm.FirstYear, IntegerDateForm.LastYear),   // §2023:15.3.1.3 (> 1600)
                Fld.Month      => (1, 12),
                Fld.DayOfMonth => (1, IntegerDateForm.DaysInMonth(IntegerDateForm.ClampYear(yy), Math.Clamp(mo, 1, 12))),
                Fld.DayOfYear  => (1, IntegerDateForm.DaysInYear(IntegerDateForm.ClampYear(yy))),
                Fld.Week       => (1, LongIsoYear(IntegerDateForm.ClampYear(yy)) ? 53 : 52),
                Fld.WeekDay    => (1, 7),
                Fld.Hour       => (0, 23),                            // §2023:15.3.3.3, "a value from 00 to 23 inclusive"
                // Two clauses meet on this one arm. §2023:15.3.3.3
                // governs the common time format by its own words, so it answers for Fld.Minute alone; the
                // offset subfields are §2023:15.3.3.6.2's, "The offset-minutes subfield of the data associated with
                // a basic or extended offset time format shall contain a value from 00 to 59 inclusive". The
                // bounds coincide.
                Fld.Minute or Fld.OffMinute => (0, 59),               // §2023:15.3.3.3 (minute) / §2023:15.3.3.6.2 (offset-minutes)
                Fld.Second     => (0, leapSecond ? 60 : 59),          // §2023:15.3.3.3: "less than 61 when the LEAP-SECOND directive with the ON phrase is in effect"
                Fld.OffHour    => (0, 23),                            // §2023:15.3.3.6.2: "offset-hours … a value from 00 to 23 inclusive"
                _              => (0, int.MaxValue),                  // Fraction: digits only
            };
            if (offZero && s.Field is Fld.OffHour or Fld.OffMinute) hi = 0;   // §2023:15.3.3.6.1: zero sign ⇒ zero magnitude

            // Wide accumulator: the seconds fraction subfield may carry up to 18 digits
            // (docs/conformance item 202), and a 32-bit local would wrap modulo 2^32 before the widening
            // assignment, SECONDS-FROM-FORMATTED-TIME at ten fractional digits would be wrong by exactly that wrap.
            long val = 0;
            for (int k = 0; k < s.Width; k++)
            {
                if (pos >= data.Length) return pos + 1;              // ran out of data
                char c = data[pos];
                if (c is < '0' or > '9') return pos + 1;             // non-digit
                val = val * 10 + (c - '0');
                if (s.Field != Fld.Fraction)                         // per-digit range narrowing (§2023:15.92.4)
                {
                    long mn = val, mx = val;
                    for (int r = 0; r < s.Width - 1 - k; r++) { mn *= 10; mx = mx * 10 + 9; }
                    if (mx < lo || mn > hi) return pos + 1;          // provably out of range at this digit
                }
                pos++;
            }
            switch (s.Field)
            {
                // The non-Fraction subfields are per-digit range-narrowed to ≤ 4 digits above: the (int)
                // casts are lossless; only Fraction (up to 18 digits, item 202) needs the wide carrier.
                case Fld.Year: yy = (int)val; break;      case Fld.Month: mo = (int)val; break;
                case Fld.DayOfMonth: dm = (int)val; break; case Fld.DayOfYear: doy = (int)val; break;
                case Fld.Week: wk = (int)val; break;      case Fld.WeekDay: wd = (int)val; break;
                case Fld.Hour: hh = (int)val; break;      case Fld.Minute: mi = (int)val; break;
                case Fld.Second: ss = (int)val; break;
                case Fld.Fraction: frac = val; fracDigits = s.Width; break;
            }
        }
        if (pos != data.Length) return pos + 1;                       // trailing data: the first extra char is the error

        bool hasWeek = parsed.HasWeek, hasOrd = parsed.HasDayOfYear, hasCal = parsed.HasDayOfMonth;
        if (hasCal) integerDate = IntegerDateForm.Of(new DateTime(yy, mo, dm));
        else if (hasOrd) integerDate = IntegerDateForm.Of(new DateTime(yy, 1, 1).AddDays(doy - 1));
        // The week date is computed in integer arithmetic, not via ISOWeek.ToDateTime.
        // `ISOWeek.ToDateTime(9999, 52, Saturday)` is 10000-01-01 and throws
        // ArgumentOutOfRangeException: it would be a raw CLR fault escaping from three intrinsics, where §2023:15.3 AR14 permits
        // only EC-ARGUMENT-FUNCTION or the implementor-defined result. The input is VALID (every §2023:15.3.1.7 subfield
        // rule is met), so the fault cannot be prevented by tightening the range table; the arithmetic must simply
        // not overflow. Week 1 is the week containing Jan 4 (§2023:15.3.1.7: "The first week of a given year is the week
        // that includes January 4"), so its Monday is Jan 4 minus its ISO weekday-1 (always well inside range)
        // and every later day is that Monday plus a plain integer day count.
        else if (hasWeek)
        {
            var jan4 = new DateTime(yy, 1, 4);
            int isoDow = ((int)jan4.DayOfWeek + 6) % 7;                  // Monday = 0 … Sunday = 6
            long week1Monday = IntegerDateForm.Of(jan4) - isoDow;        // integer date form of week 1's Monday
            integerDate = week1Monday + ((long)wk - 1) * 7 + (wd - 1);
        }

        // §2023:15.5.2: a value in integer date form "shall be greater than zero and shall be less than or equal to
        // … 3,067,671". A date whose subfields are each permissible can still have no integer date form; the caller
        // that must produce one raises EC-ARGUMENT-FUNCTION (§2023:15.3 AR14, "an incorrect value for that argument
        // OR FOR THE RETURNED VALUE"), while the callers that only validate the format are unaffected.
        // Applied to every path, not just the week one: the calendar and ordinal paths are bounded anyway
        // because the range table correlates day-with-month and day-of-year-with-year ("99990231" and
        // "9999366" are both rejected at the right character). This keeps representability a property of one check
        // rather than of three separate range expressions that must each stay right.
        dateRepresentable = IntegerDateForm.Contains(integerDate) || (!hasCal && !hasOrd && !hasWeek);

        secondsScaled = (Int128)((long)hh * 3600 + mi * 60 + ss) * Pow10.AsWide(fracDigits) + frac;  // §2023:15.79.4 - Int128: 86 400 x 10^18 is 8.6E+22, past long
        return 0;
    }

    private static bool LongIsoYear(int y) => ISOWeek.GetWeeksInYear(y) == 53;   // §2023:15.3.1.7: a "long" ISO year has 53 weeks
}
