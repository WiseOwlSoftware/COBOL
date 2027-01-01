// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.CommitOverManyFilesTests;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A file of a COMMIT over several files whose run unit died asks the log of another file what was decided, while living programs commit to that other file. No answered COMMIT is lost by it, and
/// none is in one file and not in the other (§2023:14.9.7.4 GR3, §2023:9.1.18.1). And a COMMIT is told as successful only when it is in its files.
/// </summary>
public sealed class CommitAnswersTests
{
    /// <summary>The bytes of a record that is longer than what goes to a log in one write.</summary>
    private const int Long = 1_200_000;

    /// <summary>Two empty files in the order of their log locks: the first one's log decides a COMMIT over both.</summary>
    private static string[] FirstAndOther(string directory) => [.. Files(directory, 2).OrderBy(f => LogLockPlace.Of(SidecarLockFiles.LockDirectoryOf(f)))];

    private static bool IsOfTheLogOf(string file, string operation) => operation.EndsWith(Path.GetFileName(LogOf(file)), StringComparison.Ordinal);

    private static string LogOf(string file) => Directory.GetFiles(SidecarLockFiles.LockDirectoryOf(file), "log-*").Single();

    /// <summary>A run unit writes a record of 'a' to both files and dies in its COMMIT, decided, before the other file's log says so.</summary>
    private static void DieBeforeTheOtherKnows(string[] files)
    {
        var medium = new FaultHostMedium();
        bool isDecided = false;
        medium.WhenOperated = operation =>
        {
            if (operation.StartsWith("sync log-", StringComparison.Ordinal)) isDecided = IsOfTheLogOf(files[0], operation);
            if (!isDecided || !operation.StartsWith("write log-", StringComparison.Ordinal) || !IsOfTheLogOf(files[1], operation)) return;
            medium.Kill();
            throw new FaultHostMedium.Death();
        };
        var dies = RunUnit(static _ => false, Long, files, medium);
        OpenAll(dies, 2);
        WriteLong(dies, 0, 'a');
        WriteLong(dies, 1, 'a');
        Assert.Throws<FaultHostMedium.Death>(() => dies.Transactions.Commit());
        Assert.Equal(0, new FileInfo(files[1]).Length);
    }

    /// <summary>What a file holds, whoever has it open.</summary>
    private static string Text(string file) => Encoding.Latin1.GetString(CompilationInputs.ReadShared(file));

    private static void OpenAndClose(string file)
    {
        var visitor = RunUnit(static _ => false, Long, [file]);
        visitor.OpenStatic(Name(0), FileOpenMode.Input);
        Assert.Equal("00", visitor.Status(Name(0)));
        visitor.CloseAll();
    }

    private static void WriteLong(FileRegistry registry, int file, char of) =>
        Assert.Equal("00", registry.WriteShared(Name(file), TransferRecord.Undivided(new string(of, Long)), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));

    /// <summary>A living program is in the middle of its section in the first file's log when the other file is opened. What stands at the end of that log is the living program's: the OPEN
    /// takes the decision that is there before it, and nothing away.</summary>
    [Fact]
    public void An_open_that_asks_for_a_decision_leaves_the_commit_of_a_living_program_alone() => InADirectory(directory =>
    {
        string[] files = FirstAndOther(directory);
        bool hasAsked = false;
        long before = long.MaxValue - Long;
        var medium = new FaultHostMedium
        {
            BeforeOperation = operation =>
            {
                if (hasAsked || !operation.StartsWith("write log-", StringComparison.Ordinal) || new FileInfo(LogOf(files[0])).Length < before + Long) return;
                hasAsked = true;   // the section is in the log in part
                OpenAndClose(files[1]);
                Assert.Equal($"a: {Long}", Show(files[1]));
            },
        };
        var lives = RunUnit(static _ => false, Long, [files[0]], medium);
        OpenAll(lives, 1);
        DieBeforeTheOtherKnows(files);
        foreach (char record in "xyz") WriteLong(lives, 0, record);
        before = new FileInfo(LogOf(files[0])).Length;
        Assert.Null(lives.Transactions.Commit());
        Assert.True(hasAsked, "the section was written at once");
        lives.CloseAll();
        Assert.Equal($"a: {Long}, x: {Long}, y: {Long}, z: {Long}", Show(files[0]));
        Assert.Equal($"a: {Long}", Show(files[1]));
    });

