// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The attributes and colors a screen item has through its hierarchy (ISO/IEC 1989:2023 §2023:13.17.4 GR1 and GR2) and after
/// SET ATTRIBUTE (§2023:14.9.39.4 GR11). The layouts are written in the comments as the COBOL entries they stand for.
/// </summary>
public sealed class ScreenAppearanceTests
{
    private static ScreenOperand Color(long value) => new(ScreenPositionKind.Absolute, value, -1);

    private static ScreenFieldSpec Entry(int parent, bool group, ScreenAttributes attributes = ScreenAttributes.None,
        ScreenOperand foreground = default, ScreenOperand background = default) =>
        new(parent, group, group ? 0 : 5, ScreenFieldCategory.Alphanumeric, attributes, ScreenBehavior.Output, default, default,
            foreground, background, 1);

    private static long NoOperand(int index) => throw new InvalidOperationException($"operand {index} read");

    private static ScreenAttributes Attributes(ScreenFieldSpec[] layout, int item) => ScreenAppearance.Attributes(layout, item, []);

    // ---- the hierarchy ---------------------------------------------------------------------------------------------

    /// <summary>An attribute clause of a group applies to each elementary item of the group (§2023:13.18.9, §2023:13.18.59,
    /// §2023:13.18.48), and the clauses of the levels add up.</summary>
    [Fact]
    public void Attributes_OfEveryLevel_ReachTheItem()
    {
        // 01 S UNDERLINE.  05 G BLINK.  10 A PIC X(5) REVERSE-VIDEO.  05 B PIC X(5).
        ScreenFieldSpec[] layout =
        [
            Entry(-1, true, ScreenAttributes.Underline),
            Entry(0, true, ScreenAttributes.Blink),
            Entry(1, false, ScreenAttributes.ReverseVideo),
            Entry(0, false),
        ];

        Assert.Equal(ScreenAttributes.Underline | ScreenAttributes.Blink | ScreenAttributes.ReverseVideo, Attributes(layout, 2));
        Assert.Equal(ScreenAttributes.Underline, Attributes(layout, 3));
    }

    /// <summary>§2023:13.17.4 GR2: "If the HIGHLIGHT and LOWLIGHT clauses are both specified in the hierarchy of a screen item,
    /// the clause that appears at the lowest level of the hierarchy is the one that takes effect".</summary>
    [Fact]
    public void HighlightAndLowlight_TheLowestLevelWins()
    {
        // 01 S HIGHLIGHT.  05 G LOWLIGHT.  10 A PIC X(5).  10 B PIC X(5) HIGHLIGHT.  05 C PIC X(5).
        ScreenFieldSpec[] layout =
        [
            Entry(-1, true, ScreenAttributes.Highlight),
            Entry(0, true, ScreenAttributes.Lowlight),
            Entry(1, false),
            Entry(1, false, ScreenAttributes.Highlight),
            Entry(0, false),
        ];

        Assert.Equal(ScreenAttributes.Lowlight, Attributes(layout, 2));
        Assert.Equal(ScreenAttributes.Highlight, Attributes(layout, 3));
        Assert.Equal(ScreenAttributes.Highlight, Attributes(layout, 4));
    }

    /// <summary>§2023:13.17.4 GR1: "If the same clause, other than an OCCURS clause, is specified at more than one level in the
    /// hierarchy of a screen item, the clause that appears at the lowest level of the hierarchy is the one that takes effect".
    /// The two color clauses are decided each on its own.</summary>
    [Fact]
    public void Colors_TheLowestLevelThatWritesTheClauseWins()
    {
        // 01 S FOREGROUND-COLOR 2 BACKGROUND-COLOR 1.  05 G FOREGROUND-COLOR 4.  10 A PIC X(5) FOREGROUND-COLOR 6.
        // 10 B PIC X(5) BACKGROUND-COLOR 0.  05 C PIC X(5).
        ScreenFieldSpec[] layout =
        [
            Entry(-1, true, foreground: Color(2), background: Color(1)),
            Entry(0, true, foreground: Color(4)),
            Entry(1, false, foreground: Color(6)),
            Entry(1, false, background: Color(0)),
            Entry(0, false),
        ];

        Assert.Equal((6, 1), (ScreenAppearance.Foreground(layout, 2, NoOperand), ScreenAppearance.Background(layout, 2, NoOperand)));
        Assert.Equal((4, 0), (ScreenAppearance.Foreground(layout, 3, NoOperand), ScreenAppearance.Background(layout, 3, NoOperand)));
        Assert.Equal((2, 1), (ScreenAppearance.Foreground(layout, 4, NoOperand), ScreenAppearance.Background(layout, 4, NoOperand)));
    }

