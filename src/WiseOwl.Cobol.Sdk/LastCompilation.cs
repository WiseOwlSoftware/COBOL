// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.Serialization;
using System.Runtime.Serialization.Json;
using System.Security.Cryptography;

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
    [DataMember(Name = "digests")] public List<FileDigest> Digests { get; set; } = [];
    [DataMember(Name = "directoriesRead")] public List<DirectoryListing> DirectoriesRead { get; set; } = [];
    [DataMember(Name = "notFound")] public List<string> NotFound { get; set; } = [];
    [DataMember(Name = "environment")] public List<EnvironmentValue> Environment { get; set; } = [];
    [DataMember(Name = "outputs")] public List<string> Outputs { get; set; } = [];
    [DataMember(Name = "messages")] public List<string> Messages { get; set; } = [];
    [DataMember(Name = "diagnostics")] public List<Entry> Diagnostics { get; set; } = [];

    /// <summary>An assembly of the external repository or a file written, and the digest of its content.</summary>
    [DataContract]
    internal sealed class FileDigest
    {
        [DataMember(Name = "path")] public string Path { get; set; } = "";
        [DataMember(Name = "sha256")] public string Sha256 { get; set; } = "";

        /// <summary>Whether the file has the same content. One that is gone, or that another project's build is writing, has not.</summary>
        internal bool IsUnchanged()
        {
            try
            {
                using var stream = new FileStream(Path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
                using var hash = SHA256.Create();
                return string.Concat(hash.ComputeHash(stream).Select(b => b.ToString("x2"))) == Sha256;
            }
            catch (System.Exception e) when (e is IOException or System.UnauthorizedAccessException) { return false; }
        }
    }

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
            return (LastCompilation?)new DataContractJsonSerializer(typeof(LastCompilation)).ReadObject(stream);
        }
        catch (SerializationException) { return null; }
    }

    /// <summary>Write this compilation to <paramref name="path"/> as one that ended with <paramref name="exitCode"/>, after which the next build compiles.</summary>
    internal void WriteAsFailed(string path, int exitCode)
    {
        ExitCode = exitCode;
        using var stream = System.IO.File.Create(path);
        new DataContractJsonSerializer(typeof(LastCompilation)).WriteObject(stream, this);
    }

    /// <summary>Whether something the compilation depended on changed in a way no input's time shows: a file it read is gone, one it looked for and
    /// did not find is there now, a repository directory has other assemblies or one of another content, or a variable it read has another value; or a
    /// file it wrote is gone. What the compilation wrote is no change, and neither is the copy the build made of it in <paramref name="outputFolder"/>,
    /// which can be a repository directory. A file of the same name anywhere else is another one.</summary>
    internal bool IsStale(string outputFolder)
    {
        var own = new HashSet<string>(Outputs.Concat(Outputs.Select(f => Path.GetFullPath(Path.Combine(outputFolder, Path.GetFileName(f))))), PathComparer.Instance);
        return ExitCode != 0
            || FilesRead.Any(f => !System.IO.File.Exists(f) && !own.Contains(f))
            || NotFound.Any(p => System.IO.File.Exists(p) || Directory.Exists(p))
            || DirectoriesRead.Any(d => !new HashSet<string>(AssembliesIn(d.Path).Where(f => !own.Contains(f)), PathComparer.Instance).SetEquals(d.Files.Where(f => !own.Contains(f))))
            || Digests.Any(d => !own.Contains(d.Path) && !d.IsUnchanged())
            || Outputs.Any(f => !System.IO.File.Exists(f))
            || Environment.Any(e => System.Environment.GetEnvironmentVariable(e.Name) != e.Value);
    }

    /// <summary>The files the compilation wrote that still hold what it wrote. One with other content is somebody else's by now.</summary>
    internal IEnumerable<string> OutputsLeft() =>
        Digests.Where(d => Outputs.Contains(d.Path, PathComparer.Instance) && d.IsUnchanged()).Select(d => d.Path);

    private static string[] AssembliesIn(string directory) => Directory.Exists(directory) ? Directory.GetFiles(directory, "*.dll") : [];
}
