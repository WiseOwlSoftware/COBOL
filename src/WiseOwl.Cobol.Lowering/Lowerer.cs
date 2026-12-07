// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// The lowering's entry (kb/Work PB6838, PB6839): the bound compilation, lowered once into the <see cref="EmitModule"/> every back end
/// prints. The emitter god class is dissolved: lowering lives on <see cref="ProgramEmitter"/> (run-unit orchestration) →
/// <see cref="UnitEmitters"/> (the per-unit composition root) → <see cref="DispatchEmitter"/>/<see cref="StatementEmitter"/>/<c>Verbs/*Emitter</c>,
/// and THIS class keeps only the entry (<see cref="Lower"/>). It binds nothing and names no parse context: every caller binds with
/// <c>BinderDriver.Bind</c> itself, and the bound compilation is the lowering's whole input (kb/Work PB2398). It lowers NOTHING itself.
/// </summary>
public static class Lowerer
{
    /// <summary>Lower an already-bound immutable <see cref="BoundCompilation"/> (the emit half of the bind/emit split) — a fresh
    /// <see cref="ProgramEmitter"/> per call; the compilation carries everything lowering needs (incl. the OO class table + interface
    /// forests), so it reads NO bind-host state. Whether the module carries its units' signature attributes is the compilation's own fact
    /// (<see cref="BoundCompilation.PublishesSignatures"/>, DESIGN-external-repository §9.1; kb/Work PB4319). Each statement's line
    /// directive names its file relative to <paramref name="documentRoot"/> (<c>BackendOptions.DocumentRoot</c>). In a test host
    /// (<see cref="Tree.EmitTreeChecker.TestHostSwitch"/>) the module is checked in throwing mode before any back end prints it (the plan's D7).</summary>
    internal static EmitModule Lower(BoundCompilation comp, string assemblySimpleName, WiseOwl.Cobol.Frontend.Pipeline.CompilationInputs? inputs = null,
        string? documentRoot = null)
    {
        using var holes = Tree.EmitHole.Begin();     // the table of the converted nodes the emitters' text stands for (Tree.EmitHole)
        var module = new ProgramEmitter(inputs).Emit(comp, assemblySimpleName, documentRoot);
        if (Tree.EmitTreeChecker.CheckedOnEveryLowering) Tree.EmitTreeChecker.CheckOrThrow(module);
        return module;
    }
}
