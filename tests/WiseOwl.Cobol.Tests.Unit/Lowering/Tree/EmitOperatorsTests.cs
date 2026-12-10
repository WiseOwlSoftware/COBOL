// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The emit tree's one operator table (<see cref="EmitOperators"/>, kb/Work PB6848 finding R1-1), checked over EVERY primitive pair against its two authorities: the C#
/// compiler itself (Roslyn binds each operator expression and states its type: ECMA-334 clause 12.4.7 numeric promotion, clause 10.2.3 implicit numeric conversions) and the CLI's
/// operand-type tables (ECMA-335 Partition III §1.5: <c>bool</c>, <c>char</c> and the integers up to 32 bits are <c>int32</c> on the stack, 64-bit integers <c>int64</c>,
/// floats <c>F</c>; a binary operator takes two operands of one stack type, a shift an <c>int32</c> count). An operator the table admits yields the type C# gives it and
/// is one the CLI executes on the same stack type; an operator it refuses is one C# refuses, or one whose operands are no CLI stack type (their operators are methods),
/// or one where C# converts an operand beyond its unary promotion (which the CLI would not do, so the tree states it as a <c>Conversion</c>).
/// </summary>
public sealed class EmitOperatorsTests
{
    private static readonly Primitive[] Operands = [.. Enum.GetValues<Primitive>().Where(p => p != Primitive.Void)];

    private static readonly (BinaryOp Op, string Token)[] BinaryTokens =
    [
        (BinaryOp.Add, "+"), (BinaryOp.Subtract, "-"), (BinaryOp.Multiply, "*"), (BinaryOp.Divide, "/"), (BinaryOp.Remainder, "%"),
        (BinaryOp.And, "&"), (BinaryOp.Or, "|"), (BinaryOp.Xor, "^"), (BinaryOp.ShiftLeft, "<<"), (BinaryOp.ShiftRight, ">>"),
        (BinaryOp.Equal, "=="), (BinaryOp.NotEqual, "!="), (BinaryOp.Less, "<"), (BinaryOp.LessOrEqual, "<="), (BinaryOp.Greater, ">"), (BinaryOp.GreaterOrEqual, ">="),
    ];

    private static readonly (UnaryOp Op, string Token)[] UnaryTokens = [(UnaryOp.Negate, "-"), (UnaryOp.Not, "!"), (UnaryOp.BitwiseNot, "~")];

    /// <summary>The CLI evaluation-stack type of a primitive (ECMA-335 III.1.5), or null for a type that is a struct or a reference to the CLI's arithmetic.</summary>
    private static string? Stack(Primitive p) => p switch
    {
        Primitive.Boolean or Primitive.Char or Primitive.SByte or Primitive.Byte or Primitive.Int16 or Primitive.UInt16 or Primitive.Int32 or Primitive.UInt32 => "int32",
        Primitive.Int64 or Primitive.UInt64 => "int64",
        Primitive.Single or Primitive.Double => "F",
        _ => null,
    };

    /// <summary>What C# makes of every operator over every pair: the result type's canonical name, or null when C# refuses it. One compilation, bound once.</summary>
    private static readonly Lazy<(Dictionary<string, Primitive?> Results, CSharpCompilation Compilation)> CSharp = new(Bind);

