// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Backend.Cil.Emission;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil;

/// <summary>
/// THE CIL BACK ENDS' COMMON HALF (kb/Work PB6834, PB6939; DESIGN-backend-abstraction section 3; DESIGN-emit-tree.md section 1): it prints the emit tree the C# back end
/// prints (<see cref="TreePrinterBackend"/>: the bound compilation is lowered once, by <see cref="Lowerer"/>) as one <see cref="IlModule"/> (<see cref="IlEmitter"/>), hands that
/// module to the writer its derived class supplies, and deploys the program exactly as every back end does (<see cref="AssemblyPackager"/>, <see cref="OutputFileProtocol"/>).
/// A CIL back end is this class plus an <see cref="IIlWriter"/>: <c>WiseOwl.Cobol.Backend.Cil.Srm.SrmBackend</c> and <c>WiseOwl.Cobol.Backend.Cil.Cecil.CecilBackend</c>, each
/// in an assembly of its own that references this one and not the other.
/// <para>⛔ A program whose tree <see cref="Admission.Decide"/> declines under <see cref="AdmissionPolicy.Explicit"/> (a node of no family, a defect of the lowering) is
/// REFUSED: the artifact fails with one <see cref="RefusalCode"/> diagnostic per reason, no file is written, and nothing is compiled another
/// way (<see cref="BackendArtifact.Refused"/>). An admitted tree the printer cannot print is the compiler's defect, never the program's: an ill-typed instruction is
/// <see cref="IlStackTypeException.Code"/>, any other a <see cref="DefectCode"/>.</para>
/// </summary>
public abstract class CilBackend : TreePrinterBackend
{
    /// <summary>The CIL back ends' diagnostic for a program the IL emitter does not take yet. It is a back end's identifier, as Roslyn's <c>CS</c> codes are the C# back end's
    /// (<see cref="Diagnostic.Code"/>): the catalog's <c>COBOL</c> codes are about the source under an edition, and a refusal says nothing against the source.</summary>
    public const string RefusalCode = "CIL0001";

    /// <summary>The CIL back ends' diagnostic for an admitted tree the IL emitter could not print (<see cref="IlModelException"/>): a defect of the compiler.</summary>
    public const string DefectCode = "CIL0003";

    private readonly IIlWriter _writer;

    /// <summary>A CIL back end that writes with <paramref name="writer"/>.</summary>
    protected CilBackend(IIlWriter writer)
    {
        ArgumentNullException.ThrowIfNull(writer);
        _writer = writer;
    }

    /// <inheritdoc/>
    internal sealed override BackendArtifact PrintModule(EmitModule tree, BoundCompilation program, BackendOptions options)
    {
        bool library = program.MainUnit is null;
        IlFinishedModule finished;
        using (PhaseTimings.Begin(CompilePhase.PrintIl))
        {
            AdmissionResult admission = Admission.Decide(tree, AdmissionPolicy.Explicit);
            if (!admission.Admitted)
                return Failed([.. admission.Reasons.Select(Refusal)], library) with { Refused = true };
            try
            {
                finished = IlEmitter.Emit(tree, options).Finish();
            }
            catch (IlStackTypeException e)
            {
                return Failed([Defect(IlStackTypeException.Code, e.Message)], library);
            }
            catch (IlModelException e)
            {
                return Failed([Defect(DefectCode, e.Message)], library);
            }
        }

        string outDir = Path.GetDirectoryName(Path.GetFullPath(options.OutputPath)) is { Length: > 0 } d ? d : ".";
        Directory.CreateDirectory(outDir);
        // The PDB lies beside the assembly under the name the image's debug directory states (the module's).
        string? pdbPath = options.EmitPdb ? Path.Combine(Path.GetDirectoryName(options.OutputPath) ?? "", finished.PdbFileName) : null;
        // The file protocol of every back end (DESIGN-external-repository section 7.5): each file is written to a temporary
        // beside its target and renamed over it, the PDB after the assembly, so a reader of the output directory never
        // sees a partial file and a failed write leaves the previous build in place.
        ClassMemberExcess? excess = null;
        using (PhaseTimings.Begin(CompilePhase.WriteIl))
        {
            if (pdbPath is null)
                OutputFileProtocol.Replace(options.OutputPath, temporary =>
                {
                    using FileStream pe = File.Create(temporary);
                    _writer.Write(finished, pe, null);
                    return (excess = MemberLimits.FirstExcess(pe, options.RepositoryReferences ?? [])) is null;
                });
            else
                OutputFileProtocol.Replace(pdbPath, pdbTemporary => OutputFileProtocol.Replace(options.OutputPath, temporary =>
                {
                    using FileStream pe = File.Create(temporary);
                    using FileStream pdb = File.Create(pdbTemporary);
                    _writer.Write(finished, pe, pdb);
                    return (excess = MemberLimits.FirstExcess(pe, options.RepositoryReferences ?? [])) is null;
                }));
        }

        if (excess is not null) return MembersBeyondLimit(options, program, excess);

        var written = new List<string> { Path.GetFullPath(options.OutputPath) };
        if (pdbPath is not null) written.Add(Path.GetFullPath(pdbPath));
        using (PhaseTimings.Begin(CompilePhase.Write))
            written.AddRange(AssemblyPackager.Package(options.OutputPath, library));
        return new BackendArtifact(true, [], null, options.OutputPath, pdbPath is null ? null : Path.GetFullPath(pdbPath), written, library);
    }

    private static BackendArtifact Failed(Diagnostic[] diagnostics, bool library) => new(false, diagnostics, null, null, null, [], library);

    /// <summary>One reason the IL emitter does not take the program, as the seam's error: what the back end does not compile yet, where, and the back end that does.</summary>
    private Diagnostic Refusal(AdmissionReason reason) =>
        new(RefusalCode, DiagnosticSeverity.Error,
            $"the {BackendNames.Of(Id)} back end does not compile this program yet: {reason.Text}; compile it with --backend csharp",
            reason.Span is { } at ? new SourceLocation(at.File, 0, at.Line - 1, at.Column - 1) : null, default);

    /// <summary>An admitted tree the printer could not print: the compiler's defect, reported so, never as the program's.</summary>
    private Diagnostic Defect(string code, string detail) =>
        new(code, DiagnosticSeverity.Error, $"the {BackendNames.Of(Id)} back end failed to print an admitted program (a compiler defect, please report it): {detail}", null, default);
}
