// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>A run unit changes a file faster than the disk answers the checkpoint another one makes. The log has room for so much; then it waits for the other's checkpoint, and no statement is refused:
/// a WRITE is unsuccessful for a reason of §2023:9.1.13 alone, and a slow disk is none.</summary>
public sealed class LogFullOfAnotherCheckpointTests
{
    private const int Width = 32_000;

    /// <summary>More than sixteen segments of the log, each as long as all before it, have room for.</summary>
    private const int Rewrites = 9_000;

    private static FileRegistry Opened(string host, FileOpenMode mode, Func<Exception?>? sync = null)
    {
        var unit = new FileRegistry();
        (PageMediumObserver.Value, PageMediumObserver.Memory) = (medium => new RefusingPageMedium(medium, sync: sync), new(6));
        try
        {
            unit.Registration.RegisterRelative("F", host, recordWidth: Width, optional: false, accessMode: FileAccessMode.Dynamic, relativeKeyDigits: 4, varyMin: -1, varyMax: -1);
            unit.Sharing.RegisterSharing("F", FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            unit.OpenStatic("F", mode);
        }
        finally { (PageMediumObserver.Value, PageMediumObserver.Memory) = (null, null); }
        Assert.Equal("00", unit.Status("F"));
        return unit;
    }

    [Fact]
    public void A_run_unit_waits_for_the_checkpoint_of_another_when_the_log_is_full()
    {
        string host = Tmp("log-full");
        using var asked = new ManualResetEventSlim();
        using var answers = new ManualResetEventSlim();
        bool isSlow = false;
        try
        {
            Opened(host, FileOpenMode.Output).CloseAll();
            var a = Opened(host, FileOpenMode.IO, () =>
            {
                if (!Volatile.Read(ref isSlow)) return null;
                asked.Set();
                answers.Wait();
                return null;
            });
            var b = Opened(host, FileOpenMode.IO);
            Volatile.Write(ref isSlow, true);
            string? refused = null;
            var first = new Thread(() => { for (int n = 1; n <= 200 && !asked.IsSet; n++) Put(a, n, 'a'); });
            first.Start();
            asked.Wait();
            int done = 0;
            var second = new Thread(() => { for (int i = 0; i < Rewrites && refused is null; i++) { Put(b, 1_000 + i % 4, (char)('a' + i % 26)); Volatile.Write(ref done, i + 1); } });
            second.Start();
            // It comes to a stop, or it is done: whichever, the disk answers then.
            for (int before = -1; !second.Join(700) && before != Volatile.Read(ref done);) before = Volatile.Read(ref done);
            int atRest = Volatile.Read(ref done);
            answers.Set();
            second.Join();
            first.Join();
            Assert.Null(refused);
            Assert.Equal(Rewrites, done);
            Assert.True(atRest < Rewrites, "the log had room for all of it: the test shows nothing");
            a.CloseAll();
            b.CloseAll();
            var c = Opened(host, FileOpenMode.Input);
            for (int n = 0; n < 4; n++)
            {
                int last = Rewrites - 4 + (n - Rewrites % 4 + 4) % 4;
                Assert.Equal("00", Read(c, "F", FileOrg.Relative, 1_000 + n, out string? record));
                Assert.Equal((char)('a' + last % 26), record![Width - 1]);
            }
            c.CloseAll();

            void Put(FileRegistry unit, int number, char with)
            {
                string payload = new(with, Width - 4);
                string status = Write(unit, "F", FileOrg.Relative, number, payload);
                if (status == "22") status = Rewrite(unit, "F", FileOrg.Relative, number, payload);
                if (status != "00") Interlocked.CompareExchange(ref refused, $"{number}: {status}", null);
            }
        }
        finally { TryDelete(host); }
    }
}
