// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Mono.Cecil;
using Mono.Cecil.Cil;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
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
/// unfiltered. The tagged classes (<see cref="IlVerifier.AddressOfInitOnly"/>, <see cref="IlVerifier.UnpinIdiom"/>, <see cref="IlVerifier.InlineArrayHelper"/>) are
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

    public static TheoryData<string> Witnesses => [.. CilWitnesses.Admitted.Select(w => w.Name)];

    private const string LoweredSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. VERIFYME.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC 9(3) VALUE 40.
               01 B PIC 9(3).
               PROCEDURE DIVISION.
                   MOVE 2 TO B.
                   MOVE B TO A.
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
                IReadOnlyList<IlFinding> findings = IlVerifier.Unexpected(IlVerifier.Verify(File.ReadAllBytes(c.Dll), c.References));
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
            IReadOnlyList<IlFinding> findings = IlVerifier.Unexpected(IlVerifier.Verify(File.ReadAllBytes(compilations[0].Dll), compilations[0].References));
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

    // THE PLANTED DEFECTS BELOW (kb/Work PB6846). Each plants ONE defect at the head of the lowered program's
    // dispatcher, in its entry block, and asserts that defect's own finding: ILVerify verifies no block reached only through a
    // block that reported a finding (IlVerifier's summary), so the dispatcher's own tagged sites, all behind its entry block, are
    // not reported in the first run of a planted image, and a second defect behind the first would be invisible too.

    /// <summary>A write into a <c>readonly</c> field outside its constructor is NOT the tagged address-of class: a <c>stsfld</c>
    /// of an initonly field stays a finding.</summary>
    [Fact]
    public void AWriteToAnInitOnlyField_IsNotTheTaggedClass()
    {
        byte[] planted = PlantInDispatcher(p =>
        {
            // default(T) stored to the initonly static: a store, never an address.
            VariableDefinition tmp = p.Local(p.InitOnly.FieldType);
            return [Instruction.Create(OpCodes.Ldloca, tmp), Instruction.Create(OpCodes.Initobj, p.InitOnly.FieldType),
                Instruction.Create(OpCodes.Ldloc, tmp), Instruction.Create(OpCodes.Stsfld, p.InitOnly)];
        });
        AssertUntaggedInDispatcher(planted, "InitOnly");
    }

    /// <summary>An <c>initobj</c> THROUGH the address of a readonly static is not the address-of class: the address is written
    /// through, so the <c>ldsflda</c> stays a finding.</summary>
    [Fact]
    public void AWriteThroughTheAddressOfAnInitOnlyField_IsNotTheTaggedClass()
    {
        byte[] planted = PlantInDispatcher(p => [Instruction.Create(OpCodes.Ldsflda, p.InitOnly), Instruction.Create(OpCodes.Initobj, p.InitOnly.FieldType)]);
        AssertUntaggedInDispatcher(planted, "InitOnly", offset: 0);
    }

    /// <summary>The address of a readonly static passed to a plain <c>ref</c> parameter (a callee free to write through it) is
    /// not the address-of class, which passes it to an <c>in</c> parameter.</summary>
    [Fact]
    public void TheAddressOfAnInitOnlyFieldPassedByRef_IsNotTheTaggedClass()
    {
        byte[] planted = PlantInDispatcher(p =>
        {
            // static void Sink(ref NumProfile profile) { }: no [IsReadOnly], no modreq(InAttribute)
            var sink = new MethodDefinition("Sink", MethodAttributes.Private | MethodAttributes.Static | MethodAttributes.HideBySig, p.Module.TypeSystem.Void);
            sink.Parameters.Add(new ParameterDefinition("profile", ParameterAttributes.None, new ByReferenceType(p.InitOnly.FieldType)));
            sink.Body.Instructions.Add(Instruction.Create(OpCodes.Ret));
            p.Dispatcher.DeclaringType.Methods.Add(sink);
            return [Instruction.Create(OpCodes.Ldsflda, p.InitOnly), Instruction.Create(OpCodes.Call, sink)];
        });
        AssertUntaggedInDispatcher(planted, "InitOnly", offset: 0);
    }

    /// <summary>A by-ref parameter whose FUNCTION POINTER type has an <c>in</c> parameter (<c>ref delegate*&lt;in int, void&gt;</c>) is a plain
    /// <c>ref</c>: <c>modreq(InAttribute)</c> inside the pointer's signature is not the by-ref parameter's own modifier, so the address of a
    /// readonly static passed to it is not the address-of class (kb/Work PB6857, a Contains over the whole parameter type read it as <c>in</c>).</summary>
    [Fact]
    public void TheAddressOfAnInitOnlyFieldPassedToARefOfAFunctionPointerWithAnInParameter_IsNotTheTaggedClass()
    {
        byte[] planted = PlantInDispatcher(p =>
        {
            ModuleDefinition m = p.Module;
            var pointer = new FunctionPointerType { ReturnType = m.TypeSystem.Void };
            var inInt = new RequiredModifierType(m.ImportReference(typeof(System.Runtime.InteropServices.InAttribute)), new ByReferenceType(m.TypeSystem.Int32));
            pointer.Parameters.Add(new ParameterDefinition(inInt));
            var sink = new MethodDefinition("Sink", MethodAttributes.Private | MethodAttributes.Static | MethodAttributes.HideBySig, m.TypeSystem.Void);
            sink.Parameters.Add(new ParameterDefinition("target", ParameterAttributes.None, new ByReferenceType(pointer)));
            sink.Body.Instructions.Add(Instruction.Create(OpCodes.Ret));
            p.Dispatcher.DeclaringType.Methods.Add(sink);
            return [Instruction.Create(OpCodes.Ldsflda, p.InitOnly), Instruction.Create(OpCodes.Call, sink)];
        });
        AssertUntaggedInDispatcher(planted, "InitOnly", offset: 0);
    }

    /// <summary>An <c>init</c> accessor of a readonly struct called through the address of a readonly static writes the field,
    /// so the <c>ldsflda</c> is not the address-of class, though the struct carries <c>[IsReadOnly]</c>.</summary>
    [Fact]
    public void AnInitAccessorCalledThroughTheAddressOfAnInitOnlyField_IsNotTheTaggedClass()
    {
        byte[] planted = PlantInDispatcher(p =>
        {
            MethodDefinition setDigits = p.InitOnly.FieldType.Resolve().Methods.Single(m => m.Name == "set_Digits");
            return [Instruction.Create(OpCodes.Ldsflda, p.InitOnly), Instruction.Create(OpCodes.Ldc_I4, 7),
                Instruction.Create(OpCodes.Call, p.Module.ImportReference(setDigits))];
        });
        AssertUntaggedInDispatcher(planted, "InitOnly", offset: 0);
    }

    /// <summary>A constructor of a readonly struct called through the address of a readonly static re-initializes the field, so
    /// the <c>ldsflda</c> is not the address-of class. The struct, its <c>[IsReadOnly]</c> (matched by name, as
    /// the C# compiler embeds it) and the static are planted in the module.</summary>
    [Fact]
    public void AConstructorCalledThroughTheAddressOfAnInitOnlyField_IsNotTheTaggedClass()
    {
        byte[] planted = PlantInDispatcher(p =>
        {
            ModuleDefinition m = p.Module;
            var objectCtor = new MethodReference(".ctor", m.TypeSystem.Void, m.TypeSystem.Object) { HasThis = true };
            var attribute = new TypeDefinition("System.Runtime.CompilerServices", "IsReadOnlyAttribute",
                TypeAttributes.NotPublic | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit, m.TypeSystem.Object);
            var attributeCtor = new MethodDefinition(".ctor", MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.SpecialName
                | MethodAttributes.RTSpecialName, m.TypeSystem.Void);
            attributeCtor.Body.Instructions.Add(Instruction.Create(OpCodes.Ldarg_0));
            attributeCtor.Body.Instructions.Add(Instruction.Create(OpCodes.Call, objectCtor));
            attributeCtor.Body.Instructions.Add(Instruction.Create(OpCodes.Ret));
            attribute.Methods.Add(attributeCtor);
            m.Types.Add(attribute);

            // readonly struct Box { public readonly int Value; public Box(int value) { Value = value; } }
            var box = new TypeDefinition("Plant", "Box", TypeAttributes.Public | TypeAttributes.Sealed | TypeAttributes.SequentialLayout
                | TypeAttributes.BeforeFieldInit, new TypeReference("System", "ValueType", m, m.TypeSystem.CoreLibrary));
            box.CustomAttributes.Add(new CustomAttribute(attributeCtor));
            var value = new FieldDefinition("Value", FieldAttributes.Public | FieldAttributes.InitOnly, m.TypeSystem.Int32);
            box.Fields.Add(value);
            var boxCtor = new MethodDefinition(".ctor", MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.SpecialName
                | MethodAttributes.RTSpecialName, m.TypeSystem.Void);
            boxCtor.Parameters.Add(new ParameterDefinition("value", ParameterAttributes.None, m.TypeSystem.Int32));
            boxCtor.Body.Instructions.Add(Instruction.Create(OpCodes.Ldarg_0));
            boxCtor.Body.Instructions.Add(Instruction.Create(OpCodes.Ldarg_1));
            boxCtor.Body.Instructions.Add(Instruction.Create(OpCodes.Stfld, value));
            boxCtor.Body.Instructions.Add(Instruction.Create(OpCodes.Ret));
            box.Methods.Add(boxCtor);
            m.Types.Add(box);

            var shared = new FieldDefinition("s_box", FieldAttributes.Private | FieldAttributes.Static | FieldAttributes.InitOnly, box);
            p.Dispatcher.DeclaringType.Fields.Add(shared);
            return [Instruction.Create(OpCodes.Ldsflda, shared), Instruction.Create(OpCodes.Ldc_I4, 7), Instruction.Create(OpCodes.Call, boxCtor)];
        });
        AssertUntaggedInDispatcher(planted, "InitOnly", offset: 0);
    }

    /// <summary>A native int stored into an ordinary <c>object</c> local (a reference forged from an integer) is not the unpin
    /// idiom, zero or not.</summary>
    [Theory]
    [InlineData(0)]   // the idiom's own value: only the local differs
    [InlineData(1234)]
    public void AnIntegerStoredIntoAnObjectLocal_IsNotTheUnpinIdiom(int value)
    {
        byte[] planted = PlantInDispatcher(p => StoreNativeInt(value, p.Local(p.Module.TypeSystem.Object)));
        AssertUntaggedInDispatcher(planted, "StackUnexpected");
    }

    /// <summary>A native int stored into an UNPINNED by-ref local is not the unpin idiom, zero or not.</summary>
    [Theory]
    [InlineData(0)]   // the idiom's own value: only the local differs
    [InlineData(1234)]
    public void AnIntegerStoredIntoAnUnpinnedByRefLocal_IsNotTheUnpinIdiom(int value)
    {
        byte[] planted = PlantInDispatcher(p => StoreNativeInt(value, p.Local(new ByReferenceType(p.Module.TypeSystem.Int32))));
        AssertUntaggedInDispatcher(planted, "StackUnexpected");
    }

    /// <summary>A NON-ZERO native int stored into a pinned by-ref local is not the unpin idiom, which stores zero.</summary>
    [Fact]
    public void ANonZeroStoredIntoAPinnedLocal_IsNotTheUnpinIdiom()
    {
        byte[] planted = PlantInDispatcher(p => StoreNativeInt(1234, p.Local(new PinnedType(new ByReferenceType(p.Module.TypeSystem.Int32)))));
        AssertUntaggedInDispatcher(planted, "StackUnexpected");
    }

    /// <summary>The same three instructions with zero, into a pinned by-ref local, ARE the unpin idiom: the shape the three tests
    /// above stay outside of.</summary>
    [Fact]
    public void AZeroStoredIntoAPinnedLocal_IsTheUnpinIdiom()
    {
        byte[] planted = PlantInDispatcher(p => StoreNativeInt(0, p.Local(new PinnedType(new ByReferenceType(p.Module.TypeSystem.Int32)))));
        IReadOnlyList<IlFinding> findings = IlVerifier.Verify(planted);
        Assert.Empty(IlVerifier.Unexpected(findings));
        Assert.Contains(findings, f => f.Class == IlVerifier.UnpinIdiom && f.Text.StartsWith(DispatcherPrefix, StringComparison.Ordinal));
    }

    /// <summary>A TAGGED site hides nothing: an <c>in</c> pass of a readonly profile (the address-of idiom, as the lowering emits
    /// it) planted in the dispatcher's entry block, and a stack underflow in the loop-test block reached only through it. ILVerify
    /// alone never verifies the loop test; the verifier's second run over the neutralized copy reports the underflow.</summary>
    [Fact]
    public void ADefectBehindATaggedSite_IsReported()
    {
        byte[] planted = PlantInDispatcher(p =>
        {
            Instruction loopTest = p.LoopTest;
            p.Il.InsertBefore(loopTest, Instruction.Create(OpCodes.Pop));
            return InPassOfAProfile(p);
        });
        IReadOnlyList<IlFinding> findings = IlVerifier.Verify(planted);
        Assert.Contains(findings, f => f.Class == IlVerifier.AddressOfInitOnly && f.Text.StartsWith(DispatcherPrefix, StringComparison.Ordinal));
        Assert.Contains(IlVerifier.Unexpected(findings), f => f.Text.StartsWith(DispatcherPrefix + " StackUnderflow", StringComparison.Ordinal));
    }

    /// <summary>A write through the address of a profile whose other sites are the idiom, in the loop-test block reached only
    /// through an idiom site's entry block: the first run never reaches the write and the neutralized copy (the profile is not
    /// readonly) does not call it one, so the verifier reports it as unreached.</summary>
    [Fact]
    public void AWriteBehindATaggedSiteOfTheSameField_IsReported()
    {
        byte[] planted = PlantInDispatcher(p =>
        {
            Instruction loopTest = p.LoopTest;
            FieldDefinition profile = (FieldDefinition)InPassOfAProfile(p).Single(i => i.OpCode == OpCodes.Ldsflda).Operand;
            p.Il.InsertBefore(loopTest, Instruction.Create(OpCodes.Ldsflda, profile));
            p.Il.InsertBefore(loopTest, Instruction.Create(OpCodes.Initobj, profile.FieldType));
            return InPassOfAProfile(p);
        });
        Assert.Contains(IlVerifier.Unexpected(IlVerifier.Verify(planted)),
            f => f.Text.StartsWith(DispatcherPrefix + " InitOnly", StringComparison.Ordinal) && f.Text.Contains("unreached", StringComparison.Ordinal));
    }

    private const string DispatcherPrefix = "_PRG_VERIFYME::__Dispatch:";

    /// <summary>Where a test plants: the lowered program's module, its dispatcher, the dispatcher's IL processor and an initonly
    /// static profile.</summary>
    private sealed record PlantSite(ModuleDefinition Module, MethodDefinition Dispatcher, ILProcessor Il, FieldDefinition InitOnly)
    {
        /// <summary>The dispatcher's loop test: its one conditional branch back to the loop head, reached only by falling out of a paragraph or
        /// through the entry block's jump to it.</summary>
        public Instruction LoopTest => Dispatcher.Body.Instructions.Single(i =>
            i.OpCode.FlowControl == FlowControl.Cond_Branch && i.Operand is Instruction target && target.Offset < i.Offset);

        public VariableDefinition Local(TypeReference type)
        {
            VariableDefinition local = new(type);
            Dispatcher.Body.Variables.Add(local);
            return local;
        }
    }

    /// <summary>The Cecil image of the lowered program with the instructions <paramref name="plant"/> returns inserted at the head
    /// of the dispatcher (<paramref name="plant"/> may also change the dispatcher elsewhere).</summary>
    private static byte[] PlantInDispatcher(Func<PlantSite, IEnumerable<Instruction>> plant) =>
        Rewrite(s_loweredByCecil.Value, module =>
        {
            TypeDefinition program = module.Types.Single(t => t.Name.StartsWith("_PRG_", StringComparison.Ordinal));
            MethodDefinition dispatcher = program.Methods.Single(m => m.Name == "__Dispatch");
            ILProcessor il = dispatcher.Body.GetILProcessor();
            Instruction first = dispatcher.Body.Instructions[0];
            foreach (Instruction i in plant(new PlantSite(module, dispatcher, il, program.Fields.First(f => f.IsStatic && f.IsInitOnly && f.FieldType.IsValueType))).ToList())
                il.InsertBefore(first, i);
        });

    private static readonly Lazy<byte[]> s_loweredByCecil = new(() => CompileLowered(new CecilBackend()));

    /// <summary><c>ldc.i4 value; conv.u; stloc local</c>: the unpin idiom's three instructions.</summary>
    private static Instruction[] StoreNativeInt(int value, VariableDefinition local) =>
        [Instruction.Create(OpCodes.Ldc_I4, value), Instruction.Create(OpCodes.Conv_U), Instruction.Create(OpCodes.Stloc, local)];

    /// <summary>A copy of the dispatcher's first <c>in</c> pass of a readonly profile, as the lowering emits it
    /// (<c>Int128 value; ldc.i4.0; ldsflda profile; ldc.i4.0; call FixedPointStore.Store</c>), its result popped.</summary>
    private static Instruction[] InPassOfAProfile(PlantSite p)
    {
        IList<Instruction> body = p.Dispatcher.Body.Instructions;
        int address = body.IndexOf(body.First(i => i.OpCode == OpCodes.Ldsflda));
        int call = body.IndexOf(body.Skip(address).First(i => i.OpCode == OpCodes.Call));
        // the value: ldc.i8 and its conversion, the two instructions before the rounding-mode ldc.i4.0
        return [.. body.Skip(address - 3).Take(call - address + 4).Select(Clone), Instruction.Create(OpCodes.Pop)];
    }

    private static Instruction Clone(Instruction i) => i.Operand switch
    {
        null => Instruction.Create(i.OpCode),
        int v => Instruction.Create(i.OpCode, v),
        long v => Instruction.Create(i.OpCode, v),
        sbyte v => Instruction.Create(i.OpCode, v),
        FieldReference f => Instruction.Create(i.OpCode, f),
        MethodReference m => Instruction.Create(i.OpCode, m),
        _ => throw new InvalidOperationException($"the in pass holds an unexpected operand: {i}"),
    };

    /// <summary>The planted dispatcher defect is reported untagged, with its code (and its offset, when given).</summary>
    private static void AssertUntaggedInDispatcher(byte[] planted, string code, int? offset = null)
    {
        IReadOnlyList<IlFinding> findings = IlVerifier.Verify(planted);
        Assert.True(IlVerifier.Unexpected(findings).Any(f => f.Text.StartsWith($"{DispatcherPrefix} {code}:", StringComparison.Ordinal)
            && (offset is null || f.Text.Contains($"Offset={offset}]", StringComparison.Ordinal))), $"no untagged {code}:\n{Join(findings)}");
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
            Assert.True(result.Success, $"{result.Status}: {string.Join(" | ", result.Diagnostics.Errors())}");
            return File.ReadAllBytes(dll);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Join(IEnumerable<IlFinding> findings) => string.Join("\n", findings.Select(f => f.ToString()));
}
