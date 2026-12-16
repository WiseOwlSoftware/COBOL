// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE REPORT DESCRIPTION'S OPERANDS ARE WALKED BY ONE CYCLE-SAFE WALK THAT REACHES EVERY OPERAND POSITION.
/// A GENERATE or TERMINATE evaluates the SOURCE, SUM, PRESENT WHEN and VARYING operands of its report
/// (§2023:14.9.16.4 GR1/GR4/GR5, §2023:14.9.46.4 GR3, §2023:13.18.53.4 GR2, §2023:13.18.54.4 GR3, §2023:13.18.41.4 GR2), and §2023:15.3 AR14 attaches
/// EC-ARGUMENT-FUNCTION to the function reference wherever it is written. The operands live in <see cref="ReportModel"/>, a
/// mutable graph that cycles back to itself and that the statement holds by reference, so the generated statement walk
/// (<see cref="BoundValueWalkDriftTests"/>) does not enter it; <see cref="ReportValueWalk"/> does, and these tests hold what it yields:
/// <list type="bullet">
/// <item><see cref="AFunctionReferenceInAnyReportOperandDeclaresEcArgumentFunction"/> — the end-to-end rule, one position per row.</item>
/// <item><see cref="ANodeReachedTwiceOrHeldByItselfIsReadOnce"/> — the walk ends on a cycle and reads a shared node once.</item>
/// </list>
/// Each test POPULATES the position with a sentinel and asserts the walk yields that very object (a null-probe cannot tell an
/// unread position from an empty one; <see cref="BoundValueWalkDriftTests"/> records why).
/// </summary>
public sealed class ReportValueWalkDriftTests
{
    private static readonly string ModelNamespace = typeof(ReportModel).Namespace!;

    private static readonly Assembly Compiler = typeof(ReportModel).Assembly;

    /// <summary>⛔ THE REFERENCES THE WALK DOES NOT FOLLOW, each with why. The walk follows containment (a report holds its groups,
    /// a group its lines, a line its fields, an occurrence its source). These properties name another part of the description, or
    /// another report's, so following them would re-enter a parent (the cycle) or read another report's operands as this one's.</summary>
    private static readonly Dictionary<string, string> NamedReferences = new()
    {
        ["ReportEntryFamily.Report"] = "the report that holds the family: a back reference up the containment",
        ["ReportEntryFamily.Group"] = "the report group the entry is written in: held by the report's Groups",
        ["ReportItemOccurrence.Family"] = "the family that holds the occurrence: a back reference up the containment",
        ["ReportSumModel.Family"] = "the SUM family the counter belongs to: held by the report's SumFamilies",
        ["ReportSumModel.PrintedIn"] = "the report group the counter is printed in: held by the report's Groups",
        ["ReportSumTerm.Upon"] = "the detail groups the term triggers on (ReportDetailRef): a reference to a group of ANOTHER report (§2023:13.18.54.3 SR7), whose operands are that report's own",
    };

    /// <summary>The types of the report description: <see cref="ReportModel"/> and every class of its namespace reachable from it
    /// through a property, an abstract type standing for its concrete types. The nodes of the bound tree are another namespace.</summary>
    internal static readonly IReadOnlySet<Type> ReportModelTypes = Closure();

    private static HashSet<Type> Closure()
    {
        var all = new HashSet<Type> { typeof(ReportModel) };
        var pending = new Stack<Type>([typeof(ReportModel)]);
        while (pending.Count > 0)
            foreach (var p in Properties(pending.Pop()))
                foreach (var leaf in Leaves(p.PropertyType))
                    foreach (var t in ConcreteAndAbstract(leaf))
                        if (all.Add(t)) pending.Push(t);
        return all;
    }

    private static IEnumerable<Type> ConcreteAndAbstract(Type t)
    {
        if (!t.IsClass || t.Namespace != ModelNamespace) yield break;
        yield return t;
        if (t.IsAbstract)
            foreach (var d in Compiler.GetTypes().Where(c => !c.IsAbstract && c.IsSubclassOf(t))) yield return d;
    }

