// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The run-unit EXTERNAL file-connector conformance check (ISO §2023:14.8.4.2, <see cref="ExternalTable"/> DataMismatch,
/// §24 review V45-sentinel). Conjunct 1 — the FILE STATUS / RELATIVE KEY / LINAGE data items of an external file
/// connector SHALL BE external data items — is the descriptor's own <see cref="ExternalFileDescriptor.NonExternalItem"/> field,
/// set by the codegen when a present item is not external. Two non-external describers would compare EQUAL
/// (<c>"!" == "!"</c>) and silently pass; either describer's mark is a violation regardless of equality. Conjunct 2 (same
/// corresponding item) is the equality of the reference texts, which no reader splits or searches (a ';'-split would find a "!" token inside a record name externalized AS "A;!;B" and raise a false mismatch). A null ref (clause
/// unspecified) is never a violation. The single-program face of conjunct 1 is enforced at COMPILE time (COBOL1624); this covers
/// the cross-compilation / permissive-carried-to-runtime face.
/// </summary>
public class ExternalTableTests
{
    private static ExternalFileDescriptor File(string? fs = null, string? rk = null, string? ln = null, bool nonExternal = false) =>
        new(FileStatusRef: fs, RelativeKeyRef: rk, LinageRef: ln, NonExternalItem: nonExternal);

    [Fact]   // V45-sentinel: BOTH describers name a non-external FILE STATUS item — the both-non-external false negative.
    public void BothNonExternalFileStatus_RaisesDataMismatch()
    {
        var t = new RunUnit().External;
        t.Describe("A", "F", File(fs: "!", nonExternal: true), ExternalChecks.DataMismatch);   // first describer: nothing to compare
        var ex = Assert.Throws<CobolCallException>(() =>
            t.Describe("B", "F", File(fs: "!", nonExternal: true), ExternalChecks.DataMismatch));
        Assert.Equal("EC-EXTERNAL-DATA-MISMATCH", ex.EcName);
    }

    [Fact]   // A non-external LINAGE operand among others; both describers carry the IDENTICAL reference, so equality alone
             // would miss it — the mark must still raise.
    public void NonExternalLinageOperand_RaisesDataMismatch()
    {
        var t = new RunUnit().External;
        t.Describe("A", "F", File(ln: "6:EXT-LN;1:!;2:=2;", nonExternal: true), ExternalChecks.DataMismatch);
        var ex = Assert.Throws<CobolCallException>(() =>
            t.Describe("B", "F", File(ln: "6:EXT-LN;1:!;2:=2;", nonExternal: true), ExternalChecks.DataMismatch));
        Assert.Equal("EC-EXTERNAL-DATA-MISMATCH", ex.EcName);
    }

    [Fact]   // an external record named AS "A;!;B" puts ';' and '!' inside the key; two describers of
             // that one external item agree and must NOT raise.
    public void KeyHoldingSemicolonAndBang_NoRaise()
    {
        const string key = "5:A;!;B|1:L|||0|4";
        var t = new RunUnit().External;
        t.Describe("A", "F", File(ln: $"{key.Length}:{key};"), ExternalChecks.DataMismatch);
        t.Describe("B", "F", File(ln: $"{key.Length}:{key};"), ExternalChecks.DataMismatch);   // no throw
    }

    [Fact]   // Positive control: two all-external, same-identity describers do NOT raise.
    public void MatchingExternalRefs_NoRaise()
    {
        var t = new RunUnit().External;
        t.Describe("A", "F", File(fs: "EXT-ST", ln: "6:EXT-LN;2:=2;"), ExternalChecks.DataMismatch);
        t.Describe("B", "F", File(fs: "EXT-ST", ln: "6:EXT-LN;2:=2;"), ExternalChecks.DataMismatch);   // no throw
    }

    [Fact]   // A null ref (clause unspecified in both) is not a violation — must not spuriously raise.
    public void UnspecifiedRefs_NoRaise()
    {
        var t = new RunUnit().External;
        t.Describe("A", "F", File(), ExternalChecks.DataMismatch);
        t.Describe("B", "F", File(), ExternalChecks.DataMismatch);   // no throw
    }

