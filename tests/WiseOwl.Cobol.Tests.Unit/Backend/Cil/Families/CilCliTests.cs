// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Reflection.Metadata;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ THE <c>cobol</c> COMMAND SELECTS THE CIL BACK ENDS (kb/Work PB6834 P6, the lead's review item 4). The command's entry
/// is driven in process, as its <c>Main</c> drives it (<see cref="Program.RunGuarded"/> over <see cref="Program.Parse"/>
/// with the default exception handler off; only the console encoding <c>Main</c> sets first is skipped, which these
/// assertions do not read), so no process of the command is started (CompileWorkerDriftTests.CommandReaders):
/// <list type="bullet">
/// <item>an accepted witness with <c>--backend srm</c> and <c>--backend cecil</c>: exit status 0, and the assembly runs
/// and writes the witness's expected output;</item>
/// <item>a refused witness: exit status 69 (the status a back end's refusal maps to, <c>Program.ExitCode</c>), CIL0001 on
/// standard error, and no assembly and no PDB;</item>
/// <item>the image is not Roslyn's: Roslyn applies <c>[assembly: CompilationRelaxations(8)]</c> to every assembly it
/// compiles whose source states none (the generated C# states none), and the IL emitter's assembly attributes are only
/// <c>RuntimeCompatibility</c> and the repository's; it is asserted present in the C# back
/// end's image, so its absence from srm's and cecil's is evidence and not an accident of the probe.</item>
/// </list>
/// </summary>
[Collection(CilConsoleCollection.Name)]
public sealed class CilCliTests
{
    private const string RoslynMarker = "System.Runtime.CompilerServices.CompilationRelaxationsAttribute";

    public static TheoryData<string> CilBackEnds => [.. CilWitness.Cil.Select(BackendNames.Of)];

    [Theory]
    [MemberData(nameof(CilBackEnds))]
    public void TheCommand_CompilesAnAcceptedWitness_ToAnAssemblyThatRuns_AndIsNotRoslyns(string backend)
    {
        CilWitnessProgram witness = CilWitnesses.DisplayForms;
        string dir = ScratchDirectory.Create($"cil-cli-{backend}-");
        try
        {
            string source = Path.Combine(dir, witness.SourceFile);
            File.WriteAllText(source, witness.Source);
            string dll = Path.Combine(dir, witness.AssemblyFile);
            var (exit, _, error) = Command([source, "--backend", backend, "-o", dll]);
            Assert.True(exit == 0, $"{backend}: exit {exit}\n{error}");
            Assert.True(File.Exists(dll), $"{backend}: no assembly at {dll}");
            var psi = new ProcessStartInfo("dotnet") { WorkingDirectory = dir };
            psi.ArgumentList.Add(dll);
            ProcessObservation run = ProcessObserver.ObserveOrThrow(psi, runDirectory: dir);
            Assert.Equal((witness.Expected, witness.ExitCode), (run.Stdout.Replace("\r\n", "\n"), run.ExitCode));
            Assert.DoesNotContain(RoslynMarker, AssemblyAttributeTypes(dll));

            string csharpDir = Path.Combine(dir, "csharp");
            Directory.CreateDirectory(csharpDir);
            string csharp = Path.Combine(csharpDir, witness.AssemblyFile);
            var (csharpExit, _, csharpError) = Command([source, "--backend", "csharp", "-o", csharp]);
            Assert.True(csharpExit == 0, $"csharp: exit {csharpExit}\n{csharpError}");
            Assert.Contains(RoslynMarker, AssemblyAttributeTypes(csharp));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]
    [MemberData(nameof(CilBackEnds))]
    public void TheCommand_RefusesARefusedWitness_With69AndCil0001_AndWritesNothing(string backend)
    {
        CilWitnessProgram witness = CilRefusalWitnesses.All.First(static w => w.Pending.Count > 0);   // the first frontier witness a family still holds back
        string dir = ScratchDirectory.Create($"cil-cli-refused-{backend}-");
        try
        {
            if (witness.Repository is { } repository)
            {
                // the external repository the witness reads, published into the output directory first by the C# back end (DESIGN-external-repository section 9.3)
                string published = Path.Combine(dir, "repository.cob");
                File.WriteAllText(published, repository);
                var (madeExit, _, madeError) = Command([published, "--backend", "csharp", "-o", Path.Combine(dir, "repository.dll")]);
                Assert.True(madeExit == 0, $"csharp: the repository module: exit {madeExit}\n{madeError}");
            }
            string source = Path.Combine(dir, witness.SourceFile);
            File.WriteAllText(source, witness.Source);
            string dll = Path.Combine(dir, witness.AssemblyFile);
            var (exit, _, error) = Command([source, "--backend", backend, "-o", dll]);
            Assert.True(exit == 69, $"{backend}: exit {exit}, not 69\n{error}");
            Assert.Contains("CIL0001", error, StringComparison.Ordinal);
            Assert.Contains($"the {backend} back end does not compile", error, StringComparison.Ordinal);
            Assert.False(File.Exists(dll), $"{backend}: the refused compilation wrote {dll}");
            Assert.False(File.Exists(Path.ChangeExtension(dll, ".pdb")), $"{backend}: the refused compilation wrote its PDB");
            if (witness.Repository is null)
            {
                Assert.Empty(Directory.EnumerateFiles(dir, "*.dll"));
                Assert.Empty(Directory.EnumerateFiles(dir, "*.pdb"));
            }
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Run the command's entry on <paramref name="args"/>: its exit status and what it wrote to each stream.</summary>
    private static (int Exit, string Output, string Error) Command(string[] args)
    {
        var output = new StringWriter();
        var error = new StringWriter();
        TextWriter savedOut = Console.Out, savedError = Console.Error;
        Console.SetOut(output);
        Console.SetError(error);
        try
        {
            int exit = Program.RunGuarded(args, () => Program.Parse(args).Invoke(Program.InvocationWithoutDefaultHandler), Console.Error);
            return (exit, output.ToString(), error.ToString());
        }
        finally
        {
            Console.SetOut(savedOut);
            Console.SetError(savedError);
        }
    }

    /// <summary>The full names of the attribute types applied to <paramref name="dll"/>'s assembly.</summary>
    private static List<string> AssemblyAttributeTypes(string dll)
    {
        using var metadata = new CilMetadata(dll);
        MetadataReader md = metadata.Reader;
        return [.. md.GetAssemblyDefinition().GetCustomAttributes().Select(h => md.GetCustomAttribute(h).Constructor).Select(ctor => ctor.Kind switch
        {
            HandleKind.MemberReference => md.GetMemberReference((MemberReferenceHandle)ctor).Parent is { Kind: HandleKind.TypeReference } parent
                ? CilMetadata.FullName(md, (TypeReferenceHandle)parent) : throw new InvalidOperationException("an attribute constructor on a type specification"),
            HandleKind.MethodDefinition => CilMetadata.FullName(md, md.GetMethodDefinition((MethodDefinitionHandle)ctor).GetDeclaringType()),
            _ => throw new InvalidOperationException($"an attribute constructor of kind {ctor.Kind}"),
        })];
    }
}
