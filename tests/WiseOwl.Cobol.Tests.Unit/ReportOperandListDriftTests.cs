// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A REPORT PRINTABLE ITEM'S VALUE/SOURCE OPERANDS ARE A LIST, CYCLED BY ONE READER, AND A VALUE IS NOT A
/// MOVE.
///
/// <para>ISO writes the same two rules twice, once per clause: §2023:13.18.63.3 SR35 / §2023:13.18.53.3 SR6 (a
/// multi-operand clause requires a repeating entry and an operand count that matches its repetitions) and
/// §2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4 ("successive operands are assigned to successive repeating printable
/// items … If no further operands remain, assignment begins again from the first operand"). The compiler holds
/// ONE operand list (<see cref="ReportFieldModel.Sources"/>), ONE cycling reader
/// (<see cref="ReportFieldModel.SourceAt"/>) and ONE syntax screen
/// (<c>ReportSectionBinder.ScreenRepeatingOperandCount</c>), each fed by both clauses.</para>
///
/// <para>GR23's SECOND sentence — the wrap-around — has no reachable COBOL source today: SR35 admits a short
/// operand list only when a HIGHER-level repeating entry multiplies the count, and both higher-level vehicles
/// (report-group OCCURS, the multiple LINE clause) stage loud. A rule with no reachable population is a rule
/// nothing contradicts (feedback_a_dead_lookup_is_also_unverified), so the wrap is asserted DIRECTLY on the
/// model here, and it will still be right on the day the OCCURS vehicle lands.</para>
/// </summary>
public sealed class ReportOperandListDriftTests
{
    private static ReportFieldModel Field(int columns, params ReportFieldSource[] sources) => new()
    {
        Columns = Enumerable.Range(1, columns).Select(c => new ReportColumnSpec(false, c * 5)).ToList(),
        PrintItem = new DataItem { Level = 3, ClrName = "_t", CobolName = "T" },
        Sources = sources,
        Entry = new ReportEntry { Level = 3, At = default, Qualification = [], IsSumCounter = false, Format = ReportEntryFormat.Elementary },
    };

    /// <summary>ISO §2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4, sentence 1: successive operands go to successive
    /// repetitions, in order.</summary>
    [Fact]
    public void SuccessiveOperands_GoToSuccessiveRepetitions()
    {
        var f = Field(3, new FieldValueSource("\"AAA\""), new FieldValueSource("\"BBB\""), new FieldValueSource("\"CCC\""));
        Assert.Equal(["\"AAA\"", "\"BBB\"", "\"CCC\""],
            Enumerable.Range(0, 3).Select(r => ((FieldValueSource)f.SourceAt(r)).Raw).ToArray());
    }

    /// <summary>ISO §2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4, sentence 2: "If no further operands remain, assignment
    /// begins again from the first operand." Unreachable from COBOL source while the higher-level repetition
    /// vehicles stage loud — asserted on the model so the day one lands, this is already right.</summary>
    [Fact]
    public void OperandsExhausted_AssignmentBeginsAgainFromTheFirst()
    {
        var f = Field(5, new FieldValueSource("\"A\""), new FieldValueSource("\"B\""));
        Assert.Equal(["\"A\"", "\"B\"", "\"A\"", "\"B\"", "\"A\""],
            Enumerable.Range(0, 5).Select(r => ((FieldValueSource)f.SourceAt(r)).Raw).ToArray());
    }

    /// <summary>A single-operand clause — the COBOL-85 shape and the overwhelming majority of real report
    /// entries — gives every repetition the same operand, which is GR23 applied to a one-element list rather
    /// than a separate rule.</summary>
    [Fact]
    public void OneOperand_FeedsEveryRepetition()
    {
        var f = Field(4, new FieldValueSource("\"X\""));
        Assert.All(Enumerable.Range(0, 4), r => Assert.Equal("\"X\"", ((FieldValueSource)f.SourceAt(r)).Raw));
    }
}
