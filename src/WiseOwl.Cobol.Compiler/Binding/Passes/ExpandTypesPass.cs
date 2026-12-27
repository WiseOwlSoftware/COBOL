// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

using Core = CobolParserCore;

/// <summary>
/// The ExpandTypes pass: row 2 of the per-unit resolve pipeline (None to TypesExpanded).
/// </summary>
/// <param name="program">The unit's program context: the TYPE clauses of the programs it contains reference its GLOBAL type declarations.</param>
internal sealed class ExpandTypesPass(Core.ProgramUnitContext program) : IDescriptionCompletion
{
    /// <inheritdoc/>
    public string Name => "ExpandTypes";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.None;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    // ── TYPEDEF / the TYPE clause (ISO §2023:13.18.58 / §2023:13.18.57) ──────────────────────────────────

    /// <summary>The pass's place in the description-completion order.</summary>
    public DescriptionStage Stage => DescriptionStage.Composition;

    /// <summary>The subtree's TYPE and SAME AS expansions in this pass's order: every TYPE clause, then every SAME AS clause (a
    /// SAME AS source copies its expanded TYPE), then the SYNCHRONIZED clause of a group, which decides the bytes of a bit item
    /// (§2023:13.18.55.4 GR2). An expanded clause is marked expanded, so <see cref="Run"/> passes over it.</summary>
    public void CompleteAhead(DataBinder binder, DataItem subtree)
    {
        foreach (var typed in RecordTree.SelfAndDescendantsOf(subtree).Where(i => i.TypeRefName is not null).ToList()) binder.Expansion.ExpandType(typed);
        foreach (var sameAs in RecordTree.SelfAndDescendantsOf(subtree).Where(i => i.SameAs is not null).ToList()) binder.Expansion.ExpandSameAs(sameAs);
        DataBinder.InheritSynchronizedFromGroups(subtree);
    }

    /// <summary>Post-build TYPE-expansion pass: every <c>TYPE IS type-name</c> reference (a real item in the forest)
    /// gets the referenced type declaration's subtree cloned in. Runs early in <see cref="DataBinder.BindResolve"/>, after
    /// all <see cref="DataEntryBinder.BindEntries"/> (so forward references resolve; every TYPEDEF is in <see cref="ForestSlice.TypeDeclarations"/>),
    /// after <see cref="SynthesizeImpliedPicturesPass.Run"/> (so a template's §2023:13.16.3 SR9 VALUE-implied PICTURE is part of
    /// the description it hands over, §2023:13.18.57.4 GR3) and before the resolution passes (so the
    /// clone is a normal part of the forest they walk).</summary>
    public void Run(DataBinder binder)
    {
        // The TYPE declarations first, each completed as a declaration. Every TYPE and SAME AS
        // reference of a template and of its members is expanded in the template itself, once, before any storage item copies
        // it, so the rules whose subject is the declaration are asked of the declaration, §2023:13.18.58.3 SR2's
        // recursion ("The description of the subject of the entry, including its subordinate items, shall not
        // contain a TYPE clause that directly or indirectly references this type definition") and §2023:13.18.57.3
        // SR6's placement of a member typed by a STRONG declaration, whether or not anything references it.
        // They are not side effects of per-REFERENCE expansion: a recursive type declaration that no
        // storage item expanded would compile clean, and the answer for one would depend on declaration order.
        // §2023:8.4.2.2.1 SR4's antecedent, recorded before anything is expanded or resolved: "a type
        // declaration entry for which the type-name is not referenced in any TYPE clause in the source unit". Every
        // written TYPE clause counts (a storage item's, a linkage item's, and a member's of another type
        // declaration, which nothing may ever copy) so the exemption's lapse is a property of the source, never
        // of which clones happen to reach the name index. The written clause is read (DataItem.Written), never
        // the pending mark: a constant's length phrase may have expanded an entry already.
        foreach (var written in binder.Forests.DeclaredForest())
            if (binder.Symbols.Types.TypeDeclarationOf(written, TypeNameCarried.TypeClause) is { } decl)
            {
                decl.ReferencedByTypeClause = true;
                var clause = written.Written!.Get<WrittenTypeClause>()!;
                binder.Symbols.Types.RecordTypeName(decl, clause.TypeName, clause.TypeNameAt);
            }
        RecordContainedReferences(binder);
        foreach (var template in binder.Forests.AllTypeDecls().ToList())
            binder.Expansion.ExpandTemplate(template);
        foreach (var item in binder.Forests.AllItems().Where(i => i.TypeRefName is not null).ToList())
            binder.Expansion.ExpandType(item);
        // SAME AS (ISO §2023:13.18.49), expanded after every TYPE reference, so a data-name-1 that
        // was itself declared with a TYPE clause copies its fully-EXPANDED description (GR1, "as though the
        // data description identified by data-name-1 had been coded in place"). Chains (a target with its own
        // pending SAME AS) recurse inside ExpandSameAs; cycles are the §2023:13.18.49.3 SR3 rejection.
        foreach (var item in binder.Forests.AllItems().Where(i => i.SameAs is not null).ToList())
            binder.Expansion.ExpandSameAs(item);
        // §2023:13.18.55.4 GR1 over the composed storage forest: a TYPE subject or SAME AS subject that writes the clause
        // reaches the leaves it copied (DataBinder.SynchronizedClause.cs; the templates took it in ExpandTemplate).
        foreach (var root in binder.State.Forest.Roots) binder.CompleteSynchronized(root);
        ResolveRestrictedTypes(binder);
        IndexLapsedTypeMembers(binder);
        binder.State.Clauses.SettleValidationClauses(binder.Forests.CompositionForest(), binder.ClauseSyntax);
    }

