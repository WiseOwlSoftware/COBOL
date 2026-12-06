// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Mono.Cecil;
using Mono.Cecil.Cil;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ILVERIFY OVER EVERY IMAGE THE CIL BACK ENDS WRITE (kb/Work PB6846, plan r2 section 4.1 W1-4). <see cref="IlVerifier"/> checks
/// each method body of an image against ECMA-335 III.1.8, an authority that is neither writer and that checks the methods
/// CoreCLR never runs. Three populations, each through both writers:
/// <list type="bullet">
/// <item>the writer-differential fixtures (<see cref="IlFixtures"/>), hand-built modules that exercise every seam feature;</item>
/// <item>the accepted CIL witnesses (<see cref="CilWitnesses"/>), compiled by the srm and cecil back ends through
/// <see cref="CompilerDriver.Compile"/>;</item>
/// <item>a lowered program compiled by each CIL back end.</item>
/// </list>
/// The census images (W1-5) are verified by the census, through <see cref="IlVerifier"/>.
/// <para>A finding no known class explains is a defect of the writer or of the lowering and fails the test, whole and
/// unfiltered. The two tagged classes (<see cref="IlVerifier.AddressOfInitOnly"/>, <see cref="IlVerifier.UnpinIdiom"/>) are
/// what the C# compiler's own image of the same program carries; <see cref="TheCSharpImage_CarriesOnlyTheTaggedClasses"/>
/// holds the Roslyn images to that, so the classes are the reference's own and not an allowance for the CIL back ends.</para>
/// </summary>
public sealed class CilIlVerifyTests
{
    public static TheoryData<string, string> FixturesByWriter
    {
        get
        {
            var data = new TheoryData<string, string>();
            foreach (IlFixture f in IlFixtures.All)
                foreach (string w in (string[])["srm", "cecil"]) data.Add(f.Name, w);
            return data;
        }
    }

    public static TheoryData<string> Witnesses => [.. CilWitnesses.All.Select(w => w.Name)];

