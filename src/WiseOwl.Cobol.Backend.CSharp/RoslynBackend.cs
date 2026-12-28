// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using CompilePhase = WiseOwl.Cobol.Frontend.Diagnostics.CompilePhase;
using DeepStack = WiseOwl.Cobol.Frontend.Diagnostics.DeepStack;
using PhaseTimings = WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Emit;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp;

/// <summary>
/// The C# back end (<see cref="BackendId.CSharp"/>, the one <see cref="CodeGenBackend"/> of this assembly):
/// lowers the bound tree (<see cref="Lowerer.Lower"/>), prints the result as typed-native C# (<see cref="CSharpPrinter"/>), compiles it into a runnable .NET assembly with
/// Roslyn, and deploys it (<see cref="AssemblyPackager"/>) so the result runs with <c>dotnet &lt;name&gt;.dll</c>. A host
/// composes it: <c>CompilerDriver.Compile(options, new RoslynBackend())</c>.
/// </summary>
public sealed class RoslynBackend : TreePrinterBackend
{
    /// <inheritdoc/>
    public override BackendId Id => BackendId.CSharp;

    /// <summary>Roslyn's ERR_TooManyUserStrings: the assembly's user-string heap is full.</summary>
    private const string TooManyUserStrings = "CS8103";

    /// <summary>Write the emit tree beside the assembly as <c>&lt;out&gt;.tree.txt</c> (the hidden <c>--emit-tree</c> option): <see cref="EmitTreeDump"/>'s
    /// canonical text of the lowered module, under the verdict of <see cref="EmitTreeChecker"/>. A debugging aid: the file is neither the program nor a cache input.</summary>
    public bool EmitTree { get; init; }

    /// <summary>The <c>--emit-tree</c> file: a comment line per checker finding (or one saying there is none), then the canonical dump. The checker never throws, so a
    /// defective tree still yields its findings; when the dump itself refuses a defective tree (a constant holding a value it has no spelling for, which the checker
    /// has already reported), the file says so where the dump would be.</summary>
    internal static string TreeFile(EmitModule module, string? documentRoot)
    {
        var findings = EmitTreeChecker.Check(module);
        if (findings.IsEmpty) return "# tree check: clean\n" + EmitTreeDump.Dump(module, documentRoot);
        string verdict = $"# tree check: {findings.Length} finding(s)\n" + string.Concat(findings.Select(f => $"#   {f}\n"));
        try { return verdict + EmitTreeDump.Dump(module, documentRoot); }
        catch (InvalidOperationException refused) { return verdict + $"# the dump cannot print this tree: {refused.Message}\n"; }
    }

    /// <inheritdoc/>
    internal override IReadOnlyList<(string What, string Path)> FilesOf(string outputPath)
    {
        List<(string, string)> files = [.. base.FilesOf(outputPath), ("the generated C#", GeneratedSourcePath(outputPath))];
        if (EmitTree) files.AddRange([("the emit tree", TreePath(outputPath)), ("the emit tree's families", FamiliesPath(outputPath))]);
        return files;
    }

    private static string GeneratedSourcePath(string outputPath) => Path.ChangeExtension(outputPath, ".g.cs");

    private static string TreePath(string outputPath) => Path.ChangeExtension(outputPath, ".tree.txt");

    private static string FamiliesPath(string outputPath) => Path.ChangeExtension(outputPath, ".families.txt");

