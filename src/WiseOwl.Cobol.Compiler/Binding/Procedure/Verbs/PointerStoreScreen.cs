// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>⛔ THE §2023:14.9.39.3 RESTRICTION VERDICT OF ONE POINTER STORE — a (receiver, sender) pair whose two items are
/// already of one pointer category, held to the restriction the receiver's USAGE clause gives it (§2023:13.18.60.4
/// GR23, GR25, GR26): SR19 for a data-pointer, SR20 for a function-pointer, SR22 for a program-pointer. Every route that
/// performs such a store asks it: the SET Format 7, 8 and 9 binders, and the implicit SET of INITIALIZE … REPLACING
/// (§2023:14.9.20.4 GR4). It holds pointer rules only, so neither a SET format binder nor INITIALIZE owns a rule the
/// other asks (DESIGN-architecture-review §8.3).</summary>
internal sealed class PointerStoreScreen(BinderContext ctx, StatementBinder host)
{
    /// <summary>§2023:14.9.39.3 SR19's first and THIRD sentences over ONE identifier-5 receiver of a Format-7
    /// statement whose sender is a pointer item or a data-address-identifier. Both directions are asked here
    /// because they are one rule about one (receiver, sender) pair, and a Format-7 statement may hold
    /// several receivers — a per-statement screen would have answered for operand zero only.
    /// <para>⛔ ONE SCREEN, EVERY ARM THAT STORES INTO IDENTIFIER-5. Format 7 reaches the binder
    /// by TWO routes: <c>PtrBinder.BindSetAddress</c> (a setToStatement that spells an <c>ADDRESS OF</c> on either side) and
    /// <c>SetPointerBinder.BindSetPointer</c> (every other setToStatement, re-routed on the
    /// receivers' category — the plain <c>SET p TO q</c>). Both routes call THIS method, so an UNRESTRICTED pointer is
    /// never stored into a RESTRICTED one, which §2023:13.18.60.4 GR23's last sentence ("A restricted data-pointer shall contain
    /// only the predefined address NULL or the address of a data item of the specified type") forbids. It words the verdict
    /// of <see cref="StrongTypeModel.DataPointerStore"/>, the one predicate the argument lane
    /// (<c>PtrBinder.AddressConformanceReason</c>) asks too. A THIRD route, the implicit SET of
    /// INITIALIZE … REPLACING (<see cref="ScreenImplicitSet"/>, §2023:14.9.20.4 GR4), asks it too and
    /// names the statement and the subordinate receiver through <paramref name="implicitSet"/> — the one place the
    /// receiver is not an operand the user wrote.</para></summary>
    /// <param name="implicitSet">The words that lead the diagnostic when the store is an implicit SET (the statement,
    /// the receiver, the sender); null for a written SET, which leads with the offending operand.</param>
    internal bool ScreenPointerReceiverRestriction(
        Place receiver, string receiverText, StrongTypeModel.TypeRestriction sourceRestriction,
        string senderText, bool addressSender, string? implicitSet = null)
    {
        var receiverRestriction = StrongTypeModel.PointerRestriction(receiver.Item);
        var fault = StrongTypeModel.DataPointerStore(receiverRestriction, sourceRestriction, ctx.Edition.Edition);
        if (fault is StrongTypeModel.DataPointerStoreFault.ReceiverRestricted)
        {
            RejectRestriction(implicitSet ?? $"'{senderText}'",
                $"the receiving data-pointer is restricted to type '{receiverRestriction}', so the sender shall "
                + "be NULL or a data-pointer restricted to the same type (ISO §2023:14.9.39.3 SR19)");
            return false;
        }
        if (fault is StrongTypeModel.DataPointerStoreFault.SenderRestricted)
        {
            RejectRestriction(implicitSet ?? $"'{receiverText}'",
                $"{(addressSender ? $"ADDRESS OF '{senderText}'" : $"'{senderText}'")} is a RESTRICTED "
                + $"data-pointer of type '{sourceRestriction}' "
                + (addressSender
                   ? $"({ctx.Edition.Edition.CiteRuleByChain("§2023:8.4.3.11.4 GR2", y2002: "§2002:8.4.2.11.3 GR2", y2014: "§2014:8.4.2.11.3 GR2")} — the operand is a strongly-typed group item or a restricted pointer), "
                   : "(ISO §2023:13.18.60.4 GR23 — its USAGE POINTER clause specifies a type-name-1), ")
                + "so the receiver shall be a data-pointer restricted to the same type "
                + "(ISO §2023:14.9.39.3 SR19, third sentence)");
            return false;
        }
        return true;
    }

