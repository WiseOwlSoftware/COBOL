// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// The host's composition of the back ends: the compiler
/// references no back end, so the command line, which ships them, constructs the one a compilation uses and hands it to
/// <c>CompilerDriver.Compile</c>. Each is constructed by name, never found by reflection, so trimming, ahead-of-time compilation
/// and the ReadyToRun images of the compiler process see every back end the host can run.
/// </summary>
internal static class Backends
{
    /// <summary>The back end <paramref name="id"/> names (<c>--backend</c>, spelled by <see cref="BackendNames"/>): one direct
    /// construction per back end. An id with no arm is refused by name, never replaced by another back end. <paramref name="emitTree"/> (<c>--emit-tree</c>)
    /// asks the C# back end to write the emit tree it lowered; the parser refuses the option with the CIL back ends.</summary>
    public static CodeGenBackend Create(BackendId id, bool emitTree = false) => id switch
    {
        BackendId.CSharp => CSharp(emitTree),
        BackendId.CilSrm => Srm(),
        BackendId.CilCecil => Cecil(),
        _ => throw new ArgumentOutOfRangeException(nameof(id), id,
            $"this cobol ships no back end {id}; it ships {string.Join(", ", Enum.GetValues<BackendId>().Select(BackendNames.Of))}"),
    };

    // One method per back end, never inlined: the runtime loads a back end's assembly when it compiles the method that constructs its type, so the arms of Create above name none
    // and a compile loads only the assemblies of the back end it selects: csharp loads no Backend.Cil* assembly, cecil and srm no Roslyn.
    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    private static CodeGenBackend CSharp(bool emitTree) => new RoslynBackend { EmitTree = emitTree };

    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    private static CodeGenBackend Srm() => new SrmBackend();

    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    private static CodeGenBackend Cecil() => new CecilBackend();
}
