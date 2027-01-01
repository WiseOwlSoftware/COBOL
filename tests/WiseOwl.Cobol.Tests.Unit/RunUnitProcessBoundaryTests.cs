// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Cli;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ §2023:9.1.15's FILE LOCK ACROSS A REAL PROCESS BOUNDARY: two compiled COBOL programs in two operating-system
/// processes, one holding a file and the other asking for it. <see cref="RunUnitFileLockDriftTests"/> proves the
/// lock's arbitration over every sharing and open mode with a second <see cref="FileRegistry"/> as the second run unit;
/// that reaches the same host primitive, but it cannot see what only a process boundary has: a lock that dies with
/// its HOLDER (an implicit CLOSE, an abnormal termination, a kill that runs nothing), a descendant process that
/// inherits what its parent holds, and the path a compiled program really takes (the generated code's
/// <c>FileConnector.Open</c>, not the registry's API).
/// <para>ISO §2023:9.1.15 GR3: <i>"The successful opening of a file establishes a file lock for the applicable sharing rules,
/// thereby preventing other run units from opening that file with incompatible sharing rules. The file lock is
/// removed by an explicit or implicit CLOSE statement executed for that file connector"</i>. The refusal is §2023:9.1.13.9
/// 1)'s '61' for an OPEN and 2)'s '62' for a DELETE FILE; an unsuccessful OPEN leaves the file as it was (§2023:14.9.27.4
/// GR25); a run unit's end is an implicit CLOSE of every open file (§2023:14.6.11 GR2), also after an abnormal end
/// (§2023:14.6.12), and what a killed process loses with its descriptors is the implementor's documented host fact
/// (docs/CONFORMANCE.md DOC-A.1-75).</para>
/// <para><b>The exception paths are the subject, not a corner of it</b> (MANDATORY-PRACTICES I11): every refused request
/// is run with a FILE STATUS item alone, with a USE declarative alone, with both and with neither (§2023:9.1.12; §2023:9.1.13.1:
/// a '6x' status is not a fatal class, so a request with no handler continues), and with a RETRY phrase that the
/// holder outlasts (§2023:14.7.9.3 GR4).</para>
/// <para><b>Why <c>Host=ReFS</c> (tier 0h):</b> this class is the process-boundary member of the family whose other two,
/// <see cref="RunUnitFileLockDriftTests"/> and <c>SidecarColumnLockHostDriftTests</c>, carry the same trait: the lock files a
/// holder publishes beside the physical file are removed by a holder's CLOSE, end or kill, and removal differs between this
/// host's ReFS and CI's NTFS (the unlink race); only a REAL holder's end, in another process, reaches that removal
/// the way a compiled program does.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class RunUnitProcessBoundaryTests : IClassFixture<RunUnitProcessBoundaryTests.CompiledPrograms>, IDisposable
{
    /// <summary>Compiles each COBOL program once per class and hands every test the same assembly. The back end is the one the command
    /// line selects without <c>--backend</c> (<see cref="BackendSelection"/>), so the class runs over each of them.</summary>
    public sealed class CompiledPrograms : IDisposable
    {
        private readonly string _root = ScratchDirectory.Create("pb2485-");
        private readonly Dictionary<string, string> _built = [];
        private readonly BackendId _backend =
            BackendSelection.Resolve(null, out string? problem) ?? throw new InvalidOperationException(problem);

        internal string Build(string name, string source, int edition = 2023)
        {
            lock (_built)
            {
                if (_built.TryGetValue(name, out string? dll)) return dll;
                string dir = Path.Combine(_root, name);
                Directory.CreateDirectory(dir);
                string src = Path.Combine(dir, name + ".cob");
                dll = Path.Combine(dir, name + ".dll");
                File.WriteAllText(src, source);
                var result = CompilerDriver.Compile(new CompilerDriver.Options(
                    src, EditionInfo.Of(edition), dll, SourceFormat: TestSourceFormat.Inline), Backends.Create(_backend));
                Assert.True(result.Success, $"{name} did not compile: {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
                _built[name] = dll;
                return dll;
            }
        }

        public void Dispose()
        {
            ScratchDirectory.Remove(_root);
        }
    }

    private readonly CompiledPrograms _programs;
    private readonly string _work = ScratchDirectory.Create("pb2485w-");

    public RunUnitProcessBoundaryTests(CompiledPrograms programs)
    {
        _programs = programs;
    }

    public void Dispose()
    {
        ScratchDirectory.Remove(_work);
    }

    private const string Seed = "SEEDSEED";
    private static readonly string[] EveryOpenMode = ["INPUT", "I-O", "EXTEND", "OUTPUT"];

    // ── The programs ────────────────────────────────────────────────────────────────────────────────────────────────

    private static string Cobol(params string[] lines) => string.Join("\n", lines) + "\n";

    /// <summary>The file's SELECT entry, its sentence ended by the period after its last clause. A SHARING WITH ALL OTHER
    /// entry carries LOCK MODE IS MANUAL beside it, which §2023:14.9.27.3 SR8 asks for when the OPEN has no sharing phrase.</summary>
    private static string[] SelectEntry(string file, string? sharing, bool fileStatus)
    {
        var entry = new List<string> { $"           SELECT F ASSIGN TO \"{file}\"", "               ORGANIZATION IS SEQUENTIAL" };
        if (sharing is not null) entry.Add($"               SHARING WITH {sharing}");
        if (sharing == "ALL OTHER") entry.Add("               LOCK MODE IS MANUAL");
        if (fileStatus) entry.Add("               FILE STATUS IS ST");
        entry[^1] += ".";
        return [.. entry];
    }

    /// <summary>The HOLDER: opens <paramref name="file"/> in <paramref name="sharing"/> and <paramref name="mode"/>, prints
    /// <c>HELD &lt;status&gt;</c>, then obeys one line from stdin — <c>CLOSE</c> gives the lock back with an explicit
    /// CLOSE and waits for a second line; <c>ABORT</c> ends the run unit abnormally (§2023:14.9.4.4 GR3: a call of a
    /// program that does not exist); anything else ends it normally with the file still open.</summary>
    private static string Holder(string id, string file, string sharing, string mode) => Cobol([
        "       IDENTIFICATION DIVISION.",
        $"       PROGRAM-ID. {id}.",
        "       ENVIRONMENT DIVISION.",
        "       INPUT-OUTPUT SECTION.",
        "       FILE-CONTROL.",
        .. SelectEntry(file, sharing, fileStatus: true),
        "       DATA DIVISION.",
        "       FILE SECTION.",
        "       FD F.",
        "       01 REC PIC X(8).",
        "       WORKING-STORAGE SECTION.",
        "       01 ST PIC XX.",
        "       01 CMD PIC X(8).",
        "       PROCEDURE DIVISION.",
        "       MAIN.",
        $"           OPEN {mode} F.",
        "           DISPLAY \"HELD \" ST.",
        "           ACCEPT CMD.",
        "           IF CMD = \"CLOSE\"",
        "               CLOSE F",
        "               DISPLAY \"CLOSED \" ST",
        "               ACCEPT CMD",
        "           END-IF.",
        "           IF CMD = \"ABORT\"",
        "               CALL \"NOSUCHPG\"",
        "           END-IF.",
        "           DISPLAY \"EXITING\".",
        "           STOP RUN."]);

    /// <summary>The second run unit. Its file connector carries a FILE STATUS item (<paramref name="fileStatus"/>) and
    /// a USE declarative with the file-sharing exception checked (<paramref name="declarative"/>) as asked, and its
    /// procedure division is <paramref name="body"/>.</summary>
    private static string Prober(string id, bool fileStatus, bool declarative, string[] body, string? sharing = null)
    {
        var lines = new List<string>();
        if (declarative) lines.Add("       >>TURN EC-I-O-FILE-SHARING CHECKING ON");
        lines.AddRange(
        [
            "       IDENTIFICATION DIVISION.",
            $"       PROGRAM-ID. {id}.",
            "       ENVIRONMENT DIVISION.",
            "       INPUT-OUTPUT SECTION.",
            "       FILE-CONTROL.",
            .. SelectEntry("shared.dat", sharing, fileStatus),
        ]);
        lines.AddRange(
        [
            "       DATA DIVISION.",
            "       FILE SECTION.",
            "       FD F.",
            "       01 REC PIC X(8).",
            "       WORKING-STORAGE SECTION.",
            "       01 ST PIC XX.",
            "       01 CMD PIC X(8).",
            "       PROCEDURE DIVISION.",
        ]);
        if (declarative)
            lines.AddRange(
            [
                "       DECLARATIVES.",
                "       D SECTION.",
                "           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.",
                "       D1.",
                "           DISPLAY \"DECL [\"",
                "               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS) \"]\".",
                "           DISPLAY \"FILE [\" FUNCTION EXCEPTION-FILE \"]\".",
                "       END DECLARATIVES.",
                "       MAIN SECTION.",
            ]);
        lines.Add("       M1.");
        lines.AddRange(body);
        lines.Add("           STOP RUN.");
        return Cobol([.. lines]);
    }

    /// <summary>One OPEN per mode: <c>&lt;mode&gt; &lt;status&gt;</c> is printed for each, and a file that opened is closed.</summary>
    private static string[] OpenEach(IEnumerable<string> modes, string retry = "") =>
        [.. modes.SelectMany(mode => new[]
        {
            $"           OPEN {mode} {retry}F.",
            $"           DISPLAY \"{mode} \" ST.",
            "           IF ST = \"00\" CLOSE F END-IF.",
        })];

    /// <summary>A PROGRAM-ID for a program named like its assembly: upper case, a hyphen where the name has an underscore.</summary>
    private static string Id(string name) => name.Replace('_', '-').ToUpperInvariant();

    private string Open(string name, IEnumerable<string>? modes = null, string retry = "") =>
        _programs.Build(name, Prober(Id(name), fileStatus: true, declarative: false, OpenEach(modes ?? EveryOpenMode, retry)));

    // ── The harness ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The holder most tests ask against: <c>SHARING WITH NO OTHER</c>, open for I-O.</summary>
    private string NoOtherHolder() =>
        _programs.Build("pb2485_holder_noother", Holder("PB2485HNO", "shared.dat", "NO OTHER", "I-O"));

    private string SharedFile =>Path.Combine(_work, "shared.dat");

    /// <summary>The held file's size, from its metadata: the holder's share mode refuses this process a read, but not
    /// this question, and an OPEN OUTPUT that got through would have truncated it to nothing.</summary>
    private long SharedFileLength() => new FileInfo(SharedFile).Length;

    private void SeedFile(string name) => File.WriteAllText(Path.Combine(_work, name), Seed);

    private ProcessStartInfo Dotnet(string dll) => new("dotnet", $"\"{dll}\"") { WorkingDirectory = _work };

    /// <summary>Start a holder and take its first line, <paramref name="expectedHeld"/>: a start the loaded host does not let
    /// print within the harness unit is retried once, serialized, by the observer's rule (<see cref="LiveProcess.StartExpecting"/>:
    /// a host at full load can keep a holder silent for the whole unit, where it answers in under
    /// half a second alone).</summary>
    private LiveProcess StartHolder(string dll, string expectedHeld = "HELD 00") => StartExpecting(dll, expectedHeld);

    /// <summary>Start <paramref name="dll"/> as a live run unit whose first stdout line is <paramref name="expected"/>.</summary>
    private LiveProcess StartExpecting(string dll, string expected)
    {
        var live = LiveProcess.StartExpecting(Dotnet(dll), out string? first);
        if (first == expected) return live;
        string stderr = live.Stderr;
        live.Dispose();
        throw new Xunit.Sdk.XunitException(
            $"{Path.GetFileName(dll)}'s first line was '{first ?? "(none: it ended)"}', not '{expected}'; stderr:{Environment.NewLine}{stderr}");
    }

    /// <summary>Run <paramref name="dll"/> as a second run unit to completion and return its stdout lines.</summary>
    private string[] Run(string dll)
    {
        var observed = ProcessObserver.ObserveOrThrow(Dotnet(dll));
        Assert.True(observed.ExitCode == 0, $"{Path.GetFileName(dll)} ended with exit code {observed.ExitCode}:\n{observed.Stderr}");
        return observed.Stdout.Split(["\r\n", "\n"], StringSplitOptions.RemoveEmptyEntries);
    }

    private static string[] Every(string status, IEnumerable<string>? modes = null) =>
        [.. (modes ?? EveryOpenMode).Select(mode => $"{mode} {status}")];

    // ── 1. The lock is held across the boundary and is given back by the holder's CLOSE ───────────────────────────────

    /// <summary>§2023:9.1.13.9 GR1a: another run unit holds the file in the sharing with no other mode, so EVERY open mode a
    /// second run unit asks for is '61' — and the file lock is removed by the holder's explicit CLOSE (§2023:9.1.15 GR3), after
    /// which the same four OPENs succeed while the holder is still alive: it is the CLOSE that gave the lock back, not
    /// the holder's end.</summary>
    [Fact]
    public void ARefusedOpenIsStatus61_AndTheHoldersCloseGivesTheLockBack_WhileTheHolderLives()
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string prober = Open("pb2485_open_each");
        using var holder = StartHolder(holderDll);

        Assert.Equal(Every("61"), Run(prober));
        Assert.Equal(Seed.Length, SharedFileLength());          // §2023:14.9.27.4 GR25: a refused OPEN OUTPUT truncated nothing

        holder.Send("CLOSE");
        Assert.Equal("CLOSED 00", holder.ExpectLine());
        Assert.False(holder.HasExited);
        Assert.Equal(Every("00"), Run(prober));
        Assert.Equal(string.Empty, File.ReadAllText(SharedFile));  // the permitted OPEN OUTPUT did truncate: the file really was open to it

        holder.Send("EXIT");
        Assert.Equal("EXITING", holder.ExpectLine());
        Assert.Equal(0, holder.WaitForExit());
    }

    /// <summary>The lock must not over-refuse: where Table 19 (§2023:14.9.27.4) prints <i>"Normal open"</i> a second process's OPEN
    /// is a success BESIDE a live holder, and where it prints <i>"Unsuccessful open"</i> it is '61' — read from the printed
    /// table for a holder in SHARING WITH ALL OTHER: an ALL OTHER request is normal for INPUT, I-O and EXTEND and
    /// unsuccessful for OUTPUT; a READ ONLY or NO OTHER request is unsuccessful for every mode against an I-O
    /// holder, and a READ ONLY request is normal for INPUT, I-O and EXTEND against an INPUT holder.</summary>
    [Fact]
    public void AnOpenThatTable19Permits_SucceedsBesideALiveHolderInAnotherProcess_AndOneItRefusesDoesNot()
    {
        SeedFile("shared.dat");
        string[] readModes = ["INPUT", "I-O", "EXTEND"];
        string Sharing(string name, string sharing, string[] modes) =>
            _programs.Build(name, Prober(Id(name), true, false, OpenEach(modes), sharing));

        string allOther = Sharing("pb2485_open_allother", "ALL OTHER", EveryOpenMode);
        string readOnly = Sharing("pb2485_open_readonly", "READ ONLY", readModes);
        string noOther = Sharing("pb2485_open_noother", "NO OTHER", readModes);

        using (var ioHolder = StartHolder(_programs.Build("pb2485_holder_allother_io",
                   Holder("PB2485HAO", "shared.dat", "ALL OTHER", "I-O"))))
        {
            Assert.Equal(["INPUT 00", "I-O 00", "EXTEND 00", "OUTPUT 61"], Run(allOther));
            Assert.Equal(Every("61", readModes), Run(readOnly));
            Assert.Equal(Every("61", readModes), Run(noOther));
            Assert.Equal(Seed.Length, SharedFileLength());
        }

        using var inputHolder = StartHolder(_programs.Build("pb2485_holder_allother_input",
            Holder("PB2485HAI", "shared.dat", "ALL OTHER", "INPUT")));
        Assert.Equal(Every("00", readModes), Run(readOnly));
    }

    /// <summary>One connector of <c>shared.dat</c> in an element of its own, SHARING WITH ALL OTHER, that opens or closes it as asked.</summary>
    private static string[] PathElement(string id, string label) =>
    [
        "       IDENTIFICATION DIVISION.",
        $"       PROGRAM-ID. {id}.",
        "       ENVIRONMENT DIVISION.",
        "       INPUT-OUTPUT SECTION.",
        "       FILE-CONTROL.",
        .. SelectEntry("shared.dat", "ALL OTHER", fileStatus: true),
        "       DATA DIVISION.",
        "       FILE SECTION.",
        "       FD F.",
        "       01 REC PIC X(8).",
        "       WORKING-STORAGE SECTION.",
        "       01 ST PIC XX.",
        "       LINKAGE SECTION.",
        "       01 ACT PIC X(5).",
        "       PROCEDURE DIVISION USING ACT.",
        "       P1.",
        "           IF ACT = \"CLOSE\"",
        "               CLOSE F",
        "           ELSE",
        "               OPEN I-O F",
        "               READ F",
        $"               DISPLAY \"{label} \" ST \" \" REC",
        "           END-IF.",
        "           GOBACK.",
        $"       END PROGRAM {id}.",
    ];

    /// <summary>§2014:9.1.14 p7: "Multiple paths of access may exist in the same runtime element, contained elements, separate runtime
    /// elements within the same run unit, or runtime elements in different run units." A COBOL-2014 program has two connectors of its own, one in
    /// a contained program and one in a separate program, all in the sharing with all other mode, and another process holds the file in that
    /// mode too: the five are open for I-O at one time and each of the program's reads the file's record. Each kind of path is one the
    /// sharing mode arbitrates (§2014:9.1.14 p5; '61', §2014:9.1.12.8 GR1b): the main program's request for exclusive access is refused while the
    /// path named is the only other one, and is a normal open once that path has closed.</summary>
    [Fact]
    public void EveryPathOfAccessOfA2014Program_IsOpenBesideTheOthers_AndIsArbitrated()
    {
        SeedFile("shared.dat");
        string[] ask =
        [
            "           OPEN I-O X.",
            "           IF SX = \"00\" CLOSE X END-IF.",
        ];
        string prober = _programs.Build("pb2485_paths_2014", Cobol(
        [
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PATHS14.",
            "       ENVIRONMENT DIVISION.",
            "       INPUT-OUTPUT SECTION.",
            "       FILE-CONTROL.",
            "           SELECT X ASSIGN TO \"shared.dat\"",
            "               SHARING WITH NO OTHER FILE STATUS IS SX.",
            "           SELECT A ASSIGN TO \"shared.dat\"",
            "               SHARING WITH ALL OTHER LOCK MODE IS MANUAL",
            "               FILE STATUS IS SA.",
            "           SELECT B ASSIGN TO \"shared.dat\"",
            "               SHARING WITH ALL OTHER LOCK MODE IS MANUAL",
            "               FILE STATUS IS SB.",
            "       DATA DIVISION.",
            "       FILE SECTION.",
            "       FD X.",
            "       01 X-REC PIC X(8).",
            "       FD A.",
            "       01 A-REC PIC X(8).",
            "       FD B.",
            "       01 B-REC PIC X(8).",
            "       WORKING-STORAGE SECTION.",
            "       01 SX PIC XX.",
            "       01 SA PIC XX.",
            "       01 SB PIC XX.",
            "       01 CMD PIC X(8).",
            "       01 OPEN-IT PIC X(5) VALUE \"OPEN\".",
            "       01 CLOSE-IT PIC X(5) VALUE \"CLOSE\".",
            "       PROCEDURE DIVISION.",
            "       M1.",
            .. ask,
            "           DISPLAY \"OTHER RUN UNIT HOLDS: \" SX.",
            "           OPEN I-O A.",
            "           READ A.",
            "           DISPLAY \"SAME ELEMENT \" SA \" \" A-REC.",
            "           OPEN I-O B.",
            "           READ B.",
            "           DISPLAY \"SAME ELEMENT \" SB \" \" B-REC.",
            "           CALL \"PATHSIN\" USING OPEN-IT.",
            "           CALL \"PATHSEP\" USING OPEN-IT.",
            "           ACCEPT CMD.",
            "           CLOSE B.",
            "           CALL \"PATHSIN\" USING CLOSE-IT.",
            "           CALL \"PATHSEP\" USING CLOSE-IT.",
            .. ask,
            "           DISPLAY \"SAME ELEMENT HOLDS: \" SX.",
            "           CLOSE A.",
            "           CALL \"PATHSIN\" USING OPEN-IT.",
            .. ask,
            "           DISPLAY \"CONTAINED HOLDS: \" SX.",
            "           CALL \"PATHSIN\" USING CLOSE-IT.",
            "           CALL \"PATHSEP\" USING OPEN-IT.",
            .. ask,
            "           DISPLAY \"SEPARATE HOLDS: \" SX.",
            "           CALL \"PATHSEP\" USING CLOSE-IT.",
            .. ask,
            "           DISPLAY \"NONE HOLDS: \" SX.",
            "           STOP RUN.",
            .. PathElement("PATHSIN", "CONTAINED"),
            "       END PROGRAM PATHS14.",
            .. PathElement("PATHSEP", "SEPARATE"),
        ]), edition: 2014);
        using var holder = StartHolder(_programs.Build("pb2485_paths_holder_2014", Holder("PATHSHLD", "shared.dat", "ALL OTHER", "I-O"), edition: 2014));
        using var paths = StartExpecting(prober, "OTHER RUN UNIT HOLDS: 61");
        foreach (string line in new[] { "SAME ELEMENT", "SAME ELEMENT", "CONTAINED", "SEPARATE" })
            Assert.Equal($"{line} 00 {Seed}", paths.ExpectLine());
        Assert.False(holder.HasExited);

        holder.Send("CLOSE");
        Assert.Equal("CLOSED 00", holder.ExpectLine());
        paths.Send("GO");
        Assert.Equal("SAME ELEMENT HOLDS: 61", paths.ExpectLine());
        Assert.Equal($"CONTAINED 00 {Seed}", paths.ExpectLine());
        Assert.Equal("CONTAINED HOLDS: 61", paths.ExpectLine());
        Assert.Equal($"SEPARATE 00 {Seed}", paths.ExpectLine());
        Assert.Equal("SEPARATE HOLDS: 61", paths.ExpectLine());
        Assert.Equal("NONE HOLDS: 00", paths.ExpectLine());
        paths.ExpectCleanExit();
    }

    // ── 2. The lock dies with its holder, however the holder ends ────────────────────────────────────────────────────

    /// <summary>§2023:14.6.11 GR2: the holder's run unit ends with the file still open, and the implicit CLOSE it runs gives the
    /// lock back — the very next OPEN of a second process is a success in every mode.</summary>
    [Fact]
    public void TheImplicitCloseAtTheEndOfTheHoldersRunUnitGivesTheLockBack()
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string prober = Open("pb2485_open_each");
        using var holder = StartHolder(holderDll);
        Assert.Equal(Every("61"), Run(prober));

        holder.Send("EXIT");
        Assert.Equal("EXITING", holder.ExpectLine());
        Assert.Equal(0, holder.WaitForExit());
        Assert.Equal(Every("00"), Run(prober));
    }

    /// <summary>§2023:14.6.12: the holder's run unit ends ABNORMALLY — a call of a program that does not exist, with no
    /// handler, is a fatal exception (§2023:14.9.4.4 GR3) — and the runtime performs the termination operations it can;
    /// the lock does not outlive the run unit.</summary>
    [Fact]
    public void AnAbnormalEndOfTheHoldersRunUnitGivesTheLockBack()
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string prober = Open("pb2485_open_each");
        using var holder = StartHolder(holderDll);
        Assert.Equal(Every("61"), Run(prober));

        holder.Send("ABORT");
        Assert.NotEqual(0, holder.WaitForExit());
        Assert.Contains("NOSUCHPG", holder.Stderr, StringComparison.Ordinal);
        Assert.Equal(Every("00"), Run(prober));
    }

    /// <summary>A holder that is KILLED runs no CLOSE and no run-unit termination at all, so only the operating system
    /// can give the lock back — the host fact DOC-A.1-75 documents (<i>"the lock ... dies with a run unit that
    /// terminates"</i>): an open-file-description lock or a handle goes with its process, and the macOS lock file's
    /// <c>flock</c> with its descriptor.</summary>
    [Fact]
    public void AKilledHoldersLockDiesWithItsProcess()
    {
        SeedFile("shared.dat");
        string holderDll = _programs.Build("pb2485_holder_readonly", Holder("PB2485HRO", "shared.dat", "READ ONLY", "EXTEND"));
        string prober = Open("pb2485_open_ro_each", modes: ["EXTEND", "I-O", "OUTPUT"]);
        using var holder = StartHolder(holderDll);

        // §2023:9.1.13.9 1) c) and e): the file is open in the sharing with read only mode by another file connector.
        Assert.Equal(Every("61", ["EXTEND", "I-O", "OUTPUT"]), Run(prober));
        Assert.Equal(Seed.Length, SharedFileLength());

        holder.Kill();
        Assert.Equal(Every("00", ["EXTEND", "I-O", "OUTPUT"]), Run(prober));
    }

    // ── 3. A descendant of a holder does not keep the lock alive ──────────────────────────────────────────────────────

    /// <summary>⛔ A CHILD PROCESS DOES NOT INHERIT THE LOCK (the <c>O_CLOEXEC</c> guard of <c>OfdRegionLocks.Open</c>, and
    /// a handle that is not inheritable on Windows). A run unit that starts a program — <c>CALL "SYSTEM"</c> in
    /// COBOL — does it with the file open; were the descriptor inherited, the child would hold the lock through the
    /// parent's CLOSE and §2023:9.1.15 p8's <i>"removed by an explicit or implicit CLOSE"</i> would be false for as long as
    /// the child lived. The holder here is this test process, a run unit in its own right through
    /// <see cref="FileRegistry"/>; the child is started FROM it while it holds, and outlives the CLOSE.</summary>
    [Fact]
    public void AChildStartedWhileTheLockIsHeld_DoesNotKeepItAfterTheClose()
    {
        SeedFile("shared.dat");
        SeedFile("child.dat");
        string childDll = _programs.Build("pb2485_holder_child", Holder("PB2485CHD", "child.dat", "NO OTHER", "INPUT"));
        string prober = Open("pb2485_open_each");

        var parent = new FileRegistry();
        parent.Registration.Register("A", SharedFile, recordWidth: 8, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
        parent.Sharing.RegisterSharing("A", FileSharing.NoOther, FileLockMode.Manual, multiple: false);
        try
        {
            parent.OpenStatic("A", FileOpenMode.IO);
            Assert.Equal(FileStatusCode.Success, parent.Status("A"));

            using var child = StartHolder(childDll);            // started with the lock held, and alive until the end of the test
            Assert.Equal(Every("61"), Run(prober));             // the lock held by THIS process binds the other one

            parent.Close("A");
            Assert.False(child.HasExited);
            Assert.Equal(Every("00"), Run(prober));             // ... and the child, still alive, is not holding it
        }
        finally { parent.CloseAll(); }
    }

    // ── 4. The refusal reaches the program's handlers as the standard says ───────────────────────────────────────────

    /// <summary>§2023:9.1.12 and §2023:9.1.13.1: the '61' is a file-sharing exception condition (EC-I-O-FILE-SHARING, §2023:9.1.13's
    /// '6'); a FILE STATUS item receives it, an applicable USE declarative runs, a '6x' status is not a fatal class — so
    /// with NEITHER handler the statement is simply unsuccessful and execution continues — and the declarative runs
    /// only for the refusal, never after the holder is gone.</summary>
    [Theory]
    [InlineData(true, false)]
    [InlineData(false, true)]
    [InlineData(true, true)]
    [InlineData(false, false)]
    public void ARefusedOpen_ReachesTheProgramsHandlers_WithAndWithoutAFileStatusAndADeclarative(bool fileStatus, bool declarative)
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string name = $"pb2485_handlers_{(fileStatus ? "fs" : "nofs")}_{(declarative ? "use" : "nouse")}";
        string prober = _programs.Build(name, Prober(Id(name), fileStatus, declarative,
        [
            "           OPEN INPUT F.",
            fileStatus ? "           DISPLAY \"OPEN \" ST." : "           DISPLAY \"OPEN CONTINUES\".",
            "           DISPLAY \"AFTER\".",
        ]));
        using var holder = StartHolder(holderDll);

        var expectedRefused = new List<string>();
        if (declarative) expectedRefused.AddRange(["DECL [EC-I-O-FILE-SHARING]", "FILE [61F]"]);
        expectedRefused.Add(fileStatus ? "OPEN 61" : "OPEN CONTINUES");
        expectedRefused.Add("AFTER");
        Assert.Equal(expectedRefused.ToArray(), Run(prober));

        holder.Kill();
        Assert.Equal(new[] { fileStatus ? "OPEN 00" : "OPEN CONTINUES", "AFTER" }, Run(prober));
    }

    // ── 5. DELETE FILE is refused the same way (§2023:9.1.13.9 GR2) ────────────────────────────────────────────────────────

    /// <summary>§2023:9.1.13.9 GR2: a DELETE FILE of a physical file another run unit holds is '62', through the ON EXCEPTION
    /// phrase, through the FILE STATUS item alone and through a USE declarative alone (the declarative runs only when
    /// the statement has no ON EXCEPTION phrase, §2023:9.1.13.1's EC-I-O paragraph); the file is still there; and once the
    /// holder is gone the same DELETE FILE is successful and the file is deleted.</summary>
    [Fact]
    public void ARefusedDeleteFileIsStatus62_ThroughEveryHandler_AndSucceedsOnceTheHolderIsGone()
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string onException = _programs.Build("pb2485_delete_onexception", Prober("PB2485DEL1", true, false,
        [
            "           DELETE FILE F",
            "               ON EXCEPTION DISPLAY \"DELEXC \" ST",
            "               NOT ON EXCEPTION DISPLAY \"DELOK \" ST",
            "           END-DELETE.",
        ]));
        string statusOnly = _programs.Build("pb2485_delete_status", Prober("PB2485DEL2", true, false,
        [
            "           DELETE FILE F.",
            "           DISPLAY \"DEL \" ST.",
        ]));
        string declarative = _programs.Build("pb2485_delete_declarative", Prober("PB2485DEL3", false, true,
        [
            "           DELETE FILE F.",
            "           DISPLAY \"AFTER\".",
        ]));
        using var holder = StartHolder(holderDll);

        Assert.Equal(["DELEXC 62"], Run(onException));
        Assert.Equal(["DEL 62"], Run(statusOnly));
        Assert.Equal(["DECL [EC-I-O-FILE-SHARING]", "FILE [62F]", "AFTER"], Run(declarative));
        Assert.Equal(Seed.Length, SharedFileLength());          // §2023:9.1.13.9 GR2: refused, so the file is still there, untouched

        holder.Kill();
        Assert.Equal(["DELOK 00"], Run(onException));
        Assert.False(File.Exists(SharedFile));
        SeedFile("shared.dat");
        Assert.Equal(["DEL 00"], Run(statusOnly));
        Assert.False(File.Exists(SharedFile));
    }

    /// <summary>§2023:9.1.12 and §2023:9.1.13.1 for the '62' (§2023:9.1.13.9 GR2) as for the '61' above: a DELETE FILE with NO ON EXCEPTION
    /// phrase reaches a FILE STATUS item alone, a USE declarative alone, both (the declarative runs and the item receives
    /// the status) and NEITHER — a '6x' status is not a fatal class, so with no handler at all the run unit continues
    /// with the file untouched; and once the holder is gone the same statement deletes the file.</summary>
    [Theory]
    [InlineData(true, false)]
    [InlineData(false, true)]
    [InlineData(true, true)]
    [InlineData(false, false)]
    public void ARefusedDeleteFile_ReachesTheProgramsHandlers_WithAndWithoutAFileStatusAndADeclarative(bool fileStatus, bool declarative)
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string name = $"pb2485_delhandlers_{(fileStatus ? "fs" : "nofs")}_{(declarative ? "use" : "nouse")}";
        string prober = _programs.Build(name, Prober(Id(name), fileStatus, declarative,
        [
            "           DELETE FILE F.",
            fileStatus ? "           DISPLAY \"DEL \" ST." : "           DISPLAY \"DEL CONTINUES\".",
            "           DISPLAY \"AFTER\".",
        ]));
        using var holder = StartHolder(holderDll);

        var expectedRefused = new List<string>();
        if (declarative) expectedRefused.AddRange(["DECL [EC-I-O-FILE-SHARING]", "FILE [62F]"]);
        expectedRefused.Add(fileStatus ? "DEL 62" : "DEL CONTINUES");
        expectedRefused.Add("AFTER");
        Assert.Equal(expectedRefused.ToArray(), Run(prober));
        Assert.Equal(Seed.Length, SharedFileLength());          // §2023:9.1.13.9 GR2: the file is still there, untouched

        holder.Kill();
        Assert.Equal(new[] { fileStatus ? "DEL 00" : "DEL CONTINUES", "AFTER" }, Run(prober));
        Assert.False(File.Exists(SharedFile));
    }

    // ── 6. RETRY (§2023:14.7.9.3) ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:14.7.9.3 GR4b: a RETRY phrase attempts the OPEN again, and when the holder outlasts every attempt
    /// <i>"the statement is unsuccessful, the appropriate value is placed in the I-O status"</i>: '61' for each mode, the
    /// file untouched — and after the holder's end the same RETRY OPENs succeed at once.</summary>
    [Fact]
    public void ARetryThatTheHolderOutlasts_IsStatus61_AndSucceedsOnceTheHolderIsGone()
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string prober = Open("pb2485_open_retry_each", retry: "RETRY 2 TIMES ");
        using var holder = StartHolder(holderDll);

        Assert.Equal(Every("61"), Run(prober));
        Assert.Equal(Seed.Length, SharedFileLength());

        holder.Kill();
        Assert.Equal(Every("00"), Run(prober));
    }

    /// <summary>§2023:14.7.9.3 GR4b for DELETE FILE: a RETRY phrase attempts the statement again, and a holder that outlasts
    /// every attempt leaves it unsuccessful with '62' (§2023:9.1.13.9 GR2) and the file untouched; after the holder's end the
    /// same RETRY statement deletes the file at once.</summary>
    [Fact]
    public void ADeleteFileRetryThatTheHolderOutlasts_IsStatus62_AndSucceedsOnceTheHolderIsGone()
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string prober = _programs.Build("pb2485_delete_retry", Prober("PB2485DELR", true, false,
        [
            "           DELETE FILE F RETRY 2 TIMES.",
            "           DISPLAY \"DELR \" ST.",
        ]));
        using var holder = StartHolder(holderDll);

        Assert.Equal(["DELR 62"], Run(prober));
        Assert.Equal(Seed.Length, SharedFileLength());

        holder.Kill();
        Assert.Equal(["DELR 00"], Run(prober));
        Assert.False(File.Exists(SharedFile));
    }

    /// <summary>§2023:14.7.9.3 3) and 4): <i>"If the FOREVER phrase is specified, the mass storage control system shall attempt
    /// to gain access to a locked resource until the input-output operation has been completed"</i>, and a permitted
    /// attempt makes the statement successful <i>"as if the file sharing ... conflict had never occurred"</i>. The second
    /// run unit asks while the holder holds and is released by the holder's CLOSE. ⚠ The prober prints <c>TRYING</c>
    /// before its OPEN and the holder is released only after that line, so the OPEN's first attempt is expected to
    /// meet the lock; a first attempt that came after the CLOSE would succeed at once, so this witness can pass for
    /// the wrong reason but can never fail for one — and §2023:14.7.9.3 GR4 is what makes '61' the wrong answer here.</summary>
    [Fact]
    public void ARetryForeverSucceedsOnceTheHolderClosesTheFile()
    {
        SeedFile("shared.dat");
        string holderDll = NoOtherHolder();
        string prober = _programs.Build("pb2485_open_forever", Prober("PB2485FOR", true, false,
        [
            "           DISPLAY \"TRYING\".",
            "           OPEN I-O RETRY FOREVER F.",
            "           DISPLAY \"OPEN \" ST.",
            "           IF ST = \"00\" CLOSE F END-IF.",
        ]));
        using var holder = StartHolder(holderDll);
        using var retrying = StartExpecting(prober, "TRYING");

        holder.Send("CLOSE");
        Assert.Equal("CLOSED 00", holder.ExpectLine());
        Assert.Equal("OPEN 00", retrying.ExpectLine());
        Assert.Equal(0, retrying.WaitForExit());
    }

    /// <summary>§2023:14.7.9.3 GR2 between two run units, on a file: <i>"During the timeout period, the mass storage control system shall
    /// attempt to gain access to the locked resource and complete the requested input-output operation"</i>. While the holder keeps the
    /// file, the OPEN ends unsuccessful with '61' (§2023:9.1.13.9 GR1) and the DELETE FILE with '62' (GR2), neither before its period has; once
    /// the holder closes the file within a period, the statement completes. No upper limit is asked of the time, which a loaded machine
    /// may stretch.</summary>
    [Fact]
    public void ARetryForSeconds_LastsItsPeriodWhileTheHolderHoldsTheFile_AndSucceedsOnceItIsClosed()
    {
        SeedFile("shared.dat");
        string prober = _programs.Build("pb2485_file_seconds", Prober("PB2485FSEC", true, false,
        [
            "           DISPLAY \"READY\".",
            "           ACCEPT CMD.",
            "           OPEN I-O RETRY FOR 1 SECONDS F.",
            "           DISPLAY \"OPEN \" ST.",
            "           ACCEPT CMD.",
            "           DELETE FILE F RETRY FOR 1 SECONDS.",
            "           DISPLAY \"DELETE \" ST.",
            "           DISPLAY \"TRYING\".",
            "           OPEN I-O RETRY FOR 600 SECONDS F.",
            "           DISPLAY \"OPEN \" ST.",
            "           CLOSE F.",
        ]));
        using var holder = StartHolder(NoOtherHolder());
        using var retrying = StartExpecting(prober, "READY");
        AssertLasts(retrying, "OPEN 61", TimeSpan.FromSeconds(1));
        AssertLasts(retrying, "DELETE 62", TimeSpan.FromSeconds(1));
        Assert.Equal("TRYING", retrying.ExpectLine());

        holder.Send("CLOSE");
        Assert.Equal("CLOSED 00", holder.ExpectLine());
        Assert.Equal("OPEN 00", retrying.ExpectLine());
        retrying.ExpectCleanExit();
    }

    /// <summary>The same rule on a record, for each organization: the READ WITH LOCK of a record another run unit has locked is '51'
    /// (§2023:9.1.13.8 GR1) when the holder outlasts the period, and '00' with the record once the holder unlocks it within one.</summary>
    [Theory]
    [InlineData("SEQUENTIAL")]
    [InlineData("RELATIVE")]
    [InlineData("INDEXED")]
    public void ARetryForSeconds_LastsItsPeriodWhileTheHolderHoldsTheRecord_AndReadsItOnceItIsUnlocked(string organization)
    {
        string holderDll = _programs.Build($"pb2485_rec_holder_{organization}", RecordProgram($"PB2485RH{organization[0]}", organization,
        [
            "           OPEN OUTPUT F.",
            "           MOVE \"KEY1DATA\" TO REC.",
            "           WRITE REC.",
            "           CLOSE F.",
            "           OPEN I-O F.",
            "           READ F WITH LOCK.",
            "           DISPLAY \"HELD \" ST.",
            "           ACCEPT CMD.",
            "           UNLOCK F.",
            "           DISPLAY \"UNLOCKED \" ST.",
            "           ACCEPT CMD.",
        ]));
        string prober = _programs.Build($"pb2485_rec_seconds_{organization}", RecordProgram($"PB2485RS{organization[0]}", organization,
        [
            "           OPEN I-O F.",
            "           DISPLAY \"READY\".",
            "           ACCEPT CMD.",
            "           MOVE \"KEY1\" TO REC-KEY.",
            "           READ F RETRY FOR 1 SECONDS WITH LOCK.",
            "           DISPLAY \"READ \" ST.",
            "           DISPLAY \"TRYING\".",
            "           READ F RETRY FOR 600 SECONDS WITH LOCK.",
            "           DISPLAY \"READ \" ST \" \" REC.",
        ]));
        using var holder = StartHolder(holderDll);
        using var retrying = StartExpecting(prober, "READY");
        AssertLasts(retrying, "READ 51", TimeSpan.FromSeconds(1));
        Assert.Equal("TRYING", retrying.ExpectLine());

        holder.Send("UNLOCK");
        Assert.Equal("UNLOCKED 00", holder.ExpectLine());
        Assert.Equal("READ 00 KEY1DATA", retrying.ExpectLine());
        retrying.ExpectCleanExit();
    }

    /// <summary>A holder that is killed gives nothing back itself. Its lock had gone from the first record to the second (§2023:12.4.5.9.4 GR6): the other
    /// run unit's READ WITH LOCK of the first is '00' and of the second '51' (§2023:9.1.13.8 GR1), and '00' once the holder's process is gone,
    /// with its handles and the locks on them (docs/CONFORMANCE.md DOC-A.1-75).</summary>
    [Theory]
    [InlineData("SEQUENTIAL")]
    [InlineData("RELATIVE")]
    [InlineData("INDEXED")]
    public void ARecordLockDiesWithItsKilledHolder(string organization)
    {
        string[] ReadBoth(string after) =>
        [
            .. new[] { 1, 2 }.SelectMany(n => new[]
            {
                $"           MOVE {n} TO RK. MOVE \"KEY{n}\" TO REC-KEY.",
                "           READ F WITH LOCK.",
                after,
            }),
        ];
        string holderDll = _programs.Build($"pb2485_rec_killed_{organization}", RecordProgram($"PB2485RK{organization[0]}", organization,
        [
            "           OPEN OUTPUT F.",
            "           MOVE \"KEY1DATA\" TO REC. WRITE REC.",
            "           MOVE 2 TO RK. MOVE \"KEY2DATA\" TO REC. WRITE REC.",
            "           CLOSE F.",
            "           OPEN I-O F.",
            .. ReadBoth("           IF ST NOT = \"00\" DISPLAY \"READ \" ST."),
            "           DISPLAY \"HELD \" ST.",
            "           ACCEPT CMD.",
        ]));
        string prober = _programs.Build($"pb2485_rec_both_{organization}", RecordProgram($"PB2485RB{organization[0]}", organization,
            ["           OPEN I-O F.", .. ReadBoth("           DISPLAY \"READ \" ST.")]));
        using var holder = StartHolder(holderDll);
        Assert.Equal(["READ 00", "READ 51"], Run(prober));

        holder.Kill();
        Assert.Equal(["READ 00", "READ 00"], Run(prober));
    }

    /// <summary>The program waits for a line before the statement and prints <paramref name="result"/> after it, so the time between the two is at
    /// least the statement's own.</summary>
    private static void AssertLasts(LiveProcess program, string result, TimeSpan atLeast)
    {
        long start = Stopwatch.GetTimestamp();
        program.Send("GO");
        Assert.Equal(result, program.ExpectLine());
        Assert.True(Stopwatch.GetElapsedTime(start) >= atLeast, $"{result} came before the timeout period ended");
    }

    /// <summary>A program over the shared file of <paramref name="organization"/> with manual record locks, a relative or indexed one read
    /// by the key of its one record.</summary>
    private static string RecordProgram(string id, string organization, string[] body) => Cobol(
    [
        "       IDENTIFICATION DIVISION.",
        $"       PROGRAM-ID. {id}.",
        "       ENVIRONMENT DIVISION.",
        "       INPUT-OUTPUT SECTION.",
        "       FILE-CONTROL.",
        $"           SELECT F ASSIGN TO \"rec.dat\" ORGANIZATION IS {organization}",
        .. organization switch
        {
            "RELATIVE" => new[] { "               ACCESS MODE IS RANDOM RELATIVE KEY IS RK" },
            "INDEXED" => ["               ACCESS MODE IS RANDOM RECORD KEY IS REC-KEY"],
            _ => [],
        },
        "               SHARING WITH ALL OTHER LOCK MODE IS MANUAL",
        "               FILE STATUS IS ST.",
        "       DATA DIVISION.",
        "       FILE SECTION.",
        "       FD F.",
        "       01 REC.",
        "          05 REC-KEY PIC X(4).",
        "          05 REC-DATA PIC X(4).",
        "       WORKING-STORAGE SECTION.",
        "       01 RK PIC 9 VALUE 1.",
        "       01 ST PIC XX.",
        "       01 CMD PIC X(8).",
        "       PROCEDURE DIVISION.",
        "       MAIN.",
        .. body,
        "           STOP RUN.",
    ]);

    // ── 7. RETRY in a COBOL-2002 and a COBOL-2014 program (§2002:14.6.8.2, §2014:14.7.8.2) ──────────────────────────────

    private delegate void Entry(ref string argument);

    /// <summary>§2002:14.6.8.2 GR1: "Arithmetic-expression-1 specifies the number of times after the initial failure that the MSCS shall attempt to gain access to the
    /// locked resource and complete the requested input-output operation", and an expression that is no integer "is rounded up to the next
    /// whole number"; GR4 a): a zero or negative one makes no further attempt. The compiled OPEN asks for a file this process holds
    /// through a registry of its own, another run unit to the program. The runtime waits one interval before each further attempt
    /// (docs/CONFORMANCE.md 2014-DOC-A.1-146), and the seam that reports the waits counts them. A holder that never lets go leaves '61'
    /// (§2002:9.1.12.8 GR1) after exactly <paramref name="attempts"/> of them, and one that lets go before the last attempt has it
    /// "complete the requested input-output operation", so the last attempt is really made.</summary>
    [Theory]
    [MemberData(nameof(RetryTimes))]
    public void TheRetryTimesOfA2002Program_AreTheFurtherAttempts_RoundedUp(string expression, int attempts) =>
        AssertFurtherAttempts("61", attempts, record: false, OpenWithRetry(2002, RetryId("RT", expression), $"RETRY {expression} TIMES "));

    /// <summary>The same rule in a COBOL-2014 program, §2014:14.7.8.2 GR1: "Arithmetic-expression-1 specifies the number of times after the initial
    /// failure that the mass storage control system shall attempt to gain access to the locked resource and complete the requested input-output
    /// operation. ... If arithmetic-expression-1 does not evaluate to an integer, the value of arithmetic-expression-1 is rounded up to the next whole
    /// number"; GR4 a) for zero and a negative value. The locked resource is a file (§2014:9.1.12.8 GR1, '61') for the OPEN and a record
    /// (§2014:9.1.12.7 GR1, '51') for the READ WITH LOCK of a file both run units share.</summary>
    [Theory]
    [MemberData(nameof(RetryTimes))]
    public void TheRetryTimesOfA2014Program_AreTheFurtherAttempts_RoundedUp_ForAFileAndForARecord(string expression, int attempts)
    {
        AssertFurtherAttempts("61", attempts, record: false, OpenWithRetry(2014, RetryId("RT", expression), $"RETRY {expression} TIMES "));
        AssertFurtherAttempts("51", attempts, record: true, ReadWithRetry(2014, RetryId("RR", expression), $"RETRY {expression} TIMES "));
    }

    /// <summary>An arithmetic-expression-1 and the further attempts it asks for.</summary>
    public static TheoryData<string, int> RetryTimes => new()
    {
        { "3", 3 },
        { "1.5", 2 },
        { "0.5", 1 },
        { "19.5", 20 },
        { "WS-N / 2", 3 },      // WS-N is 5: 2.5 rounds up
        { "WS-N - 3", 2 },
        { "WS-N - 5", 0 },      // GR4 a): zero
        { "WS-N - 6.5", 0 },    // GR4 a): negative
    };

    private static string RetryId(string prefix, string expression) => prefix + string.Concat(expression.Where(char.IsAsciiLetterOrDigit));

    /// <summary><paramref name="statement"/> meets a holder that never lets go: <paramref name="conflict"/> after exactly <paramref name="attempts"/>
    /// further attempts. A holder that lets go before the last of them has that attempt complete the statement.</summary>
    private void AssertFurtherAttempts(string conflict, int attempts, bool record, Entry statement)
    {
        Assert.Equal((conflict, attempts), AskWhileHeld(statement, releaseBeforeAttempt: null, record));
        if (attempts > 0) Assert.Equal(("00", attempts), AskWhileHeld(statement, releaseBeforeAttempt: attempts, record));
    }

    /// <summary>§2002:14.6.8.2 GR3: "If the FOREVER phrase is specified, the MSCS shall attempt to gain access to a locked resource until the input-output
    /// operation has been completed": the holder lets go before the fortieth further attempt, and that attempt completes the OPEN. GR4 a), the
    /// same holding met with no RETRY phrase: '61' with no further attempt. COBOL-2014 states the same rule (§2014:14.7.8.2 GR3: "until the
    /// input-output operation has been completed").</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void ARetryForever_AttemptsUntilTheOpenCompletes_AndNoRetryPhraseMakesNoFurtherAttempt(int edition)
    {
        Assert.Equal(("00", 40), AskWhileHeld(OpenWithRetry(edition, "RTFOREVER", "RETRY FOREVER "), releaseBeforeAttempt: 40));
        Assert.Equal(("61", 0), AskWhileHeld(OpenWithRetry(edition, "RTNONE", ""), releaseBeforeAttempt: null));
    }

    /// <summary>The two determinations §2002:14.6.8.2 asks of the implementor, in a COBOL-2002 program. GR1, the interval (docs/CONFORMANCE.md
    /// 2002-DOC-B.1-132, DOC-A.1-165): 100 milliseconds before each attempt against a holder outside the run unit, none against one inside it. GR2, the
    /// timeout period (2002-DOC-B.1-133, DOC-A.1-166): attempts at that interval and one at the period's end, a number of seconds with three
    /// fraction digits and the rest cut off, and a value far above the maximum meaningful one is the maximum and never a short period. GR4 a): none for
    /// a value that is not above zero. The seam reports the length of every wait, so no clock is read. In a COBOL-2014 program the two determinations are
    /// §2014:A.1 items 146 and 147 (§2014:14.7.8.2 GR1 and GR2), the same as COBOL-2023's.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public async Task TheRetryIntervalAndTheMaximumTimeOut_AreTheDocumentedOnes(int edition)
    {
        Assert.Equal(("61", 3), AskWhileHeld(OpenWithRetry(edition, "RTINTERVAL", "RETRY 3 TIMES "), releaseBeforeAttempt: null));
        Assert.Equal(("61", 300), AskWhileHeld(OpenWithRetry(edition, "RTSECONDS", "RETRY FOR 30 SECONDS "), releaseBeforeAttempt: null));
        Assert.Equal(("00", 300), AskWhileHeld(OpenWithRetry(edition, "RTSECONDS", "RETRY FOR 30 SECONDS "), releaseBeforeAttempt: 300));
        Assert.Equal(("51", 20), AskWhileHeld(ReadWithRetry(edition, "RTSECREC", "RETRY FOR 2 SECONDS "), releaseBeforeAttempt: null, record: true));
        Assert.Equal(("61", 0), AskWhileHeld(OpenWithRetry(edition, "RTSECZERO", "RETRY FOR WS-N - 5 SECONDS "), releaseBeforeAttempt: null));
        Assert.Equal(("61", 0), AskWhileHeld(OpenWithRetry(edition, "RTSECNEG", "RETRY FOR WS-N - 5.5 SECONDS "), releaseBeforeAttempt: null));
        Assert.Equal(("00", 900), AskWhileHeld(OpenWithRetry(edition, "RTSECMAX", "RETRY FOR 4294967297 SECONDS "), releaseBeforeAttempt: 900));

        var waits = new List<double>();
        Assert.Equal(("61", 3), AskWhileHeld(OpenWithRetry(edition, "RTSECFRAC", "RETRY FOR WS-N / 20.0001 SECONDS "), releaseBeforeAttempt: null, waits: waits));
        Assert.Equal([100, 100, 49], waits);   // 0.24999875 seconds is 0.249 in the temporary item

        // The holder is another file connector of the program itself: nothing waits, neither for the time nor for the count.
        foreach (var (id, retry) in new[] { ("RTOWNSEC", "RETRY FOR 30 SECONDS "), ("RTOWNTIMES", "RETRY 1000 TIMES ") })
        {
            SeedFile("shared.dat");
            string argument = SharedFile.PadRight(240);
            int ownWaits = 0;
            var open = OpenWithRetry(edition, id, retry, ownHolder: true);
            await Task.Run(() =>
            {
                RetryDiscipline.PauseObserver.Value = _ => ownWaits++;
                open(ref argument);
            });
            Assert.Equal(("61", 0), (argument.TrimEnd(), ownWaits));
        }
    }

    /// <summary>The host entry of a program of <paramref name="edition"/> that opens the file its argument names, I-O, with the <paramref name="retry"/> phrase, and
    /// returns the I-O status in the argument. With <paramref name="ownHolder"/> another file connector of the program holds the file first.</summary>
    private Entry OpenWithRetry(int edition, string id, string retry, bool ownHolder = false)
    {
        string dll = _programs.Build($"pb2485_{id}_{edition}", Cobol(
            "       IDENTIFICATION DIVISION.",
            $"       PROGRAM-ID. {id}.",
            "       ENVIRONMENT DIVISION.",
            "       INPUT-OUTPUT SECTION.",
            "       FILE-CONTROL.",
            "           SELECT F ASSIGN USING FNAME",
            "               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.",
            "           SELECT H ASSIGN USING FNAME",
            "               ORGANIZATION IS SEQUENTIAL SHARING WITH NO OTHER.",
            "       DATA DIVISION.",
            "       FILE SECTION.",
            "       FD F.",
            "       01 REC PIC X(8).",
            "       FD H.",
            "       01 H-REC PIC X(8).",
            "       WORKING-STORAGE SECTION.",
            "       01 WS-N PIC 9 VALUE 5.",
            "       01 ST PIC XX.",
            "       01 FNAME PIC X(240).",
            "       LINKAGE SECTION.",
            "       01 LG PIC X(240).",
            "       PROCEDURE DIVISION USING LG.",
            "       M1.",
            "           MOVE LG TO FNAME.",
            ownHolder ? "           OPEN I-O H." : "           CONTINUE.",
            $"           OPEN I-O {retry}F.",
            "           MOVE ST TO LG.",
            "           IF ST = \"00\" CLOSE F END-IF.",
            ownHolder ? "           CLOSE H." : "           CONTINUE.",
            "           GOBACK."), edition: edition);
        return HostEntryOf(dll, id);
    }

    /// <summary>The host entry of a program of <paramref name="edition"/> that opens the file its argument names, I-O in the sharing with all
    /// other mode, reads its first record WITH LOCK and the <paramref name="retry"/> phrase, and returns the READ's I-O status in the argument.</summary>
    private Entry ReadWithRetry(int edition, string id, string retry) =>
        HostEntryOf(_programs.Build($"pb2485_{id}_{edition}", Cobol(
            "       IDENTIFICATION DIVISION.",
            $"       PROGRAM-ID. {id}.",
            "       ENVIRONMENT DIVISION.",
            "       INPUT-OUTPUT SECTION.",
            "       FILE-CONTROL.",
            "           SELECT F ASSIGN USING FNAME",
            "               ORGANIZATION IS SEQUENTIAL SHARING WITH ALL OTHER",
            "               LOCK MODE IS MANUAL FILE STATUS IS ST.",
            "       DATA DIVISION.",
            "       FILE SECTION.",
            "       FD F.",
            "       01 REC PIC X(8).",
            "       WORKING-STORAGE SECTION.",
            "       01 WS-N PIC 9 VALUE 5.",
            "       01 ST PIC XX.",
            "       01 FNAME PIC X(240).",
            "       LINKAGE SECTION.",
            "       01 LG PIC X(240).",
            "       PROCEDURE DIVISION USING LG.",
            "       M1.",
            "           MOVE LG TO FNAME.",
            "           OPEN I-O F.",
            "           IF ST NOT = \"00\" MOVE \"OPEN\" TO LG GOBACK END-IF.",
            $"           READ F {retry}WITH LOCK.",
            "           MOVE ST TO LG.",
            "           CLOSE F.",
            "           GOBACK."), edition: edition), id);

    private static Entry HostEntryOf(string dll, string id) => ScratchDirectory.LoadAssembly(dll).GetTypes()
        .Single(t => t.Name == id && t.GetMethod("Call") is not null).GetMethod("Call")!.CreateDelegate<Entry>();

    /// <summary>Run <paramref name="statement"/> while a registry of this process, another run unit to it, holds the shared file in the sharing with no
    /// other mode, or with <paramref name="record"/> a lock on the shared file's one record in the sharing with all other mode; the holder closes the
    /// file before the program's further attempt <paramref name="releaseBeforeAttempt"/> (null: never). Returns the I-O status and the number
    /// of further attempts. <paramref name="waits"/> receives the milliseconds of each wait; without it every one is a whole interval.</summary>
    private (string Status, int Attempts) AskWhileHeld(Entry statement, int? releaseBeforeAttempt, bool record = false, List<double>? waits = null)
    {
        SeedFile("shared.dat");
        var holder = new FileRegistry();
        holder.Registration.Register("A", SharedFile, recordWidth: 8, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
        holder.Sharing.RegisterSharing("A", record ? FileSharing.AllOther : FileSharing.NoOther, record ? FileLockMode.Manual : FileLockMode.None, multiple: false);
        string argument = SharedFile.PadRight(240);
        int attempts = 0;
        try
        {
            holder.OpenStatic("A", FileOpenMode.IO);
            Assert.Equal(FileStatusCode.Success, holder.Status("A"));
            if (record) Assert.Equal(FileStatusCode.Success, FileHarness.ReadNext(holder, "A", out _, FileRecordLock.WithLock));
            // The run unit and the seam are both per async flow. The runaway guard ends a retry the holder's release did not.
            Task.Run(() =>
            {
                RetryDiscipline.PauseObserver.Value = interval =>
                {
                    if (waits is null) Assert.Equal(TimeSpan.FromMilliseconds(100), interval);   // docs/CONFORMANCE.md DOC-A.1-165
                    else waits.Add(interval.TotalMilliseconds);
                    if (++attempts == releaseBeforeAttempt) holder.Close("A");
                    if (attempts > 1000) throw new InvalidOperationException("the RETRY did not end");
                };
                statement(ref argument);
            }).GetAwaiter().GetResult();
        }
        finally { holder.CloseAll(); }
        return (argument.TrimEnd(), attempts);
    }

    /// <summary>§2002:14.8.47.3 GR15: "The RETRY phrase is used to control the behavior of the WRITE statement for files opened for file sharing for the case where
    /// resources needed to write a record are locked by another run unit. The I-O status is set in accordance with the rules in 14.6.8, RETRY phrase." The
    /// resource is the end of the shared file, where the holder's process has a record it has not committed (docs/CONFORMANCE.md
    /// DOC-A.1-152: a record a live transaction holds answers as a locked one). The COBOL-2002 program's WRITE is '51' with no RETRY phrase (§2002:14.6.8.2 GR4a) and
    /// '51' when the holder outlasts RETRY 2 TIMES (GR4 b); WRITE ... RETRY FOREVER (GR3) is '00' once the holder commits, "as if the file
    /// sharing or record operation conflict had never occurred", and the file has each run unit's record once. ⚠ The holder commits only after the
    /// program printed <c>TRYING</c>, before its last WRITE: a first attempt that came after the commit would succeed at once, so that WRITE can
    /// pass for the wrong reason but never fail for one. At COBOL-2014 the WRITE rule is §2014:14.9.47.3 GR16 ("resources needed to
    /// write a record are locked by another run unit"), which sends the status to §2014:14.7.8.2.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void AWriteRetry_WaitsForTheOtherRunUnitsRecord_AndIsStatus51WhenItOutlasts(int edition)
    {
        SeedFile("shared.dat");
        string holderDll = _programs.Build("pb2485_holder_commit", Cobol(
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PB2485HCM.",
            "       ENVIRONMENT DIVISION.",
            "       INPUT-OUTPUT SECTION.",
            "       FILE-CONTROL.",
            "           SELECT F ASSIGN TO \"shared.dat\" ORGANIZATION IS SEQUENTIAL",
            "               SHARING WITH ALL OTHER FILE STATUS IS ST.",
            "       I-O-CONTROL.",
            "           APPLY COMMIT ON F.",
            "       DATA DIVISION.",
            "       FILE SECTION.",
            "       FD F.",
            "       01 REC PIC X(8).",
            "       WORKING-STORAGE SECTION.",
            "       01 ST PIC XX.",
            "       01 CMD PIC X(8).",
            "       PROCEDURE DIVISION.",
            "       MAIN.",
            "           OPEN EXTEND F.",
            "           MOVE \"HOLDER--\" TO REC.",
            "           WRITE REC.",
            "           DISPLAY \"HELD \" ST.",
            "           ACCEPT CMD.",
            "           COMMIT.",
            "           DISPLAY \"COMMITTED\".",
            "           STOP RUN."));
        string writerDll = _programs.Build($"pb2485_write_retry_{edition}", Prober("PB2485WR2", fileStatus: true, declarative: false,
        [
            "           OPEN EXTEND F.",
            "           DISPLAY \"OPEN \" ST.",
            "           MOVE \"WRITER--\" TO REC.",
            "           WRITE REC.",
            "           DISPLAY \"WRITE \" ST.",
            "           WRITE REC RETRY 2 TIMES.",
            "           DISPLAY \"TIMES \" ST.",
            "           DISPLAY \"TRYING\".",
            "           WRITE REC RETRY FOREVER.",
            "           DISPLAY \"FOREVER \" ST.",
            "           CLOSE F.",
        ], sharing: "ALL OTHER"), edition: edition);
        using var holder = StartHolder(holderDll);
        using var writer = StartExpecting(writerDll, "OPEN 00");
        Assert.Equal("WRITE 51", writer.ExpectLine());
        Assert.Equal("TIMES 51", writer.ExpectLine());
        Assert.Equal("TRYING", writer.ExpectLine());

        holder.Send("COMMIT");
        Assert.Equal("COMMITTED", holder.ExpectLine());
        Assert.Equal("FOREVER 00", writer.ExpectLine());
        writer.ExpectCleanExit();
        holder.ExpectCleanExit();
        Assert.Equal(Seed + "HOLDER--WRITER--", File.ReadAllText(SharedFile));
    }
}
