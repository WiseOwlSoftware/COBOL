// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>Every run of a scene that a budget allows: the plain one, and from each run those that take another option at one of its later decisions.</summary>
internal sealed class ScheduleSearch(CommitScene scene, Budget budget, int most)
{
    /// <summary>A schedule, its cost, and what its run must have done before the last deviation: what the run did that it comes from.</summary>
    private readonly record struct Pending(Schedule Schedule, Budget Cost, int Before);

    private readonly List<Pending> _pending = [new(Schedule.Plain, default, 0)];
    private readonly Random _dice = new(1);
    private int _running;

    /// <summary>The runs made.</summary>
    internal int Runs { get; private set; }

    /// <summary>The steps of the plain run.</summary>
    internal int StepsOfThePlainRun { get; private set; }

    /// <summary>Whether the search came to an end before it had made <c>most</c> runs, so that nothing was left out.</summary>
    internal bool IsWhole => _pending.Count == 0;

    /// <summary>The runs in which something was wrong, by what it was.</summary>
    internal SortedDictionary<string, (int Count, string Example)> Wrong { get; } = new(StringComparer.Ordinal);

    /// <summary>Make the runs on <paramref name="threads"/> threads, in no order: with more than <c>most</c> of them, those that are made are spread over all.</summary>
    internal ScheduleSearch Run(int threads)
    {
        Thread[] workers = [.. Enumerable.Range(0, threads).Select(_ => new Thread(Work) { IsBackground = true })];
        foreach (var worker in workers) worker.Start();
        foreach (var worker in workers) worker.Join();
        return this;
    }

    private void Work()
    {
        while (true)
        {
            Pending next;
            lock (_pending)
            {
                while (_pending.Count == 0 && _running > 0) Monitor.Wait(_pending);
                if (_pending.Count == 0 || Runs >= most)
                {
                    Monitor.PulseAll(_pending);
                    return;
                }
                int at = _dice.Next(_pending.Count);
                next = _pending[at];
                _pending[at] = _pending[^1];
                _pending.RemoveAt(_pending.Count - 1);
                _running++;
                Runs++;
            }
            RunResult? result = null;
            string? failure = null;
            try { result = CommitRun.Of(scene, next.Schedule); }
            catch (Exception e) { failure = e.ToString(); }
            lock (_pending)
            {
                _running--;
                if (result is null) Note(failure!, next.Schedule, []);
                else Take(next, result);
                Monitor.PulseAll(_pending);
            }
        }
    }

    private void Take(Pending of, RunResult result)
    {
        var made = result.Decisions.Made;
        if (of.Schedule.Deviations.Length == 0) StepsOfThePlainRun = result.Trace.Count;
        int from = of.Schedule.Deviations.Length == 0 ? 0 : of.Schedule.Deviations[^1].At + 1;
        if (from > 0 && (made.Count < from || made[from - 1].Before != of.Before)) Note("the run did not repeat itself", of.Schedule, result.Trace);
        foreach (string wrong in result.Wrong) Note(wrong, of.Schedule, result.Trace);
        if (result.Wrong.Count > 0) return;   // what goes on from a wrong one is wrong for the same reason
        for (int at = from; at < made.Count; at++)
            for (int option = 1; option < made[at].Costs.Length; option++)
                if (of.Cost.Plus(made[at].Costs[option]) is var cost && budget.Covers(cost)) _pending.Add(new(of.Schedule.With(at, option), cost, made[at].Before));
    }

    private void Note(string wrong, Schedule schedule, IReadOnlyList<string> trace)
    {
        string kind = new([.. wrong.TakeWhile(static c => c is not ':' and not '\n')]);
        int count = Wrong.TryGetValue(kind, out var known) ? known.Count : 0;
        Wrong[kind] = (count + 1, count > 0 && known.Example.Length < 200 + wrong.Length ? known.Example : $"{wrong}\n  schedule {schedule}\n  {string.Join("\n  ", trace)}");
    }

    /// <inheritdoc/>
    public override string ToString()
    {
        var text = new StringBuilder($"{Runs} runs{(IsWhole ? "" : $", {_pending.Count} known ones not made")}, {StepsOfThePlainRun} steps in the plain one, {Wrong.Values.Sum(static w => w.Count)} wrong");
        foreach (var (kind, (count, example)) in Wrong) text.Append($"\n{count} x {kind}\n  {example}");
        return text.ToString();
    }
}
