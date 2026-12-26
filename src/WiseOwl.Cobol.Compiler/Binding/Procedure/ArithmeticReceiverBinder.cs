// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>The resultant-identifiers of an arithmetic statement: the class rule of each, its ROUNDED phrase (ISO §2023:14.7.4) and the list a
/// statement writes.</summary>
internal sealed class ArithmeticReceiverBinder(BinderContext ctx, StatementBindContext host)
{
    // Receiving references resolve through ResolveReceiving below — the ONE
    // receiving-side chokepoint: a report counter receiver is rejected at bind (LINE-COUNTER illegal per ISO
    // §2023:8.4.3.15.3 SR3; PAGE-COUNTER staged loud) instead of being SILENTLY dropped by .OfType<Place>() (§1.4).

    // ── ROUNDED phrase → rounding mode + receiver resolution (ISO §2023:14.7.4) ───────────────────────────────────

    /// <summary>The rounding mode a (possibly absent) ROUNDED phrase selects (ISO §2023:14.7.4.3). No phrase → TRUNCATION
    /// (rule 2); a bare <c>ROUNDED</c> → the program's DEFAULT ROUNDED mode (rule 1 / §2023:11.9.6 — the OPTIONS
    /// <c>DEFAULT ROUNDED MODE IS x</c> clause, defaulting to NEAREST-AWAY-FROM-ZERO when absent); an explicit
    /// <c>MODE IS x</c> → the named mode (via the shared <see cref="RoundingModes"/> mapping).</summary>
    public CobolRounding RoundingOf(Core.RoundedPhraseContext? phrase)
    {
        if (phrase is null) return CobolRounding.Truncation;
        if (phrase.roundingModeName() is { } mode)
        {
            // The explicit MODE IS phrase (and the 8-mode set) is ISO 2014+ (§2023:14.7.4); at 85/2002 a bare ROUNDED
            // means the single nearest-away-from-zero rounding. The RoundedModeIs2014 introduction gate fires on
            // RECOGNITION in the VersionConformancePass parse-arm (VisitRoundedPhrase, roundingModeName != null); 14h.4a.
            return RoundingModes.Map(mode);
        }
        return ctx.Options.DefaultRounding;
    }

    /// <summary>Whether <paramref name="p"/> is what an arithmetic statement stores a result into: an elementary numeric data item,
    /// or with <paramref name="editedOk"/> a numeric-edited one (COMPUTE's §2023:14.9.8.3 SR1, GIVING's rules); an item whose PICTURE
    /// was refused where it is declared has no category to ask. <see cref="ScreenResultant"/> reports the refusal of a written
    /// resultant; the transfer out of a numeric screen item asks this of the operand of its TO or USING clause.</summary>
    internal static bool IsResultant(Place p, bool editedOk)
    {
        if (p.DenotedItem is null || p.Item.IsGroup) return false;
        return p.Item.Pic switch
        {
            { AnalyzedCategory: null } => true,
            { AnalyzedCategory: PicCategory.Numeric, Usage: not Usage.Index } => true,
            { AnalyzedCategory: PicCategory.NumericEdited } => editedOk,
            _ => false,
        };
    }

