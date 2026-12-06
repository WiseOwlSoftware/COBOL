// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>One hand-built module, what running it must show, and the seam features it exercises.</summary>
/// <param name="Name">The fixture's name (its assembly is <c>Fixture.&lt;Name&gt;</c>).</param>
/// <param name="Build">Builds a fresh module; the differential builds ONE and hands that object to both writers.</param>
/// <param name="Verify">Runs the loaded assembly and asserts its results.</param>
internal sealed record IlFixture(string Name, Func<IlModule> Build, Action<Assembly> Verify)
{
    public override string ToString() => Name;
}

/// <summary>
/// THE WRITER FIXTURES (kb/Work PB6834 package P3): IL modules built by hand through the seam, each covering seam features
/// the lowering will use, each with an expected run result computed by hand from ECMA-335's semantics of the code written:
/// <list type="bullet">
/// <item><see cref="Branches"/>: a forward branch over exactly 127 bytes (short) and 128 (long), a backward branch at
/// both edges of the signed byte, <c>switch</c>, every <c>ldloc</c>/<c>stloc</c>/<c>ldloca</c>, <c>ldarg</c>/<c>starg</c>/<c>ldarga</c>
/// and <c>ldc</c> form, and a built-in type as a token (<c>box int32</c>, a TypeRef into <see cref="IlModule.CoreLibrary"/>).</item>
/// <item><see cref="Exceptions"/>: two catch clauses on one try, a filter, a fault and a finally around them, declared
/// outer first so the body builder must reorder them.</item>
/// <item><see cref="Generics"/>: a generic class and a generic value type instantiated (methods and a field on a TypeSpec
/// parent) and a generic method instantiated (a MethodSpec).</item>
/// <item><see cref="Modifiers"/>: a member reference whose return is <c>modreq(IsExternalInit) void</c> (an init setter of
/// the framework, which binds only if the modifier is written) and a method definition with a <c>modopt</c> parameter.</item>
/// <item><see cref="Attributes"/>: custom attributes on the assembly, a type, a method and a field, with enum (int and
/// byte underlying), string, char, bool, array, null-array and enum-array arguments, fixed and named (field and property).</item>
/// <item><see cref="Shapes"/>: a value type implementing a generic interface over itself with an explicit override
/// (MethodImpl), a nested type with a static field and a static constructor.</item>
/// <item><see cref="Debug"/>: a console application with an entry point, sequence points in two documents, a hidden
/// point, nested and sibling local scopes (one with no named local, which is not written) and named and unnamed locals.</item>
/// </list>
/// </summary>
internal static class IlFixtures
{
    public static IEnumerable<IlFixture> All =>
    [
        new("Branches", Branches, VerifyBranches),
        new("Exceptions", Exceptions, a =>
        {
            Assert.Equal(123456, Call(a, "Fixtures.Exceptions", "Run"));
            Assert.Equal(5, Call(a, "Fixtures.Exceptions", "Fat"));
        }),
        new("Locals", Locals, a => Assert.Equal(42, Call(a, "Fixtures.Locals", "Run"))),
        new("Generics", Generics, a => Assert.Equal(1249, Call(a, "Fixtures.Generics", "Run"))),
        new("Modifiers", Modifiers, a => Assert.Equal(42, Call(a, "Fixtures.Modifiers", "Run"))),
        new("Attributes", Attributes, VerifyAttributes),
        new("Shapes", Shapes, a => Assert.Equal(39, Call(a, "Fixtures.Shapes", "Run"))),
        new("Debug", Debug, a =>
        {
            Assert.Equal(17, a.EntryPoint!.Invoke(null, [Array.Empty<string>()]));
            Assert.Equal(7, Call(a, "Fixtures.Program", "Seven"));
        }),
    ];

    public static IlFixture Named(string name) => All.Single(f => f.Name == name);

    internal static object? Call(Assembly a, string type, string method, params object?[] args) =>
        a.GetType(type, throwOnError: true)!.GetMethod(method, BindingFlags.Public | BindingFlags.Static)!.Invoke(null, args);

    private const TypeAttributes StaticClass = TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit;
    private const MethodAttributes PublicStatic = MethodAttributes.Public | MethodAttributes.Static | MethodAttributes.HideBySig;
    private const MethodAttributes Constructor = MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName;

    internal static IlType I4 => IlPrimitiveType.Of(IlPrimitive.Int32);
    internal static IlType Void => IlPrimitiveType.Of(IlPrimitive.Void);
    internal static IlType Bool => IlPrimitiveType.Of(IlPrimitive.Boolean);
    internal static IlType Str => IlPrimitiveType.Of(IlPrimitive.String);

    internal static IlMethodSignature Static(IlType returns, params IlType[] parameters) => new(false, returns, [.. parameters]);
    internal static IlMethodSignature Instance(IlType returns, params IlType[] parameters) => new(true, returns, [.. parameters]);

    /// <summary>The framework assemblies a fixture references, by the identities the running framework has, so the
    /// assembly binds in this process.</summary>
    internal sealed class Bcl
    {
        public Bcl(IlModule module)
        {
            Module = module;
            Runtime = Ref("System.Runtime");
            module.CoreLibrary = Runtime;
            Object = IlPrimitiveType.Of(IlPrimitive.Object);
        }

