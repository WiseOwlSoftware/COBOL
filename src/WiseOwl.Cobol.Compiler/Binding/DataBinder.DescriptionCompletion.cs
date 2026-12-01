// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Passes;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ A LENGTH PHRASE MEASURES THE COMPLETED DESCRIPTION (kb/Work PB2465). §2023:13.10.4 GR5 / GR6 determine a constant's
/// BYTE-LENGTH OF / LENGTH OF value "as specified in the BYTE-LENGTH intrinsic function" / "the LENGTH intrinsic
/// function", which measure the item AS DESCRIBED — after every clause that decides its size has applied. Four of those
/// clauses apply through the description-completion passes of <see cref="Passes.BindPipeline"/>, which run once over
/// the whole forest after the DATA DIVISION is bound: the §2023:13.16.3 SR9 VALUE-implied PICTURE
/// (<see cref="SynthesizeImpliedPicturesPass.Run"/>), TYPE and SAME AS composition (<see cref="ExpandTypesPass.Run"/>), group USAGE
/// (§2023:13.18.60.4 GR1, <see cref="UsageInheritancePass.Run"/>) and group SIGN (§2023:13.18.52.4 GR1, <see cref="InheritSignClausesPass.Run"/>).
/// A constant entry is bound when the section walk reaches it or when a reference demands its value — both BEFORE the
/// pipeline — so the operand used to be measured half-described: a COMP-5 group's PIC 9(4) leaf 4 bytes where it
/// occupies 2, a record holding a TYPE'd member 1 position where it is 6, a VALUE-implied picture 1 where it is 4, a
/// group SIGN LEADING SEPARATE leaf 3 where it is 4 — and the program compiled and ran on the wrong value.
/// <para><see cref="CompleteDescriptionAhead"/> brings the operand's subtree to its completed description at the
/// moment it is measured, through the SAME bodies those passes run (one rule in one place): the subtree's implied
/// PICTUREs, its TYPE / SAME AS expansions (a type declaration or SAME AS source described later is bound on demand,
/// as a length operand is), and the usage and SIGN walks started at the operand with what its ancestors hand down
/// (<see cref="DescriptionInheritance.InheritedUsageAt"/>, <see cref="DescriptionInheritance.InheritedSignAt"/>). The subtree is recorded, and the pipeline's walks
/// pass over it (<see cref="DescriptionInheritance.UsageInheritanceWalk"/>, <see cref="DescriptionInheritance.InheritSignWalk"/>); the other two passes are
/// idempotent. A subtree inside a record whose description is still OPEN (an entry bound ahead of the walk,
/// kb/Work PB1941) completes the same way: its ancestors' clauses are already bound, and they are what it inherits.</para>
/// </summary>
public sealed partial class DataBinder
{
    /// <summary>The subtrees completed ahead of the pipeline — each the operand of a constant's length phrase.</summary>
    private readonly HashSet<DataItem> _completedAhead = new(ReferenceEqualityComparer.Instance);

    /// <summary>Was <paramref name="item"/> completed ahead of the pipeline (<see cref="CompleteDescriptionAhead"/>)? The inheritance
    /// walks skip such a subtree: it was walked then, and walking it again would screen it twice.</summary>
    internal bool CompletedAhead(DataItem item) => _completedAhead.Contains(item);

    /// <summary>The PICTURE profile each entry of a subtree completed ahead had before its ancestors' USAGE and SIGN
    /// reached it — what a clause copy of that entry reads (<see cref="CopyEntryDescription"/>).</summary>
    private readonly Dictionary<DataItem, PictureAsWritten> _picAsWrittenAhead = new(ReferenceEqualityComparer.Instance);

