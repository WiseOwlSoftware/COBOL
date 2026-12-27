// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.Serialization;
using System.Runtime.Serialization.Json;

namespace WiseOwl.Cobol.Sdk;

/// <summary>
/// The document the compiler writes for <c>--build-report</c> (the manual's command-line reference describes it), as far as a build uses it. It is
/// read with the serializer of the platform, which .NET Framework has too: a task that brought a JSON library of its own would meet the one
/// Visual Studio has loaded.
/// </summary>
[DataContract]
internal sealed class LastCompilation
{
    [DataMember(Name = "exitCode")] public int ExitCode { get; set; }
    [DataMember(Name = "library")] public bool Library { get; set; }
    [DataMember(Name = "filesRead")] public List<string> FilesRead { get; set; } = [];
    [DataMember(Name = "directoriesRead")] public List<DirectoryListing> DirectoriesRead { get; set; } = [];
    [DataMember(Name = "notFound")] public List<string> NotFound { get; set; } = [];
    [DataMember(Name = "environment")] public List<EnvironmentValue> Environment { get; set; } = [];
    [DataMember(Name = "outputs")] public List<string> Outputs { get; set; } = [];
    [DataMember(Name = "messages")] public List<string> Messages { get; set; } = [];
    [DataMember(Name = "diagnostics")] public List<Entry> Diagnostics { get; set; } = [];

    /// <summary>A directory of the external repository, with the assemblies in it.</summary>
    [DataContract]
    internal sealed class DirectoryListing
    {
        [DataMember(Name = "path")] public string Path { get; set; } = "";
        [DataMember(Name = "files")] public List<string> Files { get; set; } = [];
    }

    /// <summary>An environment variable a directive of the source read.</summary>
    [DataContract]
    internal sealed class EnvironmentValue
    {
        [DataMember(Name = "name")] public string Name { get; set; } = "";
        [DataMember(Name = "value")] public string? Value { get; set; }
    }

    /// <summary>One diagnostic.</summary>
    [DataContract]
    internal sealed class Entry
    {
        [DataMember(Name = "severity")] public string Severity { get; set; } = "";
        [DataMember(Name = "code")] public string Code { get; set; } = "";
        [DataMember(Name = "message")] public string Message { get; set; } = "";
        [DataMember(Name = "file")] public string? File { get; set; }
        [DataMember(Name = "line")] public int Line { get; set; }
        [DataMember(Name = "column")] public int Column { get; set; }
        [DataMember(Name = "help")] public string? Help { get; set; }
    }

    /// <summary>The report at <paramref name="path"/>; null when there is none, or one that a compiler stopped part way through.</summary>
    internal static LastCompilation? Read(string path)
    {
        if (!System.IO.File.Exists(path)) return null;
        try
        {
            using var stream = System.IO.File.OpenRead(path);
            var last = (LastCompilation?)new DataContractJsonSerializer(typeof(LastCompilation)).ReadObject(stream);
            if (last is not null) last._written = System.IO.File.GetLastWriteTimeUtc(path);
            return last;
        }
        catch (SerializationException) { return null; }
    }

    /// <summary>When the report was written, which is after every other file of the compilation.</summary>
    private DateTime _written;

    /// <summary>Whether something the compilation depended on changed in a way no input's time shows: a file it read is gone, one it looked for and
    /// did not find is there now, a repository directory has other assemblies, or a variable it read has another value; or a file it wrote is gone, or
    /// was written again since, as a listing that two configurations share is.</summary>
    internal bool IsStale() =>
        ExitCode != 0
        || FilesRead.Any(f => !System.IO.File.Exists(f))
        || NotFound.Any(p => System.IO.File.Exists(p) || Directory.Exists(p))
        || DirectoriesRead.Any(d => !AssembliesIn(d.Path).SetEquals(d.Files.Except(Outputs, PathComparer.Instance)))
        || Outputs.Any(f => !System.IO.File.Exists(f) || System.IO.File.GetLastWriteTimeUtc(f) > _written)
        || Environment.Any(e => System.Environment.GetEnvironmentVariable(e.Name) != e.Value);

    /// <summary>The assemblies in a repository directory now, without those the compilation wrote there.</summary>
    private HashSet<string> AssembliesIn(string directory) =>
        new(Directory.Exists(directory) ? Directory.GetFiles(directory, "*.dll").Except(Outputs, PathComparer.Instance) : [], PathComparer.Instance);
}
