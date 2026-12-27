// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>The back ends a host may compose: each is an assembly of its own that
/// derives from <see cref="CodeGenBackend"/> and that the compiler does not reference. The compiler names them here so a host's
/// selection, a diagnostic and a test speak of one set.</summary>
public enum BackendId
{
    /// <summary>Typed-native C# compiled by Roslyn (<c>WiseOwl.Cobol.Backend.CSharp</c>).</summary>
    CSharp,
    /// <summary>Direct CIL written with System.Reflection.Metadata (<c>WiseOwl.Cobol.Backend.Cil.Srm</c>).</summary>
    CilSrm,
    /// <summary>Direct CIL written with Mono.Cecil (<c>WiseOwl.Cobol.Backend.Cil.Cecil</c>).</summary>
    CilCecil,
}

/// <summary>The name of each back end: the one word a user selects it by (<c>--backend</c>) and a diagnostic
/// names it by, so the command line, a refusal and the manual speak of one set. <see cref="Auto"/> is one name more, which selects the default.</summary>
public static class BackendNames
{
    /// <summary>The name that selects <see cref="Default"/>. It names no back end of its own, so a listing, a diagnostic and a cache key say the one it stands for.</summary>
    public const string Auto = "auto";

    /// <summary>The back end a compilation uses when none is named, and the one <see cref="Auto"/> stands for.</summary>
    public const BackendId Default = BackendId.CSharp;

    /// <summary>The name of <paramref name="backend"/>.</summary>
    public static string Of(BackendId backend) => backend switch
    {
        BackendId.CSharp => "csharp",
        BackendId.CilSrm => "srm",
        BackendId.CilCecil => "cecil",
        // An enum switch cannot exclude an unnamed value (CS8524), so this arm is over an open domain.
        _ => throw new ArgumentOutOfRangeException(nameof(backend), backend, "a back end with no name"),
    };

    /// <summary>Every name that selects a back end: <see cref="Auto"/>, then each back end's own, in <see cref="BackendId"/> order.</summary>
    public static IReadOnlyList<string> All { get; } = [Auto, .. Enum.GetValues<BackendId>().Select(Of)];

    /// <summary>The back end <paramref name="name"/> selects, exactly as <see cref="All"/> spells it; false for any other text.</summary>
    public static bool TryParse(string name, out BackendId backend)
    {
        foreach (BackendId id in Enum.GetValues<BackendId>())
            if (string.Equals(Of(id), name, StringComparison.Ordinal))   // not a COBOL word: a command-line option's value
            {
                backend = id;
                return true;
            }
        backend = Default;
        return string.Equals(Auto, name, StringComparison.Ordinal);
    }
}

/// <summary>Per-compilation backend inputs: what every backend reads, so none of it is one
/// target's. The C# back end's <c>.g.cs</c> is that back end's own artifact, always written.</summary>
/// <param name="OutputPath">The output assembly path (the backend creates the directory).</param>
/// <param name="AssemblyName">The emitted assembly's simple name: the output file's base name (<c>CompilerDriver</c>
/// passes <c>Path.GetFileNameWithoutExtension(OutputPath)</c>), which names the module namespace <c>Cobol.&lt;S&gt;</c>,
/// never a PROGRAM-ID, since a group holds many units.</param>
/// <param name="Edition">The targeted edition. No back end consults it: emit is edition-agnostic, because every edition
/// diagnostic precedes emit. The contract carries it for a back end that may need it (for example, per-edition runtime feature switches).</param>
/// <param name="EmitPdb">Write a portable PDB beside the assembly (<c>&lt;out&gt;.pdb</c>) holding one sequence point per COBOL
/// statement at the place it is written (<c>BoundStatement.Span</c>): a .NET debugger steps through
/// COBOL source, and the source listing's object-code map reads each statement's code back from it. Every backend honours it.</param>
/// <param name="DocumentRoot">The directory the PDB names every source document relative to, with '/' separators: the main source's
/// directory. A PDB that named documents by full path would make the assembly's bytes depend on where the
/// source tree lies (the PE names its PDB by a hash of the PDB's content), and identical source must compile to an identical assembly in
/// any directory. Null: full paths.</param>
/// <param name="Inputs">The compilation's ambient-input record, a backend that reads anything
/// outside the bound tree (the WHEN-COMPILED clock) reads it through this, so the record stays complete.</param>
/// <param name="RepositoryReferences">The assemblies the generated code names a type of besides the framework and the runtime: those the
/// classes and interfaces of the external repository were imported from, then those of the expansions, imported or written for this
/// compilation; the backend references them beside the framework and the runtime. Not the framework reference set,
/// which every back end reads from <see cref="AssemblyPackager.ReferenceAssemblyPaths"/>. Null: none.</param>
/// <param name="Attributes">What the assembly states of itself, its version among it. The lowering gives the module the attributes, and
/// <see cref="VersionResource"/> repeats them in the image. Null: nothing, and the version is 0.0.0.0.</param>
/// <param name="Resources">The files the assembly carries. Null: none.</param>
/// <param name="StrongName">The assembly's strong name. Null: it has none.</param>
public sealed record BackendOptions(string OutputPath, string AssemblyName, EditionInfo Edition,
    bool EmitPdb = true, WiseOwl.Cobol.Frontend.Common.CompilationInputs? Inputs = null,
    IReadOnlyList<string>? RepositoryReferences = null, string? DocumentRoot = null,
    IReadOnlyList<AssemblyAttributeValue>? Attributes = null, IReadOnlyList<AssemblyResource>? Resources = null, StrongName? StrongName = null);