    private static string Show(string file) => string.Join(", ", Text(file).GroupBy(static c => c).Select(static g => $"{g.Key}: {g.Count()}"));

    /// <summary>The program died in the middle of the section that was to decide. The torn end of the log is its own, and the other file stays as it was.</summary>
    [Fact]
    public void A_commit_that_died_before_its_decision_is_in_no_file() => InADirectory(directory =>
    {
        string[] files = FirstAndOther(directory);
        var medium = new FaultHostMedium();
        medium.WhenOperated = operation =>
        {
            if (!operation.StartsWith("write log-", StringComparison.Ordinal) || LogOf(files[0]) is var log && (operation != $"write {Path.GetFileName(log)}" || new FileInfo(log).Length < Long)) return;
            medium.Kill();
            throw new FaultHostMedium.Death();
        };
        var dies = RunUnit(static _ => false, Long, files, medium);
        OpenAll(dies, 2);
        foreach (char record in "pqr") WriteLong(dies, 0, record);
        WriteLong(dies, 1, 's');
        Assert.Throws<FaultHostMedium.Death>(() => dies.Transactions.Commit());
        OpenAndClose(files[1]);
        Assert.Equal(0, new FileInfo(files[1]).Length);
        OpenAndClose(files[0]);
        Assert.Equal(0, new FileInfo(files[0]).Length);
    });

    /// <summary>A program outside the runtime cuts the decided section off the log before its changes are in the file, and the host refuses the first write to the file, so that the run unit asks the
    /// log again. The COMMIT is not told as successful.</summary>
    [Theory]
    [InlineData(1, false)]
    [InlineData(1, true)]
    [InlineData(2, false)]
    [InlineData(2, true)]
    public void A_commit_that_its_log_has_lost_is_unsuccessful(int count, bool isRefusedToo) => InADirectory(directory =>
    {
        string[] files = [.. FirstAndOther(directory).Take(count)];
        string log = "";
        bool isDecided = false, isCut = false;
        var medium = new FaultHostMedium();
        medium.WhenOperated = operation =>
        {
            if (log.Length == 0 && operation.StartsWith("write log-", StringComparison.Ordinal) && LogOf(files[0]) is var found && operation.EndsWith(Path.GetFileName(found), StringComparison.Ordinal)) log = found;
            if (isCut || log.Length == 0) return;
            if (!isDecided)
            {
                isDecided = operation == $"sync {Path.GetFileName(log)}";
                return;
            }
            isCut = true;   // at the next operation after the sync that decides
            using (var file = new FileStream(log, FileMode.Open, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete)) file.SetLength(70);
            if (isRefusedToo) throw new IOException("refused once");
        };
        var registry = RunUnit(static _ => false, recordWidth: 2, files, medium);
        OpenAll(registry, count);
        for (int i = 0; i < count; i++) Write(registry, i);
        string? told = registry.Transactions.Commit(out bool mayBeInTheFile);
        Assert.True(isCut);
        Assert.True(mayBeInTheFile);
        string there = Text(files[0]);
        Assert.True(told is not null || there == "ab", $"the COMMIT was told as successful, and the file has '{there}'");
        if (told is not null) Assert.Equal("30", registry.Status(told));
        if (isRefusedToo) Assert.Equal(Name(0), told);
        if (count == 2) Assert.Equal("ab", Text(files[1]));
        registry.CloseAll();
    });

