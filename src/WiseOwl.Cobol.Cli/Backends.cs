// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Lowering;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// THE HOST'S COMPOSITION OF THE BACK ENDS (kb/Work PB6832; docs/rearchitecture/DESIGN-backend-abstraction.md): the compiler
/// references no back end, so the command line, which ships them, constructs the one a compilation uses and hands it to
/// <c>CompilerDriver.Compile</c>. Each is constructed by name, never found by reflection, so trimming, ahead-of-time compilation
/// and the ReadyToRun images of the compiler process see every back end the host can run.
/// </summary>
internal static class Backends
{
    /// <summary>The back end a compilation uses when the command line names none.</summary>
    public static BackendId Default => BackendId.Auto;

    /// <summary>The back end <paramref name="id"/> names (<c>--backend</c>, spelled by <see cref="BackendNames"/>): one direct
    /// construction per back end. An id with no arm is refused by name, never replaced by another back end. <paramref name="emitTree"/> (<c>--emit-tree</c>)
    /// asks the C# printer (auto's and csharp's) to write the emit tree it lowered; a back end that does not lower through the tree yet is refused it, by the parser.</summary>
    public static CodeGenBackend Create(BackendId id, bool emitTree = false) => id switch
    {
        BackendId.Auto => Auto(emitTree),
        BackendId.CSharp => CSharp(emitTree),
        BackendId.CilSrm => Srm(),
        BackendId.CilCecil => Cecil(),
        _ => throw new ArgumentOutOfRangeException(nameof(id), id,
            $"this cobol ships no back end {id}; it ships {string.Join(", ", BackendNames.All)}"),
    };

    // One method per back end, never inlined: the runtime loads a back end's assembly when it compiles the method that constructs its type, so the arms of Create above name none
    // and a compile loads only the assemblies of the back end it selects: auto or csharp load no Backend.Cil* assembly, cecil and srm no Roslyn (the plan's D9, held by
    // BackendLoadingDriftTests).
    // auto prefers the current IL default, Cecil (the plan's amendment 12: which IL writer is auto's is PB6838 P3's measurement); it prints C# while no family is Lowered.
    // Its IL emitter is a delegate to Cecil(), which constructs nothing until auto admits a program to IL, so auto loads no Backend.Cil* assembly until then.
    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    private static CodeGenBackend Auto(bool emitTree) => new AutoBackend(new RoslynBackend { EmitTree = emitTree }, BackendId.CilCecil, Cecil);

    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    private static CodeGenBackend CSharp(bool emitTree) => new RoslynBackend { EmitTree = emitTree };

    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    private static CodeGenBackend Srm() => new SrmBackend();

    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    private static TreePrinterBackend Cecil() => new CecilBackend();
}
