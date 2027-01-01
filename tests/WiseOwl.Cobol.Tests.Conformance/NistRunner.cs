// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.KeyedFileText;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>What one NIST program's run produced: its REPORT (the CCVS print file, or stdout for a DISPLAY-only
/// program) on the acceptance basis, and EVERY OTHER thing the run wrote — see <see cref="NistOutputs"/>.</summary>
/// <param name="Ok">The program compiled and ran to a zero exit.</param>
/// <param name="Report">The report, normalized (<see cref="NistRunner.Normalize"/>).</param>
/// <param name="Detail">Compile/run diagnostics when <paramref name="Ok"/> is false, else the run's stderr.</param>
/// <param name="Written">Every file the program itself wrote besides its report, name → bytes, plus its stdout
/// beside a print file (<see cref="NistOutputs.StdoutName"/>). When the run EXITED NON-ZERO (the
/// abnormal termination a <c>TERMINATES</c> row declares) there is no report to separate out, so it holds EVERY
/// file the run wrote, the print file among them, and the stdout whenever it printed anything: the files an
/// abnormal end leaves are graded as fully as a normal end's (kb/Work PB3353).</param>
/// <param name="NonstandardUses">What <c>--strict</c> would refuse of the program (<see cref="Compiler.CompilerDriver.Result.NonstandardUses"/>); empty when it did not compile.</param>
internal sealed record NistRunResult(bool Ok, string Report, string Detail, IReadOnlyDictionary<string, byte[]> Written, IReadOnlyList<string> NonstandardUses);