    /// <summary>The arithmetic RESULTANT category screen: every arithmetic statement's syntax
    /// rules fix its resultants' categories — the in-place receivers (ADD TO §2023:14.9.2.3 SR2, SUBTRACT FROM
    /// §2023:14.9.44.3 SR2, MULTIPLY BY §2023:14.9.26.3 SR1, DIVIDE INTO §2023:14.9.12.3 SR1) shall be elementary NUMERIC;
    /// the GIVING resultants, DIVIDE's REMAINDER (§2023:14.9.12.3 SR2 — edited IS admitted there) and COMPUTE's
    /// identifier-1 (§2023:14.9.8.3 SR1) admit numeric or NUMERIC-EDITED. Nothing screened this before: a PIC X or
    /// group resultant compiled clean and died in StoreArith's run-time loud, where §2023:4.2.2 requires a
    /// compile-time mechanism (the SENDING side has had DA6's screen for a month). Also rejected here: an
    /// index DATA item (category numeric in the storage model, but §2023:13.18.60.3 SR10's closed reference list
    /// has no arithmetic-resultant entry) and a ref-mod slice (§2023:8.4.3.3.4 GR6 — never category numeric).
    /// <para>⛔ WHY THIS IS NOT ROUTED THROUGH <c>IntrinsicArgumentRules.IsArithmeticOperandClass</c>, ASKED AND
    /// ANSWERED (cluster-B review, sweep 478 — "a surviving fourth class-answer copy"). It is not a fourth copy:
    /// it answers a DIFFERENT question on the OTHER side of the statement. <c>IsArithmeticOperandClass</c> is
    /// §2023:8.8.1.1's SENDING question — "is this operand of class numeric" — and has no position axis, because
    /// §2023:8.8.1.1 has none. A RESULTANT's admissibility is fixed per-clause by the statement's own syntax rules and
    /// turns on an axis §2023:8.8.1.1 does not possess: numeric-edited is admitted at GIVING / DIVIDE's REMAINDER
    /// (§2023:14.9.12.3 SR2) / COMPUTE's identifier-1 (§2023:14.9.8.3 SR1) and BARRED at the in-place receivers (ADD TO
    /// §2023:14.9.2.3 SR2, SUBTRACT FROM §2023:14.9.44.3 SR2, MULTIPLY BY §2023:14.9.26.3 SR1, DIVIDE INTO §2023:14.9.12.3 SR1) —
    /// which is the <paramref name="editedOk"/> parameter. Collapsing the two would either lose that axis or
    /// smuggle a receiver rule into the sending screen. The two DO share the class vocabulary
    /// (<c>ClassOfPlace</c> / <c>ClassOfItem</c>) already, which is the part that must not fork.</para></summary>
    internal Place? ScreenResultant(Place p, Antlr4.Runtime.ParserRuleContext written, bool editedOk, EditionRule clause)
    {
        using var _ = ctx.Edition.At(written);   // the resultant's own position, not the statement's
        string refText = WrittenSource.Of(written);
        var pic = p.Item.Pic;
        // ⛔ THE IDENTITY QUESTION, ASKED ONCE. It is not `p is not RefModPlace`, a
        // route AROUND the fact that a decorated place reports the item underneath; §2023:8.4.3.3.4 GR5's
        // "unique data item that is a subset of the data item referenced by identifier-1" is what
        // Place.DenotedItem answers, for every screen that asks it, rather than once per caller.
        // ⛔ THE ANALYZED CATEGORY. A recovery profile — an entry whose PICTURE was already
        // rejected at its declaration — has no category to screen, so the resultant is admitted rather than
        // re-diagnosed as "of category Alphanumeric": the declaration's own diagnostic is the true one.
        if (IsResultant(p, editedOk)) return p;
        bool edited = p.DenotedItem is not null && !p.Item.IsGroup && pic is { AnalyzedCategory: PicCategory.NumericEdited };
        // The category words are the place's own (ItemCategory.CategoryName): a slice has the category §2023:8.4.3.3.4 GR6 gives it,
        // alphanumeric or national for a numeric or edited item and alphabetic for an alphabetic one.
        string actual = p is RefModPlace ? $"a reference-modified slice (category {ItemCategory.CategoryName(p)}, "
                + $"{ctx.Edition.Edition.Cite("§1985:IV.4.3.8.4.4 GR5", "§2023:8.4.3.3.4 GR6", y2002: "§2002:8.4.2.3.3 GR6", y2014: "§2014:8.4.2.3.3 GR6")})"
            : p.Item.IsGroup ? "a group item"
            : pic is { Usage: Usage.Index } ? $"an index data item ({ctx.Edition.Edition.CiteByChain("§2023:13.18.60.3 SR10", y2002: "§2002:13.16.58.2 SR9", y2014: "§2014:13.18.60.2 SR10")})"
            : edited ? "a numeric-edited item, which this receiver position does not admit"
            : $"of category {ItemCategory.CategoryName(p) ?? "unknown"}";
        ctx.Edition.Error(DiagnosticCatalog.ArithmeticResultantCategory,
            $"the arithmetic resultant '{refText}' is {actual}; {EditionInfo.Designated(clause.In(ctx.Edition.Edition))} requires an elementary numeric"
            + (editedOk ? " or numeric-edited" : "") + " data item");
        ctx.Data.Procedure.WithdrawReceiver(p);
        return null;
    }

