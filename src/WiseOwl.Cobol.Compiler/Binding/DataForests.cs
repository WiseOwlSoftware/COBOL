// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The walks over a source element's bound items. Which items a rule is about is part of the rule, so each walk is one named set: what a clause's
/// operand may name, what a declaration rule judges, what storage is laid out from, with or without the type declarations, the level-66 aliases
/// and the containers' global items. A pass takes the walk whose set is its rule's and never filters another's.
/// </summary>
internal sealed class DataForests(DataBinder data)
{
    private readonly DataBinder _d = data;

    internal DataBindState State => _d.State;

    /// <summary>Every TYPE DECLARATION this binder's forest holds: its own element's (<see cref="ForestSlice.TypeDeclarations"/>) and
    /// each of its methods' (<see cref="OoMethodDataScope.TypeDeclarations"/>), in that order — what a pass over
    /// the WHOLE forest walks (the completion of every declaration, the clause-resolution and declared forests). A
    /// lookup BY NAME never reads it: the symbol table resolves a type-name (<see cref="TypeNames.TypeDeclarationOf"/>).</summary>
    internal IEnumerable<DataItem> AllTypeDecls() =>
        State.Forest.TypeDeclarations.Concat(_d.Oo.BoundMethods.SelectMany(static m => m.DataScope.TypeDeclarations));

    /// <summary>Every item that owns level-66 entries: a record's own, and the groups a TYPE clause applied a
    /// TYPEDEF with RENAMES clauses to (<c>TypeExpansion.CloneRenamesOnto</c>). The ONE enumeration the
    /// RENAMES passes walk, so an alias on a group inside a record is resolved and screened like a record's. A TYPEDEF
    /// template's own aliases (<c>01 U TYPEDEF. … 66 R RENAMES x.</c>) are owned by the template, which is off
    /// <see cref="ForestSlice.Roots"/>: <see cref="ClauseResolutionForest"/> reaches it.</summary>
    internal List<DataItem> RenamesOwners() => ClauseResolutionForest().Where(i => i.Renames66.Count > 0).ToList();

    /// <summary>⛔ THE FOREST A POST-BUILD CLAUSE RESOLVER WALKS: the WORKING-STORAGE forest
    /// (<see cref="AllItems"/>) AND the TYPEDEF templates — each template's level-1 entry and the members under it
    /// (<see cref="TemplateItems"/>). A type declaration has no storage (ISO §2023:13.18.58.4 GR2) but its clauses are source
    /// (§2023:4.3), and a clause that names another entry of the declaration — a RENAMES operand, an OCCURS KEY data-name, a
    /// DEPENDING ON counter inside the type, a REDEFINES target — has an answer that does not wait for a use: an
    /// unused template's `RENAMES NOSUCH` or `KEY IS NOSUCH` compiled clean while the same clause in a record was
    /// refused, because every resolver but REDEFINES walked <see cref="AllItems"/>, the roots. Each resolver of a clause
    /// that names an item asks THIS forest (a drift test pins the list), and the rules that hold only of a PLACED
    /// description — the DEPENDING ON name that a use site may supply (§2023:13.18.57.4 GR1, "coded in place"), the
    /// CAPACITY register a table defines — ask <see cref="InTypeDeclaration"/> and leave a template alone.</summary>
    internal IEnumerable<DataItem> ClauseResolutionForest() => AllItems().Concat(AllTypeDecls()).Concat(TemplateItems());

    /// <summary>Every item in the WORKING-STORAGE forest, in declaration (pre-order DFS) order.</summary>
    internal IEnumerable<DataItem> AllItems() => State.Forest.Roots.SelectMany(RecordTree.SelfAndDescendantsOf);

    /// <summary>The entry named <paramref name="name"/> whose level-number was refused, or null. Such an entry may be of the kind, or in the place, that a
    /// reference to its name needs, so the rule that misses it there stands down (kb/Work PB9221).</summary>
    internal DataItem? UnplacedEntryNamed(string? name) =>
        name is null ? null : AllItems().FirstOrDefault(i => i is { LevelRefused: true, CobolName: { } own } && CobolNames.Same(own, name));