    /// <summary>The types a property type is a collection or option of: <c>List&lt;X&gt;</c>, <c>IReadOnlyList&lt;X&gt;</c>, <c>X?</c>.</summary>
    private static IEnumerable<Type> Leaves(Type t)
    {
        if (t.IsArray) return Leaves(t.GetElementType()!);
        if (Nullable.GetUnderlyingType(t) is { } u) return Leaves(u);
        return t.IsGenericType ? t.GetGenericArguments().SelectMany(Leaves) : [t];
    }

    private static IEnumerable<PropertyInfo> Properties(Type t) =>
        t.GetProperties(BindingFlags.Instance | BindingFlags.Public)
            .Where(p => p.GetIndexParameters().Length == 0 && !NamedReferences.ContainsKey($"{p.DeclaringType!.Name}.{p.Name}"));

    /// <summary>A report whose one SUM term of another report (<see cref="ReportModel.UponTriggeredTerms"/>) holds <paramref name="operand"/>.</summary>
    private static ReportModel Holding(BoundExpr operand)
    {
        var addend = Make<ReportSumAddend>(("Value", operand));
        var term = Make<ReportSumTerm>(("Addends", new List<ReportSumAddend> { addend }));
        return Make<ReportModel>(("UponTriggeredTerms", new List<ReportSumTerm> { term }));
    }

    private static T Make<T>(params (string Property, object? Value)[] properties) where T : class
    {
        var node = (T)BoundValueWalkDriftTests.Uninit(typeof(T));
        foreach (var (property, value) in properties) BoundValueWalkDriftTests.SetBacking(node, property, value);
        return node;
    }

    private static BoundExpr Function() => (BoundExpr)BoundValueWalkDriftTests.Uninit(typeof(BoundIntrinsicCall));

    private static BoundCondition Relation() =>
        Make<BoundRelational>(("Left", BoundValueWalkDriftTests.FunctionOperand()));

    private static ReportModel ReportOf(ReportGroupModel group) => Make<ReportModel>(("Groups", new List<ReportGroupModel> { group }));

    private static ReportModel ReportOfLine(ReportLineModel line) =>
        ReportOf(Make<ReportGroupModel>(("Lines", new List<ReportLineModel> { line })));

    private static ReportModel ReportOfField(ReportFieldModel field) =>
        ReportOfLine(Make<ReportLineModel>(("Fields", new List<ReportFieldModel> { field })));

    private static ReportFieldModel FieldOf(ReportFieldSource source) =>
        Make<ReportFieldModel>(("Sources", new List<ReportFieldSource> { source }));

    private static ReportModel ReportOfSum(ReportSumModel sum) => Make<ReportModel>(("Sums", new List<ReportSumModel> { sum }));

