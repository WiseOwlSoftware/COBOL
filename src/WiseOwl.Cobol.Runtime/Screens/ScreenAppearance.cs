// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>What SET ATTRIBUTE turned on and off for one entry of a layout (ISO/IEC 1989:2023 §2023:14.9.39.4 GR11). The default
/// value is an entry no SET statement named.</summary>
internal struct ScreenAttributeSetting
{
    /// <summary>The attributes turned on.</summary>
    public ScreenAttributes On { get; private set; }

    /// <summary>The attributes turned off.</summary>
    public ScreenAttributes Off { get; private set; }

    /// <summary>Turn attributes on or off: the latest setting of each attribute stands. HIGHLIGHT and LOWLIGHT are the two
    /// intensities of one entry (§2023:13.17.2 admits one of them in an entry), so turning one on turns the other off for the
    /// entry (docs/rearchitecture/DESIGN-screen-facility.md row U12), and an entry never has both on. One call cannot name both:
    /// "HIGHLIGHT and LOWLIGHT shall not both be specified in the same SET statement" (§2023:14.9.39.3 SR16), which the compiler
    /// diagnoses.</summary>
    /// <exception cref="ArgumentException"><paramref name="attributes"/> names HIGHLIGHT and LOWLIGHT.</exception>
    public void Set(ScreenAttributes attributes, bool on)
    {
        if ((attributes & Intensities) == Intensities)
        {
            throw new ArgumentException(
                "HIGHLIGHT and LOWLIGHT are named in one SET ATTRIBUTE statement (ISO/IEC 1989:2023 14.9.39.3 syntax rule 16).",
                nameof(attributes));
        }
        if (on)
        {
            ScreenAttributes opposite = Opposite(attributes);
            On = (On & ~opposite) | attributes;
            Off = (Off | opposite) & ~attributes;
        }
        else
        {
            Off |= attributes;
            On &= ~attributes;
        }
    }

    private const ScreenAttributes Intensities = ScreenAttributes.Highlight | ScreenAttributes.Lowlight;

    /// <summary>The other intensity of the intensity in <paramref name="attributes"/>, or none.</summary>
    private static ScreenAttributes Opposite(ScreenAttributes attributes) =>
        ((attributes & ScreenAttributes.Highlight) != 0 ? ScreenAttributes.Lowlight : ScreenAttributes.None)
        | ((attributes & ScreenAttributes.Lowlight) != 0 ? ScreenAttributes.Highlight : ScreenAttributes.None);
}

/// <summary>
/// The attributes and colors an entry of a layout has through its hierarchy (docs/rearchitecture/DESIGN-screen-facility.md section
/// 2.5). Pure functions of the layout, the settings of SET ATTRIBUTE and the values of the color operands.
/// </summary>
/// <remarks>
/// One rule decides each attribute and each color: the nearest level of the hierarchy that specifies it, from the entry itself to
/// the level-1 entry, "the clause that appears at the lowest level of the hierarchy is the one that takes effect" (§2023:13.17.4
/// GR1). A level specifies an attribute when its entry writes the clause or a SET statement turned the attribute on or off for it;
/// the SET is the later setting of that level. An entry that writes the clause therefore keeps it when a SET names its group (row
/// U2). HIGHLIGHT and LOWLIGHT are decided together, by the nearest level that specifies either (§2023:13.17.4 GR2).
/// </remarks>
internal static class ScreenAppearance
{
    private const ScreenAttributes Intensities = ScreenAttributes.Highlight | ScreenAttributes.Lowlight;

    /// <summary>The attributes of the entry <paramref name="item"/>. <paramref name="settings"/> holds one setting for each entry
    /// of the layout, or is empty when no SET ATTRIBUTE statement was executed.</summary>
    public static ScreenAttributes Attributes(ScreenFieldSpec[] layout, int item, ReadOnlySpan<ScreenAttributeSetting> settings)
    {
        var result = ScreenAttributes.None;
        var decided = ScreenAttributes.None;
        for (int at = item; at >= 0; at = layout[at].Parent)
        {
            ScreenAttributeSetting setting = settings.IsEmpty ? default : settings[at];
            // The entry's own clauses, then the SET statements for it.
            ScreenAttributes on = (layout[at].Attributes | setting.On) & ~setting.Off;
            ScreenAttributes specified = on | setting.Off;
            if ((on & Intensities) != 0) specified |= Intensities;
            result |= on & ~decided;
            decided |= specified;
        }
        return result;
    }

    /// <summary>The foreground color number of the entry <paramref name="item"/>, 0 to 7, or -1 when no level of its hierarchy
    /// writes FOREGROUND-COLOR or the value is out of that range: the color is then the screen's default (row I5,
    /// §2023:13.18.23).</summary>
    public static int Foreground(ScreenFieldSpec[] layout, int item, Func<int, long> operand) =>
        Color(layout, item, operand, static entry => entry.Foreground);

    /// <summary>The background color number of the entry <paramref name="item"/>, 0 to 7, or -1 when no level of its hierarchy
    /// writes BACKGROUND-COLOR or the value is out of that range (§2023:13.18.4.4 GR4, row I5).</summary>
    public static int Background(ScreenFieldSpec[] layout, int item, Func<int, long> operand) =>
        Color(layout, item, operand, static entry => entry.Background);

    private static int Color(ScreenFieldSpec[] layout, int item, Func<int, long> operand, Func<ScreenFieldSpec, ScreenOperand> clause)
    {
        for (int at = item; at >= 0; at = layout[at].Parent)
        {
            ScreenOperand written = clause(layout[at]);
            if (written.Kind == ScreenPositionKind.Absent) continue;
            long value = written.Operand < 0 ? written.Constant : operand(written.Operand);
            return value is >= 0 and <= 7 ? (int)value : -1;
        }
        return -1;
    }
}