    private static (Dictionary<string, Primitive?>, CSharpCompilation) Bind()
    {
        var source = new StringBuilder("using System;\nstatic class Probe\n{\n");
        var keys = new List<string>();
        int n = 0;
        foreach (var l in Operands)
            foreach (var r in Operands)
                foreach (var (op, token) in BinaryTokens)
                {
                    source.Append($"  static void M{n++}({EmitTypeText.PrimitiveName(l)} a, {EmitTypeText.PrimitiveName(r)} b) {{ _ = /*{op}:{l}:{r}*/ a {token} b; }}\n");
                    keys.Add($"{op}:{l}:{r}");
                }
        foreach (var o in Operands)
            foreach (var (op, token) in UnaryTokens)
            {
                source.Append($"  static void M{n++}({EmitTypeText.PrimitiveName(o)} a) {{ _ = /*{op}:{o}*/ {token}a; }}\n");
                keys.Add($"{op}:{o}");
            }
        source.Append("}\n");
        var tree = CSharpSyntaxTree.ParseText(source.ToString());
        string platform = (string)AppContext.GetData("TRUSTED_PLATFORM_ASSEMBLIES")!;
        var compilation = CSharpCompilation.Create("Probe", [tree], platform.Split(Path.PathSeparator).Select(p => MetadataReference.CreateFromFile(p)),
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
        var model = compilation.GetSemanticModel(tree);
        var errors = compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).Select(d => d.Location.SourceSpan).ToList();
        var byName = Enum.GetValues<Primitive>().ToDictionary(EmitTypeText.PrimitiveName, p => (Primitive?)p);
        var results = new Dictionary<string, Primitive?>(StringComparer.Ordinal);
        var expressions = tree.GetRoot().DescendantNodes().OfType<AssignmentExpressionSyntax>().Select(a => a.Right).ToList();
        Assert.Equal(keys.Count, expressions.Count);
        for (int i = 0; i < keys.Count; i++)
        {
            var expression = expressions[i];
            bool refused = errors.Exists(e => e.IntersectsWith(expression.Span));
            var type = model.GetTypeInfo(expression).Type;
            results[keys[i]] = refused || type is null or { TypeKind: TypeKind.Error }
                ? null
                : byName.TryGetValue(type.ToDisplayString(SymbolDisplayFormat.MinimallyQualifiedFormat), out var kind) ? kind : throw new InvalidOperationException($"{keys[i]}: C# yields {type}");
        }
        return (results, compilation);
    }

    [Fact]
    public void EveryBinaryOperator_OverEveryPrimitivePair_AgreesWithCSharpAndTheCli()
    {
        var results = CSharp.Value.Results;
        var problems = new List<string>();
        int admitted = 0;
        foreach (var l in Operands)
            foreach (var r in Operands)
                foreach (var (op, _) in BinaryTokens)
                {
                    var table = EmitOperators.BinaryResult(op, l, r);
                    var cs = results[$"{op}:{l}:{r}"];
                    string at = $"{l} {op} {r}";
                    if (table is { } result)
                    {
                        admitted++;
                        if (cs != result) problems.Add($"{at}: the table yields {result}, C# {cs?.ToString() ?? "refuses it"}");
                        bool cli = op.IsShift()
                            ? Stack(l) is { } value && value != "F" && Stack(r) == "int32" && Stack(result) == value
                            : Stack(l) is { } operand && Stack(r) == operand && (op.IsComparison() ? result == Primitive.Boolean : Stack(result) == operand);
                        if (!cli) problems.Add($"{at}: admitted, but the CLI has no such operation on {Stack(l) ?? "-"} and {Stack(r) ?? "-"} yielding {result}");
                        if (op is BinaryOp.Add or BinaryOp.Subtract or BinaryOp.Multiply
                            && EmitOperators.HasCheckedForm(op, l) != result is Primitive.Int32 or Primitive.UInt32 or Primitive.Int64 or Primitive.UInt64)
                            problems.Add($"{at}: a checked form exactly for integer results (add.ovf, sub.ovf and mul.ovf take no float)");
                    }
                    else
                    {
                        bool justified = cs is null || Stack(l) is null || Stack(r) is null
                            || (op.IsShift() ? cs != EmitOperators.Promoted(l) : EmitOperators.Promoted(l) != EmitOperators.Promoted(r));
                        if (!justified) problems.Add($"{at}: refused, but C# yields {cs} by promotion alone and the CLI executes it");
                    }
                    if (op is BinaryOp.Divide or BinaryOp.Remainder && EmitOperators.HasCheckedForm(op, l)) problems.Add($"{at}: the CLI has no checked {op}");
                }
        Assert.True(admitted > 300, $"the table admitted {admitted} binary operators: the walk saw too few");
        Assert.True(problems.Count == 0, string.Join("\n", problems));
    }