    /// <summary>Report a restricted-data-pointer type-safety violation. The 0869 pointer band, where the pointer statements
    /// report every other §2023:14.9.39 / §2023:14.9.3 operand rule (SR1, SR2, SR3, SR17, SR18, SR23) — these are
    /// operand rules of the same statements, so they belong to the same band rather than to new codes.</summary>
    internal void RejectRestriction(string lead, string what) =>
        ctx.Edition.Error(DiagnosticCatalog.PointerOperandShape, $"{lead}: {what}. "
            + ctx.Edition.Edition.Cite("Annex D.9.2.2", "Annex D.9.2.2", y2002: "§2002:13.16.58.3 GR15", y2014: "§2014:13.18.60.3 GR22")
            + ": a restricted data-pointer \"shall contain only the predefined address NULL or the address of a data item of the specified "
            + "type\"");

    /// <summary>⛔ THE ONE §2023:14.9.39.3 VERDICT FOR A PROGRAM- OR FUNCTION-POINTER IDENTIFIER STORED INTO A POINTER
    /// RECEIVER — the SET of one (receiver, sender) pair whose two items are already of one pointer category. Asked by
    /// SET Format 8 and Format 9 themselves and by <see cref="ScreenImplicitSet"/> (INITIALIZE … REPLACING); the
    /// BY CONTENT / BY VALUE argument lane, which §2023:14.8.2.3.3 makes "the same as if a SET statement were performed in
    /// the activating runtime element with the argument as the sending operand and the corresponding formal parameter
    /// as the receiving operand", asks the same relations of the run-time description
    /// (<c>ActivationClauses.MaySet</c>), not this member. Null when the SET is valid.
    /// <list type="bullet">
    /// <item>program-pointer — SR22: a RESTRICTED receiver needs a sender "restricted" to a program-prototype of the
    /// same signature (an unrestricted sender is associated with none); an unrestricted receiver takes any
    /// program-pointer (SR21);</item>
    /// <item>function-pointer — SR20: "The function-prototypes associated with identifier-12 and identifier-13 shall
    /// have the same signature".</item>
    /// </list>
    /// ⛔ THE DATA-POINTER ARM IS NOT HERE: SR19's three sentences are one rule over the ONE restriction model
    /// (<see cref="StrongTypeModel.PointerRestriction"/>), written once as
    /// <see cref="ScreenPointerReceiverRestriction"/>, which the Format-7 routes and
    /// <see cref="ScreenImplicitSet"/> all ask.</summary>
    internal string? PointerAssignmentReason(DataItem receiver, DataItem sender)
    {
        switch (receiver.Pic?.Category)
        {
            case PicCategory.ProgramPointer:
                // SR22 over the pair, asked of the ONE predicate every program-pointer store asks. An
                // UNRESTRICTED sender is a violation in its own right when the receiver is restricted, not a vacuous pass:
                // an unrestricted program-pointer is associated with no program-prototype (§2023:14.8.2.3.2 says the same in
                // the argument-passing direction). A prototype name the unit's tables do not hold was refused where it was
                // declared, and raises no second fault here (PrototypeSignatures.Differ).
                return ProgramPointerAssignmentReason(receiver, sender.Pic?.RestrictedPrototypeName, ctx.Symbols.Prototypes.ProgramSignatureOf(sender));
            case PicCategory.FunctionPointer:
                string? rp = receiver.Pic.RestrictedPrototypeName, sp = sender.Pic?.RestrictedPrototypeName;
                return !PrototypeSignatures.Differ(ctx.Symbols.Prototypes.FunctionSignatureOf(receiver), ctx.Symbols.Prototypes.FunctionSignatureOf(sender)) ? null
                    : $"the receiving function-pointer is restricted to function-prototype '{rp}' and the sender to "
                      + $"'{sp}', which do not have the same signature — the function-prototypes associated with "
                      + $"identifier-12 and identifier-13 shall have the same signature ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:14.9.35.2 SR20", "§2023:14.9.39.3 SR20")}; "
                      + $"{ctx.Edition.Edition.CiteFrom2014("§2014:13.18.60.3 GR25", "§2023:13.18.60.4 GR26")})";
            default:
                return null;
        }
    }

    /// <summary>SR22 over a program-pointer <paramref name="receiver"/> and a sender known by its restriction: a program-pointer
    /// item's TO phrase, or the program-prototype a program-address-identifier names (§2023:8.4.3.13.4 GR3).</summary>
    private string? ProgramPointerAssignmentReason(DataItem receiver, string? senderProto, CalleeSignature? senderSignature)
    {
        string? targetProto = receiver.Pic?.RestrictedPrototypeName;
        return PrototypeSignatures.ProgramPointerStore(PrototypeSignatures.ProgramPointerRegime.Set,
                targetProto, ctx.Symbols.Prototypes.ProgramSignatureOf(receiver), senderProto, senderSignature)
            is PrototypeSignatures.ProgramPointerStoreFault.None
            ? null
            : $"the receiving program-pointer is restricted to program-prototype '{targetProto}' and the sender "
              + $"{(senderProto is null ? "is unrestricted" : $"to '{senderProto}'")}, so the associated "
              + "program-prototypes do not have the same signature (ISO §2023:14.9.39.3 SR22; §2023:13.18.60.4 GR25)";
    }

    /// <summary>The sender of an implicit SET as a message names it: a data item, or an address-identifier.</summary>
    internal static string SenderText(BoundOperand sender) => sender switch
    {
        BoundFieldOperand field => $"'{field.Place.Item.DisplayName}'",
        BoundAddressOperand { Data: { } data } => $"ADDRESS OF '{data.Item.DisplayName}'",
        BoundAddressOperand { Program: { Prototype: { } prototype } } => $"ADDRESS OF PROGRAM {prototype}",
        BoundAddressOperand { Program: { NamePlace: { } name } } => $"ADDRESS OF PROGRAM '{name.Item.DisplayName}'",
        BoundAddressOperand { Program: { NameLiteral: { } literal } } => $"ADDRESS OF PROGRAM \"{literal}\"",
        _ => throw new InvalidOperationException($"internal: {sender.GetType().Name} is no sender of an implicit SET"),
    };

    /// <summary>⛔ THE §2023:14.9.39.3 VERDICT FOR A STORE THAT IS AN IMPLICIT SET, NOT A WRITTEN ONE — INITIALIZE …
    /// REPLACING <c>{DATA|PROGRAM|FUNCTION}-POINTER | OBJECT-REFERENCE</c> DATA BY identifier-2.
    /// §2023:14.9.20.4 GR4 makes the store, per receiving operand, "SET receiving-operand TO sending-operand", so the
    /// receiver's own restriction is asked at the receiver: §2023:13.18.60.4 GR23/GR25/GR26 say a restricted pointer "shall
    /// contain only the predefined address NULL or the address of" its type, and SR19/SR20/SR22 are where a SET is held
    /// to it; the object-reference receiver's class description is held by SR10/SR12 (<c>OoConformance</c>).
    /// The phrase-level category check (SR4) cannot ask it, because the receivers of
    /// <c>INITIALIZE g REPLACING PROGRAM-POINTER</c> are the group's program-pointers, each restricted (or not) on its own.
    /// The data-pointer arm is <see cref="ScreenPointerReceiverRestriction"/>, the Format-7 route's own; the
    /// program-pointer and function-pointer arms are <see cref="PointerAssignmentReason"/>, the Format-8/9 routes'; the
    /// object-reference arm is <c>OoBinder.ScreenObjectRefAssignment</c>, the Format-5 route's.
    /// ⛔ ALL FOUR ARMS NAME THE STATEMENT AND THE RECEIVER the same way (<paramref name="statement"/>, then
    /// "the implicit SET 'receiver' TO 'sender' (ISO §2023:14.9.20.4 GR4)"), because the receiver is a SUBORDINATE of the
    /// INITIALIZE operand the user wrote and is otherwise unfindable.
    /// A NULL sender never reaches here (it is a <c>BoundPredefinedNull</c>, not a place). True when the store is valid;
    /// otherwise the error is reported and false returned.</summary>
    internal bool ScreenImplicitSet(Place receiver, BoundOperand sender, string statement)
    {
        string recvName = receiver.Item.DisplayName;
        var address = sender as BoundAddressOperand;
        var item = (sender as BoundFieldOperand)?.Place.Item;
        // An address-identifier of another category than the receiver's was refused at the phrase (SR4's category agreement).
        if (address is not null && address.Category != receiver.Item.Pic?.Category) return false;
        string implicitSet = $"{statement} — the implicit SET '{recvName}' TO {SenderText(sender)} ({ctx.Edition.Edition.CiteRule("§2023:14.9.20.4 GR4", "§2023:14.9.20.4 GR4", y2002: "§2002:14.8.19.3 GR4", y2014: "§2014:14.9.19.3 GR4")})";
        if (receiver.Item.Pic?.Category is PicCategory.Pointer)
            return ScreenPointerReceiverRestriction(receiver, recvName,
                address?.Data is { } data ? StrongTypeModel.AddressOfRestriction(data.Item) : StrongTypeModel.PointerRestriction(item!),
                (address?.Data?.Item ?? item!).DisplayName, addressSender: address is not null, implicitSet);
        if (receiver.Item.Pic is { Category: PicCategory.ObjectReference } rpic
            && item?.Pic is { Category: PicCategory.ObjectReference } spic)
            return host.Oo.ScreenObjectRefAssignment(spic, rpic, implicitSet);
        string? fault = address?.Program is { } program
            ? ProgramPointerAssignmentReason(receiver.Item, program.Prototype, ctx.Symbols.Prototypes.ProgramSignatureOf(program))
            : PointerAssignmentReason(receiver.Item, item!);
        if (fault is not { } why) return true;
        ctx.Edition.Error(DiagnosticCatalog.PrototypePointerSignature, $"{implicitSet}: {why}");
        return false;
    }
}
