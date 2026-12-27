// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using System.ComponentModel;
using System.Diagnostics;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// <c>cobol vscode install</c> and <c>cobol vscode uninstall</c>: the syntax coloring of COBOL source for Visual Studio Code, whose
/// extension (editors/vscode/) stands beside the command as a .vsix file (docs/rearchitecture/DESIGN-USER-DOCUMENTATION.md section 6). Installing a .NET tool
/// runs no step of the package, so the user asks for it here; nothing else of the compiler starts this. The editor's own
/// command does the work and its settings are not touched.
/// </summary>
internal static class VsCodeCommand
{
    /// <summary>The verb, chosen by the first word (<see cref="Program.Parse"/>).</summary>
    internal const string Name = "vscode";

    /// <summary>The exit status when an editor was not changed as asked, or none was found: POSIX sysexits EX_UNAVAILABLE.</summary>
    internal const int NotDoneExitCode = 69;

    /// <summary>The extension as its package names it (editors/vscode/package.json).</summary>
    internal const string ExtensionId = "wiseowlsoftware.wiseowl-cobol";

    /// <summary>The extension's package file, which the build writes beside the command.</summary>
    internal static readonly string ExtensionFile = Path.Combine(AppContext.BaseDirectory, "vscode", "wiseowl-cobol.vsix");

    private const string Description = "Install or remove the syntax coloring of COBOL source in Visual Studio Code.";

    /// <summary>The editors that take a Visual Studio Code extension: the name to print, the command, and the folder of an installation.</summary>
    private static readonly (string Name, string Command, string Folder)[] Editors =
    [
        ("Visual Studio Code", "code", "Microsoft VS Code"),
        ("Visual Studio Code Insiders", "code-insiders", "Microsoft VS Code Insiders"),
        ("VSCodium", "codium", "VSCodium"),
    ];

    private readonly record struct Editor(string Name, string Command);

    /// <summary>The verb's own command tree (see <see cref="Program.Parse"/>). <paramref name="environment"/> reads an environment variable
    /// (the process's when null), so a test says where the editors are.</summary>
    internal static RootCommand BuildParser(TextWriter? output = null, TextWriter? error = null, Func<string, string?>? environment = null)
    {
        environment ??= Environment.GetEnvironmentVariable;
        var editorOption = new Option<string?>("--editor")
        {
            Description = "The editor's command, where it is not one the search finds (default: Visual Studio Code, its Insiders edition and VSCodium, "
                + "each one that is on PATH or in its usual folder).",
            HelpName = "FILE",
        };
        var forceOption = new Option<bool>("--force")
        {
            Description = "Install it beside another COBOL extension too. Two of them compete for the same files.",
        };
        var install = new Command("install", "Install the extension that comes with this compiler.") { editorOption, forceOption };
        install.SetAction(parse => Install(Found(parse.GetValue(editorOption), environment), parse.GetValue(forceOption), Output(), Error()));
        var uninstall = new Command("uninstall", "Remove the extension.") { editorOption };
        uninstall.SetAction(parse => Uninstall(Found(parse.GetValue(editorOption), environment), Output(), Error()));

        var root = new RootCommand(Description);
        root.Subcommands.Add(new Command(Name, Description) { install, uninstall });
        return root;

        TextWriter Output() => output ?? Console.Out;
        TextWriter Error() => error ?? Console.Error;
    }

