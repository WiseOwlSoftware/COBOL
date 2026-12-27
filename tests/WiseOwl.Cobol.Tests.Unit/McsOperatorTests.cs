// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Runtime.Communication;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Mcs;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.MessageControlTests;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The operator's view of a message control system (DESIGN-communication-facility.md section 6, "Operator commands"): <see cref="McsOperator"/> and the commands
/// <c>cobol mcs status</c> and <c>cobol mcs reset</c>. What a session holds and what the rows mean are the design's; the statements are COBOL's (§2002:A.2).</summary>
public sealed class McsOperatorTests : IDisposable
{
    private const string Mcs = """
        {
          "queues": [ { "name": "Q1", "messages": [ "SEED" ], "subQueues": [ { "name": "S", "enabled": false } ] } ],
          "sources": [ { "name": "SRC" } ],
          "destinations": [ { "name": "DEV" }, { "name": "HELD", "deliverTo": "Q1", "source": "SRC", "enabled": false } ],
          "terminals": [ { "name": "T1" } ]
        }
        """;

    private readonly string _root = ScratchDirectory.Create("WiseOwlCobol_McsOperator_");
    private readonly List<MessageControlSession> _sessions = [];
    private readonly CdActivation _cd = new();

    public void Dispose()
    {
        foreach (var session in _sessions) session.Dispose();
        if (McsSocketDirectory.Find(McsDirectory.Resolve(_root).Identity) is { } sockets) Directory.Delete(sockets.Path, recursive: true);
        ScratchDirectory.Remove(_root);
    }

    private string StoreFile => Path.Combine(_root, "mcs.store");

    private void Define(string definitions = Mcs) => File.WriteAllText(Path.Combine(_root, "mcs.json"), definitions);

    private MessageControlSession Session()
    {
        var session = new MessageControlSession(MessageStore.OpenAt(_root, []));
        _sessions.Add(session);
        return session;
    }

    private string Send(MessageControlSession session, string destination, string text) =>
        OutputStatus(session.Send(_cd, CommunicationFormat.Output, OutputArea(text.Length, destination), text, SendIndicator.EndOfMessage));

    /// <summary>A run unit that sent one message to the device DEV and one to the disabled destination HELD (which waits there, §2002:E.5.5.1), and ended.</summary>
    private void OneRunUnit()
    {
        Define();
        var session = Session();
        Assert.Equal("00", Send(session, "DEV", "OUT"));
        Send(session, "HELD", "LATER");
        session.Dispose();
    }

