// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Globalization;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>What one cell showed.</summary>
/// <param name="Trace">The displayed texts, in order.</param>
/// <param name="Items">The items after the statement; empty when the run unit ended in the cell.</param>
/// <param name="ExitCode">The exit code of the run the cell was in.</param>
/// <param name="Detail">What the run wrote to its error output.</param>
internal sealed record Observation(IReadOnlyList<string> Trace, IReadOnlyDictionary<string, string> Items, int ExitCode, string Detail);

/// <summary>The cells of one edition compiled by one back end: the program is compiled once and one run executes every cell of <see cref="Cells"/>; each cell of <see cref="Ending"/>
/// has a run of its own.</summary>
internal sealed class InterruptionRun
{
    private static readonly ConcurrentDictionary<(int, BackendId), Lazy<InterruptionRun>> s_runs = new();

    private readonly string _directory;
    private readonly string _dll;
    private readonly Dictionary<Cell, Observation> _observed = [];

    private InterruptionRun(int edition, BackendId backend)
    {
        Cells = CellsOf(edition);
        Ending = EndingOf(edition);
        _directory = ScratchDirectory.Create("imx");
        _dll = Path.Combine(_directory, "imx.dll");
        string source = CompiledProgramCache.StageSource(Path.Combine(_directory, "imx.cob"), InterruptionProgram.Write(Cells, Ending));
        if (Environment.GetEnvironmentVariable("IMX_DUMP") is { } dump) File.Copy(source, Path.Combine(dump, $"imx{edition}.cob"), true); // TEMP
        var result = CompiledProgramCache.Compile(new CompilerDriver.Options(source, EditionInfo.Of(edition), _dll, SourceFormat: TestSourceFormat.Inline), backend);
        Assert.True(result.Success, $"the matrix program does not compile at {edition} with {backend}: {string.Join("\n", result.Errors.Take(20))}");
        foreach (var (no, observation) in Execute(0)) _observed[Cells[no - 1]] = observation;
    }

    /// <summary>The cells of the shared run.</summary>
    public IReadOnlyList<Cell> Cells { get; }

    /// <summary>The cells that end the run unit.</summary>
    public IReadOnlyList<Cell> Ending { get; }

    /// <summary>The run of <paramref name="edition"/> and <paramref name="backend"/>, made once in the process.</summary>
    public static InterruptionRun Of(int edition, BackendId backend) =>
        s_runs.GetOrAdd((edition, backend), static k => new Lazy<InterruptionRun>(() => new InterruptionRun(k.Item1, k.Item2))).Value;

    /// <summary>The cells of the shared run at <paramref name="edition"/>.</summary>
    public static IReadOnlyList<Cell> CellsOf(int edition) => [.. StatementForms.All.SelectMany(f => f.Cells(edition))];

    /// <summary>The cells at <paramref name="edition"/> that end the run unit.</summary>
    public static IReadOnlyList<Cell> EndingOf(int edition) => [.. StatementForms.All.SelectMany(f => f.EndingCells(edition))];

    /// <summary>What <paramref name="cell"/> showed in the shared run; null when the run did not reach it.</summary>
    public Observation? Observe(Cell cell) => _observed.GetValueOrDefault(cell);

    /// <summary>What <paramref name="cell"/>, one of <see cref="Ending"/>, shows in a run of its own.</summary>
    public Observation? ObserveEnding(Cell cell)
    {
        int no = Enumerable.Range(0, Ending.Count).First(i => Ending[i] == cell) + 1;
        return Execute(no).Where(o => o.No == no).Select(o => o.Observation).SingleOrDefault();
    }

    private List<(int No, Observation Observation)> Execute(int selection)
    {
        string directory = Path.Combine(_directory, $"run{selection}");
        Directory.CreateDirectory(directory);
        string input = Path.Combine(directory, "stdin.txt");
        File.WriteAllText(input, selection.ToString("000", CultureInfo.InvariantCulture) + "\n");
        var (exit, output, detail) = CutRunner.RunExit(_dll, directory, input);
        var found = new List<(int, Observation)>();
        foreach (string part in output.Split("## ").Skip(1))
        {
            string[] lines = part.Split('\n', StringSplitOptions.RemoveEmptyEntries);
            var trace = new List<string>();
            var items = new Dictionary<string, string>();
            foreach (string line in lines.Skip(1).Select(l => l.TrimEnd()))
            {
                if (line.StartsWith('=')) items[line[1..].Split(' ')[0]] = line.Split(' ', 2) is [_, var value] ? value : "";
                else trace.Add(line);
            }
            found.Add((int.Parse(lines[0], CultureInfo.InvariantCulture), new Observation(trace, items, exit, detail)));
        }
        return found;
    }
}
