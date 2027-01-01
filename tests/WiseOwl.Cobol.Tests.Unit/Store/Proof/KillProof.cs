// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using System.Text;
using System.Text.Json;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// Processes that write to one real file and are killed: each executes the statements it was sent and acknowledges every one after it has been answered, and
/// is killed at a random acknowledgement while it goes on. Then, sometimes after processes that opened the file and were killed while they did, the file is
/// read by every key both ways, and has to hold what the killed one was answered, with the statement that was under way whole or not at all; under commit
/// control the same is said of the COMMITs. The next round goes on from there.
/// <para>Several processes write at once to records of their own (<see cref="Owner"/>); some are killed, and the others are to finish as if nothing had been.</para>
/// </summary>
internal sealed class KillProof
{
    /// <summary>The command of the program that is the process to kill (<see cref="Child"/>).</summary>
    public const string ChildCommand = "child";

    /// <summary>The statements a process is sent. A kill takes effect some hundred statements after it was asked for, and is asked for in the first half.</summary>
    private const int Batch = 600;

    private const string Ready = "ready", Ended = "end", Recovering = "opening";

    private readonly int _seed;
    private readonly ScenarioKind _kind;
    private readonly string _host;
    private readonly Random _random;
    private readonly Writer[] _writers;
    private readonly StringBuilder _told = new();

    /// <summary>One process of a round and the reference of what it does.</summary>
    private sealed class Writer(ScenarioGenerator generator, Owner? owner)
    {
        public ScenarioGenerator Generator => generator;

        public ReferenceShape Shape => generator.Scenario.Shape;

        public Owner? Owner => owner;

        public string Name => $"owner {owner?.Number ?? 0}";

        public List<Step> Steps { get; } = [];

        public List<Answer> Answers { get; } = [];

        /// <summary>What the file holds of the writer's records before the first statement and after each, as a death leaves it.</summary>
        public List<ReferenceRecord[]> States { get; } = [];

        /// <summary>The acknowledgement at which the process is killed, or -1 of one that ends by itself.</summary>
        public int KillAt { get; set; }

        public int Acknowledged { get; set; }

        public string? Wrong { get; set; }
    }

    private KillProof(int seed, ScenarioKind kind, int writers, string host)
    {
        (_seed, _kind, _host) = (seed, kind, host);
        _random = new Random(seed * 131 + writers);
        _writers = [.. Enumerable.Range(0, writers).Select(i =>
        {
            var owner = writers == 1 ? null : new Owner(i, writers);
            return new Writer(new ScenarioGenerator(seed, kind, owner), owner);
        })];
    }

    public int Kills { get; private set; }

    public int KillsInRecovery { get; private set; }

    /// <summary>The kills that found a statement carried out and not acknowledged.</summary>
    public int InFlight { get; private set; }

    /// <summary>The statements the killed processes had acknowledged.</summary>
    public long Acknowledged { get; private set; }

    public string Told => _told.ToString();

    /// <summary>Run <paramref name="rounds"/> rounds on one file. Answers what went wrong, or null.</summary>
    public static string? Run(int seed, ScenarioKind kind, int writers, int rounds, out KillProof proof)
    {
        string host = FileHarness.Tmp($"proof-kill-{seed}");
        proof = new KillProof(seed, kind, writers, host);
        try { return proof.RunAll(rounds) is { } wrong ? $"seed {seed}, {kind}, {writers} writer(s): {wrong}\n{proof._told}" : null; }
        finally { FileHarness.TryDelete(host); }
    }

    private Scenario Shared => _writers[0].Generator.Scenario;

    /// <summary>The connector that reads the file between the rounds.</summary>
    private int AuditConnector => Shared.Connectors.Length - 1;

    private string? RunAll(int rounds)
    {
        using (var engine = new EngineSide(Shared, _host))
            foreach (var step in (Step[])[new(Verb.Open, AuditConnector, FileOpenMode.Output), new(Verb.Close, AuditConnector)])
            {
                foreach (var writer in _writers) writer.Generator.Reference.Run(step);
                if (engine.Run(step).Status != "00") return "the file cannot be created";
            }
        for (int round = 1; round <= rounds; round++)
        {
            _told.AppendLine(CultureInfo.InvariantCulture, $"  round {round}");
            foreach (var writer in _writers) writer.KillAt = _writers.Length > 1 && _random.Next(2) == 0 ? -1 : _random.Next(Batch / 2);
            if (_writers.All(w => w.KillAt < 0)) _writers[_random.Next(_writers.Length)].KillAt = _random.Next(Batch / 2);
            foreach (var writer in _writers) Prepare(writer);
            Execute();
            if (_writers.Select(w => w.Wrong).FirstOrDefault(w => w is not null) is { } wrong) return wrong;
            while (_random.Next(2) == 0) KillRecovery();
            if (Audit() is { } lost) return lost;
        }
        return null;
    }

