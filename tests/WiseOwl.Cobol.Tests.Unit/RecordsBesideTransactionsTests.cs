// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Security.AccessControl;
using System.Security.Principal;
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// What becomes of a connector's records when another run unit's transaction is on the file: one whose owner was killed, met by every statement that changes or
/// retrieves a record.
/// <para>§2023:9.1.18.5 takes back what a transaction did whose run unit ended abnormally.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class RecordsBesideTransactionsTests : SequentialCommitControlHarness
{
    private static void OnAFile(string content, Action<string> body, string prefix = "rbt-")
    {
        string dir = ScratchDirectory.Create(prefix);
        try
        {
            string f = Path.Combine(dir, "f.dat");
            File.WriteAllText(f, content, Encoding.Latin1);
            body(f);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A run unit under commit control that rewrote record 1 to <c>ZZ</c> and was killed.</summary>
    private static void KilledAfterARewriteOfRecordOne(string f)
    {
        var medium = new FaultHostMedium();
        using var columns = medium.OwnColumnLocks();
        var killed = new Unit(f, covered: true, medium, sharing: FileSharing.AllOther);
        Ok(killed.Open(FileOpenMode.IO));
        Ok(killed.Read(out _));
        Ok(killed.Rewrite("ZZ"));
        medium.Kill();
        Assert.StartsWith("C1", Content(f));   // the change waited for a COMMIT
    }

    /// <summary>What is in the file now, read beside the connectors that have it open.</summary>
    private static string Content(string f)
    {
        using var file = new StreamReader(new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete), Encoding.Latin1);
        return file.ReadToEnd();
    }

    // ── A transaction whose owner was killed ────────────────────────────────────────────────────────────────────────

    /// <summary>What a killed run unit did under commit control never reached the file (§2023:9.1.18.5), and its locks went with it: the statements of every kind of connector that is open go on, find
    /// the records of the last COMMIT, and keep nobody out. A connector under commit control has a transaction of its own by then.</summary>
    [Theory]
    [InlineData(true, 2023)]
    [InlineData(false, 2023)]
    [InlineData(false, 85)]
    public void A_write_goes_on_beside_a_run_unit_that_is_killed_in_its_transaction(bool covered, int edition) => OnAFile("C1C2", f =>
    {
        var u = new Unit(f, covered, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("U1"));
        KilledAfterARewriteOfRecordOne(f);
        Ok(u.Write("U2"));
        Assert.StartsWith("C1C2", Content(f));
        var other = new Unit(f, covered: false, sharing: FileSharing.AllOther);
        Ok(other.Open(FileOpenMode.Input));
        Ok(other.Read(out string image));
        Assert.Equal("C1", image);
        Ok(other.Close());
        Ok(u.Close());
        if (covered) OkCommit(u);
        Assert.Equal("C1C2U1U2", Content(f));
        AssertNoLitter(f);
    });

    [Theory]
    [InlineData(true, 2023)]
    [InlineData(false, 2023)]
    [InlineData(false, 85)]
    public void A_rewrite_and_a_read_go_on_beside_a_run_unit_that_is_killed_in_its_transaction(bool covered, int edition) => OnAFile("C1C2C3C4", f =>
    {
        var u = new Unit(f, covered, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Ok(u.Open(FileOpenMode.IO));
        Ok(u.Read(out _));
        if (covered) OkCommit(u);   // record 1 is not locked any more
        Ok(u.Read(out _));
        Ok(u.Rewrite("U2"));
        Ok(u.Read(out _));
        KilledAfterARewriteOfRecordOne(f);
        Ok(u.Rewrite("U3"));
        string inTheFile = covered ? "C1C2C3C4" : "C1U2U3C4";   // what waits for this run unit's own COMMIT is not in it
        Assert.Equal(inTheFile, Content(f));
        KilledAfterARewriteOfRecordOne(f);
        Ok(u.Read(out string image));
        Assert.Equal("C4", image);
        Assert.Equal(inTheFile, Content(f));
        Ok(u.Close());
        if (covered) OkCommit(u);
        Assert.Equal("C1U2U3C4", Content(f));
        var next = new Unit(f, covered: false);   // whoever comes next removes the killed run units' logs
        Ok(next.Open(FileOpenMode.Input));
        Ok(next.Close());
        AssertNoLitter(f);
    });

    // ── A directory this process may not write ──────────────────────────────────────────────────────────────────────

    /// <summary>An OPEN EXTEND that finds the file ending inside a record because another connector is in the middle of its write waits for the end of that write: the record is whole then, and
    /// the OPEN is successful (§2023:14.9.51.4 GR19). A file that still ends inside a record is not what the description says ('39', §2023:9.1.13.6 GR7).</summary>
    [Theory]
    [InlineData(85, "2", "00")]
    [InlineData(2023, "2", "00")]
    [InlineData(85, "", "39")]
    public void An_open_does_not_take_a_write_in_progress_for_a_file_that_ends_inside_a_record(int edition, string rest, string expected) => OnAFile("C1C", f =>
    {
        if (!OperatingSystem.IsWindows() && !OfdRegionLocks.Available) return;   // a host with no byte locks waits for the write by the clock
        Task? writer = null;
        var medium = new FaultHostMedium
        {
            OnAuxiliary = () =>
            {
                if (writer is not null) return;
                var file = HostFile.OpenAuxiliary(f, FileMode.Open, FileAccess.ReadWrite);
                Assert.Equal(RegionLockResult.Ok, HandleRegionLocks.Host.Open(file.SafeFileHandle, f, writable: true).Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false));
                writer = Task.Factory.StartNew(() =>
                {
                    Thread.Sleep(50);   // time for an OPEN that does not wait to look at the file as it is
                    file.Seek(0, SeekOrigin.End);
                    file.Write(Encoding.Latin1.GetBytes(rest));
                    file.Dispose();     // the byte goes with the handle
                }, TaskCreationOptions.LongRunning);
            },
        };
        var u = new Unit(f, covered: false, medium, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Assert.Equal(expected, u.Open(FileOpenMode.Extend));
        Assert.NotNull(writer);
        if (expected != "00") return;
        Ok(u.Write("X1"));
        Ok(u.Close());
        Assert.Equal("C1C2X1", File.ReadAllText(f, Encoding.Latin1));
    });

    /// <summary>The denial of new names in <paramref name="dir"/> to this process, until the answer is disposed.</summary>
    internal static IDisposable ThatRefusesNewNames(string dir)
    {
        if (OperatingSystem.IsWindows()) return new DeniedByAccessList(dir);
        var mode = File.GetUnixFileMode(dir);
        File.SetUnixFileMode(dir, UnixFileMode.UserRead | UnixFileMode.UserExecute);
        return new Restored(() => { if (!OperatingSystem.IsWindows()) File.SetUnixFileMode(dir, mode); });
    }

    private sealed class Restored(Action restore) : IDisposable
    {
        public void Dispose() => restore();
    }

    [System.Runtime.Versioning.SupportedOSPlatform("windows")]
    private sealed class DeniedByAccessList : IDisposable
    {
        private readonly DirectoryInfo _directory;
        private readonly FileSystemAccessRule _rule;

        internal DeniedByAccessList(string dir)
        {
            _directory = new DirectoryInfo(dir);
            _rule = new FileSystemAccessRule(WindowsIdentity.GetCurrent().User!, FileSystemRights.CreateFiles | FileSystemRights.CreateDirectories, AccessControlType.Deny);
            var acl = _directory.GetAccessControl();
            acl.AddAccessRule(_rule);
            _directory.SetAccessControl(acl);
        }

        public void Dispose()
        {
            var acl = _directory.GetAccessControl();
            acl.RemoveAccessRuleSpecific(_rule);
            _directory.SetAccessControl(acl);
        }
    }

    /// <summary>A COMMIT that was decided is permanent <i>"even in the event of subsequent abnormal termination"</i> (§2023:9.1.18.3). A program that has the file open while the run unit dies in the
    /// middle of it finds the committed records at the next fill of its input areas, at COBOL-85 too, and never a part of them.</summary>
    [Theory]
    [InlineData(2023)]
    [InlineData(85)]
    public void A_program_that_has_the_file_open_reads_the_content_of_a_commit_whose_run_unit_died_in_it(int edition)
    {
        string content = string.Concat(Enumerable.Range(0, 6000).Select(i => (i % 90 + 10).ToString(System.Globalization.CultureInfo.InvariantCulture)));   // more than two fills
        int decided = 0, total = 0;
        OnAFile(content, f => (decided, total) = CommitThatDiesAt(f, 0));
        Assert.InRange(decided, 1, total - 1);
        for (int n = decided + 1; n <= total; n++)
            OnAFile(content, f =>
            {
                var reader = new Unit(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
                Ok(reader.Open(FileOpenMode.Input));
                Ok(reader.Read(out string record));
                CommitThatDiesAt(f, n);
                var last = new List<string>();
                while (reader.Read(out record) is var status)
                {
                    if (status == "10") break;
                    Ok(status);
                    last.Add(record);
                }
                Assert.Equal(6000, last.Count);
                Assert.Equal(["ZZ", "X1"], last[^2..]);
                Ok(reader.Close());
            });
    }

    /// <summary>A run unit under commit control rewrites the last record, adds one and executes COMMIT, and dies at operation <paramref name="at"/> of its medium (0: it lives). Returns how many
    /// operations made the COMMIT decided, and all of them.</summary>
    private static (int Decided, int Total) CommitThatDiesAt(string f, int at)
    {
        var medium = at == 0 ? new FaultHostMedium() : new FaultHostMedium(FaultHostMedium.Fault.Die, at);
        using var columns = medium.OwnColumnLocks();
        var u = new Unit(f, covered: true, medium, sharing: FileSharing.AllOther);
        try
        {
            Ok(u.Open(FileOpenMode.IO));
            for (int i = 0; i < 6000; i++) Ok(u.Read(out _));
            Ok(u.Rewrite("ZZ"));
            Ok(u.Close());
            Ok(u.Open(FileOpenMode.Extend));
            Ok(u.Write("X1"));
            OkCommit(u);
            u.Reg.CloseAll();
        }
        catch (Exception) when (medium.Fired) { }
        medium.Kill();
        return (u.Named, medium.Operations);
    }
}
