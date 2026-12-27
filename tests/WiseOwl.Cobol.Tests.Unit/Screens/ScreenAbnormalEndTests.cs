// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Screens;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The end of a run unit that is showing a screen (docs/rearchitecture/DESIGN-screen-facility.md section 4.2). The report of an
/// abnormal termination (ISO/IEC 1989:2023 §2023:14.6.12) is written on the terminal as the run unit found it: after the terminal
/// left screen mode, not into the screen. The test swaps standard error, so it runs alone.
/// </summary>
[Collection(ConsoleErrorCollection.Name)]
public sealed class ScreenAbnormalEndTests
{
    [Fact]
    public void TheReportOfAnAbnormalTerminationIsWrittenAfterTheTerminalLeftScreenMode()
    {
        var events = new List<string>();
        long status = 0;
        TextWriter saved = Console.Error;
        Console.SetError(new ReportWriter(events));
        try
        {
            RunUnit.Run(unit =>
            {
                unit.Terminal = new RecordingTerminal(events);
                ProgramTable table = unit.Programs;
                table.RegisterModule("Cobol.SCRABEND.__CobolModule", RuntimeAbi.Version.ToString(), RuntimeAbi.CallAbi, () =>
                    table.Register("SCRABEND", "SCRABEND", null, initial: false, common: false, recursive: false,
                        _ => new ShowsAScreenAndFails(), staticReset: null));
                table.RunMain("SCRABEND");
                status = unit.ExitStatus;
            });
        }
        finally
        {
            Console.SetError(saved);
        }
        Assert.Equal(["enter", "present", "leave", "report"], events);
        Assert.Equal(RunUnit.ErrorTerminationStatus, status);
    }

    /// <summary>A program that shows a screen and then meets a fatal exception condition no declarative handles.</summary>
    private sealed class ShowsAScreenAndFails : ICobolProgram
    {
        public void Call(CobolArg[] args, CobolArg? returning) => Activate();

        public void Activate()
        {
            ScreenFieldSpec[] layout =
            [
                new(-1, isGroup: false, 5, ScreenFieldCategory.Alphanumeric, ScreenAttributes.None, ScreenBehavior.Output,
                    new ScreenOperand(ScreenPositionKind.Absolute, 1, -1), new ScreenOperand(ScreenPositionKind.Absolute, 1, -1),
                    default, default, 0),
            ];
            new CobolScreen(layout, new ScreenAttributeSettings(), (_, _, _) => "HELLO", (_, _, _, _) => ScreenConditions.None, (_, _) => true, _ => 0, _ => "HELLO",
                decimalPointIsComma: false, currencySigns: "$").Display(0, 1, 1);
            throw new CobolCallException("the program SCRNONE is not found", "EC-PROGRAM-NOT-FOUND");
        }

        public void CloseFiles()
        {
        }
    }

    private sealed class RecordingTerminal(List<string> events) : ITerminal
    {
        public TerminalSize Size => new(4, 20);

        public bool HasKeyboard => false;

        public void EnterScreenMode(VirtualScreen screen) => events.Add("enter");

        public void Present(VirtualScreen screen) => events.Add("present");

        public TerminalKey? ReadKey() => null;

        public void Bell() => events.Add("bell");

        public void LeaveScreenMode() => events.Add("leave");
    }

    /// <summary>Standard error for the test: it notes when the report of the abnormal termination is written.</summary>
    private sealed class ReportWriter(List<string> events) : StringWriter
    {
        public override void WriteLine(string? value)
        {
            if (value is not null && value.StartsWith("abnormal run-unit termination", StringComparison.Ordinal)) events.Add("report");
            base.WriteLine(value);
        }
    }
}
