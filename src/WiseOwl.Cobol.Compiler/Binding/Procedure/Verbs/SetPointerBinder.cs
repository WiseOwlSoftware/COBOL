// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The SET Formats 7 (without an ADDRESS phrase), 8, 9 and 17: a data-, function-, program-pointer or message-tag receiver assigned NULL or another item of its category (ISO §2023:14.9.39.3 SR17, SR20, SR21, SR22, SR35): one binder of the SET format families <see cref="SetBinder"/> dispatches to (DESIGN-architecture-review §8.3).
/// <see cref="SetFormatSelection"/> chose the format before this binder runs.</summary>
internal sealed class SetPointerBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The formats this binder binds from a <c>SET … TO</c> statement: 7 (without an ADDRESS phrase), 8, 9 and 17.</summary>
    internal static bool Binds(SetFormat format) => format is SetFormat.F7 or SetFormat.F8 or SetFormat.F9 or SetFormat.F17;

    /// <summary>Bind a <c>SET receivers… TO NULL</c> (<paramref name="toNull"/>) or <c>SET receivers… TO value</c>
    /// (<paramref name="amount"/>, classified as <paramref name="sender"/>) that <see cref="SetBinder"/> selected as
    /// <paramref name="format"/>, one of <see cref="Binds"/>'s. Each format's diagnostic quotes the sender as the program spelled
    /// it: the NULL word, or the TO operand's source extent.</summary>
    internal BoundStatement BindTo(SetFormat format, Core.DataReferenceContext[] recvs, SetSender? sender,
        Core.PredefinedNullContext? toNull, Core.ArithmeticExpressionContext? amount)
    {
        string senderText = toNull is not null ? toNull.GetText()
            : WrittenSource.Of(amount ?? throw new ArgumentNullException(nameof(amount), "a SET TO value names its sending operand"));
        bool isNull = toNull is not null;
        bool selfSuper = sender?.Predefined is not null;
        return format switch
        {
            SetFormat.F7 => BindSetPointer(recvs, sender, isNull, selfSuper, senderText),
            SetFormat.F9 => BindSetProgramPointer(recvs, sender, isNull, selfSuper, senderText),
            SetFormat.F8 => BindSetFunctionPointer(recvs, sender, isNull, selfSuper, senderText),
            SetFormat.F17 => BindMessageTagSet(recvs, sender, isNull, senderText),
            _ => throw new ArgumentOutOfRangeException(nameof(format), format, "not a format SetPointerBinder binds"),
        };
    }

    /// <summary>⛔ AN INDEX-NAME OPERAND IS A CATEGORY ERROR, NEVER AN UNDEFINED NAME, and it
    /// reaches SIX operand positions, not one. The carrier re-routes — data-pointer (§2023:14.9.39 Format 7),
    /// function-pointer (Format 8), program-pointer (Format 9) — are selected by whichever operand HAS a
    /// carrier category, so an index-name can stand on the other side of any of them. Each position then
    /// resolved through <c>ctx.Refs.Resolve</c>, which answers for a DATA ITEM only, and the FIRST thing the
    /// user read was COBOL1639: "'IX' is not defined — no declaration in this source element gives the name
    /// 'IX'" — false about a name INDEXED BY declared, and it sends the reader hunting a typo. §2023:13.18.38.3 SR7
    /// closes the list of contexts that may reference an index-name and the SET statement IS one of them, as
    /// Format 1 (§2023:14.9.39.3 SR1). So the statement is still refused — for the category, which is the real
    /// reason. ONE helper, asked FIRST at every one of the six positions.</summary>
    private bool SetIndexNameOperand(Core.DataReferenceContext? dref, string position, string carrier,
                                     string cite)
    {
        if (dref is null || host.Operand.IndexFieldOf(dref) is null) return false;
        ctx.Edition.Error(DiagnosticCatalog.PointerOperandShape,
            $"SET '{WrittenSource.Of(dref)}': an index-name cannot be the {position} of a {carrier} SET — that operand "
            + $"shall be of category {carrier} ({cite}). An index-name operand belongs to Format 1, whose "
            + "receiver is a data item of class index or an integer data item ("
            + ctx.Edition.Edition.CiteRule("§1985:VI.6.23.3 SR2", "§2023:14.9.39.3 SR1", y2002: "§2002:14.8.35.2 SR1", y2014: "§2014:14.9.35.2 SR1") + ")");
        return true;
    }

    /// <summary>⛔ THE ONE RESOLUTION OF A CARRIER FORMAT'S SENDER TO THE DATA ITEM IT REFERENCES (Formats 7, 8, 9).
    /// A data reference resolves through the sending chokepoint (an index-name is refused by
    /// <see cref="SetIndexNameOperand"/> first); a function-identifier or inline method invocation already IS the
    /// data item §2023:8.4.3.2.1 / §2023:8.4.3.4.4 GR1 say it references, so its returned temporary is the answer with no
    /// second bind. A null place with a null <paramref name="refusal"/> is an identifier with NO item of its own — an
    /// intrinsic's computed value — which the caller's own category rule then refuses by name.</summary>
    private Place? CarrierSenderPlace(SetSender sender, string carrierWord, string cite, out BoundStatement? refusal)
    {
        refusal = null;
        if (sender.Ref is not { } senderRef) return sender.TemporaryItem;
        if (SetIndexNameOperand(senderRef, "sending operand", carrierWord, cite))
        {
            refusal = BoundRejected.Reported(ctx.Edition);
            return null;
        }
        var answer = host.Operand.ResolveSending(senderRef);
        if (answer.Place is { } place) return place;
        refusal = answer.Refusal(ctx.Edition);   // the resolver's answer
        return null;
    }

    /// <summary>The rule that governs a data-pointer SET (Format 7) in the edition in force: §2023:14.9.39.3 SR17;
    /// COBOL-85's SET statement (§1985:VI.6.23.2) has no data-pointer format, so there it names that standard's formats.</summary>
    private string DataPointerSetRule() => ctx.Edition.Edition.Cite(
        "§1985:VI.6.23.2, whose SET statement has no data-pointer format",
        "ISO §2023:14.9.39.2 Format 7, §2023:14.9.39.3 SR17",
        y2002: "ISO §2002:14.8.35.1 Format 7, §2002:14.8.35.2 SR17",
        y2014: "ISO §2014:14.9.35.1 Format 7, §2014:14.9.35.2 SR17");

    /// <summary>SET data-pointer assignment (§2023:14.9.39 Format 7; Phase-4b increment 1): every target shall
    /// be USAGE POINTER (COBOL0869 otherwise); the sender is the NULL figurative or another data pointer
    /// (SELF/SUPER are object-only — 0869). A pointer-item sender is screened per receiver for §2023:14.9.39.3 SR19's
    /// restricted-data-pointer rule through PtrBinder's one screen; the <c>ADDRESS OF</c>
    /// spellings reach Format 7 through <c>PtrBinder.BindSetAddress</c> (<c>SetToStatementCst.SpellsAddressPhrase</c>).</summary>
    private BoundStatement BindSetPointer(
        IReadOnlyList<Core.DataReferenceContext> targetRefs, SetSender? sender,
        bool toNull, bool senderIsSelfSuper, string? senderText = null)
    {
        if (senderIsSelfSuper)
        {
            using var atWord = ctx.Edition.At(sender?.Written);   // the refusal is about the SELF / SUPER word
            // ⛔ NAME THE RECEIVERS AND THE WORD THE PROGRAM WROTE. The statement reads
            // `SET … TO SELF/SUPER`, and the diagnostic renderer transliterates U+2026 to ASCII, so the user
            // would be shown `SET . TO SELF/SUPER` — neither the receivers they wrote nor the sender they wrote.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                $"SET {SetFormatSelection.Written(targetRefs)} TO {senderText ?? "SELF/SUPER"}: SELF and SUPER "
                + "are object references, not data pointers "
                + $"({ctx.Edition.Edition.CiteRule("§2023:14.9.39.2 Format 7", "§2023:14.9.39.2 Format 7", y2002: "§2002:14.8.35.1 Format 7", y2014: "§2014:14.9.35.1 Format 7")} — "
                + "the sender of a data-pointer SET is NULL or another pointer; "
                + "SELF and SUPER belong to Format 5, the object-reference assignment)");
        }
        var targets = new List<Place>(targetRefs.Count);
        var written = new List<Core.DataReferenceContext>(targetRefs.Count);   // the reference of each target
        bool unresolved = false;
        foreach (var t in targetRefs)
        {
            using var atReceiver = ctx.Edition.At(t);
            if (SetIndexNameOperand(t, "receiving operand", "data-pointer", DataPointerSetRule())) return BoundRejected.Reported(ctx.Edition);
            if (host.Receiving.ResolveReceivingAtStore(t) is not { } tp)
            {
                unresolved = true;   // reported by the receiving chokepoint; the other receivers and the sender report their own faults
                continue;
            }
            if (tp.Item.Pic?.Category is not PicCategory.Pointer)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET '{WrittenSource.Of(t)}': the receiving operand of a data-pointer SET shall be of category "
                    + $"data-pointer ({DataPointerSetRule()})");
            }
            targets.Add(tp);
            written.Add(t);
        }
        Place? source = null;
        if (!toNull)
        {
            // ⛔ A SENDER THAT IS NOT A REFERENCE IS SR17's BUSINESS, NOT A FEATURE GAP. The
            // format is chosen by the RECEIVERS, so a literal or an expression sender now ARRIVES here with
            // sender null — and identifier-6 "shall be of category data-pointer", which a literal is not.
            // A rejection, not BoundUnsupported, is returned here: the caller's re-route declines for exactly
            // this shape, so an unsupported result would be unreachable and the statement would fall into the
            // Format-1 arithmetic store instead.
            using var atSender = ctx.Edition.At(sender?.Written);
            if (sender is not { IsIdentifierOperand: true })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET {SetFormatSelection.Written(targetRefs)} TO {senderText}: "
                    + "identifier-6 shall be of category data-pointer — a data-pointer sender is the predefined "
                    + "address NULL, another USAGE POINTER item, a function-identifier or inline method invocation "
                    + "of category data-pointer, or ADDRESS OF an identifier, never a literal or "
                    + $"an arithmetic expression ({DataPointerSetRule()})");
            }
            var sp = CarrierSenderPlace(sender, "data-pointer", DataPointerSetRule(), out var senderRefusal);
            if (senderRefusal is not null) return senderRefusal;
            if (sp?.Item.Pic?.Category is not PicCategory.Pointer)
            {
                // ⛔ NAME THE RECEIVERS. The message must not open `SET … TO 'x'`: the diagnostic
                // renderer transliterates U+2026 to ASCII, so what the user would read is `SET . TO 'WS-N'`
                // — a statement nobody wrote. The receivers are in hand.
                // The message carries no "ADDRESS OF senders are a later increment" tail: `SET p TO ADDRESS OF x` binds through PtrBinder's sender
                // form, so there is no non-support to name.
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET {SetFormatSelection.Written(targetRefs)} TO "
                    + $"'{sender.Text}': a data-pointer sender shall be the predefined address NULL, "
                    + "another USAGE POINTER item, a function-identifier or inline method invocation of category "
                    + $"data-pointer, or ADDRESS OF an identifier ({ctx.Edition.Edition.CiteRule("§2023:14.9.39 Format 7", "§2023:14.9.39 Format 7", y2002: "§2002:14.8.35 Format 7", y2014: "§2014:14.9.35 Format 7")})");
            }
            source = sp;
            // ⛔ THE THIRD ARM. §2023:14.9.39.3 SR19 — "If identifier-5 references a restricted
            // data-pointer, identifier-6 shall be the predefined address NULL or shall reference a data-pointer
            // restricted to the same type" — and its unnumbered continuation ("If identifier-6 references a
            // restricted data-pointer, either identifier-5 shall reference a data-pointer restricted to the same
            // type …") are one rule about each (receiver, sender) pair, asked through the ONE PointerStoreScreen, the
            // same call BindSetAddress makes for its identifier-5 receivers. This route checks more than the
            // category: otherwise `SET P TO R` would store an unrestricted address into a restricted data-pointer. TO NULL
            // (the branch not taken here) is admitted by SR19's own words.
            var senderRestriction = StrongTypeModel.PointerRestriction(sp.Item);
            for (int i = 0; i < targets.Count; i++)
            {
                if (!host.PointerStore.ScreenPointerReceiverRestriction(targets[i], WrittenSource.Of(written[i]),
                        senderRestriction, sender.Text, addressSender: false, writtenSender: sender.Written))
                    return BoundRejected.Reported(ctx.Edition);
            }
        }
        if (unresolved) return BoundRejected.Reported(ctx.Edition);
        ctx.Data.Procedure.ClaimInterleavedReceiver(targets);   // GR12: each identified immediately before its store
        // Every receiver on THIS route is identifier-5 (§2023:14.9.39.3 SR17) — the `ADDRESS OF data-name-1`
        // spelling of the printed brace reaches Format 7 through PtrBinder.BindSetAddress instead, and
        // both routes build the SAME receiver list so GR12 and GR13 stay one loop in the emitter.
        return new BoundSetPointer([.. targets.Select(t => new BoundPointerReceiver(t, null))], source, toNull);
    }

    /// <summary>SET message-tag assignment (ISO §2023:14.9.39.2 Format 17; SR35 — "Data-name-4 and data-name-5 shall be
    /// message-tag data items"): <c>SET data-name-4 TO { data-name-5 | NULL }</c> over the
    /// <c>MessageTag</c> carrier, the Format-9 twin. The sender is NULL or another message-tag item.
    /// <para>⛔ DATA-NAME-4 IS THE RECEIVER IN BOTH RULES (the owner-approved reading, docs/CONFORMANCE.md D-SET17;
    /// DESIGN-message-control.md §0 Q1). The printed format makes data-name-4 the receiver, while §2023:14.9.39.4 GR40 says
    /// "If data-name-5 is specified, the content of data-name-4 is moved to data-name-5" and GR41 "If NULL is specified,
    /// the content of data-name-5 shall be set to that of the null value", which names an operand that is not
    /// written when NULL is. The format, every other SET format and §2023:14.9.39.1 ("setting the content of a message-tag
    /// data item to NULL or another message-tag") agree on the receiver, so the two rules are read as misprints.</para>
    /// <para>The printed format has ONE receiving operand (no repetition, unlike Formats 7, 8 and 9), so a list of
    /// receivers is refused.</para>
    /// <para>⛔ BELOW 2023 THE STATEMENT DOES NOT REACH HERE WHEN THE GATE REFUSED IT:
    /// <c>StatementBinder.BindStatement</c> binds a statement naming a gated message-tag item to a no-op for every verb and
    /// every SET format (<c>GatedMessageTagScreen.NamesGatedMessageTag</c>), so the SR35 class refusals below speak only where the usage
    /// exists, or where the operand is imported and so ungated (§2023:8.4.3.9.2).</para></summary>
    private BoundStatement BindMessageTagSet(
        IReadOnlyList<Core.DataReferenceContext> receivers, SetSender? sender, bool toNull, string senderText)
    {
        string written = SetFormatSelection.Written(receivers);
        if (receivers.Count != 1)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                $"SET {written} TO {senderText}: a message-tag SET names exactly one receiving data-name-4 "
                + "(ISO §2023:14.9.39.2 Format 17 prints no repetition of the receiving operand)");
        var t = receivers[0];
        using var atReceiver = ctx.Edition.At(t);
        if (SetIndexNameOperand(t, "receiving operand", "message-tag", "ISO §2023:14.9.39 Format 17, §2023:14.9.39.3 SR35")) return BoundRejected.Reported(ctx.Edition);
        if (host.Receiving.ResolveReceiving(t) is not { } target) return BoundRejected.Reported(ctx.Edition);   // reported by the receiving chokepoint
        if (target.Item.Pic?.Category is not PicCategory.MessageTag)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                $"SET '{WrittenSource.Of(t)}': the receiving operand of a message-tag SET shall be a message-tag data item "
                + "(ISO §2023:14.9.39.3 SR35 — \"Data-name-4 and data-name-5 shall be message-tag data items\")");
        Place? source = null;
        if (!toNull)
        {
            using var atSender = ctx.Edition.At(sender?.Written);
            if (sender is not { IsIdentifierOperand: true })
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET {written} TO {senderText}: data-name-5 shall be a message-tag data item — the sender of a "
                    + "message-tag SET is NULL or another message-tag item, never a literal or an arithmetic expression "
                    + "(ISO §2023:14.9.39.2 Format 17, §2023:14.9.39.3 SR35)");
            var sp = CarrierSenderPlace(sender, "message-tag", "ISO §2023:14.9.39 Format 17, §2023:14.9.39.3 SR35", out var senderRefusal);
            if (senderRefusal is not null) return senderRefusal;
            if (sp?.Item.Pic?.Category is not PicCategory.MessageTag)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET {written} TO '{sender.Text}': data-name-5 shall be a message-tag data item or NULL "
                    + "(ISO §2023:14.9.39.3 SR35 — \"Data-name-4 and data-name-5 shall be message-tag data items\")");
            source = sp;
        }
        return new BoundSetMessageTag(target, source, toNull);
    }

    /// <summary>SET program-pointer assignment (ISO §2023:14.9.39 Format 9; SR21 — every target AND the sender
    /// shall be category program-pointer; SR22 — a RESTRICTED receiver's prototype and the sender's shall have the same
    /// signature): <see cref="BindSetPrototypedPointer"/> over the ProgramPointer carrier. The sender is NULL or another
    /// program-pointer; SELF/SUPER are object references (0869).</summary>
    private BoundStatement BindSetProgramPointer(
        IReadOnlyList<Core.DataReferenceContext> targetRefs, SetSender? sender,
        bool toNull, bool senderIsSelfSuper, string? senderText = null) =>
        BindSetPrototypedPointer(PrototypedPointerFormat.ProgramPointer, targetRefs, sender, toNull, senderIsSelfSuper, senderText);

    /// <summary>SET function-pointer assignment (ISO §2023:14.9.39.2 Format 8; §2023:14.9.39.3 SR20 — every target AND the
    /// sender shall be category function-pointer, the sender may be the predefined address NULL, and "the
    /// function-prototypes associated with identifier-12 and identifier-13 shall have the same signature"):
    /// <see cref="BindSetPrototypedPointer"/> over the FunctionPointer carrier..</summary>
    private BoundStatement BindSetFunctionPointer(
        IReadOnlyList<Core.DataReferenceContext> targetRefs, SetSender? sender,
        bool toNull, bool senderIsSelfSuper, string? senderText = null) =>
        BindSetPrototypedPointer(PrototypedPointerFormat.FunctionPointer, targetRefs, sender, toNull, senderIsSelfSuper, senderText);

    /// <summary>⛔ THE ONE BINDING OF A SET OF A POINTER THAT A PROTOTYPE MAY RESTRICT — Format 9 (program-pointer, SR21/SR22) and
    /// Format 8 (function-pointer, SR20) of ISO §2023:14.9.39 are one statement over two carriers (
    /// "SR20 and SR22 are ONE rule over TWO carriers; write it once"). Every receiver and the sender shall be of
    /// <paramref name="format"/>'s category; the sender is NULL or an identifier of that category, never SELF/SUPER (Format 5's)
    /// nor a literal or an arithmetic expression; and each receiver and the sender are held to the same-signature
    /// rule by <see cref="PointerStoreScreen.PointerAssignmentReason"/>, which knows the one asymmetry (SR22 binds only a RESTRICTED program-pointer
    /// receiver, SR20 every function-pointer). <paramref name="format"/> carries what the two formats spell differently.</summary>
    private BoundStatement BindSetPrototypedPointer(PrototypedPointerFormat format,
        IReadOnlyList<Core.DataReferenceContext> targetRefs, SetSender? sender,
        bool toNull, bool senderIsSelfSuper, string? senderText)
    {
        if (senderIsSelfSuper)
        {
            using var atWord = ctx.Edition.At(sender?.Written);   // the refusal is about the SELF / SUPER word
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                $"SET {SetFormatSelection.Written(targetRefs)} TO {senderText ?? "SELF/SUPER"}: SELF and SUPER "
                + $"are object references, not {format.Plural} "
                + $"({format.General(ctx.Edition.Edition)} — the sender of a {format.Kind} SET is NULL, another "
                + $"{format.Kind}, or {format.AddressSender}; SELF and SUPER belong to Format 5, "
                + "the object-reference assignment)");
        }
        string rules = format.Rules(ctx.Edition.Edition);
        var targets = new List<Place>(targetRefs.Count);
        bool unresolved = false;
        foreach (var t in targetRefs)
        {
            using var atReceiver = ctx.Edition.At(t);
            if (SetIndexNameOperand(t, "receiving operand", format.Kind, rules)) return BoundRejected.Reported(ctx.Edition);
            if (host.Receiving.ResolveReceivingAtStore(t) is not { } tp)
            {
                unresolved = true;   // reported by the receiving chokepoint; the other receivers and the sender report their own faults
                continue;
            }
            if (tp.Item.Pic?.Category != format.Carrier)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET '{WrittenSource.Of(t)}': the receiving operand of a {format.Kind} SET shall be USAGE "
                    + $"{UsageFamilies.UsageWord(format.Usage)} ({format.ReceiverRules(ctx.Edition.Edition)})");
            }
            targets.Add(tp);
        }
        Place? source = null;
        if (!toNull)
        {
            using var atSender = ctx.Edition.At(sender?.Written);
            if (sender is not { IsIdentifierOperand: true })   // SR20 / SR21 over a literal / expression sender
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET {SetFormatSelection.Written(targetRefs)} TO {senderText}: "
                    + $"{format.SenderIdentifier} shall be of category {format.Kind} — a {format.Kind} sender is NULL, "
                    + $"another USAGE {UsageFamilies.UsageWord(format.Usage)} item, a function-identifier or inline method invocation of "
                    + $"category {format.Kind}, or {format.AddressSender}, "
                    + $"never a literal or an arithmetic expression ({format.General(ctx.Edition.Edition)}, {format.Rule(ctx.Edition.Edition)})");
            }
            var sp = CarrierSenderPlace(sender, format.Kind, rules, out var senderRefusal);
            if (senderRefusal is not null) return senderRefusal;
            if (sp?.Item.Pic?.Category != format.Carrier)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    // ⛔ NAME THE RECEIVERS: the renderer transliterates U+2026 to ASCII, so
                    // `SET … TO 'x'` would reach the user as `SET . TO 'x'` — a statement nobody wrote.
                    $"SET {SetFormatSelection.Written(targetRefs)} TO "
                    + $"'{sender.Text}': a {format.Kind} sender shall be NULL, another "
                    + $"USAGE {UsageFamilies.UsageWord(format.Usage)} item, a function-identifier or inline method invocation of category "
                    + $"{format.Kind}, or {format.AddressSender} "
                    + $"({format.ReceiverRules(ctx.Edition.Edition)} / {format.AddressIdentifierClause(ctx.Edition.Edition)})");
            }
            source = sp;
            // SR20's last sentence and SR22, over every receiver: the associated prototypes shall have the same signature.
            // §2023:13.18.60.4 GR25/GR26 make "associated" a compile-time fact — every restricted pointer carries the prototype
            // its unbracketed TO phrase names.
            foreach (var t in targets)
                if (host.PointerStore.PointerAssignmentReason(t.Item, sp.Item) is { } why)
                    return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PrototypePointerSignature,
                        $"SET '{t.Item.DisplayName}' TO '{sp.Item.DisplayName}': {why}");
        }
        if (unresolved) return BoundRejected.Reported(ctx.Edition);
        ctx.Data.Procedure.ClaimInterleavedReceiver(targets);   // GR14 and GR16: each identified immediately before its store
        return format.Bind(targets, source, toNull);
    }

    /// <summary>How each edition numbers one of the two formats: its format number, its syntax rule, and the clause of the address-identifier
    /// that sends it (the 2014 edition introduced function-pointers, so COBOL-2002 has no format of its own for that carrier and
    /// prints the introducing edition's, P2.3a (a)). SET's general format is §2023:14.9.39.2, §2002:14.8.35.1, §2014:14.9.35.1; its syntax
    /// rules are §2023:14.9.39.3, §2002:14.8.35.2, §2014:14.9.35.2.</summary>
    private sealed record EditionRules(
        string Format2023, string Rule2023, string AddressClause2023,
        string? Format2002, string? Rule2002, string? AddressClause2002,
        string Format2014, string Rule2014, string AddressClause2014);

    /// <summary>What SET Format 9 and Format 8 (<see cref="BindSetPrototypedPointer"/>) spell differently: the carrier's
    /// category, its word and its usage, the format and its rule, the sender identifier's name, the address-identifier sender
    /// (§2023:8.4.3.13 program-address-identifier, §2023:8.4.3.12 function-address-identifier) and the bound statement.</summary>
    private sealed record PrototypedPointerFormat(
        PicCategory Carrier, string Kind, Usage Usage, EditionRules Numbering, string SenderIdentifier, string AddressSender,
        Func<IReadOnlyList<Place>, Place?, bool, BoundStatement> Bind)
    {
        public static readonly PrototypedPointerFormat ProgramPointer = new(PicCategory.ProgramPointer,
            "program-pointer", Usage.ProgramPointer,
            new("Format 9", "SR21", "§2023:8.4.3.13", "Format 8", "SR20", "§2002:8.4.2.12", "Format 9", "SR21", "§2014:8.4.2.13"),
            "identifier-8", "an ENTRY program-address-identifier",
            static (targets, source, toNull) => new BoundSetProgramPointer(targets, source, toNull));

        public static readonly PrototypedPointerFormat FunctionPointer = new(PicCategory.FunctionPointer,
            "function-pointer", Usage.FunctionPointer,
            new("Format 8", "SR20", "§2023:8.4.3.12", null, null, null, "Format 8", "SR20", "§2014:8.4.2.12"),
            "identifier-13", "an ADDRESS OF FUNCTION function-address-identifier",
            static (targets, source, toNull) => new BoundSetFunctionPointer(targets, source, toNull));

        /// <summary>The citation of the edition in force, of the three spellings of one rule. COBOL-2002 takes the 2014 one for a
        /// carrier it has no format of (<see cref="EditionRules"/>): its own numbers there are another carrier's rules.</summary>
        private string InForce(EditionInfo e, string later, string y2002, string y2014) =>
            e.Choose(later, later, y2002: Numbering.Format2002 is null ? y2014 : y2002, y2014: y2014);

        /// <summary>SET's general format of this carrier, as the edition in force prints it (<c>ISO §2023:14.9.39.2 Format 9</c>).</summary>
        public string General(EditionInfo e) => InForce(e, $"ISO §2023:14.9.39.2 {Numbering.Format2023}",
            $"ISO §2002:14.8.35.1 {Numbering.Format2002}", $"ISO §2014:14.9.35.1 {Numbering.Format2014}");

        /// <summary>The syntax rule of this carrier's SET format (<c>§2023:14.9.39.3 SR21</c>).</summary>
        public string Rule(EditionInfo e) => InForce(e, $"§2023:14.9.39.3 {Numbering.Rule2023}",
            $"§2002:14.8.35.2 {Numbering.Rule2002}", $"§2014:14.9.35.2 {Numbering.Rule2014}");

        /// <summary>The general format and the syntax rule, as one citation list (<c>ISO §2023:14.9.39 Format 9, §2023:14.9.39.3 SR21</c>).</summary>
        public string Rules(EditionInfo e) => InForce(e,
            $"ISO §2023:14.9.39 {Numbering.Format2023}, §2023:14.9.39.3 {Numbering.Rule2023}",
            $"ISO §2002:14.8.35.1 {Numbering.Format2002}, §2002:14.8.35.2 {Numbering.Rule2002}",
            $"ISO §2014:14.9.35.1 {Numbering.Format2014}, §2014:14.9.35.2 {Numbering.Rule2014}");

        /// <summary>The receiving operand's rule with the format beside it where the format's own rule is the one cited
        /// (<c>ISO §2023:14.9.39.3 SR21, Format 9</c>; the function-pointer carrier cites its rule alone).</summary>
        public string ReceiverRules(EditionInfo e) => Carrier == PicCategory.ProgramPointer
            ? InForce(e,
                $"ISO §2023:14.9.39.3 {Numbering.Rule2023}, {Numbering.Format2023}",
                $"ISO §2002:14.8.35.2 {Numbering.Rule2002}, {Numbering.Format2002}",
                $"ISO §2014:14.9.35.2 {Numbering.Rule2014}, {Numbering.Format2014}")
            : InForce(e, $"ISO §2023:14.9.39.3 {Numbering.Rule2023}",
                $"ISO §2002:14.8.35.2 {Numbering.Rule2002}", $"ISO §2014:14.9.35.2 {Numbering.Rule2014}");

        /// <summary>The clause of the address-identifier that may send this carrier (<c>§2023:8.4.3.13</c>).</summary>
        public string AddressIdentifierClause(EditionInfo e) =>
            InForce(e, Numbering.AddressClause2023, Numbering.AddressClause2002 ?? Numbering.AddressClause2014, Numbering.AddressClause2014);

        /// <summary>The carrier named in prose as a plural noun ("program pointers").</summary>
        public string Plural => Kind.Replace('-', ' ') + "s";
    }
}
