// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>
/// The one gateway for every ambient input a compilation reads: the files it opens, the paths it probes, the
/// environment variables it consults and the wall clock. Each
/// read goes through a method here, which performs it and records it, so after a compile the record names every
/// fact outside the source text and the options that the compiler's output depended on: the dependency list a
/// build tool needs (the <c>gcc -MD</c> depfile shape) and the key a compiled-program cache needs.
/// <para>A read that bypasses this class is an input no cache and no incremental build can see. An ambient-read
/// call outside this file that is not a compilation input says why on its line
/// (<c>// not a compilation input: …</c>).</para>
/// <para>One instance per compilation; not thread-safe (a compilation is single-threaded).</para>
/// </summary>
public sealed class CompilationInputs : IRepositoryInputs
{
    private readonly List<InputFile> _reads = [];
    private readonly List<InputProbe> _probes = [];
    private readonly List<EnvironmentRead> _environment = [];

    /// <summary>The record of a compilation a store of earlier outputs replays instead of running: the files it read, the probes it
    /// made and the environment variables it consulted, as the first run recorded them and the store verified them. The clock and
    /// the external repository are no part of it: a compilation that read either is never stored
    /// (<see cref="ReadsCompilationTime"/>, <see cref="ReadsRepository"/>), so a replayed record has read neither.</summary>
    public static CompilationInputs Replayed(IEnumerable<string> filesRead, IEnumerable<InputProbe> probes,
        IEnumerable<EnvironmentRead> environment)
    {
        var inputs = new CompilationInputs();
        inputs._reads.AddRange(filesRead.Select(f => new InputFile("the file", f)));
        inputs._probes.AddRange(probes);
        inputs._environment.AddRange(environment);
        return inputs;
    }

    /// <summary>Every file whose content was read, as a full path, in read order (the command's response files, the source,
    /// then each copybook as COPY incorporates it).</summary>
    public IReadOnlyList<string> FilesRead => [.. _reads.Select(r => r.Path)];

    /// <summary>The files of <see cref="FilesRead"/>, each with what it is: no output may replace one.</summary>
    public IReadOnlyList<InputFile> Reads => _reads;

    /// <summary>Read a file of words of the command line (<c>@FILE</c>), before there is a compilation.</summary>
    public string ReadCommandWords(string path) => ReadCommandText("the response file", path);

    /// <summary>Read a text file the command works from, such as the manifest of a batch.</summary>
    /// <param name="what">What the file is, as a message names it.</param>
    /// <param name="path">The file.</param>
    public string ReadCommandText(string what, string path)
    {
        using var text = new StreamReader(new MemoryStream(ReadFile(what, path)));
        return text.ReadToEnd();
    }

    /// <summary>Every existence probe and its answer, including the ones that found nothing. A copybook search
    /// that missed <c>dir1/X.cpy</c> and found <c>dir2/X.cpy</c> resolves differently the moment the first file
    /// appears, so an absent answer is as much an input as a present one.</summary>
    public IReadOnlyList<InputProbe> Probes => _probes;

    /// <summary>Every environment variable consulted and the value it had, <c>null</c> when it was unset, ISO
    /// §2023:7.3.11.4 GR4: a <c>&gt;&gt;DEFINE … PARAMETER</c> value "is obtained from the operating environment".</summary>
    public IReadOnlyList<EnvironmentRead> EnvironmentReads => _environment;

    /// <summary>True once the compilation read the wall clock: the WHEN-COMPILED stamp (§2023:15.99.3 RV2) is baked
    /// into the program, so its output is a function of when it was compiled, not only of its inputs.</summary>
    public bool ReadsCompilationTime { get; private set; }

    /// <summary>True once the compilation consulted the external repository (ISO §2023:8.13):
    /// it listed a repository directory or read an assembly's repository record, so its answers depend on which compiled
    /// assemblies exist there, a directory's whole listing, which no probe of this record states. A dependency record
    /// cannot replay that, so such a compilation is never served from a store of earlier outputs. A group that answers
    /// every specifier itself consults nothing. <c>--repository-check</c>'s comparison with the previous build of the
    /// output (§2023:9.2 (a)) sets it only when it REPORTS a difference or a skew: a finding about a file the compilation then
    /// replaces is one no replay over another previous build would repeat.</summary>
    public bool ReadsRepository { get; private set; }

    /// <summary>Record that the compilation consulted the external repository (<see cref="ReadsRepository"/>).</summary>
    public void RecordRepositoryRead() => ReadsRepository = true;

