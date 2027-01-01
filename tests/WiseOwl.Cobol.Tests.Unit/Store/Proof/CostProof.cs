// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>What the statements of a phase asked of the medium. The locks of a shared file are no part of it: they do not go through the medium.</summary>
/// <param name="PageReads">Pages read.</param>
/// <param name="PageWrites">Pages written, whatever number of calls took them.</param>
/// <param name="Metas">Pages written that head the file: one for each checkpoint.</param>
/// <param name="LogReads">Reads of a stretch of the statement log.</param>
/// <param name="LogWrites">Writes of a stretch of the log with a call of the host.</param>
/// <param name="Stores">Stores through a view of the log, which are no calls.</param>
/// <param name="Growths">Times the file was made longer or shorter, and views made.</param>
/// <param name="Syncs">Syncs.</param>
/// <param name="Decodes">Nodes of the trees decoded from their pages, by the store's own count, of a phase that leaves the file open.</param>
/// <param name="Searches">Nodes searched for a key, by the same.</param>
internal readonly record struct Cost(long PageReads, long PageWrites, long Metas, long LogReads, long LogWrites, long Stores, long Growths, long Syncs,
    long Decodes = 0, long Searches = 0)
{
    /// <summary>The calls that a statement makes between the checkpoints: the file grows and gets new views as the log does, not with each statement.</summary>
    public long OfStatements => PageReads + LogReads + LogWrites;

    public static Cost operator -(Cost a, Cost b) => new(a.PageReads - b.PageReads, a.PageWrites - b.PageWrites, a.Metas - b.Metas, a.LogReads - b.LogReads,
        a.LogWrites - b.LogWrites, a.Stores - b.Stores, a.Growths - b.Growths, a.Syncs - b.Syncs);
}

/// <summary>The handle of a file with every call counted. A sync is counted and not made: what it costs is known.</summary>
/// <param name="inner">The handle.</param>
/// <param name="mapped">Whether the log can have views; without them it is written.</param>
internal sealed class CountingMedium(IPageMedium inner, bool mapped) : IPageMedium
{
    private long _pageReads, _pageWrites, _metas, _logReads, _logWrites, _stores, _growths, _syncs;

    public Cost Cost => new(_pageReads, _pageWrites, _metas, _logReads, _logWrites, _stores, _growths, _syncs);

    public long Length => inner.Length;

    public void Read(uint page, Span<byte> destination)
    {
        _pageReads++;
        inner.Read(page, destination);
    }

    public void Write(uint page, ReadOnlySpan<byte> source)
    {
        CountPage(source);
        inner.Write(page, source);
    }

    public void WriteRun(uint first, IReadOnlyList<byte[]> pages)
    {
        foreach (byte[] page in pages) CountPage(page);
        inner.WriteRun(first, pages);
    }

    private void CountPage(ReadOnlySpan<byte> page)
    {
        _pageWrites++;
        if (page[0] == (byte)PageKind.Meta) _metas++;
    }

    public void ReadAt(long offset, Span<byte> destination)
    {
        _logReads++;
        inner.ReadAt(offset, destination);
    }

    public void WriteAt(long offset, ReadOnlySpan<byte> source)
    {
        _logWrites++;
        inner.WriteAt(offset, source);
    }

    public void Allocate(long length)
    {
        _growths++;
        inner.Allocate(length);
    }

    public ILogView? Map(long offset, int length, int? storedFrom)
    {
        if (!mapped || inner.Map(offset, length, storedFrom) is not { } view) return null;
        _growths++;
        return new View(this, view);
    }

    public void Sync() => _syncs++;

    public void SetLength(long bytes)
    {
        _growths++;
        inner.SetLength(bytes);
    }

    private sealed class View(CountingMedium medium, ILogView view) : ILogView
    {
        public void Write(int at, ReadOnlySpan<byte> source)
        {
            medium._stores++;
            view.Write(at, source);
        }

        public void Read(int at, Span<byte> destination) => view.Read(at, destination);

        public void Flush() => view.Flush();

        public void Dispose() => view.Dispose();
    }
}

/// <summary>
/// The life of one indexed file of <c>N</c> records, phase by phase, each with what it cost: written in key order, opened, read in key order
/// from the medium and from memory, read at random, rewritten at random, and written in random order into a file of the same number.
/// </summary>
internal static class CostProof
{
    public const int KeyBytes = 10;