    /// <summary>§2023:13.18.4.4 GR4: with no clause, or a value out of the range 0 to 7 at run time, "the background color is
    /// implementor-defined": it is the screen's default color (row I5), which -1 stands for. The out-of-range clause of the
    /// lower level is still the one that takes effect (§2023:13.17.4 GR1).</summary>
    [Fact]
    public void Colors_UnspecifiedOrOutOfRange_AreTheScreensDefault()
    {
        // 01 S BACKGROUND-COLOR 3.  05 A PIC X(5) FOREGROUND-COLOR WS-F BACKGROUND-COLOR WS-B.  05 B PIC X(5).
        ScreenFieldSpec[] layout =
        [
            Entry(-1, true, background: Color(3)),
            Entry(0, false, foreground: new ScreenOperand(ScreenPositionKind.Absolute, 0, 0),
                background: new ScreenOperand(ScreenPositionKind.Absolute, 0, 1)),
            Entry(0, false),
        ];

        Assert.Equal(7, ScreenAppearance.Foreground(layout, 1, index => index == 0 ? 7 : 8));
        Assert.Equal(-1, ScreenAppearance.Background(layout, 1, index => index == 0 ? 7 : 8));
        Assert.Equal(-1, ScreenAppearance.Foreground(layout, 2, NoOperand));
        Assert.Equal(3, ScreenAppearance.Background(layout, 2, NoOperand));
    }

    // ---- SET ATTRIBUTE ---------------------------------------------------------------------------------------------

    /// <summary>§2023:14.9.39.4 GR11: "the settings of the specified attributes of the screen item referenced by screen-name-1
    /// are turned on or off as specified. The latest settings of the attributes are used". A SET of an elementary item decides
    /// for the item, whatever its group writes (§2023:13.17.4 GR1: the lowest level).</summary>
    [Fact]
    public void SetOnAnItem_DecidesForTheItem()
    {
        // 01 S BLINK.  05 A PIC X(5).  05 B PIC X(5).      SET A ATTRIBUTE BLINK OFF UNDERLINE ON
        ScreenFieldSpec[] layout = [Entry(-1, true, ScreenAttributes.Blink), Entry(0, false), Entry(0, false)];
        var settings = new ScreenAttributeSetting[3];
        settings[1].Set(ScreenAttributes.Blink, on: false);
        settings[1].Set(ScreenAttributes.Underline, on: true);

        Assert.Equal(ScreenAttributes.Underline, ScreenAppearance.Attributes(layout, 1, settings));
        Assert.Equal(ScreenAttributes.Blink, ScreenAppearance.Attributes(layout, 2, settings));

        // SET A ATTRIBUTE BLINK ON UNDERLINE OFF: the latest setting of each attribute stands.
        settings[1].Set(ScreenAttributes.Blink, on: true);
        settings[1].Set(ScreenAttributes.Underline, on: false);

        Assert.Equal(ScreenAttributes.Blink, ScreenAppearance.Attributes(layout, 1, settings));
    }

    /// <summary>A SET of a group changes the group's setting, which its items have through the hierarchy; an item whose own
    /// entry writes the attribute keeps it, because its level is the lowest (§2023:13.17.4 GR1, row U2).</summary>
    [Fact]
    public void SetOnAGroup_ReachesItsItems_ExceptOneThatWritesTheAttribute()
    {
        // 01 S.  05 G UNDERLINE.  10 A PIC X(5).  10 B PIC X(5) UNDERLINE.  05 C PIC X(5).
        // SET G ATTRIBUTE UNDERLINE OFF REVERSE-VIDEO ON
        ScreenFieldSpec[] layout =
        [
            Entry(-1, true),
            Entry(0, true, ScreenAttributes.Underline),
            Entry(1, false),
            Entry(1, false, ScreenAttributes.Underline),
            Entry(0, false),
        ];
        var settings = new ScreenAttributeSetting[5];
        settings[1].Set(ScreenAttributes.Underline, on: false);
        settings[1].Set(ScreenAttributes.ReverseVideo, on: true);

        Assert.Equal(ScreenAttributes.ReverseVideo, ScreenAppearance.Attributes(layout, 2, settings));
        Assert.Equal(ScreenAttributes.ReverseVideo | ScreenAttributes.Underline, ScreenAppearance.Attributes(layout, 3, settings));
        Assert.Equal(ScreenAttributes.None, ScreenAppearance.Attributes(layout, 4, settings));
    }

