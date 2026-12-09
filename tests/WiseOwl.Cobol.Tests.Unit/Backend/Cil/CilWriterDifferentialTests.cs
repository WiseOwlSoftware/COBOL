// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Runtime.Loader;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>An assembly and its PDB as a writer wrote them.</summary>
internal sealed record Emitted(byte[] Pe, byte[] Pdb)
{
    /// <summary>Finish <paramref name="module"/> and write it with <paramref name="writer"/>, with its PDB.</summary>
    public static Emitted Write(IIlWriter writer, IlModule module)
    {
        using var pe = new MemoryStream();
        using var pdb = new MemoryStream();
        writer.Write(module.Finish(), pe, pdb);
        return new Emitted(pe.ToArray(), pdb.ToArray());
    }

    public string View => IlDecodedView.Decode(Pe, Pdb);

    /// <summary>Load the assembly (with its PDB) into a collectible context, hand it to <paramref name="use"/>, unload.</summary>
    public void Run(Action<Assembly> use)
    {
        var context = new AssemblyLoadContext("cil-fixture", isCollectible: true);
        try
        {
            using var pe = new MemoryStream(Pe);
            using var pdb = Pdb.Length == 0 ? null : new MemoryStream(Pdb);   // a write with no PDB loads without one
            use(context.LoadFromStream(pe, pdb));
        }
        finally
        {
            context.Unload();
        }
    }
}

/// <summary>The two writers under test, by name, so a theory row names the writer it ran.</summary>
internal static class Writers
{
    public static IIlWriter Of(string name) => name switch
    {
        "srm" => new SrmWriter(),
        "cecil" => new CecilWriter(),
        _ => throw new ArgumentOutOfRangeException(nameof(name), name, "the writers are srm and cecil"),
    };

    public static TheoryData<string> Names => ["srm", "cecil"];
}

/// <summary>
/// THE WRITER DIFFERENTIAL (kb/Work PB6834 package P3; the contract is <see cref="IIlWriter"/>'s): ONE finished module
/// is handed to both writers, and
/// <list type="number">
/// <item>their outputs decode (<see cref="IlDecodedView"/>) to the SAME text: every metadata row the seam states, every
/// instruction with its operand resolved, every clause, attribute value, sequence point and scope;</item>
/// <item>each output states what the seam gave it: every instruction in the form the body names (no writer re-chooses a
/// branch or macro form) and the max stack the body computed;</item>
/// <item>each assembly loads into a collectible context and RUNS to the result the fixture computed by hand;</item>
/// <item>each writer is deterministic: one module written twice gives the same bytes.</item>
/// </list>
/// A difference is printed as the first differing lines of the two views.
/// </summary>
public sealed class CilWriterDifferentialTests
{
    public static TheoryData<string> Fixtures => [.. IlFixtures.All.Select(f => f.Name)];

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

    /// <summary>Both writers' outputs of one module decode to one text.</summary>
    [Theory]
    [MemberData(nameof(Fixtures))]
    public void BothWriters_DecodeToTheSameView(string fixture)
    {
        IlModule module = IlFixtures.Named(fixture).Build();
        string srm = Emitted.Write(new SrmWriter(), module).View;
        string cecil = Emitted.Write(new CecilWriter(), module).View;
        Assert.True(srm == cecil, $"{fixture}: the writers disagree\n{IlDecodedView.Difference(srm, cecil)}");
    }

    /// <summary>The assembly runs to the result the fixture computed.</summary>
    [Theory]
    [MemberData(nameof(FixturesByWriter))]
    public void TheAssembly_Runs(string fixture, string writer)
    {
        IlFixture f = IlFixtures.Named(fixture);
        Emitted.Write(Writers.Of(writer), f.Build()).Run(f.Verify);
    }