    private readonly Dictionary<string, IReadOnlyList<string>> _repositoryDirectories = new(StringComparer.Ordinal);
    private readonly List<string> _repositoryAssemblies = [];

    /// <summary>Every directory of the external repository the compilation looked in, with the assemblies in it then, all by full path. Any of them, and one
    /// that comes to be there, can change what the compilation finds.</summary>
    public IReadOnlyDictionary<string, IReadOnlyList<string>> RepositoryDirectories => _repositoryDirectories;

    /// <summary>Every assembly of the external repository the compilation named by its file, by full path.</summary>
    public IReadOnlyList<string> RepositoryAssemblies => _repositoryAssemblies;

    /// <inheritdoc/>
    public void RecordRepositoryPlace(string path, bool isDirectory)
    {
        path = Path.GetFullPath(path);
        if (!isDirectory) _repositoryAssemblies.Add(path);
        else if (!_repositoryDirectories.ContainsKey(path))
            _repositoryDirectories.Add(path, AssembliesIn(path));

        // A directory the user may not list holds nothing for this compilation, as one that is not there.
        static IReadOnlyList<string> AssembliesIn(string directory)
        {
            try { return Directory.Exists(directory) ? [.. Directory.GetFiles(directory, "*.dll").Order(StringComparer.Ordinal)] : []; }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return []; }
        }
    }

    /// <summary>Whether <see cref="ReadSourceText"/> records the SHA-256 digest of every file it reads
    /// (<see cref="FileDigests"/>): set by a compilation that writes a listing, which names each file it lists by its digest;
    /// no other compilation pays for the hash.</summary>
    public bool DigestsFiles { get; set; }

    private readonly Dictionary<string, string> _digests = new(StringComparer.Ordinal);

    /// <summary>The lowercase hexadecimal SHA-256 digest of the bytes of every file read, by full path, when
    /// <see cref="DigestsFiles"/> is set; empty otherwise.</summary>
    public IReadOnlyDictionary<string, string> FileDigests => _digests;

    private readonly Dictionary<string, DecodedSourceText> _texts = new(StringComparer.Ordinal);

    /// <summary>Read the bytes of a source or library text file and make them characters, recording its full path (and,
    /// when <see cref="DigestsFiles"/> is set, its digest). The bytes become characters in <see cref="SourceTextDecoder"/>
    /// and nowhere else (docs/conformance/7, Annex A.1 items 25 and 26). A file is read once per compilation, so every COPY of a
    /// library text brings in the same characters whatever happens to the file meanwhile. What the reading found is
    /// reported by <see cref="Diagnostics.SourceTextFindings.Read"/>, the one funnel every reader of a source or library
    /// text goes through: this record holds no diagnostics (it is a common type, below the diagnostics layer).</summary>
    /// <param name="what">What the file is, as a message names it (<c>the source file</c>).</param>
    /// <param name="path">The file.</param>
    /// <exception cref="UnreadableInputException">The host does not give the file's content.</exception>
    public DecodedSourceText ReadSourceText(string what, string path)
    {
        if (_texts.TryGetValue(path, out var known)) return known;
        byte[] bytes = ReadFile(what, path);
        var decoded = SourceTextDecoder.Decode(bytes);
        if (DigestsFiles) _digests[Path.GetFullPath(path)] = Convert.ToHexStringLower(System.Security.Cryptography.SHA256.HashData(bytes));
        return _texts[path] = decoded;
    }

    /// <summary>Read the bytes of a file, such as a resource the assembly carries, recording its full path.</summary>
    /// <param name="what">What the file is, as a message names it (<c>the resource file</c>).</param>
    /// <param name="path">The file.</param>
    /// <exception cref="UnreadableInputException">The host does not give the file's content: another program holds it, the user may not read it, it
    /// is gone, or the path names no file.</exception>
    public byte[] ReadFile(string what, string path)
    {
        byte[] bytes;
        try { bytes = ReadShared(path); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException or NotSupportedException)
        {
            throw new UnreadableInputException(what, path, e);
        }
        _reads.Add(new InputFile(what, Path.GetFullPath(path)));
        return bytes;
    }

    /// <summary>The bytes of <paramref name="path"/>, read through a handle that shares read, write and delete: a
    /// compilation reads its input as it is when it reads it, so another process's open of the file must not refuse the read.
    /// <c>File.ReadAllBytes</c> shares read only, so a file another handle holds with write or delete access is refused with
    /// "being used by another process". A <c>File.Move</c> that has just placed the file still holds such a handle after its
    /// name is visible (a writer's write-then-rename, an editor's atomic save, the test harness's staged source), so a read
    /// right after a move is refused without this share and succeeds with it. The repository reader takes the same
    /// share (<c>RepositoryIndex.Open</c>). One mechanism: every other read of a file another process may place by a move (the
    /// compiled-program cache's key, verify and store reads of a staged source, a test medium's snapshot of a file) calls
    /// this one, so a reader that hashes what the compiler reads reads it as the compiler does.</summary>
    public static byte[] ReadShared(string path)
    {
        using var stream = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
        using var bytes = new MemoryStream(stream.CanSeek ? (int)Math.Min(stream.Length, int.MaxValue) : 0);
        stream.CopyTo(bytes);
        return bytes.ToArray();
    }

    /// <summary>The full path <paramref name="path"/> means, or null when it names no place of any host: it is empty, holds a NUL character or is
    /// longer than the host's longest. The one question before a path a user wrote is used.</summary>
    public static string? FullPathOf(string path)
    {
        if (path.Length == 0 || path.Contains('\0')) return null;
        try { return Path.GetFullPath(path); }
        catch (PathTooLongException) { return null; }
    }

    /// <summary>Probe whether a file exists, recording the answer. A path that names no place (<see cref="FullPathOf"/>) names no file, now or
    /// later, so there is nothing to record.</summary>
    public bool FileExists(string path)
    {
        if (FullPathOf(path) is not { } full) return false;
        bool exists = File.Exists(path);
        _probes.Add(new InputProbe(full, IsDirectory: false, exists));
        return exists;
    }

    private readonly Dictionary<string, string?> _located = new(StringComparer.Ordinal);

    /// <summary>Probe whether a file exists and, when it does, return its path with the final component spelled as the
    /// directory entry spells it (<see cref="EntryName"/>) and the directory part as <paramref name="path"/> writes it: on a
    /// case-insensitive file system <c>gr9dbook.CPY</c> finds
    /// <c>gr9dbook.cpy</c>, and a diagnostic, a line map or a dependency record must name the file that was read, not
    /// the spelling that was probed. Null when no such file exists. The probe is recorded, with the entry's spelling, which the
    /// compiler's output names. One path is probed once per compilation: a library text copied many times is found once.</summary>
    public string? LocateFile(string path)
    {
        if (_located.TryGetValue(path, out var known)) return known;
        if (FullPathOf(path) is not { } full) return null;
        bool exists = File.Exists(path);
        string? entry = exists ? EntryName(path) : null;
        _probes.Add(new InputProbe(full, IsDirectory: false, exists, entry));
        return _located[path] = !exists ? null
            : entry is null ? path
            : string.Concat(path.AsSpan(0, path.Length - Path.GetFileName(path.AsSpan()).Length), entry);
    }

    /// <summary>The name of the directory entry a file path that exists names, as the directory spells it. Where several entries
    /// differ only in case (a case-sensitive file system) the one that matches exactly is the file. Null where the listing cannot
    /// say: the directory cannot be listed, or the name holds <c>*</c> or <c>?</c>, which the listing would read as a pattern that
    /// other files match. The path as written stands then.</summary>
    public static string? EntryName(string path)
    {
        string name = Path.GetFileName(path);
        if (name.AsSpan().IndexOfAny('*', '?') >= 0) return null;
        string? directory = Path.GetDirectoryName(path);
        string? spelledAs = null;
        try
        {
            var options = new EnumerationOptions { MatchCasing = MatchCasing.CaseInsensitive, MatchType = MatchType.Simple };
            foreach (var entry in Directory.EnumerateFiles(string.IsNullOrEmpty(directory) ? "." : directory, name, options))
            {
                string entryName = Path.GetFileName(entry);
                if (string.Equals(entryName, name, StringComparison.Ordinal)) return name;   // the exact spelling is an entry
                spelledAs ??= entryName;
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return null;   // File.Exists already said the file is there
        }
        return spelledAs;
    }

    /// <summary>Probe whether a directory exists, recording the answer, as <see cref="FileExists"/> does.</summary>
    public bool DirectoryExists(string path)
    {
        if (FullPathOf(path) is not { } full) return false;
        bool exists = Directory.Exists(path);
        _probes.Add(new InputProbe(full, IsDirectory: true, exists));
        return exists;
    }

    /// <summary>The compiler process's working directory, read once per compilation (null until read): the first
    /// place of the default COBOL library (DOC-A.1-40), so the output depends on it. Each probe made
    /// there is recorded by <see cref="FileExists"/> / <see cref="DirectoryExists"/> as a full path.</summary>
    public string? WorkingDirectory { get; private set; }

    /// <summary>Read the working directory (<see cref="WorkingDirectory"/>), recording it.</summary>
    public string GetWorkingDirectory() => WorkingDirectory ??= Directory.GetCurrentDirectory();

    /// <summary>Read an environment variable, recording its name and value (null = unset).</summary>
    public string? GetEnvironmentVariable(string name)
    {
        string? value = Environment.GetEnvironmentVariable(name);
        _environment.Add(new EnvironmentRead(name, value));
        return value;
    }

    /// <summary>The injectable compile-time clock for WHEN-COMPILED (§2023:15.99.3 RV2, the compilation timestamp).
    /// One capture per compilation, shared by every unit of that compilation, which
    /// the backend bakes into the generated source as a string constant. Never invoked directly: the one read is
    /// <see cref="ReadCompilationTime"/>, which records that the compilation's output depends on the clock.
    /// It lives on the ambient-input gateway, beside the read it serves, and so below code generation (a delegate
    /// is no fact the backend input may hold).</summary>
    public static Func<DateTimeOffset> CompileClock { get; internal set; } = () => DateTimeOffset.Now;   // set only by the unit tests (InternalsVisibleTo): no public mutable static

    /// <summary>The compilation's one instant, once something has read it
    /// (<see cref="ReadCompilationTime"/>): the WHEN-COMPILED constant, the listing heading and DATE-COMPILED's replacement
    /// denote it (§1989:A.2.46.3 RV3, §2023:15.99.3 RV3). Null while nothing has read the clock.</summary>
    public DateTimeOffset? CompilationTime { get; private set; }

    /// <summary>Read the compilation time through <paramref name="clock"/> (the injectable compile-clock seam), recording
    /// that the output now depends on it. The first call of a compilation reads the clock and every later call answers the
    /// same instant (<see cref="CompilationTime"/>), so whichever reader comes first (the emitter's WHEN-COMPILED, the
    /// listing) captures it and the others agree with it.</summary>
    public DateTimeOffset ReadCompilationTime(Func<DateTimeOffset> clock)
    {
        ReadsCompilationTime = true;
        return CompilationTime ??= clock();
    }
}

