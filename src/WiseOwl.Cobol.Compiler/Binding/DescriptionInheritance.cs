// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE INHERITANCE OF A DATA DESCRIPTION'S USAGE AND SIGN CLAUSES: the USAGE walk (ISO §2023:13.18.60.4 GR1, "If the
/// USAGE clause is specified or implied at a group level, it applies only to each elementary item in the group"), with the
/// GROUP-USAGE conformance rules it screens (§2023:13.18.29.3), and the SIGN walk (§2023:13.18.52.4 GR1). Each walk screens an
/// entry's own clause against the one it inherits and applies the effective clause to its analyzed PICTURE.
/// <para>It walks the forest its <see cref="DataBinder"/> owns, so it takes that binder as <see cref="TypeExpansion"/> does: the
/// edition and the binder state stay the binder's. Reached as <see cref="DataBinder.Inheritance"/>; <see cref="UsageInheritancePass"/>,
/// <see cref="InheritSignClausesPass"/> and the description completion ahead of the pipeline (<see cref="DescriptionDemand.CompleteDescriptionAhead"/>)
/// drive it, which is why the rules have one home and neither pass needs the binder's entry walk.</para>
/// </summary>
internal sealed class DescriptionInheritance(DataBinder data)
{
    /// <summary>The USAGE an entry hands DOWN to the elementary items under it — ISO §2023:13.18.60.4 GR1, "If the
    /// USAGE clause is specified or implied at a group level, it applies only to each elementary item in the
    /// group … and not to the group itself".
    /// <para><see cref="Pictureless"/> is the representation entry bind synthesized for a picture-less usage
    /// (§2023:13.16.3 SR8) — the profile that, by GR1, belongs to the leaves rather than to the group header that
    /// wrote the clause. <see cref="Pending"/> carries the deferred NATIONAL/BIT mark the same way, and
    /// <see cref="From"/> is the entry the clause was written on, so §2023:13.18.60.3 SR2's message can name it and
    /// <see cref="AnsweredByTypeDeclaration"/> can tell whether the entry it reached lies in the same copy.</para>
    /// <para><see cref="NoSign"/> is the <c>WITH NO SIGN</c> phrase of that same clause (§2023:13.18.60.2 prints it
    /// INSIDE the PACKED-DECIMAL alternative, so it is not a clause of its own): it hands down with the clause
    /// it belongs to, and is adjudicated at each leaf by <see cref="ApplyEffectiveNoSign"/>:
    /// read from the entry's own <c>usageClause</c> alone it would never reach a leaf at all.</para></summary>
    internal readonly record struct InheritedUsage(
        Usage? Effective, PicInfo? Pictureless, PicPending Pending, DataItem? From, bool NoSign)
    {
        /// <summary>The name of <see cref="From"/>, or null for FILLER (and when nothing is inherited).</summary>
        public string? FromName => From?.CobolName;
    }

    /// <summary>⛔ THE ONE "usage this entry carries in its OWN right" derivation: its written USAGE clause, or
    /// the one a GROUP-USAGE clause IMPLIES (§2023:13.18.29.3 SR2/SR3 — "USAGE BIT / NATIONAL may be implicitly
    /// specified"), or null when the entry states neither. §2023:13.18.60.4 GR1 is written over "specified OR IMPLIED",
    /// so the two spellings are one fact and this is where it is computed.
    /// <para>Read PUSH-style by <see cref="UsageInheritanceWalk"/>, which hands it down the forest, and PULL-style
    /// by <c>DataBinder.ImpliedPicture</c>'s §2023:8.3.3.6.4 GR1 context question, which runs before that walk.</para></summary>
    internal static Usage? DeclaredUsageOf(DataItem item) => item.OwnUsage ?? item.GroupUsage switch
    {
        GroupUsage.Bit => Usage.Bit,
        GroupUsage.National => Usage.National,
        _ => null,
    };

    /// <summary>The usage the group <paramref name="group"/> hands down to an entry subordinate to it (§2023:13.18.60.4 GR1): its own or
    /// implied one, else that of the nearest group above it which has one; null when none does. The pull-style reading for entry bind,
    /// where every enclosing group is bound and the entry's subordinates are not.</summary>
    internal static Usage? UsageHandedDownBy(DataItem? group)
    {
        for (; group is not null; group = group.Parent)
            if (DeclaredUsageOf(group) is { } usage) return usage;
        return null;
    }

