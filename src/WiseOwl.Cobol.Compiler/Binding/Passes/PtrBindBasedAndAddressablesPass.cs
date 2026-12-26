// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

using Core = CobolParserCore;

/// <summary>
/// The PtrBindBasedAndAddressables pass: row 27 of the per-unit resolve pipeline (ExternalAndGlobalBound to StorageCellsClaimed).
/// </summary>
internal sealed class PtrBindBasedAndAddressablesPass(Core.ProgramUnitContext program) : IBindPass
{
    /// <inheritdoc/>
    public string Name => "PtrBindBasedAndAddressables";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.ExternalAndGlobalBound;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.StorageCellsClaimed;

    /// <inheritdoc/>
    public PassViews Views => PassViews.Appends(FactSetKind.ImageForcedItems);

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <summary>The post-build data-pointer pass (runs beside <see cref="LinkageBinder.CallBindExternalAndGlobal"/> — the
    /// proven post-classification tier-overwrite seam): (1) every BASED root becomes a pointer-routed
    /// StringCanonical template; (2) every plain record named by a data-address-identifier (<c>ADDRESS OF x</c> — a SET sender or a CALL argument) is
    /// forced onto a per-instance cell so its address is takeable. The pre-scan is a parse-tree walk — the
    /// data pass must decide storage BEFORE any statement binds (emission shape is per-class).</summary>
    public void Run(DataBinder binder)
    {
        foreach (var root in binder.State.Forest.Roots.Where(r => r.IsBased))
        {
            // A rejected class keeps its RejectReason — and the rejection is a BIND-TIME diagnostic now:
            // the bare continue left BasedPointerField null and every ALLOCATE/ADDRESS
            // reference crashed at RUN time on a program that compiled clean, while the EXTERNAL twin
            // (CallMakeExternal) always diagnosed the identical failure at bind — the two-arm shape. What the
            // shared byte cell still cannot carry is a national or pointer-class leaf; every numeric byte form
            // rides it and so does every boolean position, USAGE BIT packing included
            // (the interpolated RejectReason names the actual leaf).
            if (binder.ForceStringCanonical(root, "BASED item") is not { } cls)
            {
                if (RecordTree.AreaHasRefusedDescription(root.Class?.Members ?? [root])) continue;   // reported at that entry
                binder.Edition.Error(DiagnosticCatalog.BasedRecordSubstrate,
                    $"BASED item '{root.DisplayName}' has a subordinate the shared byte cell cannot carry "
                    + $"({root.Class?.RejectReason ?? "unclassified"}) — ALLOCATE/ADDRESS bridging for it "
                    + "is recognized but not yet implemented (ISO §2023:13.18.5 / §2023:14.9.3)");
                continue;
            }
            string addr = NamingConvention.AddressCarrierName(root.ClrName);
            cls.BasedPointerField = addr;
            binder.State.StorageTier.AddBasedBridge(cls.BackingCellClrName, addr, cls.Width);
        }

        // ⛔ A FORMAL WHOSE STORAGE IS AN AREA IS LAID OVER ITS ARGUMENT'S CELL. ISO §2023:14.2.3 GR8: "If the
        // argument is passed by reference, the activated runtime element operates as if the formal parameter occupies the
        // same storage area as the argument." A non-resident formal — a group, a formal another LINKAGE entry REDEFINES,
        // a formal whose ADDRESS OF is taken (CallBindLinkage) — is therefore described exactly as a BASED item is: its
        // class moves onto a cell through the ONE forcer, and the cell is the one its implicit data-address pointer
        // addresses, which the activation sets to the argument's area (CobolArgAdapt.Area). The pointer IS the formal's
        // carrier field, so the omitted-argument condition, the GLOBAL bridge and ADDRESS OF all read the one member.
        // A formal whose area the cell cannot carry keeps the image round trip at the boundary (CellCanCarry).
        // A METHOD's formals take the same rule (the method arm): the pointer is the formal's per-activation
        // data-address member (OoFormal.AreaPointerClrName), set at each activation to the argument's area.
        var areaFormals = binder.Linkage.Formals.Where(f => !f.CarrierResident).Select(f => (f.Item, Pointer: f.CarrierField))
            .Concat(binder.Oo.BoundMethods.SelectMany(m => m.Binding?.Formals ?? []).Where(f => !f.CarrierResident)
                .Select(f => (f.Item, Pointer: f.AreaPointerClrName)));
        foreach (var (item, pointer) in areaFormals)
        {
            if (!DataBinder.CellCanCarry(item)) continue;
            if (binder.ForceStringCanonical(item, "LINKAGE formal parameter") is not { } cls) continue;
            cls.BasedPointerField = pointer;
            cls.AreaFormal = item;
            binder.State.StorageTier.AddBasedBridge(cls.BackingCellClrName, pointer, cls.Width);
        }

        // The addressed names: this unit's own divisions, plus every CONTAINED
        // program's, restricted to this unit's GLOBAL names (ResolveStorageClaimHead resolves a contained head among
        // them alone). §2023:13.18.27.4 GR2 lets a contained program reference
        // a global name "without describing it again", and the storage it references is THIS unit's, so the
        // decision that the storage must be addressable belongs here, where the storage is declared. (A name the
        // contained program also declares locally shadows the global one; forcing the global's cell anyway is
        // harmless — it changes where the value lives, never what it is.)
        // ⛔ A UNIT WITH NO GLOBAL NAME HAS NO CONTAINED PROGRAM TO ASK ABOUT: both claim loops below keep a
        // contained head only when it resolves among this unit's GLOBAL roots (ResolveStorageClaimHead's contained arm, then
        // `Linkage.GlobalRoots.Contains(root)`), so a unit that declares none can claim nothing from any program it contains — and
        // the question is not asked of them, instead of resolving every contained operand to throw it away.
        Core.NestedProgramContext[] containedPrograms = binder.Linkage.GlobalRoots.Count == 0 ? [] : program.nestedProgram();
        var targets = PtrScanAddressOfTargets(binder, program).Select(t => (t.Written, t.Method, Contained: false))
            .Concat(containedPrograms.SelectMany(binder.ClaimScans.AddressTargets)
                .Select(t => (t.Written, Method: (OoMethodSymbol?)null, Contained: true)));
        foreach (var (written, method, contained) in targets)
        {
            // An unqualified head keeps the historical first-candidate pick (a duplicate-name mis-force is
            // loud-caught at the SET bind's cell check); a QUALIFIED head resolves through the ONE §2023:8.4.2.2
            // qualification machinery so the RIGHT record is forced. Inside a METHOD both lookups run in the
            // method's own scope (§2023:11.7.4 GR5 — a method-local name shadows object data and was never in the
            // unit-wide maps), exactly as the SET bind will resolve it.
            DataItem? hit = ResolveStorageClaimHead(binder, written, method, contained, firstOfSeveral: true);
            if (hit is null)
                continue;   // unresolved or ambiguous (the SET bind reports 0869 with the source text), or a container's GLOBAL item (declined, the container claims it; no 0869 follows)
            DataItem root = hit.Root;
            if (contained && !binder.Linkage.GlobalRoots.Contains(root)) continue;   // not a global name — not this unit's to force
            if (binder.AlreadyInACell(root)) continue;
            if (binder.ForceStringCanonical(root, "ADDRESS OF target record") is not { } cls) continue;   // rejected → loud
            binder.State.StorageTier.ClaimAddressableCell(cls);
        }

        // ⛔ AN ITEM PASSED BY REFERENCE LIVES IN A CELL — the activating half of §2023:14.2.3 GR8.
        // An argument whose storage is a cell crosses with its AREA (CobolArg.Area: the cell and the offset the argument
        // begins at), and an area formal is laid over exactly those positions, so the two elements share ONE storage
        // area for the whole activation. EVERY item named as a BY REFERENCE operand is claimed by the same forcer ADDRESS
        // OF uses — a group, a character item AND a native numeric or pointer item alike, because the activating element
        // cannot know the formal's description: the activated element may lay a group, a REDEFINED or an addressed
        // formal over the argument, and then only a shared cell is "the same storage area" (a native field cannot hold
        // the characters a redefinition stores: with N native, `CALL "S" USING N N` against a REDEFINED
        // LK-1 and an elementary LK-2 would give LK-1 a private copy whose copy-back undoes LK-2's store). Nothing else changes
        // storage, so a program that passes nothing by reference pays nothing. An operand whose area the cell cannot
        // carry, or that is ambiguous here (the CALL bind reports it), keeps its ordinary storage and crosses through its
        // carrier alone — an area formal then holds a copy, stored back at return.
        // §2023:8.4.3.2.2: a function-identifier names a REPOSITORY function-prototype-name or the containing FUNCTION definition's own
        // name (§2023:8.4.6.6; a program's own name is no user function, whatever the unit's kind), or a function-pointer data item, read in
        // the scope of the element that writes it.
        bool ActivatesFunction(IToken name, OoMethodSymbol? method) =>
            binder.Symbols.Prototypes.DeclaresFunctionPrototype(name.Text)
            || NameResolution.FunctionPointerAmong(binder.Symbols.IdentifyDataName(new WrittenQualifiedName(name, []), ScopeOf(method), report: false)) is not null;
        // §2023:8.4.6.8: a REPOSITORY program-prototype-name or a containing PROGRAM definition's own name; a CALL without the AS
        // phrase whose bare target word is one is Format 2, whose keyword-less arguments take GR9's mode. This is
        // THIS element's scope; a contained program's CALL also sees its own name and those of the contained programs between it
        // and this element, which the scan itself records (StorageClaimScan.AskedWord.NamesContainingProgram).
        bool IsProgramPrototype(string word) => binder.Symbols.Prototypes.DeclaresPrototypeName(word, function: false);
        var operands = OwnRegions(binder, program)
            .SelectMany(r => binder.ClaimScans.ByReferenceOperands(r.Region, name => ActivatesFunction(name, r.Method), IsProgramPrototype)
                .Select(t => (t.Written, t.Invoke, t.SlotsOnly, r.Method, Contained: false)))
            // A contained program's data division is not bound yet, so a name that may be its own function-pointer is taken for one
            // (StorageClaimScan.DescribesFunctionPointer): a claim the reference turns out not to need costs a cell.
            .Concat(containedPrograms.SelectMany(n =>
            {
                bool mayBePointer = binder.ClaimScans.DescribesFunctionPointer(n);
                return binder.ClaimScans.ByReferenceOperands(n, name => mayBePointer || ActivatesFunction(name, null), IsProgramPrototype);
            }).Select(t => (t.Written, t.Invoke, t.SlotsOnly, Method: (OoMethodSymbol?)null, Contained: true)));
        foreach (var (written, invoke, slotsOnly, method, contained) in operands)
        {
            if (ResolveStorageClaimHead(binder, written, method, contained, firstOfSeveral: false) is not { } hit) continue;
            // ⛔ A GROUP WHOSE VALUES RIDE MANAGED SLOTS CROSSES ONLY AS AN AREA: a strongly-typed group
            // with an object-reference or pointer leaf has no character image, so its BY CONTENT record (§2023:14.2.3 GR9) is
            // a detached copy of its area and a CALL's RETURNING delivery (§2023:14.6.5) is a store into its receiver's area.
            // Either needs the operand in a cell; every other BY CONTENT operand or RETURNING receiver crosses as a value.
            if (slotsOnly && !ActivationCrossing.LeafCarried(hit)) continue;
            DataItem root = hit.Root;
            if (contained && !binder.Linkage.GlobalRoots.Contains(root)) continue;
            // A linkage item is its activator's storage, but for a method's RETURNING item: the activation owns it and delivers it at return.
            // A program's or a function's is claimed below.
            bool ownReturningItem = ReferenceEquals(method?.Binding?.Returning, root) && ActivationCrossing.LeafCarried(root);
            if (binder.AlreadyInACell(root) || root.Section is EntrySection.Linkage && !ownReturningItem || !DataBinder.CellCanCarry(root)) continue;
            // Object data never crosses an INVOKE BY REFERENCE (§2023:14.9.23.3 SR10: "Identifier-3 shall not reference a data
            // item defined in the file or working-storage section of a factory or instance object"), so a bare one is
            // passed BY CONTENT (GR6 a) 2.) and needs no cell.
            if (invoke && binder.Oo.IsObjectData(root)) continue;
            if (binder.ForceStringCanonical(root, "BY REFERENCE operand") is { } cls) binder.State.StorageTier.ClaimAddressableCell(cls);
        }

        // ⛔ AN ITEM SUBJECT TO AN APPLY COMMIT CLAUSE LIVES IN A CELL (§2023:12.4.6.3): COMMIT saves and ROLLBACK restores a storage area whatever is
        // in it (CommitItem, SavedDataItems), and a cell is the one storage that holds every category §2023:12.4.6.3.3 SR7 and SR10 admit. Claimed for this
        // element's own items, each clause's operands and SR9's file status, LINAGE and RECORD items, and for the GLOBAL ones a contained program's
        // clause makes subject. A formal parameter is its argument's storage already.
        var commitItems = (binder.FileControl.ApplyCommit?.Items ?? []).Select(i => i.Item)
            .Concat(containedPrograms.SelectMany(binder.ClaimScans.CommitOperands)
                .Select(written => ResolveStorageClaimHead(binder, written, null, contained: true, firstOfSeveral: false)).OfType<DataItem>());
        foreach (var root in commitItems.Select(i => i.Root).Distinct())
        {
            if (binder.State.Forest.DeclaringDepth(root) != 0 || binder.AlreadyInACell(root)
                || binder.Linkage.Formals.Any(f => f.CarrierResident && ReferenceEquals(f.Item, root))) continue;
            if (binder.ForceStringCanonical(root, "APPLY COMMIT item") is { } cls) binder.State.StorageTier.ClaimAddressableCell(cls);
        }

        // ⛔ THE ACTIVATED HALF FOR A RETURNING ITEM WHOSE VALUES RIDE MANAGED SLOTS: a strongly-typed
        // group with an object-reference or pointer leaf is delivered as its AREA (§2023:14.6.5 — "the content of the data item
        // referenced by that RETURNING phrase"; CobolArgAdapt.StoreReturnArea), its characters and its references into the
        // receiver's area, so the item itself lives in a cell.
        if (!binder.Oo.IsClassUnit && binder.Linkage.Returning is { } ret)
            binder.ClaimSlotCarriedCell(ret, "RETURNING item");

        // An item treated part by part that no cell holds has an area of its own (PartwiseAreas): last, because a cell is an area already.
        var parts = OwnRegions(binder, program).SelectMany(r => binder.ClaimScans.PartReferences(r.Region).Select(part => (part, r.Method, Contained: false)))
            .Concat(containedPrograms.SelectMany(binder.ClaimScans.PartReferences).Select(part => (part, Method: (OoMethodSymbol?)null, Contained: true)));
        var partwise = new List<(DataItem Item, bool Stored)>();
        foreach (var (part, method, contained) in parts)
            if (ResolveStorageClaimHead(binder, part.Written, method, contained, firstOfSeveral: false) is { } item
                && (!contained || binder.Linkage.GlobalRoots.Contains(item.Root)))
                partwise.Add((item, part.Stored));
        PartwiseAreas.Claim(binder, partwise);
    }

    /// <summary>⛔ THE ONE RESOLUTION OF A SCANNED STORAGE-CLAIM HEAD (an <c>ADDRESS OF</c> head or a BY REFERENCE operand)
    /// in the scope its statement will bind in: the owning METHOD's (§2023:11.7.4 GR5) when
    /// <paramref name="method"/> is set, else the unit's. Null when it names nothing, or is ambiguous and
    /// <paramref name="firstOfSeveral"/> is false: the statement's bind reports both (§2023:8.4.2.2.3 SR1), and a storage
    /// claim never guesses between candidates — except where the SET bind's own permissive reading takes the first
    /// declared survivor (the ADDRESS OF arm, whose mis-force is loud-caught at that bind's cell check).
    /// <para>⛔ A CONTAINED program's head is resolved among this unit's GLOBAL names alone. §2023:13.18.27.4 GR2 lets it
    /// "reference that name without describing it again", and §2023:8.4.6.2.1 admits a local name only in the source element
    /// that declares it, so a container's LOCAL record that shares a name with a GLOBAL one is not a candidate: asking
    /// the whole container scope took the local one (candidate 0, or one of two) and dropped it as not global, so the
    /// global record was never put on a cell and the contained <c>SET P TO ADDRESS OF X</c> was refused with a reason
    /// that was false. A qualified head resolves through the one §2023:8.4.2.2 qualification machinery, which the written
    /// qualifiers already narrow to the record they name.</para>
    /// <para>⛔ A HEAD THAT NAMES A CONTAINER'S GLOBAL ITEM IS NOT THIS UNIT'S TO CLAIM. The containers' GLOBAL names are
    /// visible here before this pass runs (<see cref="DataBinder.InheritContainerGlobalData"/>, at the end of the declaration half),
    /// but the storage they name is the container's (§2023:13.18.27.4 GR2), and the container claims it from
    /// its own scan of its contained programs (the <c>contained</c> arm above). Claiming it here as well would declare the
    /// record's cell and backing a second time in this unit's C# type beside the GLOBAL bridge to the container's
    /// (CS0102 on <c>_scell_R2</c> / <c>_redef_R2</c>), so the answer is the head's own
    /// element only: <see cref="ForestSlice.DeclaringDepth"/> 0.</para></summary>
    private static DataItem? ResolveStorageClaimHead(DataBinder binder, WrittenQualifiedName written, OoMethodSymbol? method, bool contained,
        bool firstOfSeveral)
    {
        var scope = ScopeOf(method);
        DataItem? hit;
        if (written.QualifierWords.Count == 0)
        {
            var candidates = binder.Symbols.IdentifyDataName(written, scope, report: false);
            if (contained) candidates = candidates.Where(c => binder.Linkage.GlobalRoots.Contains(c.Root));
            hit = candidates.ItemCount == 1 || (firstOfSeveral && candidates.ItemCount > 0) ? candidates.FirstWhere(static _ => true) : null;
        }
        else
        {
            using (binder.Procedure.ActiveMethodScope.Enter(method?.DataScope))
                hit = new ReferenceResolver(binder, site: null).Names.DataItemNamed(written);
        }
        return hit is not null && binder.State.Forest.DeclaringDepth(hit) == 0 ? hit : null;
    }

    /// <summary>The scope a name written in <paramref name="method"/>'s own divisions is read in, the unit's when it is null.</summary>
    private static Model.Scope ScopeOf(OoMethodSymbol? method) => method is null ? Model.Scope.Program : new Model.Scope(method.DataScope);

    /// <summary>The divisions this unit itself writes operands in, each with the method whose scope resolves them: its data division (a report's
    /// SOURCE, SUM and PRESENT WHEN clauses and the VALIDATE clauses hold expressions and conditions) and its procedure division. A CLASS unit's
    /// statements live in its METHODS' procedure divisions — the synthetic unit OoDriver binds carries the data divisions only — so each method
    /// gives its own two (§2023:11.7.4 GR5).</summary>
    private static IEnumerable<(ParserRuleContext Region, OoMethodSymbol? Method)> OwnRegions(DataBinder binder, Core.ProgramUnitContext program)
    {
        if (program.dataDivision() is { } data) yield return (data, null);
        if (!binder.Oo.IsClassUnit)
        {
            if (program.procedureDivision() is { } statements) yield return (statements, null);
            yield break;
        }
        foreach (var method in binder.Oo.BoundMethods)
        {
            if (binder.Oo.BodyOf(method) is not { } body) continue;
            if ((body.Parent as Core.MethodDefinitionContext)?.dataDivision() is { } own) yield return (own, method);
            yield return (body, method);
        }
    }

    /// <summary>The data-names taken by every §2023:8.4.3.11 DATA-ADDRESS-IDENTIFIER in the unit's own divisions
    /// (<see cref="StorageClaimScan.AddressTargets"/> — the head name + its OF/IN qualifiers, for EVERY operand shape: a
    /// subscripted operand forces the same containing record, the occurrence displacement being a bind-time offset over
    /// the ONE cell, never separate storage).
    /// <para>⛔ IT ASKS THE IDENTIFIER'S OWN RULE, NOT A STATEMENT. A test for only a
    /// SET Format-7 sender would leave a second surface that takes the identifier — the CALL argument §2023:14.9.4.3
    /// SR3/SR4 name — with its record off cell storage, and the bind would refuse it.
    /// Every surface spells the identifier through the ONE <c>dataAddressIdentifier</c> rule, so every one
    /// of them is forced here by construction. The receiving <c>ADDRESS OF data-name-1</c> of SET Format 7 is a
    /// different rule (<c>setToReceiver</c>) and is never forced: it names a BASED item.
    /// </para></summary>
    private static IEnumerable<(WrittenQualifiedName Written, OoMethodSymbol? Method)> PtrScanAddressOfTargets(DataBinder binder, Core.ProgramUnitContext program) =>
        OwnRegions(binder, program).SelectMany(r => binder.ClaimScans.AddressTargets(r.Region).Select(t => (t.Written, r.Method)));
}