    /// <summary>The statements of the writer's next process, each with the reference's answer.</summary>
    private static void Prepare(Writer writer)
    {
        writer.Steps.Clear();
        writer.Answers.Clear();
        writer.States.Clear();
        var reference = writer.Generator.Reference;
        writer.States.Add([.. reference.Committed]);
        while (writer.Steps.Count < Batch)
            if (writer.Generator.Next() is var step && reference.Judges(step)) Add(step);
        if (writer.KillAt >= 0) return;
        bool transactions = reference.Connectors[0].Declared.CommitControlled;   // an owner's process has one connector
        if (transactions) Add(new Step(Verb.Commit, 0));
        if (reference.Connectors[0].Mode is not null) Add(new Step(Verb.Close, 0));
        if (transactions) Add(new Step(Verb.Commit, 0));

        void Add(Step step)
        {
            writer.Steps.Add(step);
            writer.Answers.Add(reference.Run(step));
            writer.States.Add([.. reference.Committed]);
        }
    }

    private void Execute()
    {
        var processes = new List<LiveProcess>();
        try
        {
            foreach (var writer in _writers)
            {
                processes.Add(LiveProcess.StartExpecting(Command(writer.Owner), out string? ready));
                if (ready != Ready) throw new InvalidOperationException($"the process did not start: {processes[^1].Report()}");
                foreach (var step in writer.Steps) processes[^1].Send(JsonSerializer.Serialize(step));
            }
            foreach (var process in processes) process.Companions = processes;
            foreach (var process in processes) process.Send("");
            Thread[] watchers = [.. _writers.Select((w, i) => new Thread(() => Watch(w, processes[i])))];
            foreach (var watcher in watchers) watcher.Start();
            foreach (var watcher in watchers) watcher.Join();
        }
        finally { foreach (var process in processes) process.Dispose(); }
        foreach (var writer in _writers.Where(w => w.KillAt >= 0))
        {
            Kills++;
            Acknowledged += writer.Acknowledged;
        }
    }

    /// <summary>Read the acknowledgements of one process, kill it at its time and read what it had still said.</summary>
    private static void Watch(Writer writer, LiveProcess process)
    {
        try
        {
            writer.Acknowledged = 0;
            bool killed = false;
            while (true)
            {
                if (!killed && writer.Acknowledged == writer.KillAt)
                {
                    process.Kill();
                    killed = true;
                }
                string? line = process.ReadLine();
                if (killed && line?.EndsWith(';') is not true) return;   // the last line of a killed process can be a part of one
                if (line == Ended)
                {
                    process.ExpectExit();
                    return;
                }
                if (line is null)
                {
                    writer.Wrong = $"a process ended by itself after {writer.Acknowledged} statements: {process.Report()}";
                    return;
                }
                int at = writer.Acknowledged++;
                string expected = Acknowledgement(at, writer.Answers[at]);
                // that a value is another record's too can be the doing of another owner
                bool same = line == expected || writer.Owner is not null && line.Replace(" 02;", " 00;", StringComparison.Ordinal) == expected.Replace(" 02;", " 00;", StringComparison.Ordinal);
                if (same || writer.Wrong is not null) continue;
                writer.Wrong = $"{writer.Name}: {writer.Steps[at].Show(writer.Shape)} answered {line} and the reference {expected}, after\n"
                    + string.Join('\n', Enumerable.Range(Math.Max(0, at - 40), Math.Min(at, 40)).Select(i => $"    {writer.Steps[i].Show(writer.Shape)} -> {writer.Answers[i]}"))
                    + $"\n{process.Stderr}";
            }
        }
        catch (Exception e) when (e is not OutOfMemoryException) { writer.Wrong ??= e.ToString(); }
    }

    /// <summary>A process that opens the file, which settles what the dead left, and is killed while it does.</summary>
    private void KillRecovery()
    {
        using var process = LiveProcess.StartExpecting(Command(_writers[0].Owner, Recovering), out string? opening);
        if (opening != Recovering) throw new InvalidOperationException($"the process did not start: {process.Report()}");
        process.Send("");
        int spins = _random.Next(300);
        for (int i = 0; i < spins; i++) Thread.SpinWait(1000);   // anywhere from before the OPEN to after it: nothing depends on where
        process.Kill();
        KillsInRecovery++;
    }