    /// <summary>Every body is written in exactly the forms and with the max stack the seam states.</summary>
    [Theory]
    [MemberData(nameof(FixturesByWriter))]
    public void TheWriter_WritesTheFormsAndMaxStackGiven(string fixture, string writer)
    {
        IlModule module = IlFixtures.Named(fixture).Build();
        IReadOnlyDictionary<string, IlDecodedView.BodyFacts> written = IlDecodedView.Bodies(Emitted.Write(Writers.Of(writer), module).Pe);
        int checkedBodies = 0;
        foreach (IlTypeDef type in AllTypes(module.Types))
            foreach (IlMethodDef method in type.Methods)
            {
                if (method.Body is not { } body) continue;
                string key = $"{type.FullName.Replace('+', '/')}::{method.Name}";
                Assert.True(written.TryGetValue(key, out IlDecodedView.BodyFacts? facts), $"{writer} wrote no body for {key}");
                Assert.Equal(body.Instructions.Select(i => (ushort)i.Op).ToArray(), facts!.Opcodes.ToArray());
                // A tiny header (ECMA-335 II.25.4.2) states no max stack and implies 8, so it may carry a body whose
                // max stack is at most 8; a fat header states the seam's value exactly.
                if (facts.Tiny) Assert.True(body.MaxStack <= 8, $"{key}: a tiny header for a max stack of {body.MaxStack}");
                else Assert.Equal(body.MaxStack, facts.MaxStack);
                Assert.Equal(body.CodeSize, facts.CodeSize);
                checkedBodies++;
            }
        Assert.True(checkedBodies > 0, $"{fixture} has no body to check");
    }

    /// <summary>The PDB holds one MethodDebugInformation row per MethodDef of the assembly, whether or not any method has a sequence
    /// point (Portable PDB format, MethodDebugInformation table: "the table has exactly the same number of rows as the MethodDef
    /// table"), so a reader reads every method's points. A module with no point anywhere is the case (PB6875): Mono.Cecil wrote no
    /// row for it and System.Reflection.Metadata threw "Read out of bounds" in GetSequencePoints.</summary>
    [Theory]
    [MemberData(nameof(FixturesByWriter))]
    public void ThePdb_HasOneMethodDebugInformationRowPerMethod_AndEveryMethodsPointsRead(string fixture, string writer)
    {
        Emitted written = Emitted.Write(Writers.Of(writer), IlFixtures.Named(fixture).Build());
        using var pe = new System.Reflection.PortableExecutable.PEReader(System.Collections.Immutable.ImmutableArray.Create(written.Pe));
        MetadataReader image = pe.GetMetadataReader();
        using MetadataReaderProvider provider =
            MetadataReaderProvider.FromPortablePdbImage(System.Collections.Immutable.ImmutableArray.Create(written.Pdb));
        MetadataReader debug = provider.GetMetadataReader();
        Assert.Equal(image.MethodDefinitions.Count,
            debug.GetTableRowCount(TableIndex.MethodDebugInformation));
        foreach (MethodDefinitionHandle handle in image.MethodDefinitions)
            _ = debug.GetMethodDebugInformation(handle.ToDebugInformationHandle()).GetSequencePoints().ToArray();
    }

    /// <summary>The sorted tables the writers fill (MethodImpl by Class, ECMA-335 II.22.27; CustomAttribute by Parent,
    /// II.22.10) are sorted: the decoded view lists their rows per parent, which a reader finds by binary search, so an
    /// unsorted table would hide rows from both the view and the runtime.</summary>
    [Theory]
    [MemberData(nameof(FixturesByWriter))]
    public void TheSortedTables_AreSorted(string fixture, string writer)
    {
        byte[] pe = Emitted.Write(Writers.Of(writer), IlFixtures.Named(fixture).Build()).Pe;
        Assert.Empty(IlDecodedView.SortedTableViolations(pe));
    }

    /// <summary>The modreq'd void return of the init setter does not change the max stack: both writers state the
    /// seam's (a library that counts a modified void as a pushed value would state one more).</summary>
    [Fact]
    public void TheModifiedVoidReturn_KeepsTheSeamsMaxStack()
    {
        IlModule module = IlFixtures.Named("Modifiers").Build();
        IlMethodDef run = module.Types.Single(t => t.Name == "Modifiers").Methods.Single(m => m.Name == "Run");
        Assert.Equal(3, run.Body!.MaxStack);   // newobj, dup, ldc.i4.1: [o, o, 1]; the setter pops two and pushes nothing
        foreach (string writer in (string[])["srm", "cecil"])
        {
            IlDecodedView.BodyFacts facts = IlDecodedView.Bodies(Emitted.Write(Writers.Of(writer), module).Pe)["Fixtures.Modifiers::Run"];
            Assert.False(facts.Tiny, $"{writer}: Run has a local, so its header is fat and states its max stack");
            Assert.Equal(3, facts.MaxStack);
        }
    }