        public IlModule Module { get; }
        public IlAssemblyRef Runtime { get; }
        public IlPrimitiveType Object { get; }

        public IlAssemblyRef Ref(string name)
        {
            AssemblyName identity = Assembly.Load(new AssemblyName(name)).GetName();
            return Module.AssemblyRef(name, identity.Version!, [.. identity.GetPublicKeyToken()!]);
        }

        public IlTypeRef Type(string ns, string name, bool isValueType = false) => Module.TypeRef(Runtime, ns, name, isValueType);
    }

    internal static IlModule NewModule(string name, IlModuleKind kind = IlModuleKind.Library) => new("Fixture." + name, kind);

    /// <summary>Define a public static method and give it the body <paramref name="emit"/> writes.</summary>
    internal static IlMethodDef Method(IlTypeDef type, string name, IlMethodSignature signature, ImmutableArray<string> parameters,
        Action<IlBodyBuilder> emit, MethodAttributes flags = PublicStatic)
    {
        IlMethodDef method = type.DefineMethod(name, flags, signature, parameters);
        var b = new IlBodyBuilder();
        emit(b);
        method.Body = b.Build(signature);
        return method;
    }

    private static void Ldarg(this IlBodyBuilder b, int index) => b.EmitArgument(IlOp.Ldarg, index);

    // ---- Branches -------------------------------------------------------------------------------------------------