    /// <summary>What the usage walk rewrites on an entry's PICTURE side: the profile, whether entry bind synthesized it for
    /// a picture-less usage (<see cref="DataItem.PicIsUsageSynthesized"/> — the walk sheds it from a group header and
    /// clears the flag with it) and the deferred NATIONAL / BIT mark. A copy of a group completed ahead needs all three
    /// as they were: the header's profile without its provenance reads as a WRITTEN PICTURE on a group (COBOL2191), and
    /// without it its leaves have no profile to take (kb/Work PB3682).</summary>
    internal readonly record struct PictureAsWritten(PicInfo? Pic, bool UsageSynthesized, PicPending Pending)
    {
        /// <summary>Hand this PICTURE side to <paramref name="receiver"/>: the profile, with its provenance, when the
        /// receiver holds none; the deferred mark when it holds none. THE ONE hand-over — the description copy
        /// (<see cref="CopyEntryDescription"/>) and the §2023:13.18.49.4 GR3 transfer of a group's picture-less usage onto a
        /// SAME AS subject both end here, so neither spells the fields beside the other.</summary>
        public void GiveTo(DataItem receiver)
        {
            if (receiver.Pic is null && Pic is not null)
            {
                receiver.Pic = Pic;
                receiver.PicIsUsageSynthesized = UsageSynthesized;   // the profile's provenance travels with it (PB495)
            }
            if (receiver.Pending is PicPending.None) receiver.Pending = Pending;
        }
    }

    /// <summary>A CLAUSE copy (TYPE, SAME AS) of <paramref name="from"/>'s entry: <see cref="CopyEntryDescription"/>, then
    /// the PICTURE profile as WRITTEN when a constant's length phrase completed <paramref name="from"/> ahead. The
    /// pipeline expands every clause before the §2023:13.18.60.4 GR1 / §2023:13.18.52.4 GR1 walks, so a copy reads the entry as
    /// it stood before its ancestors' USAGE and SIGN reached it: `01 S SAME AS E.` with E under GROUP-USAGE NATIONAL
    /// stays PIC 9(3) DISPLAY (§2023:13.18.49.4 GR3 transfers a usage only from a group S itself is subordinate to),
    /// whether or not `CONSTANT AS BYTE-LENGTH OF E` measured E first (train 1047 review of kb/Work PB2465).</summary>
    internal void CopyClauseDescription(DataItem from, DataItem to, DescriptionCopyScope scope)
    {
        CopyEntryDescription(from, to, scope, _picAsWrittenAhead.TryGetValue(from, out var written) ? written : null);
    }

    /// <summary><paramref name="entry"/>'s PICTURE side as WRITTEN: what a constant's length phrase recorded before the walk
    /// rewrote it, else what the entry holds now (the walk has not reached it). Read where a copy takes a clause from an
    /// ANCESTOR of the entry it copies (§2023:13.18.49.4 GR3), whose profile the walk may already have shed.</summary>
    internal PictureAsWritten PictureAsWrittenOf(DataItem entry) =>
        _picAsWrittenAhead.TryGetValue(entry, out var written)
            ? written
            : new PictureAsWritten(entry.Pic, entry.PicIsUsageSynthesized, entry.Pending);

    /// <summary>Complete <paramref name="item"/>'s description now — the subtree's SR9 implied PICTUREs, TYPE and SAME
    /// AS expansions, and §2023:13.18.60.4 GR1 / §2023:13.18.52.4 GR1 inheritance from its ancestors — unless it, or a subtree
    /// holding it, is complete already. See the class remarks.</summary>
    internal void CompleteDescriptionAhead(DataItem item)
    {
        for (var d = item; d is not null; d = d.Parent)
            if (_completedAhead.Contains(d)) return;
        ComposeAhead(item);
        // The walks below replace each entry's PICTURE profile with the effective one; a later TYPE or SAME AS clause
        // that names an entry of this subtree copies the profile as written (CopyEntryDescription).
        foreach (var d in DataItem.SelfAndDescendantsOf(item)) _picAsWrittenAhead.TryAdd(d, new PictureAsWritten(d.Pic, d.PicIsUsageSynthesized, d.Pending));
        Inheritance.UsageInheritanceWalk(item, DescriptionInheritance.InheritedUsageAt(item));
        Inheritance.InheritSignWalk(item, DescriptionInheritance.InheritedSignAt(item));
        _completedAhead.Add(item);
    }

