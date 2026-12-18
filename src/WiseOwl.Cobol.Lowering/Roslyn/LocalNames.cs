// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>A method local the Roslyn backend declares ITSELF — a hoisted identification, a leaf or sort loop counter, a
/// recreation's element cell — named where the backend writes its declaration. A model node built over it (a position
/// over the backend's own loop counter) carries it like any <see cref="MethodLocal"/>; the binder never makes one.</summary>
internal sealed record CSharpLocal(string Name) : MethodLocal
{
    /// <summary>The integer position the backend's own local <paramref name="name"/> holds (a loop counter).</summary>
    public static PositionLocal Position(string name) => new(new CSharpLocal(name));

    /// <summary>The one-based occurrence <c>(local + 1)</c> of a zero-based loop local — the code generator's own enumerations (a table SORT's element loop) address the table
    /// through it.</summary>
    public static Position OneBased(string zeroBasedLocal) =>
        new PositionGroup(new PositionBinary(Position(zeroBasedLocal), PositionOperator.Add, new PositionConstant(1)));
}

/// <summary>
/// ⛔ THE ONE SPELLING OF A METHOD LOCAL IN THE GENERATED C# (DESIGN-backend-abstraction.md §1.3 L8). The
/// neutral tree names a local by its identity (<see cref="MethodLocal"/>); this is where the Roslyn backend turns that
/// identity into a C# identifier, so the declaration and every read of one local spell it alike. Every name is in the
/// <c>__</c> space no COBOL word can reach (§2023:8.3.2.1: a hyphen or underscore is never the first character of a
/// user-defined word), and each role has its own stem, so no two of the binder's locals in a unit share a name. A method's
/// data roots and their Tier-B backings are the exception: each is spelled by the allocated CLR name of its
/// storage (<see cref="DataItem.ClrName"/>, <see cref="RedefinesClass.BackingClrName"/>), unique in the class by allocation
/// (DESIGN-backend-abstraction §1.1) and declared by no member, because the class suppresses a method root's field.
/// </summary>
internal static class LocalNames
{
    /// <summary>The C# identifier of <paramref name="local"/>.</summary>
    public static string Of(MethodLocal local) => local switch
    {
        CSharpLocal c => c.Name,
        // An identification at a store is the assignment PlaceTree builds where the walk meets it (PlaceTree.Root, PositionLocal), never a name.
        IdentifyingLocal or IdentifyingCell => throw new System.InvalidOperationException($"{local.GetType().Name} is an assignment the place tree builds, not a local's name"),
        StatementLocal s => Stem(s.Role) + s.Ordinal.ToString() + Suffix(s.Role),
        MethodDataLocal d => d.Root.ClrName,
        MethodRedefinesBackingLocal b => b.Class.BackingClrName,
        // MethodLocal is open by design: a backend derives its own kind (CSharpLocal here), and a closed root in compiler.model
        // would name that codegen subtype, a layer the model may not depend on (ArchitectureEdgesDriftTests).
        _ => throw new System.InvalidOperationException($"LocalNames has no arm for {local.GetType().Name}"),
    };

    private static string Stem(StatementLocalRole role) => role switch
    {
        StatementLocalRole.InitializeOccurrence => "__ini",
        StatementLocalRole.ValidateOccurrence => "__val",
        StatementLocalRole.ElementMoveOccurrence => "__vlm",
        StatementLocalRole.CorrespondingSendingAnchor or StatementLocalRole.CorrespondingReceivingAnchor => "__corr",
        StatementLocalRole.TableAllIndices => "__all",
        StatementLocalRole.HeldTableAllIndices => "__hold",
        StatementLocalRole.WholeTableIndices => "__whole",
        StatementLocalRole.ReportVaryingCounter => "__kv",
        StatementLocalRole.ValidateVaryingCounter => "__vk",
        // Not the program arm's `__lnk` member stem: that carrier is a class member the binder names.
        StatementLocalRole.MethodFormalCarrier => "__mlnk",
        StatementLocalRole.IdentifiedOperand => "__idn",
        _ => throw new System.InvalidOperationException($"LocalNames has no stem for {role}"),
    };

    /// <summary>The two anchors of one CORRESPONDING statement share its ordinal and differ by their suffix.</summary>
    private static string Suffix(StatementLocalRole role) => role switch
    {
        StatementLocalRole.CorrespondingSendingAnchor => "s",
        StatementLocalRole.CorrespondingReceivingAnchor => "t",
        _ => "",
    };
}