    /// <summary>Every data item a consumer may ask a <see cref="Place"/> of by item (<c>PlaceTablePass</c>): the
    /// forest, and the LINKAGE formals and the RETURNING item with their subordinates - a formal a method declares can sit
    /// outside <see cref="ForestSlice.Roots"/>. Each item once, and each with its level-66 entries
    /// (<see cref="RecordTree.SelfDescendantsAndAliasesOf"/>): a FILE STATUS, RELATIVE KEY, LINAGE, RECORD DEPENDING ON or
    /// CONTROL operand may name one, and its place is asked by item.</summary>
    internal IEnumerable<DataItem> PlaceableItems() => State.Forest.Roots
        .Concat(_d.Linkage.Formals.Select(f => f.Item).Concat(_d.Linkage.Returning is { } ret ? [ret] : []))
        .SelectMany(RecordTree.SelfDescendantsAndAliasesOf)
        .Distinct(ReferenceEqualityComparer.Instance).Cast<DataItem>();

    /// <summary>The roots (a level-01 entry with no data-name too: ISO §2023:13.18.20.3 SR2 assumes FILLER, and its named
    /// subordinates are legal clause operands) OUTSIDE any global record whose storage a program contained in this one reaches through a
    /// GLOBAL name of this one without naming it:
    /// <list type="bullet">
    /// <item>the items a GLOBAL file's own clauses name (<see cref="FileModel.ClauseOperandItems"/> - RELATIVE KEY, ASSIGN USING, RECORD
    /// VARYING DEPENDING ON, FILE STATUS and LINAGE operands), which the contained program's I-O statements on the file read although
    /// ISO §2023:13.18.27.4 GR2 lets it name only the global names;</item>
    /// <item>the same operands, and the file's non-global record roots, of a file whose FD has no GLOBAL clause but one of whose records is a
    /// global name. The arm has no edition gate: the edition rule is <c>FileOperandResolution.ResolveRecordName</c>'s, which hands a contained
    /// program the file of a global record under a non-GLOBAL entry for a RELEASE at every edition (an SD takes no GLOBAL clause), and for a
    /// WRITE or REWRITE only below 2002 (§1985:X.4.6.4 GR2; from 2002 §2023:14.9.51.3 SR21 refuses the statement);</item>
    /// <item>the items a GLOBAL entry's DEFAULT and DESTINATION clauses name (<see cref="ValidationOperandItems"/>), which the stage two of
    /// the contained program's VALIDATE statement on the record moves from and to (§2002:14.8.46.3 GR6b), and the items its conditions read
    /// (PRESENT WHEN, INVALID, a content-validation entry's WHEN phrase), which that statement evaluates (GR6c, GR6d), and the identifier-1 of its
    /// VALIDATE-STATUS clauses, which that statement moves (GR6e):
    /// DEFAULT has no global-name rule (§2002:13.16.16.2), so its identifier may be a local item of this element; and the items its VARYING
    /// clause's arithmetic expressions name, which that statement evaluates for each occurrence (§2002:13.16.62.3 GR3), with no global-name
    /// rule either (§2002:13.16.62.2).</item>
    /// </list>
    /// They are bridged and placed like a global root and are NOT inherited as names. One list: <see cref="GlobalPlaceableItems"/>,
    /// <c>InheritStep</c>'s bridges and its member-name reservation all read it.</summary>
    internal IReadOnlyList<DataItem> GlobalOperandRoots()
    {
        var roots = new List<DataItem>();
        void Add(DataItem item)
        {
            if (item.Root is { } root && !root.IsGlobalName && !roots.Contains(root)) roots.Add(root);
        }
        foreach (var file in State.Files.Declared)
        {
            if (file.IsGlobal)
                foreach (var item in file.ClauseOperandItems) Add(item);
            else if (file.Records.Any(r => r.IsGlobalName))
            {
                // A contained program's RELEASE reaches such a sort file at every edition, and its WRITE or REWRITE such a file at COBOL-85
                // (FileOperandResolution.ResolveRecordName: no §2023:14.9.51.3 SR21 below 2002, §1985:X.4.6.4 GR2): the file is the container's, reached through its GLOBAL record,
                // and the statement reads every item the file's clauses name and writes the record area, global or not.
                foreach (var item in file.ClauseOperandItems) Add(item);
                foreach (var record in file.Records) Add(record);
            }
        }
        foreach (var clauses in State.Clauses.ValidationClauseEntries)
            if (clauses.Item.IsGlobalName)
            {
                using var subject = _d.EnterEntryClauseOf(clauses.Item);
                foreach (var item in ValidationOperandItems(clauses)) Add(item);
            }
        return roots;
    }

