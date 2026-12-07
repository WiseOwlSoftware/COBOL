// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// THE HOST'S COMPOSITION OF THE BACK ENDS (kb/Work PB6832; docs/rearchitecture/DESIGN-backend-abstraction.md): the compiler
/// references no back end, so the command line, which ships them, constructs the one a compilation uses and hands it to
/// <c>CompilerDriver.Compile</c>. Each is constructed by name, never found by reflection, so trimming, ahead-of-time compilation
/// and the ReadyToRun images of the compiler process (kb/Work PB6808) see every back end the host can run.
/// </summary>
internal static class Backends
{
    /// <summary>The back end a compilation uses when the command line names none.</summary>
    public static BackendId Default => BackendId.CSharp;

    /// <summary>The back end <paramref name="id"/> names (<c>--backend</c>, spelled by <see cref="BackendNames"/>): one direct
    /// construction per back end. An id with no arm is refused by name, never replaced by another back end. <paramref name="emitTree"/> (<c>--emit-tree</c>)
    /// asks the C# back end to write the emit tree it lowered; a back end that does not lower through the tree yet is refused it, by the parser.</summary>
    public static CodeGenBackend Create(BackendId id, bool emitTree = false) => id switch
    {
        BackendId.CSharp => new RoslynBackend { EmitTree = emitTree },
        BackendId.CilSrm => new SrmBackend(),
        BackendId.CilCecil => new CecilBackend(),
        _ => throw new ArgumentOutOfRangeException(nameof(id), id,
            $"this cobol ships no back end {id}; it ships {string.Join(", ", BackendNames.All)}"),
    };
}
