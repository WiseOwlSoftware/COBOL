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
}

/// <summary>⛔ A RUN-TIME POSITION IDENTIFIED AGAIN, AT A STORE, INTO THE STATEMENT LOCAL A FREEZE DECLARED (<see cref="PlaceIdentification.IdentifyInto"/>): read, it evaluates
/// <paramref name="Fragment"/>, assigns the value to <paramref name="Into"/> and is that value, so the store and every later reader of the frozen place (a debugging section's
/// DEBUG-SUB-n and DEBUG-CONTENTS) describe one identification. The text spells it as the assignment (<see cref="LocalNames.Of"/>) and <see cref="PlaceTree"/> builds it as a
/// <see cref="WiseOwl.Cobol.Lowering.Tree.Store"/> into the declared local.</summary>
internal sealed record IdentifyingLocal(CSharpLocal Into, Position Fragment) : MethodLocal;

/// <summary>The storage cell of a class's root identified again at a store into the statement local a freeze held it in (<see cref="IdentifyingLocal"/>'s twin for
/// <see cref="WiseOwl.Cobol.Compiler.Binding.Bound.IIdentificationHoist.HoistCell"/>).</summary>
internal sealed record IdentifyingCell(CSharpLocal Into, RootFieldSegment Root) : MethodLocal;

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
        // An identification at a store is spelled as the assignment it performs, wherever the walk names the local.
        IdentifyingLocal i => $"({i.Into.Name} = {PositionRenderer.Render(i.Fragment)})",
        IdentifyingCell c => $"({c.Into.Name} = {PlaceRenderer.RootStorage(c.Root)})",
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
