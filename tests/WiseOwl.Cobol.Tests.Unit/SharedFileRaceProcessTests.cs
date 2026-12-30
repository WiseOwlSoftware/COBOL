// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Run units in processes of their own that change one file at the same time, SHARING WITH ALL OTHER: no record is lost, torn or read half changed, whatever the
/// organization. Each program is compiled COBOL, so the statements take the paths a user's program takes, and the lock files beside the data file are made and taken
/// away by processes that race each other.
/// <para>§2023:9.1.15 GR3 allows the concurrent access, §2023:9.1.16 makes a locked record inaccessible to every other file connector, §2023:14.9.51.4 GR19 puts
/// the records an EXTEND adds behind those that are there, and §2023:14.9.36.4 GR3 takes back exactly what the transaction did.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class SharedFileRaceProcessTests(RunUnitProcessBoundaryTests.CompiledPrograms programs)
    : IClassFixture<RunUnitProcessBoundaryTests.CompiledPrograms>, IDisposable
{
    private readonly string _work = ScratchDirectory.Create("race-");

    public void Dispose() => ScratchDirectory.Remove(_work);

    private static string Cobol(params string[] lines) => string.Join("\n", lines) + "\n";

    /// <summary>The beginning of a program that has the file <c>shared.dat</c> of <paramref name="organization"/>, with what the statements need of data.</summary>
    private static string[] Head(string id, string[] organization, bool covered = false, bool sharing = true) =>
    [
        "       IDENTIFICATION DIVISION.",
        $"       PROGRAM-ID. {id}.",
        "       ENVIRONMENT DIVISION.",
        "       INPUT-OUTPUT SECTION.",
        "       FILE-CONTROL.",
        "           SELECT F ASSIGN TO \"shared.dat\"",
        .. organization,
        .. sharing ? new[] { "               SHARING WITH ALL OTHER" } : [],
        .. covered || !sharing ? [] : new[] { "               LOCK MODE IS MANUAL" },
        "               FILE STATUS IS ST.",
        .. covered ? new[] { "       I-O-CONTROL.", "           APPLY COMMIT ON F." } : [],
        "       DATA DIVISION.",
        "       FILE SECTION.",
        "       FD F.",
        "       01 REC.",
        "          05 REC-TAG PIC X.",
        "          05 REC-NUM PIC 9(7).",
        "       WORKING-STORAGE SECTION.",
        "       01 ST PIC XX.",
        "       01 TAG PIC X.",
        "       01 RUNS PIC 9(5).",
        "       01 RK PIC 9(4) VALUE 1.",
        "       01 I PIC 9(7) COMP.",
        "       01 J PIC 9(7) COMP.",
        "       01 BAD PIC 9(7) VALUE 0.",
        "       PROCEDURE DIVISION.",
        "       M1.",
        "           DISPLAY \"READY\".",
        "           ACCEPT TAG.",
        "           ACCEPT RUNS.",
    ];

    private static readonly string[] Tail =
    [
        "           DISPLAY \"BAD \" BAD \" \" ST.",
        "           STOP RUN.",
        "       CHECK-IT.",
        "           IF ST NOT = \"00\"",
        "               ADD 1 TO BAD",
        "               DISPLAY \"STATUS \" ST",
        "           END-IF.",
    ];

    /// <summary>Appends <c>RUNS</c> records of its tag, opening the file again after every hundred.</summary>
    private static string Appender() => Cobol(
    [
        .. Head("RACEAPP", ["               ORGANIZATION IS SEQUENTIAL"]),
        "           OPEN EXTEND F.",
        "           PERFORM CHECK-IT.",
        "           PERFORM VARYING I FROM 1 BY 1 UNTIL I > RUNS",
        "               MOVE TAG TO REC-TAG",
        "               MOVE I TO REC-NUM",
        "               WRITE REC RETRY FOREVER",
        "               PERFORM CHECK-IT",
        "               IF FUNCTION MOD(I, 100) = 0",
        "                   CLOSE F",
        "                   OPEN EXTEND F",
        "                   PERFORM CHECK-IT",
        "               END-IF",
        "           END-PERFORM.",
        "           CLOSE F.",
        .. Tail,
    ]);

    /// <summary>Appends <c>RUNS</c> groups of three records under commit control. The groups of even number are committed and carry its tag; the others carry an R and are
    /// rolled back.</summary>
    private static string Committer() => Cobol(
    [
        .. Head("RACECOM", ["               ORGANIZATION IS SEQUENTIAL"], covered: true),
        "           OPEN EXTEND F.",
        "           PERFORM CHECK-IT.",
        "           COMMIT.",
        "           PERFORM VARYING I FROM 1 BY 1 UNTIL I > RUNS",
        "               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 3",
        "                   MOVE TAG TO REC-TAG",
        "                   IF FUNCTION MOD(I, 2) = 1",
        "                       MOVE \"R\" TO REC-TAG",
        "                   END-IF",
        "                   COMPUTE REC-NUM = I * 10 + J",
        "                   WRITE REC RETRY FOREVER",
        "                   PERFORM CHECK-IT",
        "               END-PERFORM",
        "               IF FUNCTION MOD(I, 2) = 1",
        "                   ROLLBACK",
        "               ELSE",
        "                   COMMIT",
        "               END-IF",
        "           END-PERFORM.",
        "           CLOSE F.",
        "           COMMIT.",
        .. Tail,
    ]);

    /// <summary>Adds one, <c>RUNS</c> times, to the number in the file's one record, read with its lock.</summary>
    private static string Counter(string id, string[] organization, bool sequential) => Cobol(
    [
        .. Head(id, organization),
        .. sequential ? [] : new[] { "           OPEN I-O F.", "           PERFORM CHECK-IT." },
        "           PERFORM RUNS TIMES",
        .. sequential ? new[] { "               OPEN I-O F", "               PERFORM CHECK-IT" } : [],
        "               MOVE \"K\" TO REC-TAG",
        "               READ F RETRY FOREVER WITH LOCK",
        "               PERFORM CHECK-IT",
        "               ADD 1 TO REC-NUM",
        "               REWRITE REC RETRY FOREVER",
        "               PERFORM CHECK-IT",
        sequential ? "               CLOSE F" : "               UNLOCK F",
        "           END-PERFORM.",
        .. sequential ? [] : new[] { "           CLOSE F." },
        .. Tail,
    ]);

    /// <summary>Writes the record of number one.</summary>
    private static string Maker(string id, string[] organization) => Cobol(
    [
        .. Head(id, organization),
        "           OPEN OUTPUT F.",
        "           PERFORM CHECK-IT.",
        "           MOVE \"K\" TO REC-TAG.",
        "           MOVE 0 TO REC-NUM.",
        "           WRITE REC.",
        "           PERFORM CHECK-IT.",
        "           CLOSE F.",
        .. Tail,
    ]);

    /// <summary>Shows the number in the record.</summary>
    private static string Teller(string id, string[] organization) => Cobol(
    [
        .. Head(id, organization),
        "           OPEN INPUT F.",
        "           MOVE \"K\" TO REC-TAG.",
        "           READ F.",
        "           DISPLAY \"NUMBER \" REC-NUM.",
        "           CLOSE F.",
        .. Tail,
    ]);

    /// <summary>Rewrites record one under commit control and is told to go on by nobody.</summary>
    private static string Victim() => Cobol(
    [
        .. Head("RACEVIC", ["               ORGANIZATION IS SEQUENTIAL"], covered: true),
        "           OPEN I-O F.",
        "           READ F.",
        "           MOVE \"Z\" TO REC-TAG.",
        "           REWRITE REC.",
        "           DISPLAY \"HELD \" ST.",
        "           ACCEPT TAG.",
        "           STOP RUN.",
    ]);

    /// <summary>Appends two records with a wait between them.</summary>
    private static string Survivor(string id, bool covered, bool sharing) => Cobol(
    [
        .. Head(id, ["               ORGANIZATION IS SEQUENTIAL"], covered, sharing),
        "           OPEN EXTEND F.",
        "           PERFORM CHECK-IT.",
        "           MOVE TAG TO REC-TAG.",
        "           MOVE 1 TO REC-NUM.",
        "           WRITE REC.",
        "           DISPLAY \"WROTE \" ST.",
        "           ACCEPT TAG.",
        "           MOVE 2 TO REC-NUM.",
        "           WRITE REC.",
        "           PERFORM CHECK-IT.",
        "           CLOSE F.",
        "           PERFORM CHECK-IT.",
        .. covered ? new[] { "           COMMIT." } : [],
        .. Tail,
    ]);

    private string SharedFile => Path.Combine(_work, "shared.dat");

    private LiveProcess Start(string dll)
    {
        var live = LiveProcess.StartExpecting(new ProcessStartInfo("dotnet", $"\"{dll}\"") { WorkingDirectory = _work }, out string? first);
        if (first == "READY") return live;
        string stderr = live.Stderr;
        live.Dispose();
        throw new Xunit.Sdk.XunitException($"{Path.GetFileName(dll)} answered '{first}'; stderr:{Environment.NewLine}{stderr}");
    }

    /// <summary>Run the programs together, each with its tag and number of times; every one ends with no unsuccessful statement.</summary>
    private void Race(params (string Dll, char Tag, int Times)[] runs)
    {
        var live = new List<LiveProcess>();
        try
        {
            foreach (var run in runs) live.Add(Start(run.Dll));
            for (int i = 0; i < runs.Length; i++)
            {
                live[i].Send(runs[i].Tag.ToString());
                live[i].Send($"{runs[i].Times:D5}");
            }
            foreach (var run in live)
            {
                Assert.Equal("BAD 0000000 00", run.ExpectLine());
                Assert.Equal(0, run.WaitForExit());
            }
        }
        finally { foreach (var run in live) run.Dispose(); }
    }

    private static readonly string[] Sequential = ["               ORGANIZATION IS SEQUENTIAL"];

    private static readonly string[] Relative = ["               ORGANIZATION IS RELATIVE", "               ACCESS MODE IS RANDOM", "               RELATIVE KEY IS RK"];

    private static readonly string[] Indexed = ["               ORGANIZATION IS INDEXED", "               ACCESS MODE IS RANDOM", "               RECORD KEY IS REC-TAG"];

    /// <summary>Three processes append to one sequential file, and a fourth adds groups of records it commits or rolls back. What is in the file at the end is every record of the
    /// three and of the committed groups, each once and in its writer's order, and no record that was rolled back.</summary>
    [Fact]
    public void Processes_that_append_beside_transactions_lose_nothing_and_keep_nothing_rolled_back()
    {
        const int Times = 400, Groups = 40;
        File.WriteAllBytes(SharedFile, []);
        string appender = programs.Build("race_append", Appender()), committer = programs.Build("race_commit", Committer());
        Race((appender, 'A', Times), (appender, 'B', Times), (committer, 'T', Groups), (appender, 'C', Times));

        string text = File.ReadAllText(SharedFile, Encoding.Latin1);
        Assert.Equal(0, text.Length % 8);
        var records = text.Chunk(8).Select(r => new string(r)).ToList();
        foreach (char tag in "ABC")
            Assert.Equal(Enumerable.Range(1, Times).Select(i => $"{tag}{i:D7}"), records.Where(r => r[0] == tag));
        Assert.Equal(from i in Enumerable.Range(1, Groups) where i % 2 == 0 from j in Enumerable.Range(1, 3) select $"T{(i * 10) + j:D7}",
            records.Where(r => r[0] == 'T'));
        Assert.Equal((3 * Times) + (Groups / 2 * 3), records.Count);
        Assert.False(Directory.Exists(SidecarLockFiles.LockDirectoryOf(SharedFile)), "the last process took the lock directory away");
    }

    /// <summary>A process that has a transaction on the file is killed; the next WRITE of a process that had the file open all the time takes the change back and goes on, whether it
    /// is under commit control itself, is not, or is a COBOL-85 program whose record stays in its areas. No program waits for the dead one.</summary>
    [Theory]
    [InlineData("covered", 2023)]
    [InlineData("uncovered", 2023)]
    [InlineData("of 1985", 85)]
    public void A_write_after_another_process_was_killed_in_its_transaction_goes_on(string kind, int edition)
    {
        File.WriteAllText(SharedFile, "C0000001C0000002", Encoding.Latin1);
        bool covered = kind == "covered";
        string id = $"RACESV{kind[0]}".ToUpperInvariant();
        using var survivor = Start(programs.Build($"race_survivor_{kind[0]}{edition}", Survivor(id, covered, sharing: edition != 85), edition));
        survivor.Send("S");
        survivor.Send("00001");
        Assert.Equal("WROTE 00", survivor.ExpectLine());
        using (var victim = Start(programs.Build("race_victim", Victim())))
        {
            victim.Send("V");
            victim.Send("00001");
            Assert.Equal("HELD 00", victim.ExpectLine());
            victim.Kill();
        }
        survivor.Send("S");
        Assert.Equal("BAD 0000000 00", survivor.ExpectLine());
        Assert.Equal(0, survivor.WaitForExit());
        Assert.Equal("C0000001C0000002S0000001S0000002", File.ReadAllText(SharedFile, Encoding.Latin1));
        Assert.False(Directory.Exists(SidecarLockFiles.LockDirectoryOf(SharedFile)), "the last process took the lock directory away");
    }

    public static TheoryData<string> Organizations() => ["SEQUENTIAL", "RELATIVE", "INDEXED"];

    /// <summary>Four processes add one to the number in one record, each time under the record's lock: no addition is lost.</summary>
    [Theory]
    [MemberData(nameof(Organizations))]
    public void Processes_that_update_one_record_under_its_lock_lose_no_update(string organization)
    {
        const int Times = 60, Processes = 4;
        string[] entry = organization switch { "SEQUENTIAL" => Sequential, "RELATIVE" => Relative, _ => Indexed };
        string code = organization[..3];
        Race((programs.Build($"race_make_{code}", Maker($"MAKE{code}", entry)), 'K', 1));
        string counter = programs.Build($"race_count_{code}", Counter($"COUNT{code}", entry, sequential: organization == "SEQUENTIAL"));
        Race([.. Enumerable.Repeat((counter, 'K', Times), Processes)]);

        using var teller = Start(programs.Build($"race_tell_{code}", Teller($"TELL{code}", entry)));
        teller.Send("K");
        teller.Send("00001");
        Assert.Equal($"NUMBER {Times * Processes:D7}", teller.ExpectLine());
        Assert.Equal(0, teller.WaitForExit());
        Assert.False(Directory.Exists(SidecarLockFiles.LockDirectoryOf(SharedFile)), "the last process took the lock directory away");
    }
}