/// <summary>An input whose content the host does not give (<see cref="CompilationInputs.ReadFile"/>). It is no fault of the compiler and none of the
/// source: the command says it in one line, and a COPY statement as its own diagnostic.</summary>
/// <param name="what">What the file is, as a message names it.</param>
/// <param name="path">The file, as the user wrote it.</param>
/// <param name="cause">What the host answered.</param>
public sealed class UnreadableInputException(string what, string path, Exception cause)
    : Exception($"cannot read {what} '{Shown(path)}': {cause.Message}", cause)
{
    /// <summary>The host's words.</summary>
    public string Reason { get; } = cause.Message;

    /// <summary>The path as a message can hold it: a NUL character is written out, and the middle of one longer than any file's is left out.</summary>
    public static string Shown(string path)
    {
        string visible = path.Replace("\0", "\\0", StringComparison.Ordinal);
        return visible.Length <= 1000 ? visible : $"{visible.AsSpan(0, 80)}...{visible.AsSpan(visible.Length - 40)}";
    }
}

/// <summary>One file read (<see cref="CompilationInputs.Reads"/>).</summary>
/// <param name="What">What it is, as a message names it.</param>
/// <param name="Path">Its full path.</param>
public readonly record struct InputFile(string What, string Path);

/// <summary>One existence probe of a compilation (<see cref="CompilationInputs.Probes"/>).</summary>
/// <param name="Path">The full path probed.</param>
/// <param name="IsDirectory">A directory probe (a COPY library, the NIST copy library) rather than a file probe.</param>
/// <param name="Exists">The answer the compilation acted on.</param>
/// <param name="EntryName">The name the directory gives the file found (<see cref="CompilationInputs.EntryName"/>), which the
/// compilation's diagnostics and line map write: an answer of the file system too, since a rename that changes only the case of the
/// name leaves <paramref name="Exists"/> and the file's content as they were. Null for a probe that asked for no name.</param>
public readonly record struct InputProbe(string Path, bool IsDirectory, bool Exists, string? EntryName = null);

/// <summary>One environment-variable read of a compilation (<see cref="CompilationInputs.EnvironmentReads"/>).</summary>
/// <param name="Name">The variable's name.</param>
/// <param name="Value">Its value at the read; <c>null</c> when unset.</param>
public readonly record struct EnvironmentRead(string Name, string? Value);