    /// <inheritdoc/>
    /// <remarks>Print the lowered module as C# (<see cref="CSharpPrinter"/>), write the <c>.g.cs</c> beside the
    /// assembly (always, and before compiling, so the debugging artifact survives a failed compile), then
    /// <see cref="Compile(string, string, string?, string, OutputKind, IReadOnlyList{string}, Statement, ClassMemberLimits, out ClassMemberExcess?)"/>, whose Roslyn diagnostics cross the seam as the front end's backend-neutral <see cref="Frontend.Diagnostics.Diagnostic"/>s
    /// (<see cref="Neutral"/>). The module was lowered once by <see cref="TreePrinterBackend.Emit"/> or by the composite that chose this printer.</remarks>
    internal override BackendArtifact PrintModule(EmitModule module, WiseOwl.Cobol.Compiler.Binding.Bound.BoundCompilation program, BackendOptions options)
    {
        string csharp;
        using (PhaseTimings.Begin(CompilePhase.PrintCSharp))
            csharp = CSharpPrinter.Print(module, options.DocumentRoot);
        var writeSpan = PhaseTimings.Begin(CompilePhase.Write);
        var written = new List<string>();

        string outDir = Path.GetDirectoryName(Path.GetFullPath(options.OutputPath)) is { Length: > 0 } d ? d : ".";
        Directory.CreateDirectory(outDir);
        string csPath = GeneratedSourcePath(options.OutputPath);
        File.WriteAllText(csPath, csharp);
        written.Add(Path.GetFullPath(csPath));
        if (EmitTree)
        {
            string treePath = TreePath(options.OutputPath);
            File.WriteAllText(treePath, TreeFile(module, options.DocumentRoot));
            written.Add(Path.GetFullPath(treePath));
            // The families that built at least one node, beside the tree (the canonical dump carries no origin): what the architecture oracle's
            // `--conversion --families` reads to hold a moved tree to the family that moved it.
            string familiesPath = FamiliesPath(options.OutputPath);
            File.WriteAllText(familiesPath, string.Join('\n', EmitCensus.Of(module).FamiliesUsed) + "\n");
            written.Add(Path.GetFullPath(familiesPath));
        }
        writeSpan.Dispose();

        // A group with a main program is an executable; one without is a library: no
        // Main, no runtimeconfig.json, reached through its host entries and the sibling probe. BoundCompilation.MainUnit is
        // the one answer, which the lowering's EmitMain reads too.
        bool library = program.MainUnit is null;
        // The portable PDB beside the assembly holds each COBOL statement's sequence point.
        string? pdbPath = options.EmitPdb ? Path.ChangeExtension(options.OutputPath, ".pdb") : null;
        var result = Compile(csharp, options.OutputPath, pdbPath, options.AssemblyName,
            library ? OutputKind.DynamicallyLinkedLibrary : OutputKind.ConsoleApplication, options.RepositoryReferences ?? [],
            new Statement(library, options), MemberLimits, out var excess);
        if (excess is not null)
            return MembersBeyondLimit(options, program, excess) with { GeneratedSourcePath = csPath, OutputFiles = written };
        // Roslyn writes strings of its own (a record struct's ToString names its members), which the lowered module's measure does not count.
        if (!result.Success && result.Diagnostics.Any(d => d.Id == TooManyUserStrings))
            return TextBeyondLimit(options, library) with { GeneratedSourcePath = csPath, OutputFiles = written };
        if (result.Success)
        {
            written.Add(Path.GetFullPath(options.OutputPath));
            if (pdbPath is not null) written.Add(Path.GetFullPath(pdbPath));
            using (PhaseTimings.Begin(CompilePhase.Write))
                written.AddRange(AssemblyPackager.Package(options.OutputPath, library));   // packaging is done here, not inside Compile
        }
        return new BackendArtifact(result.Success, Neutral(result.Diagnostics, options.DocumentRoot), csPath,
            result.Success ? options.OutputPath : null,
            result.Success && pdbPath is not null ? Path.GetFullPath(pdbPath) : null, written, library);
    }

    /// <summary>The program's C# source: the bound compilation lowered once (<see cref="Lowerer.Lower"/>) and printed (<see cref="CSharpPrinter.Print"/>).
    /// The one composition the back end and every test that reads the generated text share.</summary>
    internal static string Render(WiseOwl.Cobol.Compiler.Binding.Bound.BoundCompilation program, string assemblyName, WiseOwl.Cobol.Frontend.Common.CompilationInputs? inputs = null,
        string? documentRoot = null)
        => CSharpPrinter.Print(Lowerer.Lower(program, assemblyName, inputs), documentRoot);

