// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The SET Formats 8 and 9 with an address sender: ENTRY, ADDRESS OF FUNCTION and ADDRESS OF PROGRAM (ISO §2023:8.4.3.12, §2023:8.4.3.13): one binder of the SET format families <see cref="SetBinder"/> dispatches to (DESIGN-architecture-review §8.3).
/// <see cref="SetFormatSelection"/> chose the format before this binder runs.</summary>
internal sealed class SetAddressBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary><c>SET function-pointer… TO ADDRESS OF FUNCTION {function-prototype-name-1 | identifier-1}</c> —
    /// ISO §2023:14.9.39.2 Format 8 with the §2023:8.4.3.12 function-address-identifier as its sender. Without this the
    /// category has no non-NULL value it can ever hold.
    /// <para>The operand is bound by <see cref="AddressIdentifierBinder.BindFunctionAddress"/>, which tells the two braced
    /// arms apart. The prototype arm resolves at COMPILE time, so §2023:8.4.3.12.4 GR3 ("the function-address-identifier has the
    /// characteristics of a function-pointer restricted to function-prototype-name-1") puts it straight into
    /// SR20's same-signature compare here; the identifier arm names the function at RUN time (GR1 a), which is
    /// exactly the case §2023:14.9.39.4 GR14's EC-FUNCTION-PTR-INVALID screen exists for.</para></summary>
    internal BoundStatement BindSetFunctionAddress(Core.SetFunctionAddressStatementContext sfa)
    {
        // ⚠ `drefs` IS the receiving-operand list and nothing else: the function-address-identifier is its own
        // grammar RULE (§2023:8.4.3.12.2 is an identifier format), so its operand lives under `fai`, exactly as the
        // program-address-identifier's does under BindSetProgramAddress.
        // Below COBOL 2014 the sender's format is refused, and no SET rule of a later edition is asked.
        if (host.AddressId.RefusedByEdition(sfa.functionAddressIdentifier())) return BoundRejected.Reported(ctx.Edition);
        var drefs = SetFormatSelection.Receivers(sfa.setReceivingIdentifier());
        var fai = sfa.functionAddressIdentifier();
        if (drefs.Length < 1)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "SET TO ADDRESS OF FUNCTION with no receiving operand (ISO §2023:14.9.39.2)");
        var targets = new List<Place>(drefs.Length);
        foreach (var dref in drefs)
        {
            using var atReceiver = ctx.Edition.At(dref);
            if (host.Receiving.ResolveReceivingAtStore(dref) is not { } tp) return BoundRejected.Reported(ctx.Edition);   // reported by the receiving chokepoint
            if (tp.Item.Pic?.Category is not PicCategory.FunctionPointer)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET '{WrittenSource.Of(dref)}': the receiving operand of SET … TO ADDRESS OF FUNCTION shall be "
                    + $"USAGE FUNCTION-POINTER ({FunctionPointerSetRule} / "
                    + $"{ctx.Edition.Edition.CiteFrom2014("§2014:8.4.2.12.3 GR1", "§2023:8.4.3.12.4 GR1")})");
            }
            targets.Add(tp);
        }
        ctx.Data.Procedure.ClaimInterleavedReceiver(targets);   // GR14: each identified immediately before its store
        // ⛔ SR20 IS ASKED OF EVERY RECEIVER, NEVER OF A REPRESENTATIVE ONE — see the program twin.
        // SR20 applies to the receivers among themselves too — identifier-13 is ONE sender, so two receivers
        // restricted to differently-signed prototypes cannot both conform to it.
        if (ReceiversDisagreeing(targets, ctx.Symbols.Prototypes.FunctionSignatureOf) is { } clash)
        {
            using var atSecond = ctx.Edition.On(clash.B);
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PrototypePointerSignature,
                $"SET '{clash.A.Item.DisplayName}' '{clash.B.Item.DisplayName}' TO ADDRESS OF FUNCTION: the receiving "
                + $"function-pointers are restricted to function-prototypes '{clash.A.Item.Pic?.RestrictedPrototypeName}' "
                + $"and '{clash.B.Item.Pic?.RestrictedPrototypeName}', which do not have the same signature, so one "
                + $"sender cannot satisfy both ({FunctionPointerSetRule})");
        }
        // §2023:14.9.39.4 GR14's run-time screen compares the stored address with ONE signature. The receivers agree
        // (the pair test above), so any RESTRICTED receiver states it; with none (every receiver unrestricted), the screen
        // is suppressed (ExpectedFormalsOf).
        int expectedFormals = ExpectedFormalsOf(targets.Select(t => ctx.Symbols.Prototypes.FunctionSignatureOf(t.Item)).FirstOrDefault(s => s is not null));

        // The receiving operands AS WRITTEN — every echo of the statement below names them.
        string written = SetFormatSelection.Written(drefs);
        // identifier-13 is the §2023:8.4.3.12 function-address-identifier, bound by the ONE operand binder of the
        // address-identifier formats; this binder holds only the SET rules over it.
        if (host.AddressId.BindFunctionAddress(fai, $"SET {written} TO", out var unbuilt) is not { } operand)
            return unbuilt is { } deferred ? deferred.Refusal(ctx.Edition) : BoundRejected.Reported(ctx.Edition);
        if (operand.Prototype is { } wordWritten)
        {
            // GR3 makes the sender a function-pointer restricted to this prototype, so SR20's compare is the
            // same one the pointer-to-pointer arm runs — one rule, one helper, asked of EVERY receiver.
            foreach (var t in targets)
            {
                using var atReceiver = ctx.Edition.On(t);
                string? receiverProto = t.Item.Pic?.RestrictedPrototypeName;
                if (!PrototypeSignatures.Differ(ctx.Symbols.Prototypes.FunctionSignatureOf(t.Item), operand.Restriction?.Signature)) continue;
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PrototypePointerSignature,
                    $"SET '{t.Item.DisplayName}' TO ADDRESS OF FUNCTION {wordWritten}: the receiving function-pointer "
                    + $"is restricted to function-prototype '{receiverProto}' and the function-address-identifier has "
                    + $"the characteristics of a function-pointer restricted to '{wordWritten}' ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.4.2.12.3 GR3", "§2023:8.4.3.12.4 GR3")}), and "
                    + $"the two do not have the same signature ({FunctionPointerSetRule})");
            }
        }
        return new BoundSetFunctionAddress(targets, operand, expectedFormals);
    }

    /// <summary>The same-signature rule of a SET of function-pointers, at the edition in force.</summary>
    private string FunctionPointerSetRule => ctx.Edition.Edition.CiteRuleFrom2014("§2014:14.9.35.2 SR20", "§2023:14.9.39.3 SR20");

    /// <summary>The run-time signature granularity of §2023:14.9.39.4 GR14 for a receiver restricted to a prototype of
    /// <paramref name="signature"/> (the symbol table's <see cref="PrototypeNames.FunctionSignatureOf"/>, the ONE reader every
    /// function-pointer signature comparison asks, §2023:14.9.39.3 SR20) — the prototype's formal count, or −1 when no receiver is
    /// restricted or the name has no table entry (refused where it was declared; null either way). ⛔ −1 SUPPRESSES the emitted GR14 screen rather
    /// than defaulting it to zero: with no prototype there is nothing for "the same signature as the function referenced
    /// in the definition of identifier-13" to name. GR4's not-found screen still runs, because locating the function
    /// needs no signature.</summary>
    private static int ExpectedFormalsOf(CalleeSignature? signature) => signature is { } s ? s.Formals.Count : -1;

    /// <summary><c>SET program-pointer… TO ENTRY {literal | identifier}</c> — ⛔ THE MICRO FOCUS / IBM VENDOR
    /// SPELLING, NOT AN ISO FORMAT. It is not the "ISO §2023:14.9.39 Format 9 with the §2023:8.4.3.13
    /// program-address-identifier sender" form: the words <c>TO ENTRY</c> occur
    /// nowhere in ISO/IEC 1989:2023. The ISO surface is <see cref="BindSetProgramAddress"/>
    /// (<c>SET pp … TO ADDRESS OF PROGRAM …</c>). What IS shared is the SEMANTICS, and they are the
    /// standard's: every target shall be category program-pointer (§2023:14.9.39.3 SR21), and the operand names the
    /// program (§2023:8.4.3.13.4 GR1 — a literal, or an identifier whose VALUE names it per §2023:8.3.2.2). So the body
    /// is factored into <see cref="BindProgramAddressTargets"/> + <see cref="BoundSetEntry"/> and both
    /// surfaces reach it, rather than each carrying its own copy of SR21.</summary>
    internal BoundStatement BindSetEntry(Core.SetEntryStatementContext se)
    {
        // `drefs` IS the receiving-operand list and nothing else: the grammar is `SET setReceivingIdentifier+ TO ENTRY
        // (nonNumericLiteral | dataReference)`, so the ENTRY operand is the context's own dataReference, never a receiver.
        var drefs = SetFormatSelection.Receivers(se.setReceivingIdentifier());
        // ⛔ The words `TO ENTRY` occur nowhere in ISO/IEC 1989 (the grammar's own note) — a Micro Focus /
        // IBM spelling this compiler accepts for its program-pointer semantics, so the §2023:4.2.10 warning names it.
        ctx.Edition.Extension(ExtensionIds.SetProgramPointerToEntry, $"SET {SetFormatSelection.Written(drefs)} TO ENTRY");
        // The ENTRY operand's literal, as written or spelled by a constant-name (§2023:13.10.3 SR2).
        ProgramNameOperand? entryLiteral = se.literal() is { } entryWritten ? ProgramNameLiteral.Of(host.Literal, entryWritten)
            : se.dataReference() is { } entryRef ? ProgramNameLiteral.Of(host.Literal, entryRef)
            : null;
        if (drefs.Length < 1)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "SET TO ENTRY with no receiving operand (ISO §2023:14.9.39.2)");
        if (BindProgramAddressTargets(drefs, "SET … TO ENTRY") is not { } targets)
            return BoundRejected.Reported(ctx.Edition);
        // The receiving operands AS WRITTEN — a statement ECHO names them; only the FORM
        // reference passed to BindProgramAddressTargets above keeps the general format's own `…`.
        string written = SetFormatSelection.Written(drefs);
        if (entryLiteral is { } lit)
        {
            // The ONE program-name reader the ISO surface uses (§2023:8.4.3.13.3 SR2): an alphanumeric or national literal
            // whose length is not zero, its content FORMED as the run-time locate forms it.
            using var atEntry = ctx.Edition.At((Antlr4.Runtime.ParserRuleContext?)se.literal() ?? se.dataReference());
            if (lit.Form(ctx.Edition.Edition.Year).Name is not { } entryName)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"SET {written} TO ENTRY {lit.Spelling}: the ENTRY literal shall be an alphanumeric or national "
                    + "literal, not zero-length, naming a program "
                    + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.12.2 SR2 / §2002:8.3.1.1.1", "§2023:8.4.3.13.3 SR2 / §2023:8.3.2.2",
                        y2014: "§2014:8.4.2.13.2 SR2 / §2014:8.3.1.1.1")})");
            }
            return RestrictedReceiverRefusesEntry(targets, written, lit.Spelling)
                ? BoundRejected.Reported(ctx.Edition)
                : new BoundSetEntry(targets, entryName, null);
        }
        // The resolver reported (or defers) the reference; "the ENTRY identifier is unresolvable" on top named
        // no rule the program broke.
        if (host.Operand.ResolveSending(se.dataReference()) is var entryAnswer && entryAnswer.Place is not { } namePlace)
            return entryAnswer.Refusal(ctx.Edition);
        return RestrictedReceiverRefusesEntry(targets, written, WrittenSource.Of(se.dataReference()))
            ? BoundRejected.Reported(ctx.Edition)
            : new BoundSetEntry(targets, null, namePlace);
    }

    /// <summary>⛔ THE VENDOR <c>TO ENTRY</c> SPELLING OBEYS THE CONTENT RULE OF A RESTRICTED PROGRAM-POINTER.
    /// §2023:13.18.60.4 GR25 is an obligation on the ITEM, whichever statement
    /// loads it: "A restricted program-pointer shall contain only the predefined address NULL or the address of a
    /// program with the same signature as that identified by the specified program-prototype-name." The ENTRY operand
    /// names a program by VALUE (a literal, or an identifier whose content is the name), so it is an UNRESTRICTED
    /// sender — associated with no program-prototype, exactly the literal-1 and identifier-1 arms of the ISO
    /// <c>ADDRESS OF PROGRAM</c> form — and it is refused for a restricted receiver by the same helper
    /// (<see cref="RestrictedReceiverNeedsPrototype"/>). The conforming load is <c>SET pp TO ADDRESS OF PROGRAM
    /// program-prototype-name-1</c> (§2023:8.4.3.13.4 GR3). Returns true having reported.</summary>
    private bool RestrictedReceiverRefusesEntry(IReadOnlyList<Place> receivers, string written, string operandSpelling) =>
        RestrictedReceiverNeedsPrototype(receivers, $"SET {written} TO ENTRY {operandSpelling}",
            "the vendor TO ENTRY form names a program by value, so its sender is an unrestricted program-address and is "
            + "associated with no program-prototype; a restricted program-pointer shall contain only the predefined "
            + "address NULL or the address of a program with the same signature as its program-prototype "
            + "(ISO §2023:13.18.60.4 GR25; §2023:14.9.39.3 SR22), which SET … TO ADDRESS OF PROGRAM program-prototype-name-1 "
            + "establishes (ISO §2023:8.4.3.13.4 GR3)");

    /// <summary>§2023:14.9.39.3 SR21's receiving half — "Identifier-7 shall reference a data item of category
    /// program-pointer" — over every one of <paramref name="drefs"/>. ONE screen for
    /// the two surfaces that assign a program address (the ISO <c>ADDRESS OF PROGRAM</c> form and the vendor
    /// <c>TO ENTRY</c> form), so the rule cannot be enforced in one and forgotten in the other. Returns null
    /// having reported.</summary>
    private List<Place>? BindProgramAddressTargets(
        Core.DataReferenceContext[] drefs, string where)
    {
        var targets = new List<Place>(drefs.Length);
        for (int i = 0; i < drefs.Length; i++)
        {
            using var atReceiver = ctx.Edition.At(drefs[i]);
            if (host.Receiving.ResolveReceivingAtStore(drefs[i]) is not { } tp) return null;   // reported by the receiving chokepoint
            if (tp.Item.Pic?.Category is not PicCategory.ProgramPointer)
            {
                ctx.Edition.Error(DiagnosticCatalog.PointerOperandShape,
                    $"SET '{WrittenSource.Of(drefs[i])}': the receiving operand of {where} shall be USAGE "
                    + "PROGRAM-POINTER (" + ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.35.1 Format 8 / §2002:14.8.35.2 SR20",
                        "§2023:14.9.39.2 Format 9 / §2023:14.9.39.3 SR21", y2014: "§2014:14.9.35.1 Format 9 / §2014:14.9.35.2 SR21") + ")");
                return null;
            }
            targets.Add(tp);
        }
        ctx.Data.Procedure.ClaimInterleavedReceiver(targets);   // GR16: each identified immediately before its store
        return targets;
    }

    /// <summary><c>SET { identifier-7 } … TO ADDRESS OF PROGRAM { identifier-1 | literal-1 |
    /// program-prototype-name-1 }</c> — ISO §2023:14.9.39.2 Format 9 with the §2023:8.4.3.13 PROGRAM-ADDRESS-IDENTIFIER
    /// as its sender, the ONLY standard syntax that puts a program's address into a program-pointer. It had no
    /// grammar at any edition, so the conforming spelling was a bare parse error and the vendor
    /// <c>TO ENTRY</c> extension was the only route in.
    /// <para>Three braced operand arms, three syntax rules, all on
    /// <see cref="DiagnosticCatalog.ProgramAddressOperand"/>: §2023:8.4.3.13.3 SR1 "Identifier-1 shall be of
    /// category alphanumeric or national", SR2 "Literal-1 shall be an alphanumeric or national literal whose
    /// length is not zero", SR3 "Program-prototype-name-1 shall be a program prototype specified in the
    /// REPOSITORY paragraph". The receiving operand's own category is §2023:14.9.39.3 SR21's and reports through
    /// <see cref="DiagnosticCatalog.PointerOperandShape"/>, as the vendor spelling's does.</para>
    /// <para>§2023:8.4.3.13.4 GR2 fixes what the address IS — "For a COBOL program, the address is that of the
    /// outermost program identified by the EXTERNALIZED program-name in its PROGRAM-ID paragraph" — so the
    /// prototype arm resolves through the §2023:12.3.8.2 program-specifier's externalized name (its
    /// <c>AS literal-3</c> when one is written), never the source word; that is the same drift the CALL and ENTRY paths avoid
    /// by the same rule. GR3 makes the prototype arm a program-pointer RESTRICTED to
    /// program-prototype-name-1, which is what §2023:14.9.39.3 SR22 then compares against a restricted
    /// receiver — the same compare the pointer-to-pointer arm runs, so it is the same helper.</para></summary>
    internal BoundStatement BindSetProgramAddress(Core.SetProgramAddressStatementContext spa)
    {
        var drefs = SetFormatSelection.Receivers(spa.setReceivingIdentifier());
        var pai = spa.programAddressIdentifier();
        // ⚠ `drefs` IS the receiving-operand list and nothing else. The program-address-identifier is its own
        // grammar RULE (§2023:8.4.3.13.2 is an identifier format, not a statement phrase), so its operand lives
        // under `pai`, not flattened into this context's dataReference list — as the FUNCTION twin's sender is under its
        // own functionAddressIdentifier rule (setFunctionAddressStatement). Dropping a "last element" here would be
        // silent: the last receiver would simply never be screened or stored.
        if (drefs.Length < 1)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "SET TO ADDRESS OF PROGRAM with no receiving operand (ISO §2023:14.9.39.2)");
        if (BindProgramAddressTargets(drefs, "SET … TO ADDRESS OF PROGRAM") is not { } targets)
            return BoundRejected.Reported(ctx.Edition);
        // The receiving operands AS WRITTEN — every echo of the statement below names them, and the two
        // helpers this arm delegates to take it as a parameter rather than re-eliding it.
        string written = SetFormatSelection.Written(drefs);

        // ⛔ SR22 IS ASKED OF EVERY RECEIVER, NEVER OF A REPRESENTATIVE ONE. Its condition is the
        // RECEIVER being restricted, and identifier-7 is a `{ } ...` list: each restricted receiver is compared with
        // the sender on its own, so the verdict cannot depend on which receiver was written first. (The first
        // receiver standing for the list would let an unrestricted one make every compare vacuous, and
        // `SET UPP RP TO ADDRESS OF PROGRAM OTHER` compile while `SET RP UPP TO ...` draw COBOL1959.)
        // SR22 also binds the receivers to ONE sender, so two receivers restricted to differently-signed
        // prototypes cannot both conform to it — the SR20 argument on the function twin, verbatim.
        if (ReceiversDisagreeing(targets, ctx.Symbols.Prototypes.ProgramSignatureOf) is { } clash)
        {
            using var atSecond = ctx.Edition.On(clash.B);
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PrototypePointerSignature,
                $"SET '{clash.A.Item.DisplayName}' '{clash.B.Item.DisplayName}' TO ADDRESS OF PROGRAM: the receiving "
                + $"program-pointers are restricted to program-prototypes '{clash.A.Item.Pic?.RestrictedPrototypeName}' "
                + $"and '{clash.B.Item.Pic?.RestrictedPrototypeName}', which do not have the same signature, so one "
                + "sender cannot satisfy both (ISO §2023:14.9.39.3 SR22)");
        }

        if (host.AddressId.BindProgramAddress(pai, $"SET {written} TO") is not { } operand) return BoundRejected.Reported(ctx.Edition);
        if (operand.Prototype is { } word)
        {
            // GR3: this identifier is a program-pointer RESTRICTED to `word`. SR22 then requires each restricted
            // receiver's prototype to have the same signature — an unrestricted receiver meets no condition. The pair
            // is asked of the ONE program-pointer store predicate.
            foreach (var t in targets)
            {
                using var atReceiver = ctx.Edition.On(t);
                if (t.Item.Pic?.RestrictedPrototypeName is not { } receiverProto
                    || PrototypeSignatures.ProgramPointerStore(PrototypeSignatures.ProgramPointerRegime.Set,
                            receiverProto, ctx.Symbols.Prototypes.ProgramSignatureOf(t.Item), word, ctx.Symbols.Prototypes.ProgramSignatureOf(operand))
                        is PrototypeSignatures.ProgramPointerStoreFault.None)
                    continue;
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PrototypePointerSignature,
                    $"SET '{t.Item.DisplayName}' TO ADDRESS OF PROGRAM {word}: the receiving "
                    + $"program-pointer is restricted to program-prototype '{receiverProto}' and the "
                    + $"program-address-identifier has the characteristics of a program-pointer restricted to "
                    + $"'{word}' (ISO §2023:8.4.3.13.4 GR3), and the two do not have the same signature "
                    + "(ISO §2023:14.9.39.3 SR22)");
            }
            return new BoundSetEntry(targets, operand.NameLiteral, null);
        }
        string senderWhat = operand.NamePlace is null
            ? $"literal \"{operand.NameLiteral}\""
            : $"identifier '{WrittenSource.Of(pai.sendingIdentifier())}'";
        return RestrictedReceiverNeedsPrototype(targets, $"SET {written} TO ADDRESS OF PROGRAM {senderWhat}",
                "only the program-prototype-name-1 arm of a program-address-identifier is itself restricted "
                + "(ISO §2023:8.4.3.13.4 GR3); an unrestricted sender is associated with no program-prototype, so the two "
                + "cannot have the same signature (ISO §2023:14.9.39.3 SR22)")
            ? BoundRejected.Reported(ctx.Edition)
            : new BoundSetEntry(targets, operand.NameLiteral, operand.NamePlace);
    }

    /// <summary>§2023:14.9.39.3 SR22 against an UNRESTRICTED program-address sender, one helper for every spelling that
    /// loads one. Only §2023:8.4.3.13.4 GR3's prototype arm gives a program-address-identifier a restriction, so an
    /// identifier-1 or literal-1 sender is an UNRESTRICTED program-pointer: SR22 requires "the program-prototypes
    /// associated with identifier-7 and identifier-8" to have the same signature, and an unrestricted pointer is
    /// associated with none — the same reading <see cref="BindSetProgramPointer"/> enforces.
    /// Returns true having reported.
    /// <para>⚠ BOTH SPELLINGS REACH IT. The ISO literal-1 / identifier-1 arms of
    /// <see cref="BindSetProgramAddress"/> pass the SR22 / GR3 wording; the vendor <c>SET pp TO ENTRY</c> form
    /// (<see cref="BindSetEntry"/>) passes §2023:13.18.60.4 GR25's, because its words are in no ISO general format and so
    /// SR22 has no identifier-8 to name there, but GR25 binds the receiving ITEM whatever loads it. The
    /// load of a restricted program-pointer that conforms is <c>ADDRESS OF PROGRAM program-prototype-name-1</c>.</para>
    /// </summary>
    /// <param name="statement">The statement as written up to and including its sender, e.g. <c>SET PP TO ENTRY "X"</c>.</param>
    /// <param name="why">The rule sentence that follows the receiver's restriction in the message, citations included.</param>
    private bool RestrictedReceiverNeedsPrototype(IReadOnlyList<Place> receivers, string statement, string why)
    {
        // The FIRST restricted receiver is named; one is enough to refuse, and which one is named is the only thing
        // the order of the list decides.
        // The receiver is asked against an UNRESTRICTED sender through the ONE program-pointer store predicate.
        if (receivers.FirstOrDefault(r => r.Item.Pic?.RestrictedPrototypeName is { } n
                && PrototypeSignatures.ProgramPointerStore(PrototypeSignatures.ProgramPointerRegime.Set, n, null, null, null)
                    is PrototypeSignatures.ProgramPointerStoreFault.ReceiverRestricted) is not { } receiver)
            return false;
        using var atReceiver = ctx.Edition.On(receiver);
        ctx.Edition.Error(DiagnosticCatalog.PrototypePointerSignature,
            $"{statement}: the receiving program-pointer is restricted to program-prototype '{receiver.Item.Pic!.RestrictedPrototypeName}', and {why}");
        return true;
    }

    /// <summary>⛔ SR20 / SR22 AMONG THE RECEIVERS OF ONE ADDRESS SENDER, ORDER-FREE. The standard
    /// binds every receiver to the ONE sender's signature, so two receivers restricted to prototypes of different
    /// signatures cannot both conform to it, whatever the sender. Every PAIR is compared (not each receiver against
    /// the first): <see cref="PrototypeSignatures.Differ"/> raises nothing for an unrestricted receiver (or one
    /// whose prototype name was refused where it was declared), so a representative of that kind would hide a clash
    /// between the rest. Returns the first disagreeing pair in source order, or null.</summary>
    /// <param name="signatureOf">The restricted pointer → compile-time signature of the prototype its USAGE TO phrase names
    /// (program or function), null for an unrestricted pointer or a name with none.</param>
    private static (Place A, Place B)? ReceiversDisagreeing(IReadOnlyList<Place> receivers,
                                                            Func<DataItem, CalleeSignature?> signatureOf)
    {
        for (int i = 0; i < receivers.Count; i++)
            for (int j = i + 1; j < receivers.Count; j++)
                if (PrototypeSignatures.Differ(signatureOf(receivers[i].Item), signatureOf(receivers[j].Item)))
                    return (receivers[i], receivers[j]);
        return null;
    }
}