    /// <summary>The COMPOSITION half of <see cref="CompleteDescriptionAhead"/>: <paramref name="item"/>'s subtree gets its
    /// §2023:13.16.3 SR9 implied PICTUREs and its TYPE and SAME AS expansions, in the pipeline's order. Every step is idempotent
    /// (an expanded clause is marked expanded), so the pipeline passes over what this did.</summary>
    private void ComposeAhead(DataItem item)
    {
        // §2023:13.18.57.4 GR3 makes a type declaration's implied PICTURE part of the description a TYPE clause copies, so
        // the declarations this subtree may copy own theirs first — the pipeline's order (SynthesizeImpliedPictures
        // before ExpandTypes). A declaration whose description is still open is not complete and copies nothing yet.
        foreach (var declaration in AllTypeDecls().Where(t => !IsDescriptionOpen(t)).ToList())
            SynthesizeImpliedPicturesPass.SynthesizeImpliedPicturesUnder(this, declaration);
        SynthesizeImpliedPicturesPass.SynthesizeImpliedPicturesUnder(this, item);
        // ExpandTypes' order: every TYPE clause, then every SAME AS clause (a SAME AS source copies its expanded TYPE).
        foreach (var typed in DataItem.SelfAndDescendantsOf(item).Where(i => i.TypeRefName is not null).ToList()) Expansion.ExpandType(typed);
        foreach (var sameAs in DataItem.SelfAndDescendantsOf(item).Where(i => i.SameAs is not null).ToList()) Expansion.ExpandSameAs(sameAs, []);
    }

    /// <summary>⛔ A LENGTH OPERAND MAY BE A SUBORDINATE THAT A TYPE OR SAME AS CLAUSE SUPPLIES (kb/Work PB2844).
    /// §2023:13.18.57.4 GR2a makes a TYPE'd group's subject "a group whose subordinate elements have the same names,
    /// descriptions, and hierarchy as the subordinate elements of type-name-1" (§2023:13.18.49.4 GR2a) says the same of SAME
    /// AS), so `01 V TYPE T.` has the subordinate `M OF V` — but those subordinates exist only once the clause is
    /// expanded, and the pipeline expands after the DATA DIVISION is bound, while a constant's length phrase is
    /// evaluated during it. When a length operand's name finds no item, every bound subject whose composition is still
    /// pending (outside a type declaration, which <see cref="TypeExpansion.ExpandTemplate"/> composes) is composed now
    /// (<see cref="ComposeAhead"/>); true when one was.
    /// <para>That includes the subject of the entry whose OCCURS bound demanded the constant (kb/Work PB2867): `05 V TYPE
    /// T OCCURS K.` with `01 K CONSTANT AS LENGTH OF M OF V (1).` §2023:13.18.57.4 GR1 makes the clause "as though the data
    /// description identified by type-name-1 had been coded in place of the TYPE clause", so the source is `05 V OCCURS
    /// K. 10 M …` — PB1941's legal shape, an element's subordinate whose length does not depend on the occurrence count
    /// (§2023:13.10.3 SR4). V's item exists with every clause but its bounds applied, so its composition is complete; only a
    /// group whose subordinate ENTRIES are still being described is not (<see cref="HasSubordinatesBeingDescribed"/>),
    /// and measuring V itself stays the SR4 cycle (<see cref="LengthOperandItem"/>).</para></summary>
    internal bool ComposePendingSubjectsAhead()
    {
        var pending = _entryItems.Values
            .Where(i => (i.TypeRefName is not null || i.SameAs is not null)
                && !InTypeDeclaration(i) && !HasSubordinatesBeingDescribed(i))
            .ToList();
        foreach (var subject in pending) ComposeAhead(subject);
        return pending.Count > 0;
    }

    /// <summary>Bind, out of source order, the type declaration <paramref name="typeName"/> names when the section walk
    /// has not reached it — a TYPE clause expanded ahead of the pipeline (<see cref="CompleteDescriptionAhead"/>) may
    /// name one declared later, which §2023:13.18.57 permits — and give it its §2023:13.16.3 SR9 implied PICTUREs, which it must
    /// own before it is copied. False when nothing was bound; after the walk nothing is described later, so in the
    /// pipeline this is a no-op. <paramref name="typed"/> is the entry whose TYPE clause, <paramref name="typeName"/>, names it,
    /// resolved in the element that writes it (kb/Work PB3192).</summary>
    internal bool BindLaterTypeDeclaration(DataItem typed, string typeName)
    {
        if (!IsDescribedLater(typeName) || !BindLaterRecords(typeName)) return false;
        if (Symbols.Types.TypeDeclarationOf(typed, TypeNameCarried.TypeClause) is { } declaration)
            SynthesizeImpliedPicturesPass.SynthesizeImpliedPicturesUnder(this, declaration);
        return true;
    }
}
