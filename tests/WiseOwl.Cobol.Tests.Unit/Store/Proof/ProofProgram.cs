// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// The entry point of this assembly when it is run as a program, <c>dotnet WiseOwl.Cobol.Tests.Unit.dll proof …</c>: the long runs of the keyed store's proof,
/// and the processes its kill tests start and kill. README.md beside this file says how each is used.
/// </summary>
public static class ProofProgram
{
    public static int Main(string[] args)
    {
        ArgumentNullException.ThrowIfNull(args);
        if (args is not ["proof", var command, .. var rest])
        {
            Console.Error.WriteLine("usage: proof compare <kind|all> <first seed> <seeds> [steps] [synced] [strict]");
            return 64;
        }
        return command switch
        {
            "compare" => Compare(rest),
            _ => 64,
        };
    }

    private static int Number(string text) => int.Parse(text, CultureInfo.InvariantCulture);

    /// <summary>Compare the scenarios of a range of seeds and list the differences by kind, the shortest of each shown whole.</summary>
    private static int Compare(string[] args)
    {
        ScenarioKind[] kinds = args[0] == "all" ? Enum.GetValues<ScenarioKind>() : [Enum.Parse<ScenarioKind>(args[0], ignoreCase: true)];
        int first = Number(args[1]), seeds = Number(args[2]), steps = args.Length > 3 ? Number(args[3]) : 120;
        bool synced = args.Contains("synced"), strict = args.Contains("strict");
        var found = new SortedDictionary<string, (int Count, string Text)>(StringComparer.Ordinal);
        int differences = 0;
        Parallel.For(0, seeds * kinds.Length, new ParallelOptions { MaxDegreeOfParallelism = 4 }, i =>
        {
            var kind = kinds[i % kinds.Length];
            string key, text;
            try
            {
                if (KeyedComparison.Compare(first + i / kinds.Length, kind, steps, synced, strict) is not { } d) return;
                (key, text) = ($"{kind} {d.Kind}", KeyedComparison.Describe(d, kind, strict));
            }
            catch (Exception e) when (e is not OutOfMemoryException) { (key, text) = ($"{kind} {e.GetType().Name}", $"seed {first + i / kinds.Length}: {e}"); }
            lock (found)
            {
                differences++;
                found[key] = found.TryGetValue(key, out var had) ? (had.Count + 1, had.Text.Length <= text.Length ? had.Text : text) : (1, text);
            }
        });
        foreach (var (key, (count, text)) in found) Console.WriteLine($"== {count} x {key}\n{text}");
        Console.WriteLine($"{seeds * kinds.Length} scenarios of {steps} statements, {differences} with a difference, {found.Count} kinds");
        return differences == 0 ? 0 : 1;
    }
}