    /// <summary>Roslyn's diagnostics as the seam's backend-neutral <see cref="Frontend.Diagnostics.Diagnostic"/>s (one diagnostic record for every phase), each rendering the
    /// line Roslyn's own <see cref="Diagnostic.ToString"/> renders (its <c>DiagnosticFormatter</c>): the mapped source
    /// position when the diagnostic lies in a file, else none, and the message in the current UI culture.
    /// <c>RoslynFreeSeamDriftTests</c> pins the two texts equal for a diagnostic in no mapped file. A position a line directive maps to a
    /// COBOL file names that file by its full path (<see cref="SourceDocuments.PathOf"/> of the directive's document name against
    /// <paramref name="documentRoot"/>, <see cref="BackendOptions.DocumentRoot"/>), the path every other
    /// reader of the compilation's files resolves, so the listing places it on its line and the command line names a file the user
    /// can open from wherever the compiler ran. A hidden diagnostic (Roslyn's severity for
    /// what is "not surfaced through normal means", such as an unnecessary using directive) is not a diagnostic of the
    /// compilation and is not carried.</summary>
    [System.Diagnostics.CodeAnalysis.SuppressMessage("Globalization", "CA1305:Specify IFormatProvider",
        Justification = "The message is the user's, in the UI culture Roslyn's DiagnosticFormatter prints it in (RoslynFreeSeamDriftTests); InvariantCultureScope sets CurrentCulture only, and governs generated text, not this.")]
    internal static IReadOnlyList<Frontend.Diagnostics.Diagnostic> Neutral(IReadOnlyList<Diagnostic> diagnostics, string? documentRoot)
    {
        var neutral = new List<Frontend.Diagnostics.Diagnostic>(diagnostics.Count);
        foreach (Diagnostic d in diagnostics)
        {
            Editions.Diagnostics.DiagnosticSeverity? severity = d.Severity switch
            {
                DiagnosticSeverity.Error => Editions.Diagnostics.DiagnosticSeverity.Error,
                DiagnosticSeverity.Warning => Editions.Diagnostics.DiagnosticSeverity.Warning,
                DiagnosticSeverity.Info => Editions.Diagnostics.DiagnosticSeverity.Info,
                DiagnosticSeverity.Hidden => null,
                _ => throw new System.Diagnostics.UnreachableException($"Roslyn diagnostic severity {d.Severity}"),
            };
            if (severity is { } s)
                neutral.Add(new Frontend.Diagnostics.Diagnostic(d.Id, s, d.GetMessage(CultureInfo.CurrentUICulture), LocationOf(d.Location, documentRoot), default));
        }
        return neutral;
    }

    /// <summary>The position Roslyn's <c>DiagnosticFormatter</c> prints for <paramref name="location"/>: in a source, XML
    /// or external file with a valid span, the mapped file (else the file's own) and the mapped start; otherwise none. A mapped file is
    /// named by its full path, resolved against <paramref name="documentRoot"/>.</summary>
    private static Frontend.Common.SourceLocation? LocationOf(Location location, string? documentRoot)
    {
        if (location.Kind is not (LocationKind.SourceFile or LocationKind.XmlFile or LocationKind.ExternalFile))
            return null;
        FileLinePositionSpan span = location.GetLineSpan(), mapped = location.GetMappedLineSpan();
        if (!span.IsValid || !mapped.IsValid)
            return null;
        string path = mapped.HasMappedPath ? SourceDocuments.PathOf(mapped.Path, documentRoot) : span.Path;
        return new Frontend.Common.SourceLocation(path, location.SourceSpan.Start,
            mapped.StartLinePosition.Line, mapped.StartLinePosition.Character);
    }

    /// <summary>The outcome of a backend compilation.</summary>
    /// <param name="Success">True if the assembly was produced.</param>
    /// <param name="Diagnostics">Roslyn diagnostics (errors + warnings) from compiling the generated C#.</param>
    public readonly record struct Result(bool Success, IReadOnlyList<Diagnostic> Diagnostics);

