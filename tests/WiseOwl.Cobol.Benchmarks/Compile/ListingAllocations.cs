// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;

namespace WiseOwl.Cobol.Benchmarks.Compile;

/// <summary>
/// The listing's budget in allocated bytes (DESIGN-listing.md section 9), read without a clock: each case of <see cref="CompileBenchmarks"/> is warmed up and compiled
/// again, and the smallest number of bytes the whole process allocated for one compile is its figure. Other work on the host changes a time and not this number, so the budget
/// can be read on a loaded machine; the smallest of the compiles leaves out what a background thread (the tiered JIT, a pool that grows) allocated beside one of them.
/// </summary>
internal static class ListingAllocations
{
    private const int WarmUps = 10;
    private const int Compiles = 12;

    /// <summary>Print the rows of <c>--allocations</c>: every program, each listing mode's bytes and its share over no listing.</summary>
    internal static int Run()
    {
        Console.WriteLine("| Program | None | Text | TextAndJson | All | Text over None | TextAndJson over None | All over None |");
        Console.WriteLine("|---|---|---|---|---|---|---|---|");
        foreach (string program in new[] { "IX113A", "NC105A", "NC218A", "SM201A" })
        {
            var bytes = Enum.GetValues<CompileBenchmarks.ListingMode>().Select(mode => BytesOf(program, mode)).ToArray();
            Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"| {program} | {string.Join(" | ", bytes.Select(Megabytes))} | {
                string.Join(" | ", bytes.Skip(1).Select(b => $"{100.0 * (b - bytes[0]) / bytes[0]:+0.0;-0.0} %"))} |"));
        }
        return 0;
    }

    private static string Megabytes(long bytes) => string.Create(CultureInfo.InvariantCulture, $"{bytes / 1048576.0:0.00} MB");

    private static long BytesOf(string program, CompileBenchmarks.ListingMode mode)
    {
        var bench = new CompileBenchmarks { Program = program, Listing = mode };
        var console = Console.Out;
        Console.SetOut(TextWriter.Null);   // the witness line
        try { bench.Setup(); }
        finally { Console.SetOut(console); }
        try
        {
            for (int i = 0; i < WarmUps; i++) bench.FullCompile();
            long least = long.MaxValue;
            for (int i = 0; i < Compiles; i++)
            {
                long before = GC.GetTotalAllocatedBytes(precise: true);
                bench.FullCompile();
                least = Math.Min(least, GC.GetTotalAllocatedBytes(precise: true) - before);
            }
            return least;
        }
        finally { bench.Cleanup(); }
    }
}
