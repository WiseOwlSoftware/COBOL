// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE DEFAULT BACK END (<see cref="BackendId.Auto"/>; kb/Work PB6838, PB6855; the plan's sections 1 and 3, F8, F9): it chooses, per program, between the C# printer and the IL printer
/// from the tree that would be printed.
/// <list type="bullet">
/// <item><b>While no family is Lowered</b> (a static fact of <see cref="EmitFamilies"/>, <see cref="EmitFamilyStatuses.AnyLowered"/>) auto IS the C# back end: it walks nothing, constructs no
/// IL candidate and loads no <c>Backend.Cil*</c> assembly (D9). The artifact says why: <see cref="BackendArtifact.ChosenReason"/>.</item>
/// <item><b>Once a family is Lowered</b> it lowers once, asks <see cref="Admission.Decide"/> with <see cref="AdmissionPolicy.Auto"/>, and hands the SAME module to one printer. A decline is
/// not a diagnostic: the program compiles by C#, and the reason is reported. A tree-checker finding or a printer crash on an admitted module is not a fall-back; it fails loudly.</item>
/// </list>
/// The host composes it (<c>Cli/Backends.Create</c>), naming the IL writer auto prefers (<paramref name="ilWriter"/>: which writer is auto's is the plan's P3 measurement, amendment 12;
/// until then the current IL default, Cecil, is named) and, once an IL printer exists, how to construct it. A table with a Lowered family and no IL printer is refused at construction.
/// </summary>
public sealed class AutoBackend : CodeGenBackend
{
    private readonly TreePrinterBackend _csharp;
    private readonly BackendId _ilWriter;
    private readonly Func<TreePrinterBackend>? _il;
    private readonly EmitFamilyStatuses _statuses;

    /// <summary>Compose auto from the C# printer <paramref name="csharp"/>, the IL writer it prefers and the constructor of that writer's printer (null while the IL printer does not exist,
    /// kb/Work PB6838 P3). <paramref name="statuses"/> is <see cref="EmitFamilyStatuses.Current"/> unless a test states another table.</summary>
    public AutoBackend(TreePrinterBackend csharp, BackendId ilWriter, Func<TreePrinterBackend>? il = null, EmitFamilyStatuses? statuses = null)
    {
        ArgumentNullException.ThrowIfNull(csharp);
        if (ilWriter is not (BackendId.CilCecil or BackendId.CilSrm))
            throw new ArgumentOutOfRangeException(nameof(ilWriter), ilWriter, "auto's IL writer is srm or cecil");
        _statuses = statuses ?? EmitFamilyStatuses.Current;
        if (_statuses.AnyLowered && il is null)
            throw new InvalidOperationException("a construct family is Lowered, so auto needs the IL printer: the host supplied none (EmitFamilies)");
        _csharp = csharp;
        _ilWriter = ilWriter;
        _il = il;
    }

    /// <inheritdoc/>
    public override BackendId Id => BackendId.Auto;

    /// <inheritdoc/>
    /// <remarks><c>auto(il=cecil,admit=lowered,families=&lt;fingerprint&gt;; cs=csharp)</c>: the writer, the admission floor, the family statuses (a promotion or demotion is a different compiler) and the C# part.</remarks>
    public override string Composition =>
        $"auto(il={BackendNames.Of(_ilWriter)},admit={EmitFamilyStatus.Lowered.ToString().ToLowerInvariant()},families={_statuses.Fingerprint}; cs={_csharp.Composition})";

    /// <inheritdoc/>
    /// <remarks>The C# part's and this assembly's; once a family is Lowered, the IL printer's too (constructed here, for the key only, because it is then part of what auto may run).</remarks>
    public override IReadOnlyList<Assembly> ClosureAssemblies =>
        [.. _csharp.ClosureAssemblies, typeof(AutoBackend).Assembly, .. (_il is null || !_statuses.AnyLowered ? [] : _il().ClosureAssemblies)];

    /// <inheritdoc/>
    internal override BackendArtifact Emit(BoundCompilation program, BackendOptions options)
    {
        if (!_statuses.AnyLowered)
            return _csharp.Emit(program, options) with { Chosen = BackendId.CSharp, ChosenReason = "no construct family is lowered to IL yet" };

        EmitModule module;
        using (WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings.Begin(WiseOwl.Cobol.Frontend.Diagnostics.CompilePhase.Lower))
            module = Lowerer.Lower(program, options.AssemblyName, options.Inputs, options.DocumentRoot);
        AdmissionResult decision = Admission.Decide(module, AdmissionPolicy.Auto, _statuses);
        if (!decision.Admitted)
            return _csharp.Print(module, program, options) with { Chosen = BackendId.CSharp, ChosenReason = decision.Reasons[0].ToString() };
        return _il!().Print(module, program, options) with { Chosen = _ilWriter };
    }
}