    private static IlModule Branches()
    {
        IlModule m = NewModule("Branches");
        var bcl = new Bcl(m);
        IlTypeDef t = m.DefineType("Fixtures", "Branches", StaticClass, bcl.Object);

        // OverN(x): a brtrue over exactly N bytes (ldc.i4 1000 = 5, N - 6 nops, ret = 1). ECMA-335 III.3.18: the target is
        // relative to the next instruction, so the displacement is N: 127 fits a signed byte, 128 does not.
        foreach (int span in (int[])[127, 128])
            Method(t, $"Over{span}", Static(I4, I4), ["x"], b =>
            {
                IlLabel taken = b.DefineLabel();
                b.Ldarg(0);
                b.Branch(IlOp.Brtrue, taken);
                b.Emit(IlOp.Ldc_I4, 1000);
                for (int k = 0; k < span - 6; k++) b.Emit(IlOp.Nop);
                b.Emit(IlOp.Ret);
                b.MarkLabel(taken);
                b.Emit(IlOp.Ldc_I4, 7);
                b.Emit(IlOp.Ret);
            });

        // LoopP(n) = 1 + 2 + ... + n with P nops in the loop body. The backward ble (short: 2 bytes) jumps back over the
        // check (ldloc i, ldarg.0: 2 bytes), the pad and the 8 one-byte body instructions: displacement -(12 + P), which
        // fits a signed byte for P = 116 (-128) and not for P = 117 (-129).
        foreach (int pad in (int[])[116, 117])
            Method(t, $"Loop{pad}", Static(I4, I4), ["n"], b =>
            {
                IlLocal i = b.DeclareLocal(I4), s = b.DeclareLocal(I4);
                IlLabel top = b.DefineLabel(), check = b.DefineLabel();
                b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Stloc, s);
                b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Stloc, i);
                b.Branch(IlOp.Br, check);
                b.MarkLabel(top);
                for (int k = 0; k < pad; k++) b.Emit(IlOp.Nop);
                b.Emit(IlOp.Ldloc, s); b.Emit(IlOp.Ldloc, i); b.Emit(IlOp.Add); b.Emit(IlOp.Stloc, s);
                b.Emit(IlOp.Ldloc, i); b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Add); b.Emit(IlOp.Stloc, i);
                b.MarkLabel(check);
                b.Emit(IlOp.Ldloc, i); b.Ldarg(0);
                b.Branch(IlOp.Ble, top);
                b.Emit(IlOp.Ldloc, s);
                b.Emit(IlOp.Ret);
            });

        // Pick(k): switch to 10, 20 or 300; -1 past the table (ECMA-335 III.3.66: an out-of-range value falls through).
        Method(t, "Pick", Static(I4, I4), ["k"], b =>
        {
            IlLabel a = b.DefineLabel(), c = b.DefineLabel(), d = b.DefineLabel();
            b.Ldarg(0);
            b.Switch([a, c, d]);
            b.Emit(IlOp.Ldc_I4, -1); b.Emit(IlOp.Ret);
            b.MarkLabel(a); b.Emit(IlOp.Ldc_I4, 10); b.Emit(IlOp.Ret);
            b.MarkLabel(c); b.Emit(IlOp.Ldc_I4, 20); b.Emit(IlOp.Ret);
            b.MarkLabel(d); b.Emit(IlOp.Ldc_I4, 300); b.Emit(IlOp.Ret);
        });

        // Locals6(): slots 0-5 hold 1..6 (stloc.0-3, stloc.s 4-5), summed (ldloc.0-3, ldloc.s), plus slot 5 again
        // through ldloca.s and ldind.i4: 21 + 6 = 27.
        Method(t, "Locals6", Static(I4), [], b =>
        {
            var locals = Enumerable.Range(0, 6).Select(_ => b.DeclareLocal(I4)).ToArray();
            for (int k = 0; k < 6; k++) { b.Emit(IlOp.Ldc_I4, k + 1); b.Emit(IlOp.Stloc, locals[k]); }
            b.Emit(IlOp.Ldloc, locals[0]);
            for (int k = 1; k < 6; k++) { b.Emit(IlOp.Ldloc, locals[k]); b.Emit(IlOp.Add); }
            b.Emit(IlOp.Ldloca, locals[5]); b.Emit(IlOp.Ldind_I4); b.Emit(IlOp.Add);
            b.Emit(IlOp.Ret);
        });

        // Args5(a, b, c, d, e): e *= 2 (ldarg.s, starg.s), then *(&a) + b + c + d + e (ldarga.s, ldarg.1-3, ldarg.s).
        // Args5(1, 2, 3, 4, 5) = 1 + 2 + 3 + 4 + 10 = 20.
        Method(t, "Args5", Static(I4, I4, I4, I4, I4, I4), ["a", "b", "c", "d", "e"], b =>
        {
            b.Ldarg(4); b.Emit(IlOp.Ldc_I4, 2); b.Emit(IlOp.Mul); b.EmitArgument(IlOp.Starg, 4);
            b.EmitArgument(IlOp.Ldarga, 0); b.Emit(IlOp.Ldind_I4);
            for (int k = 1; k <= 4; k++) { b.Ldarg(k); b.Emit(IlOp.Add); }
            b.Emit(IlOp.Ret);
        });

        // Constants(): -1 + 0 + ... + 8 (ldc.i4.m1, ldc.i4.0-8) = 35; + 100 - 128 (ldc.i4.s) + 1000 - 129 (ldc.i4) = 878;
        // + (int)(2^33 + 3) (ldc.i8, conv.i4 keeps the low 32 bits) = 881; + (int)2.5 (ldc.r8) + (int)1.5f (ldc.r4) = 884;
        // the total boxed and unboxed through int32 as a type token (box int32, unbox.any int32): 884.
        Method(t, "Constants", Static(I4), [], b =>
        {
            b.Emit(IlOp.Ldc_I4, -1);
            for (int k = 0; k <= 8; k++) { b.Emit(IlOp.Ldc_I4, k); b.Emit(IlOp.Add); }
            foreach (int v in (int[])[100, -128, 1000, -129]) { b.Emit(IlOp.Ldc_I4, v); b.Emit(IlOp.Add); }
            b.Emit(IlOp.Ldc_I8, (1L << 33) + 3); b.Emit(IlOp.Conv_I4); b.Emit(IlOp.Add);
            b.Emit(IlOp.Ldc_R8, 2.5); b.Emit(IlOp.Conv_I4); b.Emit(IlOp.Add);
            b.Emit(IlOp.Ldc_R4, 1.5f); b.Emit(IlOp.Conv_I4); b.Emit(IlOp.Add);
            b.Emit(IlOp.Box, I4); b.Emit(IlOp.Unbox_Any, I4);
            b.Emit(IlOp.Ret);
        });
        return m;
    }

    private static void VerifyBranches(Assembly a)
    {
        const string t = "Fixtures.Branches";
        Assert.Equal(1000, Call(a, t, "Over127", 0)); Assert.Equal(7, Call(a, t, "Over127", 1));
        Assert.Equal(1000, Call(a, t, "Over128", 0)); Assert.Equal(7, Call(a, t, "Over128", 1));
        Assert.Equal(55, Call(a, t, "Loop116", 10)); Assert.Equal(55, Call(a, t, "Loop117", 10));
        Assert.Equal(0, Call(a, t, "Loop116", 0));
        Assert.Equal(10, Call(a, t, "Pick", 0)); Assert.Equal(20, Call(a, t, "Pick", 1));
        Assert.Equal(300, Call(a, t, "Pick", 2)); Assert.Equal(-1, Call(a, t, "Pick", 3)); Assert.Equal(-1, Call(a, t, "Pick", -1));
        Assert.Equal(27, Call(a, t, "Locals6"));
        Assert.Equal(20, Call(a, t, "Args5", 1, 2, 3, 4, 5));
        Assert.Equal(884, Call(a, t, "Constants"));
    }

    // ---- Exceptions -----------------------------------------------------------------------------------------------

    private static IlModule Exceptions()
    {
        IlModule m = NewModule("Exceptions");
        var bcl = new Bcl(m);
        IlTypeRef ioe = bcl.Type("System", "InvalidOperationException"), arg = bcl.Type("System", "ArgumentException"), ex = bcl.Type("System", "Exception");
        IlMethodRef ioeCtor = m.MethodRef(ioe, ".ctor", Instance(Void)), argCtor = m.MethodRef(arg, ".ctor", Instance(Void));
        IlTypeDef t = m.DefineType("Fixtures", "Exceptions", StaticClass, bcl.Object);

        // r = r * 10 + step at each step the run passes: 1 (try), 2 (catch InvalidOperationException; the second catch,
        // of Exception, does not run), 3 (try), 4 (the filter accepts ArgumentException), 5 (try; its fault does not run),
        // 6 (the outer finally): 123456.
        Method(t, "Run", Static(I4), [], b =>
        {
            IlLocal r = b.DeclareLocal(I4);
            void Step(int k) { b.Emit(IlOp.Ldloc, r); b.Emit(IlOp.Ldc_I4, 10); b.Emit(IlOp.Mul); b.Emit(IlOp.Ldc_I4, k); b.Emit(IlOp.Add); b.Emit(IlOp.Stloc, r); }
            IlLabel outerTry = b.DefineLabel(), outerHandler = b.DefineLabel(), end = b.DefineLabel();
            IlLabel t1 = b.DefineLabel(), h1 = b.DefineLabel(), h1b = b.DefineLabel(), after1 = b.DefineLabel();
            IlLabel t2 = b.DefineLabel(), f2 = b.DefineLabel(), h2 = b.DefineLabel(), after2 = b.DefineLabel();
            IlLabel t3 = b.DefineLabel(), h3 = b.DefineLabel(), after3 = b.DefineLabel();

            b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Stloc, r);
            b.MarkLabel(outerTry);
            b.MarkLabel(t1);
            Step(1); b.Emit(IlOp.Newobj, ioeCtor); b.Emit(IlOp.Throw);
            b.MarkLabel(h1); b.Emit(IlOp.Pop); Step(2); b.Branch(IlOp.Leave, after1);
            b.MarkLabel(h1b); b.Emit(IlOp.Pop); Step(9); b.Branch(IlOp.Leave, after1);
            b.MarkLabel(after1);
            b.MarkLabel(t2);
            Step(3); b.Emit(IlOp.Newobj, argCtor); b.Emit(IlOp.Throw);
            b.MarkLabel(f2); b.Emit(IlOp.Isinst, arg); b.Emit(IlOp.Ldnull); b.Emit(IlOp.Cgt_Un); b.Emit(IlOp.Endfilter);
            b.MarkLabel(h2); b.Emit(IlOp.Pop); Step(4); b.Branch(IlOp.Leave, after2);
            b.MarkLabel(after2);
            b.MarkLabel(t3);
            Step(5); b.Branch(IlOp.Leave, after3);
            b.MarkLabel(h3); Step(9); b.Emit(IlOp.Endfinally);
            b.MarkLabel(after3);
            b.Branch(IlOp.Leave, end);
            b.MarkLabel(outerHandler); Step(6); b.Emit(IlOp.Endfinally);
            b.MarkLabel(end);
            b.Emit(IlOp.Ldloc, r); b.Emit(IlOp.Ret);

            // Declared outermost first: the body builder orders the image inner before outer (ECMA-335 I.12.4.2.5).
            b.AddFinally(outerTry, outerHandler, outerHandler, end);
            b.AddCatch(t1, h1, h1, h1b, ioe);
            b.AddCatch(t1, h1, h1b, after1, ex);
            b.AddFilter(t2, f2, f2, h2, after2);
            b.AddFault(t3, h3, h3, after3);
        });

        // Fat(): a try block of 301 bytes, past the 255 a small clause's TryLength holds (ECMA-335 II.25.4.6), so the
        // section is written in the fat format. The finally runs and returns nothing; Fat returns 5.
        Method(t, "Fat", Static(I4), [], b =>
        {
            IlLocal r = b.DeclareLocal(I4);
            IlLabel tryStart = b.MarkNewLabel(), handler = b.DefineLabel(), end = b.DefineLabel();
            for (int k = 0; k < 300; k++) b.Emit(IlOp.Nop);
            b.Branch(IlOp.Leave, end);
            b.MarkLabel(handler); b.Emit(IlOp.Ldc_I4, 5); b.Emit(IlOp.Stloc, r); b.Emit(IlOp.Endfinally);
            b.MarkLabel(end); b.Emit(IlOp.Ldloc, r); b.Emit(IlOp.Ret);
            b.AddFinally(tryStart, handler, handler, end);
        });
        return m;
    }

    // ---- Locals ---------------------------------------------------------------------------------------------------

    private static IlModule Locals()
    {
        IlModule m = NewModule("Locals");
        var bcl = new Bcl(m);
        IlTypeDef t = m.DefineType("Fixtures", "Locals", StaticClass, bcl.Object);

        // A managed-pointer local and a pinned one (ECMA-335 II.23.2.6, II.7.1.2): V = 21; R = &V; P = &V (pinned);
        // *R + *P = 42; P is cleared to unpin.
        Method(t, "Run", Static(I4), [], b =>
        {
            IlLocal v = b.DeclareLocal(I4, "V"), r = b.DeclareLocal(m.ByRef(I4), "R"), p = b.DeclareLocal(m.ByRef(I4), "P", pinned: true);
            b.Emit(IlOp.Ldc_I4, 21); b.Emit(IlOp.Stloc, v);
            b.Emit(IlOp.Ldloca, v); b.Emit(IlOp.Stloc, r);
            b.Emit(IlOp.Ldloca, v); b.Emit(IlOp.Stloc, p);
            b.Emit(IlOp.Ldloc, r); b.Emit(IlOp.Ldind_I4);
            b.Emit(IlOp.Ldloc, p); b.Emit(IlOp.Ldind_I4);
            b.Emit(IlOp.Add);
            b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Conv_U); b.Emit(IlOp.Stloc, p);
            b.Emit(IlOp.Ret);
        });
        return m;
    }

    // ---- Generics -------------------------------------------------------------------------------------------------

    private static IlModule Generics()
    {
        IlModule m = NewModule("Generics");
        var bcl = new Bcl(m);
        IlAssemblyRef collections = bcl.Ref("System.Collections");
        IlGenericInstanceType listOfInt = m.Generic(m.TypeRef(collections, "System.Collections.Generic", "List`1", false), I4);
        IlType t0 = IlGenericParameterType.OfType(0), t1 = IlGenericParameterType.OfType(1);
        IlMethodRef listCtor = m.MethodRef(listOfInt, ".ctor", Instance(Void));
        IlMethodRef add = m.MethodRef(listOfInt, "Add", Instance(Void, t0));
        IlMethodRef count = m.MethodRef(listOfInt, "get_Count", Instance(I4));
        IlMethodRef item = m.MethodRef(listOfInt, "get_Item", Instance(t0, I4));
        IlMethodRef empty = m.MethodRef(bcl.Type("System", "Array"), "Empty", new IlMethodSignature(false, m.ArrayOf(IlGenericParameterType.OfMethod(0)), [], 1));
        IlMethodInstance emptyOfString = m.MethodInstance(empty, Str);
        IlMethodRef max = m.MethodRef(bcl.Type("System", "Math"), "Max", Static(I4, I4, I4));
        IlGenericInstanceType pair = m.Generic(bcl.Type("System", "ValueTuple`2", isValueType: true), I4, Str);
        IlMethodRef pairCtor = m.MethodRef(pair, ".ctor", Instance(Void, t0, t1));
        IlFieldRef item1 = m.FieldRef(pair, "Item1", t0);
        IlTypeDef t = m.DefineType("Fixtures", "Generics", StaticClass, bcl.Object);

        // A list of [40, 2]: Count * 100 + [0] + [1] = 242; + Array.Empty<string>().Length (0) + Math.Max(3, 7) = 249;
        // + new ValueTuple<int, string>(1000, "x").Item1 = 1249.
        Method(t, "Run", Static(I4), [], b =>
        {
            IlLocal list = b.DeclareLocal(listOfInt), vt = b.DeclareLocal(pair);
            b.Emit(IlOp.Newobj, listCtor); b.Emit(IlOp.Stloc, list);
            b.Emit(IlOp.Ldloc, list); b.Emit(IlOp.Ldc_I4, 40); b.Emit(IlOp.Callvirt, add);
            b.Emit(IlOp.Ldloc, list); b.Emit(IlOp.Ldc_I4, 2); b.Emit(IlOp.Callvirt, add);
            b.Emit(IlOp.Ldloc, list); b.Emit(IlOp.Callvirt, count); b.Emit(IlOp.Ldc_I4, 100); b.Emit(IlOp.Mul);
            b.Emit(IlOp.Ldloc, list); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Callvirt, item); b.Emit(IlOp.Add);
            b.Emit(IlOp.Ldloc, list); b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Callvirt, item); b.Emit(IlOp.Add);
            b.Emit(IlOp.Call, emptyOfString); b.Emit(IlOp.Ldlen); b.Emit(IlOp.Conv_I4); b.Emit(IlOp.Add);
            b.Emit(IlOp.Ldc_I4, 3); b.Emit(IlOp.Ldc_I4, 7); b.Emit(IlOp.Call, max); b.Emit(IlOp.Add);
            b.Emit(IlOp.Ldc_I4, 1000); b.Emit(IlOp.Ldstr, "x"); b.Emit(IlOp.Newobj, pairCtor); b.Emit(IlOp.Stloc, vt);
            b.Emit(IlOp.Ldloca, vt); b.Emit(IlOp.Ldfld, item1); b.Emit(IlOp.Add);
            b.Emit(IlOp.Ret);
        });
        return m;
    }

    // ---- Modifiers ------------------------------------------------------------------------------------------------

    private static IlModule Modifiers()
    {
        IlModule m = NewModule("Modifiers");
        var bcl = new Bcl(m);
        IlAssemblyRef json = bcl.Ref("System.Text.Json");
        IlTypeRef options = m.TypeRef(json, "System.Text.Json.Schema", "JsonSchemaExporterOptions", false);
        IlTypeRef isExternalInit = bcl.Type("System.Runtime.CompilerServices", "IsExternalInit");
        IlTypeRef isConst = bcl.Type("System.Runtime.CompilerServices", "IsConst");
        IlMethodRef ctor = m.MethodRef(options, ".ctor", Instance(Void));
        // An init accessor: ECMA-335 II.7.1.1, a required modifier is part of the signature a reference must match.
        IlMethodRef setter = m.MethodRef(options, "set_TreatNullObliviousAsNonNullable", Instance(m.Modified(Void, isExternalInit, required: true), Bool));
        IlMethodRef getter = m.MethodRef(options, "get_TreatNullObliviousAsNonNullable", Instance(Bool));
        IlTypeDef t = m.DefineType("Fixtures", "Modifiers", StaticClass, bcl.Object);

        IlMethodDef same = Method(t, "Same", Static(I4, m.Modified(I4, isConst, required: false)), ["x"], b => { b.Ldarg(0); b.Emit(IlOp.Ret); });

        // The init setter stores true, the getter reads it back (1); + Same(41) = 42. The local gives Run a fat header,
        // which states its max stack (3: [options, options, 1] before the setter).
        Method(t, "Run", Static(I4), [], b =>
        {
            IlLocal result = b.DeclareLocal(I4);
            b.Emit(IlOp.Newobj, ctor); b.Emit(IlOp.Dup);
            b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Callvirt, setter);
            b.Emit(IlOp.Callvirt, getter);
            b.Emit(IlOp.Ldc_I4, 41); b.Emit(IlOp.Call, same); b.Emit(IlOp.Add);
            b.Emit(IlOp.Stloc, result); b.Emit(IlOp.Ldloc, result);
            b.Emit(IlOp.Ret);
        });
        return m;
    }

    // ---- Attributes -----------------------------------------------------------------------------------------------

    private static IlModule Attributes()
    {
        IlModule m = NewModule("Attributes");
        var bcl = new Bcl(m);
        IlTypeRef attribute = bcl.Type("System", "Attribute");
        IlTypeRef targets = bcl.Type("System", "AttributeTargets", isValueType: true);
        IlTypeRef days = bcl.Type("System", "DayOfWeek", isValueType: true);
        IlTypeRef rules = bcl.Type("System.Security", "SecurityRuleSet", isValueType: true);   // a byte enumeration
        IlMethodRef usageCtor = m.MethodRef(bcl.Type("System", "AttributeUsageAttribute"), ".ctor", Instance(Void, targets));
        IlMethodRef metadataCtor = m.MethodRef(bcl.Type("System.Reflection", "AssemblyMetadataAttribute"), ".ctor", Instance(Void, Str, Str));
        IlMethodRef obsoleteCtor = m.MethodRef(bcl.Type("System", "ObsoleteAttribute"), ".ctor", Instance(Void, Str, Bool));
        IlMethodRef attributeCtor = m.MethodRef(attribute, ".ctor", Instance(Void));

        IlTypeDef mark = m.DefineType("Fixtures", "MarkAttribute", TypeAttributes.Public | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit, attribute);
        mark.DefineField("Days", FieldAttributes.Public, m.ArrayOf(days));
        mark.DefineField("Rules", FieldAttributes.Public, rules);
        IlMethodDef markCtor = Method(mark, ".ctor", Instance(Void, m.ArrayOf(Str), m.ArrayOf(IlPrimitiveType.Of(IlPrimitive.Char)), targets),
            ["names", "chars", "target"], b => { b.Ldarg(0); b.Emit(IlOp.Call, attributeCtor); b.Emit(IlOp.Ret); }, Constructor);
        mark.AddAttribute(new IlAttribute(usageCtor, [Enum(targets, 32767)],
            [new IlAttributeNamedArgument(false, "AllowMultiple", new IlAttributePrimitive(IlPrimitive.Boolean, true))]));

        m.AddAssemblyAttribute(new IlAttribute(metadataCtor, [Text("fixture"), Text("attributes")], []));
        m.AddAssemblyAttribute(new IlAttribute(markCtor,
            [
                new IlAttributeArray(Text(null), [Text("a"), Text(null)]),
                new IlAttributeArray(Char('\0'), [Char('x'), Char('y')]),
                Enum(targets, 64),   // AttributeTargets.Method
            ],
            [
                new IlAttributeNamedArgument(true, "Days", new IlAttributeArray(Enum(days, 0), [Enum(days, 1), Enum(days, 5)])),
                new IlAttributeNamedArgument(true, "Rules", new IlAttributeEnum(rules, IlPrimitive.Byte, 2)),
            ]));

        IlTypeDef holder = m.DefineType("Fixtures", "Attributed", StaticClass, bcl.Object);
        IlFieldDef old = holder.DefineField("Old", FieldAttributes.Public | FieldAttributes.Static, I4);
        old.AddAttribute(new IlAttribute(obsoleteCtor, [Text("old"), new IlAttributePrimitive(IlPrimitive.Boolean, false)], []));
        IlMethodDef run = Method(holder, "Run", Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 7); b.Emit(IlOp.Ret); });
        run.AddAttribute(new IlAttribute(markCtor,
            [new IlAttributeArray(Text(null), default), new IlAttributeArray(Char('\0'), []), Enum(targets, 4)],
            [new IlAttributeNamedArgument(true, "Rules", new IlAttributeEnum(rules, IlPrimitive.Byte, 1))]));
        return m;

        static IlAttributePrimitive Text(string? s) => new(IlPrimitive.String, s);
        static IlAttributePrimitive Char(char c) => new(IlPrimitive.Char, c);
        static IlAttributeEnum Enum(IlTypeRef type, long value) => new(type, IlPrimitive.Int32, value);
    }

    private static void VerifyAttributes(Assembly a)
    {
        Assert.Equal(7, Call(a, "Fixtures.Attributed", "Run"));
        CustomAttributeData metadata = a.GetCustomAttributesData().Single(d => d.AttributeType.Name == "AssemblyMetadataAttribute");
        Assert.Equal(["fixture", "attributes"], metadata.ConstructorArguments.Select(x => x.Value));

        CustomAttributeData onAssembly = a.GetCustomAttributesData().Single(d => d.AttributeType.Name == "MarkAttribute");
        Assert.Equal(["a", null], Items(onAssembly.ConstructorArguments[0]));
        Assert.Equal(['x', 'y'], Items(onAssembly.ConstructorArguments[1]));
        Assert.Equal(64, onAssembly.ConstructorArguments[2].Value);
        Assert.Equal([1, 5], Items(onAssembly.NamedArguments.Single(n => n.MemberName == "Days").TypedValue));
        Assert.Equal((byte)2, onAssembly.NamedArguments.Single(n => n.MemberName == "Rules").TypedValue.Value);

        Type attributed = a.GetType("Fixtures.Attributed", throwOnError: true)!;
        CustomAttributeData onMethod = attributed.GetMethod("Run")!.GetCustomAttributesData().Single();
        Assert.Null(onMethod.ConstructorArguments[0].Value);
        Assert.Empty(Items(onMethod.ConstructorArguments[1]));
        Assert.Equal(4, onMethod.ConstructorArguments[2].Value);
        Assert.Equal((byte)1, onMethod.NamedArguments.Single().TypedValue.Value);

        CustomAttributeData onField = attributed.GetField("Old")!.GetCustomAttributesData().Single();
        Assert.Equal(["old", false], onField.ConstructorArguments.Select(x => x.Value));

        CustomAttributeData usage = a.GetType("Fixtures.MarkAttribute", throwOnError: true)!.GetCustomAttributesData().Single();
        Assert.Equal(32767, usage.ConstructorArguments.Single().Value);
        Assert.Equal(true, usage.NamedArguments.Single(n => n.MemberName == "AllowMultiple").TypedValue.Value);

        static object?[] Items(CustomAttributeTypedArgument arg) =>
            [.. ((IEnumerable<CustomAttributeTypedArgument>)arg.Value!).Select(x => x.Value)];
    }

    // ---- Shapes ---------------------------------------------------------------------------------------------------

    private static IlModule Shapes()
    {
        IlModule m = NewModule("Shapes");
        var bcl = new Bcl(m);
        IlMethodRef sign = m.MethodRef(bcl.Type("System", "Math"), "Sign", Static(I4, I4));

        IlTypeDef point = m.DefineType("Fixtures", "Point",
            TypeAttributes.Public | TypeAttributes.Sealed | TypeAttributes.SequentialLayout | TypeAttributes.BeforeFieldInit,
            bcl.Type("System", "ValueType"), isValueType: true);
        IlFieldDef x = point.DefineField("X", FieldAttributes.Public, I4);
        IlGenericInstanceType comparable = m.Generic(bcl.Type("System", "IComparable`1"), point);
        point.AddInterface(comparable);
        IlMethodRef compareTo = m.MethodRef(comparable, "CompareTo", Instance(I4, IlGenericParameterType.OfType(0)));
        // CompareTo(other) = Math.Sign(X - other.X).
        IlMethodDef impl = Method(point, "System.IComparable<Fixtures.Point>.CompareTo", Instance(I4, point), ["other"], b =>
        {
            b.Ldarg(0); b.Emit(IlOp.Ldfld, x); b.Ldarg(1); b.Emit(IlOp.Ldfld, x); b.Emit(IlOp.Sub);
            b.Emit(IlOp.Call, sign); b.Emit(IlOp.Ret);
        }, MethodAttributes.Private | MethodAttributes.Final | MethodAttributes.Virtual | MethodAttributes.HideBySig | MethodAttributes.NewSlot);
        point.AddOverride(impl, compareTo);
        // A second interface, defined by this module after Point, so Point's InterfaceImpl rows hold a TypeSpec and a
        // TypeDef: the table's sort by (Class, Interface) has two rows of one class to order (ECMA-335 II.22.23).
        IlTypeDef marker = m.DefineType("Fixtures", "IMarker", TypeAttributes.Public | TypeAttributes.Interface | TypeAttributes.Abstract, null);
        point.AddInterface(marker);

        IlTypeDef shapes = m.DefineType("Fixtures", "Shapes", StaticClass, bcl.Object);
        // Nested types two deep and two wide: TypeDef rows in pre-order and NestedClass rows sorted (II.22.32).
        IlTypeDef other = shapes.DefineNestedType("Other", TypeAttributes.NestedPublic | TypeAttributes.Abstract | TypeAttributes.Sealed, bcl.Object);
        other.DefineNestedType("Deep", TypeAttributes.NestedPublic | TypeAttributes.Abstract | TypeAttributes.Sealed, bcl.Object);
        IlTypeDef counter = shapes.DefineNestedType("Counter", TypeAttributes.NestedPublic | TypeAttributes.Abstract | TypeAttributes.Sealed, bcl.Object);
        IlFieldDef total = counter.DefineField("Count", FieldAttributes.Public | FieldAttributes.Static, I4);
        Method(counter, ".cctor", Static(Void), [], b => { b.Emit(IlOp.Ldc_I4, 40); b.Emit(IlOp.Stsfld, total); b.Emit(IlOp.Ret); },
            MethodAttributes.Private | MethodAttributes.Static | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName);

        // ((IComparable<Point>)new Point { X = 3 }).CompareTo(new Point { X = 5 }) = -1; + Counter.Count (40) = 39.
        Method(shapes, "Run", Static(I4), [], b =>
        {
            IlLocal p = b.DeclareLocal(point), q = b.DeclareLocal(point);
            foreach (var (local, value) in new[] { (p, 3), (q, 5) })
            {
                b.Emit(IlOp.Ldloca, local); b.Emit(IlOp.Initobj, point);
                b.Emit(IlOp.Ldloca, local); b.Emit(IlOp.Ldc_I4, value); b.Emit(IlOp.Stfld, x);
            }
            b.Emit(IlOp.Ldloc, p); b.Emit(IlOp.Box, point); b.Emit(IlOp.Ldloc, q); b.Emit(IlOp.Callvirt, compareTo);
            b.Emit(IlOp.Ldsfld, total); b.Emit(IlOp.Add);
            b.Emit(IlOp.Ret);
        });
        return m;
    }

    // ---- Debug ----------------------------------------------------------------------------------------------------

    private static IlModule Debug()
    {
        IlModule m = NewModule("Debug", IlModuleKind.ConsoleApplication);
        var bcl = new Bcl(m);
        IlDocument source = m.Document("fixtures/debug.cob"), copybook = m.Document("fixtures/copy/book.cpy");
        IlTypeDef program = m.DefineType("Fixtures", "Program", StaticClass, bcl.Object);

        // Seven(): its FIRST point is hidden (a portable PDB whose first record is hidden still names its document), then
        // a visible one in the copybook.
        Method(program, "Seven", Static(I4), [], b =>
        {
            b.MarkHiddenSequencePoint(source);
            b.Emit(IlOp.Nop);
            b.MarkSequencePoint(copybook, 9, 8, 9, 20);
            b.Emit(IlOp.Ldc_I4, 7);
            b.Emit(IlOp.Ret);
        });

        // TOTAL = 5; for I in 0..2: TOTAL += I (8); J = TOTAL * 2; TOTAL = J (16); K = TOTAL + 1 (17); return K.
        m.EntryPoint = Method(program, "Main", Static(I4, m.ArrayOf(Str)), ["args"], b =>
        {
            IlLocal total = b.DeclareLocal(I4, "TOTAL"), scratch = b.DeclareLocal(I4);
            b.MarkSequencePoint(source, 1, 8, 1, 30);
            b.Emit(IlOp.Ldc_I4, 5); b.Emit(IlOp.Stloc, total);

            b.OpenLocalScope();
            IlLocal i = b.DeclareLocal(I4, "I");
            IlLabel top = b.DefineLabel(), check = b.DefineLabel();
            b.MarkSequencePoint(source, 2, 8, 2, 20);
            b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Stloc, i);
            b.Branch(IlOp.Br, check);
            b.MarkLabel(top);
            b.MarkHiddenSequencePoint(source);
            b.Emit(IlOp.Ldloc, total); b.Emit(IlOp.Ldloc, i); b.Emit(IlOp.Add); b.Emit(IlOp.Stloc, total);
            b.Emit(IlOp.Ldloc, i); b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Add); b.Emit(IlOp.Stloc, i);
            b.MarkLabel(check);
            b.MarkSequencePoint(source, 3, 8, 3, 25);
            b.Emit(IlOp.Ldloc, i); b.Emit(IlOp.Ldc_I4, 3); b.Branch(IlOp.Blt, top);

            b.OpenLocalScope();
            IlLocal j = b.DeclareLocal(I4, "J");
            b.MarkSequencePoint(source, 4, 8, 4, 40);
            b.Emit(IlOp.Ldloc, total); b.Emit(IlOp.Ldc_I4, 2); b.Emit(IlOp.Mul); b.Emit(IlOp.Stloc, j);
            b.Emit(IlOp.Ldloc, j); b.Emit(IlOp.Stloc, total);
            b.CloseLocalScope();
            b.CloseLocalScope();

            b.OpenLocalScope();   // names no local: not written
            b.MarkSequencePoint(copybook, 5, 8, 5, 12);
            b.Emit(IlOp.Nop);
            b.CloseLocalScope();

            b.OpenLocalScope();
            IlLocal k = b.DeclareLocal(I4, "K");
            b.MarkSequencePoint(source, 6, 8, 6, 30);
            b.Emit(IlOp.Ldloc, total); b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Add); b.Emit(IlOp.Stloc, k);
            b.Emit(IlOp.Ldloc, k); b.Emit(IlOp.Stloc, scratch); b.Emit(IlOp.Ldloc, scratch);
            b.Emit(IlOp.Ret);
            b.CloseLocalScope();
        });
        return m;
    }
}
