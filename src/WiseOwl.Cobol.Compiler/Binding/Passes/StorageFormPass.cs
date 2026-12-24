// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

using WiseOwl.Cobol.Compiler.Oo;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The LAST data-model pass (rearchitecture PHASE 05 §2.5 step 10 / PHASE-06 Step 3): the manifest-ordered OWNER of
/// the storage-form decision. <see cref="Run"/> computes the canonical <see cref="StorageForm"/> for every
/// elementary item, ONCE, from the COLLECTED image facts (P5.7 — the mutable <c>StoreAsImage</c> flag and its 9
/// cross-layer write sites are DELETED; <see cref="DataItem.StoreAsImage"/> is a read-only projection of the
/// Storage computed here). Bind-time rules RECORD facts instead of mutating storage state:
/// <see cref="DataBindState.ImageForcedItems"/> carries the Tier-B/CALL-cell/file-record/print-item/figurative/ref-mod
/// records at the same instants the legacy writes fired, and the bind-time <c>NumericImagePlace</c> wrap decision
/// reads it with identical mid-bind timing (<c>DataBindState.ImageForcedItems.RecordedSoFar</c>).
/// <para>⛔ THE FORM IS THE CARRIER'S INPUT, NEVER A SECOND SPELLING OF IT: the .NET type an item is
/// held in is decided once, by <see cref="DataItem.Carrier"/> over <see cref="DataItem.IsStringCarrier"/> and
/// <see cref="PicInfo.Carrier"/>, which read the form through <see cref="DataItem.StoreAsImage"/>. The pass keeps no
/// derivation of the type or of the character-image fact of its own; <c>StorageFormEquivalenceTests</c> pins, over
/// the NIST corpus and crafted cases, that every elementary item is classified and that its form agrees with the
/// carrier decision.</para>
/// </summary>
internal static class StorageFormPass
{
    /// <summary>The GROUP pass body (P6 Step 3 / P5 Step 7 — <c>BindPipeline.GroupTail</c>, Requires
    /// <c>UsageCollected</c>, Produces <c>StorageComputed</c>): compute <see cref="DataItem.Storage"/> from the
    /// collected facts, then settle the OO crossing forms at the Storage level.</summary>
    public static void Run(GroupBindContext ctx)
    {
        // 1) The promoted-leaf union from the COLLECTED facts, in the legacy write order (P5.7 — the mutable
        //    flag is GONE; StoreAsImage is a read-only projection of the Storage computed here).
        var promoted = ComputePromotedSet(ctx);

        // 2) Classify: the canonical StorageForm from (Pic, tier, dynamic) + the promoted union — over the group
        //    forests AND the interface prototype forests (both sides of an implements pair need Storage before
        //    the storage-level harmonize below).
        foreach (var d in ctx.AllBindersAndInterfaces())
            Compute(d, promoted);

        // 2b) The receivers a store can hand a negative zero: a promotion that reads the
        //     storage forms just classified, so it follows the classification and re-classifies what it adds.
        PromoteNegativeZeroReceivers(ctx, promoted);

        // 3) The STORAGE-level harmonize: the override/implements crossing-form fixed point, expressed as
        //    NativeInt→CharImage Storage flips (proven equal to the legacy flag-level harmonize by the P5.7a
        //    corpus parity gate before the flag was deleted).
        HarmonizeStorageCrossings(ctx.Session.OoClasses);
    }

