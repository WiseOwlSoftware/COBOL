// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using Microsoft.Build.Framework;
using Microsoft.Build.Utilities;

namespace WiseOwl.Cobol.Sdk;

/// <summary>
/// Starts the compiler and reports what it found as MSBuild's own errors and warnings. The compiler runs as a process of its own: it is a .NET 11
/// program, which Visual Studio's .NET Framework process cannot load, its files are then not held by a build process that stays, and a
/// build that is cancelled ends it.
/// </summary>
public sealed class CobolCompile : ToolTask
{
    private readonly List<string> _said = [];
    private LastCompilation? _result;

    /// <summary>The <c>dotnet</c> host the build runs on.</summary>
    [Required] public string Host { get; set; } = "";

    /// <summary>The compiler, its <c>cobol.dll</c>.</summary>
    [Required] public string Compiler { get; set; } = "";

    /// <summary>The command line (<see cref="CobolCommandLine"/>).</summary>
    [Required] public string CommandLineFile { get; set; } = "";

    /// <summary>The report the command line asks for.</summary>
    [Required] public string Report { get; set; } = "";

    /// <summary>The directory the project's relative paths start from.</summary>
    [Required] public string WorkingDirectory { get; set; } = "";

    /// <summary>The directory the compiler writes to.</summary>
    [Required] public string IntermediateDirectory { get; set; } = "";

    /// <summary>The project file, which an error with no place in a source is reported at.</summary>
    [Required] public string ProjectPath { get; set; } = "";

    /// <summary>Whether the assembly must start a program.</summary>
    public bool MainProgramRequired { get; set; }

    /// <inheritdoc/>
    protected override string ToolName => "dotnet";

    /// <inheritdoc/>
    protected override Encoding StandardOutputEncoding => Encoding.UTF8;

    /// <inheritdoc/>
    protected override Encoding StandardErrorEncoding => Encoding.UTF8;

    /// <inheritdoc/>
    protected override string GenerateFullPathToTool() => Host;

    /// <inheritdoc/>
    protected override string GetWorkingDirectory() => WorkingDirectory;

    /// <inheritdoc/>
    protected override string GenerateCommandLineCommands()
    {
        var line = new CommandLineBuilder();
        line.AppendSwitch("exec");
        line.AppendFileNameIfNotNull(Compiler);
        line.AppendFileNameIfNotNull("@" + Path.GetFullPath(Path.Combine(WorkingDirectory, CommandLineFile)));
        return line.ToString();
    }

    /// <inheritdoc/>
    protected override void LogToolCommand(string message) => Log.LogMessage(MessageImportance.Low, message);

    /// <summary>What the compiler prints. Its diagnostics are in the report too, so the text is shown only when there is none; the rest is
    /// what a source's DISPLAY directive wrote.</summary>
    protected override void LogEventsFromTextOutput(string singleLine, MessageImportance messageImportance)
    {
        _said.Add(singleLine);
        Log.LogMessage(MessageImportance.Low, singleLine);
    }

    /// <summary>Compile, with the report and the assemblies of the compilation before out of the way: a compiler that ends without a report has
    /// failed, and an assembly left in the directory would be a repository the new one is compared with.</summary>
    protected override int ExecuteTool(string pathToTool, string responseFileCommands, string commandLineCommands)
    {
        string report = Path.Combine(WorkingDirectory, Report), directory = Path.GetFullPath(Path.Combine(WorkingDirectory, IntermediateDirectory));
        foreach (string old in LastCompilation.Read(report)?.Outputs ?? [])
            if (PathComparer.Instance.Equals(Path.GetDirectoryName(old), directory.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar)))
                File.Delete(old);
        File.Delete(report);
        Log.LogMessage(MessageImportance.Low, File.ReadAllText(Path.Combine(WorkingDirectory, CommandLineFile)));
        int status = base.ExecuteTool(pathToTool, responseFileCommands, commandLineCommands);
        _result = LastCompilation.Read(report);
        foreach (var diagnostic in _result?.Diagnostics ?? []) Show(diagnostic);
        if (status == 0 && MainProgramRequired && _result is { Library: true })
        {
            Log.LogError(null, "COBOLSDK03", null, ProjectPath, 0, 0, 0, 0, "the project's sources define no program to start: set OutputType to Library, or add the main program");
            // The next build compiles again, and says it again.
            File.Delete(report);
        }
        return status;
    }

    /// <summary>A compiler that ended with an error it reported has said all there is to say; what it printed is the error otherwise.</summary>
    protected override bool HandleTaskExecutionErrors()
    {
        if (!Log.HasLoggedErrors)
            Log.LogError(null, "COBOLSDK05", null, ProjectPath, 0, 0, 0, 0,
                $"the COBOL compiler ended with exit status {ExitCode}: {string.Join(Environment.NewLine, _said.Where(l => l.Length > 0).Take(40))}");
        return false;
    }

    /// <summary>One diagnostic as MSBuild's. The message is an argument and not the format, whose braces would be read.</summary>
    private void Show(LastCompilation.Entry found)
    {
        string file = found.File ?? ProjectPath;
        switch (found.Severity)
        {
            case "error":
                Log.LogError(null, found.Code, null, found.Help, file, found.Line, found.Column, 0, 0, "{0}", found.Message);
                break;
            case "warning":
                Log.LogWarning(null, found.Code, null, found.Help, file, found.Line, found.Column, 0, 0, "{0}", found.Message);
                break;
            default:
                Log.LogMessage(null, found.Code, null, file, found.Line, found.Column, 0, 0, MessageImportance.Normal, "{0}", found.Message);
                break;
        }
    }
}
