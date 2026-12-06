// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Families;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Backend.Cil.Lowering;

/// <summary>What lowering a compilation gave: the module, or why there is none.</summary>
/// <param name="Module">The finished module; null when the program was refused.</param>
/// <param name="Refusals">Every construct family and shape the program uses that the lowering does not compile; empty
/// exactly when <paramref name="Module"/> is set.</param>
/// <param name="Library">The compilation group has no main program, so its assembly is a library.</param>
internal sealed record CilLoweringResult(IlModule? Module, IReadOnlyList<CilRefusal> Refusals, bool Library);

/// <summary>
/// THE CIL LOWERING'S ENTRY (kb/Work PB6834; DESIGN-backend-abstraction section 3): the bound compilation to one
/// writer-neutral <see cref="IlModule"/>. It refuses at the place that cannot lower, gathers every refusal of the
/// compilation, and returns a module only when there is none, so a refused construct can never be skipped into a
/// program that runs.
/// </summary>
internal static class CilLowering
{
    /// <summary>Lower <paramref name="program"/>.</summary>
    public static CilLoweringResult Lower(BoundCompilation program, BackendOptions options)
    {
        ArgumentNullException.ThrowIfNull(options);
        bool library = program.MainUnit is null;
        return new CilLoweringResult(null, [new CilRefusal(CilFamily.ProgramShell, null, null)], library);
    }
}
