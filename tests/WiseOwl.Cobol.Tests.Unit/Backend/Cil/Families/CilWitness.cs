// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Backend.Cil;
using Xunit;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>One back end's compilation of a witness: the driver's result and the directory it wrote into.</summary>
/// <param name="Backend">The back end that compiled it.</param>
/// <param name="Result">The driver's result.</param>
/// <param name="Directory">The compilation's own scratch directory; <see cref="Dll"/> is in it.</param>
internal sealed record CilCompilation(BackendId Backend, CompilerDriver.Result Result, string Directory)
{
    /// <summary>The assembly the compilation was asked to write.</summary>
    public string Dll => Path.Combine(Directory, Witness.AssemblyFile);

    /// <summary>The portable PDB beside <see cref="Dll"/>.</summary>
    public string Pdb => Path.ChangeExtension(Dll, ".pdb");

    /// <summary>The assemblies of the external repository the witness was compiled against (<see cref="CilWitnessProgram.Repository"/>'s module), which a reader of
    /// <see cref="Dll"/> resolves its references to another COBOL module in; empty for a witness of no repository.</summary>
    public IReadOnlyList<string> References => Witness.Repository is null ? [] : [Path.Combine(Directory, CilWitness.RepositoryAssemblyFile)];

    /// <summary>The witness the compilation compiled.</summary>
    public required CilWitnessProgram Witness { get; init; }
}

/// <summary>What a compiled witness did when it ran: its standard output and standard error, each with the platform
/// newline folded to <c>\n</c>, and its exit status.</summary>
internal readonly record struct CilRun(string Stdout, string Stderr, int ExitCode);

/// <summary>
/// THE WITNESS HARNESS OF THE CIL BACK ENDS (kb/Work PB6834 P6): a witness program compiled by each of the three back
/// ends through <see cref="CompilerDriver.Compile"/> (the host composes the back end, as <c>cobol --backend</c> does), each
/// into a scratch directory of its own, and each assembly run as its own process by the one child-process observer.
/// </summary>
internal static class CilWitness
{
    /// <summary>The three back ends, in the order a comparison reads them: the C# back end first, the reference.</summary>
    public static IReadOnlyList<BackendId> All { get; } = [BackendId.CSharp, BackendId.CilSrm, BackendId.CilCecil];

    /// <summary>The two CIL back ends.</summary>
    public static IReadOnlyList<BackendId> Cil { get; } = [BackendId.CilSrm, BackendId.CilCecil];

    /// <summary>The file a witness's repository module is compiled to, in the witness's directory (<see cref="CilWitnessProgram.Repository"/>).</summary>
    public const string RepositoryAssemblyFile = "repository.dll";

    /// <summary>⛔ A REFUSAL NAMES EXACTLY THE WITNESS'S PENDING FAMILIES (kb/Work PB6939): <paramref name="c"/> is refused
    /// (<see cref="CompilerDriver.Outcome.BackendRefused"/>) with <see cref="CilBackend.RefusalCode"/> errors only, each naming one family of
    /// <paramref name="pending"/> (a node of it below Converted; <see cref="EmitFamily.None"/> for a node built outside every family scope), every family of the list named by one, and no
    /// assembly or PDB of the witness's own written. A conversion that admits a statement, or a regression that refuses one, changes the set and fails here until
    /// the list says what is true.</summary>
    public static void AssertRefusedNaming(CilWitnessProgram witness, CilCompilation c, IReadOnlyList<EmitFamily> pending)
    {
        string who = Describe(c);
        Assert.True(c.Result.Status == CompilerDriver.Outcome.BackendRefused,
            $"{who}\nthe IL emitter takes the witness: empty its Pending list ({string.Join(", ", pending)}) so its run is compared");
        Diagnostic[] errors = [.. c.Result.Diagnostics.Where(d => d.Severity == DiagnosticSeverity.Error)];
        Assert.All(errors, d => Assert.True(d.Code == CilBackend.RefusalCode, $"{who}: {d.Code}: {d.Message}"));
        string Named(Diagnostic d) =>
            EmitFamilies.All.Where(row => d.Message.Contains(": " + row.Title + " ", StringComparison.Ordinal)).OrderByDescending(row => row.Title.Length).Select(row => row.Family.ToString()).FirstOrDefault()
            ?? nameof(EmitFamily.None);   // a node built outside every family scope
        string[] named = [.. errors.Select(Named).Distinct().Order(StringComparer.Ordinal)];
        string[] expected = [.. pending.Select(f => f.ToString()).Distinct().Order(StringComparer.Ordinal)];
        Assert.True(expected.SequenceEqual(named),
            $"{who}: the refusals name [{string.Join(", ", named)}], the witness's Pending list [{string.Join(", ", expected)}]\n  "
            + string.Join("\n  ", errors.Select(d => d.Message)));
        Assert.False(File.Exists(c.Dll), $"{who}: the refused compilation wrote {c.Dll}");
        Assert.False(File.Exists(c.Pdb), $"{who}: the refused compilation wrote {c.Pdb}");
        if (witness.Repository is null)
        {
            Assert.Empty(Directory.EnumerateFiles(c.Directory, "*.dll"));
            Assert.Empty(Directory.EnumerateFiles(c.Directory, "*.pdb"));
        }
    }