/// <summary>Compiles a NIST CCVS program (with its X-card preprocessing) and runs it in an isolated temp directory,
/// predecessors of its chain first, collecting EVERYTHING it wrote.</summary>
internal static partial class NistRunner
{
    /// <summary>Compile and run <paramref name="testName"/>; a program with chain predecessors in
    /// <c>tests/nist/corpus.tsv</c> runs them (in order) in the same directory first, so the consumer's TF### input
    /// files exist — deterministic start-clean, zero cross-test coupling under xunit parallelism.</summary>
    public static NistRunResult Run(string testName)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Nist_");
        try
        {
            string src = TestRepo.Nist("programs", testName + ".cob");
            if (!File.Exists(src)) return Failed($"source not found: {src}");
            string dll = Path.Combine(dir, testName + ".dll");

            // The NIST run environment, tests/nist/run-environment.tsv, which scripts/guard-run-group.sh reads too:
            // external SWITCH-1 ON for the CCVS-85 switch programs, the pinned default locales and
            // this run directory as the MCS directory, for every predecessor and the program alike.
            var env = NistRunEnvironment.For(dir);

            // Chain predecessors: each producer compiles from its OWN .cob and runs in THIS directory so the
            // consumer's shared TF### input files exist. Chains are self-sufficient in an isolated dir — every
            // chain's first member re-creates its file via OPEN OUTPUT — so no order across chains exists to keep
            // (scripts/guard-run-group.sh runs the CLI leg by the same rule).
            if (CorpusManifest.Chains.TryGetValue(testName, out var predecessors))
                foreach (string p in predecessors)
                {
                    string pDll = Path.Combine(dir, p + ".dll");
                    var pResult = CompiledProgramCache.Compile(CorpusManifest.CompileOptions(p, pDll));
                    if (!pResult.Success)
                        return Failed($"[chain {p}] compile {pResult.Status}: {string.Join("\n", pResult.Diagnostics.Errors())}");
                    string pDat = TestRepo.Nist("data", p + ".dat");
                    var (pOk, _, pDetail) = CutRunner.Run(pDll, dir, File.Exists(pDat) ? pDat : null, env);
                    if (!pOk) return Failed($"[chain {p}] run exit non-zero: {pDetail}");
                }

            var result = CompiledProgramCache.Compile(CorpusManifest.CompileOptions(testName, dll));
            if (!result.Success)
                return Failed($"[compile] {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");

            // ⛔ WHAT THE PROGRAM WROTE IS WHAT CHANGED SINCE HERE. The snapshot is taken after every
            // compile and every predecessor, so the compiler's artefacts and a predecessor's files are never
            // mistaken for this program's output — and a shared TF### file the program REWRITES still is its.
            var before = NistOutputs.Snapshot(dir);
            string dat = TestRepo.Nist("data", testName + ".dat");
            var (runOk, stdout, runDetail) = CutRunner.Run(dll, dir, File.Exists(dat) ? dat : null, env);
            // ⛔ THE EXIT STATUS DECIDES BEFORE THE REPORT DOES: a run that did not exit zero is no match, however its
            // report reads; scripts/guard-verdict.sh#guard_output_verdict scores it the same way.
            if (!runOk)
            {
                // ⛔ A RUN THAT ENDS ABNORMALLY STILL LEAVES FILES (the requirement of kb/Work PB3353 that the
                // exception paths are covered as fully as the success paths). A TERMINATES row asserts the run unit's
                // end, and what the program had written by then — the closed files, the print file, the console output —
                // is what a regression that loses or corrupts a record at that end would change.
                var left = NistOutputs.Written(dir, before, reportName: null);
                NistOutputs.AddStdout(left, stdout);
                return new NistRunResult(false, "", $"[run] exit non-zero: {runDetail}", left, result.NonstandardUses());
            }

            // The CCVS report lands in the print file (assign target → <lowercased>.txt in the run dir); a
            // DISPLAY-only program produces no print file and its report is stdout. That is the WHOLE discovery
            // rule: the former "first *.txt in the directory" fallback guessed which file was the report, and the
            // answer is now never a guess — every file the program wrote is graded (NistOutputs.Grade).
            string reportName = testName.ToLowerInvariant() + ".txt";
            string printFile = Path.Combine(dir, reportName);
            bool hasPrintFile = File.Exists(printFile);
            string report = hasPrintFile ? File.ReadAllText(printFile) : stdout;

            var written = NistOutputs.Written(dir, before, reportName);
            if (hasPrintFile) NistOutputs.AddStdout(written, stdout);
            return new NistRunResult(true, Normalize(report), runDetail, written, result.NonstandardUses());
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static NistRunResult Failed(string detail) =>
        new(false, "", detail, new Dictionary<string, byte[]>(), []);

    /// <summary>The NIST acceptance basis: lines end at LF; every CR goes with the spaces before it; the spaces before a
    /// form feed go and the form feed stays; each line loses its trailing spaces; the COMPUTED= operand (a value some
    /// CCVS programs print that is not part of the pass/fail decision) is masked; trailing empty lines and the final
    /// line end go. Applied identically to the golden and the produced output. <c>scripts/guard-verdict.sh</c>'s
    /// <c>guard_normalize_into</c> is the same rule in the shell, and both are held to every case of
    /// <c>tests/nist/normalization-cases.json</c> (<see cref="NistWrittenFilesTests"/> this arm,
    /// <c>scripts/guard-verify.sh --self-test</c> that one).
    /// <para>⛔ THE SPACES BEFORE A CR ARE TRAILING SPACES OF AN OVERPRINT SEGMENT. A record sequential
    /// print stream writes each record whole, so an overprinted line reads <c>marker␠␠␠\rtext</c>; the spaces after
    /// <c>marker</c> strike nothing, exactly the trailing spaces the per-line strip drops from a line that is not
    /// overprinted, and the basis compares listing TEXT. A WRITE … ADVANCING 0 is an OVERPRINT written as a carriage
    /// return (docs/CONFORMANCE.md "ADVANCING 0"), and the NIST print programs (SQ101M, SQ207M) check
    /// that the overprinted line follows its marker on the same line, so a lone CR is dropped, never a line break.</para>
    /// <para>⛔ A FORM FEED IS A PAGE EJECT, NOT A LINE BREAK. The padding of the whole record before
    /// the page eject a WRITE … ADVANCING PAGE writes strikes nothing, as before a CR, so it goes; the form feed stays.
    /// <c>String.ReplaceLineEndings</c> is not used: it reads a form feed (and NEL, LS and PS) as a line end,
    /// so a runtime that wrote a line advance where a page eject is owed would compare equal here.</para></summary>
    public static string Normalize(string s)
    {
        string text = PageEjectPadding().Replace(OverprintPadding().Replace(s, ""), "\f");
        var lines = text.Split('\n').Select(line => ComputedOperand().Replace(line.TrimEnd(' '), "COMPUTED=  XXXXXXXXX"));
        return string.Join("\n", lines).TrimEnd('\n');
    }

    /// <summary>A CR and the spaces before it (<see cref="Normalize"/>; the shell's <c>s/ *\r//g</c>).</summary>
    [System.Text.RegularExpressions.GeneratedRegex(" *\r")]
    private static partial System.Text.RegularExpressions.Regex OverprintPadding();

    /// <summary>The spaces before a form feed (<see cref="Normalize"/>; the shell's <c>s/ *\f/\f/g</c>).</summary>
    [System.Text.RegularExpressions.GeneratedRegex(" +\f")]
    private static partial System.Text.RegularExpressions.Regex PageEjectPadding();

    /// <summary>The COMPUTED= operand (<see cref="Normalize"/>; the shell's <c>s/COMPUTED=  [0-9]*/…/</c>).</summary>
    [System.Text.RegularExpressions.GeneratedRegex("COMPUTED=  [0-9]*")]
    private static partial System.Text.RegularExpressions.Regex ComputedOperand();
}

/// <summary>
/// ⛔ THE EVIDENCE BASE OF THE NIST DIFFERENTIAL IS EVERYTHING A PROGRAM WRITES, NOT ONE FILE OF IT.
/// <para>Reading exactly ONE string per program (the print file, else the first <c>*.txt</c>, else
/// stdout) and deleting the run directory would leave a CCVS program's SECOND file — RW104A's report
/// to <c>xxxxx049.txt</c>, a SORT/MERGE or sequential/relative/indexed file's contents, the console output beside a
/// print file — neither read nor kept, and RW104A could lose a report field's COLUMN under <c>--permissive</c>
/// while <c>rw104a.txt</c> stayed byte-identical to its golden.</para>
/// <para>So the files a run WROTE (created or modified since just before the program ran — the compiler's artefacts
/// and a chain predecessor's files predate that point) are each compared BYTE-FOR-BYTE (<see cref="Canonical"/>: a
/// text file's host newline aside) with <c>tests/nist/valid-files/&lt;TEST&gt;/&lt;file&gt;</c>, a relative or
/// indexed file as the text of what it holds (<see cref="KeyedFile.TextOf"/>), and the two sets must
/// be EQUAL: a file written with no golden is red (capture it), and a golden the program does not write is red.
/// The next program that writes a second file is graded with no change here. <c>scripts/guard-verdict.sh</c>
/// (<c>guard_files_apply</c>) is the shell guard's arm of the same rule, so CI's NIST leg grades the same files.</para>
/// <para>THE BYTES OF A RELATIVE OR INDEXED FILE ARE NOT THE SAME IN EVERY RUN: its log is in the file, and the moment
/// at which the host has made a checkpoint durable decides which pages the next changes take. What the file holds is the
/// same, so its golden is a text with the file's attributes, every record by the prime key or the record number, and
/// the order of the records by each alternate key; the same text says so when a page of the file has two owners or none.</para>
/// <para>The expected bytes of the other files are the program's own output — the size and layout of records on the storage medium
/// are the implementor's (ISO §2023:13.18.43.4 GR2: "The size of records on physical storage media may be different due
/// to control information required by the operating environment"), so these goldens pin Wise Owl COBOL's behavior,
/// not the standard's: a deliberate format change re-captures them
/// (<see cref="UpdateVariable"/>=1, then review <c>git diff tests/nist/valid-files</c>). The standard-defined
/// content of those files — what each record holds — is what the CCVS program itself reads back and reports in its
/// print file, which stays the authority on correctness.</para>
/// </summary>
internal static class NistOutputs
{
    /// <summary>The name a program's console output carries among its written files: beside a print file, and after an
    /// abnormal end (no report is separated out, so a TERMINATES program that only DISPLAYed has one too). A run
    /// that ended normally and wrote no print file has its console output as the report instead. Parentheses cannot
    /// begin a file name a COBOL ASSIGN produces.</summary>
    internal const string StdoutName = "(stdout)";