    /// <summary>
    /// Compile <paramref name="csharpSource"/> to an assembly of <paramref name="outputKind"/> (a console application
    /// for a group with a main program, a library otherwise) at <paramref name="outputDllPath"/>.
    /// Pure C#→assembly: the packaging side effects (runtimeconfig and runtime deploy) live in
    /// <see cref="AssemblyPackager"/>, which <see cref="PrintModule"/> invokes on success. The only writes here are the
    /// assembly, its PDB when one is asked for, and the failed-emit cleanup of their temporaries.
    /// </summary>
    /// <param name="csharpSource">The whole generated module as one C# compilation unit.</param>
    /// <param name="outputDllPath">The assembly's path; an existing file there is replaced only by an emit that
    /// succeeds.</param>
    /// <param name="pdbPath">Where the portable PDB is written beside the assembly, or null for none. The
    /// assembly names it by its file name alone, so the assembly's bytes do not depend on the directory it is written to.</param>
    /// <param name="assemblyName">The emitted assembly's simple name (the COBOL PROGRAM-ID).</param>
    /// <param name="outputKind">The assembly's kind.</param>
    /// <param name="repositoryReferences">The assemblies of the external repository the generated code names a type of
    /// (<see cref="BackendOptions.RepositoryReferences"/>): referenced beside the framework and the runtime.</param>
    public static Result Compile(string csharpSource, string outputDllPath, string? pdbPath, string assemblyName, OutputKind outputKind,
        IReadOnlyList<string> repositoryReferences) =>
        Compile(csharpSource, outputDllPath, pdbPath, assemblyName, outputKind, repositoryReferences,
            new Statement(outputKind == OutputKind.DynamicallyLinkedLibrary, new BackendOptions(outputDllPath, assemblyName, Editions.EditionInfo.Latest)), ClassMemberLimits.Runtime, out _);

    /// <summary>What the assembly holds besides the program: what the options have it state and carry.</summary>
    private sealed record Statement(bool Library, BackendOptions Options)
    {
        internal IEnumerable<ResourceDescription> Descriptions =>
            (Options.Resources ?? []).Select(r => new ResourceDescription(r.Name, () => new MemoryStream([.. r.Content]), isPublic: true));

        /// <summary>The public key and the room for a signature, which <see cref="AssemblyImage"/> writes when the image is whole.</summary>
        internal CSharpCompilationOptions Named(CSharpCompilationOptions options) =>
            Options.StrongName is { } name ? options.WithCryptoPublicKey(name.PublicKey).WithDelaySign(true) : options;
    }

    /// <summary>The same, naming in <paramref name="excess"/> the class that has more members than <paramref name="limits"/> allow: the assembly is then not written, and the result is
    /// a failure with no diagnostic of Roslyn's, for which the limit is none of the language's. It runs on the compilation's stack (<see cref="DeepStack"/>), whoever calls it: Roslyn
    /// parses, binds and emits by recursion, a level for each level of the text.</summary>
    private static Result Compile(string csharpSource, string outputDllPath, string? pdbPath, string assemblyName, OutputKind outputKind,
        IReadOnlyList<string> repositoryReferences, Statement statement, ClassMemberLimits limits, out ClassMemberExcess? excess)
    {
        (Result result, excess) = DeepStack.Run(() => CompileHere(csharpSource, outputDllPath, pdbPath, assemblyName, outputKind, repositoryReferences, statement, limits));
        return result;
    }