    /// <summary>HIGHLIGHT against LOWLIGHT goes by level after a SET too (§2023:13.17.4 GR2): turning LOWLIGHT on for an item
    /// under a HIGHLIGHT group gives the item LOWLIGHT alone, turning it on for an item that writes HIGHLIGHT turns the item's
    /// HIGHLIGHT off (row U12), and turning HIGHLIGHT off for an item lets the group's LOWLIGHT through.</summary>
    [Fact]
    public void SetOfAnIntensity_IsDecidedByLevel()
    {
        // 01 S.  05 G HIGHLIGHT.  10 A PIC X(5).  10 B PIC X(5) HIGHLIGHT.  05 K LOWLIGHT.  10 C PIC X(5) HIGHLIGHT.
        ScreenFieldSpec[] layout =
        [
            Entry(-1, true),
            Entry(0, true, ScreenAttributes.Highlight),
            Entry(1, false),
            Entry(1, false, ScreenAttributes.Highlight),
            Entry(0, true, ScreenAttributes.Lowlight),
            Entry(4, false, ScreenAttributes.Highlight),
        ];
        var settings = new ScreenAttributeSetting[6];
        settings[2].Set(ScreenAttributes.Lowlight, on: true);       // SET A ATTRIBUTE LOWLIGHT ON
        settings[3].Set(ScreenAttributes.Lowlight, on: true);       // SET B ATTRIBUTE LOWLIGHT ON
        settings[5].Set(ScreenAttributes.Highlight, on: false);     // SET C ATTRIBUTE HIGHLIGHT OFF

        Assert.Equal(ScreenAttributes.Lowlight, ScreenAppearance.Attributes(layout, 2, settings));
        Assert.Equal(ScreenAttributes.Lowlight, ScreenAppearance.Attributes(layout, 3, settings));
        Assert.Equal(ScreenAttributes.Lowlight, ScreenAppearance.Attributes(layout, 5, settings));

        // SET A ATTRIBUTE HIGHLIGHT ON: the latest intensity of the item stands.
        settings[2].Set(ScreenAttributes.Highlight, on: true);

        Assert.Equal(ScreenAttributes.Highlight, ScreenAppearance.Attributes(layout, 2, settings));

        // SET B ATTRIBUTE LOWLIGHT OFF: turning LOWLIGHT on had turned B's HIGHLIGHT off (row U12), and B's level still decides
        // against the group's HIGHLIGHT.
        settings[3].Set(ScreenAttributes.Lowlight, on: false);

        Assert.Equal(ScreenAttributes.None, ScreenAppearance.Attributes(layout, 3, settings));
    }

    /// <summary>§2023:14.9.39.3 SR16: "HIGHLIGHT and LOWLIGHT shall not both be specified in the same SET statement". No rule
    /// gives such a statement a result, so a setting that names both is refused, on and off alike, and changes nothing. Two
    /// statements are legal, and the latest setting stands (§2023:14.9.39.4 GR11): the entry has one intensity, never both.</summary>
    [Fact]
    public void BothIntensitiesInOneSetting_AreRefused_AndTwoStatementsLeaveTheLatest()
    {
        // 01 S.  05 A PIC X(5).
        ScreenFieldSpec[] layout = [Entry(-1, true), Entry(0, false)];
        var settings = new ScreenAttributeSetting[2];
        settings[1].Set(ScreenAttributes.Underline, on: true);

        Assert.Throws<ArgumentException>(
            () => settings[1].Set(ScreenAttributes.Highlight | ScreenAttributes.Lowlight | ScreenAttributes.Blink, on: true));
        Assert.Throws<ArgumentException>(() => settings[1].Set(ScreenAttributes.Highlight | ScreenAttributes.Lowlight, on: false));
        Assert.Equal(ScreenAttributes.Underline, ScreenAppearance.Attributes(layout, 1, settings));

        // SET A ATTRIBUTE HIGHLIGHT ON.  SET A ATTRIBUTE LOWLIGHT ON.
        settings[1].Set(ScreenAttributes.Highlight, on: true);
        settings[1].Set(ScreenAttributes.Lowlight, on: true);
        Assert.Equal(ScreenAttributes.Underline | ScreenAttributes.Lowlight, ScreenAppearance.Attributes(layout, 1, settings));

        // SET A ATTRIBUTE HIGHLIGHT ON.
        settings[1].Set(ScreenAttributes.Highlight, on: true);
        Assert.Equal(ScreenAttributes.Underline | ScreenAttributes.Highlight, ScreenAppearance.Attributes(layout, 1, settings));
    }
}