    /// <summary>Write rows a run unit writes while it waits, through the engine as a statement does.</summary>
    private void Put(params McsWait[] waits)
    {
        using var stream = HostFile.OpenConnectorStore(StoreFile, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite);
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(new HandlePageMedium(stream.SafeFileHandle), writable: true, coherent: true, KeyOrders.Ordinal, out var file, messageStore: true));
        var tables = new McsTables(new PagedTree(file!, KeyOrders.Ordinal, file!.Meta.PrimeRoot));
        foreach (var wait in waits) tables.PutWait(wait);
        Assert.Equal(StoreStatus.Ok, StatementLanding.Complete(file, [new TreeChange(tables.Tree, TreeChange.PrimeRoot)]));
        Assert.Equal(StoreStatus.Ok, file.Close());
    }

    /// <summary>The socket directory's bell of the run unit <paramref name="runId"/>, a file as a dead run unit leaves one.</summary>
    private string LeaveBell(string runId, string? under = null)
    {
        string folder = Path.Combine(under ?? McsSocketDirectory.Resolve(McsDirectory.Resolve(_root).Identity).Path, "bell");
        Directory.CreateDirectory(folder);
        string bell = Path.Combine(folder, runId);
        File.WriteAllText(bell, "");
        return bell;
    }

    [Fact]
    public void Status_ShowsEveryRowOfTheStore_AndChangesNothing()
    {
        OneRunUnit();
        string bell = LeaveBell("0123456789abcdef"), gone = Path.Combine(_root, "bell", "fedcba9876543210");
        Put(new McsWait(EndpointKind.Queue, ["Q1", "S"], "0123456789abcdef", 41, bell), new McsWait(EndpointKind.Terminal, ["T1"], "fedcba9876543210", 42, gone));
        byte[] before = File.ReadAllBytes(StoreFile);

        var status = McsOperator.Status(_root);

        Assert.Equal((Path.GetFullPath(_root), McsDefinitionsState.Usable, McsStoreState.Seeded, true),
            (status.Directory, status.Definitions, status.Store, status.DefinitionsMatch));
        Assert.Equal(32, status.Identity!.Length);
        Assert.Equal(Convert.ToHexStringLower(System.Security.Cryptography.SHA256.HashData(File.ReadAllBytes(Path.Combine(_root, "mcs.json")))), status.DefinitionsHash);
        Assert.Equal(
        [
            new(McsEndpointKind.Destination, "DEV", true, 0), new(McsEndpointKind.Destination, "HELD", false, 1),
            new(McsEndpointKind.Queue, "Q1", true, 1), new(McsEndpointKind.Queue, "Q1/S", false, 0),
            new(McsEndpointKind.Source, "SRC", true, null), new(McsEndpointKind.Terminal, "T1", true, null),
        ], status.Endpoints);
        long line = "OUT".Length + Environment.NewLine.Length;
        Assert.Equal([new("DEV", line, line), new("T1", 0, null)], status.Devices);
        Assert.Equal(
        [
            new(McsEndpointKind.Queue, "Q1/S", "0123456789abcdef", 41, bell, true),
            new(McsEndpointKind.Terminal, "T1", "fedcba9876543210", 42, gone, false),
        ], status.Waits);
        Assert.Equal(before, File.ReadAllBytes(StoreFile));
    }

    [Fact]
    public void Status_WhileARunUnitHasTheStoreOpen_SaysWhetherTheDefinitionsStillMatch()
    {
        Define();
        var session = Session();
        Assert.Equal("00", InputStatus(session.AcceptMessageCount(InputArea("Q1"))));
        Assert.True(McsOperator.Status(_root).DefinitionsMatch);
        Define(Mcs + "\n");
        Assert.False(McsOperator.Status(_root).DefinitionsMatch);
        Assert.Equal("00", InputStatus(session.AcceptMessageCount(InputArea("Q1"))));
    }

    [Fact]
    public void Status_OfADirectoryNoProgramUsed_CreatesNothing()
    {
        var status = McsOperator.Status(_root);
        Assert.Equal((McsDefinitionsState.Absent, McsStoreState.Absent), (status.Definitions, status.Store));
        Define("{ not json");
        Assert.Equal(McsDefinitionsState.Unusable, McsOperator.Status(_root).Definitions);
        Assert.NotNull(McsOperator.Status(_root).DefinitionsProblem);
        Assert.Equal(McsResetOutcome.NoStore, McsOperator.Reset(_root).Outcome);
        Assert.Equal([Path.Combine(_root, "mcs.json")], Directory.GetFileSystemEntries(_root));
        Assert.Null(McsSocketDirectory.Find(McsDirectory.Resolve(_root).Identity));
    }

    [Fact]
    public void Reset_IsRefusedWhileARunUnitHasTheStoreOpen()
    {
        Define();
        var session = Session();
        Assert.Equal("00", Send(session, "DEV", "OUT"));
        Assert.Equal(McsResetOutcome.InUse, McsOperator.Reset(_root).Outcome);
        Assert.Equal(1ul, McsOperator.Status(_root).Endpoints.Single(e => e.Name == "Q1").Messages);
        Assert.Equal("00", Send(session, "DEV", "MORE"));
        session.Dispose();
        Assert.Equal(McsResetOutcome.Reset, McsOperator.Reset(_root).Outcome);
    }

    [Fact]
    public void Reset_EmptiesTheStore_KeepsTheDevices_AndDeletesTheBellsNobodyListensOn()
    {
        OneRunUnit();
        string own = LeaveBell("0000000000000001"), elsewhere = LeaveBell("0000000000000002", under: Path.Combine(_root, "other-user"));
        string notABell = Path.Combine(_root, "precious.txt");
        File.WriteAllText(notABell, "KEPT");
        Put(new McsWait(EndpointKind.Queue, ["Q1"], "0000000000000002", 7, elsewhere), new McsWait(EndpointKind.Queue, ["Q1"], "0000000000000003", 8, notABell));
        string firstIdentity = McsOperator.Status(_root).Identity!;

        var result = McsOperator.Reset(_root);

        Assert.Equal(new McsResetResult(Path.GetFullPath(_root), McsResetOutcome.Reset, 2, null), result);
        Assert.False(File.Exists(own) || File.Exists(elsewhere));
        Assert.Equal("KEPT", File.ReadAllText(notABell));
        Assert.Equal(McsStoreState.Unseeded, McsOperator.Status(_root).Store);
        Assert.Equal("OUT" + Environment.NewLine, File.ReadAllText(Path.Combine(_root, "DEV.out")));

        // The next run unit starts from the definitions: the seed message is back, the held one is gone, and the device goes on after what it delivered.
        var next = Session();
        Assert.Equal("00", Send(next, "DEV", "NEXT"));
        var status = McsOperator.Status(_root);
        Assert.NotEqual(firstIdentity, status.Identity);
        Assert.Empty(status.Waits);
        Assert.Equal([1ul, 0ul], new[] { "Q1", "HELD" }.Select(name => status.Endpoints.Single(e => e.Name == name).Messages!.Value));
        next.Dispose();
        Assert.Equal("OUT" + Environment.NewLine + "NEXT" + Environment.NewLine, File.ReadAllText(Path.Combine(_root, "DEV.out")));
    }

    [Fact]
    public void Reset_ReplacesAFileThatIsNoMessageStore()
    {
        Define();
        File.WriteAllText(StoreFile, new string('X', 20_000));
        Assert.Equal(McsStoreState.Refused, McsOperator.Status(_root).Store);
        Assert.Equal("92", InputStatus(Session().AcceptMessageCount(InputArea("Q1"))));
        _sessions[^1].Dispose();
        Assert.Equal(McsResetOutcome.Reset, McsOperator.Reset(_root).Outcome);
        Assert.Equal("SEED", Session().Receive(_cd, CommunicationFormat.Input, InputArea("Q1"), false, "....", noDataPhrase: true).Into);
    }

    [Fact]
    public void AHostWithNoLocks_IsReported_AndNothingIsReset()
    {
        OneRunUnit();
        byte[] before = File.ReadAllBytes(StoreFile);
        using (HostRegionLocks.Forcing(new UnavailableHost()))
        {
            Assert.Equal(McsStoreState.LocksUnavailable, McsOperator.Status(_root).Store);
            Assert.Equal(McsResetOutcome.LocksUnavailable, McsOperator.Reset(_root).Outcome);
        }
        Assert.Equal(before, File.ReadAllBytes(StoreFile));
    }

    /// <summary>A session that opens while a reset holds the presence byte waits for it and then holds the byte itself, so the next reset sees it. The bounded wait is only the
    /// harness's: the session is released by this test's own release of the byte.</summary>
    [Fact]
    public async Task ASessionThatOpensDuringAReset_IsSeenByTheNextOne()
    {
        OneRunUnit();
        using var stream = HostFile.OpenConnectorStore(StoreFile, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite);
        using var reset = HostRegionLocks.Open(stream.SafeFileHandle, stream.Name, writable: true);
        Assert.Equal(RegionLockResult.Ok, reset.Hold(HostRegionLocks.McsPresenceByte, exclusive: true, wait: false));
        var session = Session();
        var statement = Task.Run(() => InputStatus(session.AcceptMessageCount(InputArea("Q1"))));
        Assert.False(statement.IsCompleted);
        reset.Release(HostRegionLocks.McsPresenceByte);
        Assert.Equal("00", await statement.WaitAsync(TimeSpan.FromMilliseconds(ObservationBudget.UnitMs)));
        Assert.Equal(McsResetOutcome.InUse, McsOperator.Reset(_root).Outcome);
    }

    private static (int Exit, string Output, string Error) Cobol(params string[] args)
    {
        using var output = new StringWriter();
        using var error = new StringWriter();
        int exit = McsCommand.BuildParser(output, error).Parse(args).Invoke(new InvocationConfiguration { EnableDefaultExceptionHandler = false, Output = output, Error = error });
        return (exit, output.ToString(), error.ToString());
    }

    [Fact]
    public void TheCommands_PrintTheState_AndAnswerTheirStatus()
    {
        OneRunUnit();
        var (exit, output, error) = Cobol("mcs", "status", "--mcs", _root);
        Assert.Equal((0, ""), (exit, error));
        string[] lines = output.ReplaceLineEndings("\n").Split('\n');
        Assert.Contains("  Q1    enabled, 1 message", lines);
        Assert.Contains("  Q1/S  disabled, 0 messages", lines);
        Assert.Contains("  HELD  disabled, 1 message held", lines);
        Assert.Contains("  DEV   enabled", lines);

        var session = Session();
        session.AcceptMessageCount(InputArea("Q1"));
        (exit, output, error) = Cobol("mcs", "reset", "--mcs", _root);
        Assert.Equal((McsCommand.InUseExitCode, ""), (exit, output));
        Assert.Contains("open", error);
        session.Dispose();

        Assert.Equal((0, ""), Cobol("mcs", "reset", "--mcs", _root) is var reset ? (reset.Exit, reset.Error) : default);
        Assert.Equal((McsCommand.NoDirectoryExitCode, ""), Cobol("mcs", "status", "--mcs", Path.Combine(_root, "none")) is var none ? (none.Exit, none.Output) : default);
        Assert.Equal((McsCommand.NoDirectoryExitCode, ""), Cobol("mcs", "reset", "--mcs", Path.Combine(_root, "none")) is var gone ? (gone.Exit, gone.Output) : default);
        Assert.Equal(Program.UsageErrorExitCode, Cobol("mcs", "status", "extra").Exit);
        Assert.Empty(Program.Parse(["mcs", "status"]).Errors);
    }
}
