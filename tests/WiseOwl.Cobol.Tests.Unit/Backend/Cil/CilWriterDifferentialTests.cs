// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Runtime.Loader;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Backend.Cil.Srm;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>An assembly and its PDB as a writer wrote them.</summary>
internal sealed record Emitted(byte[] Pe, byte[] Pdb)
{
    /// <summary>Write <paramref name="module"/> with <paramref name="writer"/>, the PDB named as the seam names it.</summary>
    public static Emitted Write(IIlWriter writer, IlModule module)
    {
        using var pe = new MemoryStream();
        using var pdb = new MemoryStream();
        writer.Write(module, pe, pdb, new IlWriteOptions(module.AssemblyName + ".pdb"));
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
            using var pdb = new MemoryStream(Pdb);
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

    /// <summary>A built-in type named as a token (here <c>box int32</c>) needs <see cref="IlModule.CoreLibrary"/>; a module
    /// with none is refused by each writer with <see cref="IlModelException"/>, never written with a guessed scope.</summary>
    [Theory]
    [MemberData(nameof(WriterNames))]
    public void ABuiltInTypeToken_WithNoCoreLibrary_Throws(string writer)
    {
        IlModule module = IlFixtures.NewModule("NoCoreLibrary");
        var bcl = new IlFixtures.Bcl(module);
        module.CoreLibrary = null;
        IlTypeDef t = module.DefineType("Fixtures", "NoCoreLibrary", TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed, bcl.Object);
        IlFixtures.Method(t, "Run", IlFixtures.Static(IlFixtures.I4), [], b =>
        {
            b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Box, IlFixtures.I4); b.Emit(IlOp.Unbox_Any, IlFixtures.I4); b.Emit(IlOp.Ret);
        });
        Assert.Throws<IlModelException>(() => Emitted.Write(Writers.Of(writer), module));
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