    /// <summary>The file is read, and holds of every writer what it can.</summary>
    private string? Audit()
    {
        string[][] contents;
        using (var engine = new EngineSide(Shared, _host))
        {
            string opened = engine.Run(new Step(Verb.Open, AuditConnector, FileOpenMode.IO)).Status;
            if (opened != "00") return $"the file cannot be opened: '{opened}'";
            var (read, refused) = FaultProof.Read(engine, Shared.Shape, AuditConnector);
            engine.Run(new Step(Verb.Close, AuditConnector));
            if (refused is not null) return refused;
            contents = read!;
        }
        foreach (var writer in _writers)
        {
            string how = writer.KillAt >= 0 ? "killed" : "ended";
            int least = writer.Acknowledged, most = Math.Min(least + 1, writer.Steps.Count);
            int now = Holds(contents, writer, least) ? least : Holds(contents, writer, most) ? most : -1;
            if (now < 0)
            {
                int other = Enumerable.Range(0, writer.States.Count).LastOrDefault(n => Holds(contents, writer, n), -1);
                return $"{writer.Name} ({how}, {least} statements acknowledged): the file is " + (other >= 0 ? $"as after {other} statements"
                    : $"as after none of them ({Of(contents[0], writer).Count()} records, {writer.States[least].Length} expected)");
            }
            if (now > least) InFlight++;
            _told.AppendLine(CultureInfo.InvariantCulture, $"    {writer.Name} {how} at {least}, the file as after {now}: {writer.States[now].Length} records");
            writer.Generator.Reference.Restart(writer.States[now]);
        }
        return null;
    }

    private static bool Holds(string[][] contents, Writer writer, int statements)
    {
        for (int key = 0; key < contents.Length; key++)
            if (!Of(contents[key], writer).SequenceEqual(writer.Generator.Reference.File.InOrder(writer.States[statements], key))) return false;
        return true;
    }

    private static IEnumerable<string> Of(string[] records, Writer writer) => writer.Owner is { } owner ? records.Where(r => owner.Has(r, writer.Shape)) : records;

    private static string Acknowledgement(int at, Answer answer) => string.Create(CultureInfo.InvariantCulture, $"{at} {answer};");

    // ── The process ──────────────────────────────────────────────────────────────────

    private ProcessStartInfo Command(Owner? owner, string task = "writing")
    {
        var start = new ProcessStartInfo("dotnet");
        foreach (string each in (string[])[typeof(KillProof).Assembly.Location, "proof", ChildCommand, _host, Text(_seed), _kind.ToString(), Text(owner?.Number ?? 0), Text(owner?.Of ?? 1), task])
            start.ArgumentList.Add(each);
        start.Environment["DOTNET_gcServer"] = "0";
        return start;

        static string Text(int n) => n.ToString(CultureInfo.InvariantCulture);
    }

    /// <summary>The process: it takes its statements from standard input, executes them after an empty line and acknowledges each.</summary>
    public static int Child(string[] args)
    {
        int Number(int at) => int.Parse(args[at], CultureInfo.InvariantCulture);
        var scenario = new ScenarioGenerator(Number(1), Enum.Parse<ScenarioKind>(args[2]), Number(4) == 1 ? null : new Owner(Number(3), Number(4))).Scenario;
        using var said = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false)) { AutoFlush = true, NewLine = "\n" };
        using var engine = new EngineSide(scenario, args[0]);
        if (args[5] == Recovering)
        {
            said.WriteLine(Recovering);
            Console.ReadLine();
            engine.Run(new Step(Verb.Open, scenario.Connectors.Length - 1, FileOpenMode.IO));
            engine.Run(new Step(Verb.Close, scenario.Connectors.Length - 1));
            Console.ReadLine();
            return 0;
        }
        said.WriteLine(Ready);
        var steps = new List<Step>();
        while (Console.ReadLine() is { Length: > 0 } line) steps.Add(JsonSerializer.Deserialize<Step>(line)!);
        // what the host refused, for the report of a statement that says '3x' where it should not
        var refusals = new Queue<string>();
        AppDomain.CurrentDomain.FirstChanceException += (_, e) =>
        {
            lock (refusals)
            {
                refusals.Enqueue($"{e.Exception.GetType().Name}: {e.Exception.Message}\n{Environment.StackTrace}");
                if (refusals.Count > 3) refusals.Dequeue();
            }
        };
        for (int i = 0; i < steps.Count; i++)
        {
            var answer = engine.Run(steps[i]);
            if (answer.Status.StartsWith('3'))
                lock (refusals) Console.Error.WriteLine($"statement {i} answered {answer.Status} after\n{string.Join('\n', refusals)}");
            said.WriteLine(Acknowledgement(i, answer));
        }
        said.WriteLine(Ended);
        Console.ReadLine();
        return 0;
    }
}
