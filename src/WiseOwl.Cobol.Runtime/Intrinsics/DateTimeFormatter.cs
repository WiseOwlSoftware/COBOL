// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using static WiseOwl.Cobol.Runtime.Intrinsics.DateTimeFormat;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>The image of a date, of a time of day or of both in a §2023:15.3 format: what FORMATTED-DATE, FORMATTED-TIME, FORMATTED-DATETIME and
/// FORMATTED-CURRENT-DATE return (§2023:15.38 to §2023:15.41). Its reverse is <see cref="DateTimeParser"/>.</summary>
internal static class DateTimeFormatter
{
    /// <summary>Emit a formatted value from integer date form + seconds-past-midnight (unscaled/scale) + a UTC
    /// offset in minutes (§2023:15.38-15.41). An OMITTED offset arrives as 0: §2023:15.40.3 AR7 / §2023:15.41.3 AR6 evaluate the
    /// function "as though 0 were specified", so the omitted and the written 0 are one value on one path
    /// (a separate "has offset" flag would skip the UTC adjustment for the omitted form only, and the two
    /// forms would disagree on the leap second). A date-only / time-only format ignores the components it does not
    /// reference. An ill-formed format sets EC-ARGUMENT-FUNCTION and yields the §2023:15.3 default "".</summary>
    internal static string EmitFormatted(string format, long integerDate, Int128 secUnscaled, int secScale,
                                        long offsetMinutes, bool leapSecond = false)
    {
        if (DateTimeFormat.Of(format) is not { } parsed)
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                $"'{format}' is not a valid ISO 1989 date/time format (§2023:15.3; Wise Owl COBOL's conformance statement, DOC-A.1-90)");
        bool isUtc = parsed.IsUtc, hasDate = parsed.HasDate, hasTime = parsed.HasTime;