    /// <summary>The body of <see cref="Compile(string, string, string?, string, OutputKind, IReadOnlyList{string}, Statement, ClassMemberLimits, out ClassMemberExcess?)"/>, on the stack of the calling thread.</summary>
    private static (Result Result, ClassMemberExcess? Excess) CompileHere(string csharpSource, string outputDllPath, string? pdbPath, string assemblyName, OutputKind outputKind,
        IReadOnlyList<string> repositoryReferences, Statement statement, ClassMemberLimits limits)
    {
        var compileSpan = PhaseTimings.Begin(CompilePhase.RoslynCompile);
        var syntaxTree = CSharpSyntaxTree.ParseText(
            csharpSource, new CSharpParseOptions(LanguageVersion.Latest));

        var compilation = CSharpCompilation.Create(
            assemblyName,
            [syntaxTree],
            [.. ReferenceAssemblies(), .. repositoryReferences.Select(static p => (MetadataReference)MetadataReference.CreateFromFile(p))],
            statement.Named(new CSharpCompilationOptions(
                outputKind,
                optimizationLevel: OptimizationLevel.Release,
                // The generated source is machine-emitted and self-consistent; nullable warnings on it are noise.
                nullableContextOptions: NullableContextOptions.Disable,
                // §2023:15.99.3 RV3's object-code half, decided explicitly: deterministic PE, the
                // COFF TimeDateStamp becomes a content hash and the MVID is content-derived, so the generated
                // object code provides no compilation date and time and r3's "if provided in … the generated
                // object code" condition is not engaged (the only compilation time a produced program carries
                // is WHEN-COMPILED's own baked constant). Identical source + references → byte-identical
                // assembly (reproducible builds, the modern toolchain norm, csc has defaulted to
                // /deterministic since VS2017; only the Roslyn API's back-compat default is false).
                deterministic: true,
                concurrentBuild: CompilesOnSeveralThreads(syntaxTree))
                // A source namespace or type meeting an imported one of the same full name is a warning in C# (CS0435,
                // CS0436, CS0437) and means the compile silently chose one of two declarations, which in this design is a
                // repository defect that must stop it. The driver surfaces only errors from
                // the backend, because generated C# for legal COBOL draws warnings no emitter change can remove (CS1718), so these
                // three are escalated, not surfaced with the rest.
                .WithSpecificDiagnosticOptions(ImportedTypeCollisions)));

        // The output file protocol (OutputFileProtocol): the assembly is emitted to a temporary beside the output and renamed over it, so a
        // compilation or a running program reading the output directory (a repository directory) never sees a
        // partial assembly, and a failed Emit, which leaves a partial or 0-byte file, deletes only its temporary and
        // leaves the previous build in place.
        // The PDB follows the same protocol: written to its own temporary in the same emit, renamed over its target after the assembly.
        compileSpan.Dispose();
        using var emitSpan = PhaseTimings.Begin(CompilePhase.RoslynEmit);
        EmitResult? emit = null;
        ClassMemberExcess? found = null;
        if (pdbPath is null)
            OutputFileProtocol.Replace(outputDllPath, temporary =>
            {
                using var pe = File.Create(temporary);
                emit = compilation.Emit(pe, manifestResources: statement.Descriptions);
                if (emit.Success) AssemblyImage.Finish(pe, Path.GetFileName(outputDllPath), statement.Library, statement.Options);
                return emit.Success && (found = limits.FirstExcess(pe, repositoryReferences)) is null;
            });
        else
            OutputFileProtocol.Replace(pdbPath, pdbTemporary => OutputFileProtocol.Replace(outputDllPath, temporary =>
            {
                using var pe = File.Create(temporary);
                using var pdb = File.Create(pdbTemporary);
                emit = compilation.Emit(pe, pdb, manifestResources: statement.Descriptions, options: new EmitOptions(
                    debugInformationFormat: DebugInformationFormat.PortablePdb, pdbFilePath: Path.GetFileName(pdbPath)));
                if (emit.Success) AssemblyImage.Finish(pe, Path.GetFileName(outputDllPath), statement.Library, statement.Options);
                return emit.Success && (found = limits.FirstExcess(pe, repositoryReferences)) is null;
            }));
        return (new Result(emit!.Success && found is null, emit.Diagnostics), found);
    }

    /// <summary>Whether Roslyn compiles the methods of <paramref name="tree"/> on several threads: when the text is long (<see cref="ConcurrentBuildSourceLength"/>) and nothing in it nests
    /// deeper than <see cref="PoolThreadDepth"/>. Those threads are the host's pool threads, with the host's stack, and a stack that overflows ends the process: Roslyn asks for stack before
    /// some of its recursions only, so no exception says it in time. A deeper text is compiled on this thread alone, which has the compilation's own stack.</summary>
    internal static bool CompilesOnSeveralThreads(SyntaxTree tree) =>
        tree.Length > ConcurrentBuildSourceLength && !NestsDeeperThan(tree.GetRoot(), PoolThreadDepth);