    [Fact]
    public void EveryUnaryOperator_OverEveryPrimitive_AgreesWithCSharpAndTheCli()
    {
        var results = CSharp.Value.Results;
        var problems = new List<string>();
        foreach (var o in Operands)
            foreach (var (op, _) in UnaryTokens)
            {
                var table = EmitOperators.UnaryResult(op, o);
                var cs = results[$"{op}:{o}"];
                if (table is { } result)
                {
                    if (cs != result) problems.Add($"{op} {o}: the table yields {result}, C# {cs?.ToString() ?? "refuses it"}");
                    if (Stack(o) is not { } operand || Stack(result) != operand) problems.Add($"{op} {o}: admitted, but the CLI leaves {Stack(o) ?? "-"} where the table says {result}");
                }
                else if (!(cs is null || Stack(o) is null || cs != EmitOperators.Promoted(o)))
                    problems.Add($"{op} {o}: refused, but C# yields {cs} by promotion alone and the CLI executes it");
            }
        Assert.True(problems.Count == 0, string.Join("\n", problems));
        // The two cases the finding named: -b of a byte is an int, and -uint (C# long, CLI int32) is refused so the lowering widens first.
        Assert.Equal(Primitive.Int32, EmitOperators.UnaryResult(UnaryOp.Negate, Primitive.Byte));
        Assert.Null(EmitOperators.UnaryResult(UnaryOp.Negate, Primitive.UInt32));
        Assert.Equal(Primitive.Int64, results[$"{UnaryOp.Negate}:{Primitive.UInt32}"]);
    }

    [Fact]
    public void NumericWiden_IsExactlyCSharpsImplicitNumericConversions_OverTheCliNumerics()
    {
        var compilation = CSharp.Value.Compilation;
        var numerics = Operands.Where(EmitOperators.IsConvertibleNumeric).ToList();
        Assert.Equal(11, numerics.Count);     // char, sbyte, byte, short, ushort, int, uint, long, ulong, float, double
        var problems = new List<string>();
        foreach (var from in numerics)
            foreach (var to in numerics.Where(t => t != from))
            {
                var conversion = compilation.ClassifyConversion(Special(compilation, from), Special(compilation, to));
                bool implicitNumeric = conversion is { IsImplicit: true, IsNumeric: true };
                if (EmitOperators.IsWidening(from, to) != implicitNumeric) problems.Add($"{from} -> {to}: the table says {EmitOperators.IsWidening(from, to)}, C# {implicitNumeric}");
            }
        Assert.True(problems.Count == 0, string.Join("\n", problems));
        Assert.False(EmitOperators.IsConvertibleNumeric(Primitive.Decimal));
        Assert.False(EmitOperators.IsConvertibleNumeric(Primitive.Int128));
    }

    private static ITypeSymbol Special(Compilation compilation, Primitive p) => compilation.GetSpecialType(p switch
    {
        Primitive.Char => SpecialType.System_Char,
        Primitive.SByte => SpecialType.System_SByte,
        Primitive.Byte => SpecialType.System_Byte,
        Primitive.Int16 => SpecialType.System_Int16,
        Primitive.UInt16 => SpecialType.System_UInt16,
        Primitive.Int32 => SpecialType.System_Int32,
        Primitive.UInt32 => SpecialType.System_UInt32,
        Primitive.Int64 => SpecialType.System_Int64,
        Primitive.UInt64 => SpecialType.System_UInt64,
        Primitive.Single => SpecialType.System_Single,
        Primitive.Double => SpecialType.System_Double,
        _ => throw new ArgumentOutOfRangeException(nameof(p), p, "no CLI numeric"),
    });
}
