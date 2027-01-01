// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Who may change a transaction log, and how long the end of a file is waited for (docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.10).</summary>
public sealed class LogLockHolderTests
{
    /// <summary>Whoever has given the lock back changes nothing, by whatever way he tries.</summary>
    [Fact]
    public void A_log_is_changed_only_under_the_lock_of_its_directory() => CommitOverManyFilesTests.InADirectory(directory =>
    {
        string file = CommitOverManyFilesTests.Files(directory, 1)[0], beside = SidecarLockFiles.LockDirectoryOf(file);
        var medium = HostMedium.Production;
        var locks = new LogLocks(medium);
        Assert.True(locks.Take(beside, makes: true));
        using var log = TransactionLog.Create(medium, beside, HostFile.IdentityAt(file), locks);
        log.Begin(HostFile.IdentityAt(file), 0);
        var start = log.End;
        using var none = new ChangeBuffer(medium, file);
        Section();
        locks.Dispose();
        byte[] before = Bytes();
        foreach (var change in new Action[] { Section, () => log.NoteCheckpoint(0), () => log.CutBackTo(start), log.Empty, log.Sync, log.Remove, log.BecomeUser, log.Owe })
            Assert.Throws<InvalidOperationException>(change);
        Assert.Equal(before, Bytes());
        using (var again = new LogLocks(medium))
        {
            Assert.True(again.Take(beside, makes: false));
            log.HeldBy(again);
            log.Refresh();
            log.CutTheTornEnd();
            log.Empty();
        }
        Assert.Empty(Bytes());

        void Section() => log.AppendSection(TransactionId.Draw(), medium.BootId, none.Changes, (0, []), space: null, first: null, []);

        byte[] Bytes()
        {
            using var stream = new FileStream(log.Path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
            byte[] bytes = new byte[stream.Length];
            stream.ReadExactly(bytes);
            return bytes;
        }
    });

    /// <summary>A program that keeps the end of a file and does not come to an end keeps nobody for ever: whoever waits for it is refused after the time that a log lock is waited for too.</summary>
    [Fact]
    public void The_end_of_a_file_is_not_waited_for_without_a_bound() => CommitOverManyFilesTests.InADirectory(directory =>
    {
        string path = CommitOverManyFilesTests.Files(directory, 1)[0];
        using var one = Open();
        using var other = Open();
        using var keeps = new PlainFile(path, one, isBorrowed: true);
        using var waits = new PlainFile(path, other, isBorrowed: true);
        HostRegionLocks.LongestHold.Value = TimeSpan.FromMilliseconds(50);
        try
        {
            using (keeps.HoldTheEnd())
            {
                Assert.Throws<HostRegionLocks.TimeoutOfTheEnd>(waits.HoldTheEnd);
                using var writes = Open();
                Assert.Throws<HostRegionLocks.TimeoutOfTheEnd>(() => new SharedAppendStream(writes).Write(new byte[2], 0, 2));
            }
            using (waits.HoldTheEnd()) { }
        }
        finally { HostRegionLocks.LongestHold.Value = null; }
        Assert.Equal(0, new FileInfo(path).Length);

        FileStream Open() => HostMedium.Production.OpenAuxiliary(path, FileMode.Open, FileAccess.ReadWrite);
    });
}
