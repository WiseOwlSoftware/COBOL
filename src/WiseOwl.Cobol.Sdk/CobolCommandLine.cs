// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.Build.Framework;
using Microsoft.Build.Utilities;

namespace WiseOwl.Cobol.Sdk;

/// <summary>
/// The project as a command line of the compiler, in the file the <c>cobol</c> command takes as <c>@file</c>: one argument on each line. The file is
/// written only when it differs from the one that is there, so its time says when anything the project tells the compiler last changed. Lines
/// that begin with <c>#</c> are no arguments: they name the compiler, and the variables that set a default of the command, so that a
/// change of either is a change of the file.
/// </summary>
public sealed class CobolCommandLine : Task
{
    private static readonly char[] Separators = [';', ',', ' ', '\t', '\r', '\n'];
    private static readonly Regex CobolCode = new("^COBOL[0-9]{4}$", RegexOptions.IgnoreCase | RegexOptions.CultureInvariant);

    /// <summary>The compiler the project names, its <c>cobol.dll</c>; empty for the package's.</summary>
    public string? Compiler { get; set; }

    /// <summary>The package that holds the compiler for the platform of the build.</summary>
    [Required] public string CompilerPackage { get; set; } = "";

    /// <summary>Its version.</summary>
    [Required] public string CompilerVersion { get; set; } = "";

    /// <summary>The folders restored packages are in.</summary>
    public string[] PackageFolders { get; set; } = [];

    /// <summary>The COBOL sources, by full path.</summary>
    public ITaskItem[] Sources { get; set; } = [];

    /// <summary>The assemblies the project references, by full path.</summary>
    public string[] References { get; set; } = [];

    /// <summary>The options the project's properties give: the option as the item, with the metadata <c>Kind</c> and <c>Value</c>.</summary>
    public ITaskItem[] Options { get; set; } = [];

    /// <summary>Further arguments, as they are written on a command line.</summary>
    public string? AdditionalOptions { get; set; }

    /// <summary><c>Exe</c> and <c>WinExe</c> start a program; every other type is a library.</summary>
    public string? OutputType { get; set; }

    /// <summary>The PROGRAM-ID of the main program; empty for the rule of <see cref="MainSource"/>.</summary>
    public string? StartupObject { get; set; }

    /// <summary>The name of the project file.</summary>
    [Required] public string ProjectName { get; set; } = "";

    /// <summary>The project file, which an error of the project is reported at.</summary>
    [Required] public string ProjectPath { get; set; } = "";

    /// <summary>The assembly to write.</summary>
    [Required] public string Output { get; set; } = "";

    /// <summary>The report to write.</summary>
    [Required] public string Report { get; set; } = "";

    /// <summary>The file to write the command line to.</summary>
    [Required] public string File { get; set; } = "";

    /// <summary>The compiler to start.</summary>
    [Output] public string CompilerPath { get; set; } = "";

