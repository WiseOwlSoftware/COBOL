// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;


/// <summary>The external repository one compilation reads (ISO §2023:8.13): the
/// <c>--repository</c> directories in the order given (the output directory when none is given) then the
/// <c>--reference</c> assemblies in order. <paramref name="OutputPath"/> is the assembly this compilation produces, which is
/// never consulted for resolution (its previous build only by <paramref name="Check"/>'s comparison).
/// <paramref name="DirectoriesNamed"/> is true when the directories were written on the command line, so one that does not
/// exist is an error (REPO-10) rather than an empty repository. <paramref name="Inputs"/> is the compilation's ambient-input
/// record: every existence probe of a named place goes through it, and the provider marks it when it consults the
/// repository.</summary>
internal sealed record RepositorySearchSpace(
    IReadOnlyList<string> Directories, bool DirectoriesNamed, IReadOnlyList<string> References, string? OutputPath, bool Check,
    IRepositoryInputs Inputs)
{
    /// <summary>No repository: an in-process bind with no output (a unit test's), which a specifier the group cannot answer
    /// leaves with nothing to search.</summary>
    public static RepositorySearchSpace None { get; } =
        new([], DirectoriesNamed: false, [], OutputPath: null, Check: false, NoCompilation.Instance);

    /// <summary>The simple name of the assembly this compilation produces (its output file's name, which is what the backend names the
    /// assembly, <c>CodeGenBackend</c>), or null for a compilation with no output path.</summary>
    public string? OutputAssemblyName => OutputPath is null ? null : Path.GetFileNameWithoutExtension(OutputPath);

    /// <summary><see cref="None"/>'s record: a bind with no compilation has no input record to mark, and names no place, so
    /// nothing probes one.</summary>
    private sealed class NoCompilation : IRepositoryInputs
    {
        public static NoCompilation Instance { get; } = new();

        public bool FileExists(string path) => throw new InvalidOperationException("the empty search space names no file");

        public bool DirectoryExists(string path) => throw new InvalidOperationException("the empty search space names no directory");

        public void RecordRepositoryRead() { }

        public void RecordRepositoryPlace(string path, bool isDirectory) { }
    }
}
