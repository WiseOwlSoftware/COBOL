// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE GENERATED OPERAND WALK READS EVERY FIELD OF EVERY NODE OF THE OPERAND MODEL (kb/Work PB6224, PB5957;
/// DESIGN-architecture-review §8.5 (b)). <see cref="BoundReferences"/> once found a node's state by reflection over its instance
/// fields; it now reads <see cref="BoundOperandWalk"/>, which <c>BoundVisitorGenerator</c> emits from the semantic model. These tests
/// hold the generated walk to the RUNTIME's own view of the same types, so the walk cannot drift from what the reflection walk read:
/// <list type="bullet">
/// <item>every walked type's considered fields are exactly its non-scalar instance fields, over the whole base chain, own type
/// first, in the runtime's field order (an auto-property's backing field under its property's name);</item>
/// <item>a field is read exactly when a type of the operand model can stand at one of its positions (through a <c>Nullable</c>, a
/// value tuple's elements, a list's elements), and every such type is itself walked;</item>
/// <item>every node of a <c>[BoundNode]</c> root and every kind of the marked model bases is walked (a type reachable from neither,
/// such as a declarative's <c>BoundEoOperand</c>, is no operand of a statement).</item>
/// </list>
/// </summary>
public sealed class BoundOperandWalkDriftTests
{
    private static readonly Assembly Compiler = typeof(BoundStatement).Assembly;

    private static readonly Type[] MarkedBases =
        [typeof(Place), typeof(AccessPath), typeof(AccessSegment), typeof(Position), typeof(WindowCoding), typeof(AllCount), typeof(OffsetTerm)];

    private static readonly Type[] NodeRoots =
        [typeof(BoundStatement), typeof(BoundExpr), typeof(BoundCondition), typeof(BoundOperand), typeof(BoundBoolExpr),
         typeof(BoundPerformControl), typeof(BoundSetTarget)];

    private static readonly Dictionary<Type, (string Name, bool Read)[]> Walked =
        BoundOperandWalk.Manifest().ToDictionary(m => m.Type, m => m.Members);

    /// <summary>The runtime's operand model: the bound namespace's types and every kind of a marked base, concrete and written in source.</summary>
    private static bool InModel(Type t) =>
        t.Namespace == typeof(BoundStatement).Namespace || MarkedBases.Any(b => b.IsAssignableFrom(t));

    private static readonly Type[] Concrete = Compiler.GetTypes()
        .Where(t => !t.IsAbstract && !t.IsInterface && !t.IsEnum && !typeof(Delegate).IsAssignableFrom(t)
            && !t.IsDefined(typeof(CompilerGeneratedAttribute), inherit: false) && !t.Name.Contains('<') && !t.IsGenericTypeDefinition
            && InModel(t))
        .ToArray();

    private static bool IsScalar(Type t) => t.IsPrimitive || t.IsEnum || t == typeof(string);

    private static IEnumerable<FieldInfo> StateFields(Type t)
    {
        for (var c = t; c is not null && c != typeof(object) && c != typeof(ValueType); c = c.BaseType)
            foreach (var f in c.GetFields(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly))
                if (!IsScalar(f.FieldType)) yield return f;
    }

    private static string NameOf(FieldInfo f) =>
        f.Name.StartsWith('<') && f.Name.EndsWith(">k__BackingField", StringComparison.Ordinal) ? f.Name[1..f.Name.IndexOf('>')] : f.Name;

    /// <summary>The types a value at a position declared <paramref name="t"/> is handed over as: through a Nullable, a value tuple's
    /// elements and the elements of the three list interfaces the bound tree declares; nothing for a scalar.</summary>
    private static IEnumerable<Type> Elements(Type t)
    {
        if (IsScalar(t)) yield break;
        if (Nullable.GetUnderlyingType(t) is { } inner) { foreach (var e in Elements(inner)) yield return e; yield break; }
        if (t.IsGenericType && t.FullName!.StartsWith("System.ValueTuple`", StringComparison.Ordinal))
        {
            foreach (var a in t.GetGenericArguments()) foreach (var e in Elements(a)) yield return e;
            yield break;
        }
        if (t.IsGenericType && !InModel(t) && t.GetGenericTypeDefinition() is var d
            && (d == typeof(IReadOnlyList<>) || d == typeof(IEnumerable<>) || d == typeof(IReadOnlyCollection<>)))
        {
            foreach (var e in Elements(t.GetGenericArguments()[0])) yield return e;
            yield break;
        }
        yield return t;
    }

    [Fact]
    public void EveryWalkedTypeConsidersExactlyItsRuntimeFields_InFieldOrder()
    {
        var wrong = new List<string>();
        foreach (var (type, members) in Walked)
        {
            var runtime = StateFields(type).Select(NameOf).ToArray();
            var generated = members.Select(m => m.Name).ToArray();
            if (!runtime.SequenceEqual(generated))
                wrong.Add($"{type.Name}: runtime [{string.Join(", ", runtime)}] generated [{string.Join(", ", generated)}]");
        }
        Assert.True(wrong.Count == 0, "the generated operand walk's fields differ from the runtime's:\n" + string.Join("\n", wrong));
    }

    [Fact]
    public void AFieldIsReadExactlyWhenAModelTypeCanStandInIt_AndEverySuchTypeIsWalked()
    {
        var wrong = new List<string>();
        foreach (var (type, members) in Walked)
        {
            var fields = StateFields(type).ToArray();
            for (int i = 0; i < fields.Length && i < members.Length; i++)
            {
                var standing = Elements(fields[i].FieldType).SelectMany(e => Concrete.Where(e.IsAssignableFrom)).Distinct().ToArray();
                if (members[i].Read != standing.Length > 0)
                    wrong.Add($"{type.Name}.{members[i].Name}: read={members[i].Read}, model types that can stand there: {standing.Length}");
                foreach (var s in standing.Where(s => !Walked.ContainsKey(s)))
                    wrong.Add($"{type.Name}.{members[i].Name} can hold {s.Name}, which the walk does not walk");
            }
        }
        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
    }

    [Fact]
    public void EveryBoundNodeAndEveryKindOfAMarkedBaseIsWalked()
    {
        var missing = Concrete
            .Where(t => NodeRoots.Concat(MarkedBases).Any(r => r.IsAssignableFrom(t)) && !Walked.ContainsKey(t))
            .Select(t => t.Name).OrderBy(n => n, StringComparer.Ordinal).ToList();
        Assert.True(missing.Count == 0, "not walked: " + string.Join(", ", missing));
    }

    /// <summary>A value tuple's element is reached: CANCEL's dynamic program name is a reference of the statement (kb/Work PB5957, PB6224).</summary>
    [Fact]
    public void AValueTupleElementIsAReferenceOfTheStatement()
    {
        var place = new MemberPlace(new AccessPath([]), (DataItem)RuntimeHelpers.GetUninitializedObject(typeof(DataItem)));
        var cancel = new BoundCancel([(null, new BoundFieldOperand(place))], RefusesEveryActiveProgram: true);
        Assert.Contains(BoundReferences.Of(cancel).Places, p => ReferenceEquals(p, place));
    }
}
