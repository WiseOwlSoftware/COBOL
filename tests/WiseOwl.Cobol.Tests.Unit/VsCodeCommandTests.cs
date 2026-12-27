// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using System.Diagnostics;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <c>cobol vscode</c> against commands that stand in for an editor's: which one it asks, what it hands over, and what the user reads
/// when an editor refuses, asks a question or does not end.
/// </summary>
public sealed class VsCodeCommandTests : WiseOwlCobolTestBase
{
    private const string List = "--list-extensions";
    private static readonly string InstallCall = $"--install-extension {VsCodeCommand.ExtensionFile} --force";
    private static readonly string UninstallCall = $"--uninstall-extension {VsCodeCommand.ExtensionId}";

    /// <summary>An editor's command in <paramref name="folder"/> that writes down how it is called, lists <paramref name="installed"/>, and does
    /// <paramref name="windows"/> or <paramref name="unix"/> when it is asked to change something.</summary>
    private string Editor(string folder, string command = "code", string installed = "", string windows = "exit /b 0", string unix = "exit 0")
    {
        folder = Path.Combine(TempDir, folder);
        Directory.CreateDirectory(folder);
        if (OperatingSystem.IsWindows())
            File.WriteAllText(Path.Combine(folder, command + ".cmd"), $"@echo off\r\necho %*>>\"%~dp0calls\"\r\nif \"%~1\"==\"{List}\" (\r\n"
                + string.Concat(installed.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(e => $"echo {e}\r\n")) + $"exit /b 0\r\n)\r\n{windows}\r\n");
        else
        {
            string file = Path.Combine(folder, command);
            File.WriteAllText(file, $"#!/bin/sh\necho \"$@\" >> \"$(dirname \"$0\")/calls\"\nif [ \"$1\" = {List} ]; then printf '%s\\n' {installed}; exit 0; fi\n{unix}\n");
            File.SetUnixFileMode(file, UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
        }
        return folder;
    }

    private string Refusing(string folder, string installed = "") => Editor(folder, installed: installed, windows: "echo refused\r\nexit /b 3", unix: "echo refused\nexit 3");

    private static string[] Calls(string folder) => !File.Exists(Path.Combine(folder, "calls")) ? []
        : [.. File.ReadAllLines(Path.Combine(folder, "calls")).Select(c => c.Replace("\"", "", StringComparison.Ordinal).Trim())];

    /// <summary><c>cobol vscode</c> where <paramref name="environment"/> alone says where editors are, and no run may take longer than
    /// <paramref name="limit"/>.</summary>
    private static (int Exit, string Output, string Error) Cobol(Dictionary<string, string> environment, TimeSpan? limit, params string[] args)
    {
        using StringWriter output = new(), error = new();
        int exit = VsCodeCommand.BuildParser(output, error, environment.GetValueOrDefault, limit).Parse(["vscode", .. args])
            .Invoke(new InvocationConfiguration { EnableDefaultExceptionHandler = false, Output = output, Error = error });
        return (exit, output.ToString(), error.ToString());
    }

    private static (int Exit, string Output, string Error) Cobol(string path, params string[] args) => Cobol(new() { ["PATH"] = path }, null, args);

    private static string CommandIn(string folder) => Path.Combine(folder, OperatingSystem.IsWindows() ? "code.cmd" : "code");

    // ── what it asks ─────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void Install_GivesEachEditorTheExtensionFile_AndUninstallNamesTheExtension()
    {
        string code = Editor("a", installed: "vscodevim.vim"), codium = Editor("b", "codium", VsCodeCommand.ExtensionId);
        string path = code + Path.PathSeparator + codium;
        var (exit, output, error) = Cobol(path, "install");
        Assert.Equal((0, ""), (exit, error));
        Assert.Contains($"Asking {CommandIn(code)}", output, StringComparison.Ordinal);
        Assert.Contains("Visual Studio Code now colors", output, StringComparison.Ordinal);
        Assert.Contains("VSCodium now colors", output, StringComparison.Ordinal);
        Assert.Equal([List, InstallCall], Calls(code));
        Assert.Equal([List, InstallCall], Calls(codium));

        (exit, output, error) = Cobol(path, "uninstall");
        Assert.Equal((0, ""), (exit, error));
        Assert.Contains($"Visual Studio Code does not have the extension {VsCodeCommand.ExtensionId}", output, StringComparison.Ordinal);
        Assert.Contains("was removed from VSCodium", output, StringComparison.Ordinal);
        Assert.Equal([List, InstallCall, List], Calls(code));
        Assert.Equal([List, InstallCall, List, UninstallCall], Calls(codium));
    }

    [Fact]
    public void AnotherCobolExtension_IsLeftAlone_UnlessTheUserForcesIt()
    {
        string code = Editor("a", installed: "someone.cobol vscodevim.vim");
        var (exit, output, error) = Cobol(code, "install");
        Assert.Equal(VsCodeCommand.NotDoneExitCode, exit);
        Assert.DoesNotContain("now colors", output, StringComparison.Ordinal);
        Assert.Contains("someone.cobol", error, StringComparison.Ordinal);
        Assert.Contains("--force", error, StringComparison.Ordinal);
        Assert.Equal([List], Calls(code));

        Assert.Equal(0, Cobol(code, "install", "--force").Exit);
        Assert.Equal([List, List, InstallCall], Calls(code));
    }

    /// <summary>A path is one argument whatever it holds: on Windows the editor's command is a .cmd file, whose interpreter would take
    /// <c>&amp;</c> for the end of a command and put a variable's value for <c>%OS%</c>. The names without a space are the ones .NET itself
    /// leaves without quotation marks.</summary>
    [Theory]
    [InlineData("R&D")]
    [InlineData("car^et")]
    [InlineData("a&b^c!OS!")]
    [InlineData("100%OS%x")]
    [InlineData("paren(x86)")]
    [InlineData("R&D x")]
    [InlineData("RandD&echo planted")]
    [InlineData("100%OS%x %cd%")]
    [InlineData("car^et ^& hat!OS!")]
    [InlineData("paren(x86) 'q' ;,=")]
    public void APath_ReachesTheEditorAsItIs(string folder)
    {
        string code = Editor(folder);
        string file = Path.Combine(code, "x.vsix");
        using StringWriter output = new(), error = new();
        Assert.Equal("", new EditorSession(output, error, TimeSpan.FromMinutes(5)).Run(CommandIn(code), "--install-extension", file, "--force"));
        Assert.Equal("", error.ToString());
        Assert.Equal([$"--install-extension {file} --force"], Calls(code));
    }

    // ── which editor ─────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void ThePath_IsSearchedInItsOrder_ThenTheUsualFolders()
    {
        string first = Editor("first"), second = Editor("second");
        string empty = Directory.CreateDirectory(Path.Combine(TempDir, "empty")).FullName;
        File.WriteAllText(Path.Combine(empty, "code"), "no program");   // on Windows the script for other shells, elsewhere a file that cannot run
        string path = string.Join(Path.PathSeparator, empty, first, second);
        Assert.Equal(0, Cobol(path, "install").Exit);
        Assert.Equal([List, InstallCall], Calls(first));
        Assert.Empty(Calls(second));

        if (!OperatingSystem.IsWindows()) return;
        string user = Editor(@"local\Programs\Microsoft VS Code\bin"), machine = Editor(@"machine\Microsoft VS Code\bin"),
            codium = Editor(@"machine\VSCodium\bin", "codium");
        Dictionary<string, string> usual = new() { ["PATH"] = empty, ["LOCALAPPDATA"] = Path.Combine(TempDir, "local"), ["ProgramFiles"] = Path.Combine(TempDir, "machine") };
        Assert.Equal(0, Cobol(usual, null, "install").Exit);
        Assert.Equal([List, InstallCall], Calls(user));
        Assert.Empty(Calls(machine));
        Assert.Equal([List, InstallCall], Calls(codium));
        usual["PATH"] = second;
        Assert.Equal(0, Cobol(usual, null, "install").Exit);
        Assert.Equal((2, 2, 0, 4), (Calls(second).Length, Calls(user).Length, Calls(machine).Length, Calls(codium).Length));
    }

    /// <summary>On Windows an entry may stand in quotation marks, and must when its name holds the divider; elsewhere they are part of the name.</summary>
    [Fact]
    public void AQuotedPathEntry_IsTheFolderItNames()
    {
        string code = Editor(OperatingSystem.IsWindows() ? "a;b c" : "\"a b\""), other = Editor("other");
        string entry = OperatingSystem.IsWindows() ? $"\"{code}\"" : code;
        Assert.Equal(0, Cobol(string.Join(Path.PathSeparator, Path.Combine(TempDir, "none"), entry, other), "install").Exit);
        Assert.Equal([List, InstallCall], Calls(code));
        Assert.Empty(Calls(other));
        if (!OperatingSystem.IsWindows()) return;
        Assert.Equal(0, Cobol($"\"{other}\"", "install").Exit);
        Assert.Equal([List, InstallCall], Calls(other));
    }

    [Fact]
    public void ANamedEditor_IsTheOnlyOneAsked_ByItsFileOrByItsNameOnThePath()
    {
        string code = Editor("a"), other = Editor("b c", "my-editor");
        string file = Path.Combine(other, "my-editor");   // on Windows the .cmd file of that name
        foreach (string named in new[] { file, "my-editor", Path.GetRelativePath(Directory.GetCurrentDirectory(), file) })
        {
            File.Delete(Path.Combine(other, "calls"));
            var (exit, _, error) = Cobol(code + Path.PathSeparator + other, "install", "--editor", named);
            Assert.Equal((0, ""), (exit, error));
            Assert.Equal([List, InstallCall], Calls(other));
        }
        Assert.Empty(Calls(code));
    }

    /// <summary>A file of the folder the user stands in is no editor, neither for the search nor for a name after <c>--editor</c>, and not with
    /// the folder on PATH as <c>.</c> either.</summary>
    [Fact]
    public void AFileOfTheCurrentFolder_IsNotTheEditor()
    {
        string planted = Editor("planted"), code = Editor("a");
        Assert.Equal(VsCodeCommand.NotDoneExitCode, InPlanted("."));
        Assert.Equal(VsCodeCommand.NotDoneExitCode, InPlanted(".", "--editor", "code"));
        Assert.Equal(0, InPlanted(string.Join(Path.PathSeparator, ".", code, Environment.GetEnvironmentVariable("PATH")), "--editor", "code"));
        Assert.Empty(Calls(planted));
        Assert.Equal([List, InstallCall], Calls(code));

        int InPlanted(string path, params string[] arguments)
        {
            var cobol = new ProcessStartInfo("dotnet", [typeof(VsCodeCommand).Assembly.Location, "vscode", "install", .. arguments]) { WorkingDirectory = planted };
            cobol.Environment["PATH"] = path;
            cobol.Environment["LOCALAPPDATA"] = cobol.Environment["ProgramFiles"] = "";   // the machine's own editors
            return ProcessObserver.ObserveOrThrow(cobol, runDirectory: planted).ExitCode;
        }
    }

    // ── what the user reads when it is not done ──────────────────────────────────────────────────────────────────────────

    [Fact]
    public void WithoutAnEditor_TheMessageNamesTheFileToInstallByHand()
    {
        Assert.True(File.Exists(VsCodeCommand.ExtensionFile));
        var (exit, output, error) = Cobol("", "install");
        Assert.Equal((VsCodeCommand.NotDoneExitCode, ""), (exit, output));
        Assert.Contains(VsCodeCommand.ExtensionFile, error, StringComparison.Ordinal);
        Assert.Contains("--editor", error, StringComparison.Ordinal);
        Assert.Equal(VsCodeCommand.NotDoneExitCode, Cobol("", "uninstall").Exit);

        foreach (string named in new[] { "no-such-editor", Path.Combine(TempDir, "no such editor") })
        {
            (exit, output, error) = Cobol(TempDir, "install", "--editor", named);
            Assert.Equal((VsCodeCommand.NotDoneExitCode, ""), (exit, output));
            Assert.Contains($"--editor {named}: there is no such command", error, StringComparison.Ordinal);
        }
    }

    [Theory]
    [InlineData("")]
    [InlineData(" ")]
    public void AnEmptyEditor_IsAUsageError(string named)
    {
        var (exit, _, error) = Cobol("", "install", "--editor", named);
        Assert.Equal(Program.UsageErrorExitCode, exit);
        Assert.Contains("--editor names no command.", error, StringComparison.Ordinal);
    }

    [Fact]
    public void AnEditorThatRefuses_IsReported()
    {
        foreach (var (verb, installed) in new[] { ("install", ""), ("uninstall", VsCodeCommand.ExtensionId) })
        {
            var (exit, output, error) = Cobol(Refusing(verb, installed), verb);
            Assert.Equal(VsCodeCommand.NotDoneExitCode, exit);
            Assert.DoesNotContain("now colors", output, StringComparison.Ordinal);
            Assert.DoesNotContain("was removed", output, StringComparison.Ordinal);
            Assert.Contains("ended with status 3: refused", error, StringComparison.Ordinal);
            Assert.DoesNotContain("installed in Windows", error, StringComparison.Ordinal);
        }
    }

    /// <summary>In the Windows Subsystem for Linux the PATH holds the editor of Windows too, which refuses a file of Linux.</summary>
    [Fact]
    public void AnEditorOfWindows_AskedFromLinux_IsExplained()
    {
        if (OperatingSystem.IsWindows()) return;
        string bin = Refusing("Microsoft VS Code/bin");
        File.WriteAllText(Path.Combine(TempDir, "Microsoft VS Code", "Code.exe"), "");
        string error = Cobol(bin, "install").Error;
        Assert.Contains("ms-vscode-remote.remote-wsl", error, StringComparison.Ordinal);

        // An installation whose folder may be passed through and not listed.
        bin = Refusing("closed/bin");
        string closed = Path.Combine(TempDir, "closed");
        File.SetUnixFileMode(closed, UnixFileMode.UserExecute);
        try
        {
            Assert.Contains("ended with status 3: refused", Cobol(bin, "install").Error, StringComparison.Ordinal);
        }
        finally
        {
            File.SetUnixFileMode(closed, UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
        }
    }

    /// <summary>A question finds the end of the input, and the user reads it.</summary>
    [Fact]
    public void AnEditorThatAsksAQuestion_GetsNoAnswer()
    {
        string code = Editor("a", windows: "set /p answer=Continue anyway? [y/N] \r\nif not \"%answer%\"==\"y\" exit /b 1",
            unix: "printf 'Continue anyway? [y/N] ' >&2\nread -r answer\n[ \"$answer\" = y ] || exit 1");
        var (exit, _, error) = Cobol(code, "install");
        Assert.Equal(VsCodeCommand.NotDoneExitCode, exit);
        Assert.Contains("Continue anyway? [y/N]", error, StringComparison.Ordinal);
    }

    /// <summary>The editor holds a file open (on Windows) or has written down its process (elsewhere), so the test sees whether it is gone. A minute
    /// ends it in any case.</summary>
    [Fact]
    public void AnEditorThatDoesNotEnd_IsStopped()
    {
        string code = Editor("a", windows: "(for /l %%i in (1,1,60) do ping -n 2 127.0.0.1 >nul) 9>\"%~dp0held\"",
            unix: "echo $$ > \"$(dirname \"$0\")/held\"\ni=0; while [ $i -lt 60 ]; do sleep 1; i=$((i+1)); done");
        var (exit, output, error) = Cobol(new() { ["PATH"] = code }, TimeSpan.FromSeconds(10), "install");
        Assert.Equal(VsCodeCommand.NotDoneExitCode, exit);
        Assert.Contains($"Asking {CommandIn(code)} (--install-extension)", output, StringComparison.Ordinal);
        Assert.Contains("did not end within", error, StringComparison.Ordinal);
        string held = Path.Combine(code, "held");
        Assert.True(File.Exists(held), "the editor ran");
        Assert.True(SpinWait.SpinUntil(() => IsGone(held), TimeSpan.FromSeconds(20)), "the editor still runs");

        static bool IsGone(string held)
        {
            try
            {
                if (OperatingSystem.IsWindows()) File.Open(held, FileMode.Open, FileAccess.ReadWrite, FileShare.None).Dispose();
                else Process.GetProcessById(int.Parse(File.ReadAllText(held), System.Globalization.CultureInfo.InvariantCulture)).Dispose();
                return OperatingSystem.IsWindows();
            }
            catch (IOException) { return false; }
            catch (ArgumentException) { return true; }
        }
    }

    /// <summary>An editor that has ended is judged by its status and what it printed, though a helper it started holds its output open.</summary>
    [Fact]
    public void AHelperThatOutlivesTheEditor_DoesNotMakeItFail()
    {
        string code = Editor("a");
        string helper = Path.Combine(code, "helper.cmd"), stop = Path.Combine(code, "stop"), ended = Path.Combine(code, "ended");
        string command = CommandIn(code);
        if (OperatingSystem.IsWindows())
        {
            File.WriteAllText(helper, "@echo off\r\nfor /l %%i in (1,1,120) do if not exist \"%~dp0stop\" ping -n 2 127.0.0.1 >nul\r\necho x>\"%~dp0ended\"\r\nexit\r\n");
            File.WriteAllText(command, "@echo off\r\nstart \"\" /b cmd /c \"%~dp0helper.cmd\"\r\necho someone.cobol\r\nexit /b 0\r\n");
        }
        else
            File.WriteAllText(command, "#!/bin/sh\nd=$(dirname \"$0\")\n(i=0; while [ $i -lt 120 ] && [ ! -e \"$d/stop\" ]; do sleep 1; i=$((i+1)); done; echo x > \"$d/ended\") &\necho someone.cobol\nexit 0\n");
        try
        {
            using StringWriter output = new(), error = new();
            string? printed = new EditorSession(output, error, TimeSpan.FromSeconds(60)).Run(command, List);
            Assert.False(File.Exists(ended), "the helper outlives the editor");
            Assert.Equal(("someone.cobol", ""), (printed?.Trim(), error.ToString()));
        }
        finally
        {
            File.WriteAllText(stop, "");
            SpinWait.SpinUntil(() => File.Exists(ended), TimeSpan.FromSeconds(30));
        }
    }
}