    /// <summary>A new instance of the back end <paramref name="id"/>, constructed directly (the CLI's <c>Backends.Create</c>
    /// is internal to the CLI). It divides a body past <paramref name="bodyBound"/> (null: the bound in force, <see cref="BodyDivision"/>).</summary>
    public static CodeGenBackend Create(BackendId id, int? bodyBound = null) => id switch
    {
        BackendId.CSharp => new RoslynBackend { BodyBound = bodyBound },
        BackendId.CilSrm => new SrmBackend { BodyBound = bodyBound },
        BackendId.CilCecil => new CecilBackend { BodyBound = bodyBound },
        _ => throw new ArgumentOutOfRangeException(nameof(id), id, "no such back end"),
    };

    /// <summary>Compile <paramref name="witness"/> with <paramref name="backend"/> into a new scratch directory. The caller
    /// removes <see cref="CilCompilation.Directory"/>.</summary>
    public static CilCompilation Compile(CilWitnessProgram witness, BackendId backend, int? bodyBound = null)
    {
        string dir = ScratchDirectory.Create($"cil-{witness.Name}-{BackendNames.Of(backend)}-");
        if (witness.Repository is { } repository)
        {
            // The external repository the witness reads (DESIGN-external-repository section 9.3: the output directory by
            // default): a module the C# back end publishes into the same directory first.
            string published = Path.Combine(dir, "repository.cob");
            File.WriteAllText(published, repository);
            CompilerDriver.Result made = CompilerDriver.Compile(new CompilerDriver.Options(published, EditionInfo.Of(witness.Edition),
                Path.Combine(dir, RepositoryAssemblyFile), SourceFormat: witness.Format), new RoslynBackend());
            if (!made.Success)
                throw new InvalidOperationException($"{witness}: its repository module does not compile: {string.Join(" | ", made.Diagnostics.Errors())}");
        }
        string source = Path.Combine(dir, witness.SourceFile);
        File.WriteAllText(source, witness.Source);
        var options = new CompilerDriver.Options(source, EditionInfo.Of(witness.Edition), Path.Combine(dir, witness.AssemblyFile),
            SourceFormat: witness.Format, NumericDisplay: witness.NumericDisplay);
        return new CilCompilation(backend, CompilerDriver.Compile(options, Create(backend, bodyBound)), dir) { Witness = witness };
    }

    /// <summary>Run the assembly <paramref name="compilation"/> wrote, in its directory.</summary>
    public static CilRun Run(CilCompilation compilation)
    {
        var psi = new ProcessStartInfo("dotnet") { WorkingDirectory = compilation.Directory };
        psi.ArgumentList.Add(compilation.Dll);
        ProcessObservation observed = ProcessObserver.ObserveOrThrow(psi, runDirectory: compilation.Directory);
        return new CilRun(observed.Stdout.Replace("\r\n", "\n"), observed.Stderr.Replace("\r\n", "\n"), observed.ExitCode);
    }

