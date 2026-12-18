// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// A WRITER REFUSES WHAT IT CANNOT ENCODE (kb/Work PB6834; the <see cref="IIlWriter"/> contract: "a datum it cannot encode
/// is an IlModelException, never an omission"). One case per rule of <see cref="IlModuleValidator"/>, the one copy both
/// writers run first, each a module that breaks that rule and no other, run against BOTH writers so the two refuse alike
/// with the same message.
/// A body the builder would refuse (an over-long short branch, unsorted scopes, a hidden point the builder never makes)
/// is built with <see cref="IlBody"/>'s internal constructor: it stands for a seam defect that got past the builder, the
/// case the writer's own check exists for.
/// </summary>
public sealed class CilWriterRefusalTests
{
    /// <summary>A case: the module, and the fragment the refusal's message must contain (it names the datum refused, so a
    /// case cannot pass on an incidental defect the validator happens to meet first).</summary>
    public sealed record Refusal(string Name, string Expect, Func<IlModule> Build)
    {
        public override string ToString() => Name;
    }

    private static IlType I4 => IlFixtures.I4;
    private static IlType Void => IlFixtures.Void;
    private static IlType Str => IlFixtures.Str;

    /// <summary>A library with one static class <c>Fixtures.Refused</c>, which <paramref name="define"/> fills.</summary>
    private static Func<IlModule> Module(Action<IlModule, IlFixtures.Bcl, IlTypeDef> define, IlModuleKind kind = IlModuleKind.Library) => () =>
    {
        IlModule m = IlFixtures.NewModule("Refused", kind);
        var bcl = new IlFixtures.Bcl(m);
        IlTypeDef t = m.DefineType("Fixtures", "Refused", TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed, bcl.Object);
        define(m, bcl, t);
        return m;
    };