    /// <summary>Set to <c>1</c> to re-capture the goldens instead of grading against them
    /// (<c>WISEOWL_COBOL_UPDATE_NIST_FILES=1 dotnet test … --filter NistDifferentialTests</c>), exactly as
    /// <c>WISEOWL_COBOL_UPDATE_SNAPSHOTS</c> does for the characterization snapshots.</summary>
    internal const string UpdateVariable = "WISEOWL_COBOL_UPDATE_NIST_FILES";

    internal static bool UpdateRequested => Environment.GetEnvironmentVariable(UpdateVariable) == "1";

    /// <summary>The goldens' root: one directory per program, one file per written file.</summary>
    internal static string GoldenRoot => TestRepo.Nist("valid-files");

    /// <summary>The directory holding <paramref name="testName"/>'s written-file goldens.</summary>
    internal static string GoldenDir(string testName) => Path.Combine(GoldenRoot, testName);

    /// <summary>name → last-write time of every file in <paramref name="dir"/> now.</summary>
    internal static IReadOnlyDictionary<string, long> Snapshot(string dir) =>
        new DirectoryInfo(dir).EnumerateFiles()
            .ToDictionary(f => f.Name, f => f.LastWriteTimeUtc.Ticks, StringComparer.Ordinal);

    /// <summary>The files <paramref name="dir"/> holds that were created or modified since
    /// <paramref name="before"/>, except the program's report file <paramref name="reportName"/> (graded as the
    /// report; <see langword="null"/> when the run has no report to separate out, as after an abnormal end):
    /// name → bytes, those of a relative or indexed file's text (<see cref="KeyedFile.TextOf"/>) for such a file.</summary>
    internal static SortedDictionary<string, byte[]> Written(string dir, IReadOnlyDictionary<string, long> before, string? reportName)
    {
        var written = new SortedDictionary<string, byte[]>(StringComparer.Ordinal);
        foreach (var f in new DirectoryInfo(dir).EnumerateFiles())
        {
            if (reportName is not null && string.Equals(f.Name, reportName, StringComparison.Ordinal)) continue;
            if (before.TryGetValue(f.Name, out long ticks) && ticks == f.LastWriteTimeUtc.Ticks) continue;
            written[f.Name] = KeyedFile.TextOf(f.FullName) is { } text ? Encoding.ASCII.GetBytes(text) : File.ReadAllBytes(f.FullName);
        }
        return written;
    }