    /// <summary>The P5.7 promoted-leaf union — every elementary item whose storage is its CHARACTER IMAGE,
    /// derived from the COLLECTED facts in the exact legacy write order: (1) the bind-time
    /// <see cref="DataBindState.ImageForcedItems"/> records (Tier-B/CALL-cell/file-record/print-item at resolve,
    /// figurative-fill + ref-mod-store at procedure bind); (2) the compiler-temp re-sync (a temp mirrors its
    /// model's PRE-whole-group state — the fused pipeline's re-sync ordering); (3) the whole-group promotion
    /// (§2023:14.9.25.4 MOVE GR4) over <see cref="DataBindState.WholeGroupReferenced"/>; the later arms are stated where they stand.</summary>
    private static HashSet<DataItem> ComputePromotedSet(GroupBindContext ctx)
    {
        var promoted = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var d in ctx.AllBindersAndInterfaces())
            promoted.UnionWith(d.State.ImageForcedItems);
        foreach (var d in ctx.AllBindersAndInterfaces())
            foreach (var (temp, model) in d.Temps.Clones)
                if (promoted.Contains(model))
                    promoted.Add(temp);
        foreach (var d in ctx.AllBindersAndInterfaces())
            foreach (var group in d.State.WholeGroupReferenced)
                AddImagePromotableLeaves(group, promoted);
        // (4) THE ELEMENTARY TWIN of (3): an elementary item a CHARACTER CHANNEL writes — a group
        //     move's receiver, a BY REFERENCE crossing, a CALL RETURNING receiver (UsageCollectionPass). A native
        //     carrier holds a VALUE, so content with no numeric reading could not survive in it; the leaf
        //     stores its storage image instead, the one representation that holds every content. A REDEFINES
        //     class member is promoted exactly as arm (3) promotes the class member of a whole group: Classify
        //     arm (2) reads the same union, so a Tier-B view becomes CharImage(Numeric) and a Tier-A alias forwards
        //     to its canonical's promoted form (a filter here would leave a REDEFINES-class numeric leaf
        //     native, and a character channel into it would convert the characters).
        foreach (var d in ctx.AllBindersAndInterfaces())
            foreach (var item in d.State.CharacterChannelItems)
                if (IsImagePromotable(item))
                    promoted.Add(item);
        // (5) THE §2023:14.6.2.3.2 ACTION-1 BACKGROUND (owner decision kb/Work R53): an OPTIONS
        //     INITIALIZE clause sets "the storage allocated for the implied or associated sections" to the
        //     specified-fill-character, numeric items included, and a native carrier holds a decoded VALUE, not a
        //     run of fill characters or bytes. So a VALUE-less fixed-point numeric item of a governed section
        //     stores its image, and InitialStateBackground seeds that image with the fill. An item under a VALUE
        //     (its own or an ancestor group's) is excluded: action 2 overwrites the background there. A REDEFINES
        //     class member is NOT excluded: InitialStateBackground.Seed seeds a class member's
        //     image, so the promotion must give the leaf image storage as arms (3) and (4) do.
        foreach (var d in ctx.AllBindersAndInterfaces())
            if (d.State.Configuration.Options.Initialize is { HasFill: true } init)
            {
                foreach (var root in d.State.Forest.WorkingStorageRoots)
                    if (init.Governs(root, workingStorageRoot: true, localStorageRoot: false))
                        AddBackgroundFilled(root, promoted);
                foreach (var root in d.State.Forest.LocalStorageRoots)
                    if (init.Governs(root, workingStorageRoot: false, localStorageRoot: true))
                        AddBackgroundFilled(root, promoted);
            }
        // (5b) THE SAME BACKGROUND OVER AN OO METHOD'S LOCAL-STORAGE (ISO §2023:13.6.4 GR2 → §2023:11.9.10): a
        //      method binds its LOCAL-STORAGE into its OWN roots, which the program's LocalStorageRoots never list,
        //      and it may carry its OWN OPTIONS paragraph, which overrides the class's (§2023:11.9.4 GR1).
        //      The method's EFFECTIVE clause is the one the emitter seeds with (OoEmitter: MethodOptions, else the
        //      unit's), so the promotion decision and the seed read the same clause.
        foreach (var d in ctx.AllBindersAndInterfaces())
            foreach (var root in d.Oo.MethodScopedRoots)
                if (root.RootSection == EntrySection.LocalStorage && d.Oo.RootOwner.TryGetValue(root, out var method)
                    && (method.MethodOptions ?? d.State.Configuration.Options).Initialize is { HasFill: true } methodInit
                    && methodInit.Governs(root, workingStorageRoot: false, localStorageRoot: true))
                    AddBackgroundFilled(root, promoted);
        // (8) A GROUP'S VALUE WHOSE CHARACTERS A NATIVE FIELD CANNOT HOLD (§2023:13.18.63.4 GR5): the group area starts at the literal
        //     "without consideration for the individual elementary or group items", whether or not a statement refers to the group,
        //     so each numeric item whose own characters are not what its native field writes back stores its image. A VALUE of the
        //     file and linkage sections sets no initial state (GR2, GR3), and INITIALIZE reads no group's VALUE (§2023:14.9.20.4
        //     GR5 c) 1 asks for a VALUE clause "in the data description entry of the elementary data item"), so neither does a
        //     constant record, whose content is that statement's (§2023:13.18.15.4 GR1). A member of a class stored as characters
        //     holds them already.
        foreach (var d in ctx.AllBindersAndInterfaces())
            foreach (var root in d.State.Forest.Roots)
                if (root.RootSection is not (EntrySection.File or EntrySection.Linkage) && !root.IsConstantRecord)
                    foreach (var item in GroupValueLeaves.HeldAsImage(root, d.State.Configuration.CollatingSequence,
                                 d.State.Configuration.NationalCollating, ctx.Session.Edition.SignEncoding))
                        if (item.Class is not { Tier: RedefinesTier.StringCanonical } && IsImagePromotable(item))
                            promoted.Add(item);
        // (9) A VALUE WRITTEN -0: "data items with a VALUE clause are initialized to the specified value" (§2023:13.18.63.4 GR4), and the literal's
        //     operational sign is part of what it specifies (§2023:8.5.1.5; SendersSignStore), so a sign holder starts as the negative zero a MOVE of
        //     the same literal stores. INITIALIZE TO VALUE sends that literal by MOVE (§2023:14.9.20.4 GR6a.3).
        foreach (var d in ctx.AllBindersAndInterfaces())
            foreach (var root in d.State.Forest.Roots)
                foreach (var item in DataItem.SelfAndDescendantsOf(root))
                    if (SendersSignStore.IsSignHolder(item) && IsImagePromotable(item) && ValueLiterals(item).Any(SendersSignStore.IsNegativeZero))
                        promoted.Add(item);
        // (6) THE TIER-A ALIAS CLOSURE: a Tier-A REDEFINES alias owns no storage of
        //     its own, so Classify arm (2) forwards it to its CANONICAL's form (ISO §2023:13.18.44.1: "the same computer storage area"; the
        //     alias and the canonical are the same carrier). A promotion decided on the alias — a character channel
        //     into it (STRING INTO / INSPECT / a group MOVE), the OPTIONS INITIALIZE background — must therefore
        //     reach the canonical, or the alias is classified native through the canonical while the channel stores
        //     a string image into it (CS0029 for STRING, the INSPECT EmitStore invariant, a group MOVE read back as
        //     zeros). The closure runs LAST, over every arm above, so a later arm cannot reopen the gap.
        foreach (var item in promoted.ToArray())
            if (item.AliasCanonical is { } canonical && IsImagePromotable(canonical))
                promoted.Add(canonical);
        return promoted;

