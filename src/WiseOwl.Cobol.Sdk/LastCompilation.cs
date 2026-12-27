// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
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
    [DataMember(Name = "notFound")] public List<string> NotFound { get; set; } = [];
    [DataMember(Name = "environment")] public List<EnvironmentValue> Environment { get; set; } = [];
    [DataMember(Name = "outputs")] public List<string> Outputs { get; set; } = [];
    [DataMember(Name = "diagnostics")] public List<Entry> Diagnostics { get; set; } = [];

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
            return (LastCompilation?)new DataContractJsonSerializer(typeof(LastCompilation)).ReadObject(stream);
        }
        catch (SerializationException) { return null; }
    }

    /// <summary>Whether something the compilation depended on changed in a way no file's time shows: a file it read is gone, one it looked for and
    /// did not find is there now, or a variable it read has another value.</summary>
    internal bool IsStale() =>
        ExitCode != 0
        || FilesRead.Any(f => !System.IO.File.Exists(f))
        || NotFound.Any(p => System.IO.File.Exists(p) || Directory.Exists(p))
        || Environment.Any(e => System.Environment.GetEnvironmentVariable(e.Name) != e.Value);
}
