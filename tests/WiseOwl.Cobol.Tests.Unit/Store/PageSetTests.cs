// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The set of free pages (<see cref="PageSet"/>) against a plain set of numbers: a page is in it once, and what is taken out is not in it any more.</summary>
public sealed class PageSetTests
{
    [Fact]
    public void It_holds_what_a_set_of_page_numbers_holds()
    {
        for (int seed = 0; seed < 200; seed++)
        {
            var random = new Random(seed);
            var set = new PageSet();
            var pages = new SortedSet<uint>();
            for (int step = 0; step < 80; step++)
            {
                switch (random.Next(4))
                {
                    case 0:
                        var added = new List<PageRun>();
                        for (int i = 0; i < 4; i++)
                        {
                            var run = new PageRun((uint)random.Next(300), (uint)random.Next(1, 30));
                            if (Pages(run).Any(pages.Contains)) continue;
                            added.Add(run);
                            pages.UnionWith(Pages(run));
                        }
                        set.Add(added);
                        break;
                    case 1:
                        if (pages.Count == 0) break;
                        Assert.Equal(pages.Min, set.TakeLowest());
                        pages.Remove(pages.Min);
                        break;
                    case 2:
                        var gone = new PageRun((uint)random.Next(300), (uint)random.Next(1, 40));
                        set.Remove([gone]);
                        pages.ExceptWith(Pages(gone));
                        break;
                    default:
                        int count = random.Next(-1, 5);
                        uint size = (uint)random.Next(1, 9);
                        var first = new List<uint> { 9_999 };
                        set.TakePieces(count, size, first);
                        Assert.Equal(9_999u, first[0]);   // appended, nothing replaced
                        var pieces = first.Skip(1).Select(f => new PageRun(f, size)).ToList();
                        Assert.True(pieces.Count <= Math.Max(count, 0));
                        foreach (var piece in pieces)
                            foreach (uint page in Pages(piece)) Assert.True(pages.Remove(page), $"seed {seed}, step {step}: page {page} was taken and is not free");
                        // Fewer than asked for: no piece of that size is left.
                        if (pieces.Count < count) Assert.DoesNotContain(set.Ascending, run => run.Pages >= size);
                        break;
                }
                Assert.Equal(pages, set.Ascending.SelectMany(Pages));
                Assert.Equal(pages.Count, set.Count);
            }
        }
    }

    private static IEnumerable<uint> Pages(PageRun run)
    {
        for (uint p = 0; p < run.Pages; p++) yield return run.First + p;
    }
}