    /// <summary>Compile <paramref name="witness"/> with every back end of <paramref name="backends"/>, hand the compilations to
    /// <paramref name="use"/>, and remove their directories however it ends.</summary>
    public static void WithEach(CilWitnessProgram witness, IReadOnlyList<BackendId> backends, Action<IReadOnlyList<CilCompilation>> use, int? bodyBound = null)
    {
        var compilations = new List<CilCompilation>();
        try
        {
            foreach (BackendId backend in backends) compilations.Add(Compile(witness, backend, bodyBound));
            use(compilations);
        }
        finally
        {
            foreach (CilCompilation c in compilations) ScratchDirectory.Remove(c.Directory);
        }
    }

    /// <summary>The compilation's failure, as a test message names it.</summary>
    public static string Describe(CilCompilation c) =>
        $"{BackendNames.Of(c.Backend)} on {c.Witness.Name}: {c.Result.Status}: {string.Join(" | ", c.Result.Diagnostics.Errors())}";
}

/// <summary>
/// A witness program: its source, the edition and reference format it is compiled under, and what it is a witness of.
/// <para><see cref="Expected"/> is the standard output the program must write, COMPUTED FROM THE RULE <see cref="Rule"/>
/// cites (never copied from a run); null for a refusal witness.</para>
/// </summary>
/// <param name="Name">A short unique name (the PROGRAM-ID's spelling, lower case).</param>
/// <param name="Edition">The edition it is compiled under.</param>
/// <param name="Source">The program text.</param>
/// <param name="Rule">The rule the expected output is computed from, or the shape a refusal witness reaches.</param>
/// <param name="Expected">The standard output, each line ended by <c>\n</c>; null for a frontier witness, whose expected output is the C# image's.</param>
/// <param name="ExitCode">The exit status the run must end with.</param>
internal sealed record CilWitnessProgram(string Name, int Edition, string Source, string Rule, string? Expected = null, int ExitCode = 0)
{
    /// <summary>The source's reference format: fixed, as the lead's probes are written.</summary>
    public InitialReferenceFormat Format { get; init; } = InitialReferenceFormat.Fixed;

    /// <summary>The families the IL emitter refuses the witness in the name of (kb/Work PB6939): a node of one below Converted, or a statement of one still recorded
    /// as text. Exactly these are named (<see cref="CilWitness.AssertRefusedNaming"/>), so the list changes with each conversion that touches the witness, and a
    /// witness whose list empties joins every test of <see cref="CilWitnesses.Admitted"/>. Empty for a witness the IL emitter takes.</summary>
    public IReadOnlyList<EmitFamily> Pending { get; init; } = [];

    /// <summary>A program the C# back end compiles into the witness's directory before the witness, so the witness's
    /// external repository holds its module; null for none.</summary>
    public string? Repository { get; init; }

    /// <summary>The files the run must leave in its directory, by name, each with its records ended by <c>\n</c> (a line sequential file's record delimiter, compared with
    /// <c>\r\n</c> read as <c>\n</c>): the output a program writes to a file rather than to standard output, a report's printed lines among them. Empty for none.</summary>
    public IReadOnlyDictionary<string, string> Files { get; init; } = new Dictionary<string, string>();

    /// <summary>The standard error the run must write; empty unless the program displays upon the error device.</summary>
    public string Stderr { get; init; } = "";

    /// <summary>The numeric DISPLAY form the compilation selects (<c>--numeric-display</c>).</summary>
    public NumericDisplayForm NumericDisplay { get; init; } = NumericDisplayForm.Decimal;

    /// <summary>The source file's name.</summary>
    public string SourceFile => Name + ".cob";

    /// <summary>The assembly's file name.</summary>
    public string AssemblyFile => Name + ".dll";

    /// <inheritdoc/>
    public override string ToString() => $"{Name}@{Edition}";
}
