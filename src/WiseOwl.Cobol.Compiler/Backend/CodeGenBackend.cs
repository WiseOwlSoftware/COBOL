// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>The back ends a host may compose (kb/Work PB6832; DESIGN-backend-abstraction): each is an assembly of its own that
/// derives from <see cref="CodeGenBackend"/> and that the compiler does not reference. The compiler names them here so a host's
/// selection, a diagnostic and a test speak of one set.</summary>
public enum BackendId
{
    /// <summary>Chooses per program (kb/Work PB6855; <c>WiseOwl.Cobol.Lowering.AutoBackend</c>): the C# back end, or the IL writer for a program whose every construct family is Lowered.
    /// While no family is Lowered it is the C# back end exactly. The default.</summary>
    Auto,
    /// <summary>Typed-native C# compiled by Roslyn (<c>WiseOwl.Cobol.Backend.CSharp</c>).</summary>
    CSharp,
    /// <summary>Direct CIL written with System.Reflection.Metadata (<c>WiseOwl.Cobol.Backend.Cil.Srm</c>; kb/Work PB6834).</summary>
    CilSrm,
    /// <summary>Direct CIL written with Mono.Cecil (<c>WiseOwl.Cobol.Backend.Cil.Cecil</c>; kb/Work PB6834).</summary>
    CilCecil,
}

/// <summary>THE NAME OF EACH BACK END (kb/Work PB6834): the one word a user selects it by (<c>--backend</c>) and a diagnostic
/// names it by, so the command line, a refusal and the manual speak of one set.</summary>
public static class BackendNames
{
    /// <summary>The name of <paramref name="backend"/>.</summary>
    public static string Of(BackendId backend) => backend switch
    {
        BackendId.Auto => "auto",
        BackendId.CSharp => "csharp",
        BackendId.CilSrm => "srm",
        BackendId.CilCecil => "cecil",
        // An enum switch cannot exclude an unnamed value (CS8524), so this arm is over an open domain.
        _ => throw new ArgumentOutOfRangeException(nameof(backend), backend, "a back end with no name"),
    };

    /// <summary>⛔ THE ONE SENTENCE that says which back end a compilation used (the <c>--timings</c> line and the listing's options
    /// section): the name of the one <paramref name="used"/>; when <c>auto</c> chose it, that <c>auto</c> did and, when it is not an IL
    /// writer, the <paramref name="reason"/>: <c>csharp (auto: no construct family is lowered to IL yet)</c>. A compilation that
    /// stopped before its back end ran used none, so it says the one <paramref name="selected"/>.</summary>
    public static string Describe(BackendId selected, BackendId? used, string? reason) =>
        used is not { } ran || ran == selected ? Of(selected)
        : reason is null ? $"{Of(ran)} ({Of(selected)})"
        : $"{Of(ran)} ({Of(selected)}: {reason})";

    /// <summary>Every back end's name, in <see cref="BackendId"/> order.</summary>
    public static IReadOnlyList<string> All { get; } = [.. Enum.GetValues<BackendId>().Select(Of)];

    /// <summary>The back end <paramref name="name"/> names, exactly as <see cref="Of"/> spells it; false for any other text.</summary>
    public static bool TryParse(string name, out BackendId backend)
    {
        foreach (BackendId id in Enum.GetValues<BackendId>())
            if (string.Equals(Of(id), name, StringComparison.Ordinal))   // not a COBOL word: a command-line option's value
            {
                backend = id;
                return true;
            }
        backend = default;
        return false;
    }
}

/// <summary>Per-compilation backend inputs (DESIGN-codegen-backend §2.2): what EVERY backend reads, so none of it is one
/// target's. The C# back end's <c>.g.cs</c> is that back end's own artifact, always written.</summary>
/// <param name="OutputPath">The output assembly path (the backend creates the directory).</param>
/// <param name="AssemblyName">The emitted assembly's simple name: the output file's base name (<c>CompilerDriver</c>
/// passes <c>Path.GetFileNameWithoutExtension(OutputPath)</c>), which names the module namespace <c>Cobol.&lt;S&gt;</c>
/// (DESIGN-external-repository §4.5) — never a PROGRAM-ID, since a group holds many units.</param>
/// <param name="Edition">The targeted edition. The C# back end does not consult it — emit is
/// edition-agnostic by the P3 pipeline contract (every edition diagnostic precedes emit) — but the seam carries
/// it for backend-neutral plumbing a future backend may need (e.g. per-edition runtime feature switches, P16).</param>
/// <param name="EmitPdb">Write a portable PDB beside the assembly (<c>&lt;out&gt;.pdb</c>) holding one sequence point per COBOL
/// statement at the place it is written (<c>BoundStatement.Span</c>; DESIGN-listing.md section 6.9): a .NET debugger steps through
/// COBOL source, and the source listing's object-code map reads each statement's code back from it. Every backend honours it.</param>
/// <param name="DocumentRoot">The directory the PDB names every source document relative to, with '/' separators: the main source's
/// directory (DESIGN-listing.md section 6.9). A PDB that named documents by full path would make the assembly's bytes depend on where the
/// source tree lies (the PE names its PDB by a hash of the PDB's content), and identical source must compile to an identical assembly in
/// any directory. Null: full paths.</param>
/// <param name="Inputs">The compilation's ambient-input record — a backend that reads anything
/// outside the bound tree (the WHEN-COMPILED clock) reads it through this, so the record stays complete.</param>
/// <param name="RepositoryReferences">The assemblies of the external repository the generated code names a type of — every one a
/// class (later an interface, a skeleton or an expansion) was imported from (DESIGN-external-repository §10.2), in the order
/// they were first needed; the backend references them beside the framework and the runtime. NOT the framework reference set,
/// which every back end reads from <see cref="AssemblyPackager.ReferenceAssemblyPaths"/>. Null: none.</param>
public sealed record BackendOptions(string OutputPath, string AssemblyName, EditionInfo Edition,
    bool EmitPdb = true, WiseOwl.Cobol.Frontend.Common.CompilationInputs? Inputs = null,
    IReadOnlyList<string>? RepositoryReferences = null, string? DocumentRoot = null);