    /// <summary>Add the program's console output to <paramref name="written"/> as <see cref="StdoutName"/> when it
    /// printed anything on the acceptance basis (<see cref="NistRunner.Normalize"/>): a stdout of only blanks and newlines
    /// printed nothing, is no written file and needs no golden. The caller decides whether the console
    /// is a file to grade: beside a print file it is, and after an abnormal end (no report) it is; a DISPLAY-only
    /// program's console output IS its report and never comes through here.</summary>
    internal static void AddStdout(IDictionary<string, byte[]> written, string stdout)
    {
        if (NistRunner.Normalize(stdout).Length > 0) written[StdoutName] = Encoding.UTF8.GetBytes(stdout);
    }

    /// <summary>True for a file that holds only TEXT: horizontal tab, line feed, form feed, carriage return and the
    /// printable ASCII characters. Anything else (a NUL, a binary field) is a binary file.</summary>
    internal static bool IsText(ReadOnlySpan<byte> bytes)
    {
        foreach (byte b in bytes)
            if (b is not (9 or 10 or 12 or 13) && (b < 32 || b > 126)) return false;
        return true;
    }

    /// <summary>The form two files are compared in. A line sequential file ends each record with the HOST's newline
    /// — CR LF on Windows, LF on Linux (docs/CONFORMANCE.md DOC-A.1-114; ISO §2023:12.4.5.10.3 GR2: "an implementor-defined
    /// line delimiter") — so a TEXT file is compared with each CR LF taken as LF, and the goldens hold that form
    /// (they read the same on both hosts). A CR not followed by LF is record data and stays. A binary file is
    /// compared as written: a record file's bytes do not depend on the host, so a newline translation there is a
    /// defect this must see. <c>scripts/guard-verdict.sh</c> (<c>guard_canonical_into</c>) is the same rule. A relative or
    /// indexed file is not compared as written but as its text (<see cref="Written"/>).</summary>
    internal static byte[] Canonical(byte[] bytes)
    {
        if (!IsText(bytes) || Array.IndexOf(bytes, (byte)'\r') < 0) return bytes;
        var canonical = new List<byte>(bytes.Length);
        for (int i = 0; i < bytes.Length; i++)
            if (!(bytes[i] == '\r' && i + 1 < bytes.Length && bytes[i + 1] == '\n')) canonical.Add(bytes[i]);
        return canonical.ToArray();
    }