    private static int Install(IReadOnlyList<Editor> editors, bool besideAnother, TextWriter output, TextWriter error)
    {
        if (editors.Count == 0)
        {
            error.WriteLine("cobol: Visual Studio Code was not found on PATH or in its usual folder. Name its command with --editor, or install the "
                + "extension by hand: in the Extensions view choose \"Install from VSIX...\" and this file:");
            error.WriteLine($"  {ExtensionFile}");
            return NotDoneExitCode;
        }
        int status = 0;
        foreach (var editor in editors)
        {
            if (Extensions(editor, error) is not { } installed) status = NotDoneExitCode;
            else if (!besideAnother && installed.FirstOrDefault(IsOtherCobolExtension) is { } other)
            {
                error.WriteLine($"cobol: {editor.Name} has the COBOL extension {other}. The two would compete for the same files, so nothing was changed. "
                    + $"Remove it (Extensions view) or run cobol {Name} install --force.");
                status = NotDoneExitCode;
            }
            else if (Run(editor, error, "--install-extension", ExtensionFile, "--force") is null) status = NotDoneExitCode;
            else output.WriteLine($"{editor.Name} now colors COBOL source (.cob, .cbl, .cobol, .cpy). To remove the extension: cobol {Name} uninstall");
        }
        return status;
    }

    private static int Uninstall(IReadOnlyList<Editor> editors, TextWriter output, TextWriter error)
    {
        if (editors.Count == 0)
        {
            error.WriteLine("cobol: Visual Studio Code was not found on PATH or in its usual folder. Name its command with --editor.");
            return NotDoneExitCode;
        }
        int status = 0;
        foreach (var editor in editors)
        {
            if (Extensions(editor, error) is not { } installed) status = NotDoneExitCode;
            else if (!installed.Contains(ExtensionId, StringComparer.OrdinalIgnoreCase)) output.WriteLine($"{editor.Name} does not have the extension {ExtensionId}.");
            else if (Run(editor, error, "--uninstall-extension", ExtensionId) is null) status = NotDoneExitCode;
            else output.WriteLine($"The extension {ExtensionId} was removed from {editor.Name}.");
        }
        return status;
    }

    /// <summary>Whether <paramref name="id"/> is an extension of another publisher that takes the COBOL files. An id is all the editor's
    /// list gives, and every COBOL extension but IBM's says so in it.</summary>
    private static bool IsOtherCobolExtension(string id) =>
        !id.Equals(ExtensionId, StringComparison.OrdinalIgnoreCase)
        && (id.Contains("cobol", StringComparison.OrdinalIgnoreCase) || id.Equals("ibm.zopeneditor", StringComparison.OrdinalIgnoreCase));

    private static List<Editor> Found(string? named, Func<string, string?> environment)
    {
        if (named is not null) return [new(named, named)];
        bool windows = OperatingSystem.IsWindows();
        string[] path = (environment("PATH") ?? "").Split(Path.PathSeparator, StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        string?[] installations = windows
            ? [environment("LOCALAPPDATA") is { Length: > 0 } local ? Path.Combine(local, "Programs") : null, environment("ProgramFiles")]
            : [];
        var found = new List<Editor>();
        foreach (var (name, command, folder) in Editors)
        {
            string file = windows ? command + ".cmd" : command;
            var folders = path.Concat(installations.OfType<string>().Where(i => i.Length > 0).Select(i => Path.Combine(i, folder, "bin")));
            if (folders.Select(f => Path.Combine(f, file)).FirstOrDefault(File.Exists) is { } at) found.Add(new(name, at));
        }
        return found;
    }

    private static string[]? Extensions(Editor editor, TextWriter error) =>
        Run(editor, error, "--list-extensions")?.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);

    /// <summary>What the editor's command prints, or null, with its complaint on <paramref name="error"/>, when it does not start or fails.</summary>
    private static string? Run(Editor editor, TextWriter error, params string[] arguments)
    {
        try
        {
            using var process = Process.Start(new ProcessStartInfo(editor.Command, arguments)
            {
                RedirectStandardOutput = true,
                RedirectStandardError = true,
            })!;
            var complaint = process.StandardError.ReadToEndAsync();
            string printed = process.StandardOutput.ReadToEnd();
            process.WaitForExit();
            if (process.ExitCode == 0) return printed;
            error.WriteLine($"cobol: {editor.Command} {arguments[0]} ended with status {process.ExitCode}: {(complaint.Result + printed).Trim()}");
        }
        catch (Win32Exception refused)
        {
            error.WriteLine($"cobol: {editor.Command} did not start: {refused.Message}");
        }
        return null;
    }
}