    /// <summary>The one table of the conditions (<see cref="ExternalFileDescriptor.ConditionsOf"/>), item by item: §2023:14.8.4.4 (every item of §2023:12.4.5.3 GR1, the presence of a
    /// FILE STATUS or RELATIVE KEY clause included) is EC-EXTERNAL-FILE-MISMATCH, §2023:14.8.4.2 (items of other storage) EC-EXTERNAL-DATA-MISMATCH; two items of other storage are both.</summary>
    [Theory]
    [InlineData("entry", ExternalChecks.FileMismatch)]
    [InlineData("delimiter", ExternalChecks.FileMismatch)]
    [InlineData("status in one", ExternalChecks.FileMismatch)]
    [InlineData("key in one", ExternalChecks.FileMismatch)]
    [InlineData("status differs", ExternalChecks.FileMismatch | ExternalChecks.DataMismatch)]
    [InlineData("key differs", ExternalChecks.FileMismatch | ExternalChecks.DataMismatch)]
    [InlineData("status not external in one", ExternalChecks.FileMismatch | ExternalChecks.DataMismatch)]
    [InlineData("linage differs", ExternalChecks.DataMismatch)]
    [InlineData("the same", ExternalChecks.None)]
    public void EachDifference_IsTheConditionOfItsRule(string difference, ExternalChecks expected)
    {
        var full = new ExternalFileDescriptor("2:S1|0|2", "2:K1|0|2", "7:2:L1|0|2;", "F", "STANDARD-1");
        var other = difference switch
        {
            "entry" => full with { SelectFingerprint = "G" },
            "delimiter" => full with { RecordDelimiter = "BINARY-SEQUENTIAL" },
            "status in one" => full with { FileStatusRef = null },
            "key in one" => full with { RelativeKeyRef = null },
            "status differs" => full with { FileStatusRef = "2:S2|0|2" },
            "key differs" => full with { RelativeKeyRef = "2:K2|0|2" },
            "status not external in one" => full with { FileStatusRef = ExternalFileDescriptor.NotExternal, NonExternalItem = true },
            "linage differs" => full with { LinageRef = "3:=10;" },
            _ => full with { },
        };
        Assert.Equal(expected, full.Violated(other));
        Assert.Equal(expected, other.Violated(full));
        foreach (var (gate, name) in new[] { (ExternalChecks.DataMismatch, "EC-EXTERNAL-DATA-MISMATCH"), (ExternalChecks.FileMismatch, "EC-EXTERNAL-FILE-MISMATCH") })
        {
            var t = new RunUnit().External;
            t.Describe("A", "F", full, gate);
            if ((expected & gate) == 0) t.Describe("B", "F", other, gate);   // no throw: the difference is not this condition
            else Assert.Equal(name, Assert.Throws<CobolCallException>(() => t.Describe("B", "F", other, gate)).EcName);
        }
    }

    [Fact]   // §2023:13.18.22.4 GR6 compares the byte count of records that define one; a null count (a variable-length
    public void FixedRecordsOfDifferentSize_RaiseFormatConflict_VariableLengthRecordsDoNot()   // record) defines none and agrees.
    {
        var t = new RunUnit().External;
        t.Describe("A", "R", new ExternalRecordDescriptor(ByteCount: 4), ExternalChecks.FormatConflict);
        var ex = Assert.Throws<CobolCallException>(() =>
            t.Describe("B", "R", new ExternalRecordDescriptor(ByteCount: 5), ExternalChecks.FormatConflict));
        Assert.Equal("EC-EXTERNAL-FORMAT-CONFLICT", ex.EcName);

        var v = new RunUnit().External;
        v.Describe("A", "R", new ExternalRecordDescriptor(ByteCount: null), ExternalChecks.FormatConflict);
        v.Describe("B", "R", new ExternalRecordDescriptor(ByteCount: null), ExternalChecks.FormatConflict);   // no throw
        v.Describe("C", "R", new ExternalRecordDescriptor(ByteCount: 9), ExternalChecks.FormatConflict);      // no throw
        var vv = new RunUnit().External;
        vv.Describe("A", "R", new ExternalRecordDescriptor(ByteCount: null, ConstantRecord: true), ExternalChecks.FormatConflict);
        Assert.Throws<CobolCallException>(() =>   // the identity facts are still compared
            vv.Describe("B", "R", new ExternalRecordDescriptor(ByteCount: null), ExternalChecks.FormatConflict));
    }
}
