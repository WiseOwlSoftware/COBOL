// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// <c>cobol vscode install</c> and <c>cobol vscode uninstall</c>: the syntax coloring of COBOL source for Visual Studio Code, whose
/// extension (editors/vscode/) stands beside the command as a .vsix file (docs/rearchitecture/DESIGN-USER-DOCUMENTATION.md section 6). Installing a .NET tool
/// runs no step of the package, so the user asks for it here; nothing else of the compiler starts this. The editor's own
/// command does the work and its settings are not touched.
/// </summary>
internal static partial class VsCodeCommand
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

    /// <summary>How long one run of an editor's command may take. Installing takes seconds; a command that waits for something is stopped.</summary>
    private static readonly TimeSpan Limit = TimeSpan.FromMinutes(5);

    /// <summary>The verb's own command tree (see <see cref="Program.Parse"/>). <paramref name="environment"/> reads an environment variable
    /// (the process's when null), so a test says where the editors are; <paramref name="limit"/> is <see cref="Limit"/> when null.</summary>
    internal static RootCommand BuildParser(TextWriter? output = null, TextWriter? error = null, Func<string, string?>? environment = null, TimeSpan? limit = null)
    {
        environment ??= Environment.GetEnvironmentVariable;
        var editorOption = new Option<string?>("--editor")
        {
            Description = "The editor's command, a name on PATH or a file (default: Visual Studio Code, its Insiders edition and VSCodium, "
                + "each one that is on PATH or in its usual folder).",
            HelpName = "FILE",
        };
        editorOption.Validators.Add(result =>
        {
            if (result.GetValueOrDefault<string?>() is { } named && string.IsNullOrWhiteSpace(named)) result.AddError("--editor names no command.");
        });
        var forceOption = new Option<bool>("--force")
        {
            Description = "Install it beside another COBOL extension too. Two of them compete for the same files.",
        };
        var install = new Command("install", "Install the extension that comes with this compiler.") { editorOption, forceOption };
        install.SetAction(parse => Install(parse.GetValue(editorOption), environment, parse.GetValue(forceOption), Session()));
        var uninstall = new Command("uninstall", "Remove the extension.") { editorOption };
        uninstall.SetAction(parse => Uninstall(parse.GetValue(editorOption), environment, Session()));

        var root = new RootCommand(Description);
        root.Subcommands.Add(new Command(Name, Description) { install, uninstall });
        return root;

        EditorSession Session() => new(output ?? Console.Out, error ?? Console.Error, limit ?? Limit);
    }

    private static int Install(string? named, Func<string, string?> environment, bool besideAnother, EditorSession session)
    {
        var editors = Found(named, environment);
        if (editors.Count == 0)
        {
            session.Error.WriteLine($"cobol: {NotFound(named)} Or install the extension by hand: in the Extensions view choose "
                + "\"Install from VSIX...\" and this file:");
            session.Error.WriteLine($"  {ExtensionFile}");
            return NotDoneExitCode;
        }
        int status = 0;
        foreach (var editor in editors)
        {
            if (Extensions(editor, session) is not { } installed) status = NotDoneExitCode;
            else if (!besideAnother && installed.FirstOrDefault(IsOtherCobolExtension) is { } other)
            {
                session.Error.WriteLine($"cobol: {editor.Name} has the COBOL extension {other}. The two would compete for the same files, so nothing was changed. "
                    + $"Remove it (Extensions view) or run cobol {Name} install --force.");
                status = NotDoneExitCode;
            }
            else if (session.Run(editor.Command, "--install-extension", ExtensionFile, "--force") is null)
            {
                status = NotDoneExitCode;
                if (IsWindowsEditorOnLinux(editor.Command))
                    session.Error.WriteLine($"cobol: {editor.Command} is an editor installed in Windows. It takes a file of Linux only when it has the extension "
                        + $"WSL (ms-vscode-remote.remote-wsl): install that, or run cobol {Name} install in Windows.");
            }
            else session.Output.WriteLine($"{editor.Name} now colors COBOL source (.cob, .cbl, .cobol, .cpy). To remove the extension: cobol {Name} uninstall");
        }
        return status;
    }

    private static int Uninstall(string? named, Func<string, string?> environment, EditorSession session)
    {
        var editors = Found(named, environment);
        if (editors.Count == 0)
        {
            session.Error.WriteLine($"cobol: {NotFound(named)}");
            return NotDoneExitCode;
        }
        int status = 0;
        foreach (var editor in editors)
        {
            if (Extensions(editor, session) is not { } installed) status = NotDoneExitCode;
            else if (!installed.Contains(ExtensionId, StringComparer.OrdinalIgnoreCase)) session.Output.WriteLine($"{editor.Name} does not have the extension {ExtensionId}.");
            else if (session.Run(editor.Command, "--uninstall-extension", ExtensionId) is null) status = NotDoneExitCode;
            else session.Output.WriteLine($"The extension {ExtensionId} was removed from {editor.Name}.");
        }
        return status;
    }

    private static string NotFound(string? named) => named is null
        ? "Visual Studio Code was not found on PATH or in its usual folder. Name its command with --editor."
        : $"--editor {named}: there is no such command{(IsBareName(named) ? " on PATH" : "")}.";

    /// <summary>Whether <paramref name="id"/> is an extension of another publisher that takes the COBOL files. An id is all the editor's
    /// list gives, and every COBOL extension but IBM's says so in it.</summary>
    private static bool IsOtherCobolExtension(string id) =>
        !id.Equals(ExtensionId, StringComparison.OrdinalIgnoreCase)
        && (id.Contains("cobol", StringComparison.OrdinalIgnoreCase) || id.Equals("ibm.zopeneditor", StringComparison.OrdinalIgnoreCase));

    /// <summary>Whether <paramref name="command"/> is an editor installed in Windows and asked from the Windows Subsystem for Linux, whose PATH
    /// holds the folders of Windows too: its installation, the folder above the command's, has a program of Windows.</summary>
    private static bool IsWindowsEditorOnLinux(string command)
    {
        if (OperatingSystem.IsWindows() || Path.GetDirectoryName(Path.GetDirectoryName(command)) is not { } installation) return false;
        try
        {
            return Directory.EnumerateFiles(installation, "*.exe").Any();
        }
        catch (Exception e) when (e is UnauthorizedAccessException or IOException)
        {
            return false;   // a folder that cannot be listed: the editor's own complaint is what there is to say
        }
    }

    /// <summary>The editors to ask, each with the full path of its command: the one <paramref name="named"/>, or every one that is found.</summary>
    private static List<Editor> Found(string? named, Func<string, string?> environment)
    {
        // Full paths alone: with an entry such as "." a file of the folder the user stands in would be the editor.
        var path = PathFolders(environment("PATH") ?? "").Where(Path.IsPathFullyQualified).ToList();
        if (named is not null)
            return (IsBareName(named) ? First(path, named) : Runnable(Path.GetFullPath(named))) is { } only ? [new(only, only)] : [];

        string?[] installations = OperatingSystem.IsWindows()
            ? [environment("LOCALAPPDATA") is { Length: > 0 } local ? Path.Combine(local, "Programs") : null, environment("ProgramFiles")]
            : [];
        var usual = installations.OfType<string>().Where(Path.IsPathFullyQualified).ToList();
        var found = new List<Editor>();
        foreach (var (name, command, folder) in Editors)
            if (First(path.Concat(usual.Select(i => Path.Combine(i, folder, "bin"))), command) is { } at) found.Add(new(name, at));
        return found;
    }

    /// <summary>The entries of a PATH. On Windows quotation marks around an entry, or a part of it, are no part of its name, and a <c>;</c> between them
    /// divides nothing; elsewhere an entry is what stands between two colons.</summary>
    private static IEnumerable<string> PathFolders(string path) => !OperatingSystem.IsWindows() ? path.Split(':')
        : PathEntry.Matches(path).Select(m => m.Value.Replace("\"", "", StringComparison.Ordinal).Trim());

    [GeneratedRegex("(?:\"[^\"]*\"?|[^;\"])+")]
    private static partial Regex PathEntry { get; }

    private static bool IsBareName(string named) => Path.GetFileName(named) == named;

    private static string? First(IEnumerable<string> folders, string command) =>
        folders.Select(f => Runnable(Path.Combine(f, command))).FirstOrDefault(f => f is not null);

    /// <summary>The program <paramref name="file"/> names, or null when there is none that can run. On Windows a name without the extension of a
    /// program is that of a .cmd file; the file of just that name in an editor's folder is its script for other systems' shells.</summary>
    private static string? Runnable(string file)
    {
        if (OperatingSystem.IsWindows())
        {
            if (Path.GetExtension(file).ToUpperInvariant() is not (".CMD" or ".BAT" or ".EXE" or ".COM")) file += ".cmd";
            return File.Exists(file) ? file : null;
        }
        const UnixFileMode execute = UnixFileMode.UserExecute | UnixFileMode.GroupExecute | UnixFileMode.OtherExecute;
        return File.Exists(file) && (File.GetUnixFileMode(file) & execute) != 0 ? file : null;
    }

    private static string[]? Extensions(Editor editor, EditorSession session) =>
        session.Run(editor.Command, "--list-extensions")?.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
}
