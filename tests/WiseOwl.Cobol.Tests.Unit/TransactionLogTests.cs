// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The transaction log: whoever takes over a dead owner's log finds in it what the owner had put there, up to the last whole unit, and never a request to commit that the owner
/// took back (§2023:14.9.7.4 GR3 decides a COMMIT once).</summary>
public sealed class TransactionLogTests : IDisposable
{
    private readonly string _directory = Directory.CreateTempSubdirectory("wolog").FullName;

    private string DataFile => Path.Combine(_directory, "DATA");

    public void Dispose() => Directory.Delete(_directory, recursive: true);

    private static byte[] Bytes(string text) => Encoding.ASCII.GetBytes(text);

    private static string Appended(LoggedChanges changes) =>
        string.Join("|", Enumerable.Range(0, changes.AppendedCount).Select(n => Encoding.ASCII.GetString(changes.AppendedBytes(n))));

    private TransactionLog NewLog(IHostMedium medium, out TransactionId id)
    {
        id = TransactionId.Draw();
        var log = TransactionLog.Create(medium, DataFile);
        log.Begin(new(id, LoggedOrganization.Plain, new PhysicalFileIdentity(3, 4, 5), "DATA"));
        return log;
    }

    private static TransactionLog TakeOver(string path)
    {
        Assert.Equal(HostFile.LockFileState.Dead, TransactionLog.TakeOver(HostMedium.Production, path, out var log));
        return log!;
    }

    [Fact]
    public void ALogIsRefusedWhileItsOwnerLives()
    {
        var log = NewLog(HostMedium.Production, out _);
        log.Sync();
        Assert.Equal(HostFile.LockFileState.Live, TransactionLog.TakeOver(HostMedium.Production, log.Path, out _));
        log.Abandon();
        TakeOver(log.Path).Remove();
        Assert.False(Directory.Exists(log.Directory));
    }

    [Fact]
    public void TheNextOwnerFindsEveryChange()
    {
        var log = NewLog(HostMedium.Production, out var id);
        log.LineEnd(new(Bytes("\r\n"), FormFeedEnds: true));
        log.Appended(Bytes("one"));
        log.Appended(Bytes("two"));
        log.Appended(new byte[200_000]);
        log.AppendedAgain(1, Bytes("TWO"));
        log.Rewritten(10, 2, Bytes("aaaa"), Bytes("bbbb"));
        log.Rewritten(12, 3, Bytes("aaaa"), Bytes("cccc"));
        log.Rewritten(40, 9, Bytes("dd"), Bytes("ee"));
        log.Ask(null);
        log.Space(100, 5, Enumerable.Repeat((byte)7, 16).ToArray(), Bytes("\r\n"));
        log.SpaceDurable();
        log.Sync();
        log.Abandon();

        var found = TakeOver(log.Path);
        var changes = found.Changes;
        Assert.Equal(new TransactionLogHeader(id, LoggedOrganization.Plain, new PhysicalFileIdentity(3, 4, 5), "DATA"), changes.Header);
        Assert.Equal(3, changes.AppendedCount);
        Assert.Equal("one", Encoding.ASCII.GetString(changes.AppendedBytes(0)));
        Assert.Equal("TWO", Encoding.ASCII.GetString(changes.AppendedBytes(1)));
        Assert.Equal(new byte[200_000], changes.AppendedBytes(2));
        Assert.Equal(["cccc", "ee"], changes.Rewrites.Select(r => Encoding.ASCII.GetString(changes.BytesAfter(r))));
        Assert.Equal([(12L, 3L, 4), (40L, 9L, 2)], changes.Rewrites.Select(r => (r.Offset, r.Ordinal, r.Length)));
        Assert.True(changes.LineEnd!.FormFeedEnds);
        Assert.NotNull(changes.Asked);
        Assert.Null(changes.Asked.DecisionPath);
        Assert.Equal((100, 5, true, false), (changes.Space!.Offset, changes.Space.Length, changes.Space.IsDurable, changes.Space.IsGivenBack));
        Assert.False(changes.IsUnknown);
        found.Remove();
    }

    [Fact]
    public void OnlyTheLastTransactionOfALogCounts()
    {
        var log = NewLog(HostMedium.Production, out _);
        log.Appended(Bytes("first"));
        log.Ask(null);
        Assert.Throws<InvalidOperationException>(() => log.Begin(new(TransactionId.Draw(), LoggedOrganization.Plain, null, "DATA")));
        log.Finish();
        var second = TransactionId.Draw();
        log.Begin(new(second, LoggedOrganization.Plain, null, "DATA"));
        log.Appended(Bytes("second"));
        log.Sync();
        log.Abandon();

        var found = TakeOver(log.Path);
        Assert.Equal(second, found.Changes.Header!.Id);
        Assert.Equal("second", Appended(found.Changes));
        Assert.Null(found.Changes.Asked);
        Assert.False(found.Changes.IsFinished);
        found.Remove();
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void ARequestTakenBackIsNotFound(bool wasSynced)
    {
        var log = NewLog(HostMedium.Production, out _);
        log.Appended(Bytes("one"));
        log.Ask(null);
        if (wasSynced) log.Sync();
        log.Withdraw();
        Assert.Null(log.Changes.Asked);
        log.Appended(Bytes("two"));
        log.Ask("D:/decide");
        log.Sync();
        log.Abandon();
        var found = TakeOver(log.Path);
        Assert.Equal("one|two", Appended(found.Changes));
        Assert.Equal("D:/decide", found.Changes.Asked!.DecisionPath);
        found.Remove();
    }

    /// <summary>Cut the log at every byte: what is found is a prefix of what the owner did, and the request only when all of it is there. The next units follow the last whole one.</summary>
    [Fact]
    public void ATornEndIsCutToTheLastWholeUnit()
    {
        var log = NewLog(HostMedium.Production, out _);
        log.Sync();
        long header = log.Length;
        log.Appended(Bytes("one"));
        log.Appended(Bytes("two"));
        log.Ask(null);
        log.Sync();
        log.Abandon();
        byte[] whole = File.ReadAllBytes(log.Path);
        for (int length = 0; length <= whole.Length; length++)
        {
            File.WriteAllBytes(log.Path, whole[..length]);
            var found = TakeOver(log.Path);
            string appended = Appended(found.Changes);
            Assert.Equal(length < header, found.Changes.Header is null);
            Assert.StartsWith(appended, "one|two");
            Assert.Equal(length == whole.Length, found.Changes.Asked is not null);
            if (length >= header)
            {
                found.Finish();
                found.Sync();
            }
            found.Abandon();
            var again = TakeOver(log.Path);
            Assert.Equal(length >= header, again.Changes.IsFinished);
            Assert.Equal(appended, Appended(again.Changes));
            again.Abandon();
        }
    }

    [Fact]
    public void AUnitOfAnotherVersionIsNoTransactionThatWasNeverCommitted()
    {
        var log = NewLog(HostMedium.Production, out _);
        log.Sync();
        log.Abandon();
        byte[] bytes = File.ReadAllBytes(log.Path);
        uint check = BitConverter.ToUInt32(bytes, bytes.Length - 4);
        byte[] unit = new byte[ChainedUnits.Overhead + 1];
        ChainedUnits.Encode(unit, (byte)'?', ref check, [1]);
        File.WriteAllBytes(log.Path, [.. bytes, .. unit]);
        var found = TakeOver(log.Path);
        Assert.True(found.Changes.IsUnknown);
        found.Remove();
    }
}
