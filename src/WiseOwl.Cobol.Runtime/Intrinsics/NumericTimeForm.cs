// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The standard numeric time form (§2023:15.5.5), owned by one type as <see cref="IntegerDateForm"/> owns the date forms: "a numeric value representing
/// seconds past midnight", at least zero and below 86,400, or below 86,401 with the LEAP-SECOND directive ON (§2023:7.3.17.4 GR4, GR5). Every function
/// that takes such a value asks these members whether it is one and which hour, minute and second it is.
/// </summary>
internal static class NumericTimeForm
{
    /// <summary>The same screen for another function's argument-1 (LOCALE-TIME-FROM-SECONDS, §2023:15.54.3 AR1, "a numeric
    /// value in standard numeric time form"): one rule, one place.</summary>
    internal static bool SecondsOutOfStandardFormFor(string fn, Int128 secUnscaled, int secScale, bool leapSecond)
        => SecondsOutOfStandardForm(fn, "argument-1", secUnscaled, secScale, leapSecond);

    /// <summary>The (unscaled, scale) form of the screen: the exact carrier's spelling of the same value, lifted
    /// through <see cref="CobolDec.From"/> (exact for every fixed-point operand, §2023:8.8.1.5.2 GR1) so that both
    /// carriers ask one comparison and cannot drift in their answer or their message
    /// (one rule written into two bodies is corrected in only one).</summary>
    internal static bool SecondsOutOfStandardForm(string fn, string argName, Int128 secUnscaled, int secScale, bool leapSecond)
        => SecondsOutOfStandardForm(fn, argName, CobolDec.From(secUnscaled, secScale), leapSecond);

    /// <summary>§2023:15.41.3 AR3 / §2023:15.40.3 AR4: the seconds argument "shall be a value in STANDARD NUMERIC TIME FORM".
    /// The §2023:7.3.17 LEAP-SECOND directive defines that range, GR5 (OFF, the implied default): "greater than or
    /// equal to zero and less than 86,400"; GR4 (ON): "less than 86,401", the compilation group's directive state
    /// arrives as <paramref name="leapSecond"/>. The bound is tied to the directive rather than to the number of seconds in a day, which is why
    /// it is cited here rather than written as a bare 86400.
    /// <para>Without this screen a seconds argument of, say, 100000 would produce <c>hh = 27</c>, a fabricated
    /// time with no exception condition, the same failure mode as an offset past 1439 minutes.</para>
    /// <para>The comparison is exact and is asked on the decimal carrier:
    /// <c>CobolDec.Compare</c> aligns at either operand's own exponent, so neither side is rescaled. It does not
    /// scale the bound up (<c>86 400 × 10^secScale</c>) which is exact only while that product fits
    /// <see cref="Int128"/> and would wrap past secScale 33; scaling the VALUE down instead would truncate and
    /// silently admit a fractional overshoot.</para></summary>
    internal static bool SecondsOutOfStandardForm(string fn, string argName, CobolDec sec, bool leapSecond)
    {
        // §2023:7.3.17.4 GR5 (OFF): [0, 86 400); GR4 (ON): [0, 86 401), the leap second at the end of the day.
        int bound = leapSecond ? 86401 : 86400;
        // CobolDec.Compare aligns exactly at either operand's exponent, so no bound is scaled up into the
        // carrier's headroom (`bound * 10^secScale` would wrap past secScale 33) and no value is scaled
        // down, which would truncate a fractional overshoot into range.
        if (sec.Sig >= 0 && CobolDec.Compare(sec, CobolDec.From(bound, 0)) < 0) return false;
        RunUnit.Current.Exceptions.Arguments.ArgumentError(
            $"{fn} {argName} is not in standard numeric time form: the value shall be >= 0 and < {bound:N0} "
            + $"(ISO {(leapSecond ? "§2023:7.3.17.4 GR4, LEAP-SECOND ON" : "§2023:7.3.17.4 GR5, LEAP-SECOND OFF")})");
        return true;
    }

    /// <summary>The one reading of a whole number of seconds past midnight as hours, minutes and seconds, shared by
    /// every function that shows a standard numeric time form (FORMATTED-TIME, FORMATTED-DATETIME, and
    /// LOCALE-TIME-FROM-SECONDS): under <c>&gt;&gt;LEAP-SECOND ON</c> (§2023:7.3.17.4 GR4) a value in
    /// [86 400, 86 401) is the day's leap second and is the time 23:59:60 (§2023:15.3.3.3, the seconds subfield may be
    /// 60); OFF never admits such a value (<see cref="SecondsOutOfStandardForm(string, string, CobolDec, bool)"/>
    /// has already refused it). LOCALE-TIME-FROM-SECONDS must not read 86 400 as <c>24:00:00</c> (a time the day does not
    /// have): §2023:15.54.4 RV2 returns "a character-string containing hours, minutes, and seconds of the time specified by argument-1",
    /// which for the leap second are 23, 59 and 60, exactly what FORMATTED-TIME presents for the same value.
    /// <para>FORMATTED-TIME and FORMATTED-DATETIME may shift the time by a UTC offset first (§2023:15.40.4 RV2 / §2023:15.41.4
    /// r2), so <see cref="DateTimeFormatter.EmitFormatted"/> sets the leap second aside before the shift, reads the shifted second it
    /// extends here, and shows that minute's second as 60.</para></summary>
    internal static (int Hours, int Minutes, int Seconds) TimeOfDay(long wholeSeconds, bool leapSecond) =>
        leapSecond && wholeSeconds >= 86400
            ? (23, 59, 60 + (int)(wholeSeconds - 86400))
            : ((int)(wholeSeconds / 3600), (int)(wholeSeconds % 3600 / 60), (int)(wholeSeconds % 60));

    /// <summary>A seconds argument with a trailing-P PICTURE has a negative scale (PictureAnalyzer:
    /// scale = -trailingP): <c>PIC 9(3)PP</c> holding 36000 is the unscaled 360 at scale -2. Every body below that
    /// splits the value with a power of ten reads it as whole seconds first - <c>Pow10.AsWide(-2)</c> would answer 1
    /// and FORMATTED-TIME would render 00:06:00 for ten o'clock. Called AFTER the §2023:7.3.17.4 screen, so the value is a
    /// standard numeric time form (below 86 401 seconds) and the multiplication cannot leave the carrier.</summary>
    internal static void WholeSecondsAtScale(ref Int128 secUnscaled, ref int secScale)
    {
        if (secScale >= 0) return;
        secUnscaled *= Pow10.AsWide(-secScale);
        secScale = 0;
    }
}
