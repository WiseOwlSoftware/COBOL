// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>The rows and the comparison of the interruption matrix, step S2 of <c>docs/rearchitecture/DESIGN-statement-interruption.md</c>.</summary>
internal static class InterruptionMatrix
{
    /// <summary>The editions that have the exception condition facility.</summary>
    public static readonly int[] Editions = [2002, 2014, 2023];

    /// <summary>The back ends.</summary>
    public static readonly BackendId[] Backends = [BackendId.CSharp, BackendId.CilCecil, BackendId.CilSrm];

    /// <summary>Every edition and back end of each form <paramref name="keep"/> keeps, in an order in which a row's number modulo nine is its edition and back end, so that a partition's
    /// rows share one compiled program.</summary>
    public static IEnumerable<object[]> Rows(Func<StatementForm, bool> keep) =>
        from form in StatementForms.All.Where(keep) from edition in Editions from backend in Backends select new object[] { form.Name, edition, BackendNames.Of(backend) };

    /// <summary>The back end a row names.</summary>
    public static BackendId Backend(string name) => Backends.Single(b => BackendNames.Of(b) == name);

    /// <summary>How the observation of <paramref name="cell"/> differs from the expected trace; null when it does not, or when the standard leaves the cell open.</summary>
    public static string? Difference(Cell cell, Observation? observed, bool ending)
    {
        Expectation expected = TraceInterpreter.Expect(cell, ending);
        if (expected.Open is not null) return null;
        string expectedTrace = string.Join(" | ", expected.Trace);
        string observedTrace = observed is null ? "(the run did not reach the cell)" : string.Join(" | ", observed.Trace);
        var items = new StringBuilder();
        if (!ending && observed is not null)
            foreach (var (name, _, _) in InterruptionProgram.Items.Where(i => !expected.OpenItems.Contains(i.Name)))
            {
                string value = observed.Items.GetValueOrDefault(name, "(not shown)");
                if (value != expected.Items[name]) items.Append($"\n      {name}: expected [{expected.Items[name]}], observed [{value}]");
            }
        bool ended = !ending || observed is null || (observed.ExitCode != 0 && observed.Items.Count == 0);
        if (observed is not null && Shows(expected.Trace, observed.Trace) && items.Length == 0 && ended) return null;
        string unended = ended ? "" : $"\n      the run unit was to end abnormally; it ended with exit code {observed!.ExitCode}";
        string stopped = !ending && observed is { Items.Count: 0 } ? $"\n      the run ended in the cell with exit code {observed.ExitCode}: {observed.Detail}" : "";
        return $"  {cell}\n      statement: {cell.Form.Statement}\n      expected trace: {expectedTrace}\n      observed trace: {observedTrace}{items}{unended}{stopped}\n      by "
            + string.Join("\n      by ", expected.Rules);
    }

    /// <summary>Whether <paramref name="observed"/> is <paramref name="expected"/>, with or without each text that may be absent.</summary>
    private static bool Shows(IReadOnlyList<string> expected, IReadOnlyList<string> observed)
    {
        int next = 0;
        foreach (string text in expected)
        {
            bool optional = text.EndsWith(TraceInterpreter.Optional, StringComparison.Ordinal);
            if (next < observed.Count && observed[next] == (optional ? text[..^TraceInterpreter.Optional.Length] : text)) next++;
            else if (!optional) return false;
        }
        return next == observed.Count;
    }

    /// <summary>Compares the cells of <paramref name="form"/>, and fails with every cell that differs and is not a known failure, and with every known failure that does not differ.</summary>
    public static void Verify(string form, int edition, string backend, bool ending)
    {
        StatementForm declared = StatementForms.All.Single(f => f.Name == form);
        InterruptionRun run = InterruptionRun.Of(edition, Backend(backend));
        var failures = new List<string>();
        foreach (Cell cell in ending ? declared.EndingCells(edition) : declared.Cells(edition))
        {
            string? difference = Difference(cell, ending ? run.ObserveEnding(cell) : run.Observe(cell), ending);
            KnownFailure? known = KnownFailures.Of(cell);
            if (difference is not null && known is null) failures.Add(difference);
            if (difference is null && known is not null)
                failures.Add($"  {cell} is listed as a known failure of kb/Work {known.Note} and does not fail: remove it from {nameof(KnownFailures)}");
        }
        Assert.True(failures.Count == 0, $"{form} at {edition} with {backend}: {failures.Count} cell(s)\n{string.Join("\n", failures)}");
    }
}

/// <summary>
/// The interruption matrix: each form's statement, interrupted at each point, under each handler, shows the trace that its declared steps and the edition's rules give
/// (<see cref="TraceInterpreter"/>). Partition n holds the rows of one edition and one back end.
/// </summary>
public abstract class StatementInterruptionTestsBase<TSlot>
    where TSlot : ITestPartitionSlot
{
    /// <summary>One partition for each edition and back end.</summary>
    public const int Partitions = 9;

    /// <summary>The partition's share of <see cref="AllForms"/>.</summary>
    public static IEnumerable<object[]> Forms() => TestPartitioning.SliceRows<TSlot>(AllForms(), Partitions);

    /// <summary>Every form at every edition with every back end.</summary>
    [PartitionedRowSource(nameof(Forms))]
    public static IEnumerable<object[]> AllForms() => InterruptionMatrix.Rows(_ => true);

    /// <summary>The partition's share of <see cref="AllEndingForms"/>.</summary>
    public static IEnumerable<object[]> EndingForms() => TestPartitioning.SliceRows<TSlot>(AllEndingForms(), Partitions);

    /// <summary>The forms that have a cell that ends the run unit.</summary>
    [PartitionedRowSource(nameof(EndingForms))]
    public static IEnumerable<object[]> AllEndingForms() => InterruptionMatrix.Rows(f => f.EndingCells(2023).Any());

    /// <summary>The cells after which the run unit goes on.</summary>
    [Theory]
    [MemberData(nameof(Forms))]
    public void InterruptedStatement_ShowsTheTraceOfItsSteps(string form, int edition, string backend) => InterruptionMatrix.Verify(form, edition, backend, ending: false);

    /// <summary>The cells of a fatal condition that ends the run unit.</summary>
    [Theory]
    [MemberData(nameof(EndingForms))]
    public void FatalCondition_EndsTheRunUnit(string form, int edition, string backend) => InterruptionMatrix.Verify(form, edition, backend, ending: true);
}