    /// <summary>§2023:15.3 AR14, one report operand position per row, each reached from the statement that evaluates it: a
    /// function reference in a PRESENT WHEN, SOURCE, SUM, VARYING or CODE operand, or in the steps that compute one, declares
    /// EC-ARGUMENT-FUNCTION on its GENERATE or TERMINATE. Each row draws it.</summary>
    public static TheoryData<string, Func<BoundStatement>> Positions => new()
    {
        { "GENERATE: line PRESENT WHEN", () => new BoundGenerate(ReportOfLine(Make<ReportLineModel>(("PresentWhen", new List<BoundCondition> { Relation() }))), null, null) },
        { "GENERATE: field PRESENT WHEN", () => new BoundGenerate(ReportOfField(Make<ReportFieldModel>(("PresentWhen", new List<BoundCondition> { Relation() }))), null, null) },
        { "GENERATE: SOURCE identifier", () => new BoundGenerate(ReportOfField(FieldOf(Make<FieldReferenceSource>(("Value", BoundValueWalkDriftTests.FunctionOperand())))), null, null) },
        { "GENERATE: SOURCE expression", () => new BoundGenerate(ReportOfField(FieldOf(Make<FieldComputeSource>(("Value", Function())))), null, null) },
        { "GENERATE: SOURCE operand-evaluation steps", () => new BoundGenerate(ReportOfField(FieldOf(Make<FieldReferenceSource>(("Steps", new List<BoundStatement> { BoundValueWalkDriftTests.IfOf(Relation()) })))), null, null) },
        { "GENERATE: SUM addend", () => new BoundGenerate(ReportOfSum(Make<ReportSumModel>(("Terms", new List<ReportSumTerm> { Make<ReportSumTerm>(("Addends", new List<ReportSumAddend> { Make<ReportSumAddend>(("Value", Function())) })) }))), null, null) },
        { "GENERATE: SUM PRESENT WHEN", () => new BoundGenerate(ReportOfSum(Make<ReportSumModel>(("PresentWhen", new List<BoundCondition> { Relation() }))), null, null) },
        { "GENERATE: VARYING FROM", () => new BoundGenerate(ReportOfField(Make<ReportFieldModel>(("Varyings", new List<ReportVaryingUse> { Make<ReportVaryingUse>(("Counter", Make<ReportVaryingModel>(("From", Function())))) }))), null, null) },
        { "GENERATE: SOURCE of an item occurrence", () => new BoundGenerate(Make<ReportModel>(("ItemOccurrences", new List<ReportItemOccurrence> { Make<ReportItemOccurrence>(("Value", Function())) })), null, null) },
        { "GENERATE: CODE operand-evaluation steps", () => new BoundGenerate(Make<ReportModel>(("Code", Make<ReportCodeModel>(("Steps", new List<BoundStatement> { BoundValueWalkDriftTests.IfOf(Relation()) })))), null, null) },
        { "GENERATE: SUM of another report UPON this report's detail", () => new BoundGenerate(Holding(Function()), null, null) },
        { "TERMINATE: control footing SOURCE", () => new BoundTerminate([ReportOfField(FieldOf(Make<FieldComputeSource>(("Value", Function()))))]) },
    };

    [Theory]
    [MemberData(nameof(Positions))]
    public void AFunctionReferenceInAnyReportOperandDeclaresEcArgumentFunction(string position, Func<BoundStatement> build)
    {
        var names = StatementRaiseDeclarations.OperandRaisableNames(build()).ToList();
        Assert.True(names.Contains("EC-ARGUMENT-FUNCTION"), $"{position}: the statement declares {string.Join(",", names)} but not EC-ARGUMENT-FUNCTION");
    }

    /// <summary>The walk enters each node once: a node reached by two paths is read once, and a node that holds itself (a VARYING
    /// counter's <see cref="ReportVaryingModel.Group"/> names the counter) ends the walk.</summary>
    [Fact]
    public void ANodeReachedTwiceOrHeldByItselfIsReadOnce()
    {
        var sentinel = Function();
        var occurrence = Make<ReportItemOccurrence>(("Value", sentinel));
        var family = (ReportSourceFamily)BoundValueWalkDriftTests.Uninit(typeof(ReportSourceFamily));
        BoundValueWalkDriftTests.SetBacking(family, "Occurrences", new List<ReportItemOccurrence> { occurrence });
        var counter = Make<ReportVaryingModel>(("From", sentinel));
        BoundValueWalkDriftTests.SetBacking(counter, "Group", new List<ReportVaryingModel> { counter });
        var report = Make<ReportModel>(("ItemOccurrences", new List<ReportItemOccurrence> { occurrence, occurrence }),
            ("EntryFamilies", new List<ReportEntryFamily> { family, family }),
            ("Groups", new List<ReportGroupModel>()),
            ("Sums", new List<ReportSumModel>()),
            ("SumFamilies", new List<ReportSumFamily>()),
            ("UponTriggeredTerms", new List<ReportSumTerm>()));
        Assert.Single(ReportValueWalk.ValueNodes(report), n => ReferenceEquals(n, sentinel));
        Assert.Single(ReportValueWalk.ValueNodes(counter));
    }
}
