// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// A BACK END THAT PRINTS THE EMIT TREE (kb/Work PB6838, PB6855; the plan's section 1): <see cref="Emit"/> lowers the bound compilation ONCE (<see cref="Lowerer.Lower"/>, the
/// <see cref="CompilePhase.Lower"/> phase) and hands the module to <see cref="Print"/>, the one entry a composite (<see cref="AutoBackend"/>) also uses, so the tree is built once per
/// compile on every route and nothing is lowered twice.
/// </summary>
public abstract class TreePrinterBackend : CodeGenBackend
{
    /// <summary>Told, once per compile and before the module is printed, what the compile lowered (kb/Work PB6861): the module and the bound program's MOVE coverage. The architecture
    /// oracle's CIL census sets it; the product never does, and an unset observer costs nothing (the coverage is not computed).</summary>
    public Action<LoweredProgram>? Lowered { get; init; }

    /// <summary>The weight past which a method body is divided (<see cref="Tree.BodyDivision"/>), for a test that runs a small program divided; null for the bound in force.</summary>
    internal int? BodyBound { get; init; }

    /// <summary>The back end, and the bound on a body where a test has replaced it: the same source is then other methods.</summary>
    public override string Composition =>
        (BodyBound ?? Tree.BodyDivision.Bound) is var bound && bound != Tree.BodyDivision.DefaultBound ? $"{base.Composition} body bound {bound}" : base.Composition;

    /// <inheritdoc/>
    internal sealed override BackendArtifact Emit(BoundCompilation program, BackendOptions options)
    {
        EmitModule module;
        using (PhaseTimings.Begin(CompilePhase.Lower))
            module = Lowerer.Lower(program, options.AssemblyName, options.Inputs, BodyBound);
        Lowered?.Invoke(new LoweredProgram(module, MoveStores.Of(program), StatementReachability.AfterUnconditionalEnd(program),
            StatementReachability.EndsBeforeUnreachable(program)));
        return Print(module, program, options);
    }

    /// <summary>Print <paramref name="module"/>, the lowering of <paramref name="program"/>, and produce the executable per <paramref name="options"/>, unless its text is more than an assembly holds
    /// (<see cref="TextBeyondLimit"/>).</summary>
    internal BackendArtifact Print(EmitModule module, BoundCompilation program, BackendOptions options) =>
        Tree.LongText.HeapBytes(module) > Tree.LongText.HeapLimit ? TextBeyondLimit(options, program.MainUnit is null) : PrintModule(module, program, options);

    /// <summary>The back end's own part of <see cref="Print"/>.</summary>
    internal abstract BackendArtifact PrintModule(EmitModule module, BoundCompilation program, BackendOptions options);

    /// <summary>The refusal of a program whose text constants are more than one .NET assembly holds (COBOL9740): the one report of the limit, whichever back end meets it.</summary>
    protected static BackendArtifact TextBeyondLimit(BackendOptions options, bool library)
    {
        var limit = DiagnosticCatalog.ProgramTextBeyondLimit;
        string message = "the literals of the compilation group are more text than one .NET assembly holds: 16 MB, about 8,300,000 characters, each different literal counted once "
            + "(WiseOwl COBOL's conformance statement, D-PROGRAM-TEXT). " + CheckStorageLimitsPass.LimitsOfAnImplementationIn(options.Edition);
        return new BackendArtifact(false, [new Diagnostic(limit.Code, limit.Severity, message, null, default) { Descriptor = limit }], null, null, null, [], library) { BeyondLimit = true };
    }
}
