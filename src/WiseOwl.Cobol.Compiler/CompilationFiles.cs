// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler;

/// <summary>
/// The files one compilation writes and the files it reads, and the one rule over them: no file it writes is one it reads, and no two files
/// it writes are one. The compiler reads a source before it writes, so nothing else would stop an output from replacing the user's own text.
/// The driver asks <see cref="Conflict"/> each time it learns of more files and before it writes any, and a conflict is a fault of the
/// command line: nothing is written then, the listing included.
/// <para>A file is known by what it is, not by how its path is written (<see cref="FilePlace"/>).</para>
/// <para>Whatever is read through the compilation's gateway (<see cref="CompilationInputs"/>), by the command before it or by the compilation, is known here without being
/// named: a file the compiler comes to read needs no line of its own. <see cref="Reads"/> names one before it is read, so that a conflict is found before the
/// source is compiled, or one the gateway does not open, an assembly of the external repository.</para>
/// <para>An output the compiler gains is one more <see cref="Writes"/>; the files that go with the assembly are the back end's to name
/// (<see cref="CodeGenBackend.FilesOf"/>).</para>
/// </summary>
internal sealed class CompilationFiles(CompilationInputs inputs)
{
    /// <summary>One file as a message names it.</summary>
    private readonly record struct Named(string What, string Path, bool Written, bool Kept = false);

    private readonly Dictionary<string, Named> _files = new(StringComparer.Ordinal);

    /// <summary>What is wrong with the files named so far, for the user of the command, or null when nothing is.</summary>
    public string? Conflict
    {
        get
        {
            while (_taken < inputs.Reads.Count)
            {
                var read = inputs.Reads[_taken++];
                Reads(read.What, read.Path);
            }
            return _conflict;
        }
    }

    private string? _conflict;

    /// <summary>How many of the gateway's reads are here already.</summary>
    private int _taken;

    /// <summary>The compilation reads <paramref name="path"/>, which is <paramref name="what"/> (<c>the source file</c>).</summary>
    public void Reads(string what, string path) => Add(new Named(what, path, Written: false));

    /// <summary>The compilation writes <paramref name="path"/>, which is <paramref name="what"/> (<c>the assembly</c>). One file under one
    /// name is one file however often it is named: the runtime library is deployed once for a group and its expansions.</summary>
    /// <param name="what">What the file is, as a message names it.</param>
    /// <param name="path">The file.</param>
    /// <param name="kept">The file is there with the content it would get, so it stays as it is and may be one the compilation reads.</param>
    public void Writes(string what, string path, bool kept = false) => Add(new Named(what, path, Written: true, kept));

    /// <summary>The files an assembly written to <paramref name="outputDll"/> brings, the assembly itself called <paramref name="assembly"/>.</summary>
    public void WritesAssembly(CodeGenBackend backend, string outputDll, string assembly)
    {
        foreach (var (what, path) in backend.FilesOf(outputDll))
            Writes(what == CodeGenBackend.AssemblyItself ? assembly : what, path, AssemblyPackager.IsRuntimeInPlace(path));
    }

    private void Add(Named file)
    {
        if (CompilationInputs.FullPathOf(file.Path) is null) return;   // no file: the use of it says so
        string place = FilePlace.KeyOf(file.Path);
        if (_files.TryAdd(place, file)) return;
        var other = _files[place];
        if (other.What == file.What || !other.Written && !file.Written) return;
        if (file.Kept && !other.Written || other.Kept && !file.Written) return;
        var (output, taken) = file.Written ? (file, other) : (other, file);
        _conflict ??= taken.Written
            ? $"output path '{output.Path}' ({output.What}) is also the path of {taken.What}, '{taken.Path}': nothing was written; give the outputs different paths"
            : $"output path '{output.Path}' ({output.What}) is {taken.What} '{taken.Path}', which the compilation reads: nothing was written; give the output another path";
    }
}