        // The seconds value arrives as Int128 unscaled + scale, because a `long` would silently wrap a wide-PICTURE
        // argument's unscaled form and fabricate an in-range time from a legal value. A scale beyond 18 is first reduced exactly (truncation, a format's fraction field is at most
        // 18 's' wide, docs/conformance item 202, so nothing renderable is lost): that bounds the decimal split's
        // divisor at 10^18 (a long) and the post-validation value at < 86,400 × 10^18 ≈ 8.6e22, inside
        // decimal's 28-digit significand, so the split below is exact.
        NumericTimeForm.WholeSecondsAtScale(ref secUnscaled, ref secScale);
        if (secScale > 18)
        {
            secUnscaled = CobolNum.Rescale(secUnscaled, secScale, 18, CobolRounding.Truncation);
            secScale = 18;
        }
        decimal secs = (decimal)secUnscaled / (decimal)(long)Pow10.AsWide(secScale);
        // The leap second is second 60 of its minute, never a second of the next day. Under
        // >>LEAP-SECOND ON a value in [86 400, 86 401) is the day's leap second (§2023:7.3.17.4 GR4), the time 23:59:60
        // (§2023:15.3.3.3: the seconds subfield is below 61). It is set aside as the second it extends, 23:59:59 plus its
        // fraction, before the §2023:15.40.4 RV2 / §2023:15.41.4 RV2 UTC adjustment, so the modular day roll below never reads
        // it as 00:00 of the next day; the adjusted minute (an offset is whole minutes, so its second is still 59)
        // shows it as second 60 again.
        bool leap = leapSecond && secs >= 86400m;
        if (leap) secs -= 1m;
        long day = integerDate;
        if (hasTime && isUtc)                                           // §2023:15.40/41 r2: a UTC format displays local − offset
        {
            secs -= offsetMinutes * 60m;
            while (secs < 0) { secs += 86400m; day--; }
            while (secs >= 86400m) { secs -= 86400m; day++; }
            // §2023:15.40.4 RV2's adjustment can carry the date across the integer-date-form range: argument-2 was
            // validated 1..3,067,671 (§2023:15.5.2) before the roll, and the rolled day is what the date fields
            // render (unchecked, 3,067,671 with a westward offset would fault in the epoch arithmetic below, and day 0
            // would emit year 1600, violating §2023:15.3.1.3 "greater than 1600"). A rolled date outside the form is EC-ARGUMENT-FUNCTION and the §2023:15.3 default, exactly
            // as an out-of-range argument-2 is; a TIME-ONLY format never reads the day, so it rolls freely.
            if (hasDate && !IntegerDateForm.Contains(day))
                return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                    $"the UTC adjustment (§2023:15.40.4 RV2) moves the date to integer date form {day}, outside "
                    + "1..3,067,671 (§2023:15.5.2) — the year would leave the §2023:15.3.1.3 range 1601..9999");
        }

        int yy = 0, mo = 0, dm = 0, doy = 0, isoY = 0, isoW = 0, isoD = 0;
        if (hasDate)
        {
            DateTime dt = IntegerDateForm.ToDate(day);
            yy = dt.Year; mo = dt.Month; dm = dt.Day; doy = dt.DayOfYear;
            isoY = ISOWeek.GetYear(dt); isoW = ISOWeek.GetWeekOfYear(dt);
            isoD = ((int)dt.DayOfWeek + 6) % 7 + 1;                    // Mon=1..Sun=7 (§2023:15.3.1.7)
        }
        long tot = (long)Math.Floor(secs);
        var (hh, mi, ss) = NumericTimeForm.TimeOfDay(tot, leapSecond: false);
        if (leap) ss = 60;
        decimal frac = secs - tot;
        long offMag = Math.Abs(offsetMinutes);
        int oh = (int)(offMag / 60), om = (int)(offMag % 60);
        char osign = offsetMinutes >= 0 ? '+' : '-';                   // §2023:15.3.3.6.1: '+' = local at/ahead of UTC
        bool week = parsed.HasWeek;

        // One buffer of the image's exact length; each field is its value's digits, zero-filled to the field's width.
        var values = new FieldValues(week ? isoY : yy, mo, dm, doy, isoW, isoD, hh, mi, ss, frac, osign, oh, om);
        return string.Create(parsed.ImageLength, (parsed.Segments, values), static (image, state) =>
        {
            var (segments, v) = state;
            int at = 0;
            foreach (var s in segments)
            {
                if (!s.IsField) { if (s.InData) image[at++] = s.Sep; continue; }
                if (s.Field == Fld.OffSign) { image[at++] = v.OffSign; continue; }
                long field = s.Field switch
                {
                    Fld.Year => v.Year, Fld.Month => v.Month, Fld.DayOfMonth => v.DayOfMonth, Fld.DayOfYear => v.DayOfYear,
                    Fld.Week => v.Week, Fld.WeekDay => v.WeekDay, Fld.Hour => v.Hour, Fld.Minute => v.Minute, Fld.Second => v.Second,
                    Fld.Fraction => (long)(v.Fraction * (decimal)(long)Pow10.AsWide(s.Width)),
                    Fld.OffHour => v.OffHour, Fld.OffMinute => v.OffMinute,
                    _ => throw new System.Diagnostics.UnreachableException($"no value for the format field {s.Field}"),
                };
                WriteDigits(image.Slice(at, s.Width), field);
                at += s.Width;
            }
        });
    }

    /// <summary>The subfield values one formatted image is written from (<see cref="EmitFormatted"/>); <see cref="Year"/> is the ISO
    /// week-based year when the format has a week field (§2023:15.3.1.7).</summary>
    private readonly record struct FieldValues(int Year, int Month, int DayOfMonth, int DayOfYear, int Week, int WeekDay,
        int Hour, int Minute, int Second, decimal Fraction, char OffSign, int OffHour, int OffMinute);

    /// <summary>The non-negative <paramref name="value"/> as exactly <c>digits.Length</c> decimal digits, zero-filled on the left. Every
    /// caller's value fits its field (the subfield ranges of §2023:15.3.1 and §2023:15.3.3, and a fraction below 10^width).</summary>
    private static void WriteDigits(Span<char> digits, long value)
    {
        for (int i = digits.Length - 1; i >= 0; i--)
        {
            digits[i] = (char)('0' + (int)(value % 10));
            value /= 10;
        }
    }
}
