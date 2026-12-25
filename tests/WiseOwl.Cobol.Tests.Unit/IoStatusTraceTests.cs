// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE I-O STATUS TRACE CANNOT CHANGE A RUN (<see cref="IoStatusTrace"/>): it is an implementor diagnostic
/// written in the middle of I-O statements, so its file must never refuse a handle a file connector of the run unit takes, its
/// lines must arrive whole however many run units and threads of a process trace at once, and its failure must never be an
/// <see cref="IOException"/>, which a connector reads as its own host's failure and turns into the I-O status the program is
/// told. Each test drives the trace's one sink (<see cref="IoStatusTrace.Sink"/>) over a path of its own.
/// </summary>
public sealed class IoStatusTraceTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("io-trace-");

    public void Dispose()
    {
        ScratchDirectory.Remove(_dir);
    }

    /// <summary>Eight threads (the run units and threads of one process share the process's one sink) append 400 lines each:
    /// every line arrives, once, whole and on a line of its own.</summary>
    [Fact]
    public void ManyThreadsAppendingThroughOneSink_EachLineArrivesWhole()
    {
        const int threads = 8, lines = 400;
        string path = Path.Combine(_dir, "io-trace.txt");
        using var sink = new IoStatusTrace.Sink(path);
        using (var start = new Barrier(threads))
        {
            var workers = Enumerable.Range(0, threads).Select(t => new Thread(() =>
            {
                start.SignalAndWait();
                for (int i = 0; i < lines; i++) sink.Write($"status\tT{t:D2}-{i:D4}.dat\t00\t0\t{t}");
            })).ToList();
            workers.ForEach(w => w.Start());
            workers.ForEach(w => w.Join());
        }

        string text = ReadShared(path);
        Assert.EndsWith("\n", text, StringComparison.Ordinal);
        string[] written = text[..^1].Split('\n');
        var expected = Enumerable.Range(0, threads)
            .SelectMany(t => Enumerable.Range(0, lines).Select(i => $"status\tT{t:D2}-{i:D4}.dat\t00\t0\t{t}"))
            .Order(StringComparer.Ordinal).ToList();
        Assert.Equal(expected, written.Order(StringComparer.Ordinal).ToList());
    }

    /// <summary>The trace's handle admits every handle a program takes on the same path (a connector's reader and writer, the
    /// harness reading the trace while the run writes it), in either order, and the other handles admit the trace's.</summary>
    [Fact]
    public void TheTraceSharesItsPath_WithAConnectorsHandlesAndAReader()
    {
        string path = Path.Combine(_dir, "shared.txt");
        using var sink = new IoStatusTrace.Sink(path);
        using (var connector = new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete))
        {
            sink.Write("status\tA\t00\t0\t0");   // the trace opens AFTER a connector's read-write handle
        }
        using (var reader = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
        using (var writer = new FileStream(path, FileMode.Open, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete))
        {
            sink.Write("end\t0");   // and writes while a reader and another writer hold it, opened after the trace's own
        }
        Assert.Equal("status\tA\t00\t0\t0\nend\t0\n", ReadShared(path));
    }

    /// <summary>A trace that cannot be opened (its path names a directory) stops the run with the implementor's fatal stop, at
    /// its first event and at every later one: never an <see cref="IOException"/> a connector could read as an I-O failure, and
    /// never a silent gap.</summary>
    [Fact]
    public void ATraceThatCannotBeWritten_StopsTheRun_NeverAnIOException()
    {
        using var sink = new IoStatusTrace.Sink(_dir);
        for (int attempt = 0; attempt < 2; attempt++)
        {
            Exception thrown = Assert.ThrowsAny<Exception>(() => sink.Write("status\tX\t30\t1\t0"));
            var fatal = Assert.IsType<CobolImplementorFatalException>(thrown);
            Assert.Contains(IoStatusTrace.Variable, fatal.Message, StringComparison.Ordinal);
            Assert.Contains(_dir, fatal.Message, StringComparison.Ordinal);
        }
    }

    /// <summary>The trace's flag marks the statuses after which the implementor determines what the run unit does (§1985:IX.1.3.4;
    /// §2023:9.1.13.1): the critical ones, but not '9B', which reports a condition of an operand whose processing the standard
    /// states (§2023:14.6.13.1.3 GR5).</summary>
    [Theory]
    [InlineData("00", false)]
    [InlineData("23", false)]
    [InlineData("30", true)]
    [InlineData("47", true)]
    [InlineData("9B", false)]
    public void TheFlag_MarksTheStatusesAfterWhichTheImplementorDecides(string told, bool marked) =>
        Assert.Equal(marked, IoStatusTrace.LeavesTheNextActionToTheImplementor(told));

    /// <summary>A write to the followed standard output is a <c>display</c> event, before the bytes go on unchanged; a flush is
    /// none.</summary>
    [Fact]
    public void AWriteToTheFollowedOutput_IsAnEvent()
    {
        string path = Path.Combine(_dir, "followed.txt");
        using var sink = new IoStatusTrace.Sink(path);
        var output = new MemoryStream();
        using (var writer = new StreamWriter(new IoStatusTrace.Followed(output, sink)) { AutoFlush = true })
        {
            writer.Write("shown");
            writer.Flush();
            sink.Write("stop\t0");
            writer.Write("again");
        }
        Assert.Equal("shownagain", System.Text.Encoding.UTF8.GetString(output.ToArray()));
        Assert.Equal("display\nstop\t0\ndisplay\n", ReadShared(path));
    }

    private static string ReadShared(string path)
    {
        using var stream = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
        using var reader = new StreamReader(stream);
        return reader.ReadToEnd();
    }
}
