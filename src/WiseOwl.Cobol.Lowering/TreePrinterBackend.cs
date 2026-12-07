// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// A BACK END THAT PRINTS THE EMIT TREE (kb/Work PB6838, PB6855; the plan's section 1): <see cref="Emit"/> lowers the bound compilation ONCE (<see cref="Lowerer.Lower"/>, the
/// <see cref="CompilePhase.Lower"/> phase) and hands the module to <see cref="Print"/>, the one entry a composite (<see cref="AutoBackend"/>) also uses, so the tree is built once per
/// compile on every route and nothing is lowered twice.
/// </summary>
public abstract class TreePrinterBackend : CodeGenBackend
{
    /// <inheritdoc/>
    internal sealed override BackendArtifact Emit(BoundCompilation program, BackendOptions options)
    {
        EmitModule module;
        using (PhaseTimings.Begin(CompilePhase.Lower))
            module = Lowerer.Lower(program, options.AssemblyName, options.Inputs, options.DocumentRoot);
        return Print(module, program, options);
    }

    /// <summary>Print <paramref name="module"/>, the lowering of <paramref name="program"/>, and produce the executable per <paramref name="options"/>.</summary>
    internal abstract BackendArtifact Print(EmitModule module, BoundCompilation program, BackendOptions options);
}