    /// <summary>Record the TYPE clauses of the contained programs that reference a GLOBAL type declaration of this one: §2023:8.4.2.2.1
    /// SR4 asks for "any TYPE clause in the source unit", and a source unit is taken with "any contained source units".
    /// The contained programs bind after this one, so their clauses are read from the parse tree, as the ADDRESS OF
    /// operands of the contained programs are (<see cref="PtrBindBasedAndAddressablesPass"/>). Free for a unit whose GLOBAL type
    /// declarations, if any, are all referenced already.</summary>
    private void RecordContainedReferences(DataBinder binder)
    {
        var unreferenced = binder.State.Forest.TypeDeclarations.Where(d => d.Writes(DataClauseKind.Global) && !d.ReferencedByTypeClause && d.CobolName is not null)
            .ToDictionary(d => NameKeys.Key(d.CobolName!));
        if (unreferenced.Count == 0) return;
        foreach (var contained in program.nestedProgram()) Record(contained, unreferenced);

        static void Record(Core.NestedProgramContext contained, Dictionary<CobolName, DataItem> visible)
        {
            // A type-name the contained program declares names its own declaration there (§2023:8.4.6.2.1 GR3a), and in the
            // programs it contains only when it is GLOBAL.
            var here = visible;
            var below = visible;
            var entries = contained.dataDivision() is { } data
                ? ParseTreeWalk.Descendants(data).OfType<Core.DataDescriptionEntryContext>().ToList() : [];
            foreach (var entry in entries)
                if (ClausesOf(entry) is { Length: > 0 } clauses && clauses.Any(static c => c.typedefClause() is not null)
                    && entry.dataName()?.GetText() is { } own && visible.ContainsKey(NameKeys.Key(own)))
                {
                    here = Without(here, NameKeys.Key(own));
                    if (clauses.Any(static c => c.globalClause() is not null)) below = Without(below, NameKeys.Key(own));
                }
            foreach (var entry in entries)
                foreach (var clause in ClausesOf(entry))
                    if (clause.TypeRefName() is { } type && here.TryGetValue(NameKeys.Key(type), out var declaration))
                        declaration.ReferencedByTypeClause = true;
            foreach (var deeper in contained.nestedProgram()) Record(deeper, below);
        }

        static Core.DataDescriptionClauseContext[] ClausesOf(Core.DataDescriptionEntryContext entry) =>
            entry.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause() ?? [];

        static Dictionary<CobolName, DataItem> Without(Dictionary<CobolName, DataItem> names, CobolName name) =>
            names.Where(n => n.Key != name).ToDictionary();
    }