    /// <summary>The host refuses to have a decided COMMIT carried out, and the run unit gives the log to others meanwhile. Another program carries it out, and adds so much that the log would be begun
    /// anew. The run unit of the COMMIT still learns that it was carried out.</summary>
    [Fact]
    public void A_commit_that_another_program_has_carried_out_is_successful() => InADirectory(directory =>
    {
        string file = Files(directory, 1)[0];
        int refusals = 2;
        var medium = new FaultHostMedium { BeforeOperation = operation => { if (refusals > 0 && operation == $"write {Path.GetFileName(file)}" && refusals-- > 0) throw new IOException("refused"); } };
        var owes = RunUnit(static _ => false, Long, [file], medium);
        OpenAll(owes, 1);
        WriteLong(owes, 0, 'o');
        Assert.Equal(Name(0), owes.Transactions.Commit(out bool isDecided));
        Assert.True(isDecided);
        string log = LogOf(file);
        var other = RunUnit(static _ => false, Long, [file]);
        OpenAll(other, 1);
        for (int commit = 0; commit < 3; commit++) CommitLong(8);
        Assert.True(new FileInfo(log).Length > 24L * Long, "the log was begun anew while a COMMIT in it was owed");
        Assert.Null(owes.Transactions.Commit());
        Assert.Equal(25L * Long, new FileInfo(file).Length);
        for (int commit = 0; commit < 2; commit++) CommitLong(1);
        Assert.InRange(new FileInfo(log).Length, 1, 4L * Long);   // nobody is owed an answer any more
        owes.CloseAll();
        other.CloseAll();
        Assert.Equal(27L * Long, new FileInfo(file).Length);

        void CommitLong(int records)
        {
            for (int i = 0; i < records; i++) WriteLong(other, 0, 'p');
            Assert.Null(other.Transactions.Commit());
        }
    });

    /// <summary>The host refuses to make the decision durable for the one who asks. It is not acted on, and nobody takes the transaction for not committed: the file is not opened ('30'). Who asks
    /// later has the log written again, which needs its lock: while a living program has that, the file is not opened either, and nobody waits.</summary>
    [Fact]
    public void A_decision_that_cannot_be_made_durable_is_not_acted_on() => InADirectory(directory =>
    {
        string[] files = FirstAndOther(directory);
        DieBeforeTheOtherKnows(files);
        string log = Path.GetFileName(LogOf(files[0]));
        var medium = new FaultHostMedium { BeforeOperation = operation => { if (operation == $"sync {log}") throw new IOException("refused"); } };
        Assert.Equal("30", Open(RunUnit(static _ => false, Long, [files[1]], medium)));
        using (var lives = new LogLocks(HostMedium.Production))
        {
            Assert.True(lives.Take(SidecarLockFiles.LockDirectoryOf(files[0]), makes: false));
            Assert.Equal("30", Open(RunUnit(static _ => false, Long, [files[1]])));
        }
        Assert.Equal(0, new FileInfo(files[1]).Length);
        OpenAndClose(files[1]);
        OpenAndClose(files[0]);
        Assert.Equal([$"a: {Long}", $"a: {Long}"], files.Select(Show));

        static string Open(FileRegistry registry)
        {
            registry.OpenStatic(Name(0), FileOpenMode.Input);
            string status = registry.Status(Name(0));
            registry.CloseAll();
            return status;
        }
    });

