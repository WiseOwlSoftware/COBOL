// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A PSEUDOCONSOLE RUN RETURNS AFTER ITS WHOLE TREE (DESIGN-landing-pipeline.md §3.3). <see cref="WindowsPseudoConsole"/>
/// starts its child with <c>CreateProcessW</c>, the one start that gives a pseudoconsole, and makes it the root of a tree of
/// its own before it runs (<see cref="ChildTree.Adopt"/>). A script whose last act leaves a process running (cmd's
/// <c>start /b</c>) ends before that process does. A run that returned at the script's end handed its caller a file the
/// process was still writing, and its console's close then ended the process mid-write: the shape of the file-in-use class
/// of section 1 of DESIGN-landing-pipeline.md (<c>stdout.bin</c> read while a <c>cobol</c> grandchild still held it,
/// <c>train-lane-20261201T184213Z-gate1.log</c> line 70), on the runner of the console tests. Windows only: no other
/// platform has a pseudoconsole.
/// </summary>
public sealed class WindowsPseudoConsoleTests
{
    /// <summary>The last line the script writes, so the run knows the console has rendered everything before it.</summary>
    private const string Sentinel = "RUN-COMPLETE-TREE";

    /// <summary>Writes its first line to the file it is given, keeps the file open half a second, writes its second line
    /// and ends.</summary>
    private const string Writer = """
        import sys, time
        with open(sys.argv[1], "w") as f:
            f.write("started\n")
            f.flush()
            time.sleep(0.5)
            f.write("done\n")
        """;

    [Fact]
    public void ARun_ReturnsAfterItsTree_AProcessTheScriptLeftRunningAmongIt()
    {
        if (!OperatingSystem.IsWindows()) return;   // no pseudoconsole elsewhere
        string dir = ScratchDirectory.Create("pty-tree-");
        try
        {
            string writer = Path.Combine(dir, "writer.py");
            File.WriteAllText(writer, Writer);
            string written = Path.Combine(dir, "written.txt");
            string script = Path.Combine(dir, "run.cmd");
            File.WriteAllText(script, "@echo off\r\n"
                + $"start \"\" /b \"{PythonInstrument.Interpreter.Value}\" \"{writer}\" \"{written}\"\r\n"
                + $"echo {Sentinel}\r\n");
            string cmd = Environment.GetEnvironmentVariable("ComSpec") ?? "cmd.exe";

            var (exit, _) = WindowsPseudoConsole.Run($"\"{cmd}\" /d /c call \"{script}\"", dir, "", Sentinel);

            Assert.Equal(0, exit);
            Assert.Equal("started\ndone\n", HeldFile.ReadAllText(written).ReplaceLineEndings("\n"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
