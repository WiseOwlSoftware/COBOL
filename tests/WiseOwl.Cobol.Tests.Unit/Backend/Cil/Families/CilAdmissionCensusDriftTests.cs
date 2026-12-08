// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ ADMISSION IS A WHITELIST, AND A NEW FACT CANNOT SLIP PAST IT (kb/Work PB6834 P6; CilLowering's doc and
/// DESIGN-backend-abstraction: "a new property of the compilation, a unit, a data item or a lowered statement fails
/// CilAdmissionCensusDriftTests until someone decides whether it is admitted"). Every public instance property and field
/// (<see cref="BoundUnit"/> keeps its facts in fields), by name and type, of every type whose facts the lowering's admission decisions read is pinned here
/// (<see cref="CilAdmissionCensusPins"/>). A property added, removed or retyped fails, naming the type and the property;
/// the fix is to read it where the decision is made (<c>CilLowering.Admit</c> for the compilation and the unit,
/// <c>ProgramLowering.Unlowered</c> for a data item, the statement's arm in <c>StatementLowering.cs</c> for a statement or
/// an operand: admit it or refuse it), and then to update the pin.
/// <para>The types, and why each is here:</para>
/// <list type="bullet">
/// <item>Admit: <see cref="BoundCompilation"/>, <see cref="BoundUnit"/>, the unit's bound program (the type of
/// <c>BoundUnit.Bound</c>), <see cref="DataBindResult"/> and <see cref="ConfigurationFacts"/>;</item>
/// <item>ProgramLowering.Unlowered and ItemOf: <see cref="DataItem"/>, its PICTURE facts (the type of <c>DataItem.Pic</c>),
/// and the place an operand names (<see cref="Place"/>, <see cref="MemberPlace"/>, the type of <c>MemberPlace.Path</c>,
/// <see cref="RootFieldSegment"/>);</item>
/// <item>the lowered arms of StatementLowering.cs: <see cref="BoundStatement"/> (Span) and <see cref="StatementSpan"/>;
/// <see cref="BoundDisplay"/>, <see cref="BoundStringLiteral"/>, <see cref="BoundFieldOperand"/>; <see cref="BoundMove"/>,
/// <see cref="MoveStore"/>, the type of <c>MoveStore.Overlap</c>, <see cref="BoundNumericLiteral"/>;
/// <see cref="BoundAddTo"/>, <see cref="Receiver"/>, <see cref="BoundNumLiteral"/>, <see cref="BoundNumRef"/>;
/// <see cref="BoundStop"/>, <see cref="BoundGoback"/>; <see cref="BoundActivationSite"/>.</item>
/// </list>
/// </summary>
public sealed class CilAdmissionCensusDriftTests
{
    /// <summary>The census's types, by the name the pin keys them on.</summary>
    internal static IReadOnlyList<(string Key, Type Type)> Types { get; } =
    [
        ("BoundCompilation", typeof(BoundCompilation)),
        ("BoundUnit", typeof(BoundUnit)),
        ("BoundUnit.Bound", Property(typeof(BoundUnit), nameof(BoundUnit.Bound))),
        ("DataBindResult", typeof(DataBindResult)),
        ("ConfigurationFacts", typeof(ConfigurationFacts)),
        ("DataItem", typeof(DataItem)),
        ("DataItem.Pic", Unwrap(Property(typeof(DataItem), nameof(DataItem.Pic)))),
        ("Place", typeof(Place)),
        ("MemberPlace", typeof(MemberPlace)),
        ("MemberPlace.Path", Property(typeof(MemberPlace), nameof(MemberPlace.Path))),
        ("RootFieldSegment", typeof(RootFieldSegment)),
        ("BoundStatement", typeof(BoundStatement)),
        ("StatementSpan", typeof(StatementSpan)),
        ("BoundDisplay", typeof(BoundDisplay)),
        ("BoundStringLiteral", typeof(BoundStringLiteral)),
        ("BoundFieldOperand", typeof(BoundFieldOperand)),
        ("BoundMove", typeof(BoundMove)),
        ("MoveStore", typeof(MoveStore)),
        ("MoveStore.Overlap", Property(typeof(MoveStore), nameof(MoveStore.Overlap))),
        ("BoundNumericLiteral", typeof(BoundNumericLiteral)),
        ("BoundAddTo", typeof(BoundAddTo)),
        ("Receiver", typeof(Receiver)),
        ("BoundNumLiteral", typeof(BoundNumLiteral)),
        ("BoundNumRef", typeof(BoundNumRef)),
        ("BoundStop", typeof(BoundStop)),
        ("BoundGoback", typeof(BoundGoback)),
        ("BoundActivationSite", typeof(BoundActivationSite)),
    ];

    [Fact]
    public void EveryFactAdmissionReads_IsPinned()
    {
        var wrong = new List<string>();
        foreach (var (key, type) in Types)
        {
            if (!CilAdmissionCensusPins.Pins.TryGetValue(key, out string[]? pinned))
            {
                wrong.Add($"{key} ({type.FullName}): no pin");
                continue;
            }
            string[] actual = Census(type);
            foreach (string added in actual.Except(pinned))
                wrong.Add($"{key}: {added} is new or retyped");
            foreach (string removed in pinned.Except(actual))
                wrong.Add($"{key}: {removed} is gone or retyped");
        }
        foreach (string stale in CilAdmissionCensusPins.Pins.Keys.Except(Types.Select(t => t.Key)))
            wrong.Add($"{stale}: a pin of no census type");
        Assert.True(wrong.Count == 0,
            "a fact the CIL lowering's admission reads changed. Read it in CilLowering.Admit (the compilation or the unit), "
            + "ProgramLowering.Unlowered (a data item) or the statement's arm in StatementLowering.cs (a statement or an operand): "
            + "admit it or refuse it, then update CilAdmissionCensusPins.\n  " + string.Join("\n  ", wrong));
    }

    /// <summary>The public instance properties and fields of <paramref name="type"/>, inherited ones included, each as
    /// <c>Name: TypeName</c>, sorted.</summary>
    internal static string[] Census(Type type) =>
        [.. type.GetProperties(BindingFlags.Public | BindingFlags.Instance).Select(p => $"{p.Name}: {TypeName(p.PropertyType)}")
            .Concat(type.GetFields(BindingFlags.Public | BindingFlags.Instance).Select(f => $"{f.Name}: {TypeName(f.FieldType)}"))
            .Distinct()
            .Order(StringComparer.Ordinal)];

    private static string TypeName(Type type) =>
        type.IsGenericType
            ? $"{type.Name[..type.Name.IndexOf('`', StringComparison.Ordinal)]}<{string.Join(", ", type.GetGenericArguments().Select(TypeName))}>"
            : type.IsArray ? TypeName(type.GetElementType()!) + "[]"
            : type.IsNested ? TypeName(type.DeclaringType!) + "." + type.Name
            : type.Name;

    private static Type Property(Type type, string name) =>
        type.GetProperty(name, BindingFlags.Public | BindingFlags.Instance)?.PropertyType
        ?? type.GetField(name, BindingFlags.Public | BindingFlags.Instance)?.FieldType
        ?? throw new InvalidOperationException($"{type.Name} has no public property or field {name}");

    private static Type Unwrap(Type type) => Nullable.GetUnderlyingType(type) ?? type;
}
