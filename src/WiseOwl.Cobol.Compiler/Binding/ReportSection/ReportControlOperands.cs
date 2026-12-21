// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE CAPTURE OF AN OPERAND THAT NAMES A CONTROL (DESIGN-architecture-review.md §8.3 (12), step 4): the CONTROL clause
/// (§2023:13.18.16.1, "establishes a hierarchy of control breaks for the report"), a TYPE CH/CF operand and a SUM … RESET ON operand write
/// one, and each keeps the whole written reference. The report section's binder holds it as <c>_controls</c>.
/// </summary>
internal sealed class ReportControlOperands(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>⛔ THE ONE CAPTURE OF A CONTROL-CLAUSE OPERAND REFERENCE, shared by the THREE clauses that write
    /// one: the CONTROL clause itself (§2023:13.18.16.3), a TYPE CH/CF operand (§2023:13.18.57.3 SR10) and a
    /// SUM … RESET ON operand (§2023:13.18.54.3 SR8). It keeps the WHOLE written reference — base word, IN/OF
    /// qualifiers AND reference modification — because all three clauses expressly permit the ref-mod and all
    /// three identify a control level BY the written form. Before this, all three kept only part of it
    /// (<c>KeyReference</c> drops <c>refModPart</c>; TYPE and RESET kept the bare <c>cobolWord</c>) and compared
    /// by NAME, so <c>CX(1:3)</c> and <c>CX(4:3)</c> were one operand.
    /// <para>The rule the three clauses SHARE is screened here, once — "If [data-name-1] is reference-modified,
    /// leftmost-position and length shall be integer literals" (§2023:13.18.16.3 SR4, and word-for-word in §2023:13.18.54.3 SR8
    /// and §2023:13.18.57.3 SR10) — with the CALLING clause's own <paramref name="code"/> and <paramref name="rule"/> in the message,
    /// so each site keeps its own citation. Two ref-mods are §2023:8.4.3.3.3 SR3 (the existing COBOL1630). A
    /// SUBSCRIPT is rejected outright: §2023:13.18.16.3 SR3 bars an operand subject to an OCCURS clause and
    /// §2023:8.4.2.3.3 SR2 bars a subscript on an item that has none, so no legal subscripted spelling exists — and it
    /// was being dropped on the floor exactly as the ref-mod was.</para></summary>
    internal ReportControlRef ControlOperandRef(
        Core.DataReferenceContext dref, DiagnosticDescriptor code, string where, EditionRule rule)
    {
        var operand = DataBinder.KeyReference(dref);
        var sfx = RefModBinder.ReadOperandSuffixes(dref);
        string subscript = "";
        if (sfx.Subscripts > 0)
        {
            // ⛔ COBOL-2002 ADMITS THE SUBSCRIPT: §2002:13.16.15.2 SR3 says only "Data-name-1 may be
            // qualified", and §2002:5.1.3 makes a data-name-n operand a user-defined word "including qualification and
            // subscription if needed"; §2014:13.18.16.2 SR3 ("shall not be subscripted") and §2023:13.18.16.3 SR3 took it away.
            // The same written reference names the level in a TYPE CH/CF operand and a RESET ON operand (§2002:13.16.55.2 SR10),
            // so all three admit it here, once, in any form a subscript takes (§2002:8.4.1.2.1): each GENERATE and TERMINATE
            // identifies the control data item as its first act (SubscriptedClauseOperand.Control, ReportControlModel.Held).
            if (SubscriptedClauseOperand.Control.AdmitsAt(Edition.Edition))
                subscript = SubscriptIdentity(dref, sfx.Subscript);
            else
                Edition.Error(code, $"{where} '{WrittenSource.Of(dref)}' is subscripted. A control operand may not be subject "
                    + Edition.Edition.Cite(
                        "to an OCCURS clause: data-name-1 \"may be qualified\" and its general format prints no subscript (§1985:XIII.3.7.3 SR1), "
                        + "so a subscripted control operand is never legal.",
                        "to an OCCURS clause (ISO §2023:13.18.16.3 SR3), and a subscript may be written only for an item that "
                        + "has one (§2023:8.4.2.3.3 SR2), so a subscripted control operand is never legal.",
                        y2002: "to an OCCURS clause: data-name-1 \"may be qualified\" (§2002:13.16.15.2 SR3), which this edition reads as "
                        + "admitting a subscript",
                        y2014: "to an OCCURS clause (ISO §2014:13.18.16.2 SR3, \"Data-name-1 shall not be subscripted\"), and a subscript "
                        + "may be written only for an item that has one (§2014:8.4.1.2.2 SR2), so a subscripted control operand is never legal."));
        }
        if (sfx.RefMods > 1)
            Edition.Error(DiagnosticCatalog.RefModOfRefMod, $"{where} '{WrittenSource.Of(dref)}' carries {sfx.RefMods} reference "
                + "modifications; a reference-modified item cannot itself be reference-modified (ISO §2023:8.4.3.3.3 "
                + "SR3). Compose the positions into one modifier instead.");
        else if (sfx.NonLiteral)
            Edition.Error(code, $"{where} '{WrittenSource.Of(dref)}' is reference-modified with a leftmost-position or "
                + $"length that is not an integer literal. The operand may be reference-modified, but if it is, "
                + $"leftmost-position and length shall be integer literals ({EditionInfo.Designated(rule.In(Edition.Edition))}) — the prior control has the "
                + "same data description as the slice (§2023:13.18.16.4 GR3), so its extent is fixed at compile time.");
        else if (sfx.BeyondHostLimit)
            // The literals ARE integer literals (the rule above holds), but one lies beyond the host
            // range, and the slice is laid out as the prior control's own description — the limit a written
            // integer-n that sizes or positions something meets (COBOL2427), never a saturated bound allocated.
            Edition.Error(DiagnosticCatalog.IntegerOperandBeyondLimit,
                WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.BeyondLimitMessage(where,
                    $"the reference-modification of '{WrittenSource.Of(dref)}', a leftmost-position or length that", Edition.DialectLevel));
        return new ReportControlRef(operand, subscript, sfx.Start, sfx.Length) { Written = dref };
    }

    /// <summary>The written subscripts as the identity <see cref="ReportControlRef.Subscript"/> keeps: integer literals by value, any
    /// other form by its words upper-cased (§2023:8.2) and separated by one space, a comma dropped as the separator it is (§2002:8.3.3.4).
    /// Two operands that write the same subscripts in the same words name the same control (§2002:13.16.55.2 SR10).</summary>
    private static string SubscriptIdentity(Core.DataReferenceContext dref, WrittenSubscripts written)
    {
        if (!written.NonLiteral) return string.Join(", ", written.Values);
        var group = Binding.SubscriptBinder.SubscriptGroupOf(dref)!;
        var words = ParseTreeWalk.Descendants(group).OfType<Antlr4.Runtime.Tree.ITerminalNode>()
            .Select(t => t.GetText()).Where(t => t != ",").ToList();
        if (words is ["(", .., ")"]) words = words[1..^1];
        return string.Join(" ", words.Select(w => w.ToUpperInvariant()));
    }
}