    /// <summary>The costs of the phases by their names, of a file of <paramref name="records"/> records.</summary>
    /// <param name="records">N.</param>
    /// <param name="mapped">Whether the log can have views.</param>
    /// <param name="sharing">With whom the file is shared; nobody else is there.</param>
    /// <param name="bytes">The length of a record.</param>
    /// <param name="alternate">Whether the file has an alternate key, which a REWRITE leaves as it was.</param>
    /// <param name="commits">Whether the connector is under commit control, with a COMMIT after every hundredth change.</param>
    public static (Dictionary<string, Cost> Phases, long FilePages) Measure(int records, bool mapped, FileSharing sharing, int bytes = 100, bool commits = false,
        bool alternate = false)
    {
        var shape = new ReferenceShape(bytes, bytes, alternate ? [new([(0, KeyBytes)]), new([(1, KeyBytes - 1)])] : [new([(0, KeyBytes)])]);
        var declared = new Declaration(FileAccessMode.Dynamic, sharing, FileLockMode.Automatic, Multiple: commits, Optional: false, RelativeKeyDigits: 0, commits);
        string host = FileHarness.Tmp("proof-cost");
        var media = new List<CountingMedium>();
        var phases = new Dictionary<string, Cost>(StringComparer.Ordinal);
        try
        {
            using var engine = new EngineSide(new Scenario(0, shape, [declared], [0], []), host, (_, inner) =>
            {
                media.Add(new CountingMedium(inner, mapped));
                return media[^1];
            }, cachePages: StoreMemory.OfProcess.Limit);   // as much as a program has, and its own: the stores of other tests would take pages from it
            var order = Enumerable.Range(0, records).ToArray();
            var mixed = (int[])order.Clone();
            new Random(1).Shuffle(mixed);

            Phase("create", () => Do(new Step(Verb.Open, 0, FileOpenMode.Output)));
            Phase("write in order", () => Changes(Verb.Write, order, i => 2 * i));
            End();
            Phase("close", () => Do(new Step(Verb.Close, 0)));
            long pages = new FileInfo(host).Length / PageHeader.PageSize;
            Phase("open input", () => Do(new Step(Verb.Open, 0, FileOpenMode.Input)));
            Phase("close input", () => Do(new Step(Verb.Close, 0)));
            Phase("open i-o", () => Do(new Step(Verb.Open, 0, FileOpenMode.IO)));
            Phase("read next", Walk);
            Do(new Step(Verb.StartFirst, 0));
            Phase("read next again", Walk);
            Phase("read at random", () => { foreach (int i in mixed) Do(new Step(Verb.ReadKey, 0, Area: Image(2 * i))); });
            Phase("rewrite at random", () => Changes(Verb.Rewrite, mixed, i => 2 * i));
            Phase("write at random", () => Changes(Verb.Write, mixed, i => 2 * i + 1));
            End();
            Phase("close again", () => Do(new Step(Verb.Close, 0)));
            return (phases, pages);

            string Image(int key, Verb verb = Verb.Write) =>
                key.ToString(CultureInfo.InvariantCulture).PadLeft(KeyBytes, '0').PadRight(bytes, verb is Verb.Rewrite ? 'r' : 'w');

            void Do(Step step)
            {
                var answer = engine.Run(step);
                string expected = step.Verb is Verb.Commit ? "" : "00";
                if (answer.Status != expected) throw new InvalidOperationException($"{step.Show(shape)} answered {answer}");
            }

            void Changes(Verb verb, int[] numbers, Func<int, int> key)
            {
                for (int n = 0; n < numbers.Length; n++)
                {
                    Do(new Step(verb, 0, Area: Image(key(numbers[n]), verb)));
                    if (commits && n % 100 == 99) Do(new Step(Verb.Commit, 0));
                }
            }

            void Walk()
            {
                for (int i = 0; i < records; i++) Do(new Step(Verb.ReadNext, 0));
            }

            void End()
            {
                if (commits) Do(new Step(Verb.Commit, 0));
            }

            void Phase(string name, Action statements)
            {
                var before = Sum();
                var (store, counted) = (Store(), Store()?.Counters ?? default);
                statements();
                phases[name] = Sum() - before;
                if (store is not null && ReferenceEquals(store, Store()))
                    phases[name] = phases[name] with { Decodes = store.Counters.Decodes - counted.Decodes, Searches = store.Counters.Searches - counted.Searches };
            }

            PagedFile? Store() => engine.Unit(0).PagedStoreOf(EngineSide.NameOf(0));

            Cost Sum() => media.Aggregate(default(Cost), (sum, medium) => sum - (default(Cost) - medium.Cost));
        }
        finally { FileHarness.TryDelete(host); }
    }
}
