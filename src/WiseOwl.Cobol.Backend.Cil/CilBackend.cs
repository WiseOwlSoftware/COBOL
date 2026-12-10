// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Families;
using WiseOwl.Cobol.Backend.Cil.Lowering;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Backend.Cil;

/// <summary>
/// THE CIL BACK ENDS' COMMON HALF (kb/Work PB6834; DESIGN-backend-abstraction section 3): it lowers the bound compilation
/// to one <see cref="IlModule"/> (<see cref="CilLowering"/>), hands that module to the writer its derived class supplies,
/// and deploys the program exactly as every back end does (<see cref="AssemblyPackager"/>, <see cref="OutputFileProtocol"/>).
/// A CIL back end is this class plus an <see cref="IIlWriter"/>: <c>WiseOwl.Cobol.Backend.Cil.Srm.SrmBackend</c> and
/// <c>WiseOwl.Cobol.Backend.Cil.Cecil.CecilBackend</c>, each in an assembly of its own that references this one and not
/// the other. <see cref="Emit"/> is sealed here, so a writer assembly never sees the bound tree and needs no grant of the
/// compiler's internals.
/// <para>⛔ A program that uses a construct family the lowering does not compile is REFUSED: the artifact fails with one
/// <see cref="CilRefusal"/> diagnostic per family and shape, no file is written, and nothing is compiled another way
/// (<see cref="BackendArtifact.Refused"/>).</para>
/// </summary>
public abstract class CilBackend : CodeGenBackend
{
    private readonly IIlWriter _writer;

    /// <summary>A CIL back end that writes with <paramref name="writer"/>.</summary>
    protected CilBackend(IIlWriter writer)
    {
        ArgumentNullException.ThrowIfNull(writer);
        _writer = writer;
    }

    /// <inheritdoc/>
    internal sealed override BackendArtifact Emit(BoundCompilation program, BackendOptions options)
    {
        CilLoweringResult lowered = CilLowering.Lower(program, options);
        if (lowered.Module is not { } module)
            return new BackendArtifact(false, [.. lowered.Refusals.Select(r => r.ToDiagnostic(Id))], null, null, null, [], lowered.Library)
            { Refused = true };

        string outDir = Path.GetDirectoryName(Path.GetFullPath(options.OutputPath)) is { Length: > 0 } d ? d : ".";
        Directory.CreateDirectory(outDir);
        IlFinishedModule finished = module.Finish();
        // The PDB lies beside the assembly under the name the image's debug directory states (the module's).
        string? pdbPath = options.EmitPdb ? Path.Combine(Path.GetDirectoryName(options.OutputPath) ?? "", finished.PdbFileName) : null;
        // The file protocol of every back end (DESIGN-external-repository section 7.5): each file is written to a temporary
        // beside its target and renamed over it, the PDB after the assembly, so a reader of the output directory never
        // sees a partial file and a failed write leaves the previous build in place.
        if (pdbPath is null)
            OutputFileProtocol.Replace(options.OutputPath, temporary =>
            {
                using FileStream pe = File.Create(temporary);
                _writer.Write(finished, pe, null);
                return true;
            });
        else
            OutputFileProtocol.Replace(pdbPath, pdbTemporary => OutputFileProtocol.Replace(options.OutputPath, temporary =>
            {
                using FileStream pe = File.Create(temporary);
                using FileStream pdb = File.Create(pdbTemporary);
                _writer.Write(finished, pe, pdb);
                return true;
            }));

        var written = new List<string> { Path.GetFullPath(options.OutputPath) };
        if (pdbPath is not null) written.Add(Path.GetFullPath(pdbPath));
        written.AddRange(AssemblyPackager.Package(options.OutputPath, lowered.Library));
        return new BackendArtifact(true, [], null, options.OutputPath, pdbPath is null ? null : Path.GetFullPath(pdbPath), written, lowered.Library);
    }
}
