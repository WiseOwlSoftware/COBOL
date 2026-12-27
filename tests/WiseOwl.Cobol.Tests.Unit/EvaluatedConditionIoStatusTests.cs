// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// An exception condition that program text the CONNECTOR evaluates sets to exist (a SELECT WHEN condition, a LINAGE operand) leaves the
/// input-output statement as an exception, with the I-O status already set (ISO §2023:9.1.13.1: "prior to the execution of any applicable
/// exception processing statements"; docs/conformance/3/D-IO-EVALUATED-CONDITION.md). The conformance cases pb7912_* show what a program is told; these
/// are the parts of the connector's state that a program with one file connector, or one edition, cannot show.
/// </summary>
public sealed class EvaluatedConditionIoStatusTests
{
    private static CobolFatalException Condition() => new("EC-LOCALE-MISSING", "a condition of the program's text");

    /// <summary>The file FileHarness describes, with a record format whose SELECT WHEN clauses <paramref name="select"/> evaluates.</summary>
    private static FileRegistry WithSelector(string host, Func<string, int> select)
    {
        var reg = new FileRegistry();
        FileHarness.Register(reg, "A", host, FileOrg.Sequential);
        var plan = new RecordPlan(8, new RecordStep(RecordStepKind.Display, 0, 8));
        reg.Registration.RegisterRecordFormat("A", new RecordFormat(RecordFormatKinds.Character, [plan, plan], selectorOffset: 0));
        reg.Registration.RegisterRecordSelector("A", (image, entry) => select(image ?? "") == entry);
        return reg;
    }

    /// <summary>§2023:14.9.30.4 GR11 d): "the record lock associated with a successfully accessed record is set". The READ takes it before the retrieval, so one that a
    /// condition ends holds no lock: another connector locks and rewrites the record.</summary>
    [Fact]
    public void AReadWithLock_ThatAConditionEnds_IsUnsuccessful_AndHoldsNoLock()
    {
        string host = FileHarness.Tmp("evalread");
        try
        {
            FileHarness.Seed(host, FileOrg.Sequential, ["AAAA", "BBBB"]);
            var reg = WithSelector(host, _ => throw Condition());
            FileHarness.Register(reg, "B", host, FileOrg.Sequential);
            FileHarness.Open(reg, "A", FileOpenMode.IO);
            FileHarness.Open(reg, "B", FileOpenMode.IO);

            Assert.Throws<CobolFatalException>(() => FileHarness.ReadNext(reg, "A", out _, FileRecordLock.WithLock));
            Assert.Equal("45", reg.Status("A"));   // §2023:13.18.51.4 GR4, §2023:9.1.13.7 GR5

            Assert.Equal("00", FileHarness.ReadNext(reg, "B", out _, FileRecordLock.WithLock));   // '51' if A held it
            Assert.Equal("00", FileHarness.Rewrite(reg, "B", FileOrg.Sequential, 1, "ZZZZ"));
            Assert.Equal("46", FileHarness.ReadNext(reg, "A", out _));   // §2023:14.9.30.4 GR18
            reg.Close("A");
            reg.Close("B");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A REWRITE with the FILE phrase evaluates the clauses over the record it was given (§2023:13.18.51.4 GR1), before the medium is changed.</summary>
    [Fact]
    public void ARewrite_ThatAConditionEnds_IsUnsuccessful_AndLeavesTheRecord()
    {
        string host = FileHarness.Tmp("evalrewrite");
        try
        {
            FileHarness.Seed(host, FileOrg.Sequential, ["AAAA"]);
            bool raise = false;
            var reg = WithSelector(host, _ => raise ? throw Condition() : 0);
            FileHarness.Open(reg, "A", FileOpenMode.IO);
            Assert.Equal("00", FileHarness.ReadNext(reg, "A", out _));
            raise = true;
            Assert.Throws<CobolFatalException>(() => FileHarness.Rewrite(reg, "A", FileOrg.Sequential, 1, "ZZZZ"));
            Assert.Equal("45", reg.Status("A"));
            raise = false;
            // §2023:14.9.35.4 GR5: the last input-output statement before this REWRITE is not a successful READ
            Assert.Equal("43", FileHarness.Rewrite(reg, "A", FileOrg.Sequential, 1, "ZZZZ"));
            reg.Close("A");
            FileHarness.Open(reg, "A", FileOpenMode.Input);
            Assert.Equal("00", FileHarness.ReadNext(reg, "A", out string image));
            Assert.Equal(FileHarness.Rec(1, "AAAA"), image);
            reg.Close("A");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>From COBOL-2002 the LINAGE operands are read at the completion of the OPEN, so the file is open when one sets a condition and the CLOSE
    /// ends the page it broke; at COBOL-85 a violating OPEN is refused before the file is opened (DialectBehavior.LinageViolatingOpenLeavesFileOpen).</summary>
    [Theory]
    [InlineData(2023, true)]
    [InlineData(2014, true)]
    [InlineData(2002, true)]
    [InlineData(1985, false)]
    public void AnOpenOutput_ThatALinageOperandEnds_IsUnsuccessful(int edition, bool open)
    {
        string host = FileHarness.Tmp("evallinage");
        try
        {
            var reg = new FileRegistry();
            FileHarness.Register(reg, "A", host, FileOrg.Sequential, edition: edition);
            Assert.Throws<CobolFatalException>(() => reg.Open("A", FileOpenMode.Output, host, assignDynamic: false, page: () => throw Condition()));
            Assert.Equal("90", reg.Status("A"));
            Assert.Equal(open, reg.IsOpen("A"));
            if (open) reg.Close("A");
            reg.Open("A", FileOpenMode.Output, host, assignDynamic: false, page: () => new LinagePage(3, null, 0, 0));
            Assert.Equal("00", reg.Status("A"));
            reg.Close("A");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The three answers a statement's guard asks for: a status the statement set stands, one it did not set is '9B', and an operation that
    /// had not begun (the MOVE of a FROM phrase) changes nothing.</summary>
    [Fact]
    public void TheGuardsQuestion_KeepsAStatusTheStatementSet_AndSetsOneItDidNot()
    {
        string host = FileHarness.Tmp("evalguard");
        try
        {
            FileHarness.Seed(host, FileOrg.Sequential, ["AAAA", "BBBB"]);
            var reg = new FileRegistry();
            FileHarness.Register(reg, "A", host, FileOrg.Sequential);
            FileHarness.Open(reg, "A", FileOpenMode.Input);

            Assert.False(reg.EndAtCondition("A", before: -1, positions: true));
            Assert.Equal("00", reg.Status("A"));

            int before = reg.StatusUpdates("A");
            Assert.Equal("00", FileHarness.ReadNext(reg, "A", out _));   // the value it had, and set by this statement
            Assert.True(reg.EndAtCondition("A", before, positions: true));
            Assert.Equal("00", reg.Status("A"));

            Assert.True(reg.EndAtCondition("A", reg.StatusUpdates("A"), positions: true));
            Assert.Equal("9B", reg.Status("A"));
            Assert.Equal("46", FileHarness.ReadNext(reg, "A", out _));   // §2023:14.9.30.4 GR18
            reg.Close("A");
            Assert.Equal("00", reg.Status("A"));
        }
        finally { FileHarness.TryDelete(host); }
    }
}