    /// <summary>A method <c>Run() : int32</c> whose body is <paramref name="emit"/>'s.</summary>
    private static Func<IlModule> Body(Action<IlBodyBuilder> emit) =>
        Module((_, _, t) => IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], emit));

    /// <summary>A method <c>Run() : int32</c> whose finished body is built raw, past the builder's checks.</summary>
    private static Func<IlModule> Raw(Func<IlModule, IlFixtures.Bcl, IlBody> body) =>
        Module((m, bcl, t) => t.DefineMethod("Run", MethodAttributes.Public | MethodAttributes.Static, IlFixtures.Static(I4), []).Body = body(m, bcl));

    /// <summary>A finished body with its offsets computed from the instructions' forms (ECMA-335 III.1.2: opcode, then
    /// operand) and nothing else checked.</summary>
    internal static IlBody RawBody(IlInstruction[] code, int maxStack = 8, IlLocal[]? locals = null, IlExceptionRegion[]? regions = null,
        IlSequencePoint[]? points = null, IlLocalScope[]? scopes = null, int[]? offsets = null)
    {
        if (offsets is null)
        {
            offsets = new int[code.Length + 1];
            for (int i = 0; i < code.Length; i++)
                offsets[i + 1] = offsets[i] + IlOpInfo.OpcodeSize(code[i].Op)
                    + IlOpInfo.OperandSize(code[i].Op, code[i].Reference is ImmutableArray<int> targets ? targets.Length : 0);
        }
        return new IlBody([.. code], [.. offsets], maxStack, [.. locals ?? []], [.. regions ?? []], [.. points ?? []], [.. scopes ?? []]);
    }

    private static IlInstruction I(IlOp op, long value = 0, object? reference = null) => new(op, value, reference);
    private static readonly IlInstruction Ret = new(IlOp.Ret, 0, null);
    private static readonly IlInstruction Zero = new(IlOp.Ldc_I4_0, 0, null);

    private static IlAttribute Attribute(IlModule m, IlFixtures.Bcl bcl, ImmutableArray<IlType> parameters, params IlAttributeValue[] values) =>
        new(m.MethodRef(bcl.Type("System", "ObsoleteAttribute"), ".ctor", new IlMethodSignature(true, Void, parameters)), [.. values], []);

    private static Func<IlModule> OnAssembly(Func<IlModule, IlFixtures.Bcl, IlAttribute> attribute) =>
        Module((m, bcl, t) =>
        {
            IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); });
            m.AddAssemblyAttribute(attribute(m, bcl));
        });

    private static IlAttributePrimitive Text(string? s) => new(IlPrimitive.String, s);

    public static IEnumerable<Refusal> Cases =>
    [
        // ---- generic parameters and generic methods (kb/Work PB6834 type-design review, items 1 and 2) ----
        new("a generic parameter in a defined field", "nothing binds there", Module((_, _, t) =>
            t.DefineField("F", FieldAttributes.Public | FieldAttributes.Static, IlGenericParameterType.OfType(0)))),
        new("a generic parameter in a defined method's signature", "nothing binds there", Module((_, _, t) =>
            IlFixtures.Method(t, "Run", IlFixtures.Static(I4, IlGenericParameterType.OfMethod(0)), ["x"], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); }))),
        new("a generic parameter in a local", "nothing binds there", Raw((_, _) =>
            RawBody([Zero, Ret], locals: [new IlLocal(0, IlGenericParameterType.OfType(0), false, null)]))),
        new("a type parameter of a reference whose parent is no instance", "nothing binds there", Module((m, bcl, t) =>
        {
            IlMethodRef open = m.MethodRef(bcl.Type("System", "Console"), "WriteLine", IlFixtures.Static(Void, IlGenericParameterType.OfType(0)));
            IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldnull); b.Emit(IlOp.Call, open); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); });
        })),
        new("a type parameter beyond its parent instance's arity", "is beyond the 1 bound there", Module((m, bcl, t) =>
        {
            IlGenericInstanceType list = m.Generic(bcl.Type("System.Collections.Generic", "List`1"), I4);
            IlMethodRef add = m.MethodRef(list, "Add", new IlMethodSignature(true, Void, [IlGenericParameterType.OfType(1)]));
            IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldnull); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Call, add); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); });
        })),
        new("a method parameter beyond the method's arity", "is beyond the 1 bound there", Module((m, bcl, t) =>
        {
            IlMethodRef empty = m.MethodRef(bcl.Type("System", "Array"), "Empty", new IlMethodSignature(false, m.ArrayOf(IlGenericParameterType.OfMethod(1)), [], 1));
            IlMethodInstance call = m.MethodInstance(empty, I4);
            IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Call, call); b.Emit(IlOp.Pop); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); });
        })),
        new("a call of a generic method with no type arguments", "without its type arguments", Module((m, bcl, t) =>
        {
            IlMethodRef empty = m.MethodRef(bcl.Type("System", "Array"), "Empty", new IlMethodSignature(false, m.ArrayOf(IlGenericParameterType.OfMethod(0)), [], 1));
            IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Call, empty); b.Emit(IlOp.Pop); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); });
        })),
        new("an instance of a method that is not generic", "is not a generic method", Module((m, bcl, t) =>
            m.MethodInstance(m.MethodRef(bcl.Type("System", "Console"), "Beep", IlFixtures.Static(Void)), I4))),
        new("an instance with too many type arguments", "takes 1 type arguments", Module((m, bcl, t) =>
            m.MethodInstance(m.MethodRef(bcl.Type("System", "Array"), "Empty", new IlMethodSignature(false, m.ArrayOf(IlGenericParameterType.OfMethod(0)), [], 1)), I4, I4))),

        // ---- base types and value-ness (item 3) ----
        new("a class with no base type", "only an interface has none", Module((m, _, t) =>
            m.DefineType("Fixtures", "Baseless", TypeAttributes.Public | TypeAttributes.Class, null))),
        new("an interface with a base type", "an interface has none", Module((m, bcl, t) =>
            m.DefineType("Fixtures", "IBased", TypeAttributes.Public | TypeAttributes.Interface | TypeAttributes.Abstract, bcl.Object))),
        new("a value type whose System.ValueType is not the core library's", "not the core library's own", Module((m, bcl, t) =>
        {
            IlAssemblyRef other = bcl.Ref("System.Collections");
            m.DefineType("Fixtures", "Fake", TypeAttributes.Public | TypeAttributes.Sealed, m.TypeRef(other, "System", "ValueType", false), isValueType: true);
        })),

        // ---- built-in types (item 5) ----
        new("a built-in type spelled as a TypeRef into the core library", "spells a built-in type as a TypeRef", Module((m, bcl, t) =>
            t.DefineField("F", FieldAttributes.Public | FieldAttributes.Static, bcl.Type("System", "Int32", isValueType: true)))),

        // ---- the module ----
        new("a console application with no entry point", "has no entry point", Module((_, _, t) => IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); }), IlModuleKind.ConsoleApplication)),
        new("a library with an entry point", "has an entry point", Module((m, _, t) => m.EntryPoint = IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); }))),
        new("a body on a method whose flags state none", "its flags state it has none", Module((_, _, t) =>
        {
            IlMethodDef m = t.DefineMethod("Run", MethodAttributes.Public | MethodAttributes.Static | MethodAttributes.PinvokeImpl, IlFixtures.Static(I4), []);
            m.Body = RawBody([Zero, Ret]);
        })),
        new("no body on a method whose flags state an IL body", "its flags state an IL body", Module((_, _, t) => t.DefineMethod("Run", MethodAttributes.Public | MethodAttributes.Static, IlFixtures.Static(I4), []))),

        // ---- properties (ECMA-335 II.22.34) ----
        new("two properties of one name in a type", "defines the property P twice", Module((_, _, t) =>
        {
            IlMethodDef getter = IlFixtures.Method(t, "get_P", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); });
            t.DefineProperty("P", getter);
            t.DefineProperty("P", getter);
        })),
        new("a property whose getter takes parameters", "takes parameters", Module((_, _, t) =>
            t.DefineProperty("P", IlFixtures.Method(t, "get_P", IlFixtures.Static(I4, I4), ["x"], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); })))),
        new("a property whose getter is another type's", "is not a method of", Module((m, bcl, t) =>
        {
            IlTypeDef other = m.DefineType("Fixtures", "Other", TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed, bcl.Object);
            t.DefineProperty("P", IlFixtures.Method(other, "get_P", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); }));
        })),

        // ---- row planning (SrmRowPlan) ----
        new("a generic method definition", "is a generic method definition", Module((_, _, t) =>
        {
            var signature = new IlMethodSignature(false, Void, [], 1);
            t.DefineMethod("Generic", MethodAttributes.Public | MethodAttributes.Static, signature, []).Body = RawBody([Ret]);
        })),
        new("a type of another module", "is not a type of this module", Module((m, _, t) =>
        {
            IlTypeDef foreign = IlFixtures.NewModule("Other").DefineType("N", "Foreign", TypeAttributes.Public, null);
            t.DefineField("F", FieldAttributes.Public | FieldAttributes.Static, foreign);
        })),
        new("a method of another module", "is not a method of this module", Raw((m, bcl) =>
        {
            IlModule other = IlFixtures.NewModule("Other");
            IlMethodDef foreign = other.DefineType("N", "Foreign", TypeAttributes.Public, null)
                .DefineMethod("F", MethodAttributes.Public | MethodAttributes.Static, IlFixtures.Static(I4), []);
            return RawBody([I(IlOp.Call, 0, foreign), Ret]);
        })),
        new("a field of another module", "is not a field of this module", Raw((m, bcl) =>
        {
            IlFieldDef foreign = IlFixtures.NewModule("Other").DefineType("N", "Foreign", TypeAttributes.Public, null)
                .DefineField("F", FieldAttributes.Public | FieldAttributes.Static, I4);
            return RawBody([I(IlOp.Ldsfld, 0, foreign), Ret]);
        })),

        // ---- references and signatures (SrmReferences) ----
        new("a managed pointer named as a token", "is named as a token", Body(b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Box, IlFixtures.NewModule("X").ByRef(I4)); b.Emit(IlOp.Pop); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); })),
        new("a modified type named as a token", "is named as a token", Module((m, bcl, t) => IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b =>
        {
            b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Box, m.Modified(I4, bcl.Type("System.Runtime.CompilerServices", "IsConst"), false)); b.Emit(IlOp.Pop);
            b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret);
        }))),
        new("a type reference into an assembly of another module", "names the assembly Elsewhere, which is not a reference of this module", Module((m, bcl, t) =>
        {
            IlModule other = IlFixtures.NewModule("Other");
            IlTypeRef foreign = other.TypeRef(other.AssemblyRef("Elsewhere", new Version(1, 0, 0, 0), []), "N", "T", false);
            t.DefineField("F", FieldAttributes.Public | FieldAttributes.Static, foreign);
        })),
        new("a core library that is not a reference of this module", "the core library System.Runtime is not a reference of this module", Module((m, bcl, t) =>
        {
            IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Box, I4); b.Emit(IlOp.Unbox_Any, I4); b.Emit(IlOp.Ret); });
            m.CoreLibrary = IlFixtures.NewModule("Other").AssemblyRef("System.Runtime", m.CoreLibrary!.Version, m.CoreLibrary.PublicKeyToken);
        })),
        new("a generic method instance as an override's declaration", "which a MethodImpl cannot name", Module((m, bcl, t) =>
        {
            IlMethodRef empty = m.MethodRef(bcl.Type("System", "Array"), "Empty", new IlMethodSignature(false, m.ArrayOf(IlGenericParameterType.OfMethod(0)), [], 1));
            IlMethodDef body = IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); });
            t.AddOverride(body, m.MethodInstance(empty, I4));
        })),
        new("a method signature with a default parameter list", "default parameter list", Raw((m, bcl) =>
            RawBody([I(IlOp.Call, 0, m.MethodRef(bcl.Type("System", "Math"), "Sign", new IlMethodSignature(false, I4, default))), Ret]))),
        new("a local listed at another slot", "is listed as local 1", Raw((m, bcl) => RawBody([Zero, Ret], locals: [new IlLocal(1, I4, false, null)]))),
        new("a managed pointer inside an array in a signature", "stands inside a type", Module((m, _, t) =>
            t.DefineField("F", FieldAttributes.Public | FieldAttributes.Static, m.ArrayOf(m.ByRef(I4))))),
        new("void as a parameter type", "only a return type may be void", Module((m, _, t) =>
            t.DefineMethod("Run", MethodAttributes.Public | MethodAttributes.Static, IlFixtures.Static(I4, Void), ["v"]).Body = RawBody([Zero, Ret]))),
        new("a built-in type token with no core library", "states no core library", Module((m, _, t) =>
        {
            IlFixtures.Method(t, "Run", IlFixtures.Static(I4), [], b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Box, I4); b.Emit(IlOp.Unbox_Any, I4); b.Emit(IlOp.Ret); });
            m.CoreLibrary = null;
        })),

        // ---- bodies (SrmBodyEncoder) ----
        new("offsets that are not the instructions' sizes", "and its form takes", Raw((_, _) => RawBody([Zero, Ret], offsets: [0, 2, 3]))),
        new("a catch clause with no catch type", "catch clause with no catch type", Raw((_, _) => RawBody(
            [I(IlOp.Leave_S, 3), I(IlOp.Pop), I(IlOp.Leave_S, 3), Zero, Ret],
            regions: [new IlExceptionRegion(IlRegionKind.Catch, 0, 1, 1, 3, -1, null)]))),
        new("a macro form whose implied value is not its operand", "which its form does not state", Raw((_, _) => RawBody([I(IlOp.Ldc_I4_2, 5), Ret]))),
        new("ldstr naming no string", "names no string", Raw((_, _) => RawBody([I(IlOp.Ldstr), I(IlOp.Pop), Zero, Ret]))),
        new("a call naming something that is not a method", "names no method", Raw((_, _) => RawBody([I(IlOp.Call, 0, "not a method"), Ret]))),
        new("a short branch over more than 127 bytes", "is a short branch over", Raw((_, _) =>
            RawBody([I(IlOp.Br_S, 129), .. Enumerable.Repeat(I(IlOp.Nop), 128), Zero, Ret]))),
        new("a branch to an instruction past the body", "branches to instruction 7", Raw((_, _) => RawBody([I(IlOp.Br_S, 7), Zero, Ret]))),
        new("a short-form operand too large for its byte", "cannot hold the operand 300", Raw((_, _) =>
            RawBody([I(IlOp.Ldloc_S, 300), Ret], locals: [.. Enumerable.Range(0, 301).Select(i => new IlLocal(i, I4, false, null))]))),

        // ---- the PDB (SrmPdbEncoder) ----
        new("a sequence point past the last instruction", "a sequence point at instruction 2", Raw((m, _) =>
            RawBody([Zero, Ret], points: [new IlSequencePoint(2, m.Document("a.cob"), 1, 1, 1, 2)]))),
        new("sequence points not ascending", "are not ascending", Raw((m, _) =>
            RawBody([Zero, Ret], points: [new IlSequencePoint(1, m.Document("a.cob"), 2, 1, 2, 2), new IlSequencePoint(0, m.Document("a.cob"), 1, 1, 1, 2)]))),
        new("a sequence point the portable PDB cannot hold", "is not one a portable PDB can hold", Raw((m, _) =>
            RawBody([Zero, Ret], points: [new IlSequencePoint(0, m.Document("a.cob"), 0, 1, 0, 2)]))),
        new("a sequence point in a document of another module", "which is not a document of this module", Body(b =>
        {
            b.MarkSequencePoint(new IlDocument("elsewhere.cob"), 1, 1, 1, 2);
            b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret);
        })),
        new("a local scope past the body", "is not a range of its", Raw((_, _) =>
        {
            var local = new IlLocal(0, I4, false, "X");
            return RawBody([Zero, Ret], locals: [local], scopes: [new IlLocalScope(0, 3, -1, [local])]);
        })),
        new("local scopes out of order", "start ascending, then length descending", Raw((_, _) =>
        {
            IlLocal x = new(0, I4, false, "X"), y = new(1, I4, false, "Y");
            return RawBody([I(IlOp.Nop), Zero, Ret], locals: [x, y],
                scopes: [new IlLocalScope(1, 3, -1, [y]), new IlLocalScope(0, 3, -1, [x])]);
        })),
        new("a scope naming a local the body lacks", "which is not a local of the body", Raw((_, _) =>
            RawBody([Zero, Ret], scopes: [new IlLocalScope(0, 2, -1, [new IlLocal(0, I4, false, "X")])]))),
        new("a scope listing an unnamed local", "lists the unnamed local", Raw((_, _) =>
        {
            var local = new IlLocal(0, I4, false, null);
            return RawBody([Zero, Ret], locals: [local], scopes: [new IlLocalScope(0, 2, -1, [local])]);
        })),

        // ---- custom attributes (SrmAttributeEncoder) ----
        new("an attribute given fewer arguments than its constructor takes", "takes 2 arguments and is given 1", OnAssembly((m, bcl) => Attribute(m, bcl, [Str, IlFixtures.Bool], Text("x")))),
        new("an attribute whose constructor takes an object", "is an object parameter", OnAssembly((m, bcl) => Attribute(m, bcl, [IlPrimitiveType.Of(IlPrimitive.Object)], Text("x")))),
        new("an attribute whose constructor takes an object array", "is an object parameter", OnAssembly((m, bcl) =>
            Attribute(m, bcl, [m.ArrayOf(IlPrimitiveType.Of(IlPrimitive.Object))], new IlAttributeArray(Text(null), [Text("x")])))),
        new("an attribute argument of another type than its parameter", "for a parameter of type", OnAssembly((m, bcl) => Attribute(m, bcl, [Str], new IlAttributePrimitive(IlPrimitive.Int32, 5)))),
        new("an attribute array of arrays", "an array of arrays", OnAssembly((m, bcl) =>
            Attribute(m, bcl, [m.ArrayOf(Str)], new IlAttributeArray(new IlAttributeArray(Text(null), []), [new IlAttributeArray(Text(null), [Text("x")])])))),
        new("an attribute array holding another element type", "holding the element", OnAssembly((m, bcl) =>
            Attribute(m, bcl, [m.ArrayOf(Str)], new IlAttributeArray(Text(null), [new IlAttributePrimitive(IlPrimitive.Int32, 5)])))),
        new("an attribute value of a type no blob states", "a type no attribute blob states", OnAssembly((m, bcl) =>
            Attribute(m, bcl, [IlPrimitiveType.Of(IlPrimitive.IntPtr)], new IlAttributePrimitive(IlPrimitive.IntPtr, (nint)1)))),
        new("an attribute value boxed as another type", "value boxed as String", OnAssembly((m, bcl) => Attribute(m, bcl, [I4], new IlAttributePrimitive(IlPrimitive.Int32, "five")))),
        new("an attribute enumeration over a non-integer type", "which is not an integer type", OnAssembly((m, bcl) =>
        {
            IlTypeRef days = bcl.Type("System", "DayOfWeek", isValueType: true);
            return Attribute(m, bcl, [days], new IlAttributeEnum(days, IlPrimitive.String, 1));
        })),
        new("an attribute enumeration value its underlying type cannot hold", "cannot hold", OnAssembly((m, bcl) =>
        {
            IlTypeRef rules = bcl.Type("System.Security", "SecurityRuleSet", isValueType: true);
            return Attribute(m, bcl, [rules], new IlAttributeEnum(rules, IlPrimitive.Byte, 300));
        })),
    ];

    public static TheoryData<string> CaseNames => [.. Cases.Select(static c => c.Name)];

    /// <summary>Building or finishing the case's module throws <see cref="IlModelException"/> naming its datum: never
    /// another exception, and never an <see cref="IlFinishedModule"/>, so no writer (each accepts only a finished module)
    /// can be handed it. The refusal is the module's, so it is one for both writers by construction.</summary>
    [Theory]
    [MemberData(nameof(CaseNames))]
    public void TheModule_IsRefused(string refusal)
    {
        Refusal r = Cases.Single(c => c.Name == refusal);
        Exception? thrown = Record.Exception(() => r.Build().Finish());
        Assert.True(thrown is IlModelException, $"'{refusal}': {(thrown is null ? "finished" : thrown.GetType().Name + ": " + thrown.Message)}");
        Assert.Contains(r.Expect, thrown!.Message, StringComparison.Ordinal);
    }

    /// <summary>A finished module and what it defines refuse every change (kb/Work PB6834 item 7): what a writer reads is
    /// what <see cref="IlModule.Finish"/> checked.</summary>
    [Fact]
    public void AFinishedModule_RefusesEveryChange()
    {
        IlModule m = Body(b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); })();
        IlTypeDef t = m.Types[0];
        IlMethodDef run = t.Methods[0];
        IlFieldDef f = t.DefineField("F", FieldAttributes.Public | FieldAttributes.Static, I4);
        IlTypeRef list = m.TypeRef(m.CoreLibrary!, "System.Collections.Generic", "List`1", false);
        IlFinishedModule finished = m.Finish();
        Assert.Same(finished, m.Finish());
        IlAttribute attribute = new(run, [], []);
        Action[] changes =
        [
            () => m.CoreLibrary = null,
            () => m.EntryPoint = run,
            () => m.DefineType("N", "Late", TypeAttributes.Public, IlPrimitiveType.Of(IlPrimitive.Object)),
            () => m.AddAssemblyAttribute(attribute),
            () => m.Document("late.cbl"),
            () => m.AssemblyRef("Late", new Version(1, 0), []),
            () => m.ArrayOf(I4),
            () => m.ByRef(I4),
            () => m.Generic(list, I4),
            () => m.TypeRef(m.CoreLibrary!, "System", "Late", false),
            () => m.Modified(I4, list, required: true),
            () => m.MethodInstance(run, I4),
            () => m.MethodRef(IlPrimitiveType.Of(IlPrimitive.Object), "M", IlFixtures.Static(Void)),
            () => m.FieldRef(IlPrimitiveType.Of(IlPrimitive.Object), "F", I4),
            () => t.AddInterface(I4),
            () => t.AddAttribute(attribute),
            () => t.DefineField("G", FieldAttributes.Public | FieldAttributes.Static, I4),
            () => t.DefineMethod("M", MethodAttributes.Public | MethodAttributes.Static, IlFixtures.Static(Void), []),
            () => t.DefineNestedType("Inner", TypeAttributes.NestedPublic, IlPrimitiveType.Of(IlPrimitive.Object)),
            () => t.AddOverride(run, run),
            () => f.AddAttribute(attribute),
            () => run.AddAttribute(attribute),
            () => run.Body = RawBody([Zero, Ret]),
        ];
        for (int i = 0; i < changes.Length; i++)
        {
            Exception? thrown = Record.Exception(changes[i]);
            Assert.True(thrown is IlModelException { Message: var message } && message.Contains("is finished", StringComparison.Ordinal),
                $"change {i}: {(thrown is null ? "accepted" : thrown.GetType().Name + ": " + thrown.Message)}");
        }
    }

    /// <summary>The body header form is the model's (kb/Work PB6834 item 4; ECMA-335 II.25.4.2): tiny exactly when the code
    /// is under 64 bytes, the max stack at most 8, and there is no local and no clause.</summary>
    [Fact]
    public void TheHeaderForm_IsTheModels()
    {
        Assert.True(RawBody([Zero, Ret], maxStack: 8).TinyHeader);
        Assert.False(RawBody([Zero, Ret], maxStack: 9).TinyHeader);
        Assert.False(RawBody([Zero, Ret], locals: [new IlLocal(0, I4, false, null)]).TinyHeader);
        Assert.False(RawBody([Zero, Ret], regions: [new IlExceptionRegion(IlRegionKind.Finally, 0, 1, 1, 2, 0, null)]).TinyHeader);
        IlInstruction nop = new(IlOp.Nop, 0, null);
        Assert.True(RawBody([.. Enumerable.Repeat(nop, 61), Zero, Ret]).TinyHeader);    // 63 bytes of code
        Assert.False(RawBody([.. Enumerable.Repeat(nop, 62), Zero, Ret]).TinyHeader);   // 64 bytes of code
    }

    /// <summary>Every case's name is unique (the theory finds a case by it).</summary>
    [Fact]
    public void TheCases_HaveUniqueNames() => Assert.Equal(Cases.Count(), Cases.Select(c => c.Name).Distinct().Count());
}
