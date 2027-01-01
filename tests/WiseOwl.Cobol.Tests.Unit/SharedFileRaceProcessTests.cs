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

    /// <summary>Under its own name, and under the retired one that Windows gives it before it goes.</summary>
    private void TheLastProcessTookTheLockDirectoryAway() => Assert.Empty(Directory.GetFileSystemEntries(_work, ".wolk-*"));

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

    /// <summary>A COBOL-85 program that appends <c>RUNS</c> records of its tag, opening the file again after every thirty. Its records wait in its areas. It has no RETRY phrase,
    /// so it repeats a WRITE that met a transaction ('93', the COBOL-85 value of '51').</summary>
    private static string OldAppender() => Cobol(
    [
        .. Head("RACEOLD", ["               ORGANIZATION IS SEQUENTIAL"], sharing: false),
        "           OPEN EXTEND F.",
        "           PERFORM CHECK-IT.",
        "           PERFORM VARYING I FROM 1 BY 1 UNTIL I > RUNS",
        "               MOVE TAG TO REC-TAG",
        "               MOVE I TO REC-NUM",
        "               MOVE \"93\" TO ST",
        "               PERFORM UNTIL ST NOT = \"93\"",
        "                   WRITE REC",
        "               END-PERFORM",
        "               PERFORM CHECK-IT",
        "               DIVIDE I BY 30 GIVING J REMAINDER RK",
        "               IF RK = 0",
        "                   CLOSE F",
        "                   OPEN EXTEND F",
        "                   PERFORM CHECK-IT",
        "               END-IF",
        "           END-PERFORM.",
        "           CLOSE F.",
        .. Tail,
    ]);

    /// <summary>A COBOL-85 program that leaves a record in its areas and computes until it is killed.</summary>
    private static string Holder() => Cobol(
    [
        .. Head("RACEHOL", ["               ORGANIZATION IS SEQUENTIAL"], sharing: false),
        "           OPEN EXTEND F.",
        "           MOVE TAG TO REC-TAG.",
        "           MOVE 1 TO REC-NUM.",
        "           WRITE REC.",
        "           DISPLAY \"WAITS \" ST.",
        "           PERFORM UNTIL ST = \"ZZ\"",
        "               ADD 1 TO RK",
        "           END-PERFORM.",
        .. Tail,
    ]);

    /// <summary>A COBOL-85 program that appends records of its tag without any pause until the file <c>stop.dat</c> is there, and shows how many. It has no RETRY phrase, so it
    /// repeats a WRITE that met a transaction.</summary>
    private static string Unceasing() => Cobol(
    [
        .. Head("RACEUNC", ["               ORGANIZATION IS SEQUENTIAL"], sharing: false)
            .Select(line => line == "       DATA DIVISION." ? "           SELECT S ASSIGN TO \"stop.dat\" FILE STATUS IS SS.\n" + line
                : line == "       WORKING-STORAGE SECTION." ? "       FD S.\n       01 S-REC PIC X.\n" + line + "\n       01 SS PIC XX VALUE \"35\"." : line),
        "           OPEN EXTEND F.",
        "           PERFORM CHECK-IT.",
        "           MOVE 0 TO I.",
        "           PERFORM UNTIL SS = \"00\"",
        "               PERFORM 5000 TIMES",
        "                   ADD 1 TO I",
        "                   MOVE TAG TO REC-TAG",
        "                   MOVE I TO REC-NUM",
        "                   MOVE \"93\" TO ST",
        "                   PERFORM UNTIL ST NOT = \"93\"",
        "                       WRITE REC",
        "                   END-PERFORM",
        "                   PERFORM CHECK-IT",
        "               END-PERFORM",
        "               OPEN INPUT S",
        "           END-PERFORM.",
        "           CLOSE S.",
        "           CLOSE F.",
        "           PERFORM CHECK-IT.",
        "           MOVE I TO REC-NUM.",
        "           DISPLAY \"WROTE \" REC-NUM.",
        .. Tail,
    ]);

    /// <summary>Appends <c>RUNS</c> transactions of one record beside <see cref="Unceasing"/>; without the RETRY phrase it repeats the refused WRITE.</summary>
    private static string Insistent(string id, bool retries) => Cobol(
    [
        .. Head(id, ["               ORGANIZATION IS SEQUENTIAL"], covered: true),
        "           OPEN EXTEND F.",
        "           PERFORM CHECK-IT.",
        "           COMMIT.",
        "           PERFORM VARYING I FROM 1 BY 1 UNTIL I > RUNS",
        "               MOVE TAG TO REC-TAG",
        "               MOVE I TO REC-NUM",
        .. retries
            ? new[] { "               WRITE REC RETRY FOREVER" }
            : ["               MOVE \"51\" TO ST", "               PERFORM UNTIL ST NOT = \"51\"", "                   WRITE REC", "               END-PERFORM"],
        "               PERFORM CHECK-IT",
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

    private string SharedFile => Path.Combine(_work, "shared.dat");

    private LiveProcess Start(string dll, string? directory = null)
    {
        var live = LiveProcess.StartExpecting(new ProcessStartInfo("dotnet", $"\"{dll}\"") { WorkingDirectory = directory ?? _work }, out string? first);
        if (first == "READY") return live;
        string stderr = live.Stderr;
        live.Dispose();
        throw new Xunit.Sdk.XunitException($"{Path.GetFileName(dll)} answered '{first}'; stderr:{Environment.NewLine}{stderr}");
    }

    /// <summary>Run the programs together, each with its tag and number of times; every one ends with no unsuccessful statement.</summary>
    private void Race(params (string Dll, char Tag, int Times)[] runs) => Race(null, runs);

    /// <summary><see cref="Race(ValueTuple{string, char, int}[])"/>, with every program that <paramref name="elsewhere"/> names started in that directory.</summary>
    private void Race((string Directory, string Tags)? elsewhere, params (string Dll, char Tag, int Times)[] runs)
    {
        var live = new List<LiveProcess>();
        try
        {
            foreach (var run in runs) live.Add(Start(run.Dll, elsewhere is { } e && e.Tags.Contains(run.Tag) ? e.Directory : null));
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
        TheLastProcessTookTheLockDirectoryAway();
    }

    /// <summary>The race of the test above with a second name of the file, a hard link in another directory: two of the writers, one of them a COBOL-85 program whose records wait in its
    /// areas, have an entry mutex of their own there, or none where the directory takes no new name. The locks on the file itself keep them and the transactions apart.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Processes_that_append_by_another_name_beside_transactions_lose_nothing(bool noLockFile)
    {
        if (!OperatingSystem.IsWindows() && !WiseOwl.Cobol.Runtime.IO.Host.OfdRegionLocks.Available) return;   // DOC-A.1-75
        const int Times = 400, Groups = 60;
        File.WriteAllBytes(SharedFile, []);
        string other = Directory.CreateDirectory(Path.Combine(_work, "other")).FullName;
        HardLink.Create(Path.Combine(other, "shared.dat"), SharedFile);
        string appender = programs.Build("race_append", Appender()), old = programs.Build("race_old", OldAppender(), 85), committer = programs.Build("race_commit", Committer());
        using (noLockFile ? RecordsBesideTransactionsTests.ThatRefusesNewNames(other) : null)
            Race((other, "BD"), (appender, 'A', Times), (appender, 'B', Times), (committer, 'T', Groups), (old, 'D', Times));

        string text = File.ReadAllText(SharedFile, Encoding.Latin1);
        Assert.Equal(0, text.Length % 8);
        var records = text.Chunk(8).Select(r => new string(r)).ToList();
        foreach (char tag in "ABD")
            Assert.Equal(Enumerable.Range(1, Times).Select(i => $"{tag}{i:D7}"), records.Where(r => r[0] == tag));
        Assert.Equal(from i in Enumerable.Range(1, Groups) where i % 2 == 0 from j in Enumerable.Range(1, 3) select $"T{(i * 10) + j:D7}",
            records.Where(r => r[0] == 'T'));
        Assert.Equal((3 * Times) + (Groups / 2 * 3), records.Count);
        TheLastProcessTookTheLockDirectoryAway();
        Assert.Equal(["shared.dat"], Directory.GetFileSystemEntries(other).Select(Path.GetFileName));
    }

    /// <summary>How the records of a sequential file are told apart in it.</summary>
    public enum Form { Fixed, Varying, Line }

    /// <summary>Where the records of the programs of <see cref="Processes_that_add_records_never_write_at_one_place"/> leave the input-output areas.</summary>
    public enum Leaves
    {
        /// <summary>Two programs CLOSE after every record or few of them.</summary>
        CloseAgainstClose,

        /// <summary>One program closes after every record; the WRITEs of another fill its areas.</summary>
        CloseAgainstFullAreas,

        /// <summary>One program closes after every record; six others STOP RUN with the file open.</summary>
        CloseAgainstStopRun,
    }

    /// <summary>LINE SEQUENTIAL is a phrase of COBOL-2023 (§2023:12.4.5.10), and so is SHARING, which a COBOL-85 program does without.</summary>
    public static TheoryData<Form, int, Leaves> Additions()
    {
        var data = new TheoryData<Form, int, Leaves>();
        foreach (var leaves in Enum.GetValues<Leaves>())
            foreach (var form in Enum.GetValues<Form>())
                foreach (int edition in form == Form.Line ? new[] { 2023 } : [85, 2023])
                    data.Add(form, edition, leaves);
        return data;
    }

    /// <summary>A program that adds <c>RUNS</c> records of its tag, the longest six times as long as the shortest, and closes and opens the file after every <c>PER</c> of them. With no
    /// PER it closes nothing: the STOP RUN does. With a PER of 99999 it computes on, the file open, until something ends it.</summary>
    private static string Adder(Form form, int edition) => Cobol(
    [
        "       IDENTIFICATION DIVISION.",
        "       PROGRAM-ID. RACEADD.",
        "       ENVIRONMENT DIVISION.",
        "       INPUT-OUTPUT SECTION.",
        "       FILE-CONTROL.",
        "           SELECT F ASSIGN TO \"shared.dat\"",
        $"               ORGANIZATION IS {(form == Form.Line ? "LINE " : "")}SEQUENTIAL",
        .. edition == 85 ? [] : new[] { "               SHARING WITH ALL OTHER", "               LOCK MODE IS MANUAL" },
        "               FILE STATUS IS ST.",
        "       DATA DIVISION.",
        "       FILE SECTION.",
        "       FD F",
        .. form == Form.Varying ? new[] { "           RECORD IS VARYING IN SIZE FROM 10 TO 60 CHARACTERS", "           DEPENDING ON LEN" } : [],
        "           .",
        "       01 REC PIC X(60).",
        "       WORKING-STORAGE SECTION.",
        "       01 ST PIC XX.",
        "       01 IMAGE.",
        "          05 IMG-TAG PIC X.",
        "          05 IMG-NUM PIC 9(7).",
        "          05 IMG-LEN PIC 99.",
        "          05 IMG-FILL PIC X(50).",
        "       01 LEN PIC 9(4).",
        "       01 RUNS PIC 9(5).",
        "       01 PER PIC 9(5).",
        "       01 I PIC 9(7) COMP.",
        "       01 Q PIC 9(7) COMP.",
        "       01 R PIC 9(7) COMP.",
        "       01 BAD PIC 9(7) VALUE 0.",
        "       PROCEDURE DIVISION.",
        "       M1.",
        "           DISPLAY \"READY\".",
        "           ACCEPT IMG-TAG.",
        "           ACCEPT RUNS.",
        "           ACCEPT PER.",
        "           OPEN EXTEND F.",
        "           PERFORM CHECK-IT.",
        "           PERFORM ADD-ONE VARYING I FROM 1 BY 1 UNTIL I > RUNS.",
        "           IF PER = 99999",
        "               DISPLAY \"WAITS\"",
        "               PERFORM UNTIL PER = 0",
        "                   ADD 1 TO Q",
        "               END-PERFORM",
        "           END-IF.",
        "           IF PER > 0",
        "               CLOSE F",
        "               PERFORM CHECK-IT",
        "           END-IF.",
        .. Tail,
        "       ADD-ONE.",
        "           MOVE I TO IMG-NUM.",
        "           MULTIPLY I BY 7 GIVING Q.",
        "           DIVIDE Q BY 51 GIVING Q REMAINDER R.",
        "           MOVE R TO IMG-LEN.",
        "           MOVE SPACES TO IMG-FILL.",
        "           IF R > 0",
        "               MOVE ALL \"x\" TO IMG-FILL (1:R)",
        "           END-IF.",
        "           ADD 10 R GIVING LEN.",
        "           MOVE IMAGE TO REC.",
        "           WRITE REC.",
        "           PERFORM CHECK-IT.",
        "           IF PER > 0",
        "               DIVIDE I BY PER GIVING Q REMAINDER R",
        "               IF R = 0",
        "                   CLOSE F",
        "                   PERFORM CHECK-IT",
        "                   OPEN EXTEND F",
        "                   PERFORM CHECK-IT",
        "               END-IF",
        "           END-IF.",
    ]);

    /// <summary>The records of the file, each without the spaces that fill a fixed one. A varying record stands behind its length in two bytes and two of zero
    /// (docs/conformance DOC-A.1-150).</summary>
    private List<string> RecordsAdded(Form form)
    {
        byte[] file = File.ReadAllBytes(SharedFile);
        if (form == Form.Line) return [.. File.ReadAllLines(SharedFile, Encoding.Latin1)];
        var records = new List<string>();
        for (int at = 0; at < file.Length;)
        {
            int length = 60;
            if (form == Form.Varying)
            {
                length = file[at] | file[at + 1] << 8;
                at += 4;
            }
            records.Add(Encoding.Latin1.GetString(file, at, length).TrimEnd(' '));
            at += length;
        }
        return records;
    }

    /// <summary>Programs that share a sequential file opened in the extend mode never write their records at one place, whatever statement sends the input-output areas: <i>"the added
    /// records follow the records present in the physical file when it was opened"</i> (§2023:14.9.51.4 GR19), and a WRITE that was successful has released its record
    /// (GR12). Every record is in the file once, whole, and in its writer's order.</summary>
    [Theory]
    [MemberData(nameof(Additions))]
    public void Processes_that_add_records_never_write_at_one_place(Form form, int edition, Leaves leaves)
    {
        AddRecords(form, edition, leaves switch
        {
            Leaves.CloseAgainstClose => [('A', 800, 1), ('B', 800, 1), ('C', 3500, 7)],
            Leaves.CloseAgainstFullAreas => [('A', 1000, 1), ('B', 20000, 15000), ('C', 20000, 15000)],
            _ => [('A', 2000, 1), .. Enumerable.Range(0, 6).Select(i => ((char)('B' + i), 3 + i, 0))],
        });
        TheLastProcessTookTheLockDirectoryAway();
    }

    /// <summary>The same in a directory where the user may make no new name, so that no process has the entry mutex. The programs go on without it (docs/conformance DOC-A.1-75), and
    /// lose no record.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void Processes_that_can_make_no_lock_file_never_write_at_one_place_either(int edition)
    {
        if (!OperatingSystem.IsWindows() && !OfdRegionLocks.Available) return;   // a host with no byte locks keeps the writers apart by the mutex alone
        if (Environment.IsPrivilegedProcess && !OperatingSystem.IsWindows()) return;   // no mode stops this user
        File.WriteAllBytes(SharedFile, []);
        programs.Build($"race_add_{Form.Fixed}_{edition}", Adder(Form.Fixed, edition), edition);
        using (RecordsBesideTransactionsTests.ThatRefusesNewNames(_work))
        {
            Assert.Throws<UnauthorizedAccessException>(() => File.WriteAllText(Path.Combine(_work, "x"), ""));
            AddRecords(Form.Fixed, edition, [('A', 6000, 400), ('B', 6000, 400), ('C', 6000, 400)]);
            Assert.False(Directory.Exists(SidecarLockFiles.LockDirectoryOf(SharedFile)));
        }
    }

    /// <summary>The records of a process that a signal ends go out on a thread of its own, beside a program whose every CLOSE adds to the file.</summary>
    [Fact]
    public void Processes_that_a_signal_ends_do_not_write_over_the_records_of_another()
    {
        if (OperatingSystem.IsWindows()) return;   // no signal ends one process of a console there
        AddRecords(Form.Fixed, 85, [.. Enumerable.Range(0, 6).Select(i => ((char)('B' + i), 3 + i, Endless)), ('A', 2000, 1)]);
    }

    /// <summary>The PER of a program that computes on when it has added its records.</summary>
    private const int Endless = 99999;

    /// <summary>Let a process of its own add the records of each of <paramref name="runs"/> to an empty file, all at once, and find every record in it once, whole and in its writer's
    /// order.</summary>
    private void AddRecords(Form form, int edition, (char Tag, int Times, int Per)[] runs)
    {
        File.WriteAllBytes(SharedFile, []);
        string adder = programs.Build($"race_add_{form}_{edition}", Adder(form, edition), edition);
        var live = new List<LiveProcess>();
        try
        {
            foreach (var _ in runs) live.Add(Start(adder));
            foreach (var (process, run) in live.Zip(runs))
            {
                process.Send(run.Tag.ToString());
                process.Send($"{run.Times:D5}");
                process.Send($"{run.Per:D5}");
            }
            foreach (var (process, run) in live.Zip(runs))
            {
                if (run.Per == Endless)
                {
                    Assert.Equal("WAITS", process.ExpectLine());
                    using var kill = Process.Start("kill", $"-TERM {process.Id}");
                    kill.WaitForExit();
                }
                else Assert.Equal("BAD 0000000 00", process.ExpectLine());
            }
            foreach (var (process, run) in live.Zip(runs)) Assert.Equal(run.Per == Endless ? 128 + 15 : 0, process.WaitForExit());
        }
        finally { foreach (var process in live) process.Dispose(); }

        var records = RecordsAdded(form);
        foreach (var run in runs)
            Assert.Equal(Enumerable.Range(1, run.Times).Select(i => $"{run.Tag}{i:D7}{i * 7 % 51:D2}{new string('x', i * 7 % 51)}"), records.Where(r => r.Length > 0 && r[0] == run.Tag));
        Assert.Equal(runs.Sum(run => run.Times), records.Count);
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
        using (var next = Start(programs.Build("race_victim", Victim())))   // the next OPEN takes away what the dead transaction left, and its own COMMIT the rest
        {
            next.Send("V");
            next.Send("00001");
            Assert.Equal("HELD 00", next.ExpectLine());
            next.Send("V");
            Assert.Equal(0, next.WaitForExit());
        }
        Assert.Equal("Z0000001C0000002S0000001S0000002", File.ReadAllText(SharedFile, Encoding.Latin1));
        TheLastProcessTookTheLockDirectoryAway();
    }

    /// <summary>Two COBOL-85 programs append records that wait in their areas beside a program that adds groups of records it commits or rolls back. Every record whose WRITE
    /// answered '00' is in the file at the end, and none that was rolled back.</summary>
    [Fact]
    public void Records_that_wait_in_other_processes_are_not_lost_with_a_rollback()
    {
        const int Times = 1500, Groups = 60;
        File.WriteAllBytes(SharedFile, []);
        string old = programs.Build("race_old", OldAppender(), 85), committer = programs.Build("race_commit", Committer());
        Race((old, 'A', Times), (committer, 'T', Groups), (old, 'B', Times));

        var records = File.ReadAllText(SharedFile, Encoding.Latin1).Chunk(8).Select(r => new string(r)).ToList();
        foreach (char tag in "AB")
            Assert.Equal(Enumerable.Range(1, Times).Select(i => $"{tag}{i:D7}"), records.Where(r => r[0] == tag));
        Assert.Equal(from i in Enumerable.Range(1, Groups) where i % 2 == 0 from j in Enumerable.Range(1, 3) select $"T{(i * 10) + j:D7}",
            records.Where(r => r[0] == 'T'));
        Assert.Equal((2 * Times) + (Groups / 2 * 3), records.Count);
        TheLastProcessTookTheLockDirectoryAway();
    }

    /// <summary>Two COBOL-85 programs write without any pause, so each always has a record in its areas. The programs under commit control beside them, with RETRY FOREVER and with a WRITE
    /// that is repeated, all come to their end; a run unit that was killed while it was refused changes nothing. Nobody's record is lost.</summary>
    [Fact]
    public void Processes_that_write_without_a_pause_keep_no_transaction_out_for_good()
    {
        const int Times = 6;
        File.WriteAllBytes(SharedFile, []);
        string unceasing = programs.Build("race_unceasing", Unceasing(), 85),
            retrying = programs.Build("race_retrying", Insistent("RACERTY", retries: true)), repeating = programs.Build("race_repeating", Insistent("RACEREP", retries: false));
        LiveProcess[] writers = [Start(unceasing), Start(unceasing)];
        try
        {
            for (int i = 0; i < writers.Length; i++) Begin(writers[i], "AB"[i], 1);
            SpinWait.SpinUntil(() => new FileInfo(SharedFile).Length > 100_000);
            using (var killed = Start(retrying))
            {
                Begin(killed, 'K', 99_999);
                Thread.Sleep(50);
                killed.Kill();
            }
            Race((retrying, 'S', Times), (repeating, 'T', Times), (retrying, 'U', Times));
            File.WriteAllBytes(Path.Combine(_work, "stop.dat"), []);
            var records = new Dictionary<char, List<string>>();
            int[] written = [.. writers.Select(w => int.Parse(w.ExpectLine().AsSpan("WROTE ".Length), System.Globalization.CultureInfo.InvariantCulture))];
            foreach (var writer in writers)
            {
                Assert.Equal("BAD 0000000 00", writer.ExpectLine());
                Assert.Equal(0, writer.WaitForExit());
            }
            int[] last = new int[writers.Length];   // the programs count in seven digits, so the number after 9999999 is 0
            using (var file = new BufferedStream(File.OpenRead(SharedFile), 1 << 20))
            {
                byte[] bytes = new byte[8];
                while (file.ReadAtLeast(bytes, bytes.Length, throwOnEndOfStream: false) is var read and > 0)
                {
                    string record = Encoding.Latin1.GetString(bytes, 0, read);
                    if ("AB".IndexOf(record[0]) is var writer and >= 0)
                    {
                        last[writer] = (last[writer] + 1) % 10_000_000;
                        if (record != $"{"AB"[writer]}{last[writer]:D7}") Assert.Equal($"{"AB"[writer]}{last[writer]:D7}", record);
                    }
                    else (records.TryGetValue(record[0], out var of) ? of : records[record[0]] = []).Add(record);
                }
            }
            Assert.Equal(written, last);
            foreach (char tag in "STU") Assert.Equal(from n in Enumerable.Range(1, Times) where n % 2 == 0 select $"{tag}{n:D7}", records[tag]);
        }
        finally { foreach (var writer in writers) writer.Dispose(); }

        static void Begin(LiveProcess process, char tag, int times)
        {
            process.Send(tag.ToString());
            process.Send($"{times:D5}");
        }
    }

    /// <summary>A COBOL-85 program writes a record and computes, with no statement that would send it. A transaction with RETRY FOREVER gets the end of the file all the same while the
    /// program goes on computing. The kill of the program loses what its areas hold, and nothing else.</summary>
    [Fact]
    public void A_process_that_computes_keeps_no_transaction_out()
    {
        File.WriteAllText(SharedFile, "C0000001", Encoding.Latin1);
        using var holder = Start(programs.Build("race_holder", Holder(), 85));
        holder.Send("H");
        holder.Send("00001");
        Assert.Equal("WAITS 00", holder.ExpectLine());
        Race((programs.Build("race_retrying", Insistent("RACERTY", retries: true)), 'S', 4));
        holder.Kill();   // it has executed no statement since
        Assert.Equal("C0000001S0000002S0000004", File.ReadAllText(SharedFile, Encoding.Latin1));
    }

    /// <summary>A process whose record waits in its areas keeps no transaction from the end of the file once it is killed.</summary>
    [Fact]
    public void A_killed_process_with_records_in_its_areas_keeps_no_transaction_out()
    {
        File.WriteAllText(SharedFile, "C0000001", Encoding.Latin1);
        using var survivor = Start(programs.Build("race_survivor_c2023", Survivor("RACESVC", covered: true, sharing: true)));
        using (var holder = Start(programs.Build("race_holder", Holder(), 85)))
        {
            holder.Send("H");
            holder.Send("00001");
            Assert.Equal("WAITS 00", holder.ExpectLine());
            holder.Kill();
        }
        survivor.Send("S");
        survivor.Send("00001");
        Assert.Equal("WROTE 00", survivor.ExpectLine());
        survivor.Send("S");
        Assert.Equal("BAD 0000000 00", survivor.ExpectLine());
        Assert.Equal(0, survivor.WaitForExit());
        Assert.Equal("C0000001S0000001S0000002", File.ReadAllText(SharedFile, Encoding.Latin1));
        TheLastProcessTookTheLockDirectoryAway();
    }

    /// <summary>A COBOL-85 program that sits at an ACCEPT has sent its records first, so a transaction begins and ends beside it with no wait.</summary>
    [Fact]
    public void A_process_that_waits_at_an_accept_keeps_no_transaction_out()
    {
        File.WriteAllText(SharedFile, "C0000001", Encoding.Latin1);
        using var idle = Start(programs.Build("race_survivor_o85", Survivor("RACESVO", covered: false, sharing: false), 85));
        using var covered = Start(programs.Build("race_survivor_c2023", Survivor("RACESVC", covered: true, sharing: true)));
        idle.Send("I");
        idle.Send("00001");
        Assert.Equal("WROTE 00", idle.ExpectLine());
        SpinWait.SpinUntil(() => new FileInfo(SharedFile).Length == 16);   // the ACCEPT sends the record after the program has said so
        covered.Send("S");
        covered.Send("00001");
        Assert.Equal("WROTE 00", covered.ExpectLine());
        covered.Send("S");
        Assert.Equal("BAD 0000000 00", covered.ExpectLine());
        Assert.Equal(0, covered.WaitForExit());
        idle.Send("I");
        Assert.Equal("BAD 0000000 00", idle.ExpectLine());
        Assert.Equal(0, idle.WaitForExit());
        Assert.Equal("C0000001I0000001S0000001S0000002I0000002", File.ReadAllText(SharedFile, Encoding.Latin1));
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
        TheLastProcessTookTheLockDirectoryAway();
    }
}
