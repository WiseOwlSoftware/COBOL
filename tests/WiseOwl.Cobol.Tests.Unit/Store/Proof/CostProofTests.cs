// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>What the statements on an indexed file ask of the medium, counted (<see cref="CostProof"/>): the calls of the host, the pages and the syncs that the
/// store's design gives them. No time is asserted.</summary>
public sealed class CostProofTests
{
    private const int Records = 10_000;

    private static readonly Lazy<Dictionary<string, Cost>> Alone = new(() => CostProof.Measure(Records, mapped: true, FileSharing.NoOther).Phases);

    /// <summary>What a record takes in a page beside its image and its key, and how much of a page a run in key order fills at least.</summary>
    private const int EntryBytes = 16, FilledBytes = 3_500;

    /// <summary>WRITEs in key order, with nobody else at the file, are stores into the log: a call of the host only where the log goes on in a new segment. The
    /// checkpoints write each leaf once, and the pages above them, and wait once each.</summary>
    [Fact]
    public void Writes_in_key_order_ask_the_host_nothing_and_write_each_leaf_once()
    {
        var phases = Alone.Value;
        Cost writes = phases["write in order"], close = phases["close"];
        Assert.InRange(writes.OfStatements, 0, 40);
        long leaves = phases["read next"].PageReads, checkpoints = writes.Metas + close.Metas;
        Assert.InRange(leaves, 1, (long)Records * (100 + CostProof.KeyBytes + EntryBytes) / FilledBytes + 1);
        Assert.InRange(writes.PageWrites + close.PageWrites, leaves, leaves + leaves / 50 + 8 * checkpoints);
        Assert.Equal(checkpoints, writes.Syncs + close.Syncs);
        Assert.Equal(1, close.Syncs);
    }

    /// <summary>An OPEN waits for nothing and reads a few pages, whatever the size of the file, and an OPEN INPUT and its CLOSE write nothing.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(3)]
    public void An_open_reads_a_few_pages_and_waits_for_nothing(int times)
    {
        var phases = times == 1 ? Alone.Value : CostProof.Measure(times * Records, mapped: true, FileSharing.NoOther).Phases;
        foreach (string phase in (string[])["open input", "close input", "open i-o"])
        {
            Assert.InRange(phases[phase].OfStatements, 0, 10);
            Assert.Equal((0L, 0L), (phases[phase].Syncs, phases[phase].PageWrites));
        }
        Assert.Equal(default, phases["close input"]);
    }

    /// <summary>A walk reads each leaf once, and a file that is in memory is read without the host.</summary>
    [Fact]
    public void Reads_of_a_file_in_memory_ask_the_host_nothing()
    {
        var phases = Alone.Value;
        Assert.InRange(phases["read next"].PageReads, 1, (long)Records * (100 + CostProof.KeyBytes + EntryBytes) / FilledBytes + 1);
        foreach (string phase in (string[])["read next again", "read at random"]) Assert.Equal(new Cost { Searches = phases[phase].Searches }, phases[phase]);
    }

    /// <summary>A READ by key searches one node on each level of the tree, and a change no more than that.</summary>
    [Fact]
    public void A_statement_by_key_searches_one_node_on_each_level()
    {
        var phases = Alone.Value;
        long levels = phases["read at random"].Searches / Records;
        Assert.InRange(levels, 2, 3);   // 326 leaves, and an inner page holds at least a hundred keys
        Assert.Equal(levels * Records, phases["read at random"].Searches);
        Assert.InRange(phases["rewrite at random"].Searches, 0, levels * Records);
        Assert.InRange(phases["write in order"].Searches, 0, levels * Records);
    }

    /// <summary>A REWRITE that leaves an alternate key's value as it was has nothing to ask that key's tree (§2023:14.9.35.4 GR24 a): "When the value of a specific alternate record key is not changed, the order
    /// of retrieval when that key is the key of reference remains unchanged"): it searches as much as in a file without the key.</summary>
    [Fact]
    public void A_rewrite_does_not_search_an_alternate_key_it_leaves_as_it_was()
    {
        long levels = Alone.Value["read at random"].Searches / Records;
        var phases = CostProof.Measure(Records, mapped: true, FileSharing.NoOther, alternate: true).Phases;
        Assert.InRange(phases["rewrite at random"].Searches, 0, levels * Records);
    }

