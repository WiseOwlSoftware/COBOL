// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering;

/// <summary>The formal parameters a statement of the program <paramref name="unit"/> can name, by item: its own (§2023:14.2.3), and those of the programs that contain it, which it sees as GLOBAL names (§2023:13.18.27.4 GR2) and forwards on
/// the same carrier, presence and argument area (§2023:8.8.4.8.4 GR1c). Null outside a program: a method's formals are its own (<see cref="ElementEmissionScope.MethodFormals"/>).</summary>
internal sealed class ProgramFormals(BoundUnit? unit)
{
    /// <summary>No formal: the element is no program.</summary>
    internal static ProgramFormals None { get; } = new(null);

    private readonly Dictionary<LinkageFormal, CallCrossing> _crossings = new(ReferenceEqualityComparer.Instance);

    /// <summary>The program's own formals, by item.</summary>
    private Dictionary<DataItem, LinkageFormal> Own
    {
        get
        {
            if (field is not null) return field;
            field = new(ReferenceEqualityComparer.Instance);
            foreach (var formal in unit?.Data.Linkage.Formals ?? []) field.TryAdd(formal.Item, formal);
            return field;
        }
    }

    /// <summary>The formal whose item is <paramref name="item"/>, or null when the item is none.</summary>
    internal LinkageFormal? Of(DataItem item) => Own.TryGetValue(item, out var own) ? own : unit?.Parent?.GlobalMembers?.FormalOf(item)?.Formal;

    /// <summary>The formal whose carrier is the member <paramref name="name"/>, or null when it is none's.</summary>
    internal LinkageFormal? OfCarrier(string name) => Own.Values.FirstOrDefault(f => f.CarrierField == name) ?? unit?.BridgeTo(name)?.Formal;

    /// <summary>The crossing of <paramref name="formal"/>, one of these, as the program that declares it classifies it (<see cref="ActivatedFormalEmitter.CrossingOf"/> over that program's place
    /// table), which types its carrier field: the program itself for its own, the containing program for one it sees as a GLOBAL name, whose carrier field the container declares.</summary>
    internal CallCrossing CrossingOf(LinkageFormal formal)
    {
        if (_crossings.TryGetValue(formal, out var known)) return known;
        var declaring = unit;
        if (!Own.ContainsKey(formal.Item))
            for (int depth = unit?.Parent?.GlobalMembers?.FormalOf(formal.Item)?.Depth
                    ?? throw new InvalidOperationException($"the formal '{formal.Item.CobolName}' is declared by no program containing the unit"); depth > 0; depth--)
                declaring = declaring!.Parent;
        return _crossings[formal] = ActivatedFormalEmitter.CrossingOf(formal, declaring!.Places, out _);
    }
}