    /// <summary>The nesting of a C# text up to which its methods compile on the threads of the pool, which have 1.5 MiB of stack. Measured there: sums, products, powers, conditions and
    /// calls 1,800 levels deep compile, and at 3,600 the process ends. The C# of a program without such an expression is some 70 levels deep.</summary>
    internal const int PoolThreadDepth = 250;

    /// <summary>Whether some node of <paramref name="root"/> stands more than <paramref name="depth"/> nodes below it: the levels Roslyn's recursions follow, whatever the construct is.</summary>
    internal static bool NestsDeeperThan(SyntaxNode root, int depth)
    {
        // each entry is the rest of the children of one node of the path from the root to the current one
        var path = new Stack<ChildSyntaxList.Enumerator>();
        path.Push(root.ChildNodesAndTokens().GetEnumerator());
        while (path.TryPop(out var children))
            while (children.MoveNext())
                if (children.Current.AsNode() is { } node)
                {
                    path.Push(children);
                    if (path.Count > depth) return true;
                    children = node.ChildNodesAndTokens().GetEnumerator();
                }
        return false;
    }

    /// <summary>The generated source length above which Roslyn compiles the program's methods on several threads.
    /// Below it, one thread does the work in less CPU and, for a program this small, about the same wall time: the worker threads
    /// of a cold process spin and contend on the JIT of the same Roslyn methods and add only overhead. Measured on a loaded
    /// 32-processor host, cold process, Release host compiling the emitted C#: a 9 kb program (9 methods) 1.6 s CPU with
    /// threads and 1.5 s without; a 107 kb one 2.5 s against 2.0 s with 1.9 s wall rising to 2.2 s; a 264 kb one 4.0 s against 2.8 s
    /// with 2.6 s wall rising to 3.2 s; a 904 kb one (547 methods) 7.5 s against 6.4 s with 3.0 s wall rising to 6.3 s. So threads
    /// buy wall time at a CPU cost that grows with size, and are kept only where the wall time they save is seconds, for a person
    /// waiting on one large compile; a batch of compiles (a test run) is bound by CPU and has no use for them.</summary>
    internal const int ConcurrentBuildSourceLength = 512 * 1024;

    private static readonly IReadOnlyDictionary<string, ReportDiagnostic> ImportedTypeCollisions =
        new Dictionary<string, ReportDiagnostic>
        {
            ["CS0435"] = ReportDiagnostic.Error,   // a source namespace meeting an imported type
            ["CS0436"] = ReportDiagnostic.Error,   // a source type meeting an imported type
            ["CS0437"] = ReportDiagnostic.Error,   // a source type meeting an imported namespace
        };

    /// <summary>
    /// The reference set: the framework's reference assemblies (<see cref="AssemblyPackager.ReferenceAssemblyPaths"/>,
    /// the targeting pack the compiler deploys, so the emitted assembly references <c>System.Runtime</c> and a .NET
    /// host project can build against it) and the Wise Owl COBOL runtime the program is deployed with.
    /// Cached for the process lifetime, both are stable per process, and building the set does ~160
    /// <see cref="MetadataReference.CreateFromFile(string, MetadataReferenceProperties, DocumentationProvider)"/> calls; the in-process test battery compiles thousands
    /// of times per run. Every file of it is there and whole, or the set is not built: the two
    /// paths are checked (<see cref="CompilerDeploymentException"/>), and the runtime is never left out of the set, which
    /// would compile every program to an error on every runtime name.
    /// </summary>
    private static readonly Lazy<ImmutableArray<MetadataReference>> _referenceAssemblies =
        new(BuildReferenceAssemblies, LazyThreadSafetyMode.ExecutionAndPublication);

    private static ImmutableArray<MetadataReference> ReferenceAssemblies() => _referenceAssemblies.Value;

    private static ImmutableArray<MetadataReference> BuildReferenceAssemblies()
    {
        var refs = AssemblyPackager.ReferenceAssemblyPaths
            .Select(static p => (MetadataReference)MetadataReference.CreateFromFile(p))
            .ToList();
        // The Wise Owl COBOL runtime the generated program calls (CobolNum / CobolString).
        refs.Add(MetadataReference.CreateFromFile(AssemblyPackager.RuntimePath));
        return [.. refs];
    }
}