/// <summary>The outcome of one backend emission (DESIGN-codegen-backend §2.2).</summary>
/// <param name="Success">True iff the assembly was produced.</param>
/// <param name="Diagnostics">The backend's compile diagnostics (errors, warnings and information; empty for a clean
/// emit).</param>
/// <param name="GeneratedSourcePath">The intermediate-source path, when the back end produces one (the C# back end's
/// <c>.g.cs</c>; null for a back end that writes IL directly) — set even on failure (the source is written before
/// compilation, the primary debugging artifact).</param>
/// <param name="AssemblyPath">The produced assembly path on success; null on failure.</param>
/// <param name="PdbPath">The portable PDB written beside the assembly, as a full path, when <see cref="BackendOptions.EmitPdb"/>
/// asked for one and the emission succeeded; null otherwise. The listing's object-code map reads it (DESIGN-listing.md section 6.9).</param>
/// <param name="OutputFiles">EVERY file the emission wrote, as full paths — the intermediate source, the assembly
/// and whatever packaging deployed beside it: the complete output set a build cache must store
/// and restore, stated by the component that wrote it rather than re-derived by the caller.</param>
/// <param name="Library">The assembly is a library — the group has no main program (DESIGN-external-repository §7.2) —
/// so a host loads it and nothing launches it.</param>
public sealed record BackendArtifact(bool Success, IReadOnlyList<Diagnostic> Diagnostics,
    string? GeneratedSourcePath, string? AssemblyPath, string? PdbPath, IReadOnlyList<string> OutputFiles, bool Library)
{
    /// <summary>The back end REFUSED the program: it uses a construct the back end does not compile yet, and
    /// <see cref="Diagnostics"/> names each one (kb/Work PB6834; a CIL back end's construct families). The program is not
    /// wrong and neither is the compiler, so the driver reports <c>Outcome.BackendRefused</c>, never a back-end error.
    /// Set only on a failed artifact, and nothing was written.</summary>
    public bool Refused { get; init; }

    /// <summary>The program is past a limit of this implementation that only its generated code shows (COBOL9740: more text constants than an assembly holds; COBOL9741: more members than a class holds), which
    /// <see cref="Diagnostics"/> reports by the catalog's descriptor. No back end compiles it, so the driver reports it as it reports every limit the binder finds
    /// (COBOL7641): the source is refused. Set only on a failed artifact.</summary>
    public bool BeyondLimit { get; init; }

    /// <summary>The back end that produced (or refused) the artifact, when a composite chose one (<c>auto</c>, kb/Work PB6855): <see cref="BackendId.CSharp"/>, or the IL writer.
    /// Null for a back end that is no composite.</summary>
    public BackendId? Chosen { get; init; }

    /// <summary>Why <c>auto</c> chose <see cref="Chosen"/> and not the IL writer, in a few words; null when no composite chose or it chose IL.
    /// A decline is not a diagnostic: the program compiles.</summary>
    public string? ChosenReason { get; init; }
}

/// <summary>
/// THE back-end contract (kb/Work PB6832; DESIGN-backend-abstraction): everything after the Binder phase — rendering the
/// immutable <see cref="BoundCompilation"/> to an executable — sits behind this type. A back end is an assembly of its
/// own that derives from it; the compiler references none, and the host hands the one it composed to
/// <c>CompilerDriver.Compile</c>. <see cref="Emit"/> performs NO binding and NO edition gating (the P3/P6 contract: it is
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

    /// <summary>The back end as the compilation cache keys it (kb/Work PB6855, the plan's F8): a string that changes whenever what this back end would write for one source changes
    /// without its assemblies changing: its name, and for a composite its parts, its admission floor and the fingerprint of the family statuses it reads.</summary>
    public virtual string Composition => BackendNames.Of(Id);

    /// <summary>The assemblies whose code this back end runs, the roots of the cache's tool closure (<c>CompiledProgramCache</c>): its own, and for a composite every part's.</summary>
    public virtual IReadOnlyList<System.Reflection.Assembly> ClosureAssemblies => [GetType().Assembly];

    /// <summary>Render <paramref name="program"/> and produce the executable per <paramref name="options"/>.</summary>
    internal abstract BackendArtifact Emit(BoundCompilation program, BackendOptions options);
}
