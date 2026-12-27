// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The argument adapter of a variable-length group formal, and the shapes in which a variable-length group and a fixed-length
/// one meet (ISO §2023:8.5.1.12).</summary>
internal static class GroupArgumentAdapter
{
    /// <summary>Adapt argument <paramref name="i"/> to a variable-length group formal (ISO §2023:14.8.2.2's
    /// compatibility sentence via §2023:14.9.4.3 SR25). A variable-length argument of the formal's shape
    /// is the <see cref="CobolVarGroup"/> the caller built, aliased whole.
    /// <para>One of another shape is seen in the formal's. §2023:14.8.2.2 SR2 requires the pair to be
    /// "compatible, as described in 8.5.1.12", and §2023:8.5.1.12.1 constrains only where their variable-length items lie,
    /// so the argument's fixed material, its tables and its tail may differ from the formal's. The formal sees the
    /// argument's carrier rebuilt in its own shape (<see cref="VarGroupConversion.Reshape"/>, a fixed table opposite a
    /// dynamic-capacity one as §2023:8.5.1.12.3 sentence 3 says) and, BY REFERENCE, each store overlays the argument's storage
    /// (<see cref="VarGroupConversion.Overlay"/>; §2023:14.2.3 GR8), so the argument material the formal does not describe
    /// survives. Aliasing the carrier whole would cut the argument's tail at the formal's length on the
    /// write-back and read a dynamic-capacity table from the wrong positions. The two shapes are the argument's
    /// <see cref="CobolArg.Atoms"/> and <paramref name="formalAtoms"/>, and the INVOKE lanes convert by the same pair
    /// (<see cref="UniversalGroupCarrier.VariableCarrier"/>).</para>
    /// <para>A fixed-length group argument is a legal sender too. §2023:14.8.2.2 requires only that
    /// "the formal parameter and the argument shall be compatible, as described in 8.5.1.12", and §2023:8.5.1.12.1
    /// admits the pair ("only one of the operands may be a variable-length group"). Such an argument arrives on
    /// the fixed group's own character carrier, carrying its atoms (<see cref="CobolArg.Atoms"/>, or none for a group
    /// with no table: one fixed run); the formal's are <paramref name="formalAtoms"/>, and the walk over the two shapes
    /// pairs their tables. The view is the argument's image reshaped into the §2023:8.5.1.12 carrier
    /// (<see cref="VarGroupConversion.FromImage"/>), its corresponding table crossing at its fixed occurrence count
    /// (§2023:8.5.1.12.3 sentence 3), element by element where the formal's table holds variable-length elements (§2023:14.6.9.2),
    /// and, BY REFERENCE, the formal's changes are overlaid back into the same storage (§2023:14.2.3 GR8)
    /// through the inverse (<see cref="VarGroupConversion.OverlaidImage"/>).</para>
    /// <para>The callee cannot grow a fixed-length argument's table past its fixed extent, that storage has
    /// no more occurrences, so the write-back fits each component to its table exactly as §2023:14.6.9.2 fits a
    /// dynamic sending table into a non-dynamic receiving one: superfluous occurrences are not moved, missing
    /// ones are space filled, and the argument's material the formal does not describe survives.</para>
    /// <para>Any other carrier, or a layout pair that does not correspond, means the two sides do not conform
    /// (§2023:14.8.2.2 via §2023:14.9.4.4 GR3d), loud, never a silent reinterpretation.</para></summary>
    internal static ManagedPointer<CobolVarGroup> VarGroup(CobolArg[] args, int i, GroupAtom[] formalAtoms)
    {
        if (!ArgumentAdoption.Present(args, i)) return ArgumentAdoption.Omitted<CobolVarGroup>();
        return args[i].Carrier switch
        {
            ManagedPointer<CobolVarGroup> vp when OtherShape(args[i], formalAtoms) is { } argAtoms =>
                GroupCompatibility.Walk(argAtoms, formalAtoms) is null
                    ? ManagedPointer<CobolVarGroup>.OverStorage(
                        () => VarGroupConversion.Reshape(vp.Value ?? CobolVarGroup.Empty, argAtoms, formalAtoms),
                        (v, received) => vp.Value = VarGroupConversion.Overlay(vp.Value ?? CobolVarGroup.Empty, v, argAtoms,
                            formalAtoms, received))
                    : ArgumentAdoption.Unreadable<CobolVarGroup>(args, i, "a variable-length group formal of an incompatible shape"),
            ManagedPointer<CobolVarGroup> vp => vp,
            ManagedPointer<string> sp when FixedToVariableShape(args[i], sp, formalAtoms) is { } fixedShape =>
                ManagedPointer<CobolVarGroup>.OverField(
                    () => VarGroupConversion.Reshape(FixedCarrier(args[i], sp), fixedShape, formalAtoms),
                    v => sp.Value = VarGroupConversion.OverlaidImage(sp.Value ?? "", fixedShape, v, formalAtoms)),
            _ => ArgumentAdoption.Unreadable<CobolVarGroup>(args, i, "a variable-length group formal"),
        };
    }

