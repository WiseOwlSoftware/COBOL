// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE FILE LOCK'S PROTOCOL IS WRITTEN ONCE, OVER A HOST'S PRIMITIVES (kb/Work PB6546). <see cref="ColumnLockProtocol"/> asks a
/// host's <see cref="ColumnRequest"/> to publish, then to test the other holders, then to keep or abandon, and maps what each
/// step answers to the OPEN's outcome — the same for every host, so the rules the Linux, lock-file and Windows hosts each used
/// to restate are asserted here once, on a scripted request, every arm of the mapping:
/// <list type="bullet">
/// <item>publish first, test second, keep only a request no other holder refuses (§2023:9.1.15, "preventing other run units from
/// opening that file with incompatible sharing rules"; '61' is §2023:9.1.13.9 GR1);</item>
/// <item>a request that does not stand gives back exactly what it added, a request that stands gives back nothing of its own
/// (§2023:14.9.27.4 GR25, "If the execution of the OPEN statement is unsuccessful, the file is not affected");</item>
/// <item>an exhausted publication is refused by a holder it can see and is otherwise unavailable, an unavailable host is
/// unavailable without a test, a conflict on the request's own publication is refused (kb/Work PB2917, PB3518, PB3632);</item>
/// <item>a host failure at any step is <see cref="RunUnitFileLock.Outcome.Unavailable"/>, never an escaping exception.</item>
/// </list>
/// The hosts' own drift tests hold each host's primitives to Table 19 with real locks (<see cref="RunUnitFileLockDriftTests"/>,
/// <see cref="SidecarColumnLockHostDriftTests"/>, <see cref="HandleColumnLockHostDriftTests"/>).
/// </summary>
public sealed class ColumnLockProtocolTests
{
    private static readonly ExistingSharingColumn[] Refused = [ExistingSharingColumn.ReadOnlyInput];

    /// <summary>A request whose answers are scripted, recording which steps the protocol asked.</summary>
    private sealed class Scripted(ColumnPublication publication, RegionLockResult others, Exception? throwAt = null, string step = "") : ColumnRequest
    {
        public List<string> Asked { get; } = [];

        public static readonly IDisposable Hold = new Token();

        private void Ask(string name)
        {
            Asked.Add(name);
            if (name == step && throwAt is not null) throw throwAt;
        }

        public override ColumnPublication Publish(ExistingSharingColumn own, bool owesWrites)
        {
            Ask("publish");
            return publication;
        }

        public override RegionLockResult OthersHold(IReadOnlyList<ExistingSharingColumn> refused)
        {
            Ask("test");
            return others;
        }

        public override IDisposable Keep()
        {
            Ask("keep");
            return Hold;
        }

        public override void Abandon() => Ask("abandon");

        private sealed class Token : IDisposable
        {
            public void Dispose()
            {
            }
        }
    }

    /// <summary>A host that begins the scripted request, or fails to begin with <paramref name="failure"/>.</summary>
    private sealed class ScriptedHost(Scripted? request, RunUnitFileLock.Outcome failure = RunUnitFileLock.Outcome.Unavailable) : ColumnLockProtocol
    {
        private protected override ColumnRequest? Begin(string hostPath, ExistingSharingColumn own, IDisposable? supersedes,
            out RunUnitFileLock.Outcome outcome)
        {
            outcome = failure;
            return request;
        }
    }

    private static (RunUnitFileLock.Outcome Outcome, IDisposable? Hold) Establish(Scripted? request,
        RunUnitFileLock.Outcome failure = RunUnitFileLock.Outcome.Unavailable)
    {
        var outcome = new ScriptedHost(request, failure).Establish("file", ExistingSharingColumn.AllOtherInput, false, Refused, null, out var hold);
        return (outcome, hold);
    }

    public static TheoryData<string, string, string, string> Arms => new()
    {
        // Published: the test decides, and only a request no other holder refuses is kept.
        { "Published", "Ok", "Held", "publish test keep" },
        { "Published", "Held", "Refused", "publish test abandon" },
        { "Published", "Unavailable", "Unavailable", "publish test abandon" },
        // Exhausted: no request is refused for failing to publish, but a holder it can see refuses it.
        { "Exhausted", "Held", "Refused", "publish test abandon" },
        { "Exhausted", "Ok", "Unavailable", "publish test abandon" },
        { "Exhausted", "Unavailable", "Unavailable", "publish test abandon" },
        // Unavailable: nothing is tested. Conflict: refused without a test.
        { "Unavailable", "Held", "Unavailable", "publish abandon" },
        { "Conflict", "Ok", "Refused", "publish abandon" },
    };

    [Theory]
    [MemberData(nameof(Arms))]
    public void EveryArmOfThePublicationAndTheTestMapsToOneOutcome(string publication, string others, string outcomeName, string steps)
    {
        var expected = Enum.Parse<RunUnitFileLock.Outcome>(outcomeName);
        var request = new Scripted(Enum.Parse<ColumnPublication>(publication), Enum.Parse<RegionLockResult>(others));
        var (outcome, hold) = Establish(request);
        Assert.Equal(expected, outcome);
        Assert.Equal(steps, string.Join(' ', request.Asked));
        Assert.Equal(expected == RunUnitFileLock.Outcome.Held ? Scripted.Hold : null, hold);
    }

    [Theory]
    [InlineData(nameof(RunUnitFileLock.Outcome.Unavailable))]
    [InlineData(nameof(RunUnitFileLock.Outcome.Refused))]
    public void AHostThatCannotBeginAnswersItsOwnOutcomeAndHoldsNothing(string failureName)
    {
        var failure = Enum.Parse<RunUnitFileLock.Outcome>(failureName);
        var (outcome, hold) = Establish(null, failure);
        Assert.Equal(failure, outcome);
        Assert.Null(hold);
    }

    public static TheoryData<string, Exception> Faults => new()
    {
        { "publish", new IOException("the medium refused") },
        { "test", new UnauthorizedAccessException("the directory may not be listed") },
        { "keep", new IOException("the old column would not go") },
        { "publish", new ArgumentException("no such path") },
        { "test", new NotSupportedException("no locks here") },
    };

    /// <summary>A host failure at any step is Unavailable, and a request that did not stand is abandoned — a failing KEEP
    /// included, so nothing this request added is left behind and no hold is answered.</summary>
    [Theory]
    [MemberData(nameof(Faults))]
    public void AHostFailureAtAnyStepIsUnavailableAndAbandonsTheRequest(string step, Exception fault)
    {
        var request = new Scripted(ColumnPublication.Published, RegionLockResult.Ok, fault, step);
        var (outcome, hold) = Establish(request);
        Assert.Equal(RunUnitFileLock.Outcome.Unavailable, outcome);
        Assert.Null(hold);
        Assert.Equal("abandon", request.Asked[^1]);
    }

    /// <summary>An exception the protocol does not own (a defect, not a host failure) is not swallowed.</summary>
    [Fact]
    public void ADefectIsNotReadAsAnUnavailableHost()
    {
        var request = new Scripted(ColumnPublication.Published, RegionLockResult.Ok, new InvalidOperationException("defect"), "test");
        Assert.Throws<InvalidOperationException>(() => Establish(request));
        Assert.Equal("publish test abandon", string.Join(' ', request.Asked));
    }
}