/// <summary>The tables of the interruption matrix: they need no program.</summary>
public sealed class StatementInterruptionTableTests
{
    /// <summary>Every edition's cells, with whether each ends the run unit.</summary>
    private static IEnumerable<(Cell Cell, bool Ending)> Cells() => InterruptionMatrix.Editions.SelectMany(e =>
        InterruptionRun.CellsOf(e).Select(c => (c, false)).Concat(InterruptionRun.EndingOf(e).Select(c => (c, true))));

    /// <summary>Every form of every known failure exists and has a cell that the entry lists, and no cell is listed twice.</summary>
    [Fact]
    public void KnownFailures_ListCellsOfTheMatrix()
    {
        var cells = Cells().Select(c => c.Cell).ToList();
        foreach (KnownFailure known in KnownFailures.All)
            foreach (string form in known.Forms)
                Assert.True(cells.Any(c => c.Form.Name == form && known.Lists(c)), $"{known.Note} lists no cell of {form}");
        Assert.DoesNotContain(cells, c => KnownFailures.All.Count(k => k.Lists(c)) > 1);
    }

    /// <summary>No known failure is a cell whose result the standard leaves open: such a cell cannot fail.</summary>
    [Fact]
    public void KnownFailures_AreNotOpen() =>
        Assert.DoesNotContain(Cells(), c => KnownFailures.Of(c.Cell) is not null && TraceInterpreter.Expect(c.Cell, c.Ending).Open is not null);

    /// <summary>The words every rule quotes are in the text of the edition it cites. That they are in the cited rule is the citation audit's question
    /// (<c>scripts/spec/audit_code_citations.py</c>), which does not report words that are nowhere.</summary>
    [Fact]
    public void Rules_QuoteTheirEditionsText()
    {
        var texts = InterruptionMatrix.Editions.ToDictionary(e => e, e => Plain(File.ReadAllText(TestRepo.At("specs", $"ISO_COBOL_{e}.md"))));
        int read = 0;
        foreach (var field in typeof(Rules).GetFields())
        {
            var rule = (Rule)field.GetValue(null)!;
            foreach (var (edition, text) in new[] { (2002, rule.In2002), (2014, rule.In2014), (2023, rule.In2023) })
            {
                if (text is null) continue;
                int open = text.IndexOf('"', StringComparison.Ordinal);
                Assert.StartsWith($"§{edition}:", text, StringComparison.Ordinal);
                Assert.True(texts[edition].Contains(Plain(text[(open + 1)..text.LastIndexOf('"')]), StringComparison.Ordinal), $"{field.Name}: COBOL-{edition} does not have the words of {text}");
                read++;
            }
        }
        Assert.True(read > 0);
    }

    /// <summary>The words of a text, which is what <c>cite.py</c> compares: marks and spacing are typography.</summary>
    private static string Plain(string text) => string.Join(' ', new string([.. text.Select(c => char.IsLetterOrDigit(c) || c == '_' ? char.ToLowerInvariant(c) : ' ')])
        .Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));

    /// <summary>Every form has a cell that the standard decides at every edition, beside its normal execution.</summary>
    [Fact]
    public void EveryForm_HasADecidedInterruption()
    {
        foreach (int edition in InterruptionMatrix.Editions)
            foreach (StatementForm form in StatementForms.All)
                Assert.Contains(form.Cells(edition), c => c.Point.Kind != PointKind.Normal && TraceInterpreter.Expect(c).Open is null);
    }
}

/// <summary>COBOL-2002, C#.</summary>
public sealed class StatementInterruptionTests_P0 : StatementInterruptionTestsBase<Slot0>;

/// <summary>COBOL-2002, Cecil.</summary>
public sealed class StatementInterruptionTests_P1 : StatementInterruptionTestsBase<Slot1>;

/// <summary>COBOL-2002, System.Reflection.Metadata.</summary>
public sealed class StatementInterruptionTests_P2 : StatementInterruptionTestsBase<Slot2>;

/// <summary>COBOL-2014, C#.</summary>
public sealed class StatementInterruptionTests_P3 : StatementInterruptionTestsBase<Slot3>;

/// <summary>COBOL-2014, Cecil.</summary>
public sealed class StatementInterruptionTests_P4 : StatementInterruptionTestsBase<Slot4>;

/// <summary>COBOL-2014, System.Reflection.Metadata.</summary>
public sealed class StatementInterruptionTests_P5 : StatementInterruptionTestsBase<Slot5>;

/// <summary>COBOL-2023, C#.</summary>
public sealed class StatementInterruptionTests_P6 : StatementInterruptionTestsBase<Slot6>;

/// <summary>COBOL-2023, Cecil.</summary>
public sealed class StatementInterruptionTests_P7 : StatementInterruptionTestsBase<Slot7>;

/// <summary>COBOL-2023, System.Reflection.Metadata.</summary>
public sealed class StatementInterruptionTests_P8 : StatementInterruptionTestsBase<Slot8>;