    /// <summary>A file that the transaction created is one file by every name that leads to it. Its COMMIT has all its records once, in the order of the WRITEs, and waits for nothing that the run unit
    /// itself holds.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_created_file_is_one_file_by_its_name_and_by_a_link_to_it(bool byTheLinkFirst) => InADirectory(directory =>
    {
        string file = Path.Combine(Directory.CreateDirectory(Path.Combine(directory, "sub")).FullName, "f.dat"), link = Path.Combine(directory, "link.dat");
        File.CreateSymbolicLink(link, file);
        var registry = RunUnit(byTheLinkFirst ? [link, file] : [file, link]);
        registry.OpenStatic(Name(0), FileOpenMode.Output);
        Assert.Equal("00", registry.Status(Name(0)));
        Write(registry, 0);
        registry.OpenStatic(Name(1), FileOpenMode.Extend);
        Assert.Equal("00", registry.Status(Name(1)));
        Assert.Equal("00", registry.WriteShared(Name(1), TransferRecord.Undivided("cd"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
        registry.Close(Name(1));
        registry.OpenStatic(Name(1), FileOpenMode.Input);
        Assert.Equal(("00", "ab"), (Read(out string first), first));
        Assert.Equal(("00", "cd"), (Read(out string second), second));
        Assert.Equal("10", Read(out _));
        Assert.Null(registry.Transactions.Commit());
        Assert.Equal("abcd", Text(file));
        Assert.NotNull(new FileInfo(link).LinkTarget);
        registry.CloseAll();
        Assert.Equal(["f.dat", "link.dat", "sub"], Directory.EnumerateFileSystemEntries(directory, "*", SearchOption.AllDirectories).Select(Path.GetFileName).Order(StringComparer.Ordinal));

        string Read(out string record) => registry.ReadShared(Name(1), previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out record);
    });

    /// <summary>A file created through a link that led to no file is taken back by the ROLLBACK; the link is not the transaction's and stays (§2023:14.9.36.4 GR3).</summary>
    [Fact]
    public void A_rollback_takes_back_the_file_that_a_link_led_to_and_not_the_link() => InADirectory(directory =>
    {
        string file = Path.Combine(directory, "f.dat"), link = Path.Combine(directory, "link.dat");
        File.CreateSymbolicLink(link, file);
        var registry = RunUnit([link, file]);
        registry.OpenStatic(Name(0), FileOpenMode.Output);
        Write(registry, 0);
        registry.Close(Name(0));
        registry.Transactions.Rollback();
        registry.CloseAll();
        Assert.Equal([link], Directory.EnumerateFileSystemEntries(directory));
        Assert.Equal(file, new FileInfo(link).LinkTarget);
    });

    /// <summary>A tool gives one file of a transaction the name of the other, between the WRITEs and the COMMIT. Each record goes into the file that its connector has open, and the COMMIT does not
    /// wait for an end that it holds itself.</summary>
    [Fact]
    public void A_commit_over_two_files_whose_names_have_become_one_does_not_wait_for_itself() => InADirectory(directory =>
    {
        string[] files = Files(directory, 2);
        var registry = RunUnit(files);
        for (int n = 0; n < 2; n++)
        {
            registry.OpenStatic(Name(n), FileOpenMode.Extend);
            Write(registry, n);
        }
        string aside = Path.Combine(directory, "aside");
        if (OperatingSystem.IsWindows())
        {
            Assert.Throws<IOException>(() => File.Move(files[1], aside));   // there nobody takes the name of a file that is open
            registry.CloseAll();
            return;
        }
        File.Move(files[1], aside);
        HardLink.Create(files[1], files[0]);
        HostRegionLocks.LongestHold.Value = TimeSpan.FromMilliseconds(500);
        try { Assert.Null(registry.Transactions.Commit()); }
        finally { HostRegionLocks.LongestHold.Value = null; }
        registry.CloseAll();
        Assert.Equal(["ab", "ab"], new[] { files[0], aside }.Select(Text));
    });

    /// <summary>A file of a COMMIT over two cannot be told what was decided, because its directory is not there. The log that has the answer does not grow on without an end for that, and the file finds the
    /// answer when it comes back.</summary>
    [Fact]
    public void A_log_stays_short_while_a_file_that_may_ask_it_is_away() => InADirectory(directory =>
    {
        string[] files = [.. new[] { "one", "two" }.Select(name => Path.Combine(Directory.CreateDirectory(Path.Combine(directory, name)).FullName, "f.dat"))];
        foreach (string file in files) File.WriteAllBytes(file, []);
        files = [.. files.OrderBy(f => LogLockPlace.Of(SidecarLockFiles.LockDirectoryOf(f)))];
        DieBeforeTheOtherKnows(files);
        string away = Path.Combine(directory, "away"), there = Path.GetDirectoryName(files[1])!;
        GC.Collect();   // the dead run unit's handles on the directory, which the end of a process would close
        GC.WaitForPendingFinalizers();
        Directory.Move(there, away);
        var lives = RunUnit(static _ => false, Long, [files[0]]);
        OpenAll(lives, 1);
        for (int i = 0; i < 40; i++)
        {
            WriteLong(lives, 0, 'x');
            Assert.Null(lives.Transactions.Commit());
            Assert.InRange(Directory.GetFiles(SidecarLockFiles.LockDirectoryOf(files[0])).Sum(static f => new FileInfo(f).Length), 0, 20L * 1024 * 1024);
        }
        lives.CloseAll();
        Directory.Move(away, there);
        OpenAndClose(files[1]);
        Assert.Equal($"a: {Long}", Show(files[1]));
        OpenAndClose(files[0]);
        Assert.Equal($"a: {Long}, x: {40L * Long}", Show(files[0]));
        Assert.All(files, static f => Assert.False(Directory.Exists(SidecarLockFiles.LockDirectoryOf(f))));
    });
}
