// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// The one reader of a compile option whose value is one of a closed set of spellings (<c>--sign-encoding</c>, <c>--numeric-display</c>,
/// <c>--source-format</c>). The set is the enum's members, lower-cased, so a member added to the enum brings its spelling, its help text and
/// its acceptance with it. The command line, the listing's OPTIONS section and the conformance harness all read a spelling here, so they
/// cannot disagree about what one means. The enum's first member is the option's default.
/// </summary>
/// <typeparam name="TEnum">The option's values.</typeparam>
public static class ClosedSetOption<TEnum> where TEnum : struct, Enum
{
    private static readonly TEnum[] Values = Enum.GetValues<TEnum>();

    /// <summary>The accepted spellings, in the enum's order.</summary>
    public static IReadOnlyList<string> Spellings { get; } = [.. Values.Select(SpellingOf)];

    /// <summary>The spelling of <paramref name="value"/> on the command line.</summary>
    public static string SpellingOf(TEnum value) => value.ToString().ToLowerInvariant();

    /// <summary>Read an option value, in any letter case. False, with the default, for an absent value (null) and for one outside the set; a
    /// number is outside it (<c>Enum.TryParse</c> alone would accept <c>1</c>, an ordinal that is no part of the option's contract).</summary>
    public static bool TryParse(string? text, out TEnum value)
    {
        value = default;
        for (int i = 0; i < Values.Length; i++)
            if (string.Equals(Spellings[i], text, StringComparison.OrdinalIgnoreCase))   // not a COBOL word: a command-line option value
            {
                value = Values[i];
                return true;
            }
        return false;
    }
}
