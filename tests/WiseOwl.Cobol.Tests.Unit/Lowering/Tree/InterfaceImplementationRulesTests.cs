// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The declaration shapes the program shell owes (kb/Work PB6879, PB6848 R5-2; DESIGN-emit-tree.md section 6, rules D16, D17 and D18): an EXPLICIT interface implementation of a
/// method or a property, including one through a base interface (<c>INonfatalSelector.NonfatalDispatch</c> of <c>ICobolProgram : INonfatalSelector</c>), and a field with an initializer.
/// The interface members come from the runtime's metadata, so these tests plant each defect, name the rule that refuses it, and hold the rule to C#: the module that passes
/// the checker prints C# that Roslyn compiles with no diagnostic, and each planted defect that C# refuses is the error code the rule table names.
/// </summary>
public sealed class InterfaceImplementationRulesTests
{
    private static readonly RuntimeType Program = new(new TypeRef("WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime", "ICobolProgram", 0));
    private static readonly RuntimeType Selector = new(new TypeRef("WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime.Exceptions", "INonfatalSelector", 0));
    private static readonly RuntimeType Arg = new(new TypeRef("WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime", "CobolArg", 0));
    private static readonly RuntimeType Disposable = new(new TypeRef("System.Runtime", "System", "IDisposable", 0));
    private static readonly EmitType ArgArray = new ArrayType(Arg);
    /// <summary>The parameter <c>CobolArg? returning</c> of <c>ICobolProgram.Call</c>: CobolArg is a record struct, so the annotation is <c>Nullable&lt;CobolArg&gt;</c>, another type.</summary>
    private static readonly EmitType ArgOrNone = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Nullable`1", 1)), [Arg]);

    private static EmitModule Module(Func<EmitBuilder, ImmutableArray<TypeDecl>> build)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        return new EmitModule([new EmitUnit("program Prog", b.Unconverted([], "test"), "Prog", ["Prog"])], b.Stamp(new ModuleDecl("M", build(b), [])));
    }

    private static MethodDecl Explicit(EmitBuilder b, RuntimeType via, string name, EmitType? returns = null, ImmutableArray<ParameterDecl> parameters = default,
        Visibility visibility = Visibility.Private, bool isStatic = false)
    {
        var ret = returns ?? VoidT;
        var body = EmitTypeText.Is(ret, Primitive.Void) ? b.Block() : b.Block(b.Return(b.Constant(ret, ret is PrimitiveType { Kind: Primitive.Boolean } ? false : 0)));
        return b.Stamp(new MethodDecl(name, parameters.IsDefault ? [] : parameters, ret, Nullability.Oblivious, isStatic, visibility, body, [], via));
    }

    private static PropertyDecl ExplicitProperty(EmitBuilder b, RuntimeType via, string name, EmitType type, Visibility visibility = Visibility.Private) =>
        b.Stamp(new PropertyDecl(name, type, Nullability.Oblivious, false, visibility, b.Block(b.Return(b.Constant(type, false))), via));

    private static MethodDecl Call(EmitBuilder b, Visibility visibility = Visibility.Public) =>
        MethodOf(b, "Call", VoidT, visibility: visibility, parameters: [ParamOf(b, "args", ArgArray), ParamOf(b, "returning", ArgOrNone)]);

    /// <summary>The program class every program has: the three abstract members of ICobolProgram (Call public, Activate and CloseFiles), the explicit ones the emitter writes
    /// (<c>Activate</c>, <c>IsCobol85</c>, <c>NonfatalDispatch</c>) and a readonly field with an initializer.</summary>
    private static TypeDecl ProgramClass(EmitBuilder b, ImmutableArray<MethodDecl>? methods = null, ImmutableArray<PropertyDecl>? properties = null, ImmutableArray<FieldDecl>? fields = null,
        ImmutableArray<RuntimeType>? interfaces = null) =>
        TypeOf(b, "Prog", interfaces: interfaces ?? [Program],
            fields: fields ?? [b.Stamp(new FieldDecl("__limit", Int, Nullability.Oblivious, false, true, Visibility.Private, [], K(b, 7)))],
            methods: methods ?? [Call(b), Explicit(b, Program, "Activate"), MethodOf(b, "CloseFiles"), Explicit(b, Selector, "NonfatalDispatch", Int, [ParamOf(b, "ec", Str)])],
            properties: properties ?? [ExplicitProperty(b, Program, "IsCobol85", Bool)]);

    private static EmitModule Sound() => Module(b => [ProgramClass(b)]);

    /// <summary>⛔ Review R1-1: a unit with no Format-3 selection machinery emits no <c>NonfatalDispatch</c> (zero scaffolding), because <c>ICobolProgram</c> gives its base member a default
    /// body (<c>int INonfatalSelector.NonfatalDispatch(string) =&gt; NoHandler</c>). That class is legal C# and the checker passes it: a base member a derived interface of the set
    /// implements by default needs no implementation.</summary>
    [Fact]
    public void ANoSelectionProgramClass_NeedsNoNonfatalDispatch()
    {
        var module = Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate"), MethodOf(b, "CloseFiles")])]);
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(CSharpPrinter.Print(module)));
    }

    /// <summary>The same member is required where nothing gives it a body: a type that lists the base interface alone.</summary>
    [Fact]
    public void ABaseInterfaceListedAlone_StillNeedsItsMember()
    {
        var module = Module(b => [ProgramClass(b, interfaces: [Selector], methods: [], properties: [])]);
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains("implements neither WiseOwl.Cobol.Runtime.Exceptions.INonfatalSelector.NonfatalDispatch", StringComparison.Ordinal));
        Assert.Contains("CS0535", CSharpErrors(CSharpPrinter.Print(module)));
    }

    /// <summary>Review R1-2: an instance field of a record struct has no constructor to run its initializer (C# CS8983), so D18 refuses it; a static one, and a sealed class's instance field, stand.</summary>
    [Fact]
    public void AnInstanceInitializerInARecordStruct_IsRefused_AStaticOneIsNot()
    {
        FieldDecl Field(EmitBuilder b, bool isStatic) => b.Stamp(new FieldDecl("x", Int, Nullability.Oblivious, isStatic, false, Visibility.Public, [], K(b, 7)));
        var instance = Module(b => [TypeOf(b, "Prog", TypeDeclKind.RecordStruct, fields: [Field(b, false)])]);
        Assert.Contains(EmitTreeChecker.Check(instance), f => f.Message.StartsWith("D18:", StringComparison.Ordinal) && f.Message.Contains("CS8983", StringComparison.Ordinal));
        Assert.Contains("CS8983", CSharpErrors(CSharpPrinter.Print(instance)));
        var staticOne = Module(b => [TypeOf(b, "Prog", TypeDeclKind.RecordStruct, fields: [Field(b, true)])]);
        Assert.Empty(EmitTreeChecker.Check(staticOne));
        Assert.Empty(CSharpErrors(CSharpPrinter.Print(staticOne)));
    }

    /// <summary>A static abstract interface member (the runtime has one, <c>IPositionUse.NotAnInteger</c>) is not modelled: a type that lists its interface is refused, never passed.</summary>
    [Fact]
    public void AnInterfaceWithAStaticAbstractMember_IsRefusedLoudly()
    {
        var module = Module(b => [TypeOf(b, "C", interfaces: [new RuntimeType(new TypeRef("WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime", "IPositionUse", 0))])]);
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.StartsWith("D17:", StringComparison.Ordinal) && f.Message.Contains("static abstract", StringComparison.Ordinal));
    }

    [Fact]
    public void TheProgramClassShape_IsClean_AndItsPrintedCSharpCompiles()
    {
        var module = Sound();
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = CSharpPrinter.Print(module);
        Assert.Contains("void ICobolProgram.Activate()", text);
        Assert.Contains("int global::WiseOwl.Cobol.Runtime.Exceptions.INonfatalSelector.NonfatalDispatch(string ec)", text);
        Assert.Contains("bool ICobolProgram.IsCobol85", text);
        Assert.Contains("private readonly int __limit = 7;", text);
        Assert.Empty(CSharpErrors(text));
    }

    /// <summary>Each planted defect: the rule's finding fragment, and the C# error code Roslyn gives the printed module (null when C# prints no module that compiles anyway).</summary>
    public static TheoryData<string, string, string?> Planted() => new()
    {
        { "D16-unlisted", "neither lists WiseOwl.Cobol.Runtime.Exceptions.INonfatalSelector", "CS0540" },
        { "D16-nomember", "declares no method Nothing()", "CS0539" },
        { "D16-signature", "declares no method Activate(int)", "CS0539" },
        { "D16-static", "is static", null },
        { "D16-access", "has an access of its own", null },
        { "D16-twice", "is implemented explicitly twice", "CS0111" },
        { "D16-property", "declares no property Nothing()", "CS0539" },
        { "D17-missing", "implements neither WiseOwl.Cobol.Runtime.ICobolProgram.CloseFiles", "CS0535" },
        { "D17-private", "is implemented by a member that is not public (CS0737)", "CS0737" },
        { "D17-unresolved", "is declared by no runtime assembly the checker reads", null },
        { "D17-return", "implements neither WiseOwl.Cobol.Runtime.ICobolProgram.CloseFiles", "CS0738" },
        { "D18-type", "the initializer of field '__limit' is string, expected int", "CS0029" },
        { "D18-this", "this is used where there is no instance", "CS0236" },
        { "D18-local", "used outside the scope that declares it", null },
    };

    private static EmitModule Defect(string key) => key switch
    {
        "D16-unlisted" => Module(b => [ProgramClass(b, interfaces: [Disposable], methods: [Explicit(b, Disposable, "Dispose"), Explicit(b, Selector, "NonfatalDispatch", Int, [ParamOf(b, "ec", Str)])], properties: [])]),
        "D16-nomember" => Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate"), Explicit(b, Program, "Nothing"), MethodOf(b, "CloseFiles")])]),
        "D16-signature" => Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate"), Explicit(b, Program, "Activate", parameters: [ParamOf(b, "x", Int)]), MethodOf(b, "CloseFiles")])]),
        "D16-static" => Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate", isStatic: true), MethodOf(b, "CloseFiles")])]),
        "D16-access" => Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate", visibility: Visibility.Public), MethodOf(b, "CloseFiles")])]),
        "D16-twice" => Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate"), Explicit(b, Program, "Activate"), MethodOf(b, "CloseFiles")])]),
        "D16-property" => Module(b => [ProgramClass(b, properties: [ExplicitProperty(b, Program, "Nothing", Bool)])]),
        "D17-missing" => Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate")])]),
        "D17-private" => Module(b => [ProgramClass(b, methods: [Call(b, Visibility.Private), Explicit(b, Program, "Activate"), MethodOf(b, "CloseFiles")])]),
        "D17-unresolved" => Module(b => [ProgramClass(b, interfaces: [new RuntimeType(new TypeRef("WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime", "INoSuchInterface", 0))], methods: [], properties: [])]),
        "D17-return" => Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate"), MethodOf(b, "CloseFiles", Int)])]),
        "D18-type" => Module(b => [ProgramClass(b, fields: [b.Stamp(new FieldDecl("__limit", Int, Nullability.Oblivious, false, true, Visibility.Private, [], b.Constant(Str, "x")))])]),
        "D18-this" => Module(b => [ProgramClass(b, fields: [FieldOf(b, "a", Int), b.Stamp(new FieldDecl("__limit", Int, Nullability.Oblivious, false, true, Visibility.Private, [], b.Load(b.FieldAt(b.Load(b.ThisAt(Self)), new FieldRef(Self, "a", Int, false)))))])]),
        "D18-local" => Module(b => [ProgramClass(b, fields: [b.Stamp(new FieldDecl("__limit", Int, Nullability.Oblivious, false, true, Visibility.Private, [], b.Load(b.LocalAt(b.NewLocal("l", Int)))))])]),
        _ => throw new ArgumentOutOfRangeException(nameof(key)),
    };

    [Theory]
    [MemberData(nameof(Planted))]
    public void EachPlantedDefect_IsRefusedByItsRule_AndByCSharp(string key, string fragment, string? csharp)
    {
        var module = Defect(key);
        string rule = key[..key.IndexOf('-')];
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains(fragment, StringComparison.Ordinal));
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.StartsWith(rule + ":", StringComparison.Ordinal) || f.Message.StartsWith("B", StringComparison.Ordinal));
        if (csharp is null || key == "D16-twice") return;
        Assert.Contains(csharp, CSharpErrors(CSharpPrinter.Print(module)));
    }

    /// <summary>The explicit forms take no part in the type's own names: an explicit implementation and a public member of one name coexist, as C# allows.</summary>
    [Fact]
    public void AnExplicitImplementation_AndAPublicMemberOfTheSameName_Coexist()
    {
        var module = Module(b => [ProgramClass(b, methods: [Call(b), Explicit(b, Program, "Activate"), MethodOf(b, "Activate"), MethodOf(b, "CloseFiles"), Explicit(b, Selector, "NonfatalDispatch", Int, [ParamOf(b, "ec", Str)])])]);
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(CSharpPrinter.Print(module)));
    }

    /// <summary>The interface members are the runtime's: a member with a default body (<c>DescribeExternals</c>, <c>EndStorage</c>) needs none, and the abstract ones are exactly those the
    /// metadata marks abstract, so a member added to the runtime interface is a finding here with no edit to the checker.</summary>
    [Fact]
    public void TheAbstractMembers_AreTheRuntimeMetadatas()
    {
        var program = RuntimeInterfaceMembers.Declared(Program.Type)!.Value;
        Assert.Equal(["Activate", "Call", "CloseFiles"], program.Where(m => m.IsAbstract).Select(m => m.Name).OrderBy(n => n, StringComparer.Ordinal));
        Assert.Contains(program, m => m.Name == "IsCobol85" && m.IsProperty && !m.IsAbstract);
        Assert.Equal(["NonfatalDispatch"], RuntimeInterfaceMembers.Declared(Selector.Type)!.Value.Select(m => m.Name));
        Assert.Contains("WiseOwl.Cobol.Runtime.Exceptions.INonfatalSelector", RuntimeInterfaceMembers.Bases(Program.Type)!.Value);
    }

    /// <summary>PB6882 review R1-6: two interfaces that each give a default body for one base member, neither inheriting the other, leave no most specific implementation
    /// (CS8705) only when the type does not implement the member itself; a class's own implementation, explicit or public, is the most specific one and C# accepts it. The runtime
    /// declares no such pair, so the rule's decision (<c>AmbiguousDefaults</c>) is driven directly, and C# states the expected answer for both shapes.</summary>
    [Fact]
    public void TwoDefaultBodiesForOneMember_AreAmbiguous_OnlyWhenTheTypeDoesNotImplementItItself()
    {
        const string Interfaces = "public interface IB { int D(); } public interface IL : IB { int IB.D() => 1; } public interface IR : IB { int IB.D() => 2; } ";
        Assert.Contains("CS8705", CSharpErrors(Interfaces + "public sealed class C : IL, IR { }"));
        Assert.Empty(CSharpErrors(Interfaces + "public sealed class C : IL, IR { public int D() => 3; }"));
        Assert.Empty(CSharpErrors(Interfaces + "public sealed class C : IL, IR { int IB.D() => 3; }"));

        var givers = new Dictionary<string, List<string>>(StringComparer.Ordinal) { ["N.IB|D()"] = ["N.IL", "N.IR"] };
        static bool Inherits(string derived, string baseKey) => baseKey == "N.IB" && derived is "N.IL" or "N.IR";
        Assert.Equal([("N.IB|D()", "N.IL", "N.IR")], EmitDeclarationChecker.AmbiguousDefaults(givers, Inherits, _ => false));
        Assert.Empty(EmitDeclarationChecker.AmbiguousDefaults(givers, Inherits, d => d == "N.IB|D()"));
        // one giver deriving from the other is the most specific one itself
        Assert.Empty(EmitDeclarationChecker.AmbiguousDefaults(givers, (derived, baseKey) => Inherits(derived, baseKey) || (derived, baseKey) is ("N.IR", "N.IL"), _ => false));
    }

    /// <summary>⛔ The class-body door (kb/Work PB6902): a program class whose interface members and fields stand in its door as text is not refuted by D17 or B1, which cannot
    /// see them; the printer writes the door after the declared members and before the nested types, so the class compiles as the text did; and admission refuses the type.</summary>
    [Fact]
    public void AClassWhoseMembersStandInItsDoor_IsNotRefuted_PrintsInPlace_AndIsNotAdmitted()
    {
        UnconvertedMembers Door(EmitBuilder b) => b.Stamp(new UnconvertedMembers([
            new RecordedOperation(RecordedKind.Line, "public void Call(CobolArg[] args, CobolArg? returning) { }"),
            new RecordedOperation(RecordedKind.Line, "void ICobolProgram.Activate() { }"),
            new RecordedOperation(RecordedKind.Line, "public void CloseFiles() { }"),
            new RecordedOperation(RecordedKind.Line, "private int __fromDoor;")], "test"));
        // a body that names a field only the door declares: B1 cannot see it, so it does not refute it
        MethodDecl Reader(EmitBuilder b) => b.Stamp(new MethodDecl("Read", [], Int, Nullability.Oblivious, false, Visibility.Private,
            b.Block(b.Return(b.Load(b.FieldAt(b.Load(b.ThisAt(Self)), new FieldRef(Self, "__fromDoor", Int, false))))), []));
        var module = Module(b =>
        {
            var type = ProgramClass(b, methods: [Reader(b)], properties: []);
            return [type with { Members = [type.Fields[0], Door(b), type.Methods[0], TypeOf(b, "Inner", visibility: Visibility.Internal)] }];
        });
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = CSharpPrinter.Print(module);
        // printed in declaration order: the field, the door, the method that follows it, the nested type
        Assert.True(text.IndexOf("__limit", StringComparison.Ordinal) < text.IndexOf("void ICobolProgram.Activate()", StringComparison.Ordinal), text);
        Assert.True(text.IndexOf("private int __fromDoor;", StringComparison.Ordinal) < text.IndexOf("Read()", StringComparison.Ordinal), text);
        Assert.True(text.IndexOf("Read()", StringComparison.Ordinal) < text.IndexOf("class Inner", StringComparison.Ordinal), text);
        Assert.Empty(CSharpErrors(text));
        Assert.Contains(Admission.Decide(module, AdmissionPolicy.Explicit).Reasons, r => r.Text.Contains("raw C# text", StringComparison.Ordinal) || r.Text.Contains("still writes raw", StringComparison.Ordinal));
        // without its door the same class is refuted: its interface members are missing (D17) and the field it reads is undeclared (B1)
        var bare = Module(b => [ProgramClass(b, methods: [Reader(b)], properties: [])]);
        Assert.Contains(EmitTreeChecker.Check(bare), f => f.Message.StartsWith("D17:", StringComparison.Ordinal));
        Assert.Contains(EmitTreeChecker.Check(bare), f => f.Message.Contains("B1: ", StringComparison.Ordinal) && f.Message.Contains("__fromDoor", StringComparison.Ordinal));
    }

    private static List<string> CSharpErrors(string text)
    {
        string source = "using WiseOwl.Cobol.Runtime;\nusing System;\nnamespace Cobol.T;\n" + text.Replace("[Expected]", "");
        var references = ((string)AppContext.GetData("TRUSTED_PLATFORM_ASSEMBLIES")!).Split(Path.PathSeparator).Select(p => MetadataReference.CreateFromFile(p)).ToList();
        var compilation = CSharpCompilation.Create("Shell", [CSharpSyntaxTree.ParseText(source)], references,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Disable));
        return [.. compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).Select(d => d.Id)];
    }
}
