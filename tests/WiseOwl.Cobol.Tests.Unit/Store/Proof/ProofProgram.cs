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
            Console.Error.WriteLine("usage: proof compare <kind|all> <first seed> <seeds> [steps] [synced] [strict]\n       proof faults <kind|all> <first seed> <seeds> [steps] [trace]");
            return 64;
        }
        return command switch
        {
            "compare" => Compare(rest),
            "faults" => Faults(rest),
            _ => 64,
        };
    }

    /// <summary>Run the scenarios of a range of seeds with faults of a kind and list what went wrong.</summary>
    private static int Faults(string[] args)
    {
        FaultKind[] kinds = args[0] == "all" ? Enum.GetValues<FaultKind>() : [Enum.Parse<FaultKind>(args[0], ignoreCase: true)];
        int first = Number(args[1]), seeds = Number(args[2]), steps = args.Length > 3 ? Number(args[3]) : 150, wrong = 0, met = 0, again = 0;
        Parallel.For(0, seeds * kinds.Length * 2, new ParallelOptions { MaxDegreeOfParallelism = 4 }, i =>
        {
            string? text = FaultProof.Run(first + i / (kinds.Length * 2), i % 2 == 0 ? ScenarioKind.Alone : ScenarioKind.Transactions, kinds[i / 2 % kinds.Length], steps, out var proof);
            Interlocked.Add(ref met, proof.Faults);
            Interlocked.Add(ref again, proof.FaultsInRecovery);
            if (args.Contains("trace")) lock (kinds) Console.WriteLine(proof.Told);
            if (text is not null && Interlocked.Increment(ref wrong) <= 40) lock (kinds) Console.WriteLine($"== {text}");
        });
        Console.WriteLine($"{seeds * kinds.Length * 2} scenarios of {steps} statements, {met} faults and {again} more in the recovery after one, {wrong} scenarios wrong");
        return wrong == 0 ? 0 : 1;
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
