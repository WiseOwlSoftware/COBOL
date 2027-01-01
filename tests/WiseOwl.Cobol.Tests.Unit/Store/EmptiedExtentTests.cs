// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>While a transaction stands, the places of the records it took out of a relative file stay (<see cref="RecordSlots.Finish"/>). Nobody finds a record there, and a search passes them once and not each time.</summary>
public sealed class EmptiedExtentTests
{
    private const int Width = 1000;

    private static FileRegistry Opened(string path, FileOpenMode mode, bool commits)
    {
        var reg = new FileRegistry();
        Register(reg, "F", path, FileOrg.Relative, FileSharing.AllOther, recordWidth: Width);
        if (commits) reg.Transactions.RegisterCommitControl("F");
        reg.OpenStatic("F", mode);
        Assert.Equal("00", reg.Status("F"));
        if (commits) Assert.Null(reg.Transactions.Commit());   // the file is open at the COMMIT, so a ROLLBACK leaves it open (§2023:14.9.36.4 GR3)
        return reg;
    }

    private static PagedFile FileOf(FileRegistry reg) => ((KeyedConnector)reg.Connectors["F"]).TransactionStore!.File!;

    private static string Put(FileRegistry reg, int n) => Write(reg, "F", FileOrg.Relative, n, new string('x', Width - 4));

    private static long? Found(RecordSlots slots, long probe, SeekRelation relation)
    {
        Assert.Equal(StoreStatus.Ok, slots.Seek(probe, relation, out long? number));
        return number;
    }

    private static long? Edge(RecordSlots slots, bool last)
    {
        Assert.Equal(StoreStatus.Ok, slots.Edge(last, out long? number));
        return number;
    }

    /// <summary>Runs of records go and come, in two programs with a transaction each, and every search finds what a sorted set finds.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    [InlineData(4)]
    public void A_search_finds_the_records_there_are(int seed)
    {
        var random = new Random(seed);
        string path = Tmp("emptied");
        try
        {
            Opened(path, FileOpenMode.Output, commits: false).CloseAll();
            FileRegistry[] programs = [Opened(path, FileOpenMode.IO, commits: true), Opened(path, FileOpenMode.IO, commits: true)];
            // Each program has the numbers of its own half of every thousand.
            SortedSet<long>[] committed = [[], []], now = [[], []];
            for (int step = 0; step < 220; step++)
            {
                int p = random.Next(2);
                var reg = programs[p];
                if (random.Next(8) == 0)
                {
                    bool keeps = random.Next(2) == 0;
                    Assert.Null(keeps ? reg.Transactions.Commit() : reg.Transactions.Rollback());
                    if (keeps) committed[p] = [.. now[p]];
                    else now[p] = [.. committed[p]];
                }
                else
                {
                    int from = random.Next(4) * 1000 + p * 500 + random.Next(1, 300), count = random.Next(1, 200);
                    bool takes = random.Next(5) < 3;
                    for (int n = from; n < from + count; n++)
                        if (takes) Assert.Equal(now[p].Remove(n) ? "00" : "23", Delete(reg, "F", FileOrg.Relative, n));
                        else Assert.Equal(now[p].Add(n) ? "00" : "22", Put(reg, n));
                }
                var all = new SortedSet<long>(now[0].Concat(now[1]));
                foreach (var each in programs)
                {
                    Read(each, "F", FileOrg.Relative, 9999, out _);   // what the other one did is met at a statement
                    var slots = FileOf(each).Current.Slots!;
                    Assert.Equal(all.Count == 0 ? null : all.Min, Edge(slots, last: false));
                    Assert.Equal(all.Count == 0 ? null : all.Max, Edge(slots, last: true));
                    for (int i = 0; i < 12; i++)
                    {
                        long probe = random.Next(0, 4200);
                        Assert.Equal(all.Where(n => n >= probe).Cast<long?>().FirstOrDefault(), Found(slots, probe, SeekRelation.GreaterOrEqual));
                        Assert.Equal(all.Where(n => n < probe).Cast<long?>().LastOrDefault(), Found(slots, probe, SeekRelation.LessThan));
                    }
                }
            }
            foreach (var reg in programs) reg.CloseAll();
        }
        finally { TryDelete(path); }
    }

    /// <summary>A program takes the first record of the file out again and again, in one transaction, or the last: the search for the last ones costs what it costs for the first ones.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Taking_the_record_at_the_edge_costs_the_same_however_many_were_taken(bool last)
    {
        const int Records = 6500, Part = 650;
        string path = Tmp("emptied");
        try
        {
            var made = Opened(path, FileOpenMode.Output, commits: false);
            for (int n = 1; n <= Records; n++) Assert.Equal("00", Put(made, n));
            made.CloseAll();
            var reg = Opened(path, FileOpenMode.IO, commits: true);
            var file = FileOf(reg);
            long Take(int count)
            {
                long before = file.Counters.Searches;
                for (int i = 0; i < count; i++) Assert.Equal("00", Delete(reg, "F", FileOrg.Relative, (int)Edge(file.Current.Slots!, last)!.Value));
                return file.Counters.Searches - before;
            }
            long first = Take(Part);
            Take(Records - 2 * Part);
            Assert.InRange(Take(Part), 0, 2 * first);
            Assert.Null(Edge(file.Current.Slots!, last));
            Assert.Null(reg.Transactions.Rollback());
            Assert.Equal(last ? Records : 1, Edge(file.Current.Slots!, last));
            reg.CloseAll();
        }
        finally { TryDelete(path); }
    }

    /// <summary>The log of a file that grows and grows has segments for what the next checkpoints leave behind them, and not one as large as all before it each time.</summary>
    [Fact]
    public void The_log_has_no_more_room_than_it_needs()
    {
        string path = Tmp("segments");
        try
        {
            var made = Opened(path, FileOpenMode.Output, commits: false);
            for (int n = 1; n <= 9999; n++) Assert.Equal("00", Put(made, n));
            made.CloseAll();
            var reg = Opened(path, FileOpenMode.IO, commits: false);
            var file = FileOf(reg);
            for (int round = 0; round < 12; round++)
                for (int n = 1; n <= 9999; n++) Assert.Equal("00", Rewrite(reg, "F", FileOrg.Relative, n, new string('y', Width - 4)));
            long log = (long)file.Account().Values.Count(static whose => whose == "log") * PageHeader.PageSize;
            reg.CloseAll();
            Assert.True(log <= 6 * file.LogCap, $"{log >> 20} MiB of log, and a checkpoint is due after {file.LogCap >> 20}");
        }
        finally { TryDelete(path); }
    }
}
