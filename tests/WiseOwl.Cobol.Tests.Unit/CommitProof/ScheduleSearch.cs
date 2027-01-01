// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>Every run of a scene that a budget allows: the plain one, and from each run those that take another option at one of its later decisions.</summary>
internal sealed class ScheduleSearch(Func<Schedule, RunResult> run, Budget budget, int most)
{
    /// <summary>A schedule, its cost, and what its run must have done before the last deviation: what the run did that it comes from.</summary>
    private readonly record struct Pending(Schedule Schedule, Budget Cost, int Before);

    private readonly List<Pending> _pending = [new(Schedule.Plain, default, 0)];
    private readonly Random _dice = new(1);

    /// <summary>The runs made.</summary>
    internal int Runs { get; private set; }

    /// <summary>The steps of the plain run.</summary>
    internal int StepsOfThePlainRun { get; private set; }

    /// <summary>Whether the search came to an end before it had made <c>most</c> runs, so that nothing was left out.</summary>
    internal bool IsWhole => _pending.Count == 0;

    /// <summary>The runs in which something was wrong, by what it was.</summary>
    internal SortedDictionary<string, (int Count, string Example)> Wrong { get; } = new(StringComparer.Ordinal);

    /// <summary>How many runs are chosen before the next are looked for. It is the same for any number of threads, so the same runs are made every time.</summary>
    private const int AtOnce = 24;

    /// <summary>Make the runs on <paramref name="threads"/> threads, in no order: with more than <c>most</c> of them, those that are made are spread over all.</summary>
    internal ScheduleSearch Run(int threads)
    {
        while (_pending.Count > 0 && Runs < most)
        {
            Pending[] chosen = [.. Enumerable.Range(0, Math.Min(AtOnce, Math.Min(_pending.Count, most - Runs))).Select(_ => Choose())];
            var results = new (RunResult? Result, string Failure)[chosen.Length];
            Parallel.For(0, chosen.Length, new() { MaxDegreeOfParallelism = threads }, i =>
            {
                try { results[i].Result = run(chosen[i].Schedule); }
                catch (Exception e) { results[i].Failure = e.ToString(); }
            });
            for (int i = 0; i < chosen.Length; i++)
                if (results[i] is { Result: { } result }) Take(chosen[i], result);
                else Note(results[i].Failure, chosen[i].Schedule, "", []);
            Runs += chosen.Length;
        }
        return this;
    }

    private Pending Choose()
    {
        int at = _dice.Next(_pending.Count);
        var next = _pending[at];
        _pending[at] = _pending[^1];
        _pending.RemoveAt(_pending.Count - 1);
        return next;
    }

    private void Take(Pending of, RunResult result)
    {
        var made = result.Decisions.Made;
        if (of.Schedule.Deviations.Length == 0) StepsOfThePlainRun = result.Trace.Count;
        int from = of.Schedule.Deviations.Length == 0 ? 0 : of.Schedule.Deviations[^1].At + 1;
        if (from > 0 && (made.Count < from || made[from - 1].Before != of.Before)) Note("the run did not repeat itself", of.Schedule, "", result.Trace);
        foreach (string wrong in result.Wrong) Note(wrong, of.Schedule, result.Decisions.Names, result.Trace);
        if (result.Wrong.Count > 0) return;   // what goes on from a wrong one is wrong for the same reason
        for (int at = from; at < made.Count; at++)
            for (int option = 1; option < made[at].Costs.Length; option++)
                if (of.Cost.Plus(made[at].Costs[option]) is var cost && budget.Covers(cost)) _pending.Add(new(of.Schedule.With(at, option), cost, made[at].Before));
    }

    private void Note(string wrong, Schedule schedule, string names, IReadOnlyList<string> trace)
    {
        string kind = new([.. wrong.TakeWhile(static c => c is not ':' and not '\n')]);
        int count = Wrong.TryGetValue(kind, out var known) ? known.Count : 0;
        Wrong[kind] = (count + 1, count > 0 && known.Example.Length < 200 + wrong.Length ? known.Example : $"{wrong}\n  schedule {schedule}\n  named {names}\n  {string.Join("\n  ", trace)}");
    }

    /// <inheritdoc/>
    public override string ToString()
    {
        var text = new StringBuilder($"{Runs} runs{(IsWhole ? "" : $", {_pending.Count} known ones not made")}, {StepsOfThePlainRun} steps in the plain one, {Wrong.Values.Sum(static w => w.Count)} wrong");
        foreach (var (kind, (count, example)) in Wrong) text.Append($"\n{count} x {kind}\n  {example}");
        return text.ToString();
    }
}
