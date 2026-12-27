// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Serialization;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// What a build tool needs of a compilation, as one JSON document (<c>--build-report FILE</c>): what the compilation depended on, what it wrote
/// and what it found. The MSBuild task of <c>WiseOwl.COBOL.Sdk</c> reads it. The document is written for every compilation that began, a refused one
/// included, so its absence says that the compiler itself failed.
/// </summary>
/// <param name="Version">The version of this document's shape.</param>
/// <param name="Compiler">The compiler's version.</param>
/// <param name="ExitCode">The exit status the command ends with.</param>
/// <param name="Library">Whether the assembly has no main program.</param>
/// <param name="FilesRead">Every file read, by full path: the sources, the copybooks, the resources, the key, the response files and the assemblies of the external repository.</param>
/// <param name="Digests">Each of those assemblies and each file written, with the digest of its content. The time of an assembly says too little: a
/// copy can keep an older one, and a build that makes the same assembly again gives it a newer one. A file written that has other content by now is
/// somebody else's.</param>
/// <param name="DirectoriesRead">Every directory of the external repository, with the assemblies in it: the compilation may change when they do.</param>
/// <param name="NotFound">Every file and directory looked for in vain, by full path: the compilation may change when one of them comes to be.</param>
/// <param name="Environment">Every environment variable a directive read, with its value.</param>
/// <param name="Outputs">Every file written, by full path.</param>
/// <param name="Messages">What the compilation says besides its diagnostics: the text of each DISPLAY directive and, with <c>--timings</c>, the table.</param>
/// <param name="Diagnostics">Every diagnostic, in the order of the source.</param>
internal sealed record BuildReport(int Version, string Compiler, int ExitCode, bool Library, IReadOnlyList<string> FilesRead, IReadOnlyList<BuildReport.FileDigest> Digests,
    IReadOnlyList<BuildReport.DirectoryListing> DirectoriesRead, IReadOnlyList<string> NotFound,
    IReadOnlyList<BuildReport.EnvironmentValue> Environment, IReadOnlyList<string> Outputs, IReadOnlyList<string> Messages, IReadOnlyList<BuildReport.Entry> Diagnostics)
{
    /// <summary>The version of the shape this compiler writes.</summary>
    internal const int CurrentVersion = 1;

    /// <summary>An environment variable a directive read; no value when it was not set.</summary>
    internal sealed record EnvironmentValue(string Name, string? Value);

    /// <summary>A file by full path, with the SHA-256 digest of its content in lowercase hexadecimal digits; no digest when it is gone or another process
    /// holds it by the time the report is made, which equals no later one.</summary>
    internal sealed record FileDigest(string Path, string Sha256);

    /// <summary>A directory and the assemblies in it, by full path.</summary>
    internal sealed record DirectoryListing(string Path, IReadOnlyList<string> Files);

    /// <summary>One diagnostic.</summary>
    /// <param name="Severity"><c>error</c>, <c>warning</c> or <c>info</c>.</param>
    /// <param name="Code">Its code; empty for a fault of the command line or of the host.</param>
    /// <param name="Message">Its text.</param>
    /// <param name="File">The full path of the file it is about, or null.</param>
    /// <param name="Line">The 1-based line, or 0 for none.</param>
    /// <param name="Column">The 1-based column, or 0 for none.</param>
    /// <param name="Help">The address of its reference page, or null when it has none.</param>
    internal sealed record Entry(string Severity, string Code, string Message, string? File, int Line, int Column, string? Help);

    private static readonly JsonSerializerOptions Json = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
        WriteIndented = true,
    };

    /// <summary>The report of <paramref name="result"/>, which ends the command with <paramref name="exitCode"/> and printed <paramref name="timings"/>;
    /// <paramref name="responseFiles"/> held arguments of the command.</summary>
    internal static BuildReport Of(CompilerDriver.Result result, int exitCode, string timings, IReadOnlyList<string> responseFiles)
    {
        string[] outputs = [.. result.OutputFiles.Select(Path.GetFullPath).Distinct()];
        string[] assemblies = [.. result.Inputs.RepositoryAssemblies.Concat(result.Inputs.RepositoryDirectories.Values.SelectMany(f => f))
            .Select(Path.GetFullPath).Distinct().Except(outputs)];
        return new(
        CurrentVersion,
        typeof(BuildReport).Assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>()!.InformationalVersion,
        exitCode,
        result.Library,
        [.. result.Inputs.FilesRead.Select(Path.GetFullPath).Except(outputs).Union(assemblies).Union(responseFiles)],
        [.. assemblies.Concat(outputs).Select(f => new FileDigest(f, DigestOf(f)))],
        [.. result.Inputs.RepositoryDirectories.Select(d => new DirectoryListing(d.Key, d.Value))],
        [.. result.Inputs.Probes.Where(p => !p.Exists).Select(p => Path.GetFullPath(p.Path)).Distinct()],
        [.. result.Inputs.EnvironmentReads.Select(e => new EnvironmentValue(e.Name, e.Value)).Distinct()],
        outputs,
        [.. result.CompileOutput.Select(o => o.Text), .. timings.Split(System.Environment.NewLine).SkipLast(1)],
        [.. result.Diagnostics.Select(EntryOf)]);
    }

    /// <summary>Write the report to <paramref name="path"/>, whose directory is made when it is not there, as the assembly's is.</summary>
    internal void Write(string path)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(path))!);
        using var stream = File.Create(path);
        JsonSerializer.Serialize(stream, this, Json);
    }

    private static string DigestOf(string path)
    {
        try { return Convert.ToHexStringLower(SHA256.HashData(Frontend.Common.CompilationInputs.ReadShared(path))); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return ""; }
    }

    private static Entry EntryOf(Diagnostic d) => new(
        Diagnostic.SeverityWord(d.Severity), d.Code, d.Message,
        d.Location is { } at ? Path.GetFullPath(at.FileName) : null, d.Location?.Line + 1 ?? 0, d.Location?.Column + 1 ?? 0,
        DiagnosticHelp.HasPage(d.Code) ? DiagnosticHelp.UrlOf(d.Code) : null);
}
