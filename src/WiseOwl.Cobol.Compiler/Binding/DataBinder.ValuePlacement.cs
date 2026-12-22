// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ THE §2023:13.18.63.3 VALUE-CLAUSE PLACEMENT SCREEN — the rules that ask not what a VALUE clause's literal
/// is, but WHERE in the record the clause may be written, for every format that has such a rule, in one place.
///
/// <para><b>The rules.</b> §2023:13.18.63.3 SR12 (format 1): "The VALUE clause shall not be specified in a data
/// description entry that contains a REDEFINES clause or in an entry that is subordinate to an entry containing a
/// REDEFINES clause." SR16 carries it, unqualified, into format 2: "Syntax rules 10, 11,12,13,14,and 15 above
/// apply." SR25 is the condition-name twin over a different ancestor: "A format 3, 4, or 5 VALUE clause shall not
/// be specified in any data description entry that contains the CONSTANT RECORD clause, or in any data description
/// entry subordinate to a data description entry that contains the CONSTANT RECORD clause." All three are the same
/// question — does the entry, or an entry it is subordinate to, carry clause K — asked of the one ancestor chain.</para>
///
/// <para><b>Which formats reach which rule, and why the other legs are empty.</b> SR12 governs formats 1 and 2 only
/// (SR24 imports SRs 10 and 17 into format 3, never SR12), so a level-88 under a REDEFINES entry is legal and is
/// NOT screened here. SR25's format-4 leg is VACUOUS under today's grammar: a report group description entry admits
/// no CONSTANT RECORD clause (<c>reportGroupClause</c> has no such alternative), so the shape it forbids cannot be
/// written; its format-5 leg is screened with format 3's, a content-validation entry being a level-88 entry too. The
/// FORMAT-1 VALUEs of a CONSTANT RECORD's own entries are the record's content (the CONSTANT RECORD clause,
/// §2023:13.18.15) and stay legal — §2023:13.18.63.3 SR25 names formats 3, 4 and 5 only.</para>
///
/// <para>⛔ <b>SR12 bars the redefinING entry, never the redefined one.</b> The anchor a REDEFINES clause names keeps
/// its VALUE (ImageInitializer's SR12 note records the silent wrong answer that trap once produced), so the
/// predicate is the WRITTEN clause on the subject or an ancestor — <see cref="DataItem.RedefinesTargetName"/> —
/// never the storage fact <see cref="DataItem.RedefinesTarget"/>: the file section's implicit redefinitions
/// (§2023:13.18.33.4 GR3) and a SAME RECORD AREA record (§2023:12.4.6.4.4 GR2) write no clause and are not SR12's subject,
/// and a clause whose operand did not resolve is still a clause.</para>
///
/// <para><b>Why at bind, per written entry.</b> Both rules are about SOURCE ENTRIES, and the ancestor chain exists
/// the moment an entry is attached (<c>BindEntries</c> for formats 1/2, <c>BindCondition</c> for format 3) —
/// the same site the CONSTANT RECORD subordinate screens (§2023:13.16.3 SR13, §2023:13.18.40.3 SR32) use. A post-forest walk
/// would also see TYPE clones and report one written violation once per reference.</para>
///
/// <para><b>What it closes.</b> Before this screen both shapes compiled clean at every edition. A redefining
/// entry's VALUE was DISCARDED without a word — `05 B REDEFINES A PIC X(4) VALUE "ZZZZ".` displayed A's value,
/// because a redefines view never seeds the class's shared storage (only the canonical anchor does) — and a
/// condition-name under a CONSTANT RECORD was accepted and live.</para></summary>
public sealed partial class DataBinder
{
    /// <summary>§2023:13.18.63.3 SR12/SR16 — screen a format 1 or format 2 VALUE clause on a just-attached data item.</summary>
    private void ScreenItemValuePlacement(DataItem item)
    {
        bool format2 = item.TableValues is not null;
        if (item.RawValue is null && !format2) return;
        if (EntryWithClause(item, static n => n.RedefinesTargetName is not null) is not { } redefining) return;
        string subject = $"data item '{item.DisplayName}'";
        Edition.Error(DiagnosticCatalog.ValueClausePlacement, $"{subject}: the VALUE clause shall not be specified "
            + (ReferenceEquals(redefining, item)
                ? "in a data description entry that contains a REDEFINES clause"
                : $"in an entry subordinate to '{redefining.DisplayName}', which contains a REDEFINES clause")
            + " (" + Edition.Edition.CiteRule("§1985:VI.5.10.3 SR9",
                $"§2023:13.18.63.3 SR12{(format2 ? ", applied to format 2 by SR16" : "")}",
                // 2002 and 2014 state the rule once for formats 1 and 2.
                y2002: "§2002:13.16.61.2 SR10", y2014: "§2014:13.18.63.2 SR11") + ") — the redefined entry "
            + $"'{redefining.RedefinesTargetDisplayName}' is the one that may carry an initial value");
    }

    /// <summary>§2023:13.18.63.3 SR25 — screen a format 3 (condition-name) or format 5 (content-validation) VALUE clause
    /// against its conditional variable's CONSTANT RECORD ancestry. <paramref name="conditionName"/> is null for a nameless
    /// format-5 entry (§2023:13.16.2 format 4).</summary>
    private void ScreenConditionValuePlacement(string? conditionName, DataItem conditionalVariable, bool format5)
    {
        if (EntryWithClause(conditionalVariable, static n => n.IsConstantRecord) is not { } constantRecord) return;
        string subject = conditionName is null ? $"the content-validation entry of '{conditionalVariable.DisplayName}'"
            : $"condition-name '{conditionName}'";
        Edition.Error(DiagnosticCatalog.ValueClausePlacement, $"{subject}: a format {(format5 ? 5 : 3)} VALUE "
            + $"clause shall not be specified in any data description entry subordinate to '"
            + $"{constantRecord.DisplayName}', which contains the CONSTANT RECORD clause ({Edition.Edition.CiteRuleFrom2014("§2014:13.18.63.2 SR9", "§2023:13.18.63.3 SR25")})");
    }

    /// <summary>The subject itself or the nearest entry it is subordinate to that satisfies
    /// <paramref name="carries"/> — the one ancestor walk both placement rules ask.</summary>
    private static DataItem? EntryWithClause(DataItem subject, Func<DataItem, bool> carries)
    {
        for (DataItem? n = subject; n is not null; n = n.Parent)
            if (carries(n)) return n;
        return null;
    }
}
