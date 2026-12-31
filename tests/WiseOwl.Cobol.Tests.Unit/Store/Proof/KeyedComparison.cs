// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// The comparison of the runtime with the reference: one scenario is executed by both, every status, record and record number has to agree, and at the end
/// a run unit that opens the file reads the same records by every key, forwards and backwards.
/// </summary>
internal static class KeyedComparison
{
    /// <summary>A difference: the step it showed at, and all statements up to it with what the reference answered.</summary>
    internal sealed record Difference(Scenario Scenario, int At, Step Step, Answer Reference, Answer Engine)
    {
        /// <summary>What two differences of one cause have in common, for the counts of a long run.</summary>
        public string Kind => $"{(Scenario.Shape.Indexed ? "indexed" : "relative")} {Scenario.Connectors[Step.Connector].Access} {Step.Verb}: reference {Reference.Status}, engine {Engine.Status}"
            + (Reference.Status == Engine.Status ? " with another record" : "");
    }

    /// <summary>The steps that read the whole file after the last one, by a connector of a run unit of its own: the last of <see cref="Scenario.Connectors"/>.</summary>
    public static Scenario WithAudit(Scenario s)
    {
        var audit = new Declaration(FileAccessMode.Dynamic, FileSharing.AllOther, FileLockMode.Manual, Multiple: false, Optional: true, RelativeKeyDigits: 0, CommitControlled: false);
        return s with { Connectors = [.. s.Connectors, audit], RunUnits = [.. s.RunUnits, s.RunUnits.Max() + 1] };
    }

    private static IEnumerable<Step> Audit(Scenario s, ReferenceSide reference)
    {
        int audit = s.Connectors.Length - 1;
        var commits = Enumerable.Range(0, audit).Where(i => s.Connectors[i].CommitControlled).Select(i => new Step(Verb.Commit, i)).ToArray();
        foreach (var commit in commits) yield return commit;
        for (int i = 0; i < audit; i++)
            if (reference.Connectors[i].Mode is not null) yield return new Step(Verb.Close, i);
        foreach (var commit in commits) yield return commit;
        foreach (var step in ReadAll(s.Shape, audit, reference.File)) yield return step;
    }

    /// <summary>The START that finds the first record by a key, or with <paramref name="back"/> the last: for an alternate key a comparison every value of it satisfies.</summary>
    public static Step ToTheEdge(ReferenceShape shape, int connector, int key, bool back)
    {
        if (key == 0) return new Step(back ? Verb.StartLast : Verb.StartFirst, connector);
        var by = shape.Keys[key];
        var characters = Enumerable.Range(0, 128).Select(c => (char)c).OrderBy(c => by.Order is null ? c : by.Order[c]).ToArray();
        return new Step(Verb.Start, connector, Key: key, Op: back ? "<=" : ">=", Area: new string(back ? characters[^1] : characters[0], shape.Maximum), Length: 1);
    }

    /// <summary>OPEN INPUT, every record by every key in both directions, CLOSE.</summary>
    public static IEnumerable<Step> ReadAll(ReferenceShape shape, int connector, ReferenceFile file)
    {
        yield return new Step(Verb.Open, connector, FileOpenMode.Input);
        for (int key = 0; key < Math.Max(1, shape.Keys.Length); key++)
        {
            int records = file.InOrder(key).Length;
            foreach (bool back in (bool[])[false, true])
            {
                yield return ToTheEdge(shape, connector, key, back);
                if (records > 0)
                    for (int i = 0; i <= records; i++) yield return new Step(back ? Verb.ReadPrevious : Verb.ReadNext, connector);   // the last one is at the end: '10'
            }
        }
        yield return new Step(Verb.Close, connector);
    }

    /// <summary>Execute <paramref name="steps"/> of <paramref name="scenario"/>, then read the file. Null when both sides agree.
    /// The file is a real one; unless <paramref name="synced"/>, a sync is not passed on, for what it promises shows only after a power failure. <paramref name="engineShape"/> gives the runtime
    /// another file than the reference, for the test of the comparison itself.</summary>
    public static Difference? Run(Scenario scenario, IReadOnlyList<Step> steps, bool synced = false, bool strict = false,
        ReferenceShape? engineShape = null)
    {
        string host = FileHarness.Tmp($"proof-{scenario.Seed}");
        var reference = new ReferenceSide(scenario, strict);
        var engine = new EngineSide(scenario with { Shape = engineShape ?? scenario.Shape }, host, synced ? null : (_, inner) => new UnsyncedMedium(inner));
        try
        {
            int at = 0;
            foreach (var step in steps.Concat(Audit(scenario, reference)))
            {
                if (!reference.Judges(step)) continue;
                var expected = reference.Run(step);
                var got = engine.Run(step);
                if (got != expected) return new Difference(scenario, at, step, expected, got);
                at++;
            }
            return null;
        }
        finally
        {
            engine.Dispose();
            FileHarness.TryDelete(host);
        }
    }