    /// <summary>One entry of the §2023:13.18.60.4 GR1 walk: screen its own clause against the one it inherited
    /// (§2023:13.18.60.3 SR2), decide what it hands DOWN, and dispatch to the group or the elementary arm.</summary>
    internal void UsageInheritanceWalk(DataItem item, InheritedUsage inherited)
    {
        // A subtree a constant's length phrase completed ahead of the pipeline was walked then, with the usage its
        // ancestors hand down (CompleteDescriptionAhead): walking it again would screen it twice.
        if (data.Demand.IsCompletedAhead(item)) return;
        using var _ = data.Edition.At(item);

        // ⛔ A copy's facts are its declaration's: the screens below are asked of the entry only when
        // the fact is the entry's own or its placement's, never one the TYPE / SAME AS declaration it was copied from
        // already reports where it is written. The clauses are still APPLIED either way.
        bool answered = AnsweredByTypeDeclaration(item, inherited.From);

        // ── §2023:13.18.60.3 SR2 ─────────────────────────────────────────────────────────────────────────────────
        // "If the USAGE clause is written in the data description entry for a group item, it may also be written
        // in the data description entry for any subordinate elementary item or group item, but the same usage
        // shall be specified in both entries." Compared against the NEAREST enclosing entry that wrote one, so a
        // chain G→H→A reports each adjacent contradiction once, at the entry whose clause has to change.
        // ⛔ "The same USAGE" is the same SPECIFICATION (UsageSpecification), never the same written words: COMP is COMPUTATIONAL
        // (SR6) and this implementation represents COMPUTATIONAL as BINARY (GR6; UsageFamilies.Representation), so `USAGE COMP`
        // inside a `USAGE BINARY` group conforms; a phrase is part of the clause, so SIGNED under UNSIGNED, one byte order under
        // the other and a PACKED-DECIMAL with a sign under one WITH NO SIGN do not, and an entry that writes no phrase
        // specifies the implied one (UsageSpecification says which). The message names each usage as declared.
        if (item.OwnUsage is { } ownWritten && inherited.Effective is { } fromGroup
            && UsageSpecification.OfClause(ownWritten, item.PicIsUsageSynthesized ? item.Pic : null, item.OwnNoSign) is var own
            && UsageSpecification.OfClause(fromGroup, inherited.Pictureless, inherited.NoSign) is var groups
            && (own.Usage != groups.Usage || PhrasesContradict(own, groups)))
        {
            using var sr2 = data.Edition.Muted(answered);
            bool phrases = own.Usage == groups.Usage;
            data.Edition.Error(DiagnosticCatalog.UsageGroupContradiction, $"data item '{item.DisplayName}': "
                + $"USAGE {UsageFamilies.UsageWord(ownWritten)}{(phrases ? own.PhraseWords : "")} contradicts the USAGE "
                + $"{UsageFamilies.UsageWord(fromGroup)}{(phrases ? groups.PhraseWords : "")} written for the group item "
                + $"'{inherited.FromName ?? "FILLER"}' to which it is subordinate — a USAGE clause may be written "
                + $"in both entries, but the same usage shall be specified in both ({data.Edition.Edition.CiteRule("§1985:VI.5.14.3 SR2", "§2023:13.18.60.3 SR2",
                    y2002: "§2002:13.16.58.2 SR2",
                    y2014: "§2014:13.18.60.2 SR2")}){(phrases ? ImpliedPhrase(own) : "")}");
        }

        ScreenGroupUsageUnderGroupUsageClause(item, inherited, answered);

        // What THIS entry hands down: its own (or implied) clause together with the representation entry bind
        // synthesized for it, else whatever it inherited, unchanged.
        // ⛔ The NO SIGN phrase travels with the clause it is part of, never on its own: an entry that writes a
        // USAGE clause REPLACES the inherited one whole (nearest-enclosing wins), so a PACKED-DECIMAL WITH NO SIGN
        // group containing a plain `05 H USAGE PACKED-DECIMAL.` group hands NO SIGN no further down — H's clause
        // is the one that applies to H's leaves (§2023:13.18.60.4 GR1).
        var down = HandDown(inherited, item);

        if (item.Children.Count > 0)
        {
            UsageInheritanceGroup(item, down, answered);
            foreach (var c in item.Children) UsageInheritanceWalk(c, down);
        }
        else
        {
            using var elementary = data.Edition.Muted(answered);
            UsageInheritanceElementary(item, inherited);
        }
    }

    /// <summary>⛔ A GROUP-USAGE CLAUSE BELOW A USAGE CLAUSE OF ANOTHER USAGE. A group's USAGE clause "applies only to each elementary item in the group"
    /// (§2023:13.18.60.4 GR1), to all of them, and no rule of USAGE lets a nearer clause take precedence, as §2023:13.18.52.4 GR2 and GR3 do for
    /// SIGN. An elementary item of the inner group is then not "explicitly or implicitly described as usage national" (§2023:13.18.29.3 SR3; SR2
    /// says the same of BIT). The inner group's entry contradicts the outer one, and has the report. The same usage in both conforms: SR2 and SR3 let the
    /// implied usage be specified implicitly.</summary>
    private void ScreenGroupUsageUnderGroupUsageClause(DataItem item, InheritedUsage inherited, bool answered)
    {
        if (item is not { GroupUsage: not GroupUsage.None, OwnUsage: null } || item.Children.Count == 0
            || inherited is not { Effective: { } above, From.OwnUsage: not null } || above == DeclaredUsageOf(item)
            // A clause the edition lacks has its own gate's report, and that is the one.
            || !ConstructRegistry.IsAvailable(data.Edition.Edition, Constructs.GroupUsageClause2002)
            || DataDescriptionGates.UsageRefused(above, data.Edition))
            return;
        using var _ = data.Edition.Muted(answered);
        bool bit = item.GroupUsage is GroupUsage.Bit;
        string sr = bit ? "SR2" : "SR3", gu = bit ? "BIT" : "NATIONAL";
        data.Edition.Error(DiagnosticCatalog.GroupUsageRule, $"data item '{item.DisplayName}': GROUP-USAGE {gu} contradicts the USAGE "
            + $"{UsageFamilies.UsageWord(above)} written for the group item '{inherited.FromName ?? "FILLER"}' to which it is subordinate, which applies "
            + $"to each elementary item in '{item.DisplayName}'; those items shall be described as usage {gu.ToLowerInvariant()} ("
            + data.Edition.Edition.CiteRuleFrom2002($"§2002:13.16.27.2 {sr}; §2002:13.16.58.3 GR1", $"§2023:13.18.29.3 {sr}; §2023:13.18.60.4 GR1",
                y2014: $"§2014:13.18.29.2 {sr}; §2014:13.18.60.3 GR1") + ")");
    }

    /// <summary>Do two clauses of one usage specify different phrases (§2023:13.18.60.3 SR2)? Not where a phrase is unknown (an
    /// entry whose PICTURE its usage already refused), and not of a phrase the edition does not have, which that phrase's own
    /// gate refuses.</summary>
    private bool PhrasesContradict(UsageSpecification own, UsageSpecification group) =>
        own.Phrase is not null && group.Phrase is not null && own.Phrase != group.Phrase
        && ConstructRegistry.IsAvailable(data.Edition.Edition, UsagePhraseRules.Of(own.PhraseKind!.Value).Construct);

    /// <summary>What an entry that writes no phrase of the kind <paramref name="own"/> holds specifies, for SR2's message: the
    /// program may have written neither of the two the message names.</summary>
    private string ImpliedPhrase(UsageSpecification own) => own.PhraseKind switch
    {
        UsagePhrase.Sign => "; an entry that writes neither SIGNED nor UNSIGNED specifies SIGNED",
        UsagePhrase.NoSign => "; without the WITH NO SIGN phrase the usage represents a sign (§2023:13.18.60.4 GR11)",
        _ => "; an entry that writes no endianness-phrase specifies the one the OPTIONS paragraph or the implementation implies "
            + $"({data.Edition.Edition.CiteFrom2014("§2014:13.18.60.3 GR18c/d", "§2023:13.18.60.4 GR19c/d")})",
    };

    /// <summary>⛔ Does a TYPE or SAME AS DECLARATION already answer for the facts the walk would report of
    /// <paramref name="item"/> against <paramref name="source"/>, the entry that handed it a clause?
    /// §2023:13.18.57.4 GR1 and §2023:13.18.49.4 GR1 make a copy's description "as though … coded in place", so a defect INSIDE
    /// a copy is a fact of the description it reproduces, which is screened where it is written: a TYPEDEF template by
    /// this very walk (<see cref="UsageInheritancePass.Run"/>), a SAME AS source as a storage entry. Repeating it at the
    /// copy would report one defect once per reference and name the subject for the declaration. True when the entry's
    /// description IS a copy (every clause of it — <see cref="DataItem.CopySource"/> — or it is the subject whose TYPE clause
    /// composed it, which can write no USAGE or GROUP-USAGE of its own, §2023:13.16.3 SR14) and the clause reached it from
    /// nothing, or from an entry of the SAME copy (the subject or a member under it,
    /// <see cref="DataItem.ReferenceSite"/>). A clause that came from OUTSIDE the copy — a group the subject is
    /// subordinate to — is a fact of its PLACEMENT, and the copy reports it: the declaration is legal on its own. So is the usage of
    /// a SAME AS subject that is not its source's (<see cref="HasUsageOfSource"/>).</summary>
    private static bool AnsweredByTypeDeclaration(DataItem item, DataItem? source) =>
        (item.CopySource is not null || item.TypeName is not null)
        && (source is null ? item.SameAsSource is null || item.ClonedFrom is not null || HasUsageOfSource(item, item.SameAsSource)
            : ReferenceEquals(source.ReferenceSite, item.ReferenceSite));

    /// <summary>Is the usage a SAME AS clause leaves <paramref name="subject"/> with the one <paramref name="source"/>, data-name-1, has where
    /// it stands? Only the USAGE clause of an alphanumeric or strongly-typed group travels with the description (§2023:13.18.49.4 GR3). The
    /// usage a GROUP-USAGE clause implies does not, so a member of such a group and its copy can differ, and the source then answers
    /// for no rule that joins the usage to the rest of the description.</summary>
    internal static bool HasUsageOfSource(DataItem subject, DataItem source) => UsageHandedDownBy(subject) == UsageHandedDownBy(source);

    /// <summary>⛔ THE ONE "what an entry hands down" derivation of the §2023:13.18.60.4 GR1 walk: the entry's own (or
    /// implied) clause together with the representation entry bind synthesized for it, else whatever it inherited,
    /// unchanged. Read by the walk and by <see cref="InheritedUsageAt"/>, which folds it over an entry's ancestors.</summary>
    private static InheritedUsage HandDown(InheritedUsage inherited, DataItem item)
    {
        Usage? ownOrImplied = DeclaredUsageOf(item);
        return ownOrImplied is null && item.Pending is PicPending.None
            ? inherited
            : new InheritedUsage(ownOrImplied, item.PicIsUsageSynthesized ? item.Pic : null,
                                 item.Pending, item, item.OwnNoSign);
    }

    /// <summary>The usage <paramref name="item"/>'s ancestors hand down to it — what <see cref="UsageInheritanceWalk"/>
    /// would pass it, computed before the walk reaches it, for <see cref="DescriptionDemand.CompleteDescriptionAhead"/>. <see cref="HandDown"/> folds from the root, with each enclosing GROUP-USAGE implied on its subordinate
    /// groups first, exactly as the group arm implies it (<see cref="ImplyGroupUsage"/>).</summary>
    internal static InheritedUsage InheritedUsageAt(DataItem item)
    {
        var ancestors = new List<DataItem>();
        for (var a = item.Parent; a is not null; a = a.Parent) ancestors.Add(a);
        ancestors.Reverse();
        InheritedUsage inherited = default;
        DataItem? enclosing = null;
        foreach (var a in ancestors)
        {
            if (enclosing is { GroupUsage: not GroupUsage.None }) ImplyGroupUsage(enclosing, a);
            inherited = HandDown(inherited, a);
            enclosing = a;
        }
        if (enclosing is { GroupUsage: not GroupUsage.None } && item.Children.Count > 0) ImplyGroupUsage(enclosing, item);
        return inherited;
    }

    /// <summary>§2023:13.18.29.3 SR2/SR3 — "all subordinate group items shall be explicitly or implicitly described with
    /// GROUP-USAGE BIT / NATIONAL": a subordinate group that writes no GROUP-USAGE clause is implicitly described
    /// with <paramref name="group"/>'s. False when it writes the OTHER usage, the violation the caller reports.</summary>
    private static bool ImplyGroupUsage(DataItem group, DataItem subordinate)
    {
        if (subordinate.GroupUsage is GroupUsage.None) subordinate.GroupUsage = group.GroupUsage;
        return subordinate.GroupUsage == group.GroupUsage;
    }

    /// <summary>Is the GROUP-USAGE pair (<paramref name="group"/>'s clause against its subgroup <paramref name="copy"/>'s)
    /// one the declaration a copy came from holds in its own text? True when <paramref name="copy"/> is a copy and the
    /// group is a member of the same copy, or is the TYPE / SAME AS subject whose clause is the one its declaration's header
    /// wrote (<see cref="DataItem.ClonedFrom"/> of the subgroup names the declaration's own entry, whose parent is that
    /// header). False for a subject whose clause an enclosing group IMPLIED (its declaration's header writes none or another).</summary>
    private static bool GroupUsagePairIsTheDeclarations(DataItem group, DataItem copy) =>
        copy.ClonedFrom is { } original
        && (group.ClonedFrom is not null || original.Parent?.GroupUsage == group.GroupUsage);

    /// <summary>The GROUP arm of the §2023:13.18.60.4 GR1 walk: the GROUP-USAGE conformance rules (§2023:13.18.29.3), the
    /// COBOL-2023 SYNCHRONIZED-on-a-group gate, and GR1's own "not to the group itself" — shed the profile entry
    /// bind synthesized here and hand it to the elementary items below.</summary>
    private void UsageInheritanceGroup(DataItem item, InheritedUsage down, bool answered)
    {
        // GROUP-USAGE (ISO §2023:13.18.29; D20) — SR1's forest-dependent halves, and SR2/SR3's "all subordinate
        // group items shall be explicitly or implicitly described with GROUP-USAGE BIT / NATIONAL": a
        // subordinate group inherits, one that declares the OTHER usage is a violation.
        if (item.GroupUsage is not GroupUsage.None)
        {
            string gu = item.GroupUsage is GroupUsage.Bit ? "BIT" : "NATIONAL";
            // ⛔ "Not strongly typed" is a fact of the COMPOSED subject, never of the template (a TYPEDEF STRONG
            // template is no typed item, §2023:8.5.3.1): the subject that a STRONG type composes reports it, so it is
            // never `answered` by a declaration.
            if (StrongTypeModel.IsStrongGroup(item))
                data.Edition.Error(DiagnosticCatalog.GroupUsageRule, $"data item '{item.DisplayName}': the "
                    + "GROUP-USAGE clause may be specified only if the subject of the entry is not strongly typed "
                    + "(ISO " + data.Edition.Edition.CiteFrom2002("§2002:13.16.27.2 SR1", "§2023:13.18.29.3 SR1", y2014: "§2014:13.18.29.2 SR1") + ")");
            using (data.Edition.Muted(answered))
                if (RecordTree.HasVariableLengthSubordinate(item))
                    data.Edition.Error(DiagnosticCatalog.GroupUsageRule, $"data item '{item.DisplayName}': the "
                        + "GROUP-USAGE clause may be specified only if the subject of the entry is not a "
                        + "variable-length group (ISO " + data.Edition.Edition.CiteFrom2002("§2002:13.16.27.2 SR1", "§2023:13.18.29.3 SR1", y2014: "§2014:13.18.29.2 SR1") + "; " + data.Edition.Edition.CiteFrom2014("§2014:8.5.1.9", "§2023:8.5.1.12") + ")");
            foreach (var c in item.Children)
            {
                if (c.Children.Count == 0) continue;
                if (!ImplyGroupUsage(item, c))
                {
                    using var __c = data.Edition.At(c);
                    // A subgroup that is a COPY was written in the declaration it copies, and when the GROUP-USAGE it
                    // contradicts was written there too the pair is the declaration's, reported where it is written. A
                    // clause the group took from OUTSIDE the copy (an enclosing group implied it onto the TYPE or SAME AS
                    // subject) is a fact of the PLACEMENT, and the copy reports it.
                    using var __m = data.Edition.Muted(GroupUsagePairIsTheDeclarations(item, c));
                    data.Edition.Error(DiagnosticCatalog.GroupUsageRule, $"data item '{c.DisplayName}': a group "
                        + $"subordinate to a GROUP-USAGE {gu} group shall itself be GROUP-USAGE {gu}, explicitly or "
                        + $"implicitly — not GROUP-USAGE {(c.GroupUsage is GroupUsage.Bit ? "BIT" : "NATIONAL")} "
                        + $"({data.Edition.Edition.CiteRule("§2023:13.18.29.3", "§2023:13.18.29.3", y2002: "§2002:13.16.27.2", y2014: "§2014:13.18.29.2")} {(item.GroupUsage is GroupUsage.Bit ? "SR2" : "SR3")})");
                }
            }
        }
        // ── §2023:13.18.60.4 GR1, the "and not to the group itself" half ──────────────────────────────────────────
        // Entry bind could not yet tell a PICTURE-less elementary item from a group header — the subordinate
        // entries were not parsed — so it synthesized the usage's representation onto this entry optimistically.
        // The entry turned out to be a group, so that representation was never this entry's: shed it here, and
        // `down` (captured before this point) carries it to each elementary item below. Likewise the deferred
        // NATIONAL/BIT mark, whose SR5/SR12 adjudication is now the leaves' — one per leaf, at the leaf's own
        // position, through the same screen the written-clause spelling runs.
        if (item.PicIsUsageSynthesized)
        {
            item.Pic = null;
            item.PicIsUsageSynthesized = false;
        }
        item.Pending = PicPending.None;
    }

    /// <summary>§2023:13.16.3 SR9 implies a PICTURE clause where one may be omitted, and SR8 forbids the clause to an item of a picture-less
    /// usage. The implication runs before the usage of a group is applied (<see cref="Passes.SynthesizeImpliedPicturesPass"/>), so an item that
    /// takes such a usage gives the implied picture up here and is described as the entry that writes the usage itself is:
    /// <c>01 G USAGE BINARY-LONG. 05 A VALUE 5.</c> as <c>05 A USAGE BINARY-LONG VALUE 5.</c>. No PICTURE is reported, for none is written.</summary>
    internal static void WithdrawImpliedPicture(DataItem item, Usage acquired)
    {
        if (!item.PicIsValueImplied || !UsageFamilies.IsPictureless(acquired)) return;
        item.Pic = null;
        item.PictureText = null;
        item.PicIsValueImplied = false;
    }

    /// <summary>The ELEMENTARY arm of the §2023:13.18.60.4 GR1 walk — where the invariant is made true: an item that
    /// acquired its usage from a group binds as though it had written the clause itself.</summary>
    private void UsageInheritanceElementary(DataItem item, InheritedUsage fromGroup)
    {
        string name = item.DisplayName;

        // A GROUP-USAGE entry with no subordinates is not a group at all (§2023:13.18.29.3 SR1) — the implied
        // usage's own Pending mark is consumed here so the picture-less-usage arm below does not double-report.
        if (item.GroupUsage is not GroupUsage.None)
        {
            // Only an elementary entry hands the clause to a copy with no subordinates, so the entry that wrote it has the report.
            using var answered = data.Edition.Muted(item.CopySource is not null);
            data.Edition.Error(DiagnosticCatalog.GroupUsageRule, $"data item '{name}': the GROUP-USAGE "
                + "clause may be specified only if the subject of the entry is a group item — this entry has no "
                + "subordinate entries (ISO " + data.Edition.Edition.CiteFrom2002("§2002:13.16.27.2 SR1", "§2023:13.18.29.3 SR1", y2014: "§2014:13.18.29.2 SR1") + ")");
            item.GroupUsage = GroupUsage.None;
            item.Pending = PicPending.None;
            item.Pic = PicInfo.Recovery();
            return;
        }

        // THE ONE DERIVATION: the item's own USAGE clause, else the nearest enclosing group's (§2023:13.18.60.4 GR1),
        // else §2023:13.18.60.3 SR13b's implied DISPLAY. `acquired` is the GR1 half — the half that had no screens.
        bool acquired = item.OwnUsage is null && item.Pending is PicPending.None && fromGroup.Effective is not null;
        Usage effective = item.OwnUsage ?? (acquired ? fromGroup.Effective!.Value : Usage.Display);

        if (acquired) RefuseValueOfAcquiredUsage(item, effective, fromGroup.FromName);

        if (acquired) WithdrawImpliedPicture(item, effective);

        if (item.Pic is null)
        {
            // ── A PICTURE-LESS elementary item ────────────────────────────────────────────────────────────
            // USAGE NATIONAL / BIT is not among §2023:13.16.3 SR8's picture-less usages, and §2023:13.18.60.3 SR12 / SR5
            // each require a picture character-string of a named kind — so an item with either usage and no
            // PICTURE is nonconforming WHICHEVER WAY it got the usage. The recovery shape keeps the doomed emit
            // crash-free (the DEVLOG-597 pattern).
            var pendingUsage = item.Pending is not PicPending.None ? item.Pending
                : acquired ? fromGroup.Pending : PicPending.None;
            if (pendingUsage is not PicPending.None)
            {
                bool inheritedMark = item.Pending is PicPending.None;
                data.Edition.Error(DiagnosticCatalog.UsageClauseCompatibility, $"data item '{name}': an elementary item "
                    + $"with USAGE {(pendingUsage is PicPending.BitUsage ? "BIT" : "NATIONAL")}"
                    + (inheritedMark ? $" inherited from its group '{fromGroup.FromName ?? "FILLER"}'" : "")
                    + $" requires a PICTURE clause ({data.Edition.Edition.CiteRule("§2023:13.18.60.4", "§2023:13.18.60.4", y2002: "§2002:13.16.58.3", y2014: "§2014:13.18.60.3")} — not a picture-less usage"
                    + (inheritedMark ? $"; {data.Edition.Edition.Cite("§2023:13.18.60.4 GR1", "§2023:13.18.60.4 GR1", y2002: "§2002:13.16.58.3 GR1", y2014: "§2014:13.18.60.3 GR1")}" : "") + ")");
                item.Pic = PicInfo.Recovery();
                item.Pending = PicPending.None;
                return;
            }
            // §2023:13.18.60.4 GR1 + §2023:13.16.3 SR8: the group's clause IS this item's clause, and an item of a
            // picture-less usage takes its whole representation from that clause — so the profile entry bind
            // synthesized on the group header (its width, its SIGNED/UNSIGNED phrase, its declared object class,
            // its endianness) belongs HERE. The profile is immutable and shared by every leaf under the group,
            // which is what makes `01 G USAGE INDEX. 05 A. 05 B.` two index items rather than one.
            if (acquired && fromGroup.Pictureless is { } profile)
            {
                item.Pic = profile;
                item.PicIsUsageSynthesized = true;
                data.ValueLiterals.ScreenLiteralsOfAcquiredDescription(item);
            }
            // A picture-less item whose effective usage REQUIRES a picture is §2023:13.16.3 SR8's second sentence,
            // screened once by the CheckPictureRequired closing guard — the same hole with or without a
            // group-level clause, so screening it here would write the rule down in the wrong place. Its SR9
            // exception has already been applied: SynthesizeImpliedPictures ran one pass earlier, so an entry
            // whose VALUE clause implies a PICTURE reaches this walk with one (DataBinder.ImpliedPicture.cs).
            return;
        }

        // ── A PICTURE-BEARING elementary item ────────────────────────────────────────────────────────────────
        // An entry that wrote its OWN usage clause was bound and screened by BindEntry, so only the acquired
        // half needs the representation work; the WITH NO SIGN phrase below is the ONE rule both spellings
        // still owe, and it runs for both (§2023:13.18.60.4 GR1's equivalence).
        // ⛔ A copy of a description this walk already COMPLETED holds the result: a TYPE clause of a
        // GLOBAL type declaration in a contained program copies the template its container's bind walked, whose
        // picture-less leaf took the group's profile (PicIsUsageSynthesized — which only this walk and an entry's own
        // picture-less usage set, and an entry that wrote its own usage is never `acquired`). It has no PICTURE to
        // prohibit and nothing left to apply.
        if (acquired && !item.PicIsUsageSynthesized)
        {
            if (!TakeUsage(item, effective, fromGroup.Pictureless, fromGroup.FromName)) return;
        }

        // ── The USAGE clause's WITH NO SIGN phrase (ISO §2023:13.18.60.2), for BOTH spellings ─────────────────────
        // Its subject is "the subject of the entry" the phrase applies to (§2023:13.18.40.3 SR31), and §2023:13.18.60.4
        // GR1 makes that each elementary item in the group when the clause was written at a group level. Run
        // AFTER ApplyEffectiveUsage so the screened representation is the one the rule reads.
        if (item.OwnNoSign) ApplyEffectiveNoSign(item, fromGroupName: null);
        else if (acquired && fromGroup.NoSign) ApplyEffectiveNoSign(item, fromGroup.FromName ?? "FILLER");
    }

    /// <summary>The VALUE clause of an item that acquired <paramref name="effective"/> from the group <paramref name="groupName"/>, refused and dropped
    /// where the usage admits none.</summary>
    internal void RefuseValueOfAcquiredUsage(DataItem item, Usage effective, string? groupName)
    {
        // §2023:13.16.3 SR10 — "The VALUE clause shall not be specified for data items of class index, message-tag,
        // object, or pointer" — for the usage the item ACQUIRED. The class is the item's whichever way the usage
        // reached it, so `01 G USAGE INDEX. 05 A VALUE 1.` is the same violation as `05 A USAGE INDEX VALUE 1.`,
        // with the same diagnostic BindEntry reports for the written clause (the acquired spelling
        // would compile clean and seed the index item). The value is dropped after the report, as there.
        if (!UsageFamilies.AdmitsNoValueLiteral(effective)
            || !(item.Writes(DataClauseKind.Value) || item.RawValue is not null || item.TableValues is not null)) return;
        data.Edition.Error(DiagnosticCatalog.ValueOnNonLiteralUsage, $"data item '{item.DisplayName}': the VALUE clause shall not "
            + $"be specified with USAGE {UsageFamilies.UsageWord(effective)}, inherited from its group "
            + $"'{groupName ?? "FILLER"}' ({UsageFamilies.NoValueClauseRule(effective, data.Edition.Edition)}; {data.Edition.Edition.Cite("§1985:VI.5.14.4 GR1", "§2023:13.18.60.4 GR1",
                y2002: "§2002:13.16.58.3 GR1",
                y2014: "§2014:13.18.60.3 GR1")})");
        item.RawValue = null;
        item.TableValues = null;
    }

    /// <summary>⛔ A PICTURE-BEARING ITEM TAKES A USAGE ITS OWN ENTRY DID NOT WRITE, as though the entry had written it: from the group it is
    /// subordinate to (§2023:13.18.60.4 GR1), or from the group data-name-1 is subordinate to, for the subject of a SAME AS clause (§2023:13.18.49.4
    /// GR3). <paramref name="pictureless"/> is the profile the clause of that group, <paramref name="groupName"/>, synthesized for a picture-less
    /// usage. False when the item takes the usage's profile in place of its
    /// PICTURE.</summary>
    internal bool TakeUsage(DataItem item, Usage effective, PicInfo? pictureless, string? groupName)
    {
        // §2023:13.16.3 SR8: for the picture-less usages a PICTURE is prohibited, and the item's representation
        // comes from the usage. Identical verdict, identical recovery and identical diagnostic code to the
        // spelling that writes the clause on this entry (BindEntry's SR8 screen) — the ONE thing GR1 forbids
        // is that the two spellings differ.
        // A usage the edition lacks is refused by its gate alone, at the group that wrote it, and one this implementation does not
        // provide by COBOL1564, there too; the leaf binds as the refused description the group's clause made
        // (the written spelling's DataDescriptionGates.UsageRefused arm; kb/Work PB7430, PB8596).
        if (UsageFamilies.IsPictureless(effective) && DataDescriptionGates.UsageRefused(effective, data.Edition))
        {
            var refused = pictureless ?? PicInfo.Recovery();
            item.Pic = DataDescriptionGates.OfUsage(effective) is { } gate ? PicInfo.RefusedByGate(refused, gate) : PicInfo.NotProvided(refused);
            item.PicIsUsageSynthesized = pictureless is not null;
            return false;
        }
        if (UsageFamilies.IsPictureless(effective))
        {
            (DiagnosticDescriptor sr8Rule, string sr8Text) = UsageClauseRules.Sr8PicturelessVerdict(data.Edition.Edition, effective);
            data.Edition.Error(sr8Rule, $"data item '{item.DisplayName}': {sr8Text} — the usage is the one written for the group item '{groupName ?? "FILLER"}' and applies to each elementary item in it "
                + "(" + data.Edition.Edition.CiteRule("§1985:VI.5.14.4 GR1", "§2023:13.18.60.4 GR1",
                    y2002: "§2002:13.16.58.3 GR1",
                    y2014: "§2014:13.18.60.3 GR1") + ")");
            item.Pic = pictureless ?? PicInfo.Recovery();
            item.PicIsUsageSynthesized = pictureless is not null;
            item.DescriptionRefused = true;
            return false;
        }

        ApplyEffectiveUsage(item, effective);
        return true;
    }

    /// <summary>Apply a USAGE clause's <c>WITH NO SIGN</c> phrase to an elementary item — ISO §2023:13.18.40.3 SR31
    /// ("The symbol 'S' shall not be specified in character-string-1 when the NO SIGN phrase of the USAGE Clause
    /// is specified for the subject of the entry") and §2023:13.18.60.4 GR11 ("If the WITH NO SIGN phrase is
    /// specified the representation of the data item in the storage of the computer reserves no storage for
    /// representing any sign value").
    /// <para>⛔ ONE site for every route by which the phrase reaches an item: the item's own USAGE clause, and
    /// §2023:13.18.60.4 GR1 group inheritance (both from <see cref="UsageInheritanceElementary"/>), and the
    /// §2023:13.18.49.4 GR3 SAME-AS ancestor transform, which records the phrase on <see cref="DataItem.OwnNoSign"/>
    /// and lets this pass adjudicate it. The phrase is adjudicated here, not in <c>BindEntry</c> against the
    /// ENTRY'S OWN picture, where a group header has none: the group spelling would lose BOTH the SR31 screen and
    /// the GR11 width, silently, at every nesting depth.</para>
    /// <para>The effective usage has already been screened against the picture by
    /// <see cref="ApplyEffectiveUsage"/>, so <c>Pic.Usage</c> is the representation the item really takes: a
    /// phrase that survived COBOL1565 on the written clause but whose PACKED-DECIMAL was downgraded by
    /// §2023:13.18.60.3's USAGE × PICTURE screen changes nothing, exactly as the diagnosed usage requires. A RECOVERY
    /// profile is left alone — its PICTURE was already rejected, so SR31 would report an invented second defect
    /// on one entry.</para></summary>
    /// <param name="fromGroupName">The group entry whose clause supplied the phrase, for the §2023:13.18.60.4 GR1
    /// provenance in the message, or <see langword="null"/> when this entry wrote it itself.</param>
    private void ApplyEffectiveNoSign(DataItem item, string? fromGroupName)
    {
        if (item.Pic is not { } pic || pic.IsRecovery || pic.Usage is not Usage.Packed) return;
        string gr1 = fromGroupName is null ? ""
            : $" — the phrase is the one written for the group item '{fromGroupName}', whose USAGE clause applies "
              + "to each elementary item in the group (ISO " + data.Edition.Edition.CiteFrom2002("§2002:13.16.58.3 GR1", "§2023:13.18.60.4 GR1", y2014: "§2014:13.18.60.3 GR1") + ")";
        if (pic.Signed)
            data.Edition.Error(DiagnosticCatalog.PackedDecimalNoSignWithSignedPicture, $"data item '{item.DisplayName}': a PICTURE containing 'S' shall "
                + "not be specified with PACKED-DECIMAL WITH NO SIGN (ISO §2023:13.18.40.3 SR31 — an unsigned "
                + $"representation){gr1}");
        else
            item.Pic = pic with { PackedNoSign = true };
    }

    /// <summary>Apply an elementary item's EFFECTIVE usage to its analyzed PICTURE — the §2023:13.18.60.3
    /// USAGE × PICTURE screen (SR3/SR5/SR12/SR20, shared verbatim with the written-clause path) followed by the
    /// representation rewrite the screened usage calls for.
    /// <para>⛔ ONE site for every route by which an elementary item acquires a usage its own entry did not
    /// write: §2023:13.18.60.4 GR1 group inheritance (<see cref="UsageInheritancePass.Run"/>) and the §2023:13.18.49.4 GR3
    /// SAME-AS ancestor transform. Neither carries its own copy of a three-member
    /// <c>Binary or Packed or Comp5</c> hand-list over a <c>{ Numeric, !IsFloat, Display }</c> leaf shape, which
    /// would silently drop every usage outside it.</para>
    /// <para>A RECOVERY profile is left alone: its PICTURE was already rejected and the written-clause path
    /// never reached the screen either (<c>Analyze</c> returns before it), so screening it here would report a
    /// second, invented defect on one entry.</para></summary>
    internal void ApplyEffectiveUsage(DataItem item, Usage effective)
    {
        // An item analyzed under the same usage still owes the group's clause SR28 (§2023:12.3.7.3): its entry left the question to it.
        if (item.Pic is not { } pic || pic.IsRecovery || pic.Usage == effective && pic.CurrencyClass is null) return;
        // The screen asks what the PICTURE character-string describes, and BLANK WHEN ZERO made a numeric one numeric-edited when the entry was
        // bound, with usage display assumed.
        bool promoted = pic.IsBlankWhenZeroPromotion();
        if (UsagePictureScreen.ScreenUsageAgainstPicture(promoted ? PicCategory.Numeric : pic.Category, effective, explicitUsage: true,
                item.PictureText ?? "", data.Edition, $"data item '{item.DisplayName}'", pic.CurrencyClass) is not { } screened)
        {
            // The inherited usage was refused against the item's PICTURE: the item binds as a recovery profile, as the
            // written-clause path binds it (UsagePictureScreen.ScreenUsageAgainstPicture; kb/Work PB7360).
            item.Pic = PicInfo.Recovery(pic.Length);
            return;
        }
        // Of any other usage than the two the clause may be written with (§2023:13.18.8.3 SR2), the item is numeric, as the entry that writes
        // the usage itself is bound, and the clause's own screen reports the usage (ClauseSubjectRules.BlankWhenZeroViolation).
        if (promoted && !UsageFamilies.IsDisplayOrNational(screened)) pic = pic.WithoutBlankWhenZeroPromotion();
        if (screened != pic.Usage)
            item.Pic = DataDescriptionGates.RefuseIfUnavailable(pic with
            {
                Usage = screened,
                SignKind = PicInfo.SignKindFor(screened, pic.Signed, item.OwnSign),
            }, null, data.Edition);
    }

    /// <summary>Apply an elementary item's EFFECTIVE SIGN clause to its analyzed PICTURE — the SIGN twin of
    /// <see cref="ApplyEffectiveUsage"/>, and the one <see cref="PicInfo.SignKindFor"/> recomputation.
    /// <para>⛔ ONE site for every route by which a signed numeric item acquires a SIGN clause its own entry did
    /// not write: §2023:13.18.52.4 GR1 group inheritance (<see cref="InheritSignClausesPass.Run"/>) and the §2023:13.18.49.4 GR5
    /// SAME-AS ancestor transform (<c>ExpandSameAs</c>). Each carried its own copy of the guard, and the copies
    /// drift: a guard widened to the usage PAIR §2023:13.18.52.3 SR2 names ("The usage of an
    /// elementary item for which the SIGN clause is specified shall be display or national") leaves the SAME-AS copy
    /// at DISPLAY alone, so <c>01 TN USAGE NATIONAL SIGN IS LEADING SEPARATE. 05 TNE PIC S9(3).
    /// 01 SNX SAME AS TNE.</c> would give <c>FUNCTION LENGTH</c> 3 / <c>BYTE-LENGTH</c> 6 and the over-punch image
    /// <c>04N</c> against the inheritance route's 4 / 8 / <c>-045</c> for the very same description — though
    /// GR5 names "an alphanumeric group item, national group item, or strongly-typed group item" explicitly.
    /// <see cref="PicInfo.SignKindFor"/> owns what each usage's sign representation IS; this owns WHEN an
    /// inherited clause reaches it.</para></summary>
    internal static void ApplyEffectiveSign(DataItem item, SignSpec sign) => item.Pic = WithInheritedSign(item.Pic, sign);

    /// <summary>⛔ THE ONE RULE FOR A SIGN CLAUSE AN ITEM DID NOT WRITE: the profile <paramref name="pic"/> takes
    /// <paramref name="sign"/> when it is a signed numeric item (§2023:13.18.52.4 GR1: "The SIGN clause applies only to
    /// numeric items whose picture character-string contains the symbol 'S'") of usage display or national (the usage
    /// pair §2023:13.18.52.3 SR2 names — a binary or packed item has no sign position for the clause to
    /// place, so it keeps its own representation); any other profile is returned unchanged. Read by
    /// <see cref="ApplyEffectiveSign"/> (the data division's group inheritance and the SAME AS ancestor transform)
    /// and by <see cref="ReportPrintablePicture"/> (a report group entry's inherited clause).
    /// <para>A COBOL-85 BLANK WHEN ZERO promotion of a signed numeric PICTURE (<see cref="PicInfo.BlankWhenZeroSigned"/>) is
    /// such an item too: its PICTURE contains the 'S' (§1985:VI.5.12.3 SR1), so a SEPARATE clause it inherits gives its
    /// edited image the sign's own position, exactly as its own clause would.</para></summary>
    internal static PicInfo? WithInheritedSign(PicInfo? pic, SignSpec sign) =>
        pic is { Category: PicCategory.Numeric, Signed: true, Usage: Usage.Display or Usage.National }
            ? pic with { SignKind = PicInfo.SignKindFor(pic.Usage, signed: true, sign) }
            : pic?.WithBlankWhenZeroSeparateSign(sign);

    /// <summary>One entry of the §2023:13.18.52.4 GR1 walk: the nearest enclosing clause, unless the entry wrote its own.
    /// A subtree completed ahead of the pipeline (<see cref="DescriptionDemand.CompleteDescriptionAhead"/>) takes its
    /// clause then and is passed over.</summary>
    internal void InheritSignWalk(DataItem item, SignSpec? inherited)
    {
        if (data.Demand.IsCompletedAhead(item)) return;
        SignSpec? effective = item.OwnSign ?? inherited;
        // GR1 applies a group's clause to "each numeric item subordinate to the group", with no usage
        // condition of its own; ApplyEffectiveSign holds the §2023:13.18.52.3 SR2 usage pair, once.
        if (item.OwnSign is null && effective is not null) ApplyEffectiveSign(item, effective);
        if (item.Children.Count == 0) ScreenNationalGroupSign(item, effective);
        foreach (var c in item.Children) InheritSignWalk(c, effective);
    }

    /// <summary>⛔ THE SIGN HALF OF THE GROUP-USAGE NATIONAL RULE: §2023:13.18.29.3 SR3, "Any signed numeric data
    /// items shall be described with the SIGN IS SEPARATE clause" (§2002:13.16.27.2 SR3 and §2014:13.18.29.2 SR3 say the same), of
    /// an elementary item subordinate to a national group. Asked here, where <paramref name="effective"/> is the clause the item
    /// is described with, its own or the nearest enclosing one (§2023:13.18.52.4 GR1), so a SIGN IS SEPARATE written on the group
    /// satisfies it; the usage walk has already implied GROUP-USAGE NATIONAL on every subordinate group (SR3's last sentence), so
    /// the parent's clause is the enclosing national group's. A leaf of a TYPE or SAME AS copy whose national group lies in the
    /// same copy is answered where its declaration is written (<see cref="AnsweredByTypeDeclaration"/>).</summary>
    private void ScreenNationalGroupSign(DataItem item, SignSpec? effective)
    {
        if (item.Parent is not { GroupUsage: GroupUsage.National } group
            // An item of another usage has no SIGN clause to write (§2023:13.18.52.3 SR2): what is wrong with it in a national group is its usage,
            // which the usage walk reports.
            || item.Pic is not { Category: PicCategory.Numeric, Signed: true, IsRecovery: false, Usage: Usage.Display or Usage.National }
            || effective is { Separate: true }
            // Before COBOL-2002 the clause's own edition gate (COBOL0900, group-usage-clause-2002) is the one refusal.
            || !ConstructRegistry.IsAvailable(data.Edition.Edition, Constructs.GroupUsageClause2002))
            return;
        using var _ = data.Edition.At(item);
        using var __ = data.Edition.Muted(AnsweredByTypeDeclaration(item, group));
        data.Edition.Error(DiagnosticCatalog.GroupUsageRule, $"data item '{item.DisplayName}': a signed numeric item "
            + $"subordinate to the GROUP-USAGE NATIONAL group '{group.DisplayName}' is described "
            + (effective is null ? "with no SIGN clause" : "with a SIGN clause that is not SEPARATE")
            + "; \"Any signed numeric data items shall be described with the SIGN IS SEPARATE clause\" ("
            + data.Edition.Edition.CiteRuleFrom2002("§2002:13.16.27.2 SR3", "§2023:13.18.29.3 SR3", y2014: "§2014:13.18.29.2 SR3")
            + ")");
    }

    /// <summary>The SIGN clause <paramref name="item"/>'s ancestors hand down to it — the nearest enclosing one,
    /// what <see cref="InheritSignWalk"/> would pass it.</summary>
    internal static SignSpec? InheritedSignAt(DataItem item)
    {
        for (var a = item.Parent; a is not null; a = a.Parent)
            if (a.OwnSign is { } sign) return sign;
        return null;
    }
}
