// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>The operand rules of the CORRESPONDING phrase, stated per statement by a <see cref="CorrespondingOperandRule"/> row.</summary>
internal sealed class CorrespondingRules(EditionContext edition)
{
    /// <summary>The CORRESPONDING group-operand rule, ONE screen for its three spellings, each
    /// asked as ITS OWN <see cref="CorrespondingOperandRule"/> row rather than as a shared approximation:
    /// MOVE §2023:14.9.25.3 SR12 — "Identifier-3 and identifier-4 shall specify group data items and shall not be
    /// reference-modified" — and ADD §2023:14.9.2.3 SR6 / SUBTRACT §2023:14.9.44.3 SR6 — "Identifier-4 and identifier-5
    /// shall be alphanumeric group items, national group items, variable-length groups, or strongly-typed group
    /// items and shall not be described with level-number 66." The two spellings differ (only the arithmetic
    /// ones exclude level-66 and enumerate the admitted group kinds), so the message names the rule the CALLER
    /// is under rather than reciting all three at everyone.
    /// <para>⛔ THE ADMITTED KINDS ARE A SET, AND THE SCREEN ASKS THE SET. This read
    /// <c>if (item.IsGroup) return true;</c> — a boolean where SR6 names FOUR of the five group kinds — so a
    /// <c>GROUP-USAGE BIT</c> group was admitted to ADD and SUBTRACT CORRESPONDING, and the statement then ran
    /// as a SILENT NO-OP: §2023:14.7.6 GR3 requires both items of an implied pair to be numeric and every child of
    /// a bit group is category boolean, which is precisely WHY SR6 leaves bit groups out. MEASURED at
    /// <c>--std 2023</c>: <c>SUBTRACT CORRESPONDING SRC FROM DST</c> over two <c>GROUP-USAGE BIT</c> groups
    /// compiled, ran and changed nothing. MOVE's SR12 admits every group kind — NOTE 5 under §2023:14.9.25.4 GR11
    /// processes bit and national groups "as group items" for MOVE CORRESPONDING — so the fix is NOT a stricter
    /// screen for all three verbs but the rule's own set, per verb.</para>
    /// <para>⛔ AND THE LEVEL-66 ARM IS SR6'S, NOT SR12'S. Its message quoted "shall not be described with
    /// level-number 66" under whatever <c>clause</c> the caller passed, so a <c>MOVE CORRESPONDING</c> over a
    /// RENAMES entry attributed to §2023:14.9.25.3 SR12 eight words SR12 does not contain — a citation that passes
    /// <c>cite.py --check</c> on the arithmetic spelling and is false on the MOVE one. ("A RENAMES entry is not a group data item" is not an SR12 reason either: false
    /// for the THROUGH form, which GR2 makes one.)</para>
    /// <para>⛔ THE LEVEL-66 CASE GETS ITS OWN REASON — AND ONLY WHERE THE RULE GIVES ONE. The
    /// arithmetic SR6 excludes level 66 BY NAME, asked of <see cref="Place.DenotedItem"/> so the non-THROUGH
    /// alias (which resolves to data-name-2's place) cannot slip past it. MOVE's SR12 names no level number: a
    /// THROUGH alias IS an alphanumeric group item (§2023:13.18.45.4 GR2) and is admitted, and a non-THROUGH alias is
    /// judged by data-name-2's attributes (GR1).</para>
    /// <para>⛔ AND THE OPERAND IS A <see cref="Place"/>, NOT A <see cref="DataItem"/>, BECAUSE SR12's SECOND
    /// HALF IS ABOUT THE REFERENCE. "…and shall not be reference-modified" cannot be asked of
    /// the resolved item: a reference modifier rides on the <see cref="RefModPlace"/> DECORATOR and
    /// <c>PlaceDecorator.Item</c> answers with the INNER item, so a ref-modified group would pass the group test
    /// and the prohibition would go unchecked. The access-path factory (<c>CorrOperand.Create</c>'s default arm) is no substitute: its
    /// storage-shape message names neither the rule nor reference modification, and as it switches on <c>Place.Undecorated</c>,
    /// <c>MOVE CORRESPONDING G1(1:3) TO G2</c> would silently move the WHOLE group with the modifier discarded. The
    /// arithmetic spellings need no separate rule for it: §2023:8.4.3.3.4 GR6 makes the result of reference
    /// modification an ELEMENTARY data item ("The unique data item is considered to be an elementary data item
    /// without the JUSTIFIED clause"), which is none of the four group kinds their SR6 admits.</para></summary>
    /// <param name="operand">The resolved operand, DECORATIONS INTACT.</param>
    /// <param name="refText">The operand as written, for the message.</param>
    /// <param name="rule">The CALLER's own row — its clause, its admitted group kinds, and whether its text
    /// names level-66 (see <see cref="CorrespondingOperandRule"/>).</param>
    /// <returns>true when the operand is admitted.</returns>
    public bool CheckCorrespondingGroupOperand(Place operand, string refText, CorrespondingOperandRule rule)
    {
        using var atOperand = edition.On(operand);
        for (Place p = operand; p is PlaceDecorator d; p = d.Inner)
            if (d is RefModPlace)
            {
                edition.Error(DiagnosticCatalog.StatementOperandRule,
                    $"{rule.Verb} CORRESPONDING operand '{refText}' is reference-modified — the operands of a "
                    + "CORRESPONDING statement are group items, and reference modification yields an "
                    + "elementary data item ("
                    + edition.Edition.Cite(
                        "§1985:IV.4.3.8.4.4 GR2: the item \"is operated upon for purposes of reference modification as if it were "
                        + "redefined as an alphanumeric data item\"",
                        "ISO §2023:8.4.3.3.4 GR6: \"The unique data item is considered to be an elementary data item without the JUSTIFIED clause\"",
                        "ISO §2002:8.4.2.3.3 GR6: \"The unique data item is considered to be an elementary data item without the JUSTIFIED clause\"",
                        "ISO §2014:8.4.2.3.3 GR6: \"The unique data item is considered to be an elementary data item without the JUSTIFIED clause\"")
                    + $"), so it is not one ({EditionInfo.Designated(rule.ClauseAt(edition.Edition))}). "
                    + "Name the group itself, or MOVE the modified reference to a matching item.");
                return false;
            }
        // ⛔ THE 1985 TEXT FORBIDS WHAT THE LATER EDITIONS' VERB RULES DO NOT, FOR ALL THREE VERBS.
        // §1985:VI.6.4.3 GR3 — "The description of D1 and D2 must not contain level-number 66, 77, or 88 or the USAGE
        // IS INDEX clause" — governs MOVE, ADD and SUBTRACT CORRESPONDING alike, so it is asked of every row at COBOL-85
        // and is the edition rule beside the per-verb rows, not a row's field. Level 77 and 88 never name a group, so
        // what reaches here is a level-66 entry (the DENOTED item, as below) and a group whose OWN entry
        // carries the USAGE IS INDEX clause (a group's USAGE reaches its elementary items, not a subordinate group:
        // §2023:13.18.60.4 GR1).
        if (edition.Edition.CorrespondingBarsRenamesAndIndex && Level85Forbidden(operand) is { } what)
        {
            edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{rule.Verb} CORRESPONDING operand '{refText}' {what} — \"The description of D1 and D2 must not "
                + "contain level-number 66, 77, or 88 or the USAGE IS INDEX clause\" (§1985:VI.6.4.3 GR3)");
            return false;
        }
        // ⛔ "DESCRIBED WITH LEVEL-NUMBER 66" IS AN IDENTITY QUESTION, SO IT ASKS THE DENOTED ITEM.
        // The non-THROUGH alias resolves to data-name-2's own place (§2023:13.18.45.4 GR1), whose Item is data-name-2 —
        // asked of Item, `ADD CORRESPONDING ALIAS-OF-GROUP TO G` passed SR6's "shall not be described with
        // level-number 66" because the entry it asked about was the 05, not the 66. DenotedItem is the entry the
        // NAME denotes (Place.DenotesAs), for both RENAMES forms.
        if (rule.ExcludesLevel66 && operand.DenotedItem?.Renames is not null)
        {
            edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{rule.Verb} CORRESPONDING operand '{refText}' is described with level-number 66 — the "
                + $"operands \"shall not be described with level-number 66\" ({EditionInfo.Designated(rule.ClauseAt(edition.Edition))})");
            return false;
        }
        // ⛔ AND WHERE THE RULE DOES NOT NAME LEVEL 66, A LEVEL-66 ENTRY IS JUDGED BY WHAT IT IS.
        // MOVE's SR12 asks only for "group data items", and §2023:13.18.45.4 GR2 — "When the THROUGH phrase is
        // specified, data-name-1 defines an alphanumeric group item that includes all elementary items" — makes a
        // THROUGH alias exactly that; GroupKindsOf answers Alphanumeric for it. Refusing EVERY
        // level-66 operand by name under SR12 would reject legal source, as SR12 names no level number. The
        // non-THROUGH alias takes data-name-2's attributes (GR1), so it is a group exactly when data-name-2 is.
        DataItem item = operand.Item;
        GroupKinds kinds = ItemCategory.GroupKindsOf(item);
        if ((kinds & rule.Admitted) != GroupKinds.None) return true;
        if (kinds is GroupKinds.None)
        {
            ReportElementaryCorrespondingOperand(refText, rule);
            return false;
        }
        edition.Error(DiagnosticCatalog.StatementOperandRule,
            // The kind IS a group kind, and the rule names a narrower set: say which kind it is and which the
            // rule admits, because "shall be group items" would be a false explanation of a group's refusal.
            $"{rule.Verb} CORRESPONDING operand '{refText}' is {ItemCategory.Face(item, edition.Edition)} — the operands shall "
              + $"be {ItemCategory.Spell(rule.Admitted)} ({EditionInfo.Designated(rule.ClauseAt(edition.Edition))})");
        return false;
    }

    /// <summary>The refusal of an elementary operand of a CORRESPONDING statement, an intrinsic function's value included.</summary>
    public void ReportElementaryCorrespondingOperand(string refText, CorrespondingOperandRule rule) =>
        edition.Error(DiagnosticCatalog.StatementOperandRule,
            $"{rule.Verb} CORRESPONDING operand '{refText}' is an elementary item — both operands shall be "
            + $"group items ({EditionInfo.Designated(rule.ClauseAt(edition.Edition))})");

    /// <summary>What in the operand's description §1985:VI.6.4.3 GR3 forbids, as a phrase for the message, or null.</summary>
    private static string? Level85Forbidden(Place operand)
    {
        if (operand.DenotedItem?.Renames is not null) return "is described with level-number 66";
        // The operand's OWN entry only: a group-level USAGE "applies to each elementary item in the
        // group" (§1985:VI.5.14.4 GR1), not to a subordinate group, whose own entry carries no USAGE clause.
        if (operand.Item.Written?.Get<WrittenUsageClause>()?.Usage is Usage.Index) return "is described with the USAGE IS INDEX clause";
        return null;
    }
}