    /// <summary>⛔ THE ONE CONSTRUCTION OF AN ARITHMETIC <see cref="Receiver"/>. Every arithmetic
    /// emitter stores its receivers one at a time through <c>ReceiverBracketEmitter.Receive</c>, so a receiver that is an
    /// object property has its accessors placed around ITS store (ISO §2023:14.7.7 GR4b): "Item identification for the
    /// receiving data items is done as each data item is accessed") — the CLAIM that says so is made here, where the
    /// receiver list is built, and nowhere else.</summary>
    internal Receiver ReceiverOf(Place resolved, Core.RoundedPhraseContext? rounded)
    {
        ctx.Data.Procedure.ClaimInterleavedReceiver(resolved);
        return new Receiver(resolved, RoundingOf(rounded), Rounded: rounded is not null);
    }

    /// <summary>Resolve the GIVING resultants (<c>receivingArithmeticOperand</c>s) to <see cref="Receiver"/>s, each
    /// carrying its own ROUNDED mode and screened per the caller's syntax rule (<paramref name="editedOk"/> — GIVING-style
    /// positions admit numeric-edited, in-place ones do not); an unresolvable or rejected reference is dropped after its
    /// diagnostic.</summary>
    public List<Receiver> Receivers(IEnumerable<Core.ReceivingArithmeticOperandContext> ops, bool editedOk, EditionRule clause) =>
        ops.Select(o => ResolvedReceiver(o.receivingIdentifier(), o.roundedPhrase(), editedOk, clause)).OfType<Receiver>().ToList();

    /// <summary>Resolve the Format-1 TO / FROM / BY / INTO receivers of ADD, SUBTRACT, MULTIPLY and DIVIDE (the one
    /// <c>arithmeticPhraseOperand</c> rule). The caller has asked <c>ArithmeticOperandRole</c> first, so
    /// every operand here is a receiving identifier; one that is not is dropped, never bound as a receiver.</summary>
    public List<Receiver> Receivers(IEnumerable<Core.ArithmeticPhraseOperandContext> ops, bool editedOk, EditionRule clause) =>
        ops.Select(o => ResolvedReceiver(o.receivingIdentifier(), o.roundedPhrase(), editedOk, clause)).OfType<Receiver>().ToList();

    /// <summary>Resolve the <c>COMPUTE</c> Format-1 resultants (<c>computeStore</c> = data reference + optional
    /// ROUNDED) — §2023:14.9.8.3 SR1 admits elementary numeric or numeric-edited.</summary>
    public List<Receiver> Receivers(IEnumerable<Core.ComputeStoreContext> stores) =>
        stores.Select(s => ResolvedReceiver(s.receivingIdentifier(), s.roundedPhrase(), editedOk: true, new("§1985:VI.6.8.3 SR1", "§2023:14.9.8.3 SR1", "§2002:14.8.7.2 SR1", "§2014:14.9.7.2 SR1")))
              .OfType<Receiver>().ToList();

    /// <summary>The ONE resolution of a written arithmetic receiver, for every receiver list above: the receiving
    /// identifier resolves through the receiving chokepoint, is screened against <paramref name="clause"/>, and carries
    /// its own ROUNDED phrase; null (after the diagnostic) when it does not resolve or is refused, or when the operand
    /// wrote no receiving identifier.</summary>
    private Receiver? ResolvedReceiver(Core.ReceivingIdentifierContext? written, Core.RoundedPhraseContext? rounded,
                                       bool editedOk, EditionRule clause) =>
        written is not null && host.Receiving.ResolveReceivingAtStore(written) is { } p && ScreenResultant(p, written, editedOk, clause) is { } sp
            ? ReceiverOf(sp, rounded) : null;
}
