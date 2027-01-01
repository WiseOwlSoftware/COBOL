// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO;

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
            Console.Error.WriteLine("usage: proof compare <kind|all> <first seed> <seeds> [steps] [synced]\n       proof faults <kind|all> <first seed> <seeds> [steps] [trace]\n"
                + "       proof several <first seed> <seeds> [programs] [trace]\n       proof kill <kind|all> <first seed> <seeds> [rounds] [writers] [trace]\n       proof cost [records]...");
            return 64;
        }
        return command switch
        {
            "compare" => Compare(rest),
            "faults" => Faults(rest),
            "several" => Several(rest),
            "kill" => Kill(rest),
            "cost" => Costs(rest),
            KillProof.ChildCommand => KillProof.Child(rest),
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

    /// <summary>Run the proof over several files for a range of seeds and list what went wrong.</summary>
    private static int Several(string[] args)
    {
        int first = Number(args[0]), seeds = Number(args[1]), programs = args.Length > 2 ? Number(args[2]) : 30, wrong = 0, kills = 0, refusals = 0, opens = 0;
        Parallel.For(0, seeds, new ParallelOptions { MaxDegreeOfParallelism = 4 }, i =>
        {
            string? text = SeveralFilesProof.Run(first + i, programs, out var proof);
            Interlocked.Add(ref kills, proof.Kills);
            Interlocked.Add(ref refusals, proof.Refusals);
            Interlocked.Add(ref opens, proof.RefusedOpens);
            if (args.Contains("trace")) lock (args) Console.WriteLine(proof.Told);
            if (text is not null && Interlocked.Increment(ref wrong) <= 40) lock (args) Console.WriteLine($"== {text}");
        });
        Console.WriteLine($"{seeds} scenarios of {programs} programs, {kills} killed and {refusals} refused something, {opens} of them an OPEN, {wrong} scenarios wrong");
        return wrong == 0 ? 0 : 1;
    }

    /// <summary>Kill the processes of the scenarios of a range of seeds and list what went wrong.</summary>
    private static int Kill(string[] args)
    {
        ScenarioKind[] kinds = args[0] == "all" ? Enum.GetValues<ScenarioKind>() : [Enum.Parse<ScenarioKind>(args[0], ignoreCase: true)];
        int first = Number(args[1]), seeds = Number(args[2]), rounds = args.Length > 3 ? Number(args[3]) : 10, writers = args.Length > 4 ? Number(args[4]) : 1;
        if (writers > 1) kinds = [.. kinds.Where(k => k is ScenarioKind.Alone or ScenarioKind.Transactions)];
        int wrong = 0, kills = 0, again = 0, inFlight = 0;
        long statements = 0;
        Parallel.For(0, seeds * kinds.Length, new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, 4 / writers) }, i =>
        {
            string? text = KillProof.Run(first + i / kinds.Length, kinds[i % kinds.Length], writers, rounds, out var proof);
            Interlocked.Add(ref kills, proof.Kills);
            Interlocked.Add(ref again, proof.KillsInRecovery);
            Interlocked.Add(ref inFlight, proof.InFlight);
            Interlocked.Add(ref statements, proof.Acknowledged);
            if (args.Contains("trace")) lock (kinds) Console.WriteLine(proof.Told);
            if (text is not null && Interlocked.Increment(ref wrong) <= 40) lock (kinds) Console.WriteLine($"== {text}");
        });
        Console.WriteLine($"{seeds * kinds.Length} scenarios of {rounds} rounds and {writers} writer(s), {kills} kills and {again} more in the recovery after one, "
            + $"{statements} statements acknowledged by the killed, {inFlight} there without an acknowledgement, {wrong} scenarios wrong");
        return wrong == 0 ? 0 : 1;
    }

    /// <summary>What the phases of a file's life ask of the medium, for files of the given numbers of records.</summary>
    private static int Costs(string[] args)
    {
        foreach (string records in args)
            foreach (var (mapped, sharing, commits) in ((bool, FileSharing, bool)[])[(true, FileSharing.NoOther, false), (true, FileSharing.AllOther, false), (false, FileSharing.AllOther, false), (true, FileSharing.AllOther, true)])
            {
                var (phases, pages) = CostProof.Measure(Number(records), mapped, sharing, commits: commits);
                Console.WriteLine($"{records} records, {(mapped ? "mapped" : "written")} log, sharing with {sharing}{(commits ? ", COMMIT after 100 changes" : "")}: {pages} pages\n"
                    + $"  {"",-18}{"page reads",11}{"page writes",12}{"metas",7}{"log reads",10}{"log writes",11}{"stores",9}{"growths",8}{"syncs",7}{"decodes",9}{"searches",10}");
                foreach (var (name, c) in phases)
                    Console.WriteLine($"  {name,-18}{c.PageReads,11}{c.PageWrites,12}{c.Metas,7}{c.LogReads,10}{c.LogWrites,11}{c.Stores,9}{c.Growths,8}{c.Syncs,7}{c.Decodes,9}{c.Searches,10}");
            }
        return 0;
    }

    private static int Number(string text) => int.Parse(text, CultureInfo.InvariantCulture);

    /// <summary>Compare the scenarios of a range of seeds and list the differences by kind, the shortest of each shown whole.</summary>
    private static int Compare(string[] args)
    {
        ScenarioKind[] kinds = args[0] == "all" ? Enum.GetValues<ScenarioKind>() : [Enum.Parse<ScenarioKind>(args[0], ignoreCase: true)];
        int first = Number(args[1]), seeds = Number(args[2]), steps = args.Length > 3 ? Number(args[3]) : 120;
        bool synced = args.Contains("synced");
        var found = new SortedDictionary<string, (int Count, string Text)>(StringComparer.Ordinal);
        int differences = 0;
        Parallel.For(0, seeds * kinds.Length, new ParallelOptions { MaxDegreeOfParallelism = 4 }, i =>
        {
            var kind = kinds[i % kinds.Length];
            string key, text;
            try
            {
                if (KeyedComparison.Compare(first + i / kinds.Length, kind, steps, synced) is not { } d) return;
                (key, text) = ($"{kind} {d.Kind}", KeyedComparison.Describe(d, kind));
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