    /// <summary>Attach the TYPE declaration a restricted data-pointer's <c>USAGE POINTER TO type-name-1</c> names
    /// (ISO §2023:13.18.60.4 GR23) to its <see cref="PicInfo.RestrictedTypeDecl"/>. Runs at the tail of
    /// <see cref="Run"/>, so every template's own nested TYPE / SAME AS references are already expanded
    /// and the declaration it attaches is the complete one.
    /// <para>The restriction's carried identity is more than the NAME: the name alone decides correctly within a
    /// source element (§2023:8.3.2.2 lets a user-defined word be only one type of user-defined word there) and wrongly across them: two elements may each
    /// declare a non-equivalent type under one name, and §2023:8.5.3.1 makes equivalence (not the spelling) the
    /// test §2023:14.9.39.3 SR19, §2023:14.9.3.3 SR4/SR5 and §2023:14.8.2.3.2 spend.</para>
    /// <para>Every declaration visible to the entry is known by now, a later one and the entry's own included (a node type may hold
    /// a pointer to itself), so a name that finds none is no type-name, and the entry that writes it is refused, once: a copy a
    /// TYPE clause made of it is not asked again.</para>
    /// <para>It walks <see cref="DataForests.ClauseResolutionForest"/>, the TYPEDEF templates too: a template is
    /// itself a form of the type declaration the model compares and keys (<c>StrongTypeModel.EquivalentTypeDeclarations</c>,
    /// <c>TypeIdentityKey</c>), so a pointer member restricted to a type must resolve in the template exactly as in the
    /// TYPE subject cloned from it, or the two forms of one declaration key apart.</para></summary>
    private static void ResolveRestrictedTypes(DataBinder binder)
    {
        foreach (var item in binder.Forests.ClauseResolutionForest())
        {
            if (item.Pic is not { Category: PicCategory.Pointer, RestrictedTypeName: { } typeName, RestrictedTypeDecl: null }) continue;
            if (binder.Symbols.Types.TypeDeclarationOf(item, TypeNameCarried.RestrictedPointer) is { } decl)
            {
                item.Pic = item.Pic with { RestrictedTypeDecl = decl };
                if (item.Written?.Get<WrittenUsageClause>() is { } usage) binder.Symbols.Types.RecordTypeName(decl, typeName, usage.RestrictionAt);
                continue;
            }
            // The refused word restricts nothing, so no later rule compares the pointer's type with an operand's.
            item.Pic = item.Pic with { RestrictedTypeName = null };
            if (item.TypeName is not null || item.ClonedFrom is not null || binder.Edition.GateRefuses(WiseOwl.Cobol.Editions.Constructs.UsagePointer2002)) continue;
            using var _ = binder.Edition.At(item, DataClauseKind.Usage);
            binder.Expansion.ReportTypeNameUndefined($"USAGE POINTER TO '{typeName}' on '{item.DisplayName}'", typeName,
                binder.Edition.Edition.CiteRuleFrom2002("§2002:13.16.58.3 GR15", "§2023:13.18.60.4 GR23", y2014: "§2014:13.18.60.3 GR22"));
        }
    }

    /// <summary>Index the lapsed type-declaration members (§2023:8.4.2.2.1 SR4) in the symbol table, now that every declaration
    /// is complete: the tail of <see cref="Run"/>.</summary>
    private static void IndexLapsedTypeMembers(DataBinder binder) => binder.Symbols.Types.IndexLapsedTypeMembers();
}