        static IEnumerable<string> ValueLiterals(DataItem item) =>
            item.TableValuePlan is { } plan ? plan.Phrases.SelectMany(p => p.Literals) : item.RawValue is { } value ? [value] : [];

        static void AddBackgroundFilled(DataItem item, HashSet<DataItem> promoted)
        {
            if (item.RawValue is not null || item.ContainsTableValue) return;   // action 2 owns this subtree
            if (!item.IsGroup)
            {
                if (IsImagePromotable(item)) promoted.Add(item);
                return;
            }
            foreach (var child in item.Children) AddBackgroundFilled(child, promoted);
        }

    }

    /// <summary>⛔ (7) THE RECEIVERS THAT CAN BE HANDED A NEGATIVE ZERO (DESIGN-data-model §2.1.1). A MOVE gives a signed
    /// numeric receiving item its sender's sign at every edition (<see cref="SendersSignStore"/>), so a negative sender whose
    /// digits all truncate away stores a NEGATIVE zero, and a native carrier holds a VALUE, which has none. Each native sign holder some store can hand one (<see cref="SendersSignStore.MayHandNegativeZero"/>
    /// over <see cref="DataBindState.NumericStores"/>) is promoted to its image by the ONE promotion (<see cref="IsImagePromotable"/>,
    /// <see cref="Classify"/>), and nothing else changes form. The membership reads the senders' storage forms (an image-carried
    /// sign holder can hold a negative zero and pass it on), so the arm follows the classification, re-classifies after each
    /// round, and runs to the fixed point: a promoted receiver can make another store's sender a holder. A Tier-A REDEFINES
    /// alias forwards to its canonical (arm 6's reason). A compiler temporary holds what its model holds (a sending value read
    /// once, a function's returned item), so it follows its model into the image.</summary>
    private static void PromoteNegativeZeroReceivers(GroupBindContext ctx, HashSet<DataItem> promoted)
    {
        var stores = new List<NumericStore>();
        foreach (var d in ctx.AllBindersAndInterfaces())
            foreach (var store in d.State.NumericStores)
                stores.Add(store);
        while (true)
        {
            int before = promoted.Count;
            foreach (var (sender, receiver) in stores)
                if (!receiver.StoreAsImage && IsImagePromotable(receiver) && SendersSignStore.MayHandNegativeZero(sender, receiver))
                {
                    promoted.Add(receiver);
                    if (receiver.AliasCanonical is { } canonical && IsImagePromotable(canonical))
                        promoted.Add(canonical);
                }
            foreach (var d in ctx.AllBindersAndInterfaces())
                foreach (var (temp, model) in d.Temps.Clones)
                    if (SendersSignStore.HoldsNegativeZero(model) && SendersSignStore.IsSignHolder(temp) && IsImagePromotable(temp))
                        promoted.Add(temp);
            if (promoted.Count == before) return;
            foreach (var d in ctx.AllBindersAndInterfaces())
                Compute(d, promoted);
        }
    }

    private static void AddImagePromotableLeaves(DataItem item, HashSet<DataItem> promoted)
    {
        foreach (var child in item.Children)
        {
            // A fixed-OCCURS subordinate is part of the whole-group image too (ISO §2023:14.9 — every OCCURS
            // position); same recursion as the legacy MarkStoreAsImage.
            if (child.IsGroup) AddImagePromotableLeaves(child, promoted);
            else if (IsImagePromotable(child))
                promoted.Add(child);
        }
    }

    /// <summary>⛔ THE STORAGE FORM OF AN IMPORTED METHOD'S ITEMS (DESIGN-external-repository §10.1): the method's formals and
    /// returning item, decoded from a record, classified exactly as the compilation that PUBLISHED them classified them — because the
    /// storage form IS the method's crossing type in the CLR signature (<c>ManagedPointer&lt;string&gt;</c> against
    /// <c>ManagedPointer&lt;long&gt;</c>, a <c>string</c> return against a <c>long</c>), and the importing group's argument and receiver are
    /// built for the signature the assembly has. So an elementary item's form is READ from that signature
    /// (<paramref name="crossing"/>): a returning item's and a property subject's depend on what the publishing class does with them, which
    /// no description tells. A group formal or returning item is a whole-group operand (§2023:14.9.25.4 GR4). The override/implements fixed
    /// point does not apply: it compares symbols of one group, and an imported signature is a fact of the assembly.</summary>
    internal static void ClassifyImportedMethod(OoMethodSymbol method, Repository.MethodCrossing crossing)
    {
        var binding = method.Binding!;
        var promoted = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        for (int i = 0; i < binding.Formals.Count; i++)
            if (crossing.Formals[i] && IsImagePromotable(binding.Formals[i].Item)) promoted.Add(binding.Formals[i].Item);
        if (crossing.Returning && binding.Returning is { } returned && IsImagePromotable(returned)) promoted.Add(returned);
        foreach (var formal in binding.Formals)
            if (formal.Item.IsGroup) AddImagePromotableLeaves(formal.Item, promoted);
        if (binding.Returning is { IsGroup: true } returning) AddImagePromotableLeaves(returning, promoted);
        var visited = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var root in binding.Formals.Select(f => f.Item).Concat(binding.Returning is { } r ? [r] : []))
            Walk(root, visited, promoted);
    }

    /// <summary>⛔ THE ONE eligibility test for image promotion, shared by the whole-group promotion and the
    /// character-channel promotion: an elementary FIXED-POINT numeric item with a pinned byte form
    /// (<see cref="PicInfo.HasImageByteForm"/>) — usage DISPLAY, BINARY / COMP-5 / BINARY-CHAR…DOUBLE, or PACKED.
    /// <para>⛔ BINARY AND PACKED ARE PROMOTED, NOT DISPLAY ALONE. Content reaches such a leaf
    /// through a character channel — a group MOVE, a READ into its record, a BY REFERENCE crossing — "without
    /// consideration for the individual elementary or group items" (§2023:14.9.25.4 GR4), so it can be anything, and
    /// ISO §2023:8.8.4.4.4 GR3n.1.c exists to ask about exactly that content: "the content … consists entirely of a
    /// valid representation for the usage and, if a PICTURE clause is specified, the numeric value is within the
    /// range of values implied by the PICTURE clause". A native carrier holds a DECODED value — a packed nibble
    /// A–F or a binary value past the PICTURE's range is normalized away on the way in — so the class condition
    /// was folded to the constant <c>true</c> and the validate-a-packed-field-after-READ idiom answered NUMERIC
    /// over garbage. The storage image holds every content, and the class test reads it
    /// (<c>CobolNum.IsNumericImage</c>, keyed on the byte form). The price is DISPLAY's own: arithmetic on such a
    /// leaf decodes and encodes its image.</para>
    /// <para>⛔ NATIONAL IS PROMOTED TOO. Promotion pins the carrier at the leaf's ImageWidth character
    /// POSITIONS — half of a national leaf's storage (D-N1, two bytes per position) — so a group MOVE sized by that position
    /// count while the group's AsImage serialized national positions as byte pairs would truncate the group across a
    /// promoted national numeric leaf. A group's ImageWidth is the storage characters of its image
    /// (<see cref="RecordLayout.ImageWidth"/>), so the carrier of a promoted national numeric leaf (its positions,
    /// the string the codec serializes as UTF-16BE pairs) and the width every group consumer sizes by agree.
    /// USAGE INDEX is class index, never a numeric operand of a class test, and keeps its IndexCell.
    /// Floating-point leaves keep their native carrier, which holds every IEEE bit pattern its usage can
    /// store.</para></summary>
    private static bool IsImagePromotable(DataItem item) =>
        !item.IsGroup && item.Pic is { Category: PicCategory.Numeric, IsFloat: false, HasImageByteForm: true } p
        && p.Usage is not Usage.Index;

    /// <summary>The override-chain + implements-pair crossing-form fixed point (P5.7): two signatures that must agree
    /// cross each formal and the returning item in the form <see cref="ActivationCrossing.StringCarried"/> answers, the
    /// ONE crossing predicate the emitter's signature and marshaling renders read too, and where the
    /// two sides disagree the native side's Storage flips to <c>CharImage(Numeric)</c>. Runs AFTER
    /// <see cref="Compute"/> so interface prototypes carry Storage too.</summary>
    private static void HarmonizeStorageCrossings(OoClassTable classes)
    {
        bool changed = true;
        while (changed)
        {
            changed = false;
            foreach (var cls in classes.Classes)
            {
                foreach (var m in cls.Methods.Concat(cls.FactoryMethods))
                {
                    if (m.OverrideOf is not { } baseM) continue;
                    changed |= UnifyPair(m, baseM);
                }
                foreach (bool factory in (ReadOnlySpan<bool>)[false, true])
                    foreach (var iface in ObjectReferenceFacts.ImplementsClosure(cls, factory))
                        foreach (var proto in classes.Names.AllPrototypes(iface))
                            if (MethodRoster.Of(cls, factory).Find(proto.RosterKey) is { } impl)   // the roster key
                                changed |= UnifyPair(impl, proto);
            }
        }

        static bool UnifyPair(OoMethodSymbol a, OoMethodSymbol b)
        {
            bool changed = false;
            for (int i = 0; i < Math.Min(a.Binding!.Formals.Count, b.Binding!.Formals.Count); i++)
                changed |= UnifyCrossing(a.Binding!.Formals[i].Item, b.Binding!.Formals[i].Item);
            if (a.Binding!.Returning is { } r && b.Binding!.Returning is { } br)
                changed |= UnifyCrossing(r, br);
            return changed;
        }

        // The crossing form is the emitter's own (ActivationCrossing.StringCarried, read live off the Storage being
        // flipped): a formal or returning item is never a table, so its string-carriage is its CharImage form or its
        // string category, and only a byte-form numeric side can be reconciled.
        static bool UnifyCrossing(DataItem a, DataItem b)
        {
            if (ActivationCrossing.StringCarried(a) == ActivationCrossing.StringCarried(b)) return false;
            var native = a.Storage is StorageForm.CharImage { Category: PicCategory.Numeric } ? b : a;
            // ⛔ EVERY BYTE-FORM NUMERIC, not the DISPLAY pair alone. ComputeTier admits every
            // float / COMP-5 / BINARY-* / INDEX leaf in a REDEFINES / EXTERNAL / BASED class, so a formal that is
            // REDEFINED in its LINKAGE SECTION (§2023:14.2.2 NOTE 2 — the clause is on the redefiner, never on the
            // formal) is CharImage(Numeric) while its prototype/override twin stays native, and returning false
            // here would leave the two C# signatures disagreeing (`ref string` against `ref float`). Every
            // HasImageByteForm item HAS a byte image, so the one reconciliation is "promote the native side to
            // the image form". A NATIONAL-form numeric stays out: its carrier positions are half its storage
            // (D-N1), a CARRIAGE question settled elsewhere.
            if (native.Pic is not { HasImageByteForm: true } || native.Pic.Usage is Usage.National)
                return false;
            native.Storage = new StorageForm.CharImage(native.ImageWidth, PicCategory.Numeric);
            return true;
        }
    }


    /// <summary>Assign <see cref="DataItem.Storage"/> to every ELEMENTARY item reachable from the binder's roots +
    /// report print items (a group carries no Storage — it emits as a record struct and answers its image facts
    /// recursively over children). <paramref name="promoted"/> is the P5.7 from-scratch promotion union — the
    /// classification never reads the legacy flag.</summary>
    private static void Compute(DataBinder data, HashSet<DataItem> promoted)
    {
        var visited = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var root in data.State.Forest.Roots) Walk(root, visited, promoted);
        // Report print items are synthetic DataItems OFF Roots (they carry image promotions too — a Roots-only
        // walk would miss them, a parity trap).
        foreach (var report in data.State.Reports.Declared)
            foreach (var group in report.Groups)
                foreach (var line in group.Lines)
                    foreach (var field in line.Fields)
                    Walk(field.PrintItem, visited, promoted);
        // ⛔ A REPORT SUM COUNTER'S REGISTER IS IMAGE-CARRIED BY DETERMINATION, never by promotion.
        // §2023:13.18.54.4 GR1 makes the counter a numeric data item, docs/CONFORMANCE.md A.4.11 makes it signed USAGE
        // DISPLAY, and §2023:8.4.3.3.4 GR5 makes a reference-modified store "a subset of the data item referenced by
        // identifier-1": a character it receives is IN the counter, a non-digit included, as in any stored item. The
        // engine's integer register cannot hold one, so the procedure division sees the counter as its character
        // image (CobolReport.SumImage / SetSumImage) and every consumer reads it as any image-carried numeric item —
        // §2023:14.6.13.2 GR2's checked decode, the class condition's image test, a figurative fill's plain store.
        foreach (var report in data.State.Reports.Declared)
            foreach (var family in report.SumFamilies)
                family.Register.Storage = new StorageForm.CharImage(family.Register.ImageWidth, PicCategory.Numeric);
    }

    private static void Walk(DataItem item, HashSet<DataItem> visited, HashSet<DataItem> promoted)
    {
        if (!visited.Add(item)) return;          // reference dedup — LINKAGE roots are already in Roots; temps share a Pic
        if (item.IsElementary) item.Storage = Classify(item, promoted);
        foreach (var c in item.Children) Walk(c, visited, promoted);
    }

    /// <summary>The base + image-promoted <see cref="StorageForm"/> of one ELEMENTARY item.</summary>
    private static StorageForm Classify(DataItem item, HashSet<DataItem> promoted)
    {
        // (1) OCCURS DYNAMIC — the out-of-line table wraps its element's own form (highest priority; §2023:8.5.1.9.1, D9).
        // ⛔ THE ELEMENT IS PROMOTED BY THE SAME RULE AS ANY LEAF. An occurrence receives
        // characters exactly as a fixed-table occurrence does — §2023:14.6.9.4's space fill ("each element of the
        // dynamic table is space-filled"), a group MOVE's characters (§2023:14.9.25.4 GR4), INSPECT's retained sign
        // over a zero magnitude (§2023:14.9.22.4 GR4d, a negative zero) — and a native carrier holds a VALUE, so
        // the element whose item a channel writes stores its image: CobolDynTable<string>, not <long>.
        if (item.IsDynamicTable) return new StorageForm.DynamicTable(Promoted(item, BaseElementary(item), promoted));

        // (1b) DYNAMIC LENGTH — a variable-length, min-0 native string (§2023:8.5.1.10 / §2023:13.18.19, COBOL-2014). The
        // category (X→Alphanumeric, N→National) comes from the PIC; the limit is the LIMIT phrase (-1 = implementor max).
        if (item.IsDynamicLength)
            return new StorageForm.DynamicString(item.Pic?.Category ?? PicCategory.Alphanumeric, item.DynMaxSize);

        // (2) A REDEFINES view member (non-canonical member of a class). A Tier-A view forwards to its canonical's form.
        if (item.AliasCanonical is { } canonical)
            return Classify(canonical, promoted);
        if (item.Class is { Tier: RedefinesTier.StringCanonical } cls && !item.IsCanonical)
            // A Tier-B numeric-DISPLAY / BINARY / PACKED leaf is image-stored (the ClassifyRedefinesClasses
            // fact record) → CharImage(Numeric); a Tier-B group backing or non-numeric-display view → the
            // typed (offset, width) window. A Ptr-FORCED StringCanonical class records no facts — its
            // display leaves stay windows, exactly like the legacy flag.
            return promoted.Contains(item)
                ? new StorageForm.CharImage(item.ImageWidth, PicCategory.Numeric)
                : new StorageForm.TierBWindow(cls, item.ClassOffset, item.ImageWidth);
        // A non-canonical member of a Rejected class (Tier-D backstop / NATIONAL residue) falls through to base classify —
        // the reference resolver already refuses it (the runtime loud).

        // (3) Base classification, then the numeric-image promotion for a whole-group / figurative / ref-mod /
        //     file-record / print-item leaf (the OO harmonize applies its flips AFTER classification, at the
        //     Storage level).
        return Promoted(item, BaseElementary(item), promoted);
    }

    /// <summary>The numeric-image promotion of one leaf's (or one dynamic-table element's) base form.
    /// ⛔ The promotion admits every byte-form NATIVE shape, not only NativeInt (the Step D design scout's
    /// canonical-vs-view asymmetry: arm 2 of <see cref="Classify"/> promotes ANY promoted view to CharImage,
    /// while the canonical-side arm promoted only NativeInt — a CANONICAL float/INDEX member of a widened Tier-B
    /// class kept its native form while its views were image-stored, splitting one storage in two).
    /// The predicate is the ONE image predicate: a promoted leaf whose Pic carries a pinned byte form.</summary>
    private static StorageForm Promoted(DataItem item, StorageForm form, HashSet<DataItem> promoted) =>
        promoted.Contains(item) && form is StorageForm.NativeInt or StorageForm.NativeFloat or StorageForm.IndexCell
            ? new StorageForm.CharImage(item.ImageWidth, PicCategory.Numeric)
            : form;

    /// <summary>The pre-promotion base form from (Pic.Category, Usage, tier, dynamic). <c>item.ImageWidth</c> is the
    /// character-image width (= <c>ElementaryImageWidth</c>: digits + separate-sign, or PIC length) — the source of
    /// truth this pass reproduces.</summary>
    private static StorageForm BaseElementary(DataItem item)
    {
        if (item.Pic is not { } pic) return new StorageForm.CharImage(0, PicCategory.Alphanumeric);   // Pic-null recovery leaf
        return pic.Category switch
        {
            PicCategory.ObjectReference => new StorageForm.ObjectRef(pic.ObjectRef ?? ObjectRefDescriptor.Universal),
            PicCategory.Pointer => new StorageForm.PointerRef(),
            PicCategory.ProgramPointer => new StorageForm.ProgramPointerRef(),
            PicCategory.FunctionPointer => new StorageForm.FunctionPointerRef(),
            PicCategory.MessageTag => new StorageForm.MessageTagRef(),
            PicCategory.Numeric when pic.Usage == Usage.Index => new StorageForm.IndexCell(item.ImageWidth),
            PicCategory.Numeric when pic.IsFloat => new StorageForm.NativeFloat(pic.IsSingle, item.ImageWidth),
            PicCategory.Numeric => new StorageForm.NativeInt(pic.IsWide, pic.Digits, item.ImageWidth),
            // Alphanumeric / NumericEdited / National / Boolean — the base string categories.
            _ => new StorageForm.CharImage(item.ImageWidth, pic.Category),
        };
    }
}
