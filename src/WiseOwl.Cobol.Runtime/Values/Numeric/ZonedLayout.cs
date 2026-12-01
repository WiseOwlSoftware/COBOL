// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE ONE LAYOUT OF A SIGNED ZONED (USAGE DISPLAY) IMAGE (kb/Work PB6556): where a <see cref="NumericSign"/> puts the
/// operational sign, how many characters it adds to the digits, and whether it is a character of its own or an over-punch
/// of a digit (§2023:13.18.52.4 GR5a, GR6a; with no SIGN clause, the implementor's placement of GR4). The writer (<c>CobolNum.FormatZoned</c>), the parser
/// (<c>CobolNum.ParseDisplayMagnitude</c>), the device reader (<c>CobolNum.DisplayDecimal</c>), the de-signing read
/// (<c>CobolNum.DeSignImage</c>), the class test (<c>CobolNum.IsNumericZonedImage</c>) and the overlapping MOVE's geometry
/// read it here instead of each switching on the kind; the punched CHARACTERS stay <see cref="ZonedSign"/>'s (kb/Work PB803).
/// What each reader does with content that is not a valid representation (§2023:14.6.13.2) is its own; the layout answers only
/// where the sign is and what it is.
/// </summary>
/// <param name="Kind">The sign's presentation.</param>
internal readonly record struct ZonedLayout(NumericSign Kind)
{
    /// <summary>True when the sign sits at the image's first character: SIGN LEADING (separate or not) and the binary minus.</summary>
    public bool Leading => Kind is NumericSign.LeadingSeparate or NumericSign.LeadingOverpunch or NumericSign.BinaryMinus;

    /// <summary>True for a SIGN … SEPARATE CHARACTER image: the sign is a <c>+</c>/<c>-</c> character of its own, always present.</summary>
    public bool AlwaysSeparate => Kind is NumericSign.LeadingSeparate or NumericSign.TrailingSeparate;

    /// <summary>True when the sign is over-punched onto a digit (no SIGN clause, or SIGN without SEPARATE).</summary>
    public bool Overpunch => Kind is NumericSign.LeadingOverpunch or NumericSign.TrailingOverpunch;

    /// <summary>The characters the sign adds to the digits: one for a separate sign, one for a binary minus when the value is
    /// negative, none for an over-punch.</summary>
    public int ExtraWidth(bool negative) => AlwaysSeparate || (Kind is NumericSign.BinaryMinus && negative) ? 1 : 0;

    /// <summary>The index of the sign's character in an image of <paramref name="length"/> characters.</summary>
    public int SignIndex(int length) => Leading ? 0 : length - 1;

    /// <summary>The sign an image carries, read at the layout's position: a separate character (<c>-</c> is negative; a
    /// separate sign's position is a sign position whatever it holds), a binary minus (present only as <c>-</c>), or an
    /// over-punched digit decoded through <paramref name="encoding"/>'s tables (a character in neither table carries no sign,
    /// and its position stays a digit position). An empty image carries none.</summary>
    public SignRead Read(ReadOnlySpan<char> image, SignEncoding encoding)
    {
        if (image.IsEmpty) return SignRead.None;
        int at = SignIndex(image.Length);
        if (AlwaysSeparate) return new(image[at] == '-', at, Digit: -1);
        if (Kind is NumericSign.BinaryMinus) return image[0] == '-' ? new(true, 0, Digit: -1) : SignRead.None;
        return ZonedSign.TryUnpunch(encoding, image[at], out int digit, out bool negative) ? new(negative, at, digit) : SignRead.None;
    }

    /// <summary>What <see cref="Read"/> found: the sign, the index of the character that carries it (-1 when none does), and the
    /// digit an over-punched character stands for (-1 for a separate sign or a binary minus, whose character is no digit).</summary>
    public readonly record struct SignRead(bool Negative, int Index, int Digit)
    {
        /// <summary>No character carries a sign: positive, every character a digit position.</summary>
        public static SignRead None { get; } = new(false, -1, -1);

        /// <summary>True when the carrying character is a sign of its own, not a digit.</summary>
        public bool Separate => Index >= 0 && Digit < 0;
    }
}
