// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The ResolveRedefines pass: row 13 of the per-unit resolve pipeline (SignResolved to SignResolved).
/// </summary>
/// <remarks>
/// <para>
/// The REDEFINES clause's ENTRY-level syntax rules (ISO §2023:13.18.44.3) — the ones that ask about the
/// subject and data-name-2 as WRITTEN, before the storage-class machinery (<c>ClassifyRedefinesClasses</c>) lays the
/// overlay out: SR1 (position in the entry — <c>ScreenLeadingClausePosition</c>, DataBinder.ClausePlacement.cs, beside
/// its §2023:13.16.3 SR4 TYPEDEF twin), SR2 (identical level-numbers), SR3 (not a level-1 file-section entry),
/// SR8 (the size screen, in BITS, with its level-1-without-EXTERNAL exception), SR10 (no entry that defines new
/// storage between data-name-2 and the subject), SR13 (data-name-2 is no CONSTANT RECORD) and SR15 (alignment). The clause-placement table had named <c>ResolveRedefines</c> as the home of the
/// "level and position rules" and nothing was there: data-name-2 was found by name alone, so a 77 and an 01 were
/// interchangeable and the SR8 comment ASSUMED SR3.
/// </para>
/// </remarks>
internal sealed class ResolveRedefinesPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "ResolveRedefines";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.SignResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.SignResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <summary>Screen each REDEFINES clause over the pair <see cref="LinkRedefinitionsPass"/> linked (a clause whose data-name-2 was
    /// found nowhere was reported and cleared by the link, so every subject this pass reaches has its target), and resolve each level-66 RENAMES FROM/THRU operand to its item. A REDEFINES
    /// target is an unqualified prior entry in the same scope (SR1/SR6); a RENAMES range names items within the owning record
    /// (SR3). The link does not chase chains — the
    /// classification pass walks <see cref="DataItem.RedefinesTarget"/> transitively to the anchor (SR11).
    /// <para>⛔ A REDEFINES clause written in a TYPEDEF template is resolved and screened TOO: the
    /// §2023:13.18.44.3 syntax rules hold of the source as written (§2023:4.3), and a type declaration nothing instantiates is
    /// still source. Walking <see cref="ForestSlice.Roots"/> alone, an unused template's `REDEFINES NOSUCH`, its oversized
    /// redefinition (SR8) or its redefinition of a table (SR5) would compile clean, and a used one would be reported only through
    /// the copies its TYPE subjects hold. The walk is the <see cref="DataBinder.CompositionForest"/> (the template members are on it)
    /// and only WRITTEN entries are screened, so a type is diagnosed once, at its declaration; a template
    /// gets no storage class (<see cref="ClassifyRedefinesClassesPass.Run"/> asks it only the clause rules).</para></summary>
    public void Run(DataBinder binder)
    {
        // ⛔ THE COMPOSED FOREST, BUT ONLY WRITTEN ENTRIES ARE ASKED. A TYPEDEF template is off Roots, so
        // the roots-only walk never reached a redefiner INSIDE a type declaration: `01 T TYPEDEF. 05 A PIC X.
        // 05 B REDEFINES A PIC X(2).` compiled clean unless some entry said TYPE T — and then the screens ran on the
        // CLONE. Every clone is resolved (its target feeds the layout), but the rules are about what the programmer
        // WROTE, so only an entry that is no clone (ClonedFrom null) is screened: a type is diagnosed once, at its
        // declaration, used or not. A template's own level-01 entry stays out (it has no siblings to redefine).
        foreach (var item in binder.CompositionForest())
            if (item.RedefinesTargetName is { } tname && !(item.Parent is null && item.IsTypedef))
            {
                bool written = item.ClonedFrom is null;
                using var _ = binder.Edition.At(item);
                // The scope the link was made in (LinkRedefinitionsPass.RedefinitionScopeOf, the ONE statement of it): the
                // subject's siblings, a method redefiner's own section, or the unit's roots. SR10's screen asks it again below.
                // ⛔ THE LINK IS MADE BEFORE ANY ITEM IS MEASURED (LinkRedefinitionsPass): data-name-2
                // is the ORIGINAL DEFINITION among the same-named entries that precede the subject (§2023:13.18.44.3
                // SR7, SR10 and NOTE 1's "required placement"): `05 A. 05 A REDEFINES A. 05 C REDEFINES A.` names the FIRST A. The
                // link also reports and clears every clause whose data-name-2 it finds nowhere, so
                // this pass screens a linked pair only.
                var scope = LinkRedefinitionsPass.RedefinitionScopeOf(binder, item);
                // §2023:13.18.44.3 SR7: data-name-2 shall be the entry that ORIGINALLY defined the area
                // — a redefiner naming a redefiner is a chain ISO forbids and the field's vendors accept: error strict,
                // warning under --permissive with the chain semantics (ClassifyRedefinesClasses chases the anchor).
                if (written && item.RedefinesTarget is { RedefinesTargetName: not null } viaRedefiner)
                    binder.Edition.Removed(DiagnosticCatalog.RedefinesOfRedefinition.Code,
                        $"'{item.DisplayName}' REDEFINES '{viaRedefiner.DisplayName}', which is itself "
                        + "a redefinition — data-name-2 shall be the entry that originally defined the storage area "
                        + $"({binder.Edition.Edition.CiteRuleByChain("§2023:13.18.44.3 SR7",
                            y2002: "§2002:13.16.42.2 SR8",
                            y2014: "§2014:13.18.44.2 SR7")})");
                // §2023:13.18.44.3 SR16: data-name-2 (the redefined item) shall not be described with the ANY
                // LENGTH clause — a runtime-length item has no fixed storage area a redefiner could overlay.
                if (written && item.RedefinesTarget is { IsAnyLength: true })
                    binder.Edition.Error(DiagnosticCatalog.AnyLengthRedefinedItem, $"'{item.DisplayName}' REDEFINES "
                        + $"'{tname}': the redefined item is described with the ANY LENGTH clause "
                        + "(ISO §2023:13.18.44.3 SR16 — data-name-2 shall not be ANY LENGTH)");
                // §2023:13.18.44.3 SR1-SR3, SR8, SR10, SR13, SR15 — the entry-level rules over the resolved pair
                // (Passes/ResolveRedefinesPass.cs). SR8 is one of them,
                // and SR10 (no entry defining new storage between the pair) is asked over the same scope.
                if (written && item.RedefinesTarget is { } entryTarget) ScreenRedefinesEntry(binder, item, entryTarget, scope);
            }

        // Each alias is resolved in the scope of its OWNER: the record whose level-66 entries it is, or — for an alias a
        // TYPEDEF brought (CloneRenamesOnto, §2023:13.18.58.4 GR1) — the item the type was applied to, which may be a group
        // inside a record. Storage offsets are always measured from the record's own root (RenamesWindowTiler).
        foreach (var root in binder.RenamesOwners())
        {
            RenamesWindowTiler? tiler = null;   // the record's one offset walk, taken once its first THROUGH alias is tiled
            foreach (var ren in root.Renames66)
            {
                // An alias this walk refuses reports why while it is decided, and goes on the refusal ledger then, so a
                // reference to it is that report's consequence (ReferenceResolver.ItemFailure; kb/Work PB7440).
                int decided = binder.Edition.ErrorsRecorded;
                ResolveAlias(binder, root, ren, ref tiler);
                if (binder.Edition.ErrorsRecorded != decided) binder.Edition.NoteEntryRefusalReported(ren);
            }
        }
    }

    /// <summary>Resolve one level-66 alias <paramref name="ren"/> of <paramref name="root"/>: its operands, the §2023:13.18.45.3
    /// screens of what they and the range may be, and the THROUGH form's storage window on the record's one offset walk
    /// (<paramref name="tiler"/>, taken at the record's first THROUGH alias). Every refusal reports here, or was reported where its
    /// operand was captured (§2023:13.18.45.3 SR7).</summary>
    private static void ResolveAlias(DataBinder binder, DataItem root, DataItem ren, ref RenamesWindowTiler? tiler)
    {
        var info = ren.Renames!;
        // SR4 confines both operands to THIS record, so the candidate set is the record's; it is COUNTED
        // — two same-named items there are §2023:8.4.2.2.3 SR1's ambiguity, not the first found.
        // An operand the capture REFUSED (§2023:13.18.45.3 SR7 / §2023:8.4.2.2.2) was reported there — one fault, one verdict.
        if (binder.State.Clauses.RefusedClauseOperands.Contains(info.FromOperand.Name)
            || (info.ThruOperand?.Name is { } rt && binder.State.Clauses.RefusedClauseOperands.Contains(rt)))
        {
            binder.Edition.NoteEntryRefusalReported(ren);
            return;
        }
        using var __q = binder.Edition.At(ren);
        string face = $"'{ren.DisplayName}' RENAMES";
        info.From = binder.UniqueOrReportAmbiguous(binder.Symbols.IdentifyRegionOperand(root, info.FromOperand), face,
            info.FromOperand.Written, out bool fromAmbiguous);
        bool thruAmbiguous = false;
        info.Thru = info.ThruOperand is { } t
            ? binder.UniqueOrReportAmbiguous(binder.Symbols.IdentifyRegionOperand(root, t), face, t.Written, out thruAmbiguous)
            : null;
        // Below 2002 the candidates are the whole scope's: a unique name outside this record is no operand.
        if (info.From is { } from0 && !DataBinder.IsWithinRegion(from0, root)) info.From = null;
        if (info.Thru is { } thru0 && !DataBinder.IsWithinRegion(thru0, root)) info.Thru = null;
        if (fromAmbiguous || thruAmbiguous) return;
        if (info.From is null || (info.ThruOperand?.Name is not null && info.Thru is null))
        {
            // An operand naming nothing in the record is reported, never skipped silently: the alias would then have
            // no picture and no span, and every reference to it would fail downstream with an unrelated message.
            using var __r = binder.Edition.At(ren);
            var unresolved = info.From is null ? info.FromOperand : info.ThruOperand!.Value;
            string missing = unresolved.SpelledName;
            // A level-66 or level-88 entry of the record is named, and is no operand: the level rule's refusal, not this one's.
            if (binder.Symbols.RegionEntryOffTree(root, unresolved) is { } level)
            {
                RefuseOperandLevel(binder, ren, info.From is null ? "data-name-2" : "data-name-3", missing, level);
                return;
            }
            binder.Edition.Error(DiagnosticCatalog.RenamesOperandUnresolved,
                $"'{ren.DisplayName}' RENAMES {info.FromOperand.SpelledName}{(info.ThruOperand is { } tn ? " THRU " + tn.SpelledName : "")}: "
                + $"'{missing}' does not name an item of the record ({binder.Edition.Edition.CiteRule("§1985:VI.5.11.3 SR4", "§2023:13.18.45.3 SR4",
                    y2002: "§2002:13.16.43.2 SR4", y2014: "§2014:13.18.45.2 SR4")}; "
                + $"{binder.Edition.Edition.Citation()})");
            return;
        }
        // §2023:13.18.45.3 SR5 / SR3 / SR6 — WHAT THE OPERANDS MAY BE (DataBinder.RenamesEntry.cs): the
        // candidate set includes the record itself, so an operand is asked its level, its OCCURS and its record.
        bool operandsOk = ScreenRenamesOperand(binder, root, ren, info.From, "data-name-2");
        if (info.Thru is { } thruOperand) operandsOk &= ScreenRenamesOperand(binder, root, ren, thruOperand, "data-name-3");
        if (!operandsOk) return;
        // §2023:13.18.45.3 SR8 — WHAT THE RANGE MAY HOLD, asked before either form binds: a
        // refused range never reaches the no-THRU forwarding or the tiler, which would otherwise model the
        // alias as a fixed window over storage that has no fixed extent.
        if (RenamesRangeFault(binder.Edition.Edition, root, info.From, info.Thru) is { } rangeFault)
        {
            using var __s = binder.Edition.At(ren);
            binder.Edition.Error(DiagnosticCatalog.RenamesRangeContent,
                $"'{ren.DisplayName}' RENAMES {info.FromOperand.Name}{(info.ThruOperand?.Name is { } tn8 ? " THRU " + tn8 : "")}: "
                + $"{rangeFault}; none of the items within the range, including data-name-2 and data-name-3, "
                + binder.Edition.Edition.Cite("if specified, can be variable occurrence data items",
                    "shall be of class object, message-tag, or pointer, a strongly-typed group item, an item subordinate to a "
                    + "strongly-typed group item, a variable-length data item, or an occurs-depending table",
                    y2002: "shall be of class object or pointer, a strongly-typed group item, an item subordinate to a "
                    + "strongly-typed group item, or a variable-occurrence data item",
                    y2014: "shall be of class object or pointer, a strongly-typed group item, an item subordinate to a "
                    + "strongly-typed group item, a variable-length data item, or an occurs-depending table")
                + $" ({binder.Edition.Edition.CiteRule("§1985:VI.5.11.3 SR6", "§2023:13.18.45.3 SR8",
                    y2002: "§2002:13.16.43.2 SR7", y2014: "§2014:13.18.45.2 SR8")})");
            return;
        }
        // The no-THRU alias inherits the renamed item's description (§2023:13.18.45.4 GR1) — the resolver
        // forwards to the FROM item's place; no span, no synthetic alphanumeric picture.
        if (info.Thru is null) { ren.Pic = info.From.Pic; return; }

        // The alias is the record's STORAGE WINDOW from data-name-2's first byte to data-name-3's last
        // (§2023:13.18.45.4 GR2 — a re-grouping of the record's storage; the alias reads/writes as one elementary
        // ALPHANUMERIC item of the window's width), measured and tiled on the record's ONE offset walk
        // (RenamesWindowTiler over RecordLayout.OffsetsInRootWithEveryIndexOne).
        tiler ??= new RenamesWindowTiler(root);
        int startOff = tiler.WindowStart(info.From);
        int endOff = tiler.WindowEnd(info.Thru);
        // §2023:13.18.45.3 SR11 — data-name-3 neither begins before data-name-2 nor ends at or before its end.
        if (!ScreenRenamesWindowOrder(binder, ren, info, tiler.ExtentOf)) return;
        // §2023:13.18.45.3 SR10 — "The area described by data-name-2 THROUGH data-name-3 shall define an integral
        // number of bytes". Only a USAGE BIT item can make it fractional: §2023:8.5.1.6.3 packs
        // same-level bit items into shared bytes, so `A PIC 1(3) USAGE BIT` THRU `B PIC 1(2) USAGE BIT` is a
        // 5-bit area the character offsets above cannot even see. Measured on THE ONE bit layout
        // (BitLayout), and only for a record that holds a bit leaf — without one every extent is whole
        // characters by construction. ⛔ An area that BEGINS inside a byte defines no byte whole either, however many bits it spans: `B PIC 1(4)`
        // (bits 4-7) THRU a following 8-bit and 4-bit item is 16 bits over parts of three bytes, and data-name-1, "an alphanumeric group item"
        // over the area (GR2), would have no first byte.
        var bitArea = BitLayout.RenamesArea(root, info.From, info.Thru);
        if (bitArea is { StartBit: var areaStart, Bits: var areaBits }
            && (areaBits % BitLayout.BitsPerCharacter != 0 || areaStart % BitLayout.BitsPerCharacter != 0))
        {
            using var __b = binder.Edition.At(ren);
            binder.Edition.Error(DiagnosticCatalog.RenamesAreaNotWholeBytes,
                $"'{ren.DisplayName}' RENAMES {info.FromOperand.Name} THRU {info.ThruOperand?.Name}: the area is "
                + (areaBits % BitLayout.BitsPerCharacter != 0
                    ? $"{areaBits} bits, which is not a whole number of bytes"
                    : $"{areaBits} bits beginning at bit {areaStart % BitLayout.BitsPerCharacter} of a byte, which covers no whole byte at its start")
                + "; the area described by data-name-2 "
                + "THROUGH data-name-3 shall define an integral number of bytes ("
                // A fractional byte count needs a bit item, which begins at COBOL-2002; the COBOL-85 text has no such
                // rule and no bit item reaches this arm there, so its slot names the first edition that states it.
                + binder.Edition.Edition.CiteRuleFrom2002("§2002:13.16.43.2 SR9", "§2023:13.18.45.3 SR10", y2014: "§2014:13.18.45.2 SR10") + ")");
            return;
        }
        // The record's leaves tile the window (RenamesWindowTiler.Tile: REDEFINES views and table cells included).
        if (!tiler.Tile(startOff, endOff, info.Span))
        {
            using var __u = binder.Edition.At(ren);
            binder.Edition.Error(DiagnosticCatalog.RenamesOperandUnresolved,
                $"'{ren.DisplayName}' RENAMES {info.FromOperand.Name} THRU {info.ThruOperand?.Name}: the record's leaves do "
                + "not tile the alias's storage window");
            info.Span.Clear();
            return;
        }
        // The alias's length is the area's: in a record that holds a bit item, the bytes its bits fill (SR10 makes them whole), which the character
        // walk above, giving each bit item a byte of its own, overstates (§2023:8.5.1.6.3).
        ren.Pic = new PicInfo(PicCategory.Alphanumeric, Usage.Display,
            Length: bitArea is { Bits: var bits } ? bits / BitLayout.BitsPerCharacter : endOff - startOff + 1, Digits: 0, Scale: 0, Signed: false);
    }

    /// <summary>The first §2023:13.18.45.3 SR8 violation among the items WITHIN a RENAMES range, as the clause of the
    /// diagnostic naming the item and its shape, or null. SR8: "None of the items within the range,
    /// including data-name-2 and data-name-3, if specified, shall be of class object, message-tag, or pointer, a
    /// strongly-typed group item, an item subordinate to a strongly-typed group item, a variable-length data item, or
    /// an occurs-depending table."
    /// <para>THE RANGE is §2023:13.18.45.4 GR2's: every entry from data-name-2 through the last entry of data-name-3's
    /// subtree, in declaration order — groups and elementary items alike, a REDEFINES view among them — or, without
    /// THROUGH, data-name-2 and its subordinates (GR1). It is enumerated over the DECLARATION tree, not over storage
    /// offsets, because the offending shapes are exactly the ones storage offsets cannot see: a dynamic-length item
    /// has zero fixed width, and a dynamic-capacity or occurs-depending table's extent is not its declared one.</para>
    /// <para>The strongly-typed arms are enforced with the rest of the strong-type rules they share a sentence
    /// with, <c>CheckStrongTypeDeclarations</c> (§2023:13.18.57.3 SR3, COBOL1532); this screen owns the other three.
    /// The class arm reads §2023:13.18.60.3 SR14's phrase reader, whose five phrases are exactly the usages of classes
    /// object (OBJECT REFERENCE), message-tag (MESSAGE-TAG) and pointer (POINTER, PROGRAM-POINTER,
    /// FUNCTION-POINTER).</para></summary>
    private static string? RenamesRangeFault(EditionInfo edition, DataItem record, DataItem from, DataItem? thru)
    {
        var ordered = DataItem.SelfAndDescendantsOf(record).ToList();
        int first = ordered.IndexOf(from);
        var last = thru ?? from;
        int lastAt = ordered.IndexOf(last);
        if (first < 0 || lastAt < 0) return null;   // not in this record — reported by the operand resolution
        int end = lastAt;
        while (end + 1 < ordered.Count && OdoModel.IsWithin(ordered[end + 1], last)) end++;   // last's subtree
        for (int i = first; i <= end; i++)
        {
            var d = ordered[i];
            string name = $"'{d.DisplayName}'";
            if (VariableLengthCompatibility.IsVariableLengthDataItem(d))
                return $"{name} is a variable-length data item — "
                    + (d.IsDynamicTable ? "a dynamic-capacity table" : "a dynamic-length elementary item")
                    + $" ({edition.CiteRuleFrom2014("§2014:8.5.1.8", "§2023:8.5.1.11.1")})";
            if (d.OccursSpec is { DependingOperand: not null })
                return $"{name} is an occurs-depending table";
            if (!d.IsGroup
                && (ItemCategory.Sr14PhraseOf(d.Pic?.Usage) ?? ItemCategory.Sr14PhraseOf(d.OwnUsage)) is { } phrase)
                return $"{name} is described with USAGE {phrase} — of class " + phrase switch
                {
                    "OBJECT REFERENCE" => "object",
                    "MESSAGE-TAG" => "message-tag",
                    "POINTER" or "PROGRAM-POINTER" or "FUNCTION-POINTER" => "pointer",
                    _ => throw new System.Diagnostics.UnreachableException(
                        $"§2023:13.18.60.3 SR14 phrase '{phrase}' has no §2023:8.5.2 class in the RENAMES SR8 screen"),
                };
        }
        return null;
    }

    /// <summary>The entry-level rules over the RESOLVED pair (subject, data-name-2), asked once per REDEFINES clause by
    /// <see cref="Run"/> — the one place both entries are known. <paramref name="scope"/> is the entry
    /// sequence the pair was resolved in (the subject's siblings, or the roots of its own section), in source order.</summary>
    private static void ScreenRedefinesEntry(DataBinder binder, DataItem item, DataItem target, IReadOnlyList<DataItem> scope)
    {
        string name = item.DisplayName;
        string tname = target.DisplayName;

        // SR10 — "The entries giving the new descriptions of the storage area shall follow the entries defining the
        // area of data-name-2, without intervening entries that define new storage areas." Every entry between
        // data-name-2 and the subject of the entry is a REDEFINITION (it gives another description of the same area and
        // defines none of its own) or breaks the rule: `05 A PIC X(2). 05 C PIC X. 05 B REDEFINES A` reaches PAST C. The
        // overlay layout (ClassifyRedefinesClasses) tolerates the gap, which is why nothing else could see it. A
        // compiler temporary is no entry of the program, and at top level only the roots of the subject's own section
        // lie between the pair (ResolveRedefines picked data-name-2 among exactly those).
        if (FirstInterveningStorage(item, target, scope) is { } between)
            binder.Edition.Error(DiagnosticCatalog.RedefinesEntryRule,
                $"'{name}' REDEFINES '{tname}': the entry '{between.DisplayName}' between them defines new "
                + "storage — the entries giving the new descriptions of the storage area shall follow the entries "
                + "defining the area of data-name-2, without intervening entries that define new storage areas "
                + $"({binder.Edition.Edition.CiteRuleByChain("§2023:13.18.44.3 SR10",
                    y2002: "§2002:13.16.42.2 SR11",
                    y2014: "§2014:13.18.44.2 SR10")})");

        // SR2 — a 77 and an 01 are both roots, so name resolution alone cannot tell them apart; the written
        // level-numbers can.
        if (item.Level != target.Level)
            binder.Edition.Error(DiagnosticCatalog.RedefinesEntryRule,
                $"'{name}' REDEFINES '{tname}': the level-numbers of data-name-2 ({target.Level}) and the subject of "
                + $"the entry ({item.Level}) shall be identical ({binder.Edition.Edition.CiteRuleByChain("§2023:13.18.44.3 SR2",
                    y2002: "§2002:13.16.42.2 SR2",
                    y2014: "§2014:13.18.44.2 SR2")})");

        // SR3 — first half: no REDEFINES in a level-1 FILE SECTION entry (the records of one FD already share their
        // area, §2023:13.18.33.4 GR3, and that implicit redefinition is not this clause). The second half, an FD with a
        // FORMAT clause, belongs to the declined A.4.8 facility.
        if (item.Parent is null && item.Level == 1 && item.Section == EntrySection.File)
            binder.Edition.Error(DiagnosticCatalog.RedefinesEntryRule,
                $"'{name}': the REDEFINES clause shall not be specified in a level-1 entry in the file section "
                + $"({binder.Edition.Edition.CiteRuleByChain("§2023:13.18.44.3 SR3",
                    y2002: "§2002:13.16.42.2 SR3",
                    y2014: "§2014:13.18.44.2 SR3")})");

        // The communication section's twin (ISO/IEC 1989:2002 13.16.42 SR4): a CD's records already share its area.
        if (item.Parent is null && item.Level == 1 && item.Section == EntrySection.Communication)
            binder.Edition.Error(DiagnosticCatalog.RedefinesEntryRule,
                $"'{name}': the REDEFINES clause shall not be specified in a level-1 entry in the communication section "
                + $"({binder.Edition.Edition.Cite("§1985:VI.5.10.3 SR4", "ISO/IEC 1989:2002 13.16.42 SR4",
                    // 2014 removed the communication section (§2014:E.2), so 2014 and 2023 name the 2002 rule (P2.3a(a)).
                    y2002: "ISO §2002:13.16.42.2 SR4", y2014: "ISO/IEC 1989:2002 13.16.42 SR4")})");

        // SR13 — a constant record cannot be redefined and then modified through the redefining name.
        if (target.IsConstantRecord)
            binder.Edition.Error(DiagnosticCatalog.RedefinesEntryRule,
                $"'{name}' REDEFINES '{tname}': the data description entry for data-name-2 shall not contain the "
                + $"CONSTANT RECORD clause ({binder.Edition.Edition.CiteRuleFrom2014("§2014:13.18.44.2 SR13", "§2023:13.18.44.3 SR13")})");

        // SR8 — "The storage area required for the subject of the entry shall not be larger than the storage area
        // required for the data item referenced by data-name-2, unless the data item referenced by data-name-2 has been
        // specified with level number 1 and without the EXTERNAL clause." §2023:13.18.44.4 GR1 measures the association in
        // BITS ("the number of bits required by the data item referenced by the subject of the entry"), so a bit item
        // is measured in bits and everything else in bytes of eight (a national position is two
        // bytes). An EXTERNAL level-1 target is NOT exempt: its area is the run-unit's one shared area, and a larger
        // redefiner would run past it. A side whose description (or a subordinate's) was refused has no storage area the program
        // declared, so the comparison is not made (DataItem.HasRefusedDescription; kb/Work PB7383).
        bool exempt = target.Level == 1 && !target.IsDescribedExternal;
        if (!exempt && !DataItem.HasRefusedDescription(item) && !DataItem.HasRefusedDescription(target)
            && StorageBitsOf(item) is var itemBits && StorageBitsOf(target) is var targetBits && itemBits > targetBits)
            binder.Edition.Error(DiagnosticCatalog.RedefinesStorageLargerThanTarget, $"'{name}' REDEFINES '{tname}': the redefining storage area "
                + $"({itemBits} bits) is larger than the redefined ({targetBits}) — permitted only when the redefined "
                + "item is level 1 and not EXTERNAL ("
                + binder.Edition.Edition.CiteRuleByChain("§2023:13.18.44.3 SR8",
                    y2002: "§2002:13.16.42.2 SR9",
                    y2014: "§2014:13.18.44.2 SR8") + ")");

        // SR15 — "The description of the subject of the entry shall be such that its required alignment is the same
        // as the alignment of the data item referenced by data-name-2." §2023:8.5.1.6.3 puts an elementary bit item that
        // follows a same-level bit item at the NEXT BIT position and every other data item on a byte boundary (an
        // ALIGNED clause, §2023:13.18.1.4 GR1, makes a bit item the latter too). A subject needing a byte boundary over a
        // data-name-2 that begins mid-byte has no storage association §2023:13.18.44.4 GR1 can make: the area "starts at
        // the first bit of the data item referenced by data-name-2". A bit-aligned subject fits any starting bit. The
        // "requires a byte boundary" is the layout's own placement predicate, so a bit group whose first item is
        // ALIGNED requires one too: it begins where that item does (§2023:8.5.1.6.3).
        if (!BitLayout.KeepsPosition(item))
        {
            int start = TargetStartBit(target);
            if (start > 0 && start % BitLayout.BitsPerCharacter != 0)
                binder.Edition.Error(DiagnosticCatalog.RedefinesEntryRule,
                    $"'{name}' REDEFINES '{tname}': '{name}' requires a byte boundary, but '{tname}' begins at bit "
                    + $"{start % BitLayout.BitsPerCharacter} of its byte — the required alignment of the subject shall be "
                    + $"the same as the alignment of the data item referenced by data-name-2 ({binder.Edition.Edition.CiteRuleFrom2002("§2002:13.16.42.2 SR15", "§2023:13.18.44.3 SR15", y2014: "§2014:13.18.44.2 SR15")}; "
                    + "§2023:8.5.1.6.3)");
        }
    }

    /// <summary>The first entry of <paramref name="scope"/> after <paramref name="target"/> and before the subject that
    /// DEFINES storage (§2023:13.18.44.3 SR10) — an entry with no REDEFINES clause of its own that is not a based entry; null when the
    /// pair is adjacent or only such entries lie between them. Several redefinitions of one area are the clause's whole purpose
    /// (SR7), and a based entry is "a template that is dynamically associated with storage" (§2023:13.18.5.4 GR1), whether the BASED
    /// clause is its own or comes from its TYPE or SAME AS operand, so it defines no storage area.</summary>
    private static DataItem? FirstInterveningStorage(DataItem item, DataItem target, IReadOnlyList<DataItem> scope)
    {
        bool afterTarget = false;
        foreach (var entry in scope)
        {
            if (ReferenceEquals(entry, item)) return null;
            if (ReferenceEquals(entry, target)) { afterTarget = true; continue; }
            if (afterTarget && entry.RedefinesTargetName is null && !entry.IsBased && !entry.IsCompilerTemp
                && (item.Parent is not null || entry.Section == item.Section))
                return entry;
        }
        return null;
    }

    /// <summary>The storage a REDEFINES overlay measures (§2023:13.18.44.3 SR8 / §2023:13.18.44.4 GR1), in bits: a bit item
    /// exactly (<see cref="BitLayout.RunBits"/>, occurrences included), anything else its byte width times eight.</summary>
    private static long StorageBitsOf(DataItem d) =>
        BitLayout.IsBitItem(d) ? BitLayout.RunBits(d)
        : RecordLayout.OccupiedBits(d);

    /// <summary>The bit offset of <paramref name="target"/> within its record (§2023:8.5.1.6.3 placement), or -1 when an
    /// overlay chain below it cannot be resolved — the callers must not reject on -1.</summary>
    private static int TargetStartBit(DataItem target)
    {
        var root = target.Root;
        return ReferenceEquals(root, target) ? 0 : BitLayout.StartBitOf(root, target);
    }

    /// <summary>The refusal of §2023:13.18.45.3 SR5 (§1985:VI.5.11.3 SR4's second sentence): the operand <paramref name="operand"/> of
    /// the alias <paramref name="ren"/> refers to an entry of <paramref name="level"/>, one of 1, 66, 77 and 88.</summary>
    private static void RefuseOperandLevel(DataBinder binder, DataItem ren, string role, string operand, int level) =>
        binder.Edition.Error(DiagnosticCatalog.RenamesEntryRule,
            $"'{ren.DisplayName}' RENAMES: {role} '{operand}' refers to an entry described with level-number {level} "
            + binder.Edition.Edition.Cite(
                "(§1985:VI.5.11.3 SR4: \"A 66 level entry cannot rename another 66 level entry nor can it rename a 77, 88, or 01 level entry.\")",
                "(ISO §2023:13.18.45.3 SR5: \"Neither data-name-2 nor data-name-3 shall refer to an entry that is described with level-number 1, 66, 77, or 88.\")",
                y2002: "(ISO §2002:13.16.43.2 SR5: \"Neither data-name-2 nor data-name-3 shall refer to an entry that is described with level-number 1, 66, 77, or 88.\")",
                y2014: "(ISO §2014:13.18.45.2 SR5: \"Neither data-name-2 nor data-name-3 shall refer to an entry that is described with level-number 1, 66, 77, or 88.\")"));

    /// <summary>§2023:13.18.45.3 SR5, SR3 and SR6 over one resolved operand, reported against the alias
    /// <paramref name="ren"/>; false when any was violated (the alias is then left unbound, like any refused
    /// range). <paramref name="owner"/> is the record — or the group a TYPEDEF's RENAMES was cloned onto — whose scope
    /// resolved the operand; the OCCURS walk climbs past it to the true record root, because an alias inside a table is
    /// itself subject to that table's OCCURS (data-name-1 is named by SR3 as well).
    /// <para>The OCCURS test is the operand and its ANCESTORS only — never the items BETWEEN the endpoints: a table may
    /// lie inside the window (the tiler tiles it), and testing the span would wrongly reject it.</para></summary>
    private static bool ScreenRenamesOperand(DataBinder binder, DataItem owner, DataItem ren, DataItem operand, string role)
    {
        string alias = ren.DisplayName;
        string op = operand.DisplayName;
        bool ok = true;

        // SR5 — "Neither data-name-2 nor data-name-3 shall refer to an entry that is described with level-number 1, 66,
        // 77, or 88." A level-1 or level-77 entry is on the storage tree, and the owner itself (a record, or the group a
        // type was applied to) is such an entry. A level-66 entry is reachable below 2002, where the operand candidates are the
        // whole scope's and the record's own alias passes the record test. From 2002 it is off the tree the candidates come
        // from, as a level-88 entry is at every edition, and ResolveAlias asks the same rule of it.
        if (operand.Level is 1 or 66 or 77 || ReferenceEquals(operand, owner))
        {
            RefuseOperandLevel(binder, ren, role, op, operand.Level is 66 or 77 ? operand.Level : 1);
            ok = false;
        }

        // SR3 — "Data-name-1, data-name-2 and data-name-3 shall not be subject to any OCCURS clauses": the operand's
        // own OCCURS or any ancestor's (RecordLayout.OccursSubjectOf, the one "subject to an OCCURS clause" question).
        if (RecordLayout.OccursSubjectOf(operand) is { } n)
        {
            binder.Edition.Error(DiagnosticCatalog.RenamesEntryRule,
                $"'{alias}' RENAMES: {role} '{op}' is subject to an OCCURS clause"
                + (ReferenceEquals(n, operand) ? "" : $" (of '{n.DisplayName}')")
                + " " + binder.Edition.Edition.Cite(
                    "(§1985:VI.5.11.3 SR3: \"Neither data-name-2 nor data-name-3 may have an OCCURS clause in its data description entry nor be subordinate to an item that has an OCCURS clause in its data description entry.\")",
                    "(ISO §2023:13.18.45.3 SR3: \"Data-name-1, data-name-2 and data-name-3 shall not be subject to any OCCURS clauses.\")",
                    y2002: "(ISO §2002:13.16.43.2 SR3: \"Neither data-name-2 nor data-name-3 may have an OCCURS clause in its data description entry "
                    + "nor be subordinate to an item that has an OCCURS clause in its data description entry.\")",
                    y2014: "(ISO §2014:13.18.45.2 SR3: \"Neither data-name-2 nor data-name-3 may have an OCCURS clause in its data description entry "
                    + "nor be subordinate to an item that has an OCCURS clause in its data description entry.\")"));
            ok = false;
        }

        // SR6 — no operand within a CONSTANT RECORD: the alias would be a modifiable name for constant content.
        if (operand.IsWithinConstantRecord)
        {
            binder.Edition.Error(DiagnosticCatalog.RenamesEntryRule,
                $"'{alias}' RENAMES: {role} '{op}' is an entry within a record whose data description entry includes "
                + "the CONSTANT RECORD clause ("
                // The CONSTANT RECORD clause begins at COBOL-2014 (§2002 has neither it nor the rule), so its rule stands for the earlier editions.
                + binder.Edition.Edition.CiteRuleFrom2014("§2014:13.18.45.2 SR6", "§2023:13.18.45.3 SR6") + ")");
            ok = false;
        }
        return ok;
    }

    /// <summary>§2023:13.18.45.3 SR11 — "The beginning of the storage area described by data-name-3 shall not precede the
    /// beginning of the storage area described by data-name-2. The end of the storage area described by data-name-3
    /// shall follow the end of the storage area described by data-name-2. NOTE Data-name-3, therefore, cannot be
    /// subordinate to data-name-2." Both ends are asked (testing only that data-name-3 does not END before
    /// data-name-2 BEGINS is a strict subset). Extents are in BITS for a record that holds a bit item (§2023:8.5.1.6.3
    /// packs same-level bit items into shared bytes), else in bytes — the measure the tiler below uses.</summary>
    private static bool ScreenRenamesWindowOrder(DataBinder binder, DataItem ren, RenamesInfo info, Func<DataItem, (long Start, long End)> extentOf)
    {
        var (start2, end2) = extentOf(info.From!);
        var (start3, end3) = extentOf(info.Thru!);
        if (start3 >= start2 && end3 > end2) return true;
        binder.Edition.Error(DiagnosticCatalog.RenamesEntryRule,
            $"'{ren.DisplayName}' RENAMES {info.FromOperand.Name} THRU {info.ThruOperand?.Name}: "
            + (start3 < start2
                ? "the beginning of data-name-3 precedes the beginning of data-name-2"
                : "the end of data-name-3 does not follow the end of data-name-2 (data-name-3 cannot be subordinate to, "
                  + "or coincide with, data-name-2)")
            + " " + binder.Edition.Edition.Cite(
                "(§1985:VI.5.11.3 SR8: \"The beginning of the area described by data-name-3 must not be to the left of the "
                + "beginning of the area described by data-name-2. The end of the area described by data-name-3 must be to the right "
                + "of the end of the area described by data-name-2.\")",
                "(ISO §2023:13.18.45.3 SR11: \"The beginning of the storage area described by data-name-3 shall not precede the "
                + "beginning of the storage area described by data-name-2. The end of the storage area described by "
                + "data-name-3 shall follow the end of the storage area described by data-name-2.\")",
                y2002: "(ISO §2002:13.16.43.2 SR10: \"The beginning of the storage area described by data-name-3 shall not precede the "
                + "beginning of the storage area described by data-name-2. The end of the storage area described by "
                + "data-name-3 shall follow the end of the storage area described by data-name-2.\")",
                y2014: "(ISO §2014:13.18.45.2 SR11: \"The beginning of the storage area described by data-name-3 shall not precede the "
                + "beginning of the storage area described by data-name-2. The end of the storage area described by "
                + "data-name-3 shall follow the end of the storage area described by data-name-2.\")"));
        return false;
    }
}