    /// <summary>Each data item a word of <paramref name="clauses"/>' DEFAULT identifier, DESTINATION identifiers, VARYING arithmetic expressions,
    /// conditions (PRESENT WHEN, INVALID, a content-validation entry's WHEN phrase) or VALIDATE-STATUS identifier-1 (which stage five moves,
    /// §2023:13.18.62.4 GR4, with no global-name rule, §2023:13.18.62.3) names - an identifier itself, every data-name or index-name
    /// (its table) in its subscripts and reference modifier, and a condition-name's conditional variable - identified as the procedure phase
    /// identifies them (<c>ValidationClauseScreen.ScreenClauses</c>): the caller has entered the entry (<see cref="DataBinder.EnterEntryClauseOf"/>). A word that identifies no single item names none here: that resolution reports it.</summary>
    private IEnumerable<DataItem> ValidationOperandItems(ValidationClauses clauses)
    {
        var references = new List<Antlr4.Runtime.Tree.IParseTree>();
        if (clauses.Default?.sendingOperand()?.sendingIdentifier() is { } d) references.Add(d);
        if (clauses.Destination is { } dest) references.AddRange(dest.dataReference());
        if (clauses.Varying is { } varying) references.AddRange(varying.validateVaryingSpec().SelectMany(s => s.arithmeticExpression()));
        if (clauses.PresentWhen is { } present) references.Add(present.condition());
        references.AddRange(clauses.Invalid.Select(c => c.condition()));
        references.AddRange(clauses.ContentEntries.Select(e => e.When).OfType<Antlr4.Runtime.Tree.IParseTree>());
        references.AddRange(clauses.Status.Select(s => s.sendingOperand()?.sendingIdentifier()).OfType<Antlr4.Runtime.Tree.IParseTree>());
        foreach (var reference in references)
        {
            var tokens = ParseTreeWalk.SelfAndDescendants(reference).OfType<Antlr4.Runtime.Tree.ITerminalNode>().Select(t => t.Symbol).ToList();
            for (int i = 0; i < tokens.Count; i++)
            {
                if (!WrittenListReader.IsNameToken(tokens[i])) continue;
                var written = WrittenQualifiedName.Of(tokens, i, WrittenListReader.IsNameToken, out int last);
                if (_d.Symbols.IdentifyDataName(written, report: false).Single is { } item) yield return item;
                else if (_d.Symbols.IdentifyIndexName(written, report: false) is { Single: { } index })
                    yield return index.Table;
                else if (_d.Symbols.IdentifyConditionName(written, report: false) is [var condition])
                    yield return condition.Parent;   // a condition-name tests its conditional variable
                i = last;
            }
        }
    }

    /// <summary>The items of <see cref="PlaceableItems"/> a CONTAINED program's statements can ask a place of: the ones of
    /// a global record (<see cref="DataItem.IsGlobalName"/>, ISO §2023:8.4.6.2.2 - a GLOBAL clause on the entry or on the file whose
    /// record it is), the ones of a root a GLOBAL name's own clauses name (<see cref="GlobalOperandRoots"/>) and the ones of a temporary the screen of
    /// those clauses made (<see cref="ValidationClauseBindings.ScreenTemps"/>). A contained program's <c>PlaceTable</c> takes these from each container and no others (a table over every container item built places no contained program could ask for).</summary>
    internal IEnumerable<DataItem> GlobalPlaceableItems()
    {
        var operandRoots = GlobalOperandRoots();
        var screenTemps = State.ValidationBindings.ScreenTemps;
        return PlaceableItems().Where(i => i.IsGlobalName || operandRoots.Contains(i.Root) || (i.Root is { } root && screenTemps.Contains(root)));
    }

    /// <summary>The SUBORDINATE items of this forest's own TYPEDEF templates (<see cref="AllTypeDecls"/>, kept
    /// off <see cref="ForestSlice.Roots"/>), pre-order in declaration order: the members the programmer wrote and the clones
    /// <c>ExpandTypes</c> composed inside a template for a member's TYPE clause. A type declaration
    /// has no storage (ISO §2023:13.18.58.4 GR2), so no storage pass walks it, but the syntax rules of a clause written in
    /// it hold of the declaration as written (§2023:4.3): the REDEFINES passes ask them here. A template's
    /// level-1 entry is not included: it is the type declaration itself, and an inherited GLOBAL template is its
    /// container's.</summary>
    internal IEnumerable<DataItem> TemplateItems() => AllTypeDecls().SelectMany(t => t.Children).SelectMany(RecordTree.SelfAndDescendantsOf);