    /// <summary>The BY VALUE / BY CONTENT twin of <see cref="VarGroup"/> (ISO §2023:14.2.3 GR9/GR10, a copy
    /// allocated by the activating element): a detached cell holding the argument's carrier value, so the
    /// callee's stores never reach the caller's storage. A fixed-length group argument decomposes through the
    /// same pair conversion <see cref="VarGroup"/> uses, and a variable-length one of another shape is
    /// rebuilt in the formal's (<see cref="VarGroupConversion.Reshape"/>).</summary>
    internal static ManagedPointer<CobolVarGroup> VarGroupValue(CobolArg[] args, int i, GroupAtom[] formalAtoms)
    {
        if (!ArgumentAdoption.Present(args, i)) return ArgumentAdoption.Omitted<CobolVarGroup>();
        return args[i].Carrier switch
        {
            ManagedPointer<CobolVarGroup> vp when OtherShape(args[i], formalAtoms) is { } argAtoms =>
                GroupCompatibility.Walk(argAtoms, formalAtoms) is null
                    ? ManagedPointer<CobolVarGroup>.Cell(VarGroupConversion.Reshape(vp.Value ?? CobolVarGroup.Empty, argAtoms, formalAtoms))
                    : ArgumentAdoption.Unreadable<CobolVarGroup>(args, i, "a BY VALUE variable-length group formal of an incompatible shape"),
            ManagedPointer<CobolVarGroup> vp => ManagedPointer<CobolVarGroup>.Cell(vp.Value ?? CobolVarGroup.Empty),
            ManagedPointer<string> sp when FixedToVariableShape(args[i], sp, formalAtoms) is { } fixedShape =>
                ManagedPointer<CobolVarGroup>.Cell(VarGroupConversion.Reshape(FixedCarrier(args[i], sp), fixedShape, formalAtoms)),
            _ => ArgumentAdoption.Unreadable<CobolVarGroup>(args, i, "a BY VALUE variable-length group formal"),
        };
    }

    /// <summary>The §2023:8.5.1.12 shape of a FIXED-length group on a character carrier: the atoms it states, or (for a
    /// group with no table, which states none) the single fixed run of its length
    /// (<see cref="GroupCompatibility.FixedRun"/>).</summary>
    internal static GroupAtom[] FixedShapeOf(in CobolArg a, ManagedPointer<string> sp) =>
        a.Atoms is { } atoms ? atoms : GroupCompatibility.FixedRun(sp.Value?.Length ?? 0);

    /// <summary>The fixed-length argument's shape when it meets the variable-length group formal of
    /// <paramref name="formalAtoms"/> and the pair is compatible (<see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally)"/>, ISO §2023:8.5.1.12);
    /// null otherwise: the pair does not conform (§2023:14.8.2.2 via §2023:14.9.4.4 GR3d) and the caller takes the loud arm.</summary>
    private static GroupAtom[]? FixedToVariableShape(in CobolArg a, ManagedPointer<string> sp, GroupAtom[] formalAtoms) =>
        FixedShapeOf(a, sp) is var shape && GroupCompatibility.Walk(shape, formalAtoms) is null ? shape : null;

    /// <summary>A fixed-length group argument as a carrier in its own shape: its image, with the occurrences in use when it states them
    /// (<see cref="CobolArg.Occurrences"/>).</summary>
    private static CobolVarGroup FixedCarrier(in CobolArg a, ManagedPointer<string> sp) =>
        CobolVarGroup.OfImage(sp.Value ?? "") is var image && a.Occurrences == CobolArg.Unstated ? image : image.WithOccurrences(a.Occurrences);

    /// <summary>The argument's atoms when <paramref name="a"/> is a variable-length group whose shape is not
    /// <paramref name="formalAtoms"/>': the pair <see cref="VarGroupConversion.Reshape"/> and
    /// <see cref="VarGroupConversion.Overlay"/> convert between; null when the shapes agree (the carrier is aliased whole) or
    /// the activator stated none.</summary>
    private static GroupAtom[]? OtherShape(in CobolArg a, GroupAtom[] formalAtoms) =>
        a.Atoms is { } argAtoms && !GroupCompatibility.SameShape(argAtoms, formalAtoms) ? argAtoms : null;

    /// <summary>The pair's two shapes when a variable-length group argument <paramref name="a"/> meets a fixed-length
    /// group formal of <paramref name="width"/> characters whose atoms are <paramref name="groupAtoms"/> (the empty array
    /// = a table-less group, <see cref="GroupCompatibility.FixedRun"/>) and the two are compatible
    /// (<see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally)"/>); null for a non-group formal, an argument that carries no atoms, or an
    /// incompatible pair.</summary>
    internal static (GroupAtom[] Argument, GroupAtom[] Formal)? VariableToFixedPair(in CobolArg a, GroupAtom[]? groupAtoms,
        int width)
    {
        if (groupAtoms is null || a.Atoms is not { } argAtoms) return null;
        var formal = groupAtoms.Length == 0 ? GroupCompatibility.FixedRun(width) : groupAtoms;
        return GroupCompatibility.Walk(argAtoms, formal) is null ? (argAtoms, formal) : null;
    }
}