    /// <summary>A walk goes from record to record in the leaf it is in, and searches where it comes to the next leaf.</summary>
    [Fact]
    public void A_walk_searches_once_for_each_leaf()
    {
        var phases = Alone.Value;
        Assert.InRange(phases["read next again"].Searches, 0, 4 * phases["read next"].PageReads);
    }

    /// <summary>A COMMIT is one sync and no page.</summary>
    [Fact]
    public void A_commit_is_one_sync_and_no_page()
    {
        var phase = CostProof.Measure(Records, mapped: true, FileSharing.AllOther, commits: true).Phases["write in order"];
        Assert.Equal((Records / 100, 0L), (phase.Syncs, phase.PageWrites));
    }

    /// <summary>Changes in no order make a checkpoint write each changed leaf once, and a leaf that is in memory is not read for it.</summary>
    [Fact]
    public void Rewrites_at_random_of_a_file_in_memory_read_no_page()
    {
        var (phases, _) = CostProof.Measure(Records, mapped: true, FileSharing.NoOther, bytes: 1_000);
        var phase = phases["rewrite at random"];
        Assert.True(phase.Metas > 1, "no checkpoint was made while the records were rewritten");
        Assert.InRange(phase.PageWrites, 1, phase.Metas * (phases["read next"].PageReads + 8));
        Assert.Equal(0, phase.PageReads);
    }

    /// <summary>A statement on a file that others may write to looks for their statements. Where the log of such a file is mapped (not on Windows: <c>HandlePageMedium.Map</c>) it does so in memory, and beside its
    /// locks asks the host nothing.</summary>
    [Fact]
    public void A_statement_on_a_shared_file_looks_at_the_mapped_log_without_the_host() => LooksAtTheLog(mapped: true, inMemory: !OperatingSystem.IsWindows());

    /// <summary>Where the log is written, it looks with two calls, and a change writes its record with one more: the header of the segment, which says that the log is still there, and the place of the next
    /// record. The place alone does not do: after two checkpoints the segment can be used again, and what lies there then can look like what lay there before.</summary>
    [Fact]
    public void A_statement_on_a_shared_file_looks_at_the_written_log_twice() => LooksAtTheLog(mapped: false, inMemory: false);

    private static void LooksAtTheLog(bool mapped, bool inMemory)
    {
        int looks = inMemory ? 0 : 2 * Records, writes = inMemory ? 0 : Records;
        var phases = CostProof.Measure(Records, mapped, FileSharing.AllOther).Phases;
        foreach (string phase in (string[])["read next again", "read at random"]) Assert.InRange(phases[phase].OfStatements, looks, looks + 40);
        foreach (string phase in (string[])["write in order", "rewrite at random"]) Assert.InRange(phases[phase].OfStatements, looks + writes, looks + writes + 80);
    }

    /// <summary>Twice the records ask twice as much of the medium, a tenth more or less: no statement costs more in a larger file, and a file written in key order
    /// is written once.</summary>
    [Fact]
    public void Twice_the_records_cost_twice_as_much()
    {
        var once = CostProof.Measure(Records, mapped: false, FileSharing.AllOther).Phases;
        var twice = CostProof.Measure(2 * Records, mapped: false, FileSharing.AllOther).Phases;
        Assert.All(once.Keys, phase => Assert.InRange(twice[phase].OfStatements, 1.8 * once[phase].OfStatements - 10, 2.2 * once[phase].OfStatements + 10));
        long Written(Dictionary<string, Cost> phases) => phases["write in order"].PageWrites + phases["close"].PageWrites;
        Assert.InRange(Written(twice), 1.8 * Written(once), 2.2 * Written(once));
    }
}