    /// <summary>The form the file called <paramref name="name"/> is compared in: the console output
    /// (<see cref="StdoutName"/>) on the acceptance basis (<see cref="NistRunner.Normalize"/>, as the shell arm compares it:
    /// a console's line ends are the host's), every other file in its <see cref="Canonical"/> form.</summary>
    internal static byte[] Comparable(string name, byte[] bytes) =>
        name == StdoutName ? Encoding.UTF8.GetBytes(NistRunner.Normalize(Encoding.UTF8.GetString(bytes))) : Canonical(bytes);

    /// <summary>Compare what a program wrote with its goldens in <paramref name="goldenDir"/>; every problem, empty
    /// when the two sets are equal and every file is identical in its <see cref="Comparable"/> form (the console on
    /// the acceptance basis, every other file in its <see cref="Canonical"/> form).</summary>
    internal static IReadOnlyList<string> Grade(IReadOnlyDictionary<string, byte[]> written, string goldenDir)
    {
        var problems = new List<string>();
        var goldens = Directory.Exists(goldenDir)
            ? Directory.EnumerateFiles(goldenDir).Select(p => Path.GetFileName(p)!).ToHashSet(StringComparer.Ordinal)
            : [];
        foreach (var (name, got) in written.OrderBy(kv => kv.Key, StringComparer.Ordinal))
        {
            if (!goldens.Contains(name))
            {
                problems.Add($"{name}: the program wrote it ({got.Length} bytes) and it has no golden in {goldenDir} — " +
                             $"review it and capture it ({UpdateVariable}=1)");
                continue;
            }
            byte[] want = Comparable(name, File.ReadAllBytes(Path.Combine(goldenDir, name)));
            byte[] have = Comparable(name, got);
            int at = FirstDifference(want, have);
            if (at >= 0)
                problems.Add($"{name}: differs from its golden at byte {at} (golden {want.Length} bytes, written {have.Length} bytes)");
        }
        foreach (string name in goldens.Order(StringComparer.Ordinal))
            if (!written.ContainsKey(name))
                problems.Add($"{name}: it has a golden in {goldenDir} but the program did not write it");
        return problems;
    }

    /// <summary>The offset of the first byte at which the two differ (the shorter's length when one is a prefix of the
    /// other), or −1 when they are identical.</summary>
    internal static int FirstDifference(ReadOnlySpan<byte> a, ReadOnlySpan<byte> b)
    {
        int n = Math.Min(a.Length, b.Length);
        for (int i = 0; i < n; i++)
            if (a[i] != b[i]) return i;
        return a.Length == b.Length ? -1 : n;
    }

    /// <summary>Replace the goldens in <paramref name="dir"/> with <paramref name="written"/> (the update mode):
    /// stale goldens go, a program that wrote nothing leaves no directory.</summary>
    internal static void Capture(string dir, IReadOnlyDictionary<string, byte[]> written)
    {
        ScratchDirectory.Remove(dir);
        if (written.Count == 0) return;
        Directory.CreateDirectory(dir);
        foreach (var (name, bytes) in written) File.WriteAllBytes(Path.Combine(dir, name), Canonical(bytes));
    }
}