    /// <inheritdoc/>
    public override bool Execute()
    {
        if (FindCompiler() is not { } compiler) return false;
        CompilerPath = compiler;
        if (Sources.Length == 0) return Refuse("COBOLSDK01", "the project has no COBOL source: add a .cob or .cbl file to its folder, or a Compile item");

        var arguments = new List<string>();
        // The files in one order on every file system.
        var sources = Sources.Select(s => s.GetMetadata("FullPath")).Distinct(PathComparer.Instance).OrderBy(s => s, StringComparer.Ordinal).ToList();
        if (OutputType is not { } type || !(Is(type, "Exe") || Is(type, "WinExe"))) arguments.Add("--library");
        else if (!string.IsNullOrWhiteSpace(StartupObject)) arguments.AddRange(["--main", StartupObject!.Trim()]);
        else if (MainSource(sources) is { } main) { sources.Remove(main); sources.Insert(0, main); }
        else return false;

        arguments.AddRange(["--output", Output, "--build-report", Report]);
        foreach (var option in Options)
            if (!Add(arguments, option.ItemSpec, option.GetMetadata("Kind"), option.GetMetadata("Value"))) return false;
        foreach (string reference in References) arguments.AddRange(["--reference", reference]);
        arguments.AddRange(sources);
        if (arguments.FirstOrDefault(a => a.IndexOf('"') >= 0) is { } quoted)
            return Refuse("COBOLSDK03", $"an argument of the compiler cannot hold a quotation mark: {quoted}");

        var text = new StringBuilder();
        var file = new FileInfo(compiler);
        text.Append("# compiler ").Append(compiler).Append(' ').Append(file.Length).Append(' ').Append(file.LastWriteTimeUtc.Ticks).Append('\n');
        foreach (var variable in Environment.GetEnvironmentVariables().Cast<DictionaryEntry>()
                     .Where(e => ((string)e.Key).StartsWith("WISEOWL_COBOL_", StringComparison.OrdinalIgnoreCase)).OrderBy(e => (string)e.Key, StringComparer.Ordinal))
            text.Append("# ").Append(variable.Key).Append('=').Append(((string?)variable.Value ?? "").Replace('\n', ' ')).Append('\n');
        foreach (string argument in arguments) text.Append('"').Append(argument).Append("\"\n");
        if (!string.IsNullOrWhiteSpace(AdditionalOptions)) text.Append(AdditionalOptions!.Trim()).Append('\n');

        if (!System.IO.File.Exists(File) || System.IO.File.ReadAllText(File) != text.ToString())
        {
            Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(File))!);
            System.IO.File.WriteAllText(File, text.ToString());
        }
        return true;
    }

    private string? FindCompiler()
    {
        if (!string.IsNullOrWhiteSpace(Compiler))
        {
            string named = Path.GetFullPath(Compiler!.Trim());
            if (System.IO.File.Exists(named)) return named;
            Refuse("COBOLSDK02", $"CobolCompilerPath names a file that does not exist: {named}");
            return null;
        }
        string package = Path.Combine(CompilerPackage.ToLowerInvariant(), CompilerVersion.ToLowerInvariant());
        var folders = PackageFolders.Where(f => !string.IsNullOrWhiteSpace(f)).Select(f => Path.Combine(f.Trim(), package, "tools")).Distinct().ToList();
        foreach (string tools in folders.Where(Directory.Exists))
            if (Directory.GetFiles(tools, "cobol.dll", SearchOption.AllDirectories).FirstOrDefault() is { } found) return Path.GetFullPath(found);
        Refuse("COBOLSDK02", $"the compiler package {CompilerPackage} {CompilerVersion} is not there: run `dotnet restore` (looked in {(folders.Count == 0 ? "no package folder" : string.Join(", ", folders))})");
        return null;
    }

    /// <summary>The source whose first program is the main program when no StartupObject names one: the only source, or the one named as the project is.</summary>
    private string? MainSource(List<string> sources)
    {
        if (sources.Count == 1) return sources[0];
        var named = sources.Where(s => Is(Path.GetFileNameWithoutExtension(s), ProjectName)).ToList();
        if (named.Count == 1) return named[0];
        Refuse("COBOLSDK03", named.Count == 0
            ? $"nothing says which program starts: the project has {sources.Count} sources, and none is named {ProjectName}.cob. Set StartupObject to the PROGRAM-ID of the main program, or OutputType to Library"
            : $"nothing says which program starts: {string.Join(" and ", named)} are both named as the project is. Set StartupObject to the PROGRAM-ID of the main program");
        return null;
    }

    private bool Add(List<string> arguments, string option, string kind, string value)
    {
        value = value.Trim();
        if (value.Length == 0) return true;
        switch (kind)
        {
            case "Value":
                arguments.AddRange([option, value]);
                return true;
            case "List":
                foreach (string part in value.Split(';').Select(p => p.Trim()).Where(p => p.Length > 0)) arguments.AddRange([option, part]);
                return true;
            case "Codes":
                foreach (string code in value.Split(Separators).Where(c => CobolCode.IsMatch(c)).Distinct(StringComparer.OrdinalIgnoreCase)) arguments.AddRange([option, code]);
                return true;
            case "Switch":
                arguments.AddRange([option, Is(value, "true") ? "on" : Is(value, "false") ? "off" : value]);
                return true;
            case "Flag" when Is(value, "true"):
                arguments.Add(option);
                return true;
            case "Flag" when Is(value, "false"):
                return true;
            case "Flag":
                return Refuse("COBOLSDK03", $"the property for the compiler's option {option} is true or false, not '{value}'");
            default:
                throw new InvalidOperationException($"the option {option} has the kind '{kind}'");
        }
    }

    private static bool Is(string a, string b) => string.Equals(a.Trim(), b, StringComparison.OrdinalIgnoreCase);

    private bool Refuse(string code, string message)
    {
        Log.LogError(null, code, null, ProjectPath, 0, 0, 0, 0, message);
        return false;
    }
}
