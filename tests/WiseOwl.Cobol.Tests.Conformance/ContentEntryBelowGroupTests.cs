// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The VALUE clause of a group and the VALUE clauses below it, for each pair of formats (kb/Work PB9838). ISO §2023:13.18.63.3 SR13:
/// "The VALUE clause shall not be specified at subordinate levels within this group." It is a rule of format 1, and SR36 applies it to
/// format 5, the content-validation entry; SR24 does not apply it to format 3, the condition-name. §2002:13.16.61.2 SR11 and
/// §2014:13.18.63.2 SR12 state it for formats 1 and 2 alone. The conformance suite holds the refusals and their controls; this class
/// holds the pairs of unlike formats and the entries a TYPE or SAME AS clause brings under the group.
/// </summary>
public sealed class ContentEntryBelowGroupTests
{
    private static List<Diagnostic> Refusals(string data, int edition)
    {
        string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. CEBG.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
            + data + "       PROCEDURE DIVISION.\n       MAIN-P.\n           STOP RUN.\n";
        var (ok, errors) = EditionHarness.Compile(source, edition);
        var refusals = errors.Where(e => e.ToString().Contains("error COBOL", StringComparison.Ordinal) || e.Code == "COBOL1702").ToList();
        Assert.All(refusals, e => Assert.Equal("COBOL1702", e.Code));
        Assert.Equal(refusals.Count == 0, ok);
        return refusals;
    }

    /// <summary>The line of the program that <paramref name="line"/> of the data entries is: four lines stand above them.</summary>
    private static string At(int line) => $"({line + 4},";

    [Theory]
    [InlineData("initial", "initial", 2002, 2014, 2023)]
    [InlineData("content", "content", 2023)]
    [InlineData("initial", "content")]
    [InlineData("content", "initial")]
    [InlineData("content", "condition")]
    [InlineData("condition", "content")]
    [InlineData("condition", "condition")]
    [InlineData("initial", "condition")]
    public void AValueBelowAGroupIsWeighedWithTheGroupsOwnFormat(string group, string item, params int[] refusedAt)
    {
        string data = $"       01  G{(group == "initial" ? " VALUE \"ABCD\"" : "")}.\n" + Entry(group, "G-C", "ABCD")
            + $"           05  X PIC X(2){(item == "initial" ? " VALUE \"AB\"" : "")}.\n" + Entry(item, "X-C", "AB")
            + "           05  Y PIC X(2).\n";
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Equal(refusedAt.Contains(edition) ? 1 : 0, Refusals(data, edition).Count);

        static string Entry(string format, string name, string literal) => format switch
        {
            "content" => $"           88  VALUE \"{literal}\" IS INVALID.\n",
            "condition" => $"           88  {name} VALUE \"{literal}\".\n",
            _ => "",
        };
    }

    [Fact]
    public void AnEntryATypeClauseBringsUnderTheGroupIsReportedAtTheEntryWithTheClause()
    {
        var refusals = Refusals(
            "       01  T IS TYPEDEF.\n"
            + "           05  TX PIC X(2).\n"
            + "               88  VALUE \"AB\" IS INVALID.\n"
            + "       01  G.\n"
            + "           88  VALUE \"ABCD\" IS INVALID.\n"
            + "           05  Z TYPE T.\n"
            + "           05  Y PIC X(2).\n", 2023);
        Assert.Contains(At(6), Assert.Single(refusals).ToString(), StringComparison.Ordinal);
    }

    [Fact]
    public void AnEntryASameAsClauseBringsUnderTheGroupIsReportedAtTheEntryWithTheClause()
    {
        var refusals = Refusals(
            "       01  M PIC X(2).\n"
            + "           88  VALUE \"AB\" IS INVALID.\n"
            + "       01  G.\n"
            + "           88  VALUE \"ABCD\" IS INVALID.\n"
            + "           05  Z SAME AS M.\n"
            + "           05  Y PIC X(2).\n", 2023);
        Assert.Contains(At(5), Assert.Single(refusals).ToString(), StringComparison.Ordinal);
    }

    [Fact]
    public void EntriesOfOneTypeDeclarationAreReportedInTheDeclarationOnce()
    {
        var refusals = Refusals(
            "       01  T IS TYPEDEF.\n"
            + "           05  TG.\n"
            + "               88  VALUE \"AB\" IS INVALID.\n"
            + "               10  TX PIC X(2).\n"
            + "                   88  VALUE \"AB\" IS INVALID.\n"
            + "       01  R1 TYPE T.\n"
            + "       01  R2 TYPE T.\n", 2023);
        Assert.Contains(At(5), Assert.Single(refusals).ToString(), StringComparison.Ordinal);
    }

    [Fact]
    public void EachEntryBelowTheOutermostGroupIsReportedOnce()
    {
        var refusals = Refusals(
            "       01  G.\n"
            + "           88  VALUE \"ABCD\" IS INVALID.\n"
            + "           05  H.\n"
            + "               88  VALUE \"AB\" IS INVALID.\n"
            + "               10  X PIC X(2).\n"
            + "                   88  VALUE \"AB\" IS INVALID.\n"
            + "                   88  VALUE \"CD\" IS INVALID.\n"
            + "           05  Y PIC X(2).\n", 2023);
        Assert.Equal(3, refusals.Count);
        foreach (int line in new[] { 4, 6, 7 }) Assert.Single(refusals, e => e.ToString().Contains(At(line), StringComparison.Ordinal));
    }
}
