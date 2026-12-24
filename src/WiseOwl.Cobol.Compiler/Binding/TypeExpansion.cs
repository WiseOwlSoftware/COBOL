// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE COMPOSITION OF A DATA DESCRIPTION FROM ANOTHER: the TYPE clause (ISO §2023:13.18.57.1) and the
/// SAME AS clause (§2023:13.18.49.1), whose effect is "as though the data description identified by type-name-1 [data-name-1]
/// had been coded in place" (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1). It completes each type declaration as a
/// declaration (<see cref="ExpandTemplate"/>), clones a declaration's subordinates, condition-names and RENAMES aliases onto
/// every subject (<see cref="ExpandType"/>, <see cref="ExpandSameAs"/>), and holds the composed subject to the rules the two
/// clauses share, one screen per restriction (<c>CompositionClause</c>).
/// <para>It composes over the forest its <see cref="DataBinder"/> owns, so it takes that binder as <see cref="LinkageBinder"/>
/// does: the edition, the name tables, the uid band and the entry registration stay the binder's, and the description copy
/// itself is the one <see cref="DescriptionCopier"/>. Reached as <see cref="DataBinder.Expansion"/>; the
/// <c>ExpandTypes</c> pass and the description completion drive it.</para>
/// </summary>
internal sealed class TypeExpansion(DataBinder data)
{
    /// <summary>The completion state of each of THIS unit's type declarations under <see cref="ExpandTemplate"/>:
    /// absent — not started; false — in progress (its members are being expanded); true — complete.</summary>
    private readonly Dictionary<DataItem, bool> _templateComplete = new(ReferenceEqualityComparer.Instance);

    /// <summary>⛔ THE ENTRIES WHOSE DESCRIPTION IS BEING COMPOSED: the subject of every TYPE and SAME AS clause between its
    /// first step and its last. Each expansion starts inside the one that needs its result, so an entry held here waits for the
    /// expansion that asks, whichever clauses led from one to the other. A SAME AS clause whose data-name-1 is such an entry, or
    /// holds one, is therefore part of that entry's own description (<see cref="ReportsCircle"/>); a copy made then would be a copy
    /// of half a description. The pending clause cannot be asked instead: it is marked expanded when its expansion
    /// starts.</summary>
    private readonly HashSet<DataItem> _composing = new(ReferenceEqualityComparer.Instance);

    /// <summary>Complete one TYPE DECLARATION as a declaration: its own chained TYPE clause
    /// (<c>01 TT TYPEDEF TYPE T.</c>), then every TYPE and SAME AS reference among its members, in source order,
    /// so the template a storage item copies is the whole description and no copy ever re-expands anything.
    /// Returns false when the declaration is still IN PROGRESS — the caller's TYPE clause is then part of this
    /// declaration's own description, directly or through another declaration, which is the recursion
    /// §2023:13.18.58.3 SR2 forbids. A GLOBAL declaration inherited from a containing program
    /// (the symbol table's inherited type-names, <c>TypeNames.InheritTypeDeclarations</c>) was completed by that program's own bind, which runs first.
    /// <para>§2023:13.18.58.3 SR1 — "If the subject of the entry is an elementary item, the STRONG phrase shall not be
    /// specified" — is asked HERE, after the chained TYPE clause has composed the subject: by
    /// §2023:13.18.57.4 GR1 <c>01 T TYPEDEF STRONG TYPE E.</c> over an elementary E is an elementary subject exactly as
    /// <c>01 T TYPEDEF STRONG PIC X(3).</c> is, and the check that ran at registration saw no PICTURE yet.</para></summary>
    internal bool ExpandTemplate(DataItem template)
    {
        if (!data.Symbols.Types.IsDeclaredTypeDeclaration(template)) return true;
        if (_templateComplete.TryGetValue(template, out bool complete)) return complete;
        _templateComplete[template] = false;
        // The declaration's own references, then its members' — the order ExpandTypesPass.Run gives every storage item
        // (TYPE, then SAME AS), by one walk over the declaration and its subtree. A SAME AS on the declaration itself
        // is a refused co-clause (§2023:13.16.3 SR12 lists no TYPEDEF) whose recovery keeps the role clause and the
        // reference, so it is expanded here as a legal one would be (§2023:13.18.49.4 GR1): the
        // references to the type then draw nothing further.
        foreach (var member in DataItem.SelfAndDescendantsOf(template).ToList())
        {
            if (member.TypeRefName is not null) ExpandType(member);
            if (member.SameAs is not null) ExpandSameAs(member);
        }
        if (template.TypedefStrong && template.IsElementary && !template.HasSubordinates)
        {
            using var _ = data.Edition.At(template);
            data.Edition.Error(DiagnosticCatalog.TypeDeclarationShape, $"TYPEDEF '{template.DisplayName}': an ELEMENTARY "
                + "type definition shall not be specified with the STRONG phrase (ISO " + data.Edition.Edition.CiteFrom2002("§2002:13.16.56.2 SR1", "§2023:13.18.58.3 SR1", y2014: "§2014:13.18.58.2 SR1") + "; " + data.Edition.Edition.CiteFrom2002("§2002:8.5.3", "§2023:8.5.3.1", y2014: "§2014:8.5.3") + ") — "
                + "" + data.Edition.Edition.CiteFrom2002("§2002:8.5.3.2", "§2023:8.5.3.3", y2014: "§2014:8.5.3.2") + " makes group items the only kind of item that may be strongly typed");
        }
        // §2023:13.18.55.4 GR1 is part of the declaration's description: its group-level SYNCHRONIZED clause is "instead"
        // the clause of its subordinate elementary items, which a TYPE subject copies even though §2023:13.18.57.4 GR1
        // excludes the declaration's own alignment (DataBinder.SynchronizedClause.cs).
        data.CompleteSynchronized(template);
        _templateComplete[template] = true;
        return true;
    }

    /// <summary>The composed subject a failed TYPE / SAME AS expansion leaves behind binds as a recovery item
    /// under the already-failed compile, so the §2023:13.16.3 SR8 PICTURE-required guard does not report the
    /// already-reported entry a second time as a picture-less leaf. The subject goes on the refusal ledger
    /// (<see cref="EditionContext.NoteEntryRefusalReported"/>): it declares none of the subordinates the clause would have copied, so
    /// a reference that qualifies one of them by its name is the refusal's cascade. Called only after the refusal is reported.</summary>
    private void AbandonComposition(DataItem subject)
    {
        if (subject.Children.Count == 0) subject.Pic ??= PicInfo.Recovery();
        data.Edition.NoteEntryRefusalReported(subject);
    }

    /// <summary>The refusal of a word written where a clause names a type-name (the TYPE clause, USAGE POINTER TO) and no type
    /// declaration visible to the entry has that name: "A type-name identifies a type declaration specified by a data description
    /// entry" (§2023:8.3.2.2.30). <paramref name="use"/> is the clause as the entry writes it, <paramref name="clauseRule"/> the
    /// clause's own citation.</summary>
    internal void ReportTypeNameUndefined(string use, string typeName, string clauseRule) =>
        data.Edition.Error(DiagnosticCatalog.TypeNameUndefined, $"{use}: "
            + (data.Symbols.Declared.TypeNameHiddenBy(typeName) is { } hider
                ? NameResolution.HidingClause(hider, typeName, "type-name", data.Edition.Edition) + " ("
                : "the type-name is not defined by any TYPEDEF entry (")
            + clauseRule + " / "
            + data.Edition.Edition.CiteFrom2002("§2002:13.16.56", "§2023:13.18.58", y2014: "§2014:13.18.58") + ")");

    /// <summary>Clone the referenced TYPEDEF template into <paramref name="item"/> (ISO §2023:13.18.57.4 GR1/GR2): an
    /// ELEMENTARY type copies its PICTURE onto the item (a leaf); a GROUP type clones each subordinate under the item
    /// (a group). The subject's OWN OCCURS (an array-of-type, §2023:13.16.3 SR14) and VALUE (GR3) are already on the item and
    /// preserved. The template is COMPLETED first (<see cref="ExpandTemplate"/>), and one still in progress is the
    /// recursive type declaration §2023:13.18.58.3 SR2 forbids (COBOL1530).</summary>
    internal void ExpandType(DataItem item)
    {
        string typeName = item.TypeRefName!;
        item.TypeRefName = null;   // mark expanded (idempotent)
        _composing.Add(item);
        try { ExpandTypeEntry(item, typeName); }
        finally { _composing.Remove(item); }
    }