    /// <summary>
    /// Every SOURCE-DECLARED data item this unit binds, for the post-bind <c>VersionConformancePass</c> data-attribute
    /// gates (Step 14g): the WS + LS + FILE-record + LINKAGE + OO-method forest (<see cref="ForestSlice.Roots"/> — the LINKAGE 01/77
    /// items bind into it too, so <see cref="LinkageBinder.Roots"/> is a SUBSET of it and is not walked again) and the TYPEDEF
    /// templates (<see cref="ForestSlice.TypeDeclarations"/>, kept OFF <c>Roots</c>) — pre-order DFS, declaration order. It EXCLUDES the products of post-bind expansion, which the binder
    /// never re-analyzed and so never gated: a <c>TYPE IS type-name</c> clone subtree (its items carry a non-null
    /// <see cref="DataItem.TypeAnchor"/>; the once-per-source gate fired on the TEMPLATE in <see cref="ForestSlice.TypeDeclarations"/>) and the
    /// OO/UDF compiler temps (recorded in <see cref="CompilerTemps.Clones"/>; both share the source item's <c>PicInfo</c> by
    /// reference — so they must NOT be dedup'd by <c>PicInfo</c> identity: a clone and its source share ONE <c>PicInfo</c>
    /// instance. (<c>PicInfo.PointerItem</c> is a factory, not a singleton, since a
    /// restricted data-pointer carries its <c>TO type-name</c> — so the dedup hazard does not need that example to be
    /// real, but the clone-sharing one is.) The result is exactly the set of items the binder's per-entry
    /// <c>UsageKeywords.ParseUsage</c>/<c>Analyze</c> gates fired for, once each.
    ///
    /// <para>⛔ This is the WRITTEN-ENTRY forest and its exclusion of the clones is part of its contract — do not
    /// widen it. A pass whose subject is a property of the COMPOSED entry rather than of the written clause list
    /// takes <see cref="CompositionForest"/> instead; that distinction is why the §2023:13.18.63.3 SR13/SR14 screen
    /// missed the whole TYPE population on its first landing.</para>
    /// </summary>
    public IEnumerable<DataItem> ConformanceForest() => WalkForest(writtenOnly: true);

    /// <summary>Is <paramref name="item"/> an entry the programmer WROTE — no TYPE clone (its <c>TypeAnchor</c> is
    /// null)? The one filter <see cref="ConformanceForest"/> applies, asked of a single subtree by
    /// <see cref="SynthesizeImpliedPicturesPass.SynthesizeImpliedPicturesUnder"/>.</summary>
    internal static bool IsWrittenEntry(DataItem item) => StrongTypeModel.TypeAnchor(item) is null;

    /// <summary>
    /// Every data item this unit binds AS COMPOSED — the same forest as <see cref="ConformanceForest"/> plus the
    /// TYPE / SAME AS clone subtrees it excludes, pre-order DFS in declaration order, still without the OO/UDF
    /// compiler temps.
    ///
    /// <para>⛔ TWO FORESTS, TWO KINDS OF SUBJECT — pick by what the rule is ABOUT, not by convenience.
    /// <see cref="ConformanceForest"/> answers "which entries did the programmer WRITE, as written": it is the
    /// once-per-source-entry set the per-entry data-attribute gates fire over, and excluding the clones is right
    /// there because the TEMPLATE carried the same clauses and was gated once. A rule whose subject is a property
    /// of the COMPOSED entry has no such counterpart on the template: `01 R TYPE T VALUE "ABCD".` composes a
    /// §2023:13.18.63.3 SR14 violation out of a VALUE clause the reference site wrote and a usage the template wrote,
    /// and NEITHER entry carries it alone. Measured on the first landing of the SR13/SR14 screen: that program
    /// compiled clean while its byte-identical inline spelling was rejected — the whole TYPE population escaped.
    /// Use this forest for such a rule, and keep the item's OWN provenance (see <see cref="DataItem.ValueCopiedFrom"/>)
    /// to avoid re-reporting a clause the template already answered for.</para>
    /// </summary>
    public IEnumerable<DataItem> CompositionForest() => DeclaredForest();

