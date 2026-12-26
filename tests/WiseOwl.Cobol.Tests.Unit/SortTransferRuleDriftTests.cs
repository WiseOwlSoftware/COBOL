// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;
using static WiseOwl.Cobol.Lowering.Verbs.SortTransferEmitter;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ THE SORT/MERGE IMPLICIT-TRANSFER TERMINATION RULES ARE ONE TABLE. Every as-if OPEN,
/// READ, WRITE and CLOSE the USING/GIVING transfers perform is disposed of by <c>SortTransferEmitter.RuleFor</c> after its
/// USE procedure; a site that ran its declarative and then carried on would let a fatal implicit OPEN of a GIVING
/// file run the declarative again for every record's WRITE against the unopened file, and the SORT would "complete". These
/// tests pin every cell of the table to the rule that decides it.</summary>
public sealed class SortTransferRuleDriftTests
{
    /// <summary>Each cell, as four letters (C continue · T terminate · B bypass): (fatal, USE completed) · (fatal,
    /// otherwise) · (nonfatal, USE completed) · (nonfatal, otherwise). The default is §2023:9.1.13.1's — a fatal status
    /// transfers control "to the end of the statement that produced the fatal exception condition", the SORT/MERGE
    /// — and §2023:14.6.13.1.4's nonfatal "execution continues".</summary>
    /// <para>The cells are COBOL-2002's and later; <see cref="Cells85"/> lists the two COBOL-85 differs on.</para>
    public static TheoryData<bool, string, string> Cells => new()
    {
        // SORT — §2023:14.9.40.4 GR12 a)/b) (USING), GR15 (GIVING): fatal terminates, nonfatal continues, USE or not.
        { false, "UsingOpen", "TTCC" },
        { false, "UsingRead", "TTCC" },
        { false, "UsingClose", "TTCC" },
        { false, "GivingOpen", "TTCC" },
        { false, "GivingWrite", "TTCC" },
        { false, "GivingClose", "TTCC" },
        // MERGE — §2023:14.9.24.4 GR7a: a nonfatal OPEN terminates unless a USE procedure completes normally.
        { true, "UsingOpen", "TTCT" },
        { true, "UsingRead", "TTCC" },
        // GR7's closing paragraph: a nonfatal CLOSE continues with a normal USE and with none.
        { true, "UsingClose", "TTCC" },
        // GR12 a): fatal OPEN + a USE that completes normally => that file is BYPASSED.
        { true, "GivingOpen", "BTCC" },
        // GR12 b): any WRITE exception — "the MERGE continues execution, otherwise the MERGE statement is terminated".
        { true, "GivingWrite", "CTCT" },
        { true, "GivingClose", "TTCC" },
    };

    /// <summary>The COBOL-85 cells that differ (DialectBehavior.MergeTerminatesOnUnhandledNonfatalTransfer):
    /// §1985:XI.4.1.4 GR7 and GR11 perform the implicit functions "such that any associated USE AFTER EXCEPTION/ERROR
    /// procedures are executed" and print neither GR7 a)'s nor GR12 b)'s termination (both begin at §2002:14.8.23.3), so
    /// a nonfatal status continues whether or not a USE procedure ran. Every other cell is the same at 85.</summary>
    public static TheoryData<bool, string, string> Cells85 => new()
    {
        { true, "UsingOpen", "TTCC" },
        { true, "GivingWrite", "CTCC" },
    };

    private static string Letters(TransferRule r)
    {
        static char L(Disposition d) => d switch { Disposition.Continue => 'C', Disposition.Terminate => 'T', _ => 'B' };
        return new string([L(r.FatalCompleted), L(r.FatalOtherwise), L(r.NonfatalCompleted), L(r.NonfatalOtherwise)]);
    }

    [Theory]
    [MemberData(nameof(Cells))]
    public void EveryCell_IsTheRuleThatDecidesIt(bool merge, string io, string cells)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Equal(cells, Letters(RuleFor(merge, Enum.Parse<TransferIo>(io), edition)));
    }

    /// <summary>At COBOL-85 each cell is <see cref="Cells85"/>'s where it lists one, and the later editions' otherwise.</summary>
    [Theory]
    [MemberData(nameof(Cells))]
    public void EveryCell_At85_IsThe1985Rule(bool merge, string io, string cells)
    {
        var differs = Cells85.Where(row => (bool)row[0] == merge && (string)row[1] == io).Select(row => (string)row[2]).ToArray();
        Assert.Equal(differs.Length == 1 ? differs[0] : cells, Letters(RuleFor(merge, Enum.Parse<TransferIo>(io), 85)));
    }

    /// <summary>The one fatal status that continues whatever the cell says: the status of a connector the refused implicit OPEN
    /// left unopened, which the statement goes on past by §2023:14.9.40.4 GR15 ("the SORT statement continues") and
    /// §2023:14.9.24.4 GR12a ("processed as if the exception did not exist"). MERGE's GR12b names every WRITE exception
    /// itself, and no USING cell has one: a file that is not read has no complete result to go on to.</summary>
    [Theory]
    [InlineData(false, "UsingOpen", null)]
    [InlineData(false, "UsingRead", null)]
    [InlineData(false, "UsingClose", null)]
    [InlineData(false, "GivingOpen", null)]
    [InlineData(false, "GivingWrite", "48")]
    [InlineData(false, "GivingClose", "42")]
    [InlineData(true, "UsingOpen", null)]
    [InlineData(true, "UsingRead", null)]
    [InlineData(true, "UsingClose", null)]
    [InlineData(true, "GivingOpen", null)]
    [InlineData(true, "GivingWrite", null)]
    [InlineData(true, "GivingClose", "42")]
    public void NotOpenStatus_ContinuesOnlyAfterAGivingOpen(bool merge, string io, string? status)
    {
        foreach (int edition in new[] { 85, 2002, 2014, 2023 })
            Assert.Equal(status, RuleFor(merge, Enum.Parse<TransferIo>(io), edition).NotOpenStatus);
    }

    [Fact]
    public void TheCellTable_CoversEveryVerbAndEveryAsIfStatement()
    {
        var covered = Cells.Select(row => ((bool)row[0], (string)row[1])).ToHashSet();
        foreach (bool merge in new[] { false, true })
            foreach (var io in Enum.GetValues<TransferIo>())
                Assert.Contains((merge, io.ToString()), covered);
    }

    /// <summary>A Bypass is only meaningful for a GIVING file (it skips that file's WRITE loop and CLOSE).</summary>
    [Fact]
    public void Bypass_OnlyOnAGivingOpen()
    {
        foreach (bool merge in new[] { false, true })
            foreach (var io in Enum.GetValues<TransferIo>())
            {
                foreach (int edition in new[] { 85, 2002, 2014, 2023 })
                {
                    bool any = Letters(RuleFor(merge, io, edition)).Contains('B');
                    if (any) Assert.Equal(TransferIo.GivingOpen, io);
                }
            }
    }
}
