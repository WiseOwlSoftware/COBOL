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
    /// <summary>The exit status of a command line the compiler does not take.</summary>
    private const int UsageError = 1;

    /// <summary>The status of a compilation without a report, which the compiler itself never ends with.</summary>
    private const int NoReport = -1;

    /// <summary>Its exit status for a source it refuses.</summary>
    private const int SourceError = 65;

    /// <summary>What the compiler printed on each of its streams. They are read side by side, so their lines have no order between them.</summary>
    private readonly List<string> _output = [], _errors = [];
    private LastCompilation? _result;

    /// <summary>The <c>dotnet</c> host the build runs on.</summary>
    [Required] public string Host { get; set; } = "";

    /// <summary>The compiler, its <c>cobol.dll</c>.</summary>
    [Required] public string Compiler { get; set; } = "";

    /// <summary>The command line (<see cref="CobolCommandLine"/>).</summary>
    [Required] public string CommandLineFile { get; set; } = "";

    /// <summary>The report the command line asks for.</summary>
    [Required] public string Report { get; set; } = "";

    /// <summary>The assembly the command line asks for, by full path.</summary>
    [Required] public string Assembly { get; set; } = "";

    /// <summary>The directory the project's relative paths start from.</summary>
    [Required] public string WorkingDirectory { get; set; } = "";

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

    /// <summary>The importance tells the two streams apart in <see cref="LogEventsFromTextOutput"/>.</summary>
    protected override MessageImportance StandardErrorLoggingImportance => MessageImportance.Normal;

    /// <inheritdoc/>
    protected override MessageImportance StandardOutputLoggingImportance => MessageImportance.Low;

    /// <summary>What the compiler prints is in its report too, so the text is shown only when there is none.</summary>
    protected override void LogEventsFromTextOutput(string singleLine, MessageImportance messageImportance)
    {
        (messageImportance == StandardErrorLoggingImportance ? _errors : _output).Add(singleLine);
        Log.LogMessage(MessageImportance.Low, singleLine);
    }

    /// <summary>Compile, with the report and the files of the compilation before out of the way: a compiler that ends without a report has
    /// failed, and an assembly it no longer writes would be one of its repository. The project's own assembly stays, because the compiler compares
    /// the new one with it (<c>--repository-check</c>).</summary>
    protected override int ExecuteTool(string pathToTool, string responseFileCommands, string commandLineCommands)
    {
        string report = Path.Combine(WorkingDirectory, Report);
        foreach (string old in (LastCompilation.Read(report)?.Outputs ?? []).Where(f => File.Exists(f) && !PathComparer.Instance.Equals(f, Assembly)))
            try { File.Delete(old); }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // the listing that another configuration's compiler is writing: this one says so if it cannot write it
        File.Delete(report);
        Log.LogMessage(MessageImportance.Low, File.ReadAllText(Path.Combine(WorkingDirectory, CommandLineFile)));
        int status = base.ExecuteTool(pathToTool, responseFileCommands, commandLineCommands);
        _result = LastCompilation.Read(report);
        foreach (string message in _result?.Messages ?? []) Log.LogMessage(MessageImportance.High, "{0}", message);
        // An error of the host has no code. The one the compiler refuses a source for is a main program that the sources do not define.
        string uncoded = status == SourceError && _result?.Diagnostics.All(d => d.Severity != "error" || d.Code.Length == 0) == true ? "COBOLSDK03" : "COBOLSDK05";
        foreach (var diagnostic in _result?.Diagnostics ?? []) Show(diagnostic, uncoded);
        if (status == 0 && MainProgramRequired && _result is { Library: true })
        {
            Log.LogError(null, "COBOLSDK03", null, ProjectPath, 0, 0, 0, 0, "the project's sources define no program to start: set OutputType to Library, or add the main program");
            // The build has no output, and the next one compiles again and says it again.
            foreach (string made in _result.Outputs) File.Delete(made);
            File.Delete(report);
            status = SourceError;
        }
        // A compiler that says it succeeded and leaves no report has not compiled.
        return status == 0 && _result is null ? NoReport : status;
    }

    /// <summary>A compiler that ended with an error it reported has said all there is to say; what it printed as an error is the error otherwise. What it
    /// prints on its other stream after a command line it does not take is the list of its options.</summary>
    protected override bool HandleTaskExecutionErrors()
    {
        if (!Log.HasLoggedErrors)
            Log.LogError(null, "COBOLSDK05", null, ProjectPath, 0, 0, 0, 0,
                "{0}", $"the COBOL compiler ended with exit status {ExitCode}{(ExitCode == NoReport ? " and wrote no report" : "")}: {string.Join(Environment.NewLine, (ExitCode == UsageError ? _errors : _errors.Concat(_output)).Where(l => l.Length > 0))}");
        return false;
    }

    /// <summary>One diagnostic as MSBuild's. The message is an argument and not the format, whose braces would be read. What the compiler says of its
    /// command line or of the host has no code of its own, and gets one here: <paramref name="uncoded"/> for an error.</summary>
    private void Show(LastCompilation.Entry found, string uncoded)
    {
        string file = found.File ?? ProjectPath;
        switch (found.Severity)
        {
            case "error":
                Log.LogError(null, CodeOf(found, uncoded), null, found.Help, file, found.Line, found.Column, 0, 0, "{0}", found.Message);
                break;
            case "warning":
                Log.LogWarning(null, CodeOf(found, "COBOLSDK06"), null, found.Help, file, found.Line, found.Column, 0, 0, "{0}", found.Message);
                break;
            default:
                Log.LogMessage(null, found.Code, null, file, found.Line, found.Column, 0, 0, MessageImportance.Normal, "{0}", found.Message);
                break;
        }
    }

    private static string CodeOf(LastCompilation.Entry found, string otherwise) => found.Code.Length > 0 ? found.Code : otherwise;
}