    /// <summary>The shared spine of the two forests: <see cref="ForestSlice.Roots"/> + <see cref="ForestSlice.TypeDeclarations"/> templates, pre-order
    /// DFS in declaration order, pruning the OO/UDF compiler temps recorded in <see cref="CompilerTemps.Clones"/>.
    /// ⛔ <see cref="LinkageBinder.Roots"/> is NOT concatenated: <c>BindEntries</c> puts every LINKAGE 01/77 on
    /// <see cref="ForestSlice.Roots"/> as well (LinkageBinder.cs: "LINKAGE 01/77 items bind into the ordinary storage
    /// forest"), so walking both would yield every linkage item TWICE to every per-item pass (a two-root
    /// LINKAGE SECTION would give four items).</summary>
    internal IEnumerable<DataItem> DeclaredForest() => WalkForest(writtenOnly: false);

    /// <summary>The ONE walk of both forests: an explicit stack, one iterator for the whole forest, never a recursive
    /// iterator (a nested <c>yield</c> hands every item up through one <c>MoveNext</c> per level: <see cref="RecordTree.DescendantsOf"/>).
    /// <paramref name="writtenOnly"/> is <see cref="ConformanceForest"/>'s filter, <see cref="IsWrittenEntry"/> (no TYPE anchor among the item and
    /// its ancestors) answered by carrying the anchor DOWN the walk instead of walking up from every item: a typed item and everything below it
    /// is skipped whole. Children are read after the consumer has resumed from their parent, so a pass that composes children under an item it was
    /// just handed (ExpandTypes) still has them walked.</summary>
    private IEnumerable<DataItem> WalkForest(bool writtenOnly)
    {
        var temps = _d.Temps.Clones.Count == 0 ? null
            : new HashSet<DataItem>(_d.Temps.Clones.Select(t => t.Temp));
        var pending = new Stack<DataItem>();
        // The roots first, then the TYPE declarations, read when the roots are done (a declaration registered during the root walk is seen).
        bool rootsDone = false;
        foreach (var root in State.Forest.Roots.Reverse()) pending.Push(root);
        while (true)
        {
            if (pending.Count == 0)
            {
                if (rootsDone) yield break;
                rootsDone = true;
                foreach (var decl in AllTypeDecls().Reverse()) pending.Push(decl);
                continue;
            }
            var d = pending.Pop();
            // Prune a synthesized compiler temp's WHOLE subtree: a group temp (a UDF group-RETURNING result)
            // clones the callee's already-gated children — re-yielding them would double-fire the per-item
            // data-attribute gates in the CALLER's unit (the same exclusion the elementary temp always had).
            if (temps is not null && temps.Contains(d)) continue;
            if (writtenOnly && d.TypeName is not null) continue;   // a TYPE clone: this item and every descendant has a TypeAnchor
            yield return d;
            var children = d.Children;
            for (int i = children.Count - 1; i >= 0; i--) pending.Push(children[i]);
        }
    }

    /// <summary>The registers of the non-repeating sum counters of every report this unit can name, its own and its containers'
    /// GLOBAL ones (<see cref="ReportScope.Visible"/>, <see cref="DataBinder.SumCounterPlaceOf"/>): the items a COBOL-85 data-division
    /// clause may name besides <see cref="PlaceableItems"/>, so the place table holds them too.</summary>
    internal IEnumerable<DataItem> SumCounterRegisters() =>
        State.Reports.Visible.SelectMany(r => r.SumFamilies).Select(f => f.Register).Where(r => r.SubscriptArity == 0);

    /// <summary>Whether <paramref name="item"/> belongs to a TYPE DECLARATION's own subtree (a template member,
    /// or a member a template's expansion copied in) — storage-less, and off the name index (§2023:13.18.58.4 GR1/GR2).</summary>
    internal static bool InTypeDeclaration(DataItem item)
    {
        var root = item.Root;
        return root.IsTypedef;
    }

    /// <summary>Whether a candidate condition-name is a TYPE DECLARATION's own member — one that §2023:8.4.2.2.1 SR4
    /// lets count against a reference but that names no storage to test (§2023:13.18.58.4 GR2).</summary>
    internal static bool IsTypeDeclarationCondition(Condition88 condition) => InTypeDeclaration(condition.Parent);

    /// <summary>Whether <paramref name="item"/> is <paramref name="region"/> or one of its subordinates.</summary>
    internal static bool IsWithinRegion(DataItem item, DataItem region)
    {
        for (DataItem? n = item; n is not null; n = n.Parent)
            if (ReferenceEquals(n, region)) return true;
        return false;
    }
}
