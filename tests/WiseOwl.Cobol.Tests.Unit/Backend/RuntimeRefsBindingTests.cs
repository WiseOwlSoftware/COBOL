// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Text;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Microsoft.CodeAnalysis.Operations;
using WiseOwl.Cobol.Tests.Unit.Lowering.Tree;
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>
/// ⛔ THE C# THE PRINTER WRITES BINDS TO THE MEMBER THE TREE NAMES (kb/Work PB6870, round 2). Two places where C# resolves what the tree stated exactly:
/// <list type="bullet">
/// <item>a call SHORTENED by dropping trailing defaulted arguments: each shortening is printed with typed placeholder arguments, bound by Roslyn against the built runtime, and must
/// bind the SAME symbol as the full call, so an implicit conversion to a better overload, an overload the runtime declares without marking it, or a later one cannot change a
/// call. A leading argument is tried as the parameter's own type and, one at a time, as each type that converts to it implicitly (an implicit <c>Conversion</c> prints as its
/// operand, so C# sees the narrower type);</item>
/// <item>a params call in its expanded form: a lone element that could itself convert to the parameter's collection (a null) must still bind the expanded form.</item>
/// </list>
/// </summary>
public sealed class RuntimeRefsBindingTests
{
    private static readonly EmitType Int = new PrimitiveType(Primitive.Int32);
    private static readonly EmitType Long = new PrimitiveType(Primitive.Int64);
    private static readonly EmitType Bool = new PrimitiveType(Primitive.Boolean);
    private static readonly EmitType Str = new PrimitiveType(Primitive.String);

    private static IReadOnlyList<MetadataReference> References =>
        [.. EditionCiteAnalyzerTests.Framework, .. ((string)AppContext.GetData("TRUSTED_PLATFORM_ASSEMBLIES")!).Split(Path.PathSeparator)
            .Where(f => Path.GetFileName(f) == "WiseOwl.Cobol.Runtime.dll").Select(f => MetadataReference.CreateFromFile(f))];

    // ── the shortened calls ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void EveryShortenedCall_OfTheCatalogue_BindsTheMemberItWasShortenedFrom()
    {
        var members = RuntimeRefs.All.Select(r => r.Reference).Where(r => r is MethodRef { GenericArity: 0, Role: MethodRole.Ordinary } or CtorRef).ToList();
        (List<string> findings, int shortened) = Shortened(members, EmitTreeSamples.CoreUsings);
        Assert.True(shortened > 100, $"only {shortened} shortened calls were bound");
        Assert.True(findings.Count == 0, string.Join("\n", findings.Take(20)) + $"\n({findings.Count} findings)");
    }

    [Fact]
    public void APlantedOverloadThatTakesTheShortenedCallOver_IsFound()
    {
        // M(long, bool f = false) and M(int): M(i, false) binds the first, M(i) with an int i the second
        var planted = new RuntimeType(new TypeRef("Planted", "", "Planted", 0));
        var m = new MethodRef(planted, "M", [Long, Bool], Int, true, 0, MethodRole.Ordinary, [new ParameterDefault(1, "f", false)], false);
        (List<string> findings, int shortened) = Shortened([m], "public class Planted { public static int M(long x, bool f = false) => 1; public static int M(int x) => 2; }\n");
        Assert.True(shortened > 1);
        Assert.NotEmpty(findings);
        Assert.Contains(findings, f => f.Contains("as int", StringComparison.Ordinal));
        // M(long, bool f = false) and M(long, string s = null): M(p0) is ambiguous (CS0121), which is no resolution
        (List<string> ambiguous, _) = Shortened([m], "public class Planted { public static int M(long x, bool f = false) => 1; public static int M(long x, string s = null) => 2; }\n");
        Assert.Contains(ambiguous, f => f.Contains("does not bind", StringComparison.Ordinal));
        // a second overload that no argument converts to is clean
        (List<string> clean, _) = Shortened([m], "public class Planted { public static int M(long x, bool f = false) => 1; public static int M(string x) => 2; }\n");
        Assert.Empty(clean);
    }