    /// <summary>The scenario of <paramref name="seed"/>, compared; a difference comes back with the fewest steps found that show one of its kind.</summary>
    public static Difference? Compare(int seed, ScenarioKind kind, int steps, bool synced = false, bool strict = false)
    {
        var scenario = ScenarioGenerator.Make(seed, kind, steps, strict);
        return Run(scenario, scenario.Steps, synced, strict) is { } found ? Shrink(found, strict) : null;
    }

    private static Difference Shrink(Difference found, bool strict)
    {
        var best = found;
        List<Step> steps = [.. found.Scenario.Steps.Take(found.At + 1)];
        for (int size = Math.Max(1, steps.Count / 2); ; size = Math.Max(1, size / 2))
        {
            bool shorter = false;
            for (int from = steps.Count - size; from >= 0; from -= size)
            {
                List<Step> fewer = [.. steps.Take(from), .. steps.Skip(from + size)];
                if (Run(found.Scenario, fewer, strict: strict) is not { } still || still.Kind != found.Kind) continue;
                (best, steps, shorter) = (still, fewer, true);
            }
            if (size == 1 && !shorter) return best with { Scenario = best.Scenario with { Steps = steps } };
        }
    }

    /// <summary>The report of a difference: what is needed to see it again and to judge it by the clause.</summary>
    public static string Describe(Difference d, ScenarioKind kind, bool strict = false)
    {
        var text = new StringBuilder();
        var shape = d.Scenario.Shape;
        text.AppendLine($"seed {d.Scenario.Seed}, {kind}: {d.Kind}");
        text.AppendLine($"  {(shape.Indexed ? "indexed" : "relative")} file, records of {shape.Minimum} to {shape.Maximum} bytes");
        foreach (var k in shape.Keys)
            text.AppendLine($"  key at {string.Join(" and ", k.Parts.Select(p => $"{p.Offset}+{p.Length}"))}{(k.Duplicates ? " with duplicates" : "")}"
                + $"{(k.Suppress is { } s ? $" suppress when '{s}'" : "")}{(k.Order is { } o ? o[0] == 127 ? ", reversed sequence" : ", a = A" : "")}");
        for (int i = 0; i < d.Scenario.Connectors.Length - 1; i++) text.AppendLine($"  C{i} of run unit {d.Scenario.RunUnits[i]}: {d.Scenario.Connectors[i]}");
        var reference = new ReferenceSide(d.Scenario, strict);
        foreach (var step in d.Scenario.Steps.Concat(Audit(d.Scenario, reference)).Where(reference.Judges).Take(d.At))
            text.AppendLine($"    {step.Show(shape)} -> {reference.Run(step)}");
        text.AppendLine($"  > {d.Step.Show(shape)} -> reference {d.Reference}, engine {d.Engine}");
        return text.ToString();
    }
}

/// <summary>The handles' own medium without its syncs.</summary>
internal sealed class UnsyncedMedium(IPageMedium inner) : IPageMedium
{
    public long Length => inner.Length;

    public void Read(uint page, Span<byte> destination) => inner.Read(page, destination);

    public void Write(uint page, ReadOnlySpan<byte> source) => inner.Write(page, source);

    public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => inner.WriteRun(first, pages);

    public void ReadAt(long offset, Span<byte> destination) => inner.ReadAt(offset, destination);

    public void WriteAt(long offset, ReadOnlySpan<byte> source) => inner.WriteAt(offset, source);

    public void Allocate(long length) => inner.Allocate(length);

    public ILogView? Map(long offset, int length, int? storedFrom) => inner.Map(offset, length, storedFrom);

    public void Sync() { }

    public void SetLength(long bytes) => inner.SetLength(bytes);
}
