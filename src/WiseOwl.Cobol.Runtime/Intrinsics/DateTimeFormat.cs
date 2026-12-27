// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>A §2023:15.3 format, parsed once. Rule 1 of every function that takes one (§2023:15.38.3,
/// §2023:15.39.3, §2023:15.40.3, §2023:15.41.3, §2023:15.48.3, §2023:15.79.3, §2023:15.92.3) makes argument-1 a literal, so its
/// segments and the facts the emitter and the analyzer read off them are a pure function of a compile-time constant: they are
/// computed by <see cref="Tokenize"/> on the first call that names the literal and read from <see cref="Formats"/> after it.
/// <see cref="ImageLength"/> is the formatted value's exact length, so <see cref="DateTimeFormatter.EmitFormatted"/> writes one buffer.
/// One parse feeds the formatter and <see cref="DateTimeParser"/>.</summary>
internal sealed class DateTimeFormat(DateTimeFormat.Seg[] segments)
{
    /// <summary>The fields of a format (§2023:15.3).</summary>
    internal enum Fld { Year, Month, DayOfMonth, DayOfYear, Week, WeekDay, Hour, Minute, Second,
                        Fraction, OffSign, OffHour, OffMinute }

    /// <summary>A format segment: a data-bearing/phantom separator (Sep + InData) or a numeric field (Field + Width).</summary>
    internal readonly record struct Seg(bool IsField, Fld Field, int Width, char Sep, bool InData);

    public Seg[] Segments { get; } = segments;
    public bool IsUtc { get; } = segments.Any(s => !s.IsField && s.Sep == 'Z');
    public bool HasDate { get; } = segments.Any(s => s.IsField && s.Field == Fld.Year);
    public bool HasTime { get; } = segments.Any(s => s.IsField && s.Field == Fld.Hour);
    public bool HasWeek { get; } = segments.Any(s => s.IsField && s.Field == Fld.Week);
    public bool HasDayOfYear { get; } = segments.Any(s => s.IsField && s.Field == Fld.DayOfYear);
    public bool HasDayOfMonth { get; } = segments.Any(s => s.IsField && s.Field == Fld.DayOfMonth);
    public int FractionDigits { get; } = segments.FirstOrDefault(s => s.IsField && s.Field == Fld.Fraction).Width;
    public int ImageLength { get; } = segments.Sum(s => s.IsField ? s.Width : s.InData ? 1 : 0);

    /// <summary>The parsed formats, keyed by the format literal (null for a string that is no legal format). Bounded: argument-1
    /// is a literal, so a run unit names finitely many; past <see cref="MaxCachedFormats"/> a format is parsed per call.</summary>
    private static readonly ConcurrentDictionary<string, DateTimeFormat?> Formats = new(StringComparer.Ordinal);

    private const int MaxCachedFormats = 1024;

    /// <summary>The parsed form of <paramref name="format"/>, or null when it is not a legal §2023:15.3 format.</summary>
    internal static DateTimeFormat? Of(string format) =>
        Formats.TryGetValue(format, out var parsed) ? parsed
        : Formats.Count < MaxCachedFormats ? Formats.GetOrAdd(format, Tokenize)
        : Tokenize(format);

    /// <summary>Tokenize a §2023:15.3 format string. The fractional-second decimal separator is whichever of
    /// <c>.</c> / <c>,</c> literally appears in the format: §2023:15.3.3.2 makes it ',' under DECIMAL-POINT IS COMMA,
    /// but since the separator sits in the format string itself no external mode is needed (the same char is
    /// expected in / emitted to the data). Extended (a colon/hyphen appears) ⇒ the decimal separator appears in the
    /// data; basic ⇒ it is a phantom (in the format, absent from the data). Returns null when the string is not a
    /// legal format (unknown char / bad field width). Called through <see cref="Of"/>, once per format literal.</summary>
    private static DateTimeFormat? Tokenize(string fmt)
    {
        bool extended = fmt.IndexOf(':') >= 0 || fmt.IndexOf('-') >= 0;
        var segs = new List<Seg>();
        bool weekMode = false, afterOffSign = false, sawSecond = false;
        int i = 0;
        int Run(char c) { int n = 0; while (i < fmt.Length && fmt[i] == c) { i++; n++; } return n; }
        while (i < fmt.Length)
        {
            char c = fmt[i];
            switch (c)
            {
                case 'Y': if (Run('Y') != 4) return null; segs.Add(new(true, Fld.Year, 4, '\0', false)); break;
                case 'M': if (Run('M') != 2) return null; segs.Add(new(true, Fld.Month, 2, '\0', false)); break;
                case 'D':
                {
                    int n = Run('D');
                    Fld f = weekMode ? Fld.WeekDay : n == 3 ? Fld.DayOfYear : Fld.DayOfMonth;
                    if ((f == Fld.DayOfMonth && n != 2) || (f == Fld.DayOfYear && n != 3) || (f == Fld.WeekDay && n != 1))
                        return null;
                    segs.Add(new(true, f, weekMode ? 1 : n, '\0', false));
                    break;
                }
                case 'W': i++; weekMode = true; segs.Add(new(false, default, 0, 'W', true)); break;   // §2023:15.3.1.6: W in data
                case 'w': if (Run('w') != 2) return null; segs.Add(new(true, Fld.Week, 2, '\0', false)); break;
                case 'T': i++; segs.Add(new(false, default, 0, 'T', true)); break;                     // §2023:15.3.3.7: T in data
                case 'Z': i++; segs.Add(new(false, default, 0, 'Z', true)); break;                     // §2023:15.3.3.5: UTC marker
                case 'h': if (Run('h') != 2) return null;
                          segs.Add(new(true, afterOffSign ? Fld.OffHour : Fld.Hour, 2, '\0', false)); break;
                case 'm': if (Run('m') != 2) return null;
                          segs.Add(new(true, afterOffSign ? Fld.OffMinute : Fld.Minute, 2, '\0', false)); break;
                case 's':
                {
                    int n = Run('s');
                    if (!sawSecond)
                    {
                        if (n != 2) return null;                                  // the integer seconds field is exactly 'ss'
                        sawSecond = true;
                        segs.Add(new(true, Fld.Second, 2, '\0', false));
                    }
                    else segs.Add(new(true, Fld.Fraction, n, '\0', false));       // an 's' run after the decimal separator = the fraction (§2023:15.3.3.2)
                    break;
                }
                case '+': i++; afterOffSign = true; segs.Add(new(true, Fld.OffSign, 1, '\0', true)); break; // §2023:15.3.3.6.1
                case '-': i++; segs.Add(new(false, default, 0, '-', true)); break;                     // extended date hyphen
                case ':': i++; segs.Add(new(false, default, 0, ':', true)); break;                     // extended time colon
                default:
                    if (c is '.' or ',') { i++; segs.Add(new(false, default, 0, c, extended)); break; }   // §2023:15.3.3.2 basic ⇒ phantom
                    return null;
            }
        }
        return new DateTimeFormat([.. segs]);
    }
}
