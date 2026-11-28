// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONE VALUE RECIPE, TWO STORAGE LANES (kb/Work PB6255). An elementary item's §2023:13.18.63 initial content is composed by
/// <c>ValueInitializer.ElementaryValueSeed</c> for the record-struct field (<c>InitializerFrom</c>) and for the byte-addressed
/// image a Tier-B REDEFINES backing starts at (<c>ImageInitializer.CarrierInitOfOne</c>, which adds only its storage
/// transform). The two lanes used to dispatch the categories twice, in two orders, and five fixes were each made in one lane
/// after the other was found right (kb/Work PB184, PB188, PB208, PB584, PB1910, PB6261).
/// <para>The witness is the program's own observable state: the SAME members, with the same VALUE for every category, usage
/// and figurative the recipe distinguishes, are declared once in a plain group (the record-struct lane) and once in a group
/// another entry REDEFINES (the image lane, §2023:13.18.44.4 GR1's shared storage), and each pair is DISPLAYed. §2023:14.6.2.3.2
/// gives both the same initial state, so every pair of lines agrees; the test asserts the agreement, not a value.</para>
/// </summary>
public sealed class ValueRecipeLaneAgreementDriftTests : WiseOwlCobolTestBase
{
    /// <summary>The members: name and the rest of its entry. Each is declared under both groups.</summary>
    private static readonly (string Name, string Entry)[] Members =
    [
        ("AN", "PIC X(4) VALUE \"AB\""),
        ("AS", "PIC X(3) VALUE SPACE"),
        ("AL", "PIC X(3) VALUE ALL \"*\""),
        ("AQ", "PIC X(2) VALUE QUOTE"),
        ("AE", "PIC XX/XX VALUE \"ABCD\""),
        ("ND", "PIC S9(3)V9 VALUE -12.5"),
        ("NZ", "PIC 9(3) VALUE ZERO"),
        ("NB", "PIC 9(4) COMP VALUE 1234"),
        ("NP", "PIC S9(3) COMP-3 VALUE -7"),
        ("N5", "PIC 9(4) COMP-5 VALUE 42"),
        ("EV", "PIC ZZ9.99 VALUE 1.5"),
        ("EZ", "PIC ZZ9.99 VALUE ZERO"),
        ("EB", "PIC ZZ9 BLANK WHEN ZERO VALUE 0"),
        ("EX", "PIC ZZ9 VALUE \"A-B\""),
        ("NA", "PIC N(2) VALUE N\"AB\""),
        ("NS", "PIC N(2) VALUE SPACE"),
        ("BD", "PIC 1(4) VALUE B\"1010\""),
        ("BZ", "PIC 1(4) USAGE BIT VALUE ZERO"),
        ("BB", "PIC 1(4) USAGE BIT VALUE B\"0110\""),
        ("FL", "USAGE COMP-2 VALUE 1.5"),
        ("FZ", "USAGE COMP-2 VALUE ZERO"),
    ];

    [Fact]
    public void EveryCategoryUsageAndFigurative_SeedsTheSameInBothStorageLanes()
    {
        var src = new System.Text.StringBuilder();
        src.AppendLine("IDENTIFICATION DIVISION.");
        src.AppendLine("PROGRAM-ID. VRLANES.");
        src.AppendLine("DATA DIVISION.");
        src.AppendLine("WORKING-STORAGE SECTION.");
        foreach (string lane in new[] { "P", "T" })
        {
            src.AppendLine($"01 G{lane}.");
            foreach (var (name, entry) in Members) src.AppendLine($"   05 {lane}-{name} {entry}.");
            if (lane == "T") src.AppendLine("01 GT-ALIAS REDEFINES GT PIC X(4).");
        }
        src.AppendLine("PROCEDURE DIVISION.");
        foreach (var (name, _) in Members)
        {
            src.AppendLine($"    DISPLAY \"{name}=[\" P-{name} \"]\"");
            src.AppendLine($"    DISPLAY \"{name}=[\" T-{name} \"]\"");
        }
        src.AppendLine("    STOP RUN.");

        var (ok, stdout, detail) = CompileAndRun(src.ToString(), dialectLevel: 2023);
        Assert.True(ok, detail);
        string[] lines = stdout.Replace("\r\n", "\n").TrimEnd('\n').Split('\n');
        Assert.Equal(2 * Members.Length, lines.Length);
        for (int i = 0; i < Members.Length; i++)
            Assert.True(lines[2 * i] == lines[2 * i + 1],
                $"{Members[i].Name} ({Members[i].Entry}) seeds differently: record-struct lane {lines[2 * i]}, image lane {lines[2 * i + 1]}");
    }
}