    /// <summary>The body of <see cref="ExpandType"/>.</summary>
    private void ExpandTypeEntry(DataItem item, string typeName)
    {
        using var _ = data.Edition.At(item);
        string subject = item.DisplayName;
        // The clause as written names the declaration, in the element whose entry writes it (§2023:11.7.4 GR5): a
        // pending TypeRefName is the written one (a copy is made only of an expanded entry, CloneItem).
        if (data.Symbols.Types.TypeDeclarationOf(item, TypeNameCarried.TypeClause) is not { } template
            && !(data.Demand.BindLaterTypeDeclaration(item, typeName) && (template = data.Symbols.Types.TypeDeclarationOf(item, TypeNameCarried.TypeClause)) is not null))
        {
            ReportTypeNameUndefined($"TYPE '{typeName}' on '{subject}'", typeName,
                data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.55", "§2023:13.18.57", y2014: "§2014:13.18.57"));
            AbandonComposition(item);
            return;
        }
        // ⛔ A CHAINED OR NESTED TYPE DECLARATION IS COMPLETE BEFORE IT IS COPIED.
        // `01 T IS TYPEDEF PIC X(3). 01 TT IS TYPEDEF TYPE T. 01 F TYPE TT.` would copy an
        // UNEXPANDED TT and make F a synthesized one-character item. A declaration still IN
        // PROGRESS is the one whose own description holds this clause: §2023:13.18.58.3 SR2.
        if (!ExpandTemplate(template))
        {
            // COBOL-2002's TYPEDEF clause has no such syntax rule; its TYPE clause's GR1 has no result for a circular reference, and the
            // NOTE under it says so.
            const string selfReference = "a type declaration shall not directly or indirectly reference itself — ";
            const string rule = selfReference + "'The description of the subject of the entry, including its subordinate items, shall not "
                + "contain a TYPE clause that directly or indirectly references this type definition' ";
            data.Edition.Error(DiagnosticCatalog.TypeDeclarationSelfReference, $"TYPE '{typeName}' on '{subject}': " + data.Edition.Edition.CiteFrom2002(
                selfReference + "the effect of the TYPE clause 'is as though the data description identified by type-name-1 had been "
                    + "coded in place of the TYPE clause' (ISO §2002:13.16.55.3 GR1), and that rule 'prohibits direct or indirect "
                    + "circular reference' (its NOTE)",
                rule + "(ISO §2023:13.18.58.3 SR2)",
                y2014: rule + "(ISO §2014:13.18.58.2 SR2)"));
            AbandonComposition(item);
            return;
        }
        // ⛔ ONE STRENGTH, read through the ONE predicate. §2023:13.18.57.4 GR1 makes the clause's
        // effect "as though the data description identified by type-name-1 had been coded in place", so a
        // subject typed through `01 S2 TYPEDEF TYPE S.` (S STRONG) is described with `TYPE S` and is strongly
        // typed (§2023:8.5.3.1). Reading template.TypedefStrong (false for S2) for SR6 while the copy below
        // OR-ed S2's composed strength in would make one item strong for SR3's RENAMES ban and every strong-use
        // restriction yet escape SR6's level screen.
        bool strong = template.DeclaresStrongType;
        // Record the TYPE identity BEFORE cloning children (review DEVLOG 664 fix #5): the SR6 placement of a
        // nested strong reference walks THIS item's ancestor chain. TypeName also anchors the §2023:8.5.3 same-type
        // test (see DataItem.TypeAnchor).
        item.TypeName = typeName;
        item.TypeDeclaration = template;   // the declaration the one lookup resolved (DataItem.TypeDeclaration)
        item.StrongType = strong;
        // §2023:13.18.57.4 GR2d: a GROUP type's subject "is aligned as though it were a level 1 item" — so a bit
        // group typed after a same-level bit item starts at the first bit of a byte (§2023:8.5.1.6.3), not inside the
        // predecessor's byte. An ELEMENTARY type has no GR2, and its subject is placed by
        // §2023:8.5.1.6.3 exactly as written in place. Read by BitLayout.SharesByteWith, the one placement predicate.
        item.AlignedAsLevelOne = template.HasSubordinates;

        // An EXTERNAL type declaration's effect lands on its REFERENCES (ISO §2023:13.18.22; P10 Step 16 — the
        // former COBOL1534 stage is lifted): GR2 — a data description containing an external type shall be
        // at level-number 1; GR3 — such a record is itself EXTERNAL (marked here; CallBindExternalAndGlobal
        // re-bases it onto the run-unit ExternalStore cell exactly like an explicitly-EXTERNAL record).
        if (template.IsExternalTypedef) AcquireExternalFromType(item, subject, $"references EXTERNAL type '{typeName}'", $"TYPE '{typeName}'");
        // §2023:13.18.22.3 SR5: "When a record description is an external item, any associated type declaration that is
        // strongly typed shall also be external." ⛔ The predicate is "the record IS an external item" — its own EXTERNAL
        // clause, OR the record of an EXTERNAL file (§2023:13.18.22.4 GR4b), which carries no clause and is exactly the
        // case the rule's NOTE names ("a file is declared as external and the associated record descriptions have TYPE
        // clauses") — and "any associated type declaration" reaches a TYPE clause on a subordinate entry too, so it
        // is asked of the item's RECORD, not of the item alone. It is asked AFTER the copy below,
        // over every typed entry the composed subject holds: a member's own TYPE clause was expanded in its
        // declaration (ExpandTemplate) and is never re-expanded in a copy, so this site is the only one that sees
        // the record the copy lands in.
        // Before COBOL-2023 the rule is another one, about the CLAUSE (§2002:13.16.20.2 SR4, §2014:13.18.22.2 SR4: the EXTERNAL clause
        // "shall not be specified for ... a strongly-typed group item"): it reaches an entry that writes the clause and not the record
        // of an EXTERNAL file, whose data is external by §2002:13.16.20.3 GR2b and may be strongly typed.
        bool screenExternalRecord = !DataBinder.InTypeDeclaration(item)
            && (data.Edition.Edition.StrongTypeRuleReachesEveryExternalRecord ? item.HasExternalAttribute : item.Writes(DataClauseKind.External));
        // VCR 16, the STRENGTH half (§2023:13.16.3 SR13 ¶2; Annex E.2 item 10; the P13 review finding C9): "If the
        // CONSTANT RECORD clause is specified with the EXTERNAL clause, there shall also be a TYPE clause that
        // specifies a STRONGLY typed definition." The declaration-site check (BindEntry) can verify only TYPE
        // PRESENCE — strength is known HERE, where the template resolved. ≥2023 like its presence half (the
        // requirement is the 2023 flip; below 2023 a weak-TYPE external constant record was legal). The EXTERNAL clause may be
        // the type declaration's: the record is then "also external and subject to the same rules" (§2023:13.18.22.4 GR3).
        ScreenExternalConstantRecord(item, subject);

        // The restrictions TYPE shares with SAME AS, each through the one screen both clauses read. A TYPE
        // subject that breaks one is still composed (its compile has already failed); SAME AS abandons its copy.
        // §2023:13.18.57.3 SR7 (review fix #1) is version- AND strength-invariant: it applies to WEAK types too.
        RefusesLevel77(item, subject, template, typeName, CompositionClause.Type);
        ScreenSuperordinateRepresentation(item, subject, CompositionClause.Type);
        // §2023:13.18.57.3 SR6: strong typing always covers a WHOLE record, never a lone field in an ordinary group.
        if (strong) ScreenStrongPlacement(item, subject, $"references STRONG type '{typeName}'");
        // §2023:13.18.57.3 SR8, the TYPE arm of the one prohibition: the copy this clause makes lands
        // in the file section but is pruned from ConformanceForest, and the declaration it copies is a legal
        // working-storage entry, so §2023:13.18.60.3 SR15's direct-USAGE screen (COBOL1725) never meets it — the
        // route is screened HERE, where it is expanded. The template is complete (ExpandTemplate above), so an object
        // reference one TYPE level deeper is seen too.
        RefusesObjectReferenceInFileSection(item, subject, template, typeName, CompositionClause.Type);

        // Clone the template's structure in (children / the entry description / the type's root-level 88s)
        // AFTER the flags above. The entry-description copy (§2023:13.18.58.4 GR3 — "all other data description
        // clauses ... are assumed by data defined using the type-name") shares DescriptionCopier with the
        // SAME AS expansion; scope TypeSubject — §2023:13.18.57.4 GR1 EXCLUDES alignment (contrast §2023:13.18.49.4 GR1,
        // which copies it). The subject's own VALUE wins (§2023:13.18.57.4 GR3 — RawValue ??=).
        if (template.HasSubordinates)
            foreach (var child in template.Children)
                item.AddMember(CloneItem(child, item));
        CopyComposedDescription(template, item, DescriptionReceiver.TypeSubject, $"TYPE '{typeName}'");
        if (screenExternalRecord) ScreenExternalRecordTypes(item);
        // §2023:13.18.57.4 GR3 — "If a VALUE clause is specified in the data description of the subject of the entry,
        // the content of the literal associated with that VALUE clause is used for the initial value associated
        // with the subject of the entry", and the subject IS the composed item, so its OWN literal answers to the
        // §2023:13.18.63.3 literal screen against the COMPOSED description — the template's PICTURE, written or
        // SR9-implied. BindEntry could not ask it: the entry had no PICTURE until this copy, so
        // `01 W TYPE U VALUE "QRSTUV".` over a two-character U, and `01 M TYPE N VALUE 12345.` over a PIC 9(3)
        // N, compiled clean and stored a truncated value. A COPIED value (ValueCopiedFrom) is the template's, which
        // its own entry already answered for; a GROUP subject's own VALUE is the group-value screen's
        // (CheckGroupValueDeclarations), which reads the composed forest already.
        // Below COBOL-2002 the TYPE clause is its gate's alone (kb/Work PB7430), so GR3 does not compose the subject's literal
        // with a description the edition cannot give it.
        if (item.ValueCopiedFrom is null && item.Pic is { } composedPic && !composedPic.IsRecovery
            && !data.Edition.GateRefuses(WiseOwl.Cobol.Editions.Constructs.TypeClause2002))
        {
            string valueWhere = $"data item '{subject}'";
            // §2023:13.16.3 SR10 — "The VALUE clause shall not be specified for data items of class index, message-tag, object, or
            // pointer": the class is the type declaration's, whose USAGE clause the TYPE clause codes in place.
            if (item.OwnUsage is { } composedUsage && UsageFamilies.AdmitsNoValueLiteral(composedUsage)
                && item.Writes(DataClauseKind.Value))
            {
                data.Edition.Error(DiagnosticCatalog.ValueOnNonLiteralUsage, $"{valueWhere}: the VALUE clause shall not be specified with "
                    + $"USAGE {UsageFamilies.UsageWord(composedUsage)}, the usage of its type '{typeName}' ({UsageFamilies.NoValueClauseRule(composedUsage, data.Edition.Edition)}; "
                    + data.Edition.Edition.CiteFrom2002("§2002:13.16.55.3 GR1", "§2023:13.18.57.4 GR1", y2014: "§2014:13.18.57.3 GR1") + ")");
                item.RawValue = null;
                item.TableValues = null;
            }
            if (item.RawValue is { } ownValue)
                item.RawValue = data.ValueLiterals.ScreenValueLiteral(composedPic, ownValue, valueWhere,
                    ValueSubject.ForElementary(composedPic, item.IsDynamicLength, item.IsAnyLength,
                        item.PicIsValueImplied));
            data.ValueLiterals.ScreenTableValueLiterals(item, valueWhere);
        }
        CloneConditions(template, item);   // the type's ROOT-level 88s (GR1; D17 inc 3)
        foreach (var ren in template.Renames66) CloneRenamesOnto(item, ren);   // and its RENAMES clauses (GR1)
    }

    /// <summary>ISO §2023:13.18.57.3 SR6's placement — "the subject of the entry shall be specified only with level
    /// number 1 or be subordinate to a type declaration that includes the STRONG phrase" — for a subject typed by
    /// a STRONG declaration. The enclosing strong group is either a strongly-typed item (a storage subject or a
    /// copy of one) or, while a declaration is completed (<see cref="ExpandTemplate"/>), the STRONG type
    /// declaration itself: both answer through <see cref="StrongTypeModel.DeclaredStrong"/>.</summary>
    private static bool StrongPlacementAdmitted(DataItem subject)
    {
        if (subject.Level == 1) return true;
        for (var p = subject.Parent; p is not null; p = p.Parent)
            if (StrongTypeModel.DeclaredStrong(p)) return true;
        return false;
    }

    /// <summary>A clause that composes its subject from another description, "as though the data description identified by
    /// type-name-1 [data-name-1] had been coded in place" (§2023:13.18.57.4 GR1 TYPE; §2023:13.18.49.4 GR1 SAME AS), with the
    /// code and rule each restriction the two clauses share is reported under. Each clause states the
    /// same restriction under its own number; one screen per restriction reads this row, so neither arm can omit one.
    /// </summary>
    private sealed record CompositionClause(string Keyword, string SourceNoun,
        DiagnosticDescriptor SuperordinateCode, string SuperordinateRule,
        DiagnosticDescriptor Level77Code, string Level77Rule,
        DiagnosticDescriptor ObjectReferenceCode, Func<EditionInfo, string> ObjectReferenceRule)
    {
        internal static readonly CompositionClause Type = new("TYPE", "type",
            DiagnosticCatalog.TypeSuperordinateUsageClause, "§2023:13.18.57.3 SR5",
            DiagnosticCatalog.TypeLevel77NotElementary, "§2023:13.18.57.3 SR7",
            DiagnosticCatalog.TypeObjectReferenceFileSection,
            edition => edition.CiteRuleFrom2002("§2002:13.16.55.2 SR8", "§2023:13.18.57.3 SR8", y2014: "§2014:13.18.57.2 SR8"));

        internal static readonly CompositionClause SameAs = new("SAME AS", "data-name-1",
            DiagnosticCatalog.SameAsEntryRule, "§2023:13.18.49.3 SR9",
            DiagnosticCatalog.SameAsEntryRule, "§2023:13.18.49.3 SR8",
            DiagnosticCatalog.SameAsReferencedEntry, _ => EditionInfo.Designated("§2023:13.18.49.3 SR6"));
    }

    /// <summary>§2023:13.18.57.3 SR5 / §2023:13.18.49.3 SR9: "No group item to which the subject of the entry is subordinate
    /// shall contain a GROUP-USAGE, SIGN, or USAGE clause" — any of the three would override the composed description's
    /// representation. The set is the ONE predicate <see cref="SuperordinateWithRepresentationClause"/>.</summary>
    private void ScreenSuperordinateRepresentation(DataItem item, string subject, CompositionClause clause)
    {
        if (SuperordinateWithRepresentationClause(item) is { } group)
            data.Edition.Error(clause.SuperordinateCode, $"'{subject}': a group item to which a {clause.Keyword} entry is subordinate "
                + $"shall not contain a GROUP-USAGE, SIGN, or USAGE clause — '{group.DisplayName}' does ({EditionInfo.Designated(clause.SuperordinateRule)})");
    }

    /// <summary>§2023:13.18.57.3 SR7 / §2023:13.18.49.3 SR8: a level-77 subject requires an ELEMENTARY source — a level-77 item is
    /// an independent elementary item (§2023:13.18.38). True when it refused the entry.</summary>
    private bool RefusesLevel77(DataItem item, string subject, DataItem source, string sourceName, CompositionClause clause)
    {
        if (item.Level != 77 || !source.HasSubordinates) return false;
        data.Edition.Error(clause.Level77Code, $"'{subject}': a level-77 item referencing {clause.Keyword} '{sourceName}' requires an "
            + $"elementary {clause.SourceNoun} — a level-77 item is an independent elementary item ({EditionInfo.Designated(clause.Level77Rule)})");
        return true;
    }

    /// <summary>§2023:13.18.57.3 SR8 / §2023:13.18.49.3 SR6: in the file section, the source's description (its subordinates
    /// included) shall not contain a USAGE OBJECT REFERENCE data item. True when it refused the entry.</summary>
    private bool RefusesObjectReferenceInFileSection(DataItem item, string subject, DataItem source, string sourceName, CompositionClause clause)
    {
        if (!item.IsInFileSectionRecord || !HasObjectReferenceLeaf(source)) return false;
        data.Edition.Error(clause.ObjectReferenceCode, $"'{subject}': a {clause.Keyword} clause in the file section shall not reference "
            + $"'{sourceName}', whose description contains a USAGE OBJECT REFERENCE data item ({clause.ObjectReferenceRule(data.Edition.Edition)})");
        return true;
    }

    /// <summary>§2023:13.18.22.4 GR2/GR3 for a subject whose composed description names an EXTERNAL type declaration (a TYPE
    /// clause naming one, or a SAME AS copy of an item that took one): the subject shall be at level-number 1, and is then
    /// itself external: a record, or a type declaration in its turn, since the TYPE clause codes the referenced description in place
    /// (§2023:13.18.57.4 GR1) and EXTERNAL is not among the clauses it leaves out. <paramref name="how"/> says how the subject reached
    /// the external type, <paramref name="via"/> names the clause that brought it.</summary>
    private void AcquireExternalFromType(DataItem item, string subject, string how, string via)
    {
        if (data.Edition.GateRefuses(Constructs.ExternalTypeDeclaration2023)) return;   // below COBOL-2023 the declaration's introduction gate is the one report
        if (item.Level != 1)
        {
            data.Edition.Error(DiagnosticCatalog.ExternalTypeRule, $"'{subject}' {how}: a data description containing an external "
                + "type declaration shall be at level-number 1 (ISO §2023:13.18.22.4 GR2)");
            return;
        }
        if (RefusesComposedExternal(item, subject, via)) return;
        if (item.IsTypedef) item.IsExternalTypedef = true;
        else item.ExternalFromType = true;
    }

    /// <summary>§2023:13.16.3 SR13's second paragraph: "If the CONSTANT RECORD clause is specified with the EXTERNAL clause, there shall
    /// also be a TYPE clause that specifies a strongly typed definition", asked of the entry its TYPE or SAME AS clause has composed,
    /// where the strength is known. An entry that has neither clause is <c>BindEntry</c>'s. The requirement is COBOL-2023's (Annex E.2
    /// item 10).</summary>
    private void ScreenExternalConstantRecord(DataItem item, string subject)
    {
        if (!item.IsConstantRecord || !item.IsDescribedExternal || item.StrongType || !data.Edition.Edition.ExternalConstantRecordNeedsStrongType) return;
        data.Edition.Error(DiagnosticCatalog.ConstantRecordRule, $"'{subject}': a CONSTANT RECORD clause specified "
            + "with the EXTERNAL clause requires a TYPE clause naming a STRONGLY typed definition — "
            + (item.TypeName is { } typeName ? $"'{typeName}' is a weak (non-STRONG) typedef" : "the copied description has no TYPE clause")
            + " (ISO §2023:13.16.3 SR13 ¶2; Annex E.2 item 10)");
    }

    /// <summary>The placement screen of the EXTERNAL clause an external type declaration brings into <paramref name="item"/>: the
    /// record is "external and subject to the same rules" (§2023:13.18.22.4 GR3), which are the EXTERNAL rows of
    /// <see cref="ClausePlacementRules.Rules"/>, asked as a written clause is and reported under their code. True when it reported;
    /// the entry then binds as ordinary storage, as one whose written EXTERNAL was refused does.
    /// <para>The record of an EXTERNAL file is no fault of residence: "When a record description is an external item, any associated
    /// type declaration that is strongly typed shall also be external", whose NOTE names that record (§2023:13.18.22.3 SR5). The record
    /// of any other file, and every local-storage and linkage record, is "always internal" (§2023:8.6.3).</para></summary>
    private bool RefusesComposedExternal(DataItem item, string subject, string via)
    {
        var present = DataClauseKind.External | DataClauseKind.Type
            | (item.IsTypedef ? DataClauseKind.Typedef : DataClauseKind.None)
            | (item.IsBased ? DataClauseKind.Based : DataClauseKind.None);
        foreach (var rule in ClausePlacementRules.Rules.Where(r => (r.Clauses & DataClauseKind.External) != 0))
        {
            if (rule.Kind is ClausePlacementKind.Residence && item.RecordOfFile is { IsExternal: true }) continue;
            if (rule.Fault(present, item.Level, item.CobolName is null, item.Section) is not { } why) continue;
            data.Edition.Error(rule.Code, $"'{subject}': {via} brings an EXTERNAL clause into this entry — a record described with an external "
                + $"type declaration is \"also external and subject to the same rules\" (ISO §2023:13.18.22.4 GR3) — but {why}. "
                + $"\"{rule.SentenceIn(data.Edition.Edition)}\" ({EditionInfo.Designated(rule.RuleIn(data.Edition.Edition))})");
            return true;
        }
        return false;
    }

    /// <summary>§2023:13.18.57.3 SR6 for a subject composed with a STRONG type identity: "the subject of the entry shall be
    /// specified only with level number 1 or be subordinate to a type declaration that includes the STRONG phrase",
    /// through the ONE placement predicate <see cref="StrongPlacementAdmitted"/>.</summary>
    private void ScreenStrongPlacement(DataItem item, string subject, string how)
    {
        if (!StrongPlacementAdmitted(item))
            data.Edition.Error(DiagnosticCatalog.StrongTypeLevelRule, $"'{subject}' {how}: a strongly-typed item shall be specified only "
                + "with level-number 1 or be subordinate to a type declaration that includes the STRONG phrase (" + data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.55.2 SR6", "§2023:13.18.57.3 SR6", y2014: "§2014:13.18.57.2 SR6") + ")");
    }

    /// <summary>The composition's copy of the source's entry description (<see cref="DataBinder.CopyClauseDescription"/>) and the screen
    /// a BASED clause the copy brought in owes (<see cref="ScreenComposedBased"/>); <paramref name="via"/> names the clause. A validation clause
    /// both the subject and the source write is the clause twice in the composed entry, which the general format has once (§2023:13.16.2):
    /// §2023:13.18.57.4 GR3 and GR4 let the subject's own win for VALUE and BASED alone.</summary>
    private void CopyComposedDescription(DataItem source, DataItem item, DescriptionReceiver receiver, string via)
    {
        bool wroteBased = item.IsBased;
        if (item.Validation is { } own && source.Validation is { } copied && own.ConflictWith(copied) is { } twice)
        {
            using var _ = data.Edition.At(twice);
            UnrepeatedElements.AtMostOnce(data.Edition, 2, $"'{item.DisplayName}': {via} codes a description in this entry that has the same clause",
                $"the clause '{WrittenSource.Of(twice)}'",
                data.Edition.Edition.CiteRuleFrom2002("§2002:13.14.1", "§2023:13.16.2", y2014: "§2014:13.16.1"), orderFree: true);
        }
        data.CopyClauseDescription(source, item, receiver);
        if (!wroteBased && item.IsBased) ScreenComposedBased(item, via);
    }

    /// <summary>ISO §2023:13.18.22.3 SR5 over a composed subject in a record that is an external item: "When a record
    /// description is an external item, any associated type declaration that is strongly typed shall also be
    /// external." Every TYPE-clause entry the subject now holds — itself and each typed member its copy brought
    /// in — names an associated type declaration. COBOL-2002 and COBOL-2014 forbid the EXTERNAL clause for a strongly-typed group item
    /// whatever its type declaration says (§2002:13.16.20.2 SR4, §2014:13.18.22.2 SR4), and only an entry that writes the clause
    /// reaches here at those editions.</summary>
    private void ScreenExternalRecordTypes(DataItem subject)
    {
        foreach (var typed in DataItem.DescendantsOf(subject).Prepend(subject))
        {
            if (typed.TypeName is not { } tn || !ReferenceEquals(StrongTypeModel.TypeAnchor(typed), typed)
                || data.Symbols.Types.TypeDeclarationOf(typed, TypeNameCarried.Typed) is not { } decl || !decl.DeclaresStrongType || decl.IsExternalTypedef)
                continue;
            using var _ = data.Edition.At(typed);
            string stronglyTyped = $"'{typed.DisplayName}' is strongly typed (STRONG type '{tn}'), and the EXTERNAL clause shall not be "
                + "specified for a strongly-typed group item (ISO ";
            data.Edition.Error(DiagnosticCatalog.ExternalTypeRule, data.Edition.Edition.CiteFrom2002(
                stronglyTyped + "§2002:13.16.20.2 SR4)",
                $"'{typed.DisplayName}': a record that is "
                    + "an external item (its own EXTERNAL clause, or the record of an EXTERNAL file) is described with "
                    + $"STRONG type '{tn}', which requires that type declaration to be external too "
                    + "(ISO §2023:13.18.22.3 SR5, §2023:13.18.22.4 GR4b)",
                y2014: stronglyTyped + "§2014:13.18.22.2 SR4)"));
        }
    }

    /// <summary>The nearest group SUPERORDINATE to <paramref name="subject"/> whose entry contains a GROUP-USAGE,
    /// SIGN, or USAGE clause, or null. ⛔ ONE PREDICATE FOR ONE SET: §2023:13.18.49.3 SR9 (SAME AS) and §2023:13.18.57.3 SR5
    /// (TYPE) each name exactly these three clauses, and the two ancestor walks that screened them each tested
    /// two, so GROUP-USAGE — the clause both diagnostics already named — was screened by neither.
    /// <para>It reads <see cref="DataItem.GroupUsage"/>, which at <c>ExpandTypes</c> — the FIRST bind pass, and
    /// the only caller — holds only a WRITTEN (or description-copied) clause: the §2023:13.16.4 GR1/GR2 implication
    /// onto subordinate groups is applied later by the usage-inheritance walk, and an implied value can only
    /// come from an ancestor that wrote the clause, which this walk reaches anyway. So the answer is the rule's
    /// "contain a GROUP-USAGE clause" in either order of passes.</para></summary>
    private static DataItem? SuperordinateWithRepresentationClause(DataItem subject)
    {
        for (var p = subject.Parent; p is not null; p = p.Parent)
            if (p.GroupUsage is not GroupUsage.None || p.OwnSign is not null || p.OwnUsage is not null)
                return p;
        return null;
    }

    /// <summary>The clause-placement table's §2023:13.16.3 SR16 row — the BASED clause's residence (level 1 or 77; the
    /// linkage, working-storage or local-storage section), the one statement both arms ask: a WRITTEN BASED
    /// clause through <c>ScreenClausePlacement</c>, a composed one through <see cref="ScreenComposedBased"/>.</summary>
    private static readonly ClausePlacementRule BasedResidence = ClausePlacementRules.Rules.Single(r =>
        r.Kind is ClausePlacementKind.Residence && r.Clauses == DataClauseKind.Based);

    /// <summary>The placement screen for a BASED clause a TYPE or SAME AS clause COMPOSED into
    /// <paramref name="subject"/>. §2023:13.18.57.4 GR1 and §2023:13.18.49.4 GR1 make the clause's effect
    /// "as though the data description identified by type-name-1 [data-name-1] had been coded in place", and
    /// neither excludes BASED, so the composed entry is held to the rules a written BASED clause is: §2023:13.16.3 SR16
    /// (level 1 or 77, in the linkage, working-storage or local-storage section — <see cref="BasedResidence"/>),
    /// SR5 ("The EXTERNAL clause shall not be specified in the same data description entry as
    /// the REDEFINES or BASED clause"), SR13 (BASED "shall not be specified in the same data description entry
    /// with the CONSTANT RECORD clause") and SR21 a) ("The PROPERTY clause shall not be specified in the same data
    /// description entry as: a) a BASED clause" — §2023:13.18.57.4 GR1 lists no PROPERTY exclusion and
    /// §2023:13.16.3 SR14 admits PROPERTY beside TYPE, so `01 P TYPE T PROPERTY.` over a BASED type is this case).
    /// §2023:13.16.3 SR3's REDEFINES arm cannot arise — SR12 and SR14 already refuse REDEFINES beside SAME AS and TYPE.
    /// The formal-parameter ban (§2023:14.2.2 SR1) and the class-object rule (§2023:13.18.5.3 SR1) read
    /// <see cref="DataItem.IsBased"/> in later passes and so judge the composed entry without help. A violation
    /// reports once and clears the flag, so the entry binds as ordinary storage under an already-failed compile —
    /// the written arm's discipline.</summary>
    private void ScreenComposedBased(DataItem subject, string via)
    {
        string? rule =
            BasedResidence.ResidenceFault(subject.Level, subject.Section, isTypeDeclaration: false) is { } why
                ? $"{why}: \"{BasedResidence.SentenceIn(data.Edition.Edition)}\" ({EditionInfo.Designated(BasedResidence.RuleIn(data.Edition.Edition))})"
            : subject.Property is not null
                ? "the PROPERTY clause shall not be specified in the same data description entry as a BASED clause "
                  + $"({data.Edition.Edition.CiteRuleFrom2002("§2002:13.14.2 SR19a", "§2023:13.16.3 SR21a", y2014: "§2014:13.16.2 SR21a")})"
            : subject.Writes(DataClauseKind.External)
                ? "the EXTERNAL clause shall not be specified in the same data description entry as the BASED "
                  + $"clause ({data.Edition.Edition.CiteRuleFrom2002("§2002:13.14.2 SR5", "§2023:13.16.3 SR5", y2014: "§2014:13.16.2 SR5")})"
            : subject.IsConstantRecord
                ? "the BASED clause shall not be specified in the same data description entry with the CONSTANT "
                  + $"RECORD clause ({data.Edition.Edition.CiteRuleFrom2014("§2014:13.16.2 SR13", "§2023:13.16.3 SR13")})"
            : null;
        if (rule is null) return;
        data.Edition.Error(DiagnosticCatalog.ComposedBasedPlacement, $"'{subject.DisplayName}': {via} brings "
            + "a BASED clause into this entry — the effect is as though the referenced description had been coded "
            + $"in place ({data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.55.3 GR1", "§2023:13.18.57.4 GR1", y2014: "§2014:13.18.57.3 GR1")} / "
            + $"{data.Edition.Edition.CiteFrom2002("§2002:13.16.47.3 GR1", "§2023:13.18.49.4 GR1", y2014: "§2014:13.18.49.3 GR1")}) — but {rule}");
        subject.IsBased = false;
    }

    /// <summary>Deep-clone one template node under <paramref name="newParent"/> (generalizes the flat OO compiler-temp
    /// clone, <c>CompilerTemps.Create</c>): a FRESH <see cref="DataItem.Uid"/> (StructName/ProfileName ride on it, so a
    /// shared Uid would collide the clone's emitted type/profile with the template's), the immutable
    /// <see cref="DataItem.Pic"/> shared, the description fields copied, the <see cref="DataItem.ClrName"/> re-uniquified
    /// in the NEW scope, and — unlike the template — REGISTERED (clones ARE referenceable) unless the copy lands
    /// inside a type declaration (<see cref="DataBinder.InTypeDeclaration"/>), whose members stay off the name index.
    /// ⛔ THE SOURCE IS COMPLETE: a template was completed by <see cref="ExpandTemplate"/> and a SAME AS target's
    /// subtree by <see cref="ExpandSameAs"/> before either is copied, so a source never carries a pending TYPE or
    /// SAME AS reference and a copy never re-expands one — re-expanding per copy is what made cycle detection
    /// depend on which entry was expanded first. <paramref name="levelDelta"/>
    /// renumbers the cloned subtree's level-numbers relative to the new subject (ISO §2023:13.18.49.4 GR2b — SAME AS
    /// splices a level-1 description under an arbitrary-level subject, and the adjusted levels may exceed 49,
    /// GR2c; TYPE expansion passes 0 — its templates clone level-verbatim, byte-stable).
    ///
    /// <para>No clause is listed here. The clauses go through the one <see cref="DescriptionCopier"/>, for a
    /// <see cref="DescriptionReceiver.Member"/>; the name, the position and OCCURS through its
    /// <see cref="DescriptionCopier.NewMember"/>; REDEFINES and the INDEXED BY names, which are structure of the copy
    /// (<see cref="ClauseCarry.Composed"/>), are given below.</para></summary>
    private DataItem CloneItem(DataItem src, DataItem newParent, int levelDelta = 0)
    {
        System.Diagnostics.Debug.Assert(src.TypeRefName is null && src.SameAs is null,
            $"CloneItem: '{src.DisplayName}' still carries a pending TYPE / SAME AS reference — its description was copied before it was complete");
        var clone = DescriptionCopier.NewMember(src, src.Level + levelDelta);
        // Every data description CLAUSE of the member's own entry — §2023:13.18.58.4 GR1 ("the subordinate entries
        // are part of the type") / §2023:13.18.49.4 GR2a ("the same names, DESCRIPTIONS, and hierarchy").
        data.CopyClauseDescription(src, clone, DescriptionReceiver.Member);
        clone.RedefinesTargetName = src.RedefinesTargetName;   // a member's REDEFINES is part of the type
        clone.ClonedFrom = src;                                // §2023:8.4.2.2.1 SR4: the definition this copy reproduces
        clone.Uid = data.TakeUid();
        clone.Parent = newParent;
        data.Symbols.DataNames.EnterDataItem(clone);   // a copy is an entry of its own, on the line of the entry that wrote the clause
        // The member's INDEXED BY names are part of the type (§2023:13.18.58.4 GR1). RegisterName re-declares them on
        // THIS clone with its own cells, so a type referenced twice yields two tables whose indexes are both named
        // IX — referenced as IX OF A / IX OF B (§2023:8.4.2.2.3 SR6). The former COBOL1531 stage refused the second
        // reference only because the two shared one spelling-keyed cell; it is retired.
        clone.IndexNames.AddRange(src.IndexNames);
        clone.IndexNamesWritten.AddRange(src.IndexNamesWritten);
        if (!DataBinder.InTypeDeclaration(newParent)) data.RegisterName(clone);
        CloneConditions(src, clone);   // §2023:13.18.58.4 GR1 — the 88s are part of the type (D17 inc 3)
        // …and so are the RENAMES clauses a nested TYPE clause brought onto the member when its declaration was
        // completed (`05 P TYPE U.` over a U with `66 XY RENAMES X THRU Y.`), which the copy
        // reproduces rather than re-expanding the member's TYPE clause. After the children, whose C# names the
        // alias's own name is made unique against.
        foreach (var child in src.Children)
            clone.AddMember(CloneItem(child, clone, levelDelta));
        foreach (var ren in src.Renames66) CloneRenamesOnto(clone, ren);
        return clone;
    }

    /// <summary>Clone one level-88 condition-name from a TYPEDEF template item onto its <paramref name="target"/> clone
    /// (ISO §2023:13.18.58.4 GR1 — the condition-names are part of the type): the clone's Parent is the target, its whole
    /// Format-3 state is copied by <see cref="Condition88.CopyOnto"/>, and — unlike the template's copy — it IS
    /// registered in the global by-name index (a clone's condition-names ARE referenceable). D17 inc 3.
    /// <para>⛔ THE FIELD LIST LIVES ON THE MODEL, NOT HERE. This method copies more than the VALUE set:
    /// a clone that took only that would silently lose the <c>IN alphabet-name-1</c> phrase — §2023:14.7.8 GR2's sequence
    /// would fall back to the program default and every THRU range the clone tested would answer differently from the
    /// template's. One copier next to the state, with a drift test, is what stops the next added field from
    /// repeating it.</para></summary>
    private Condition88 CloneConditionOnto(DataItem target, Condition88 src)
    {
        var c = src.CopyOnto(target);
        target.Own88s.Add(c);
        data.Symbols.ConditionNames.EnterConditionName(c);
        if (DataBinder.InTypeDeclaration(target)) return c;   // a declaration's condition-names stay off the index (§2023:13.18.58.4 GR1)
        data.RegisterCondition(c);
        return c;
    }

    /// <summary>Every level-88 entry of <paramref name="source"/> onto <paramref name="target"/>, whose description the caller has copied: the
    /// condition-names (<see cref="CloneConditionOnto"/>), and the content-validation entries (§2023:13.16.2 format 4), which the copied item's
    /// VALIDATE stage three reads. An entry that writes a condition-name is one level-88 in both lists, as at its declaration; one that writes none
    /// names nothing and is only the target's own copy of the value set.</summary>
    private void CloneConditions(DataItem source, DataItem target)
    {
        var copies = new Dictionary<Condition88, Condition88>(ReferenceEqualityComparer.Instance);
        foreach (var condition in source.Own88s) copies[condition] = CloneConditionOnto(target, condition);
        foreach (var entry in source.Validation?.ContentEntries ?? [])
            target.Validation!.ContentEntries.Add(entry with
                { Values = copies.TryGetValue(entry.Values, out var named) ? named : entry.Values.CopyOnto(target) });
    }

    /// <summary>Expand one <c>SAME AS data-name-1</c> reference (ISO §2023:13.18.49): resolve data-name-1 as an
    /// ordinary (optionally OF/IN-qualified) data-name, enforce the §2023:13.18.49.3 syntax rules, then copy its
    /// data description onto <paramref name="item"/> — the subject "as though the data description identified
    /// by data-name-1 had been coded in place of the SAME AS clause" (GR1), via the ONE
    /// <see cref="DescriptionCopier"/> and <see cref="CloneItem"/> machinery TYPE expansion uses
    /// (feedback_one_mechanism_per_job; SAME AS is structurally the TYPE expansion with a DATA-NAME source).
    /// Excluded from the copy per GR1: data-name-1's level-number, name, CONSTANT RECORD, EXTERNAL, GLOBAL,
    /// REDEFINES, and SELECT WHEN (not modeled). Subordinate levels renumber relative to the subject (GR2b/c —
    /// the <see cref="CloneItem"/> levelDelta).</summary>
    internal void ExpandSameAs(DataItem item)
    {
        if (item.SameAs is null) return;   // already expanded through a chain hop (idempotent — the TypeRefName pattern)
        _composing.Add(item);
        try
        {
            int errorsBefore = data.Edition.ErrorsRecorded;
            if (!ExpandSameAsEntry(item) && data.Edition.ErrorsRecorded > errorsBefore) AbandonComposition(item);
        }
        finally
        {
            _composing.Remove(item);
        }
    }

    /// <summary>⛔ A CIRCLE THROUGH A SAME AS CLAUSE, AS ONE ORDER-INDEPENDENT TEST: data-name-1 (<paramref name="target"/>) is, or
    /// holds, an entry whose own description waits for <paramref name="item"/>'s (<see cref="_composing"/>), whichever entry of the
    /// circle the program or the forest walk reached first. True when it reported.
    /// <para>A circle of SAME AS clauses alone is §2023:13.18.49.3 SR3's: "Neither the description of data-name-1 nor the description of
    /// any data items subordinate to the subject of the entry shall directly or indirectly contain a SAME AS clause that references
    /// the subject of the entry or any group item to which this entry is subordinate." One that a TYPE clause closes, because the
    /// entry lies in the type declaration that clause names, breaks a rule from each clause's side: §2023:13.18.49.3 SR4, "The
    /// description of data-name-1, including its subordinate data items, shall not contain a TYPE clause that references the record to
    /// which this entry is subordinate", and §2023:13.18.57.3 SR1, "The description of any data item subordinate to type-name-1 shall not
    /// contain a SAME AS clause that references the subject of this entry or any group item to which this entry is
    /// subordinate."</para></summary>
    private bool ReportsCircle(DataItem item, string subject, DataItem target, string targetName)
    {
        if (!_composing.Any(e => IsSelfOrAncestor(target, e))) return false;
        // The record of an entry in a type declaration is the declaration, which its own members cannot name (§2023:13.18.58.4 GR1): the
        // way from data-name-1 back to it is a TYPE clause.
        if (item.Root is { IsTypedef: true } declaration && !ReferenceEquals(target.Root, declaration))
            ReportTypeCircle(subject, targetName, declaration.DisplayName);
        else
            data.Edition.Error(DiagnosticCatalog.SameAsCycle, $"'{subject}': SAME AS '{targetName}' references the "
                + "subject of the entry or a group item to which it is subordinate, directly or through a SAME AS "
                + "clause in the description of data-name-1 (ISO " + data.Edition.Edition.CiteFrom2002("§2002:13.16.47.2 SR3", "§2023:13.18.49.3 SR3", y2014: "§2014:13.18.49.2 SR3") + ")");
        return true;
    }

    /// <summary>The report of a circle a TYPE clause closes (<see cref="ReportsCircle"/>).</summary>
    private void ReportTypeCircle(string subject, string targetName, string typeName) =>
        data.Edition.Error(DiagnosticCatalog.SameAsCycle, $"'{subject}': SAME AS '{targetName}' references an "
            + $"entry whose description holds TYPE '{typeName}', a type declaration whose own description "
            + "contains this SAME AS clause (" + data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.47.2 SR4; §2002:13.16.55.2 SR1", "§2023:13.18.49.3 SR4; §2023:13.18.57.3 SR1", y2014: "§2014:13.18.49.2 SR4; §2014:13.18.57.2 SR1") + ")");

    /// <summary>The body of <see cref="ExpandSameAs"/>; false when the entry was refused and nothing was copied.</summary>
    private bool ExpandSameAsEntry(DataItem item)
    {
        using var _ = data.Edition.At(item);
        var operand = item.SameAs!.Value;
        var written = item.Written?.Get<WrittenSameAsClause>()?.DataName1;
        item.SameAs = null;
        // An operand the capture refused (a special register, a reference-modifier, a subscript the edition's own rule refuses)
        // was reported there, before this expansion counted errors; one fault, one verdict: the subject copies nothing and binds as
        // the recovery item every other refused composition leaves (kb/Work PB7617: it drew a second, unrelated COBOL0881).
        if (data.State.Clauses.RefusedClauseOperands.Contains(operand.Name))
        {
            AbandonComposition(item);
            return false;
        }
        string targetName = operand.Name;
        string subject = item.DisplayName;

        // §2023:13.18.49.3 SR2: the entry shall not be immediately followed by a subordinate data description entry
        // or level-88 entry — the copied description IS the subject's whole shape.
        if (item.Children.Count > 0 || item.Own88s.Count > 0 || item.Validation is { ContentEntries.Count: > 0 })
        {
            data.Edition.Error(DiagnosticCatalog.SameAsEntryRule, $"'{subject}': a data description entry that "
                + "specifies the SAME AS clause shall not be immediately followed by a subordinate data "
                + "description entry or level 88 entry (" + data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.47.2 SR2", "§2023:13.18.49.3 SR2", y2014: "§2014:13.18.49.2 SR2") + ")");
            return false;
        }
        // §2023:13.18.49.3 SR9: "A group item to which the subject of the entry is subordinate shall not contain a
        // GROUP-USAGE, SIGN, or USAGE clause" — the TYPE clause's §2023:13.18.57.3 SR5 twin (1538), through the ONE
        // predicate both read (a walk that tests SIGN and USAGE only lets
        // `01 OUTER GROUP-USAGE NATIONAL. 02 INNER SAME AS S.` compile clean). Reported once; expansion
        // continues under the already-failed compile.
        ScreenSuperordinateRepresentation(item, subject, CompositionClause.SameAs);

        // Resolve data-name-1: an ordinary data-name reference (qualification narrows by ancestor names); its COBOL-2002
        // subscripts are screened against the target below (SR1, SubscriptedClauseOperand.SameAs). TYPEDEF template members
        // are OFF ByName (§2023:13.18.58.4 GR1), so a type declaration's insides are unreachable here by design.
        // ⛔ Through the ONE §2023:8.4.2.2 resolver and the ONE ambiguity verdict: a private
        // qualifier matcher would know nothing of the file-name qualifier (§2023:8.4.2.2.2 Format 1's
        // file-report-qualifier), and its ambiguity sentence would cite §2023:8.4.3.2, a clause about something else.
        // §2023:8.4.2.2.1 SR5's implicit qualifiers apply: SAME AS is a data description entry clause.
        // A subject expanded AHEAD of the pipeline (CompleteDescriptionAhead) may name an entry the
        // section walk has not reached: it is bound now, out of source order, as a length phrase's operand is. After
        // the walk nothing is described later and this is a no-op.
        if (data.Demand.IsDescribedLater(targetName))
        {
            data.Demand.BindLaterRecords(targetName);
            data.Demand.BindLaterEntriesOfOpenRecord(targetName);
        }
        // In the element whose entry writes the clause: a METHOD's SAME AS names the method's own item
        // first (§2023:11.7.4 GR5) — it read program scope, so a method's `01 B SAME AS A.` copied its OBJECT's A.
        var candidates = data.Symbols.IdentifyEntryClauseOperand(item, operand, data.ScopeOf(item.Root));
        string writtenTarget = operand.Written;
        if (candidates.Count == 0)
        {
            data.Edition.Error(DiagnosticCatalog.SameAsReferencedEntry, $"'{subject}': SAME AS '{writtenTarget}' "
                + "does not resolve to a data description entry (" + data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.47.1", "§2023:13.18.49.2", y2014: "§2014:13.18.49.1") + " — data-name-1 shall reference a "
                + "data item; " + data.Edition.Edition.CiteFrom2002("§2002:13.16.47.2 SR7", "§2023:13.18.49.3 SR7", y2014: "§2014:13.18.49.2 SR7") + ")");
            return false;
        }
        if (data.UniqueOrReportAmbiguous(candidates, $"'{subject}': SAME AS", writtenTarget, out bool _) is not { } target)
            return false;

        if (ReportsCircle(item, subject, target, targetName)) return false;
        // The target's description is COMPLETED before it is copied (GR1 copies the whole description, and
        // CloneItem never re-expands): a chained SAME AS on the target or any entry in its subtree expands first,
        // and so does every TYPE clause there. A TYPE clause naming a declaration still being completed is this entry's
        // own enclosing declaration: the circle ReportsCircle describes, met before the TYPE clause starts.
        foreach (var pending in DataItem.DescendantsOf(target).Prepend(target).ToList())
        {
            if (pending.SameAs is not null) ExpandSameAs(pending);
            if (pending.TypeRefName is not { } pendingType) continue;
            if (data.Symbols.Types.TypeDeclarationOf(pending, TypeNameCarried.TypeClause) is { } decl && _templateComplete.TryGetValue(decl, out bool done)
                && !done)
            {
                ReportTypeCircle(subject, targetName, pendingType);
                return false;
            }
            ExpandType(pending);
        }

        // §2002:13.16.47.2 SR7 words the same four sections as §2023:13.18.49.3 SR7, and COBOL 2002's communication
        // section is not one of them: a CD's record item or interface area is no SAME AS target.
        if (target.Section is EntrySection.Communication)
        {
            data.Edition.Error(DiagnosticCatalog.SameAsReferencedEntry, $"'{subject}': SAME AS '{targetName}' shall "
                + "reference an item described in the file, working-storage, local-storage, or linkage section, "
                + "and it is in the communication section (ISO §2002:13.16.47.2 SR7)");
            return false;
        }
        // §2023:13.18.49.3 SR7: data-name-1 shall reference an elementary item or a level-1 group item (of the
        // file / working-storage / local-storage / linkage section; a level-66 RENAMES alias is neither).
        if (target.Level == 66 || target.HasSubordinates && target.Level != 1)
        {
            data.Edition.Error(DiagnosticCatalog.SameAsReferencedEntry, $"'{subject}': SAME AS '{targetName}' shall "
                + "reference an elementary item or a level 1 group item (" + data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.47.2 SR7", "§2023:13.18.49.3 SR7", y2014: "§2014:13.18.49.2 SR7") + ")");
            return false;
        }
        // §2023:13.18.49.3 SR5: data-name-1's own entry shall not contain an OCCURS clause (subordinates may).
        if (target.Occurs is not null || target.OccursSpec is not null)
        {
            data.Edition.Error(DiagnosticCatalog.SameAsReferencedEntry, $"'{subject}': the description of SAME AS "
                + $"target '{targetName}' shall not contain an OCCURS clause — only items subordinate to it may "
                + "(" + data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.47.2 SR5", "§2023:13.18.49.3 SR5", y2014: "§2014:13.18.49.2 SR5") + ")");
            return false;
        }
        // COBOL-2002's SR1 says only "Data-name-1 may be qualified." (§2002:13.16.47.2 SR1), so there data-name-1 may be a table
        // element its subscripts name (§2002:8.4.1.2.2 SR2/SR3/SR5, §2002:8.4.1.2.3 GR2, the one occurrence reading); every occurrence
        // has the one description GR1 copies, so the subscript is screened and never evaluated (SubscriptedClauseOperand.DescribesOnly).
        if (written is not null && data.ResolveClauseOccurrence(target, SubscriptedClauseOperand.SameAs, written, $"'{subject}': SAME AS",
                operand, data.Edition.Cursor) is null)
            return false;
        // §2023:13.18.49.3 SR1: data-name-1 shall not be SUBJECT TO any OCCURS clause (no table ancestor — the
        // reference is a bare data-name, never subscripted). RecordLayout.OccursSubjectOf asks it.
        if (!SubscriptedClauseOperand.SameAs.AdmitsAt(data.Edition.Edition)
            && target.Parent is { } parent && RecordLayout.OccursSubjectOf(parent) is not null)
        {
            string whole = $"shall not be subject to any OCCURS clause (ISO §2023:13.18.49.3 SR1)";
            data.Edition.Error(DiagnosticCatalog.SameAsReferencedEntry, $"'{subject}': SAME AS target "
                + $"'{targetName}' " + data.Edition.Edition.CiteFrom2014("is subject to an OCCURS clause, so naming it is a table element reference, which shall be "
                    + "subscripted, and \"Data-name-1 shall not be subscripted\" (ISO §2014:13.18.49.2 SR1)", whole));
            return false;
        }
        // §2023:13.18.49.3 SR10: data-name-1's description shall not contain a CONSTANT RECORD clause.
        if (target.IsConstantRecord)
        {
            data.Edition.Error(DiagnosticCatalog.SameAsReferencedEntry, $"'{subject}': the description of SAME AS "
                + $"target '{targetName}' shall not contain a CONSTANT RECORD clause ({data.Edition.Edition.CiteRuleFrom2014("§2014:13.18.49.2 SR10", "§2023:13.18.49.3 SR10")})");
            return false;
        }
        // §2023:13.18.49.3 SR8 (the TYPE clause's SR7 twin) and SR6 (its SR8 twin), through the screens both read.
        if (RefusesLevel77(item, subject, target, targetName, CompositionClause.SameAs)
            || RefusesObjectReferenceInFileSection(item, subject, target, targetName, CompositionClause.SameAs))
            return false;

        // ── GR1/GR2: the copy. ──────────────────────────────────────────────────────────────────────────────
        // The entry description (PICTURE/USAGE/SIGN/VALUE/JUSTIFIED/BLANK WHEN ZERO/SYNCHRONIZED + the carried
        // TYPE identity; scope Entry — §2023:13.18.49.4 GR1 does NOT exclude alignment, unlike §2023:13.18.57.4 GR1).
        // The source's description complete but for what a group hands down as USAGE, GROUP-USAGE and SIGN (GR3 to GR5 below): its
        // §2023:13.16.3 SR9 implied PICTUREs given, its TYPE clauses expanded, and the SYNCHRONIZED clause of a group it is subordinate to,
        // which §2023:13.18.55.4 GR1 makes its own. The first two hold already inside the pipeline (no-ops there); a subject expanded
        // AHEAD of it for a constant's length phrase (CompleteDescriptionAhead) may copy a source the pipeline has not reached.
        SynthesizeImpliedPicturesPass.SynthesizeImpliedPicturesUnder(data, target);
        foreach (var pending in DataItem.SelfAndDescendantsOf(target).Where(t => t.TypeRefName is not null).ToList()) ExpandType(pending);
        DataBinder.InheritSynchronizedFromGroups(target);
        // §2023:13.16.3 SR12 admits no BASED beside SAME AS; the copy's BASED screen is an error-recovery guard here.
        CopyComposedDescription(target, item, DescriptionReceiver.SameAsSubject, $"SAME AS '{targetName}'");
        item.SameAsSource = target;
        data.ScreenComposedLengthClause(item, targetName);
        // GR3/GR5: a USAGE / SIGN clause of a group containing data-name-1 takes effect as though specified
        // for the SUBJECT (nearest enclosing clause, the §2023:13.18.60.4 GR1 discipline; only an ELEMENTARY target
        // can have ancestors — SR7). The subject's chain cannot see data-name-1's ancestors, so the transform
        // the InheritUsage/InheritSign passes would have applied is applied here, on the copied Pic.
        // ⛔ EACH RULE NAMES THE GROUP KINDS IT TRANSFERS FROM, and the two sets differ: GR3 —
        // "If an alphanumeric group item or strongly-typed group item to which data-name-1 is subordinate
        // contains a USAGE clause"; GR5 — "an alphanumeric group item, national group item, or strongly-typed
        // group item … contains a SIGN clause". A group of any other kind carries no clause across, so the walk
        // passes over it to the next enclosing group. Unfiltered, `S SAME AS E` with E under `05 H USAGE
        // NATIONAL` inside `01 G GROUP-USAGE NATIONAL` took H's USAGE NATIONAL and was 6 bytes where GR1 makes
        // it E's own PIC 9(3) DISPLAY description, 3 bytes. Asked through the ONE group-kind classifier.
        if (item.OwnUsage is null)
            for (var p = target.Parent; p is not null; p = p.Parent)
                if (p.OwnUsage is { } au
                    && (ItemCategory.GroupKindsOf(p) & (GroupKinds.Alphanumeric | GroupKinds.StronglyTyped)) != 0)
                {
                    item.OwnUsage = au;
                    // The walk hands the source the same clause and judges the same description by it, unless a nearer GROUP-USAGE
                    // clause gives the source another usage: the subject's faults are then its own (kb/Work PB9142).
                    using var answered = data.Edition.Muted(DescriptionInheritance.HasUsageOfSource(item, target));
                    data.Inheritance.RefuseValueOfAcquiredUsage(item, au, p.CobolName);
                    DescriptionInheritance.WithdrawImpliedPicture(item, au);
                    var groupProfile = data.Demand.PictureAsWrittenOf(p);
                    // ⛔ THE SAME transform §2023:13.18.60.4 GR1 applies to a subordinate leaf — one method, so this
                    // third acquisition route cannot drift from the other two (a private
                    // copy of the `Binary or Packed or Comp5` hand-list would silently drop every other usage).
                    if (item.Pic is not null)
                        data.Inheritance.TakeUsage(item, au, groupProfile.UsageSynthesized ? groupProfile.Pic : null,
                            () => $" — the usage is the one written for the group item '{p.DisplayName}', to which data-name-1 is subordinate ("
                            + data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.47.3 GR3", "§2023:13.18.49.4 GR3", y2014: "§2014:13.18.49.3 GR3") + ")");
                    // ⛔ A PICTURE-LESS data-name-1 (`01 G USAGE BINARY-LONG. 05 E.`) has no profile to rewrite: its
                    // representation IS the group's clause, so the subject takes what the usage walk hands E — the profile
                    // entry bind synthesized for the group and its deferred NATIONAL / BIT mark (§2023:13.18.60.4 GR1; the
                    // elementary arm of UsageInheritanceWalk). Without them the subject holds a usage and no picture, which
                    // the walk (it completes only an item with no usage of its own) never repairs.
                    else if (groupProfile.UsageSynthesized || groupProfile.Pending is not PicPending.None)
                    {
                        groupProfile.GiveTo(item);
                        data.ValueLiterals.ScreenLiteralsOfAcquiredDescription(item);
                    }
                    // The clause travels WHOLE: its WITH NO SIGN phrase (§2023:13.18.60.2) is not a separate clause,
                    // so GR3's "as though specified for the subject" carries it too. Recorded, not applied — the
                    // ONE adjudication site (ApplyEffectiveNoSign, from UsageInheritancePass) runs later in the
                    // pipeline and would otherwise report §2023:13.18.40.3 SR31 twice on one entry.
                    item.OwnNoSign |= p.OwnNoSign;
                    break;
                }
        if (item.OwnSign is null)
            for (var p = target.Parent; p is not null; p = p.Parent)
                if (p.OwnSign is { } asg
                    && (ItemCategory.GroupKindsOf(p)
                        & (GroupKinds.Alphanumeric | GroupKinds.National | GroupKinds.StronglyTyped)) != 0)
                {
                    item.OwnSign = asg;
                    // ⛔ THE SAME transform §2023:13.18.52 applies to a subordinate leaf — one method, exactly as the
                    // USAGE route above, so this second acquisition route cannot drift from the inheritance one
                    // (a DISPLAY-only guard would miss the SR2 pair — see
                    // ApplyEffectiveSign). §2023:13.18.49.4 GR5 names "an alphanumeric group item, national group
                    // item, or strongly-typed group item to which data-name-1 is subordinate".
                    DescriptionInheritance.ApplyEffectiveSign(item, asg);
                    break;
                }
        // GR2: a group data-name-1 → the subject becomes a group with the same subordinate names, descriptions,
        // and hierarchy; levels renumber relative to the subject (GR2b, may exceed 49 — GR2c). The ONE CloneItem.
        if (target.HasSubordinates)
        {
            int levelDelta = item.Level - target.Level;
            foreach (var child in target.Children)
                item.AddMember(CloneItem(child, item, levelDelta));
        }
        CloneConditions(target, item);   // GR2a — data-name-1's own condition-names ride the copy

        // §2023:13.18.22.4 GR3 carried through SAME AS: when data-name-1's external-ness came FROM ITS TYPE (not from
        // an explicit EXTERNAL clause — that one GR1 excludes), the copied description still names the external
        // type, so the subject is external under the same GR2 level-1 constraint.
        if (target.ExternalFromType) AcquireExternalFromType(item, subject, $"copies '{targetName}', described with EXTERNAL type '{target.TypeName}'", $"SAME AS '{targetName}'");
        ScreenExternalConstantRecord(item, subject);
        // A copied STRONG type identity re-checks placement (§2023:13.18.57.3 SR6; the ExpandType twin, through the ONE screen).
        if (item.StrongType) ScreenStrongPlacement(item, subject, $"copies strongly-typed '{targetName}' (type '{item.TypeName}')");
        return true;
    }

    /// <summary>Whether <paramref name="candidate"/> is <paramref name="item"/> or a group it is subordinate to.</summary>
    private static bool IsSelfOrAncestor(DataItem candidate, DataItem item)
    {
        for (DataItem? p = item; p is not null; p = p.Parent)
            if (ReferenceEquals(p, candidate)) return true;
        return false;
    }

    /// <summary>True when the item's description (subordinates included) contains a USAGE OBJECT REFERENCE
    /// data item (ISO §2023:13.18.49.3 SR6 / §2023:13.18.57.3 SR8).</summary>
    private static bool HasObjectReferenceLeaf(DataItem item) =>
        item.Pic?.Category is PicCategory.ObjectReference || item.Children.Any(HasObjectReferenceLeaf);

    /// <summary>Clone one level-66 RENAMES entry from a TYPEDEF template onto <paramref name="target"/>, the item the
    /// type is applied to (ISO §2023:13.18.58.4 GR1 — "RENAMES clauses are part of the type declaration of that type", its
    /// name referenceable "only as [a] subordinate item of groups defined using the type-name"): a fresh alias of the
    /// target's own, whose operands are the SAME names and qualifiers and are resolved per clone, in the clone's own
    /// scope, by the one post-build RENAMES pass (<see cref="ResolveRedefinesPass.Run"/>) — so two groups of one type get two
    /// independent aliases over their own members, as the level-88 clones do (<see cref="CloneConditionOnto"/>).
    /// The target is ANY item a TYPE clause applies to, so its aliases ride <c>target.Renames66</c> whether it is a
    /// record or a group inside one.</summary>
    private void CloneRenamesOnto(DataItem target, DataItem src)
    {
        var info = src.Renames!;
        var clone = new DataItem
        {
            Level = 66,
            DeclaredAt = src.DeclaredAt,
            CobolName = src.CobolName,
            WrittenName = src.WrittenName,
            // A level-66 alias is no C# member (the place renderer composes it as a view over its span), so — as at
            // its declaration — its ClrName is the word's and names nothing that could collide.
            ClrName = src.ClrName,
            Renames = new RenamesInfo
            {
                FromOperand = info.FromOperand,
                ThruOperand = info.ThruOperand,
            },
        };
        clone.ClonedFrom = src;   // a copy like every other member of the type (§2023:8.4.2.2.1 SR4; DataItem.ReferenceSite)
        clone.Uid = data.TakeUid();
        clone.Parent = target;
        target.Renames66.Add(clone);
        data.Symbols.DataNames.EnterDataItem(clone);
        if (!DataBinder.InTypeDeclaration(target)) data.RegisterName(clone);
    }
}
