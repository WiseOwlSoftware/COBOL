// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The ONE classifier of a relation's operand pair (<see cref="RelationPairShape"/>). Asked by the relation
/// checkpoint's screens (<c>RelationConditionRules.CheckRelationalOperands</c>) and by the relation's construction
/// (<c>RelationConditionBinder.CheckedRelational</c>), so what is screened and what is emitted cannot disagree about which
/// comparison the pair is.</summary>
internal static class RelationPair
{
    /// <summary>The shape of the pair (<paramref name="left"/>, <paramref name="right"/>).
    /// <para>A strong pair is classified FIRST: a strongly-typed group may itself be variable-length (a DYNAMIC
    /// LENGTH leaf, §2023:13.18.58.3 places no restriction on what a strong type holds), and §2023:8.8.4.2.12 is the rule
    /// written for exactly that pair — its elementary items compare one by one, a dynamic-length leaf at its
    /// current length (§2023:8.5.1.10.4), so the element order carries it without a §2023:8.8.4.2.17 walk.</para></summary>
    public static RelationPairShape Classify(BoundOperand left, BoundOperand right, EditionInfo edition)
    {
        DataItem? l = GroupItemOf(left), r = GroupItemOf(right);
        if (l is not null && r is not null && StrongTypeModel.IsStrongGroup(l) && StrongTypeModel.IsStrongGroup(r)
            && StrongTypeModel.SameType(l, r, edition))
            return RelationPairShape.StrongElementOrder;
        if ((l is not null && VariableLengthCompatibility.IsVariableLength(l))
            || (r is not null && VariableLengthCompatibility.IsVariableLength(r)))
            return RelationPairShape.VariableLengthGroup;
        return RelationPairShape.Flat;
    }

    /// <summary>The group ITEM an operand denotes, or null. ⛔ The identity question is
    /// <see cref="Place.DenotedItem"/>'s: a reference-modified group is "a unique data item" of
    /// class alphanumeric (§2023:8.4.3.3.4 GR5/GR6), not the group, and its place denotes no declared item. The group
    /// question is the CATEGORY one (<see cref="ItemCategory.IsGroupItem"/>), which a level-66 THROUGH alias also
    /// answers. The item returned is the ATTRIBUTES half (<see cref="MoveTable16.OperandItem(BoundOperand)"/>): its
    /// strong type and its variable length are attributes, which a no-THROUGH alias takes from data-name-2
    /// (§2023:13.18.45.4 GR1).</summary>
    public static DataItem? GroupItemOf(BoundOperand operand) =>
        operand is BoundFieldOperand && MoveTable16.OperandItem(operand) is { } item && ItemCategory.IsGroupItem(item) ? item : null;
}