    /// <summary>The two writers state one max stack and one header form for EVERY body (the view holds it too; this
    /// names the body when they differ).</summary>
    [Theory]
    [MemberData(nameof(Fixtures))]
    public void BothWriters_StateOneMaxStackPerBody(string fixture)
    {
        IlModule module = IlFixtures.Named(fixture).Build();
        IReadOnlyDictionary<string, IlDecodedView.BodyFacts> srm = IlDecodedView.Bodies(Emitted.Write(new SrmWriter(), module).Pe);
        IReadOnlyDictionary<string, IlDecodedView.BodyFacts> cecil = IlDecodedView.Bodies(Emitted.Write(new CecilWriter(), module).Pe);
        Assert.Equal(srm.Keys.Order(StringComparer.Ordinal), cecil.Keys.Order(StringComparer.Ordinal));
        foreach (var (key, facts) in srm)
            Assert.True((facts.MaxStack, facts.Tiny) == (cecil[key].MaxStack, cecil[key].Tiny),
                $"{key}: srm states max stack {facts.MaxStack} ({(facts.Tiny ? "tiny" : "fat")}), cecil {cecil[key].MaxStack} ({(cecil[key].Tiny ? "tiny" : "fat")})");
    }

    /// <summary>
    /// PIN (kb/Work PB6835): Mono.Cecil 0.11.6's own max-stack computation counts a call to a method whose return is
    /// <c>modreq(IsExternalInit) void</c> as pushing a value, so it states one more than ECMA-335 III.1.7.4 gives; the
    /// Cecil writer therefore states the seam's value over Cecil's. The body below is the seam's 4 (three constants over
    /// the object the setter left), which Cecil counts as 5. A Cecil release that fixes the count turns this test red:
    /// then the Cecil writer's override and this pin can go.
    /// </summary>
    [Fact]
    public void Cecil_CountsAModreqVoidReturnAsAPush()
    {
        IlModule module = IlFixtures.NewModule("CecilPin");
        var bcl = new IlFixtures.Bcl(module);
        IlTypeRef options = module.TypeRef(bcl.Ref("System.Text.Json"), "System.Text.Json.Schema", "JsonSchemaExporterOptions", false);
        IlMethodRef ctor = module.MethodRef(options, ".ctor", IlFixtures.Instance(IlFixtures.Void));
        IlMethodRef setter = module.MethodRef(options, "set_TreatNullObliviousAsNonNullable",
            IlFixtures.Instance(module.Modified(IlFixtures.Void, bcl.Type("System.Runtime.CompilerServices", "IsExternalInit"), required: true), IlFixtures.Bool));
        IlTypeDef t = module.DefineType("Fixtures", "CecilPin", TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed, bcl.Object);
        IlMethodDef run = IlFixtures.Method(t, "Run", IlFixtures.Static(IlFixtures.I4), [], b =>
        {
            IlLocal o = b.DeclareLocal(options);
            b.Emit(IlOp.Newobj, ctor); b.Emit(IlOp.Dup); b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Callvirt, setter);   // [o]
            b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Ldc_I4, 2); b.Emit(IlOp.Ldc_I4, 3);                                // [o, 1, 2, 3]
            b.Emit(IlOp.Add); b.Emit(IlOp.Add); b.Emit(IlOp.Pop); b.Emit(IlOp.Stloc, o);
            b.Emit(IlOp.Ldc_I4, 6); b.Emit(IlOp.Ret);
        });
        Assert.Equal(4, run.Body!.MaxStack);

        var (cecil, bodies) = CecilModuleBuilder.Build(module.Finish());
        using (cecil)
        {
            using var image = new MemoryStream();
            cecil.Write(image, new Mono.Cecil.WriterParameters { DeterministicMvid = true });
            Assert.Equal(run.Body.MaxStack + 1, bodies.Single(b => ReferenceEquals(b.Seam, run)).Cecil.Body.MaxStackSize);
        }
        // The Cecil writer states the seam's value regardless.
        Assert.Equal(4, IlDecodedView.Bodies(Emitted.Write(new CecilWriter(), module).Pe)["Fixtures.CecilPin::Run"].MaxStack);
    }

    /// <summary>Every image is an IL-only executable image, a Dll exactly when the module is a library, with neither
    /// 32BITREQUIRED nor 32BITPREFERRED (ECMA-335 II.25.2.2.1, II.25.3.3.1); the bits the view masks
    /// (<see cref="IlDecodedView.WriterChosenCharacteristics"/>) are the only header bits left to the writer.</summary>
    [Theory]
    [MemberData(nameof(FixturesByWriter))]
    public void TheImageKind_IsStated(string fixture, string writer)
    {
        IlModule module = IlFixtures.Named(fixture).Build();
        using var reader = new System.Reflection.PortableExecutable.PEReader(new MemoryStream(Emitted.Write(Writers.Of(writer), module).Pe));
        var headers = reader.PEHeaders;
        Assert.True(headers.CoffHeader.Characteristics.HasFlag(System.Reflection.PortableExecutable.Characteristics.ExecutableImage));
        Assert.Equal(module.Kind == IlModuleKind.Library, headers.CoffHeader.Characteristics.HasFlag(System.Reflection.PortableExecutable.Characteristics.Dll));
        var flags = headers.CorHeader!.Flags;
        Assert.True(flags.HasFlag(System.Reflection.PortableExecutable.CorFlags.ILOnly));
        Assert.False(flags.HasFlag(System.Reflection.PortableExecutable.CorFlags.Requires32Bit));
        Assert.False(flags.HasFlag(System.Reflection.PortableExecutable.CorFlags.Prefers32Bit));
        Assert.Equal(module.EntryPoint is not null, headers.CorHeader.EntryPointTokenOrRelativeVirtualAddress != 0);
    }

    /// <summary>The recorded debug-directory difference (<see cref="IlDecodedView.WriterChosenDebugEntry"/>): the SRM
    /// writer writes a Reproducible entry and the Cecil writer does not. Either side changing turns this red.</summary>
    [Theory]
    [MemberData(nameof(FixturesByWriter))]
    public void TheReproducibleEntry_IsTheSrmWritersAlone(string fixture, string writer)
    {
        using var reader = new System.Reflection.PortableExecutable.PEReader(new MemoryStream(Emitted.Write(Writers.Of(writer), IlFixtures.Named(fixture).Build()).Pe));
        Assert.Equal(writer == "srm", reader.ReadDebugDirectory().Any(d => d.Type == IlDecodedView.WriterChosenDebugEntry));
    }

    /// <summary>A write with no PDB: no CodeView entry, the two views equal, and the assembly runs.</summary>
    [Theory]
    [MemberData(nameof(Fixtures))]
    public void AWriteWithNoPdb_AgreesAndRuns(string fixture)
    {
        IlFixture f = IlFixtures.Named(fixture);
        IlModule module = f.Build();
        var views = new List<string>();
        foreach (string writer in (string[])["srm", "cecil"])
        {
            using var pe = new MemoryStream();
            Writers.Of(writer).Write(module.Finish(), pe, null);
            byte[] image = pe.ToArray();
            string view = IlDecodedView.Decode(image, null);
            Assert.DoesNotContain("debug CodeView", view);
            views.Add(view);
            new Emitted(image, []).Run(f.Verify);
        }
        Assert.True(views[0] == views[1], $"{fixture} with no PDB: the writers disagree\n{IlDecodedView.Difference(views[0], views[1])}");
    }

    /// <summary>The MVID is a function of the module: two writes give one MVID, and another module another.</summary>
    [Theory]
    [MemberData(nameof(WriterNames))]
    public void TheMvid_IsStableAcrossWrites(string writer)
    {
        static Guid Mvid(byte[] pe)
        {
            using var reader = new System.Reflection.PortableExecutable.PEReader(new MemoryStream(pe));
            var md = System.Reflection.Metadata.PEReaderExtensions.GetMetadataReader(reader);
            return md.GetGuid(md.GetModuleDefinition().Mvid);
        }
        IlModule module = IlFixtures.Named("Shapes").Build();
        Guid first = Mvid(Emitted.Write(Writers.Of(writer), module).Pe);
        Assert.NotEqual(Guid.Empty, first);
        Assert.Equal(first, Mvid(Emitted.Write(Writers.Of(writer), module).Pe));
        Assert.Equal(first, Mvid(Emitted.Write(Writers.Of(writer), IlFixtures.Named("Shapes").Build()).Pe));
        Assert.NotEqual(first, Mvid(Emitted.Write(Writers.Of(writer), IlFixtures.Named("Generics").Build()).Pe));
    }

    /// <summary>One module written twice by one writer gives the same bytes (the contract's determinism).</summary>
    [Theory]
    [MemberData(nameof(FixturesByWriter))]
    public void TheWriter_IsDeterministic(string fixture, string writer)
    {
        IlModule module = IlFixtures.Named(fixture).Build();
        Emitted first = Emitted.Write(Writers.Of(writer), module), second = Emitted.Write(Writers.Of(writer), module);
        Assert.Equal(first.Pe, second.Pe);
        Assert.Equal(first.Pdb, second.Pdb);
    }

    /// <summary>The modreq of an init setter is written into the member reference, by both writers (else it would not
    /// bind, and <see cref="TheAssembly_Runs"/> would fail with a MissingMethodException).</summary>
    [Theory]
    [MemberData(nameof(WriterNames))]
    public void TheModifiedReturn_IsInTheView(string writer)
    {
        string view = Emitted.Write(Writers.Of(writer), IlFixtures.Named("Modifiers").Build()).View;
        Assert.Contains("set_TreatNullObliviousAsNonNullable instance default void modreq([System.Runtime]System.Runtime.CompilerServices.IsExternalInit)(boolean)", view);
        Assert.Contains("method Same default int32(int32 modopt([System.Runtime]System.Runtime.CompilerServices.IsConst))", view);
    }

    public static TheoryData<string> WriterNames => Writers.Names;

    /// <summary>A built-in type named as a token (here <c>box int32</c>) needs <see cref="IlModule.CoreLibrary"/>: a module
    /// with none is refused by <see cref="IlModule.Finish"/>, the one check before any writer (whose finished module is the
    /// only one a writer accepts), with the message naming the type, the instruction's method and the missing core library;
    /// it is never written with a guessed scope.</summary>
    [Fact]
    public void ABuiltInTypeToken_WithNoCoreLibrary_IsRefusedByFinish_NamingTheTypeAndTheMethod()
    {
        IlModule module = IlFixtures.NewModule("NoCoreLibrary");
        var bcl = new IlFixtures.Bcl(module);
        module.CoreLibrary = null;
        // The base type is named by a reference with its own scope, not as the built-in object, so the one token that needs
        // the core library is the box's int32 (a base of the built-in object was refused first, and the test once passed on it).
        IlTypeDef t = module.DefineType("Fixtures", "NoCoreLibrary", TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed,
            bcl.Type("System", "Object"));
        IlFixtures.Method(t, "Run", IlFixtures.Static(IlFixtures.I4), [], b =>
        {
            b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Box, IlFixtures.I4); b.Emit(IlOp.Unbox_Any, IlFixtures.I4); b.Emit(IlOp.Ret);
        });
        IlModelException refused = Assert.Throws<IlModelException>(() => module.Finish());
        Assert.Equal("the built-in type Int32 is named as a token in Fixtures.NoCoreLibrary::Run: instruction 1 (Box), "
            + "and the module states no core library", refused.Message);
    }

    internal static IEnumerable<IlTypeDef> AllTypes(IEnumerable<IlTypeDef> types)
    {
        foreach (IlTypeDef t in types)
        {
            yield return t;
            foreach (IlTypeDef n in AllTypes(t.NestedTypes)) yield return n;
        }
    }
}
