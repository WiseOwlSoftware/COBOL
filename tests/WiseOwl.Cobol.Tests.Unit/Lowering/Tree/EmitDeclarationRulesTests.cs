// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The declaration rules D1-D20 of <c>EmitDeclarationChecker</c> (kb/Work PB6848 review round 4; DESIGN-emit-tree.md §6, the table): each rule is red on a module that
/// breaks exactly it, and the finding names the rule by its id; a module that keeps every rule (a class hierarchy with an abstract base, an override chain, an interface,
/// a static class, a struct and a delegate) is clean.
/// </summary>
public sealed class EmitDeclarationRulesTests
{
    /// <summary>A module of the types <paramref name="build"/> makes, every node under one family.</summary>
    private static EmitModule Module(Func<EmitBuilder, ImmutableArray<TypeDecl>> build)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        return new EmitModule([], b.Stamp(new ModuleDecl("M", build(b), [])));
    }

    private static TypeDecl Type(EmitBuilder b, string name, TypeDeclKind kind = TypeDeclKind.Class, TypeModifiers mods = TypeModifiers.None, EmitType? baseType = null,
        ImmutableArray<EmitType> interfaces = default, ImmutableArray<FieldDecl> fields = default, ImmutableArray<MethodDecl> methods = default,
        ImmutableArray<PropertyDecl> properties = default, ImmutableArray<EventDecl> events = default, ImmutableArray<TypeDecl> nested = default,
        Synthesis synthesis = Synthesis.None, ImmutableArray<GenericParameterDecl> generics = default) =>
        b.Stamp(new TypeDecl(name, kind, Visibility.Public, mods, baseType, interfaces.IsDefault ? [] : interfaces, generics.IsDefault ? [] : generics,
            fields.IsDefault ? [] : fields, methods.IsDefault ? [] : methods, properties.IsDefault ? [] : properties, events.IsDefault ? [] : events,
            nested.IsDefault ? [] : nested, [], synthesis));

    private static MethodDecl Method(EmitBuilder b, string name, MethodModifiers mods = MethodModifiers.None, EmitType? returns = null, bool body = true,
        ImmutableArray<ParameterDecl> parameters = default, MethodRef? implements = null, ImmutableArray<GenericParameterDecl> generics = default)
    {
        var ret = returns ?? VoidT;
        Block? block = body ? (EmitTypeText.Is(ret, Primitive.Void) ? b.Block() : b.Block(b.Return(b.Default(ret)))) : null;
        return b.Stamp(new MethodDecl(name, parameters.IsDefault ? [] : parameters, ret, Nullability.Oblivious, mods, Visibility.Public,
            generics.IsDefault ? [] : generics, implements, block, []));
    }

    private static FieldDecl Field(EmitBuilder b, string name, EmitType type, bool isStatic = false) =>
        b.Stamp(new FieldDecl(name, type, Nullability.Oblivious, isStatic, false, Visibility.Public, null, []));

    private static ModuleType M(string name) => new(name);

    /// <summary>Each rule's planted defect: the rule id, the module that breaks it, and a fragment of the finding.</summary>
    public static TheoryData<string, string> Rules() => new()
    {
        { "D1", "two types of the module have this name" },
        { "D2", "only a class has one" },
        { "D3", "is a struct, not a class" },
        { "D3b", "is no class" },
        { "D4", "is sealed" },
        { "D5", "the base chain returns to" },
        { "D6", "is in the interface list but is no interface" },
        { "D6b", "is listed twice" },
        { "D7", "only a class takes abstract, sealed or static" },
        { "D7b", "both abstract and sealed" },
        { "D8", "instance method 'Run' in a static class" },
        { "D9", "only a class or a struct is" },
        { "D10", "a delegate declares fields" },
        { "D11", "instance field 'x' in an interface" },
        { "D12", "a static method is also" },
        { "D12b", "a sealed method is no override" },
        { "D13", "an abstract method in a type that is neither an abstract class nor an interface" },
        { "D13b", "a new virtual or abstract method in a struct or a sealed or static class" },
        { "D14", "a method that is not abstract has no body" },
        { "D15", "overrides no virtual method of a base class" },
        { "D15b", "overrides a sealed method of" },
        { "D15c", "returning int" },
        { "D16", "two methods of the type have the signature" },
        { "D17", "shares its name with a field of the type" },
        { "D17b", "has its type's own name" },
        { "D18", "which is not in the type's interface list" },
        { "D19", "the struct contains itself" },
        { "D20", "generic parameter 'T' is declared twice" },
    };

    private static ImmutableArray<TypeDecl> Planted(string rule, EmitBuilder b) => rule switch
    {
        "D1" => [Type(b, "A"), Type(b, "A")],
        "D2" => [Type(b, "B"), Type(b, "S", TypeDeclKind.Struct, baseType: M("B"))],
        "D3" => [Type(b, "S", TypeDeclKind.Struct), Type(b, "C", baseType: M("S"))],
        "D3b" => [Type(b, "C", baseType: new ArrayType(Int))],
        "D4" => [Type(b, "B", mods: TypeModifiers.Sealed), Type(b, "C", baseType: M("B"))],
        "D5" => [Type(b, "A", baseType: M("B")), Type(b, "B", baseType: M("A"))],
        "D6" => [Type(b, "B"), Type(b, "C", interfaces: [M("B")])],
        "D6b" => [Type(b, "I", TypeDeclKind.Interface), Type(b, "C", interfaces: [M("I"), M("I")])],
        "D7" => [Type(b, "S", TypeDeclKind.Struct, mods: TypeModifiers.Abstract)],
        "D7b" => [Type(b, "C", mods: TypeModifiers.Abstract | TypeModifiers.Sealed)],
        "D8" => [Type(b, "C", mods: TypeModifiers.Static, methods: [Method(b, "Run")])],
        "D9" => [Type(b, "I", TypeDeclKind.Interface, synthesis: Synthesis.RecordMembers)],
        "D10" => [Type(b, "D", TypeDeclKind.Delegate, fields: [Field(b, "x", Int)])],
        "D11" => [Type(b, "I", TypeDeclKind.Interface, fields: [Field(b, "x", Int)])],
        "D12" => [Type(b, "C", methods: [Method(b, "Run", MethodModifiers.Static | MethodModifiers.Virtual)])],
        "D12b" => [Type(b, "C", methods: [Method(b, "Run", MethodModifiers.Sealed)])],
        "D13" => [Type(b, "C", methods: [Method(b, "Run", MethodModifiers.Abstract, body: false)])],
        "D13b" => [Type(b, "C", mods: TypeModifiers.Sealed, methods: [Method(b, "Run", MethodModifiers.Virtual)])],
        "D14" => [Type(b, "C", methods: [Method(b, "Run", body: false)])],
        "D15" => [Type(b, "B"), Type(b, "C", baseType: M("B"), methods: [Method(b, "Run", MethodModifiers.Override)])],
        "D15b" => [Type(b, "A", methods: [Method(b, "Run", MethodModifiers.Virtual)]),
            Type(b, "B", baseType: M("A"), methods: [Method(b, "Run", MethodModifiers.Override | MethodModifiers.Sealed)]),
            Type(b, "C", baseType: M("B"), methods: [Method(b, "Run", MethodModifiers.Override)])],
        "D15c" => [Type(b, "B", methods: [Method(b, "Run", MethodModifiers.Virtual, Int)]), Type(b, "C", baseType: M("B"), methods: [Method(b, "Run", MethodModifiers.Override)])],
        "D16" => [Type(b, "C", methods: [Method(b, "Run"), Method(b, "Run")])],
        "D17" => [Type(b, "C", fields: [Field(b, "Run", Int)], methods: [Method(b, "Run")])],
        "D17b" => [Type(b, "C", fields: [Field(b, "C", Int)])],
        "D18" => [Type(b, "I", TypeDeclKind.Interface, methods: [Method(b, "Go", MethodModifiers.Abstract, body: false)]),
            Type(b, "C", methods: [Method(b, "Go", implements: new MethodRef(M("I"), "Go", [], VoidT, false, 0))])],
        "D19" => [Type(b, "S", TypeDeclKind.Struct, fields: [Field(b, "t", M("T"))]), Type(b, "T", TypeDeclKind.Struct, fields: [Field(b, "s", M("S"))])],
        "D20" => [Type(b, "C", generics: [b.Stamp(new GenericParameterDecl("T")), b.Stamp(new GenericParameterDecl("T"))])],
        _ => throw new ArgumentOutOfRangeException(nameof(rule), rule, "no planted defect"),
    };

    [Theory]
    [MemberData(nameof(Rules))]
    public void EveryDeclarationRule_IsRedOnItsPlantedDefect(string rule, string fragment)
    {
        var findings = EmitTreeChecker.Check(Module(b => Planted(rule, b)));
        string id = rule.TrimEnd('b', 'c') + ":";
        Assert.True(findings.Any(f => f.Message.StartsWith(id, StringComparison.Ordinal) && f.Message.Contains(fragment, StringComparison.Ordinal)),
            $"{rule}: expected a finding '{id} …{fragment}…', got: {string.Join(" | ", findings)}");
    }

    /// <summary>Every rule of the table has its planted defect here, and every id the checker can report is in the table.</summary>
    [Fact]
    public void TheTable_CoversEveryRule()
    {
        var ids = Rules().Select(r => ((string)r[0]).TrimEnd('b', 'c')).ToHashSet(StringComparer.Ordinal);
        Assert.Equal(Enumerable.Range(1, 20).Select(i => $"D{i}"), ids.OrderBy(i => int.Parse(i[1..], System.Globalization.CultureInfo.InvariantCulture)));
    }

    /// <summary>A module that keeps every rule is clean: an abstract base with an abstract and a virtual method, a derived class that overrides both (one sealed) and
    /// implements an interface explicitly, a class overriding object's ToString, a static class, a struct holding another struct, a record and a delegate.</summary>
    [Fact]
    public void AModuleThatKeepsEveryRule_IsClean()
    {
        var module = Module(b =>
        [
            Type(b, "I", TypeDeclKind.Interface, methods: [Method(b, "Go", MethodModifiers.Abstract, body: false)]),
            Type(b, "A", mods: TypeModifiers.Abstract, methods: [Method(b, "Run", MethodModifiers.Abstract, body: false), Method(b, "Size", MethodModifiers.Virtual, Int)]),
            Type(b, "C", mods: TypeModifiers.Sealed, baseType: M("A"), interfaces: [M("I")],
                fields: [Field(b, "count", Int)],
                methods: [Method(b, "Run", MethodModifiers.Override), Method(b, "Size", MethodModifiers.Override | MethodModifiers.Sealed, Int),
                    Method(b, "Go", implements: new MethodRef(M("I"), "Go", [], VoidT, false, 0)), Method(b, "ToString", MethodModifiers.Override, Str),
                    Method(b, "Run2", generics: [b.Stamp(new GenericParameterDecl("T")), b.Stamp(new GenericParameterDecl("U"))])]),
            Type(b, "U", mods: TypeModifiers.Static, fields: [Field(b, "total", Int, isStatic: true)], methods: [Method(b, "Help", MethodModifiers.Static)]),
            Type(b, "P", TypeDeclKind.Struct, fields: [Field(b, "q", M("Q"))]),
            Type(b, "Q", TypeDeclKind.Struct, fields: [Field(b, "n", Int)]),
            Type(b, "R", synthesis: Synthesis.RecordMembers, baseType: Obj),
            Type(b, "F", TypeDeclKind.Delegate, methods: [Method(b, "Invoke", MethodModifiers.Virtual, Int, body: false)]),
        ]);
        Assert.Empty(EmitTreeChecker.Check(module));
    }
}
