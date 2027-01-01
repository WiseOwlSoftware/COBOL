// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The states of the pages nobody uses (<see cref="PageSpace"/>).</summary>
public sealed class PageSpaceTests
{
    private const uint Extent = 16;

    /// <summary>Any order of changes, also one that no store should ask for: a page has the state it was given last, and no other beside it.</summary>
    [Fact]
    public void A_page_has_the_state_it_got_last_and_no_other()
    {
        for (int seed = 0; seed < 300; seed++)
        {
            var random = new Random(seed);
            var space = new PageSpace();
            var states = new SortedDictionary<uint, string>();
            void Set(PageRun run, string? state)
            {
                // What is left of a spare extent is no extent any more.
                foreach (var spare in space.Spare.Where(s => s.First < run.End && run.First < s.End).ToArray())
                    for (uint page = spare.First; page < spare.End; page++) states[page] = "given up";
                for (uint page = run.First; page < run.End; page++)
                    if (state is null) states.Remove(page);
                    else states[page] = state;
            }
            PageSet free = new(), waiting = new();
            free.Add([new PageRun(20, 60), new PageRun(100, 50)]);
            waiting.Add([new PageRun(85, 10)]);
            space.Start(160, free, waiting);
            Set(new PageRun(20, 60), "free");
            Set(new PageRun(100, 50), "free");
            Set(new PageRun(85, 10), "wait");
            for (int step = 0; step < 60; step++)
            {
                var run = new PageRun((uint)random.Next(2, 140), (uint)random.Next(1, 20));
                switch (random.Next(7))
                {
                    case 0:
                        Set(run, null);
                        space.Use(run);
                        break;
                    case 1:
                        Set(run, "given up");
                        space.GiveUp(run);
                        break;
                    case 2:
                        run = run with { Pages = Extent };
                        Set(run, "spare extent");
                        space.MakeSpare(run, next: random.Next(2) == 0);
                        break;
                    case 3:
                        Set(run, "free");
                        space.MakeFree([run]);
                        break;
                    case 4:
                        foreach (uint page in states.Keys.Where(p => states[p] == "spare extent").ToArray()) states[page] = "free";
                        space.FreeSpares();
                        break;
                    case 5:
                        foreach (uint first in space.Take(1, 3)) Set(new PageRun(first, 3), null);
                        break;
                    default:
                        var given = space.Given([]);
                        space.Begin(space.CopyOfFree());
                        space.End(given);
                        foreach (uint page in states.Keys.ToArray()) states[page] = states[page] switch { "wait" => "free", "given up" => "wait", var other => other };
                        break;
                }
                var found = space.States().SelectMany(static each => Enumerable.Range((int)each.Run.First, (int)each.Run.Pages).Select(page => ((uint)page, each.State))).Order().ToArray();
                Assert.Equal(states.Select(static each => (each.Key, each.Value)), found);
            }
        }
    }

    /// <summary>The log tells of an extent behind the pages counted, and the file is counted in two steps, the first of which ends within the extent: no page of it is ever free, whether the extent is in use,
    /// or was given up or made spare meanwhile.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    public void An_extent_behind_the_pages_counted_is_not_free_when_they_are(int then)
    {
        var space = new PageSpace();
        space.Start(10, new PageSet(), new PageSet());
        var extent = new PageRun(20, Extent);
        space.Use(extent);
        if (then == 1) space.GiveUp(extent);
        if (then == 2) space.MakeSpare(extent);
        space.Grow(28, []);
        Assert.Equal(10, space.Free);
        space.Grow(50, []);
        Assert.Equal(10 + 14, space.Free);
        Assert.DoesNotContain(space.States(), each => each.State == "free" && each.Run.First < extent.End && extent.First < each.Run.End);
    }
}