/// <summary>The outcome of one backend emission.</summary>
/// <param name="Success">True iff the assembly was produced.</param>
/// <param name="Diagnostics">The backend's compile diagnostics (errors, warnings and information; empty for a clean
/// emit).</param>
/// <param name="GeneratedSourcePath">The intermediate-source path, when the back end produces one (the C# back end's
/// <c>.g.cs</c>; null for a back end that writes IL directly): set even on failure (the source is written before
/// compilation, the primary debugging artifact).</param>
/// <param name="AssemblyPath">The produced assembly path on success; null on failure.</param>
/// <param name="PdbPath">The portable PDB written beside the assembly, as a full path, when <see cref="BackendOptions.EmitPdb"/>
/// asked for one and the emission succeeded; null otherwise. The listing's object-code map reads it.</param>
/// <param name="OutputFiles">every file the emission wrote, as full paths, the intermediate source, the assembly
/// and whatever packaging deployed beside it: the complete output set a build cache must store
/// and restore, stated by the component that wrote it rather than re-derived by the caller.</param>
/// <param name="Library">The assembly is a library, the group has no main program,
/// so a host loads it and nothing launches it.</param>
public sealed record BackendArtifact(bool Success, IReadOnlyList<Diagnostic> Diagnostics,
    string? GeneratedSourcePath, string? AssemblyPath, string? PdbPath, IReadOnlyList<string> OutputFiles, bool Library)
{
    /// <summary>The back end refused the program: it uses a construct the back end does not compile, and
    /// <see cref="Diagnostics"/> names each one (a CIL back end's construct families). The program is not
    /// wrong and neither is the compiler, so the driver reports <c>Outcome.BackendRefused</c>, never a back-end error.
    /// Set only on a failed artifact, and nothing was written.</summary>
    public bool Refused { get; init; }

    /// <summary>The program is past a limit of this implementation that only its generated code shows (COBOL9740: more text constants than an assembly holds; COBOL9741: more members than a class holds), which
    /// <see cref="Diagnostics"/> reports by the catalog's descriptor. No back end compiles it, so the driver reports it as it reports every limit the binder finds
    /// (COBOL7641): the source is refused. Set only on a failed artifact.</summary>
    public bool BeyondLimit { get; init; }
}

/// <summary>
/// The back-end contract: everything after the Binder phase (rendering the
/// immutable <see cref="BoundCompilation"/> to an executable) sits behind this type. A back end is an assembly of its
/// own that derives from it; the compiler references none, and the host hands the one it composed to
/// <c>CompilerDriver.Compile</c>. <see cref="Emit"/> performs no binding and no edition gating (it is
/// unreachable when any diagnostics exist). A back end deploys the program through <see cref="AssemblyPackager"/> and
/// replaces every file through <see cref="OutputFileProtocol"/>, so every back end produces one deployment.
/// <para>The type is public, so a host can hold and pass a back end, and <see cref="Emit"/> is internal, because the bound
/// tree it reads is: only an assembly the compiler grants its internals (WiseOwl.Cobol.Compiler.csproj) can be a back end.
/// An abstract class states that; an interface cannot carry an internal member a host-visible type implements.</para>
/// </summary>
public abstract class CodeGenBackend
{
    /// <summary>Which back end this is.</summary>
    public abstract BackendId Id { get; }

    /// <summary>The back end as the compilation cache keys it: a string that changes whenever what this back end would write for one source changes
    /// without its assemblies changing: its name, and a setting that divides its code otherwise. No two back ends share one, so neither's image answers for the other's.</summary>
    public virtual string Composition => BackendNames.Of(Id);

    /// <summary>What <see cref="FilesOf"/> calls the assembly.</summary>
    internal const string AssemblyItself = "the assembly";

    /// <summary>Every file this back end may write for an assembly at <paramref name="outputPath"/>, the assembly first, each with what it is. The
    /// driver holds them against the files the compilation reads before it writes one, so a file a back end writes is named here.</summary>
    internal virtual IReadOnlyList<(string What, string Path)> FilesOf(string outputPath) =>
        [(AssemblyItself, outputPath), ("its debug symbols", Path.ChangeExtension(outputPath, ".pdb")), .. AssemblyPackager.FilesOf(outputPath)];

    /// <summary>Render <paramref name="program"/> and produce the executable per <paramref name="options"/>.</summary>
    internal abstract BackendArtifact Emit(BoundCompilation program, BackendOptions options);
}