    private const string LoweredSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. VERIFYME.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC 9(3) VALUE 40.
               01 B PIC 9(3).
               PROCEDURE DIVISION.
                   MOVE 2 TO B.
                   ADD B TO A.
                   DISPLAY A.
                   STOP RUN.
        """;

    /// <summary>Each fixture's image verifies, from each writer.</summary>
    [Theory]
    [MemberData(nameof(FixturesByWriter))]
    public void AFixtureImage_Verifies(string fixture, string writer)
    {
        byte[] pe = Emitted.Write(Writers.Of(writer), IlFixtures.Named(fixture).Build()).Pe;
        IReadOnlyList<IlFinding> findings = IlVerifier.Unexpected(IlVerifier.Verify(pe));
        Assert.True(findings.Count == 0, $"{writer} on fixture {fixture}:\n{Join(findings)}");
    }

    /// <summary>Each accepted witness's srm and cecil image verifies.</summary>
    [Theory]
    [MemberData(nameof(Witnesses))]
    public void AWitnessImage_Verifies(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.Cil, compilations =>
        {
            foreach (CilCompilation c in compilations)
            {
                Assert.True(c.Result.Success, CilWitness.Describe(c));
                IReadOnlyList<IlFinding> findings = IlVerifier.Unexpected(IlVerifier.Verify(File.ReadAllBytes(c.Dll)));
                Assert.True(findings.Count == 0, $"{BackendNames.Of(c.Backend)} on witness {witness}:\n{Join(findings)}");
            }
        });
    }

    /// <summary>A lowered program's two images verify.</summary>
    [Fact]
    public void TheLoweredProgramImage_Verifies()
    {
        foreach (CodeGenBackend backend in (CodeGenBackend[])[new SrmBackend(), new CecilBackend()])
        {
            IReadOnlyList<IlFinding> findings = IlVerifier.Unexpected(IlVerifier.Verify(CompileLowered(backend)));
            Assert.True(findings.Count == 0, $"{backend.GetType().Name}:\n{Join(findings)}");
        }
    }

    /// <summary>The reference: the C# back end's image of every witness carries no finding but the tagged classes, so the
    /// classes belong to the reference's own idiom, and the CIL back ends' images hold to the same bar.</summary>
    [Theory]
    [MemberData(nameof(Witnesses))]
    public void TheCSharpImage_CarriesOnlyTheTaggedClasses(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, [BackendId.CSharp], compilations =>
        {
            Assert.True(compilations[0].Result.Success, CilWitness.Describe(compilations[0]));
            IReadOnlyList<IlFinding> findings = IlVerifier.Unexpected(IlVerifier.Verify(File.ReadAllBytes(compilations[0].Dll)));
            Assert.True(findings.Count == 0, $"csharp on witness {witness}:\n{Join(findings)}");
        });
    }

    /// <summary>The tagged classes are really present and recognized: the lowered program's image holds the address-of-initonly
    /// class (its numeric profiles are passed by <c>in</c>), and the Locals fixture holds the unpin idiom.</summary>
    [Fact]
    public void TheTaggedClasses_AreRecognizedWhereTheyOccur()
    {
        Assert.Contains(IlVerifier.Verify(CompileLowered(new CecilBackend())), f => f.Class == IlVerifier.AddressOfInitOnly);
        Assert.Contains(IlVerifier.Verify(Emitted.Write(new SrmWriter(), IlFixtures.Named("Locals").Build()).Pe), f => f.Class == IlVerifier.UnpinIdiom);
    }

    /// <summary>THE VERIFIER CAN FAIL: a clean fixture image with a <c>pop</c> planted at the head of a method (a stack
    /// underflow, ECMA-335 III.1.8.1.3) is reported, untagged, so a clean verdict above is not a verifier that reports nothing.</summary>
    [Fact]
    public void APlantedStackUnderflow_IsReported()
    {
        byte[] clean = Emitted.Write(new SrmWriter(), IlFixtures.Named("Shapes").Build()).Pe;
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(clean)));
        byte[] planted = Rewrite(clean, module =>
            module.GetType("Fixtures.Shapes").Methods.Single(m => m.Name == "Run").Body.Instructions.Insert(0, Instruction.Create(OpCodes.Pop)));
        Assert.Contains(IlVerifier.Unexpected(IlVerifier.Verify(planted)), f => f.Text.StartsWith("Shapes::Run:", StringComparison.Ordinal) && f.Text.Contains("StackUnderflow", StringComparison.Ordinal));
    }

    /// <summary>A write into a <c>readonly</c> field outside its constructor is NOT the tagged address-of class: the class is
    /// recognized by the instruction, so a <c>stsfld</c> of an initonly field stays a finding.</summary>
    [Fact]
    public void AWriteToAnInitOnlyField_IsNotTheTaggedClass()
    {
        byte[] planted = Rewrite(CompileLowered(new CecilBackend()), module =>
        {
            TypeDefinition program = module.Types.Single(t => t.Name.StartsWith("_PRG_", StringComparison.Ordinal));
            FieldDefinition initOnly = program.Fields.First(f => f.IsStatic && f.IsInitOnly && f.FieldType.IsValueType);
            MethodDefinition dispatch = program.Methods.Single(m => m.Name == "__Dispatch");
            // default(T) stored to the initonly static, at the head of the dispatcher: a store, never an address.
            ILProcessor il = dispatch.Body.GetILProcessor();
            Instruction first = dispatch.Body.Instructions[0];
            VariableDefinition tmp = new(initOnly.FieldType);
            dispatch.Body.Variables.Add(tmp);
            il.InsertBefore(first, Instruction.Create(OpCodes.Ldloca, tmp));
            il.InsertBefore(first, Instruction.Create(OpCodes.Initobj, initOnly.FieldType));
            il.InsertBefore(first, Instruction.Create(OpCodes.Ldloc, tmp));
            il.InsertBefore(first, Instruction.Create(OpCodes.Stsfld, initOnly));
        });
        Assert.Contains(IlVerifier.Unexpected(IlVerifier.Verify(planted)), f => f.Text.Contains("InitOnly", StringComparison.Ordinal));
    }

    /// <summary>A reference the compile's set does not hold is a finding, never a silent pass.</summary>
    [Fact]
    public void AnUnresolvableReference_IsReported()
    {
        byte[] planted = Rewrite(Emitted.Write(new SrmWriter(), IlFixtures.Named("Locals").Build()).Pe, module =>
        {
            var gone = new AssemblyNameReference("Not.In.The.Reference.Set", new Version(1, 0, 0, 0));
            module.AssemblyReferences.Add(gone);
            var missing = new TypeReference("Missing", "Gone", module, gone, false);
            Mono.Collections.Generic.Collection<Instruction> body = module.GetType("Fixtures.Locals").Methods.Single(m => m.Name == "Run").Body.Instructions;
            body.Insert(0, Instruction.Create(OpCodes.Ldnull));
            body.Insert(1, Instruction.Create(OpCodes.Castclass, missing));
            body.Insert(2, Instruction.Create(OpCodes.Pop));
        });
        Assert.NotEmpty(IlVerifier.Unexpected(IlVerifier.Verify(planted)));
    }

    private static byte[] Rewrite(byte[] image, Action<ModuleDefinition> change)
    {
        using var input = new MemoryStream(image);
        using ModuleDefinition module = ModuleDefinition.ReadModule(input);
        change(module);
        using var output = new MemoryStream();
        module.Write(output);
        return output.ToArray();
    }

    private static byte[] CompileLowered(CodeGenBackend backend)
    {
        string dir = ScratchDirectory.Create("ilverify-lowered-");
        try
        {
            string cob = Path.Combine(dir, "verifyme.cob"), dll = Path.Combine(dir, "verifyme.dll");
            File.WriteAllText(cob, LoweredSource);
            CompilerDriver.Result result = CompilerDriver.Compile(
                new CompilerDriver.Options(cob, EditionInfo.Of(2023), dll, SourceFormat: TestSourceFormat.Inline), backend);
            Assert.True(result.Success, $"{result.Status}: {string.Join(" | ", result.Errors)}");
            return File.ReadAllBytes(dll);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Join(IEnumerable<IlFinding> findings) => string.Join("\n", findings.Select(f => f.ToString()));
}
