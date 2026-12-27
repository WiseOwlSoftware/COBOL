// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ A FILE SORT OR MERGE THAT COMPARES A KEY WHOSE CONTENT IS NOT VALID SETS THE INCOMPATIBLE-DATA CONDITION, ITS
/// OWN AND BEFORE ANY RECORD IS RETURNED (ISO §2023:14.9.40.4 GR8, §2023:14.9.24.4 GR3, §2023:14.6.13.2 GR2 and GR3;
/// docs/CONFORMANCE.md §3 D-SORT-KEY-CONTENT). The suite cases <c>pb8081_file_sort_invalid_numeric_key</c> and
/// <c>pb8081_sort_key_not_finite</c> show the condition in a program; these tests hold what a small portable program cannot
/// reach: the representations the implementor defines, and the records that meet while a RELEASE or a RETURN is the statement
/// executing.</summary>
public sealed class SortKeyCheckTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("pb8081-sortkey-");

    public void Dispose() => ScratchDirectory.Remove(_dir);

    private static NumProfile Numeric(int digits, NumericByteForm form, int width) => new()
    {
        Digits = digits, FractionDigits = 0, Signed = false, Truncation = NumericTruncation.DigitCount,
        ByteForm = form, StorageLength = width,
    };

    private static readonly NumProfile Zoned4 = Numeric(4, NumericByteForm.Zoned, 4);

    private void InRunUnit(Action body) => RunUnit.Run(unit =>
    {
        unit.SortFiles.Memory = new SortMemory(SortMemory.MinimumLimitBytes, _dir);
        body();
    });

    private static void Release(string sd, string image) => CobolSort.Release(sd, TransferRecord.Undivided(image), image.Length, 0, image.Length);

    /// <summary>The condition a SORT of <paramref name="images"/> on <paramref name="key"/> sets, null for none.</summary>
    private static string? ConditionOfSorting(CobolSort.Key key, params string[] images)
    {
        const string sd = "PB8081-ONE";
        try
        {
            CobolSort.Init(sd, [key]);
            foreach (string image in images) Release(sd, image);
            CobolSort.Sort(sd, duplicatesInOrder: false);
            return null;
        }
        catch (CobolFatalException e)
        {
            Assert.True(e.RaisedBySortMerge);   // §2023:14.6.13.1.3 GR2: the executed statement is the SORT
            return e.EcName;
        }
        finally
        {
            CobolSort.Close(sd);
        }
    }

    /// <summary>§2023:8.8.4.4.4 GR3n decides what is valid for the usage: a packed digit half-byte above 9 is not, a binary value
    /// outside the PICTURE's range is not, and what an IF calls NUMERIC is.</summary>
    [Theory]
    [InlineData("0012", "00A1", NumericByteForm.Zoned, "EC-DATA-INCOMPATIBLE")]
    [InlineData("0012", "0021", NumericByteForm.Zoned, null)]
    [InlineData("\u0001\u002F", "\u00AA\u00AF", NumericByteForm.Packed, "EC-DATA-INCOMPATIBLE")]
    [InlineData("\u0001\u002F", "\u0002\u001F", NumericByteForm.Packed, null)]
    [InlineData("\u0000\u000C", "\u00FF\u00FF", NumericByteForm.Binary, "EC-DATA-INCOMPATIBLE")]
    [InlineData("\u0000\u000C", "\u0003\u00E7", NumericByteForm.Binary, null)]
    public void EveryFixedPointRepresentation_IsTestedAsItsClassConditionTestsIt(string valid, string other, NumericByteForm form, string? expected) =>
        InRunUnit(() =>
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, true);
            var profile = Numeric(form is NumericByteForm.Zoned ? 4 : 3, form, valid.Length);
            Assert.Equal(expected, ConditionOfSorting(new(0, valid.Length, false, CobolSort.KeyClass.Numeric, profile), valid, other));
        });

    /// <summary>EC-DATA-NOT-FINITE is for the standard floating-point usages alone (§2023:14.6.13.2 GR3: "described with a standard
    /// floating-point usage"), and neither condition is set with its checking off.</summary>
    [Theory]
    [InlineData(true, true, "EC-DATA-NOT-FINITE")]
    [InlineData(false, true, null)]
    [InlineData(true, false, null)]
    public void OnlyAStandardFloatingPointKeyIsTestedForNotFinite(bool standard, bool notFiniteChecked, string? expected) =>
        InRunUnit(() =>
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, true);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataNotFinite, notFiniteChecked);
            var profile = Numeric(17, NumericByteForm.Ieee64, 8);
            const string one = "\u003F\u00F0\0\0\0\0\0\0", nan = "\u007F\u00F8\0\0\0\0\0\0";
            Assert.Equal(expected, ConditionOfSorting(new(0, 8, false, CobolSort.KeyClass.Numeric, profile, null, standard), one, nan));
        });

    /// <summary>The condition is the SORT's. The records meet while a RELEASE statement, whose own checking is off, fills the memory
    /// limit; the RELEASE goes on, and the SORT's sequence phase sets the condition its own checking asks for.</summary>
    [Fact]
    public void ARunSortedByARelease_SetsTheConditionInTheSort()
    {
        const string sd = "PB8081-SPILL";
        InRunUnit(() =>
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, true);
            CobolSort.Init(sd, [new(0, 4, false, CobolSort.KeyClass.Numeric, Zoned4)]);
            CobolSort.EnterProcedure(sd, output: false);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, false);   // the input procedure's statements
            string filler = new('x', 30);
            Release(sd, "00A1" + filler);
            for (int i = 0; i < 4_000; i++) CobolSort.ReleaseStatement(sd, TransferRecord.Undivided($"{i % 1000:D4}{filler}"), 0, 34);
            Assert.True(RunUnit.Current.SortFiles.Get(sd).Work.RunsWritten > 1);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, true);    // the SORT again
            var e = Assert.Throws<CobolFatalException>(() => CobolSort.Sort(sd, duplicatesInOrder: false));
            Assert.Equal("EC-DATA-INCOMPATIBLE", e.EcName);
            Assert.True(e.RaisedBySortMerge);
            CobolSort.Close(sd);
        });
    }

    /// <summary>A SORT that did not ask for the check when it began makes none, whatever a statement of its procedures asks for.</summary>
    [Fact]
    public void AnUncheckedSort_SetsNoCondition_AndReturnsEveryRecord()
    {
        const string sd = "PB8081-OFF";
        InRunUnit(() =>
        {
            CobolSort.Init(sd, [new(0, 4, false, CobolSort.KeyClass.Numeric, Zoned4)]);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, true);
            foreach (string image in (string[])["0012", "00A1", "0011"]) Release(sd, image);
            CobolSort.Sort(sd, duplicatesInOrder: false);
            int returned = 0;
            while (CobolSort.Return(sd, out _)) returned++;
            Assert.Equal(3, returned);
            CobolSort.Close(sd);
        });
    }

    /// <summary>A MERGE compares as its records are returned, so a checked one makes its comparisons first: the condition is set
    /// before the output procedure's first RETURN, from memory and from run files alike, and a MERGE of valid keys still returns
    /// every record, in order.</summary>
    [Theory]
    [InlineData(3, false)]
    [InlineData(3, true)]
    [InlineData(6_000, false)]
    [InlineData(6_000, true)]
    public void AMerge_SetsTheConditionBeforeItReturnsARecord(int recordsPerFile, bool invalid)
    {
        const string sd = "PB8081-MERGE";
        InRunUnit(() =>
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, true);
            CobolSort.Init(sd, [new(0, 4, false, CobolSort.KeyClass.Numeric, Zoned4)]);
            string filler = new('x', 30);
            for (int file = 0; file < 3; file++)
            {
                CobolSort.NextInput(sd);
                for (int i = 0; i < recordsPerFile; i++)
                    Release(sd, (invalid && file == 1 && i == recordsPerFile / 2 ? "00 1" : $"{i:D4}") + filler + file);
            }
            if (invalid)
            {
                var e = Assert.Throws<CobolFatalException>(() => CobolSort.Merge(sd));
                Assert.Equal("EC-DATA-INCOMPATIBLE", e.EcName);
            }
            else
            {
                CobolSort.Merge(sd);
                var got = new List<string>();
                while (CobolSort.Return(sd, out var record)) got.Add(record.Image[..4] + record.Image[^1]);
                Assert.Equal(Enumerable.Range(0, recordsPerFile).SelectMany(i => Enumerable.Range(0, 3).Select(f => $"{i:D4}{f}")).ToList(), got);
            }
            CobolSort.Close(sd);
        });
    }
}