    /// <summary>For each member with defaults and each shortening of it that the printer makes, the findings where the shortened call binds another symbol than the full one.</summary>
    private static (List<string> Findings, int Shortened) Shortened(IReadOnlyList<EmitValue> members, string declarations)
    {
        var source = new StringBuilder("using System;\n").Append(declarations).Append("static class Harness {\n");
        var checks = new List<string>();
        int count = 0;
        for (int index = 0; index < members.Count; index++)
        {
            (EmitType declaring, string name, bool isStatic, ImmutableArray<EmitType> parameters, ImmutableArray<ParameterDefault> defaults) = members[index] switch
            {
                MethodRef m => (m.DeclaringType, m.Name, m.IsStatic, m.ParameterTypes, m.Defaults),
                CtorRef c => (c.DeclaringType, ".ctor", false, c.ParameterTypes, c.Defaults),
                _ => throw new InvalidOperationException(),
            };
            if (defaults.IsDefaultOrEmpty || declaring is GenericInstance || declaring is RuntimeType { Type.Arity: > 0 }) continue;
            for (int kept = parameters.Length - defaults.Length; kept < parameters.Length; kept++)
            {
                ParameterDefault[] dropped = [.. defaults.Where(d => d.Position >= kept).OrderBy(d => d.Position)];
                if (dropped.Length != parameters.Length - kept || dropped.Any(d => !CanBeConstant(parameters[d.Position], d.Value))) continue;
                var variants = new List<(int Position, EmitType Type)> { (-1, Int) };
                for (int i = 0; i < kept; i++)
                    if (parameters[i] is PrimitiveType { Kind: var kind })
                        variants.AddRange(Narrower(kind).Select(n => (i, (EmitType)new PrimitiveType(n))));
                foreach ((int position, EmitType variantType) in variants)
                {
                    var b = new EmitBuilder();
                    using var family = b.Family(EmitFamily.Move);
                    var locals = parameters.Select((p, i) => b.NewLocal("p" + i, Unref(p))).ToList();
                    var narrow = b.NewLocal("q", variantType);
                    EmitExpr Arg(int i, bool variant) => variant && i == position ? b.Load(b.LocalAt(narrow))
                        : parameters[i] is ByRefType r ? b.AddressOf(b.LocalAt(locals[i]), r.Kind) : b.Load(b.LocalAt(locals[i]));
                    var full = Enumerable.Range(0, parameters.Length).Select(i => Arg(i, false)).ToImmutableArray();
                    var shortened = Enumerable.Range(0, parameters.Length).Select(i => i < kept ? Arg(i, true) : (EmitExpr)b.Constant(parameters[i], dropped.First(d => d.Position == i).Value)).ToImmutableArray();
                    var receiver = isStatic || name == ".ctor" ? null : b.Load(b.LocalAt(b.NewLocal("recv", declaring)));
                    EmitExpr Make(ImmutableArray<EmitExpr> args) => members[index] is MethodRef method ? b.Call(method, receiver, args) : b.New((CtorRef)members[index], args);
                    var printer = CSharpExprPrinter.OutsideAnyType;
                    source.Append($"  static void Check{index}_{kept}_{position + 1}_{count}() {{\n");
                    foreach (var local in locals) source.Append($"    {CSharpTypeText.Of(local.Type)} {local.Name} = default!;\n");
                    if (position >= 0) source.Append($"    {CSharpTypeText.Of(variantType)} q = default!;\n");
                    if (receiver is not null) source.Append($"    {CSharpTypeText.Of(declaring)} recv = default!;\n");
                    source.Append($"    var full = {printer.Print(Make(full))};\n    var shortened = {printer.Print(Make(shortened))};\n  }}\n");
                    checks.Add($"{EmitTypeText.Format(declaring)}.{name} kept {kept}" + (position >= 0 ? $" with argument {position} as {EmitTypeText.Format(variantType)}" : ""));
                    count++;
                }
            }
        }
        source.Append("}\n");
        var tree = CSharpSyntaxTree.ParseText(source.ToString());
        var compilation = CSharpCompilation.Create("Binding", [tree], References, new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
        var model = compilation.GetSemanticModel(tree);
        var findings = new List<string>();
        var methods = tree.GetRoot().DescendantNodes().OfType<MethodDeclarationSyntax>().Where(m => m.Identifier.Text.StartsWith("Check", StringComparison.Ordinal)).ToList();
        Assert.Equal(checks.Count, methods.Count);
        for (int i = 0; i < methods.Count; i++)
        {
            var declarators = methods[i].DescendantNodes().OfType<VariableDeclaratorSyntax>().Where(v => v.Identifier.Text is "full" or "shortened").ToList();
            ISymbol? Bound(VariableDeclaratorSyntax v)
            {
                // resolved means ONE symbol: an ambiguous call (CS0121) has candidates and no symbol, and is not resolved; a member the harness may not reach (a protected
                // constructor) is the one candidate Roslyn names for it
                SymbolInfo info = model.GetSymbolInfo(v.Initializer!.Value);
                if (info.Symbol is { } symbol) return symbol.OriginalDefinition;
                return info.CandidateReason == CandidateReason.Inaccessible && info.CandidateSymbols.Length == 1 ? info.CandidateSymbols[0].OriginalDefinition : null;
            }
            ISymbol? fullSymbol = Bound(declarators[0]), shortSymbol = Bound(declarators[1]);
            if (fullSymbol is null || shortSymbol is null)
            {
                var unbound = declarators[fullSymbol is null ? 0 : 1].Initializer!.Value;
                string why = string.Join("; ", model.GetDiagnostics(unbound.Span).Where(d => d.Severity == DiagnosticSeverity.Error).Select(d => d.Id + " " + d.GetMessage()).Take(2));
                findings.Add($"{checks[i]}: a call does not bind ({unbound}): {why}");
            }
            else if (!SymbolEqualityComparer.Default.Equals(fullSymbol, shortSymbol)) findings.Add($"{checks[i]}: the shortened call binds {shortSymbol}, the full call {fullSymbol}");
        }
        return (findings, count);
    }

    /// <summary>The primitives that convert implicitly to <paramref name="kind"/> (ECMA-334 12.2.1 implicit numeric conversions).</summary>
    private static IEnumerable<Primitive> Narrower(Primitive kind) => kind switch
    {
        Primitive.Int64 => [Primitive.Int32, Primitive.Int16, Primitive.SByte, Primitive.Byte, Primitive.UInt16, Primitive.UInt32, Primitive.Char],
        Primitive.Int32 => [Primitive.Int16, Primitive.SByte, Primitive.Byte, Primitive.UInt16, Primitive.Char],
        Primitive.Int16 => [Primitive.SByte, Primitive.Byte],
        Primitive.UInt32 => [Primitive.UInt16, Primitive.Byte, Primitive.Char],
        Primitive.UInt64 => [Primitive.UInt32, Primitive.UInt16, Primitive.Byte, Primitive.Char],
        Primitive.Double => [Primitive.Single, Primitive.Int64, Primitive.Int32, Primitive.UInt32],
        Primitive.Single => [Primitive.Int64, Primitive.Int32],
        Primitive.Decimal => [Primitive.Int64, Primitive.Int32, Primitive.UInt32],
        _ => [],
    };

    private static EmitType Unref(EmitType type) => type is ByRefType r ? r.Element : type;

    /// <summary>A default the tree can state as a constant the printer will drop: a primitive, a string, an enum's value (an integer) or a null reference.</summary>
    private static bool CanBeConstant(EmitType type, object? value) => value is not null || type is PrimitiveType { Kind: Primitive.String or Primitive.Object } or ArrayType;

    // ── a params call's expanded form ────────────────────────────────────────────────────────────────────────────────────────────────────────

    private static readonly RuntimeType Holder = new(new TypeRef("Planted", "", "Holder", 0));
    private static readonly MethodRef MaxString = new(Holder, "MaxString", [new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "ReadOnlySpan`1", 1)), [Str])], Int, true, 0,
        MethodRole.Ordinary, [], true);
    private static readonly MethodRef MaxObjects = new(Holder, "MaxObjects", [new ArrayType(new PrimitiveType(Primitive.Object))], Int, true, 0, MethodRole.Ordinary, [], true);
    private const string Declarations = "public static class Holder { public static int MaxString(params System.ReadOnlySpan<string> xs) => xs.Length; public static int MaxObjects(params object[] xs) => xs.Length; }\n";

    private static string Printed(Func<EmitBuilder, EmitExpr> call)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        return CSharpExprPrinter.OutsideAnyType.Print(call(b));
    }

    private static IInvocationOperation Bind(Func<EmitBuilder, EmitExpr> call)
    {
        string text = Printed(call);
        var tree = CSharpSyntaxTree.ParseText(Declarations + "static class H { static void Run(object[] many) { var r = " + text + "; } }");
        var compilation = CSharpCompilation.Create("Params", [tree], EditionCiteAnalyzerTests.Framework, new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
        Assert.Empty(compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error));
        var invocation = tree.GetRoot().DescendantNodes().OfType<InvocationExpressionSyntax>().Last();
        return (IInvocationOperation)compilation.GetSemanticModel(tree).GetOperation(invocation)!;
    }

    [Fact]
    public void ALoneNullElement_OfAParamsCall_BindsTheExpandedForm()
    {
        var call = Bind(b => b.Call(MaxString, null, b.ArrayInit(Str, b.Constant(Str, null))));
        Assert.Contains(call.Arguments[0].ArgumentKind, new[] { ArgumentKind.ParamArray, ArgumentKind.ParamCollection });   // the expanded form, never Explicit (the normal form)
        Assert.Contains("MaxString((string)null)", Printed(b => b.Call(MaxString, null, b.ArrayInit(Str, b.Constant(Str, null)))));
    }

    [Fact]
    public void ALoneObjectArrayElement_OfAParamsCall_BindsTheExpandedForm()
    {
        var obj = new PrimitiveType(Primitive.Object);
        var call = Bind(b => b.Call(MaxObjects, null, b.ArrayInit(obj, b.Load(b.LocalAt(b.NewLocal("many", new ArrayType(obj)))))));
        Assert.Contains(call.Arguments[0].ArgumentKind, new[] { ArgumentKind.ParamArray, ArgumentKind.ParamCollection });   // the expanded form, never Explicit (the normal form)
    }

    [Fact]
    public void SeveralElements_OfAParamsCall_PrintUncast()
    {
        var call = Bind(b => b.Call(MaxString, null, b.ArrayInit(Str, b.Constant(Str, "a"), b.Constant(Str, null))));
        Assert.Contains(call.Arguments[0].ArgumentKind, new[] { ArgumentKind.ParamArray, ArgumentKind.ParamCollection });   // the expanded form, never Explicit (the normal form)
        Assert.DoesNotContain("(string)", Printed(b => b.Call(MaxString, null, b.ArrayInit(Str, b.Constant(Str, "a"), b.Constant(Str, null)))));
    }
}
