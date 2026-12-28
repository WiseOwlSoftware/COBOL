// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// The lowering's entry: the bound compilation, lowered once into the <see cref="EmitModule"/> every back end
/// prints. Lowering lives on <see cref="ProgramEmitter"/> (run-unit orchestration) →
/// <see cref="UnitEmitters"/> (the per-unit composition root) → <see cref="DispatchEmitter"/>/<see cref="StatementEmitter"/>/<c>Verbs/*Emitter</c>,
/// and this class keeps only the entry (<see cref="Lower"/>). It binds nothing and names no parse context: every caller binds with
/// <c>CompilationGroupBinder.Bind</c> itself, and the bound compilation is the lowering's whole input. It lowers nothing itself.
/// </summary>
public static class Lowerer
{
    /// <summary>Lower an already-bound immutable <see cref="BoundCompilation"/> (the emit half of the bind/emit split): a fresh
    /// <see cref="ProgramEmitter"/> per call; the compilation carries everything lowering needs (incl. the OO class table + interface
    /// forests), so it reads no bind-host state. Whether the module carries its units' signature attributes is the compilation's own fact
    /// (<see cref="BoundCompilation.PublishesSignatures"/>). Where a statement's file is named relative
    /// to is each printer's option (<c>BackendOptions.DocumentRoot</c>), not the tree's. In a test host
    /// (<see cref="Tree.EmitTreeChecker.TestHostSwitch"/>) the module is checked in throwing mode before any back end prints it.
    /// The variables its lambdas capture are converted (<see cref="Tree.Closures"/>) before anything else reads the module, so every pass and every back end meets each in its closure environment.
    /// A method body heavier than <paramref name="bodyBound"/> (<see cref="Tree.BodyDivision.Bound"/> without one) is divided over several, and a switch of many cases over
    /// several switches (<see cref="Tree.LongSwitch"/>).</summary>
    internal static EmitModule Lower(BoundCompilation comp, string assemblySimpleName, WiseOwl.Cobol.Frontend.Common.CompilationInputs? inputs = null, int? bodyBound = null,
        IReadOnlyList<WiseOwl.Cobol.Compiler.Backend.AssemblyAttributeValue>? attributes = null)
    {
        var module = Unchecked(comp, assemblySimpleName, inputs, bodyBound, attributes);
        if (Tree.EmitTreeChecker.CheckedOnEveryLowering) Tree.EmitTreeChecker.CheckOrThrow(module);
        return module;
    }

    /// <summary>The lowering itself, which is all that a compiler outside a test host does: what a guard of its cost measures.</summary>
    internal static EmitModule Unchecked(BoundCompilation comp, string assemblySimpleName, WiseOwl.Cobol.Frontend.Common.CompilationInputs? inputs = null, int? bodyBound = null,
        IReadOnlyList<WiseOwl.Cobol.Compiler.Backend.AssemblyAttributeValue>? attributes = null)
    {
        var module = Tree.Closures.Convert(new ProgramEmitter(inputs).Emit(comp, assemblySimpleName, attributes ?? []));
        return Tree.LongSwitch.Divide(Tree.BodyDivision.Divide(Tree.LongText.Compact(module), bodyBound ?? Tree.BodyDivision.Bound));
    }
}
