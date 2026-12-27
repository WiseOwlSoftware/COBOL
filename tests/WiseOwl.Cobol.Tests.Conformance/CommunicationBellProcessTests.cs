// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime.Communication;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The wake-up of a RECEIVE that waits (§2002:A.2.5.3 GR5 b, "execution of the run unit is suspended until data is made available") across real run units: compiled programs in processes of
/// their own over one MCS directory, with the backstop off (<c>WISEOWL_COBOL_MCS_BACKSTOP=infinite</c>), so each completed RECEIVE is a ring another process delivered. The test
/// orders every step by a line a program prints or by the receiver's row in the store, never by a delay.
/// </summary>
public sealed class CommunicationBellProcessTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("mcs-bell-");
    private readonly List<LiveProcess> _live = [];

    public CommunicationBellProcessTests() => File.WriteAllText(Path.Combine(_dir, "mcs.json"), """
        {
          "queues": [ { "name": "QA" }, { "name": "QB" } ],
          "destinations": [ { "name": "TO-A", "deliverTo": "QA" }, { "name": "TO-B", "deliverTo": "QB" } ]
        }
        """);

    public void Dispose()
    {
        foreach (var p in _live) p.Dispose();
        ScratchDirectory.Remove(_dir);
    }

    /// <summary>A run unit that does what each line it reads says: R receives from its queue without the NO DATA phrase, S sends one message, anything else ends it.</summary>
    private static string Program(string name, string queue, string destination, string text) => $"""
       IDENTIFICATION DIVISION.
       PROGRAM-ID. {name}.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CMD PIC X VALUE SPACE.
       01 BUF PIC X(8) VALUE SPACES.
       01 TXT PIC X(5) VALUE "{text}".
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS OL
           STATUS KEY IS OK
           ERROR KEY IS OE
           SYMBOLIC DESTINATION IS OD.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS Q
           TEXT LENGTH IS TL
           END KEY IS EK
           STATUS KEY IS SK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "READY".
       NEXT-P.
           ACCEPT CMD.
           IF CMD = "R" PERFORM RECEIVE-P GO TO NEXT-P.
           IF CMD = "S" PERFORM SEND-P GO TO NEXT-P.
           STOP RUN.
       RECEIVE-P.
           MOVE "{queue}" TO Q.
           RECEIVE CIN MESSAGE INTO BUF.
           DISPLAY "GOT " BUF " " SK " " TL.
       SEND-P.
           MOVE 1 TO DC.
           MOVE 5 TO OL.
           MOVE "{destination}" TO OD.
           SEND COUT FROM TXT WITH EMI.
           DISPLAY "SENT " OK.
""";

    private LiveProcess Start(string module, string queue, string destination, string text)
    {
        NonCobolElement.CompileCobol(_dir, module, Program(module, queue, destination, text), dialect: 2002, format: InitialReferenceFormat.Fixed);
        var psi = new ProcessStartInfo("dotnet", $"\"{Path.Combine(_dir, module + ".dll")}\"") { WorkingDirectory = _dir };
        psi.Environment["WISEOWL_COBOL_USER_LOCALE"] = CutRunner.LocalePin;
        psi.Environment["WISEOWL_COBOL_SYSTEM_LOCALE"] = CutRunner.LocalePin;
        psi.Environment[CutRunner.McsDirectoryVariable] = _dir;
        psi.Environment["WISEOWL_COBOL_MCS_BACKSTOP"] = "infinite";
        var live = LiveProcess.Start(psi);
        live.Companions = _live;
        _live.Add(live);
        Assert.Equal("READY", live.ExpectLine());
        return live;
    }

    /// <summary>The rows of the run units that wait, read in a statement of the test's own.</summary>
    private IReadOnlyList<McsWait> Waits()
    {
        using var store = MessageStore.OpenAt(_dir, []);
        IReadOnlyList<McsWait> waits = [];
        Assert.Equal("00", store.Run(state =>
        {
            waits = state.Waits();
            return "00";
        }, []));
        return waits;
    }

    private void AwaitTheWaiterOn(string queue)
    {
        var watch = Stopwatch.StartNew();
        while (!Waits().Any(wait => wait.Kind is EndpointKind.Queue && wait.Path[0] == queue))
        {
            Assert.True(watch.ElapsedMilliseconds < ObservationBudget.UnitMs, $"no run unit began to wait on {queue}");
            Thread.Sleep(10);
        }
    }

    [Fact]
    public void AMessageOfOneProcess_EndsTheWaitOfAnother_BothWays()
    {
        var a = Start("BELLA", "QA", "TO-B", "FROMA");
        var b = Start("BELLB", "QB", "TO-A", "FROMB");
        a.Send("R");
        AwaitTheWaiterOn("QA");
        b.Send("S");
        Assert.Equal("SENT 00", b.ExpectLine());
        Assert.Equal("GOT FROMB    00 0005", a.ExpectLine());
        b.Send("R");
        AwaitTheWaiterOn("QB");
        a.Send("S");
        Assert.Equal("SENT 00", a.ExpectLine());
        Assert.Equal("GOT FROMA    00 0005", b.ExpectLine());
        Assert.Empty(Waits());
        a.Send("E");
        b.Send("E");
        a.ExpectCleanExit();
        b.ExpectCleanExit();
    }

    /// <summary>A run unit killed while it waits: the next message for its queue finds nobody at its bell, its row goes with the sender's next statement, and the message stays for the next receiver.</summary>
    [Fact]
    public void AReceiverKilledWhileItWaits_LosesItsRow_AndNoMessage()
    {
        var a = Start("BELLK", "QA", "TO-B", "FROMK");
        var b = Start("BELLS", "QA", "TO-A", "FROMS");
        a.Send("R");
        AwaitTheWaiterOn("QA");
        a.Kill();
        b.Send("S");
        Assert.Equal("SENT 00", b.ExpectLine());
        b.Send("R");
        Assert.Equal("GOT FROMS    00 0005", b.ExpectLine());
        Assert.Empty(Waits());
        b.Send("E");
        b.ExpectCleanExit();
    }
}
