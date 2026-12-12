// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>The trees the emit-tree tests build (kb/Work PB6848): one sound module that uses every statement and expression kind of the pilot set, and a wrapper that puts one
/// body into a module, so each defect test states only the defect.</summary>
internal static class EmitTreeSamples
{
    /// <summary>A value the tree evaluates for the check's sake: C# admits no value as a statement (B11), so a test that needs one to stand in a body declares a local of it.</summary>
    public static LocalDecl Use(EmitBuilder b, EmitExpr value)
    {
        EmitType type;
        try { type = value.Type; }
        catch (InvalidOperationException) { type = Obj; }       // a tree whose types cannot be computed: the checker's findings are what the test reads
        return b.LocalDecl(b.NewLocal("__use", type), value);
    }

    public static readonly EmitType Int = new PrimitiveType(Primitive.Int32);
    public static readonly EmitType Long = new PrimitiveType(Primitive.Int64);
    public static readonly EmitType Str = new PrimitiveType(Primitive.String);
    public static readonly EmitType Bool = new PrimitiveType(Primitive.Boolean);
    public static readonly EmitType VoidT = new PrimitiveType(Primitive.Void);
    public static readonly EmitType Obj = new PrimitiveType(Primitive.Object);
    public static readonly EmitType ConsoleT = new RuntimeType(new TypeRef("System.Console", "System", "Console", 0));
    public static readonly EmitType ExceptionT = new RuntimeType(new TypeRef("System.Runtime", "System", "Exception", 0));
    public static readonly EmitType FuncOfInt = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`1", 1)), [Int]);
    public static readonly EmitType Self = new ModuleType("Prog");
    public static readonly MethodRef WriteLine = new(ConsoleT, "WriteLine", [Str], VoidT, true, 0);
    public static readonly MethodRef Parse = new(new PrimitiveType(Primitive.Int32), "Parse", [Str], Int, true, 0);
    public static readonly StatementSpan Span = new("prog.cob", 12, 8, 12, 30, 15);

    public static Constant K(EmitBuilder b, int value) => b.Constant(Int, value);

    /// <summary>Every recorded operation of a lowered module, in the order the C# printer writes them: each unit's recording, then the runs of text in the types the unit
    /// prints, member by member and into their nested types (a class-body door, <see cref="UnconvertedMembers"/>, kb/Work PB6902; a run of statements inside a declared
    /// member's body, such as a paragraph's in its dispatcher section, kb/Work PB6906); each operation followed by the runs inside the node it records; with the type
    /// whose code each stands in.</summary>
    public static IEnumerable<(RecordedOperation Op, string? SelfType)> RecordedInOrder(EmitModule module)
    {
        var types = module.Declaration.Types.ToDictionary(t => t.Name, StringComparer.Ordinal);
        foreach (var unit in module.Units)
        {
            // a unit that recorded nothing is the empty block
            foreach (var op in unit.Body is UnconvertedStatements recorded ? Expanded(recorded.Recording) : RunsIn(unit.Body)) yield return (op, unit.SelfType);
            if (unit.Types.IsDefaultOrEmpty) continue;
            foreach (string name in unit.Types)
                foreach (var op in RunsIn(types[name])) yield return (op, name);
        }
    }

    /// <summary>The operations of <paramref name="recording"/>, each followed by the runs of text inside the node it records.</summary>
    private static IEnumerable<RecordedOperation> Expanded(IEnumerable<RecordedOperation> recording) =>
        recording.SelectMany(op => new[] { op }.Concat(op.Node is { } node ? RunsIn(node) : op.Member is { } member ? RunsIn(member) : []));

    /// <summary>The operations of every run of text in <paramref name="node"/>, in the order of its positional state (the printer's order).</summary>
    private static IEnumerable<RecordedOperation> RunsIn(object? node) => node switch
    {
        UnconvertedMembers door => Expanded(door.Recording),
        UnconvertedStatements run => Expanded(run.Recording),
        UnconvertedExpr => [],
        // a sentence's statements are scopes of nodes (StatementRun.CloseAsNodes): the operations the recording they replaced held, which the printer replays alike
        StatementScope scope => Scoped(scope),
        EmitNode n => n.GetType().GetConstructors().MaxBy(c => c.GetParameters().Length)!.GetParameters()   // its stored state: a record's positional properties
            .SelectMany(p => RunsIn(n.GetType().GetProperty(p.Name!)!.GetValue(n))),
        string => [],
        System.Collections.IEnumerable items => items.Cast<object?>().SelectMany(RunsIn),
        _ => [],
    };

    /// <summary>Every statement node of <paramref name="module"/>, wherever it stands: a member's body, a node nested in another, or a node a run of text records
    /// (<see cref="RecordedKind.Statement"/>), each before the statements nested in it.</summary>
    public static IEnumerable<EmitStmt> StatementsIn(EmitModule module) =>
        module.Units.SelectMany(u => StatementsOf(u.Body)).Concat(module.Declaration.Types.SelectMany(StatementsOf));

    private static IEnumerable<EmitStmt> StatementsOf(object? node) => node switch
    {
        RecordedOperation op => op.Node is { } recorded ? StatementsOf(recorded) : op.Member is { } member ? StatementsOf(member) : [],
        UnconvertedMembers door => door.Recording.SelectMany(op => StatementsOf(op)),
        UnconvertedStatements run => [run, .. run.Recording.SelectMany(op => StatementsOf(op))],
        UnconvertedExpr => [],
        EmitStmt s => [s, .. NestedIn(s)],
        EmitNode n => NestedIn(n),
        string => [],
        System.Collections.IEnumerable items => items.Cast<object?>().SelectMany(StatementsOf),
        _ => [],
    };

    /// <summary>The statements in <paramref name="n"/>'s stored state (a record's positional properties).</summary>
    private static IEnumerable<EmitStmt> NestedIn(EmitNode n) =>
        n.GetType().GetConstructors().MaxBy(c => c.GetParameters().Length)!.GetParameters()
            .SelectMany(p => StatementsOf(n.GetType().GetProperty(p.Name!)!.GetValue(n)));

    /// <summary>The recording a <see cref="StatementScope"/> stands for: its mapping's begin, each statement (a nested scope as its own recording), its end.</summary>
    private static IEnumerable<RecordedOperation> Scoped(StatementScope scope) =>
        [new RecordedOperation(RecordedKind.BeginStatement, Span: scope.Span),
            .. scope.Body.Statements.SelectMany(s => s is StatementScope inner ? Scoped(inner) : Expanded([new RecordedOperation(RecordedKind.Statement, Node: s)])),
            new RecordedOperation(RecordedKind.EndStatement)];

    /// <summary>A type declaration, empty lists by default.</summary>
    public static TypeDecl TypeOf(EmitBuilder b, string name, TypeDeclKind kind = TypeDeclKind.SealedClass, Visibility visibility = Visibility.Public,
        ImmutableArray<RuntimeType> interfaces = default, ImmutableArray<ConstDecl> constants = default, ImmutableArray<FieldDecl> fields = default,
        ImmutableArray<MethodDecl> methods = default, ImmutableArray<PropertyDecl> properties = default, ImmutableArray<TypeDecl> nested = default,
        ImmutableArray<AttributeUse> attributes = default, ImmutableArray<ConstructorDecl> constructors = default) =>
        b.Stamp(new TypeDecl(name, kind, visibility, OrEmpty(interfaces),
            [.. OrEmpty(constants), .. OrEmpty(fields), .. OrEmpty(constructors), .. OrEmpty(properties), .. OrEmpty(methods), .. OrEmpty(nested)], OrEmpty(attributes)));

    /// <summary>A method declaration whose body is <paramref name="body"/>, or a return of the default of its return type.</summary>
    public static MethodDecl MethodOf(EmitBuilder b, string name, EmitType? returns = null, bool isStatic = false, Visibility visibility = Visibility.Public,
        ImmutableArray<ParameterDecl> parameters = default, Block? body = null, Nullability returnNullability = Nullability.Oblivious)
    {
        var ret = returns ?? VoidT;
        var block = body ?? (EmitTypeText.Is(ret, Primitive.Void) ? b.Block() : b.Block(b.Return(b.Default(ret))));
        return b.Stamp(new MethodDecl(name, OrEmpty(parameters), ret, returnNullability, isStatic, visibility, block, []));
    }

    /// <summary>A field declaration.</summary>
    public static FieldDecl FieldOf(EmitBuilder b, string name, EmitType type, bool isStatic = false, bool isReadOnly = false, Visibility visibility = Visibility.Public,
        Nullability nullability = Nullability.Oblivious) =>
        b.Stamp(new FieldDecl(name, type, nullability, isStatic, isReadOnly, visibility, []));

    /// <summary>A by-value parameter.</summary>
    public static ParameterDecl ParamOf(EmitBuilder b, string name, EmitType type, Constant? defaultValue = null, Nullability nullability = Nullability.Oblivious) =>
        b.Stamp(new ParameterDecl(name, type, nullability, defaultValue));

    private static ImmutableArray<T> OrEmpty<T>(ImmutableArray<T> items) => items.IsDefault ? [] : items;

    /// <summary>A module of one class <c>Prog</c> whose one method <c>Run</c> (<paramref name="ret"/>, static or not) has the body <paramref name="body"/> builds, every
    /// node built under <paramref name="family"/>.</summary>
    public static EmitModule Wrap(Func<EmitBuilder, Block> body, EmitType? ret = null, bool isStatic = false, ImmutableArray<ParameterDecl> parameters = default,
        EmitFamily family = EmitFamily.Display, Func<EmitBuilder, ImmutableArray<TypeDecl>>? extraTypes = null, Func<EmitBuilder, ImmutableArray<FieldDecl>>? fields = null)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(family);
        var method = MethodOf(b, "Run", ret, isStatic, parameters: parameters, body: body(b));
        var type = TypeOf(b, "Prog", fields: fields?.Invoke(b) ?? [], methods: [method], nested: extraTypes?.Invoke(b) ?? []);
        return new EmitModule([], b.Stamp(new ModuleDecl("M", [type], [])));
    }

    /// <summary>A sound module: locals with and without initializers, definite assignment through both arms of an if, a switch, a try with a filtered catch and a finally,
    /// labels and a loop, a statement scope, and a closure environment with a lambda that reads a captured variable.</summary>
    public static EmitModule Sound()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Display);
        var x = b.NewLocal("x", Int);
        var y = b.NewLocal("y", Int);
        var e = b.NewLocal("e", ExceptionT);
        var captured = b.NewLocal("captured", Int);
        var f = b.NewLocal("f", FuncOfInt);
        var again = b.NewLabel("again");
        int env = b.NewEnvironment();
        var lambdaBody = b.Block(b.Return(b.Load(b.Captured(env, captured))));
        var body = b.Block(
            b.LocalDecl(x, b.Constant(Int, 0)),
            b.LocalDecl(y),
            b.Label(again),
            b.If(b.Binary(BinaryOp.Less, b.Load(b.LocalAt(x)), b.Constant(Int, 3)),
                b.Block(b.Do(b.Store(b.LocalAt(y), b.Load(b.LocalAt(x))))),
                b.Block(b.Do(b.Store(b.LocalAt(y), b.Constant(Int, 0))))),
            b.Statement(Span, b.Block(b.Do(b.Call(WriteLine, null, b.Concat(b.Constant(Str, "x="), b.Constant(Str, "y")))))),
            b.Switch(b.Load(b.LocalAt(y)),
                [b.Section([1, 2], b.Block(b.Do(b.Store(b.LocalAt(x), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(x)), b.Constant(Int, 1), isChecked: true)))))],
                b.Block()),
            b.Try(b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "try")))),
                [b.Catch(ExceptionT, e, b.Constant(Bool, true), b.Block(b.Rethrow()))],
                b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "finally"))))),
            b.If(b.Binary(BinaryOp.Less, b.Load(b.LocalAt(y)), b.Constant(Int, 0)), b.Block(b.Goto(again))),
            b.DisplayClass(env, [captured], false, b.Block(
                b.Do(b.Store(b.Captured(env, captured), b.Constant(Int, 7))),
                b.LocalDecl(f, b.Lambda(env, [], lambdaBody, FuncOfInt, isStatic: false)))),
            b.Return(b.Load(b.LocalAt(y))));
        var run = MethodOf(b, "Run", Int, body: body);
        var type = TypeOf(b, "Prog", methods: [run]);
        return new EmitModule([], b.Stamp(new ModuleDecl("M", [type], [])));
    }

    /// <summary>The C# of <paramref name="module"/>'s declared types (a module <see cref="Wrap"/> builds names no unit, and the printer prints a type where a unit declares it):
    /// one unit with no recording declares them all.</summary>
    public static string PrintDeclared(EmitModule module) =>
        CSharpPrinter.Print(new EmitModule([new EmitUnit("types", new UnconvertedStatements([], "test") { Origin = EmitFamily.Unconverted }, null,
            [.. module.Declaration.Types.Select(t => t.Name)])], module.Declaration));

    /// <summary>The ids of the errors Roslyn reports for <paramref name="text"/>, printed C# of a module, compiled as a library against the runtime and the core library: how a
    /// rule test holds the checker to C# (a module the checker passes compiles clean, and each planted defect is the error the rule table names).</summary>
    public static List<string> CSharpErrors(string text)
    {
        string source = "using WiseOwl.Cobol.Runtime;\nusing System;\nnamespace Cobol.T;\n" + text.Replace("[Expected]", "");
        var references = ((string)AppContext.GetData("TRUSTED_PLATFORM_ASSEMBLIES")!).Split(Path.PathSeparator).Select(p => MetadataReference.CreateFromFile(p)).ToList();
        var compilation = CSharpCompilation.Create("Shell", [CSharpSyntaxTree.ParseText(source)], references,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Disable));
        return [.. compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).Select(d => d.Id)];
    }
}
