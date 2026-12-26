// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckUsageDeclarations pass: row 5 of the per-unit resolve pipeline (UsageResolved to UsageResolved).
/// </summary>
/// <remarks>
/// <para><b>Placement in the pipeline.</b>
/// The §2023:13.18.60.3 USAGE declaration-PLACEMENT screen — SR14/SR15/SR4. Placed HERE, and not one pass earlier or later, for two reasons. It needs UsageInheritancePass to have settled §2023:13.18.60.4 GR1 group-usage inheritance, so an INHERITED pointer usage is screened exactly as a written one. And it must precede ClassifyRedefinesClasses, whose Tier-D backstop rejects a nested pointer/object leaf under REDEFINES with a message that names THIS rule as the missing screen: the declaration's own defect should be reported before the downstream machinery's defense against it. A plain syntax rule, so NOT the terminal VersionConformancePass — that pass is the edition gate.
/// </para>
/// <para><b>The rule this pass enforces.</b></para>
/// THE §2023:13.18.60.3 USAGE DECLARATION-PLACEMENT screen — the syntax rules of the USAGE clause
/// that restrict WHERE a usage phrase may be written, as opposed to what a PICTURE may accompany it (SR3 / SR5 /
/// SR12 / SR13 / SR20, enforced per entry in <c>PictureAnalyzer</c>) or what may REFERENCE the resulting item
/// (SR10, enforced in <c>ArithmeticOperandScreen</c>), run as this declared pass (see <c>BindPipeline</c>).
///
/// <para><b>Why this exists as its own pass.</b> Three rules of one clause, all with the same subject — a
/// WRITTEN data description entry — and not one of them was written down anywhere in the compiler. Measured on
/// 41bf3492, every one of these compiled and ran:</para>
/// <list type="bullet">
///   <item><c>01 G. 05 P USAGE POINTER.</c> — a pointer member of an ORDINARY group, SR14's headline case.</item>
///   <item><c>01 G USAGE POINTER. 05 A PIC X. 05 B PIC X.</c> — the same violation acquired through
///     §2023:13.18.60.4 GR1, which applies a group's usage "only to each elementary item in the group".</item>
///   <item><c>01 W IS TYPEDEF. 05 WP USAGE POINTER.</c> — a WEAK typedef template; SR14 permits the subordinate
///     form only under a type declaration that includes the STRONG phrase.</item>
///   <item><c>01 P USAGE POINTER. 01 G. 05 Q SAME AS P.</c> — the same level-05 pointer manufactured by a
///     fourth acquisition route.</item>
///   <item><c>01 PT IS TYPEDEF USAGE POINTER. 01 G. 05 A TYPE PT.</c> — the fifth, the TYPE twin of SAME AS
///     (§2023:13.18.57.4 GR1 and §2023:13.18.49.4 GR1 state the same "as though … coded in place" effect). The template is
///     a legal level-1 entry, so only the SITE breaks the rule; unscreened, it compiles clean and its
///     group then fails at a CALL or a prototype pair with a carrier diagnostic (COBOL1688 / COBOL1513).</item>
/// </list>
///
/// <para><b>⛔ The rule was verified against the PRINTED page before the screen was written.</b> SR14's reading
/// is restrictive enough to be exactly the shape the falsely-restrictive-OCR hazard produces, so PDF page 535
/// (printed folio 505) was rendered at 300dpi and read as an image: the printed SR14 is character-for-character
/// the transcription at <c>specs/ISO_COBOL_2023.md</c>. There is no OCR loss here and the rule really is this
/// restrictive.</para>
///
/// <para><b>⛔ SR14 OMITS INDEX; the neighbouring SR4 INCLUDES it.</b> Six usages there, five here — deliberate
/// drafting, not an oversight. <c>05 IX USAGE INDEX.</c> inside an ordinary group is LEGAL COBOL and stays legal;
/// <see cref="ItemCategory.Sr14PhraseOf(Usage?)"/> and <see cref="Sr4ConstantRecordUsage"/> are therefore two predicates and
/// must never be "unified". A positive golden (<c>pb183_usage_index_in_group_ok</c>) and a unit drift test are
/// what keep that true, because over-rejection — not under-rejection — is this screen's real hazard.</para>
///
/// <para><b>Level 77 satisfies SR14's first arm — a determination, derived, not assumed.</b> The rule says "at
/// level 1" and the standard elsewhere writes "level 1 or level 77" (§2023:8.5.1.6.3 alignment) and "a level 01 entry
/// or a level 77 entry" (§2023:14.9.4.3 SR1) when it means both, which is a real argument the other way. It loses to
/// two texts. §2023:8.5.1.3.2: "Three types of entries exist for which there is no true concept of level", the second
/// being "entries that specify noncontiguous working-storage, local storage, and linkage data items" — so a 77
/// entry is not AT some level greater than 1; it is outside the level system, and SR14's arm cannot exclude it
/// by level arithmetic. And §2023:13.11.1 declares the two spellings ALTERNATIVES for one thing: "Data elements that
/// bear no hierarchical relationship to any other data item may be described as records that are single
/// elementary items. Alternatively, such data elements ... may be described as separate data description entries
/// having level-number 77." SR14's evident subject is SUBORDINATION to a non-strong group; a 77 entry is defined
/// by having no such relationship. The surveyed implementations agree — GnuCOBOL's testsuite uses
/// <c>77 ptr USAGE POINTER.</c> throughout. The test is <see cref="Sr14PermittedLevel"/>, ONE named predicate,
/// so the determination is a one-line change if the owner reads the letter the other way.</para>
///
/// <para><b>A syntax rule is a "shall", so the conforming response is a compile-time diagnostic</b> — the same
/// posture as SR14's drafting twin §2023:13.18.57.3 SR6 (COBOL1532, a plain <c>Edition.Error</c> with no
/// permissive escape). It is NOT dialect-gated: <c>--permissive</c> is the migration mode for constructs an
/// edition REMOVED, which this is not. GnuCOBOL accepts the shape, but the follow-GnuCOBOL rule covers
/// implementor-defined LATITUDE, and a syntax rule is not latitude.</para>
///
/// <para><b>Edition axis.</b> The MESSAGE-TAG phrase is a 2023 addition (VCR row 32) with a <c>Usage</c> member
/// (<c>Usage.MessageTag</c>), so SR14's message-tag arm and SR21 (MESSAGE-TAG exclusivity) are
/// live; below 2023 the entry draws the COBOL0900 introduction gate (usage-message-tag-2023) and
/// these rules are reported beside it, as COBOL1958 is beside FUNCTION-POINTER's. For POINTER / OBJECT REFERENCE / PROGRAM-POINTER / FUNCTION-POINTER
/// Annex E carries no note on §2023:13.18.60.3 — but Annex E's scope is 2014→2023 only, so its silence is a MISSING
/// observation, not evidence of no change, and these arms ship UNGATED (the un-narrowed reading) pending the ISO
/// 2002/2014 texts. Ungated is the safe direction here: it enforces the rule the compiler can actually cite.</para>
/// </remarks>
internal sealed class CheckUsageDeclarationsPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckUsageDeclarations";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.UsageResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.UsageResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <summary>The §2023:13.18.60.3 declaration-placement rules — SR14 (the five pointer/object usage phrases only
    /// at level 1/77 or under a STRONG type declaration), SR15 (no USAGE OBJECT REFERENCE in the file section)
    /// and SR4 (none of six usages in or under a CONSTANT RECORD). ONE verdict per offending WRITTEN entry.
    ///
    /// <para>⛔ Runs over <see cref="DataForests.ConformanceForest"/>, NOT <see cref="DataForests.CompositionForest"/>. These are
    /// properties of the WRITTEN clause list, and the forest choice is what makes the verdict once-per-source:
    /// it walks <see cref="ForestSlice.Roots"/> (which already holds the LINKAGE roots) + the TYPEDEF templates in <see cref="ForestSlice.TypeDeclarations"/>
    /// and PRUNES the TYPE-clone subtrees, so <c>01 W IS TYPEDEF. 05 WP USAGE POINTER.</c> is rejected ONCE at
    /// the template no matter how many <c>TYPE W</c> reference sites exist — the entry the programmer must
    /// change. A SAME AS copy is NOT pruned (<see cref="StrongTypeModel.TypeAnchor"/> keys on a TYPE clause,
    /// which a SAME AS subject does not carry), which is exactly right: <c>05 Q SAME AS P.</c> is its own
    /// written entry, in its own group, at its own level.</para>
    ///
    /// <para>All four usage-acquisition routes fall to this ONE enumeration rather than to a hand-written copy
    /// at each site — a written USAGE clause, §2023:13.18.60.4 GR1 group inheritance, a TYPE clone and a SAME AS
    /// copy. That is deliberate: SR14's drafting twin §2023:13.18.57.3 SR6 is implemented as TWO hand-written parent
    /// walks (<c>ExpandType</c> and <c>ExpandSameAs</c>), and writing a fifth copy at each of four sites would
    /// have reproduced that duplication at twice the scale. A fifth acquisition route added later is screened
    /// here for free.</para>
    ///
    /// <para>⛔ ONE route is not a clone of a judged template: the TYPE entry ITSELF. The pruning
    /// skips it with its clone subtree, and for a GROUP type that is right (the template's members were judged), but
    /// an ELEMENTARY pointer-class type declaration is a level-1 entry that passes SR14, while the TYPE entry that
    /// references it stands wherever it was written. So the second loop asks arm B
    /// (<see cref="ScreenSr14ElementaryPlacement"/>) of every WRITTEN entry that carries a TYPE clause, and with it
    /// every other screen of the first loop whose subject the TYPE clause composes: SR4
    /// (<see cref="ScreenConstantRecordUsage"/>) and §2023:13.18.5.3 SR2 (<see cref="ScreenBasedSubjectShape"/>).</para></summary>
    public void Run(DataBinder binder)
    {
        foreach (var item in binder.Forests.ConformanceForest())
            ScreenNoting(binder, item, ScreenWrittenEntry);

        // ── THE COMPOSED-ENTRY HALF OF §2023:13.18.22.3 SR4 AND §2023:13.18.5.3 SR1 ──────────────────
        // Both rules are about an entry whose CLASS comes from one place and whose clause from another: `01 A TYPE PT
        // EXTERNAL.` writes the EXTERNAL clause at the site and takes class pointer from the type declaration PT
        // (§2023:13.18.57.4 GR1), and the first loop above never sees A — ConformanceForest PRUNES every entry that carries
        // a TYPE clause, because the template was gated once. So the SAME two screens are asked, by the same code, of
        // each entry that DIRECTLY carries a TYPE clause. Only a level-1 entry can write EXTERNAL or BASED, so the
        // entries reached here are the site entries and nothing is reported twice (the templates were judged above).
        //
        // ⛔ §2023:13.18.60.3 SR14 IS THE THIRD RULE OF THAT KIND. `01 PT IS TYPEDEF USAGE POINTER.` writes
        // the phrase at level 1, which SR14 permits, so the template passes; `01 G. 05 A TYPE PT.` then places it at
        // level 05 in an ordinary group, "as though the data description identified by type-name-1 had been coded in
        // place of the TYPE clause" (§2023:13.18.57.4 GR1) — the level-05 spelling arm B refuses. SAME AS states that effect
        // in the same words (§2023:13.18.49.4 GR1), and its copy was always screened (a SAME AS subject is a written entry),
        // so the TYPE spelling was the one route by which a pointer- or object-class leaf reached a group that is not
        // strongly typed — a shape that then failed far from its declaration, at a CALL or a prototype pair, under a
        // rule that is not the one it breaks. So arm B is asked of every WRITTEN entry carrying a TYPE clause: a site
        // entry, or a TYPE entry written inside a template. Never of a clone a TYPE expansion composes beneath one
        // (its parent carries the TYPE clause): the entry the programmer must change is judged here or above.
        //
        // ⛔ AND SO IS EVERY OTHER RULE THE FIRST LOOP ASKS OF AN ENTRY'S COMPOSED SHAPE. The
        // pruning is a property of the FOREST, not of SR14, so each first-loop arm whose subject the TYPE clause can
        // compose is asked here too, through the same helper and in the same order: §2023:13.18.60.3 SR4 (the CONSTANT
        // RECORD usages, `01 CR CONSTANT RECORD. 05 A TYPE IT.` with IT a USAGE INDEX type — asked FIRST, as above,
        // so the narrower rule names a CONSTANT RECORD pointer), then the EXTERNAL and BASED class rules, then
        // §2023:13.18.5.3 SR2 (`01 A TYPE VT BASED.`, a variable-length group), and last
        // §2023:13.18.60.3 SR14 arm B. §2023:13.18.60.3 SR15 is not here because its TYPE twin is a rule of its own
        // (§2023:13.18.57.3 SR8, COBOL2960), and SR14 arm A's subject is a group that WROTE its usage, which a TYPE entry
        // never does.
        foreach (var item in binder.Forests.CompositionForest().Where(i => i.TypeName is not null))
            ScreenNoting(binder, item, ScreenComposedEntry);
    }

    /// <summary>The first loop of <see cref="Run"/> for one WRITTEN entry: every screen it asks, in order, the first that reports ending it.</summary>
    private static void ScreenWrittenEntry(DataBinder binder, DataItem item)
    {
        using var _ = binder.Edition.At(item);
        string name = item.DisplayName;

        // ── §2023:13.18.60.3 SR4 ──────────────────────────────────────────────────────────────────────────
        // SIX usage phrases, INDEX among them, barred from a CONSTANT RECORD entry "or in any item
        // subordinate to" one — DataItem.IsWithinConstantRecord is precisely that subtree walk (the flag lives on
        // the level-01 root). Checked before SR14 so the narrower rule names the entry's real defect: a
        // pointer member of a CONSTANT RECORD group violates both, and SR4 is the one that also governs
        // the level-1 spelling.
        if (ScreenConstantRecordUsage(binder, item, name)) return;

        // ── §2023:13.18.60.3 SR15 ─────────────────────────────────────────────────────────────────────────
        // The DIRECT declaration arm. Its SAME AS twin (§2023:13.18.49.3 SR6) has been enforced since the SAME
        // AS landing while this one had no screen at all — the two-arm dispatch, with the arm that needs
        // no indirection missing. DataItem.IsInFileSectionRecord is the twin's own root test, shared rather than
        // re-written. Reported independently of SR14: an FD record may legally be a level-1 elementary
        // item, so `01 R USAGE OBJECT REFERENCE C.` under an FD passes SR14 and violates only SR15.
        if (item.Pic is { Category: PicCategory.ObjectReference } && item.IsInFileSectionRecord)
        {
            binder.Edition.Error(DiagnosticCatalog.UsageObjectReferenceFileSection, $"data item '{name}' is "
                + "described with USAGE OBJECT REFERENCE and belongs to a file section record — the USAGE "
                + "OBJECT REFERENCE clause shall not be specified in the file section "
                + "(ISO §2023:13.18.60.3 SR15)");
            return;
        }

        // ── §2023:13.18.22.3 SR4 ──────────────────────────────────────────────────────────────────────────
        // "The EXTERNAL clause shall not be specified for a data item of class object or pointer."
        // ⛔ WHY IT IS HERE. `01 P USAGE POINTER EXTERNAL.` is barred by this rule, not by the byte-window
        // RESIDUE diagnostic (COBOL1695 / the EXTERNAL twin): that one says "recognized but not yet
        // implemented", a different verdict about a different thing, and a pointer-class leaf passes the
        // byte-window gate. Without this screen the NONCONFORMING shape would compile clean. It is the ITEM's
        // own class the rule names — a strongly-typed EXTERNAL group holding a pointer MEMBER is of class its type-name
        // (§2023:8.5.2.1), not pointer, and stays legal (SR5 only requires its type declaration to be external too).
        if (ScreenExternalClassItem(binder, item, name)) return;

        // ── §2023:13.18.5.3 SR1 ───────────────────────────────────────────────────────────────────────────
        // "The subject of the entry shall not be of class object." The EXTERNAL twin's other half, and the
        // asymmetry is the rule's own: the BASED rule names ONLY class object, so `01 P USAGE POINTER
        // BASED.` — class POINTER — is legal source and is a shape the
        // pointer-class storage supports. Same reason for the placement as SR4 above: the byte-window gate
        // admits pointer-class leaves, so this one is rejected here.
        if (ScreenBasedClassObjectItem(binder, item, name)) return;

        // ── §2023:13.18.5.3 SR2 ───────────────────────────────────────────────────────────────────────────
        // "The subject of the entry shall not be a dynamic-length elementary item or a variable-length
        // group." Asked of the SHAPE, through the one screen of that pair — never of the
        // BASED cell's carriage gate (ByteWindowResidueOf) or its component walk (Place.CellComponents), which answer what
        // the shared cell can HOLD and are shared with EXTERNAL and ADDRESS OF, where a variable-length group
        // is legal. Without this arm, a BASED group with a DYNAMIC LENGTH leaf would compile and run because the
        // cell can carry one, and the dynamic-capacity-table spelling would be refused only as "not yet
        // implemented". An entry that carries a TYPE clause (`01 A TYPE VT BASED.`, VT a variable-length group
        // type: a variable-length group by §2023:13.18.57.4 GR1) is pruned from this forest, so the composed-entry
        // loop below asks it the same screen. (The elementary spelling is also §2023:13.16.3 SR18's — DYNAMIC
        // LENGTH admits no BASED clause beside it — which clears IsDynamicLength, so it is reported once, there.)
        if (ScreenBasedSubjectShape(binder, item, name)) return;

        // ── §2023:13.18.60.3 SR14 ─────────────────────────────────────────────────────────────────────────
        // ARM A — a GROUP entry that WROTE one of the five phrases. §2023:13.18.60.4 GR1: the clause "applies
        // only to each elementary item in the group", and every such item is subordinate to this group, so
        // each acquires the usage at a level greater than 1 and SR14 is violated for each. The verdict is
        // reported ONCE, at the entry carrying the clause the programmer must change — not once per leaf.
        // (Screened before arm B so the group's own header, which sheds its synthesized profile in
        // ResolveIndexItems, is not silently skipped by a Pic test that cannot see the usage.)
        // A usage the edition lacks is refused by its gate alone (DataDescriptionGates.UsageRefused; kb/Work PB7430).
        if (GroupPhrase(item) is { } phraseA && !item.FaultIsOfCopySource(d => GroupPhrase(d) is not null))
        {
            binder.Edition.Error(DiagnosticCatalog.UsageDeclarationPlacement, $"data item '{name}' is a GROUP item "
                + $"described with USAGE {phraseA} — that usage applies to each elementary item in the "
                + $"group ({binder.Edition.Edition.CiteRule("§2023:13.18.60.4 GR1", "§2023:13.18.60.4 GR1", y2002: "§2002:13.16.58.3 GR1", y2014: "§2014:13.18.60.3 GR1")}), and each of those is subordinate to this group rather than "
                + $"an elementary item at level 1. A USAGE clause with the {Sr14PhraseList(binder.Edition.Edition)} phrase may be "
                + "specified only for an elementary data item at level 1 or an elementary data item "
                + "subordinate to a type declaration that includes the STRONG phrase "
                + $"({binder.Edition.Edition.CiteRule("§2023:13.18.60.3 SR14", "§2023:13.18.60.3 SR14", y2002: "§2002:13.16.58.2 SR13", y2014: "§2014:13.18.60.2 SR14")})");
            return;
        }

        // ARM B — an ELEMENTARY item that carries one of SR14's usage phrases, however it acquired it. ⛔ BOTH ARMS
        // READ THE SAME SOURCE OF TRUTH, the phrase (Sr14PhraseOf: the written clause, else the resolved profile's
        // usage), never the resolved CATEGORY: a usage the compiler refuses by name — MESSAGE-TAG,
        // declined non-support — binds a recovery profile with no class, so a class-keyed arm B never saw
        // `05 A USAGE MESSAGE-TAG.` inside an ordinary group while arm A reported its group spelling.
        ScreenSr14ElementaryPlacement(binder, item, name);

        string? GroupPhrase(DataItem d) => !Sr14Elementary(d) && ItemCategory.Sr14PhraseOf(d.OwnUsage) is { } phrase
            && !DataDescriptionGates.UsageRefused(d.OwnUsage!.Value, binder.Edition) ? phrase : null;
    }

    /// <summary>The second loop of <see cref="Run"/> for one entry that DIRECTLY carries a TYPE clause.</summary>
    private static void ScreenComposedEntry(DataBinder binder, DataItem item)
    {
        using var _ = binder.Edition.At(item);
        string name = item.DisplayName;
        bool written = item.Parent is null || DataForests.IsWrittenEntry(item.Parent);
        if (written && ScreenConstantRecordUsage(binder, item, name)) return;
        if (ScreenExternalClassItem(binder, item, name)) return;
        if (ScreenBasedClassObjectItem(binder, item, name)) return;
        if (ScreenBasedSubjectShape(binder, item, name)) return;
        if (written) ScreenSr14ElementaryPlacement(binder, item, name);
    }

    /// <summary>Run <paramref name="screen"/> over <paramref name="item"/> and, when it reported, put the entry on the refusal ledger
    /// (<see cref="EditionContext.NoteEntryRefusalReported"/>): a REDEFINES view whose class this refusal leaves unlaid
    /// (ClassifyRedefinesClassesPass, a pointer-class leaf the byte-window area cannot carry) is then the one report's
    /// consequence at every reference (kb/Work PB7440).</summary>
    private static void ScreenNoting(DataBinder binder, DataItem item, Action<DataBinder, DataItem> screen)
    {
        int recorded = binder.Edition.ErrorsRecorded;
        screen(binder, item);
        if (binder.Edition.ErrorsRecorded != recorded) binder.Edition.NoteEntryRefusalReported(item);
    }

    /// <summary>§2023:13.18.60.3 SR4 — "The INDEX, MESSAGE-TAG, OBJECT REFERENCE, POINTER, FUNCTION-POINTER, and
    /// PROGRAM-POINTER phrases shall not be specified in a data item described with the CONSTANT RECORD clause, or in
    /// any item subordinate to a data item described with the CONSTANT RECORD clause." True when it reported. One
    /// screen for the WRITTEN-entry loop and the TYPE-entry loop of <see cref="Run"/>.
    ///
    /// <para>A written entry is judged for its OWN phrase: the loop reaches each of its subordinates in turn. An entry
    /// that carries a TYPE clause stands for its whole composed subtree (§2023:13.18.57.4 GR1), whose clones no loop
    /// reaches, so the first of them that carries one of the six phrases is reported ONCE, at the TYPE entry: the
    /// type declaration itself may be legal (a CONSTANT RECORD never contains a TYPEDEF, §2023:13.16.3 SR13), and the
    /// TYPE clause is what the programmer must change.</para></summary>
    private static bool ScreenConstantRecordUsage(DataBinder binder, DataItem item, string name)
    {
        if (!item.IsWithinConstantRecord) return false;
        var carrier = item.TypeName is null
            ? (Sr4ConstantRecordUsage(item) is null ? null : item)
            : RecordTree.SelfAndDescendantsOf(item).FirstOrDefault(d => Sr4ConstantRecordUsage(d) is not null);
        if (carrier is null) return false;

        string phrase = Sr4ConstantRecordUsage(carrier)!;
        string described = ReferenceEquals(carrier, item)
            ? $"is described with USAGE {phrase}"
            : $"has a subordinate item '{carrier.DisplayName}' described with USAGE {phrase}";
        string acquired = item.TypeName is { } typeName ? $" (by TYPE {typeName}, ISO " + binder.Edition.Edition.CiteFrom2002("§2002:13.16.55.3 GR1", "§2023:13.18.57.4 GR1", y2014: "§2014:13.18.57.3 GR1") + $")" : "";
        binder.Edition.Error(DiagnosticCatalog.UsageConstantRecord, $"data item '{name}' {described}{acquired} and "
            + $"is{(item.IsConstantRecord ? "" : " subordinate to")} a data item described with the CONSTANT RECORD "
            // §2014:13.18.60.2 SR4 names five phrases (CONSTANT RECORD begins there); MESSAGE-TAG joins them in 2023.
            + "clause — the INDEX, " + binder.Edition.Edition.CiteFrom2014("", "MESSAGE-TAG, ")
            + "OBJECT REFERENCE, POINTER, FUNCTION-POINTER, and PROGRAM-POINTER "
            + "phrases shall not be specified there (ISO " + binder.Edition.Edition.CiteFrom2014("§2014:13.18.60.2 SR4", "§2023:13.18.60.3 SR4") + ")");
        return true;
    }

    /// <summary>§2023:13.18.5.3 SR2 — "The subject of the entry shall not be a dynamic-length elementary item or a
    /// variable-length group." True when it reported. Asked of the SHAPE, through the one screen of
    /// that pair. One screen for the WRITTEN-entry loop and the TYPE-entry loop of
    /// <see cref="Run"/>: the shape is the entry's COMPOSED one, however it was acquired.</summary>
    private static bool ScreenBasedSubjectShape(DataBinder binder, DataItem item, string name)
    {
        if (!item.IsBased || VariableLengthCompatibility.DynamicLengthOrVariableLengthGroup(item, binder.Edition.Edition) is not { } shape)
            return false;
        binder.Edition.Error(DiagnosticCatalog.BasedSubjectVariableLength, $"data item '{name}' is described with "
            + $"the BASED clause and is {shape}; the subject of a BASED entry shall not be a "
            + $"dynamic-length elementary item or a variable-length group ({binder.Edition.Edition.CiteRuleFrom2014("§2014:13.18.5.2 SR2", "§2023:13.18.5.3 SR2")})");
        // The BASED placement arms' discipline: the refusal clears the flag, so the entry binds as ordinary
        // storage under an already-failed compile and the cell classifier never adds its carriage verdict
        // ("not yet implemented") for a shape the standard forbids outright.
        item.IsBased = false;
        return true;
    }

    /// <summary>§2023:13.18.60.3 SR14, ARM B — an ELEMENTARY item that carries one of SR14's usage phrases, however it
    /// acquired it (<see cref="Sr14PhraseOf(DataItem)"/>), outside the two placements the rule permits: "an elementary
    /// data item at level 1 or an elementary data item subordinate to a type declaration that includes the STRONG
    /// phrase". One screen for the WRITTEN-entry loop and the TYPE-entry loop of <see cref="Run"/>
    /// (a TYPE spelling is judged there too).</summary>
    private static void ScreenSr14ElementaryPlacement(DataBinder binder, DataItem item, string name)
    {
        // A refused description declares no usage this rule can place (a usage its edition gate refused, kb/Work PB7430).
        if (item.Pic is { IsRecovery: true }) return;
        if (Sr14CopiedMember(item) || !Sr14Elementary(item) || Sr14PhraseOf(item) is not { } phrase) return;
        if (Sr14PermittedLevel(item.Level) || item.IsUnderStrongTypeDeclaration) return;
        // The phrase a group's own clause hands this item is that group's fault, which arm A reports at the clause (§2023:13.18.60.4 GR1).
        if (item.OwnUsage is null && item.TypeName is null && item.SameAsSource is null && Sr14PhraseGroupAbove(item)) return;

        string acquired = item.TypeName is { } typeName ? $" (by TYPE {typeName}, ISO " + binder.Edition.Edition.CiteFrom2002("§2002:13.16.55.3 GR1", "§2023:13.18.57.4 GR1", y2014: "§2014:13.18.57.3 GR1") + $")" : "";
        binder.Edition.Error(DiagnosticCatalog.UsageDeclarationPlacement, $"data item '{name}' is described with "
            + $"USAGE {phrase}{acquired} at level {item.Level:00}, subordinate to "
            + $"'{item.Parent?.DisplayName}', which is not a type declaration that includes the "
            + $"STRONG phrase — a USAGE clause with the {Sr14PhraseList(binder.Edition.Edition)} phrase may be specified only for "
            + "an elementary data item at level 1 or an elementary data item subordinate to a type "
            + $"declaration that includes the STRONG phrase ({binder.Edition.Edition.CiteRule("§2023:13.18.60.3 SR14", "§2023:13.18.60.3 SR14", y2002: "§2002:13.16.58.2 SR13", y2014: "§2014:13.18.60.2 SR14")})");
    }

    /// <summary>§2023:13.18.22.3 SR4 — "The EXTERNAL clause shall not be specified for a data item of class object or
    /// pointer." True when it reported. One screen for the WRITTEN-entry loop and the TYPE-entry loop of
    /// <see cref="Run"/>: the class is the entry's COMPOSED one, however it was acquired. ⚠ The message tag rides the same
    /// slot (<see cref="SlotWindow.CarriedBySlot"/>) but is class message-tag, which SR4 does not list: an EXTERNAL tag is
    /// legal (DESIGN-message-control §4.2).</summary>
    private static bool ScreenExternalClassItem(DataBinder binder, DataItem item, string name)
    {
        if (!(item.Writes(DataClauseKind.External) && SlotWindow.CarriedBySlot(item) && item.Pic!.Category is not PicCategory.MessageTag))
            return false;
        binder.Edition.Error(DiagnosticCatalog.ExternalPointerOrObjectItem, $"data item '{name}' is described "
            + $"with USAGE {Sr14PhraseNameOf(item)} — of class "
            + $"{(item.Pic!.Category is PicCategory.ObjectReference ? "object" : "pointer")} — and with "
            + "the EXTERNAL clause; the EXTERNAL clause shall not be specified for a data item of class "
            + "object or pointer (ISO " + binder.Edition.Edition.CiteFrom2002("§2002:13.16.20.2 SR4", "§2023:13.18.22.3 SR4", y2014: "§2014:13.18.22.2 SR4") + ")");
        return true;
    }

    /// <summary>§2023:13.18.5.3 SR1 — "The subject of the entry shall not be of class object." True when it reported;
    /// the twin of <see cref="ScreenExternalClassItem"/>, shared by the same two loops.</summary>
    private static bool ScreenBasedClassObjectItem(DataBinder binder, DataItem item, string name)
    {
        if (!(item.IsBased && item.Pic is { Category: PicCategory.ObjectReference })) return false;
        binder.Edition.Error(DiagnosticCatalog.BasedSubjectOfClassObject, $"data item '{name}' is described "
            + "with USAGE OBJECT REFERENCE — of class object — and with the BASED clause; the subject "
            + "of a BASED entry shall not be of class object (ISO §2023:13.18.5.3 SR1)");
        return true;
    }

    /// <summary>⛔ A MEMBER A SAME AS COPY REPRODUCED IS JUDGED WHERE IT IS WRITTEN, ONCE (the TYPE twin is
    /// the pruning of <see cref="DataForests.ConformanceForest"/>). §2023:13.18.49.4 GR1 makes the copy "as though the data
    /// description identified by data-name-1 had been coded in place", and §2023:13.18.49.3 SR7 limits data-name-1 to an
    /// elementary item or a level 1 group, so a copied member is subordinate to a level-1 group at the source and at the
    /// copy alike: its SR14 placement verdict is the SOURCE member's, and the source member is an entry of the same forest,
    /// screened at its own position. Asking the clone too drew one COBOL1724 per copy at that same position for one written
    /// violation. A source legal under a strong type (<c>01 SV TYPE ST</c>) is copied with its TYPE identity,
    /// so its copy is pruned like any TYPE composition and stays legal. The SUBJECT of the SAME AS entry is a written entry
    /// and is still screened at its own placement, which is arm B's question; arm A's fault, a group that writes the phrase, lies in
    /// the clause, so the copy has it with its source (<see cref="DataItem.FaultIsOfCopySource"/>).</summary>
    private static bool Sr14CopiedMember(DataItem d) => d.ClonedFrom is not null;

    /// <summary>Whether the USAGE clause that reaches <paramref name="d"/> from the groups it is subordinate to, the nearest one's
    /// (§2023:13.18.60.4 GR1), writes one of SR14's phrases.</summary>
    private static bool Sr14PhraseGroupAbove(DataItem d)
    {
        for (var group = d.Parent; group is not null; group = group.Parent)
            if (group.OwnUsage is { } usage) return ItemCategory.Sr14PhraseOf(usage) is not null;
        return false;
    }

    /// <summary>SR14's subject test — "an ELEMENTARY data item", which §2023:8.5.1.3.2 settles structurally: an entry
    /// with subordinates is a group, one without is elementary.
    ///
    /// <para>⛔ NOT <see cref="DataItem.IsGroup"/>, and the difference is load-bearing rather than stylistic.
    /// <c>IsGroup</c> is <c>Pic is null &amp;&amp; Children.Count > 0</c>, and <c>ParseUsage</c> synthesizes a
    /// pointer profile onto an entry BEFORE its subordinates are known — so <c>01 G USAGE POINTER. 05 A PIC X.</c>
    /// binds a header that is neither <c>IsGroup</c> nor honestly elementary, and an <c>IsGroup</c>-keyed screen
    /// waves it through arm A and then blesses it in arm B as "a level-1 elementary pointer". Measured exactly
    /// that way on the first build of this screen: every other shape rejected and the group-usage shape ran
    /// clean. (<c>ResolveIndexItems</c> sheds that synthesized profile for a group header whose usage is INDEX or
    /// OBJECT REFERENCE, but not for POINTER / PROGRAM-POINTER — a real modelling asymmetry, made unreachable on
    /// conforming source by arm A rather than papered over, since the shape it describes is nonconforming.)</para>
    /// </summary>
    private static bool Sr14Elementary(DataItem d) => d.Children.Count == 0;

    /// <summary>The usage phrases of §2023:13.18.60.3 SR14, as the rule of the edition in force spells them, used in every message so
    /// the diagnostic quotes that rule: §2002:13.16.58.2 SR13 names three, §2014:13.18.60.2 SR14 adds FUNCTION-POINTER and
    /// §2023:13.18.60.3 SR14 adds MESSAGE-TAG (kb/Work PB7772).</summary>
    private static string Sr14PhraseList(EditionInfo edition)
    {
        const string of2002 = "OBJECT REFERENCE, POINTER, or PROGRAM-POINTER";
        return edition.Choose(of2002, "MESSAGE-TAG, OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or PROGRAM-POINTER", y2002: of2002,
            y2014: "OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or PROGRAM-POINTER");
    }

    /// <summary>⛔ THE ONE SOURCE OF TRUTH FOR "WHICH OF SR14's FIVE PHRASES DOES THIS ITEM CARRY": the
    /// item's own WRITTEN usage clause when it wrote one, else the usage of its resolved profile — a usage acquired
    /// by §2023:13.18.60.4 GR1 inheritance, a TYPE clone or a SAME AS copy has no written clause of its own and is visible
    /// only there. Null for every other usage, INDEX included (SR14 names five phrases where SR4 names six; see
    /// <see cref="Sr4ConstantRecordUsage"/>).
    /// <para>It asks the PHRASE and never the resolved CATEGORY, because the rule is written over the phrase
    /// ("A USAGE clause with the MESSAGE-TAG, OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or PROGRAM-POINTER
    /// phrase") and a usage with no bound model binds a
    /// recovery profile whose category is no analysis: keying arm B on the class
    /// (<c>PointerObjectClass</c>, the §2023:13.18.44.3 REDEFINES screen's predicate) would blind it to exactly the usages
    /// whose keyword is refused while arm A, reading the written clause, still reports them — a staged or declined
    /// usage would take a different path from a supported one. A usage added tomorrow is covered by
    /// <see cref="ItemCategory.Sr14PhraseOf(Usage?)"/>'s recorded verdict
    /// (<c>UsageDeclarationPlacementDriftTests</c>) instead of by this screen's author remembering it.</para></summary>
    private static string? Sr14PhraseOf(DataItem d) =>
        ItemCategory.Sr14PhraseOf(d.OwnUsage) ?? ItemCategory.Sr14PhraseOf(d.Pic?.Usage);

    /// <summary>The phrase to NAME for an item the callers already know is slot-carried (class object or pointer):
    /// <see cref="Sr14PhraseOf(DataItem)"/>, with a fall-through that says so rather than GUESSING a phrase — it is
    /// unreachable for a slot-carried item (every slot category's profile carries its usage), and a default of
    /// "POINTER" would make the one symptom of that invariant breaking look like an ordinary correct verdict.
    /// A message that cannot be false is worth one arm.</summary>
    private static string Sr14PhraseNameOf(DataItem d) => Sr14PhraseOf(d)
        ?? $"an unnamed usage of category {(d.Pic is { } pic ? ItemCategory.CategoryName(pic) : "(none)")} — this is a compiler defect: a "
            + "slot-carried item whose profile names no §2023:13.18.60.3 SR14 usage";

    /// <summary>SR14's "at level 1" arm. ⛔ 77 SATISFIES IT — see this file's header for the derivation
    /// (§2023:8.5.1.3.2 "no true concept of level"; §2023:13.11.1 makes the level-1 and level-77 spellings alternatives
    /// for one non-hierarchical data element). ONE named predicate so the determination is a one-line change.
    /// A level-66 RENAMES entry and a level-88 condition-name are not nodes in the forest at all — the binder's
    /// level stack attaches an 88 to its conditional variable — so this predicate never sees them.</summary>
    private static bool Sr14PermittedLevel(int level) => level is 1 or 77;

    /// <summary>Which of ISO §2023:13.18.60.3 SR4's SIX usage phrases an entry names, or null. ⛔ INDEX IS IN THAT
    /// LIST and NOT in <see cref="ItemCategory.Sr14PhraseOf(Usage?)"/>'s — SR4 reads "The INDEX, MESSAGE-TAG, OBJECT
    /// REFERENCE, POINTER, FUNCTION-POINTER, and PROGRAM-POINTER phrases", SR14 reads the same list without
    /// INDEX. Keeping them as two predicates is the whole guard against a future "unification" that would start
    /// rejecting legal <c>05 IX USAGE INDEX.</c>; the unit drift test asserts the difference is exactly INDEX.
    /// <para>⛔ BOTH PHRASE READERS NOW LIVE ON <see cref="ItemCategory"/>, because SR4's
    /// population is also §2023:14.7.6 GR4's CLASS exclusion and §2023:13.16.3 SR24e's, and the CORRESPONDING binder
    /// is outside <c>DataBinder</c>. This file keeps only what is about USAGE-CLAUSE PLACEMENT.</para>
    /// <para>Reads the RESOLVED class as well as the written clause, because SR4's reach is "in a data item
    /// described with the CONSTANT RECORD clause, or in any item subordinate to" it — an inherited usage inside
    /// that subtree is as much "specified in" it as a written one (§2023:13.18.60.4 GR1).</para></summary>
    private static string? Sr4ConstantRecordUsage(DataItem d) =>
        ItemCategory.Sr4PhraseOf(d.OwnUsage)
        ?? (Sr14Elementary(d) ? ItemCategory.Sr4PhraseOf(d.Pic?.Usage) : null);
}
