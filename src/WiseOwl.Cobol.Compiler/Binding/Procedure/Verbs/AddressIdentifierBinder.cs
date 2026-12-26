// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>⛔ THE ONE BINDER OF THE THREE ADDRESS-IDENTIFIER FORMATS — the §2023:8.4.3.11 data-address-identifier, the
/// §2023:8.4.3.12 function-address-identifier and the §2023:8.4.3.13 program-address-identifier. Each is an IDENTIFIER
/// format (§2023:8.4.3.1.2 lists them among the formats of an identifier), so it is bound by an operand binder that every
/// surface taking it asks: the SET Format 7, 8 and 9 senders, the CALL and INVOKE arguments, the relation operand, the
/// EVALUATE selection subject and object and the function argument (DESIGN-architecture-review §8.3). A statement binder
/// holds only its statement's rules over the bound operand; a change to an address-identifier's own syntax rules is made
/// here, once.</summary>
internal sealed class AddressIdentifierBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The one §2023:8.4.3.11.3 operand screen of every data-address-identifier surface.</summary>
    private readonly AddressOfOperandScreen _addressScreen = new(ctx);

    /// <summary>⛔ THE ONE BINDER OF AN <c>addressIdentifier</c> OPERAND — ISO §2023:8.4.3.1.2 identifier FORMAT 9,
    /// any arm. The data arm goes through <see cref="BindDataAddress"/> (the cell-backing check,
    /// §2023:8.4.3.11.3), the program arm through <see cref="BindProgramAddress"/> (§2023:8.4.3.13.3 SR1–SR3), the function arm
    /// through <see cref="BindFunctionAddress"/> (§2023:8.4.3.12.3 SR1–SR2), the same binders the SET senders use — so every surface that takes the identifier (the CALL argument, the INVOKE
    /// argument, the relation operand) states its operand rules once. <paramref name="site"/> names the surface in
    /// a diagnostic. Null having reported.</summary>
    internal BoundAddressOperand? BindAddressIdentifier(Core.AddressIdentifierContext ai, string site) =>
        BindArm(ai, site) is { } address ? (BoundAddressOperand)(address with { Written = WrittenSource.Of(ai) }).PlacedAt(ai) : null;

    private BoundAddressOperand? BindArm(Core.AddressIdentifierContext ai, string site)
    {
        if (ai.dataAddressIdentifier() is { } dai)
            return BindDataAddress(dai) is { } addr ? new BoundAddressOperand(addr, null) : null;
        if (ai.functionAddressIdentifier() is { } fai)
        {
            if (BindFunctionAddress(fai, site, out var unbuilt) is { } fa) return new BoundAddressOperand(null, null, fa);
            unbuilt?.PlaceOrReported(ctx.Edition);   // 0899, reported
            return null;
        }
        return BindProgramAddress(ai.programAddressIdentifier(), site) is { } pa
            ? new BoundAddressOperand(null, pa)
            : null;
    }

    /// <summary>An address-identifier in a VALUE operand position — a relation operand, an EVALUATE selection
    /// subject or object, a function argument: the bound operand, or a refused carrier when
    /// <see cref="BindAddressIdentifier"/> has already reported, so the position binds on without a second
    /// diagnostic.</summary>
    internal BoundOperand AddressIdentifierOperand(Core.AddressIdentifierContext ai, string site)
    {
        using var _ = ctx.Edition.At(ai);
        return (BindAddressIdentifier(ai, site) as BoundOperand
            ?? BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"address-identifier '{WrittenSource.Of(ai)}'")).PlacedAt(ai);
    }

    /// <summary>An address-identifier written where a statement reads an IDENTIFIER (<see cref="SendingIdentifierBinder"/>): the
    /// "unique data item of class pointer" it creates (§2023:8.4.3.11.4 GR1, §2023:8.4.3.12.4 GR1, §2023:8.4.3.13.4 GR1) as a data item of that
    /// description, which the store of the address fills before the statement runs. The statement then reads, stores or refuses
    /// it as it does a pointer data item. The relation, EVALUATE and argument surfaces read the address as a value instead
    /// (<see cref="AddressIdentifierOperand"/>): each has its own form of it.</summary>
    internal BoundOperand AddressItemOperand(Core.AddressIdentifierContext ai, string site)
    {
        if (BindAddressIdentifier(ai, site) is not { } address)
            return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"address-identifier '{WrittenSource.Of(ai)}'");
        if (ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForAddress(address, WrittenSource.Of(ai))) is not { } item)
            return BoundFailure.Unbuilt<BoundOperandError>(ctx.Edition, $"the data item of '{WrittenSource.Of(ai)}'");
        ctx.Data.Procedure.PendingPreOps.Add(address switch
        {
            { Program: { } program } => new BoundSetEntry([item], program.NameLiteral, program.NamePlace),
            // No receiver of the program's own: the store of the item states the signature to compare (§2023:14.9.39.4 GR14).
            { Function: { } function } => new BoundSetFunctionAddress([item], function, ExpectedFormals: -1),
            _ => new BoundSetPointer([new BoundPointerReceiver(item, null)], null, ToNull: false, address.Data),
        });
        return new BoundFieldOperand(item);
    }

    /// <summary>Resolve an <c>ADDRESS OF identifier</c> operand (ISO §2023:8.4.3.11): a BASED item's value is its
    /// implicit pointer (§2023:8.6.5); an ordinary record must have been storage-forced onto a cell by the data
    /// pass (or be an EXTERNAL record — already cell-backed). A qualified operand resolves through the ONE
    /// §2023:8.4.2.2 qualification machinery; a subscripted operand addresses THE OCCURRENCE (GR1) — the resolver
    /// returns its in-class occurrence displacement (<c>ReferenceResolver.ResolveForAddressOf</c>). Un-forcible
    /// shapes (a class rejected for a national or pointer-class leaf, an OCCURS-resident anchor, a
    /// carrier-resident LINKAGE formal) and reference-modified operands stage LOUD — never a pointer to the
    /// wrong storage, and the diagnostic INTERPOLATES the class's own RejectReason rather than listing the
    /// reasons it might have been. A COMP/float/INDEX leaf is NOT un-forcible:
    /// every numeric byte form rides the cell, and neither is a USAGE BIT leaf: the
    /// §2023:8.5.1.6.3 packing rides it too.
    /// <para>⛔ THE ONE BINDER FOR EVERY <c>dataAddressIdentifier</c> SURFACE — the SET Format-7
    /// sender and the CALL argument (§2023:14.9.4.3 SR3/SR4) both reach it, so the operand rules and the
    /// cell-backing check are stated once.</para></summary>
    internal BoundAddressOf? BindDataAddress(Core.DataAddressIdentifierContext dai) => BindDataAddressOperand(dai.dataReference());

    /// <summary>The operand half of <see cref="BindDataAddress"/>: resolve (ISO §2023:8.4.3.11.3 SR1's sections, the
    /// subscripts, a reference modifier), screen the resolved operand once (<see cref="AddressOfOperandScreen"/> — SR1
    /// second sentence, SR2, SR3, SR4, SR6) and check it is cell-backed.</summary>
    private BoundAddressOf? BindDataAddressOperand(Core.DataReferenceContext addrRef)
    {
        using var _ = ctx.Edition.At(addrRef);
        if (ctx.Refs.ResolveForAddressOf(addrRef) is not { } r)
        {
            // The resolver's own §2023:8.4.2.3.3 screen already named the rule — once per reference.
            if (ctx.Refs.WasDiagnosed(addrRef)) return null;
            ctx.Edition.Error(DiagnosticCatalog.PointerOperandShape,
                $"ADDRESS OF '{WrittenSource.Of(addrRef)}': identifier-1 shall reference a data item defined in the file, "
                + "working-storage, local-storage or linkage section (ISO §2023:8.4.3.11.3 SR1) — the operand names "
                + "none (an undeclared name, a SCREEN SECTION or REPORT SECTION entry, a constant-name or a special "
                + "register) or is mis-subscripted (ISO §2023:8.4.2.3)");
            return null;
        }
        if (!_addressScreen.Admit(addrRef, r)) return null;
        var item = r.Item;
        DataItem root = item.Root;
        // The CLASS says whether it is cell-backed (RedefinesClass.IsCellBacked — set by the one forcer for all three
        // surfaces), never this unit's own tables: a contained program's ADDRESS OF a GLOBAL name addresses the
        // CONTAINER's cell, which the container's tables list and this unit's do not.
        bool cellBacked = root.Class is { Tier: RedefinesTier.StringCanonical, IsCellBacked: true };
        if (!cellBacked)
        {
            // ⛔ NAME THE ACTUAL REASON. The cell forcer already recorded WHY it refused — the residue clause
            // ByteWindowResidueOf produced, carried on the class as its RejectReason — and
            // this site prints that reason, not a HAND-WRITTEN LIST of every reason it might have been, so the
            // user reads what is wrong. Its two siblings
            // (CallMakeExternal, PtrBindBasedAndAddressables) interpolate it too; this is the third
            // arm of that dispatch. The list survives only as the fallback for the shapes that never reach
            // the forcer at all, and those get the fact the class itself carries: the storage tier the record was left
            // in (not an "OCCURS-resident anchor", which would be false for the
            // contained-program shape that reaches it: a record the data pass never claimed). A root is never an
            // OCCURS-resident item, and a carrier-resident LINKAGE formal never reaches here (an addressed formal
            // is never resident).
            string why = root.Class is { Tier: RedefinesTier.Rejected, RejectReason: { } reason }
                ? reason
                : $"record '{root.DisplayName}' was not claimed for a cell by the data pass; its storage "
                  + $"tier is {(root.Class is { } stored ? stored.Tier.ToString() : "unassigned")}";
            ctx.Edition.Error(DiagnosticCatalog.PointerOperandShape,
                $"ADDRESS OF '{WrittenSource.Of(addrRef)}': the operand's record could not be placed on addressable "
                + $"cell storage ({why}; ISO §2023:8.4.3.11)");
            return null;
        }
        return new BoundAddressOf(item, r.OccursDisplacement, AddressRefModOf(r)) { Written = r.Written };
    }

    /// <summary>The leftmost-position facts of a reference-modified operand (<see cref="AddressRefMod"/>), or null when
    /// none is written. §2023:8.4.3.11.4 GR1 makes the address that of identifier-1, which with a reference modifier is
    /// the unique data item §2023:8.4.3.3.4 GR5 creates — so it starts at the leftmost position, in the unit
    /// <see cref="RefModPlace.PositionBits"/> says a position is. A bit item may start inside a byte, and its offset is
    /// counted in bits; SR4 b)'s proof (<see cref="AddressOfOperandScreen"/>) has already established that the slice itself is
    /// byte-aligned, so the offset plus (leftmost − 1) divides exactly.</summary>
    private AddressRefMod? AddressRefModOf(ReferenceResolver.AddressOfOperand r)
    {
        if (r.RefMod is not { } spec) return null;
        var item = r.Item;
        // The size a reference modifier is range-checked against is the positions of identifier-1's DESCRIPTION; an
        // ANY LENGTH item's is a run-time fact (the lower bound alone is checked then).
        int? positions = item.IsAnyLength ? null : RefModPlace.PositionCount(item);
        return new AddressRefMod(spec, positions, RefModPlace.PositionBits(item), r.CurrentExtent);
    }

    /// <summary>The edition gate of the function-address-identifier: COBOL 2014 introduces the format (§2014:8.4.2.12), and COBOL 2002 has the
    /// data-address-identifier (§2002:8.4.2.11) and the program-address-identifier (§2002:8.4.2.12) alone. True when the edition in force
    /// lacks it, having reported COBOL0900 at <paramref name="written"/>, which is then the one report. Asked where the format is
    /// bound and where it stands as a receiving operand, which binds nothing (<c>ReceivingOperandBinder.RefuseNonReceivable</c>).</summary>
    internal bool RefusedByEdition(Antlr4.Runtime.ParserRuleContext written)
    {
        using var _ = ctx.Edition.At(written);
        ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.FunctionAddressIdentifier2014, $"'{WrittenSource.Of(written)}'");
        return ctx.Edition.GateRefuses(Constructs.FunctionAddressIdentifier2014);
    }

    /// <summary>⛔ THE ONE BINDER FOR A §2023:8.4.3.12 FUNCTION-ADDRESS-IDENTIFIER OPERAND (<c>ADDRESS OF FUNCTION
    /// {function-prototype-name-1 | identifier-1}</c>). <paramref name="site"/> is the statement text that precedes the
    /// identifier in a message (<c>SET F TO</c>). Null having reported, or, with <paramref name="unbuilt"/> set, the resolution of an
    /// identifier-1 whose reference shape the resolver has not built (the caller's statement is unsupported, not refused).
    /// <para>Both braced arms arrive as ONE <c>dataReference</c> and are told apart HERE, where the facts exist:
    /// §2023:8.4.3.12.3 SR2 makes the prototype arm a REPOSITORY function-specifier (plus §2023:8.4.6.6's containing-
    /// function spelling), and SR1 makes the identifier arm "of category alphanumeric or national". The
    /// prototype arm resolves at COMPILE time, so §2023:8.4.3.12.4 GR3 ("the function-address-identifier has the
    /// characteristics of a function-pointer restricted to function-prototype-name-1") gives the operand the
    /// prototype's signature; the identifier arm names the function at RUN time (GR1 a).</para>
    /// <para>Below COBOL 2014 the format is refused (<see cref="RefusedByEdition"/>) and nothing of a later edition's rules is asked.</para></summary>
    internal BoundFunctionAddress? BindFunctionAddress(Core.FunctionAddressIdentifierContext fai, string site, out RefResolution? unbuilt)
    {
        unbuilt = null;
        if (RefusedByEdition(fai)) return null;
        var identifier = fai.sendingIdentifier();
        using var _ = ctx.Edition.At(identifier);
        var operand = identifier.dataReference();
        string word = identifier.GetText();
        string wordWritten = WrittenSource.Of(identifier);
        // The PROTOTYPE arm (§2023:8.4.3.12.3 SR2 + §2023:8.4.6.6): a REPOSITORY function-specifier, or the containing
        // function definition's own user-function-name. The SAME two legs the USAGE clause's TO phrase resolves, through the
        // symbol table's one lookup (a function-prototype-name is one word: a qualified or subscripted operand is no such name).
        if (operand is not null && ctx.Symbols.Identify(operand, NameClasses.FunctionPrototype, report: true)?.Symbol is { } prototype)
        {
            // §2023:8.4.3.12.4 GR2 names the EXTERNALIZED function-name as the address's identity, and that is what
            // the run-unit registry holds a unit under (§2023:11.5.4 GR1's AS literal-1 when one is written; the
            // word otherwise) — so the operand carries the externalized spelling, never the source word.
            return new BoundFunctionAddress(prototype.Signature?.Externalized ?? word, null, wordWritten, [])
                { Restriction = prototype.Signature is { } signature ? signature.Restriction : null };
        }
        // identifier-1 in a format that references a temporary item (§2023:8.4.3.1.3 SR1): SR1's category screen is asked of
        // the item it references (§2023:8.4.3.2.1, §2023:8.4.3.4.4 GR1).
        if (host.SendingId.Temporary(identifier, $"{site} ADDRESS OF FUNCTION {wordWritten}:") is { } temporary)
            return AddressNameOfTemporary(temporary, wordWritten, $"{site} ADDRESS OF FUNCTION {wordWritten}",
                    DiagnosticCatalog.FunctionAddressOperand, FunctionAddressRule1) is { } idName
                ? new BoundFunctionAddress(idName.Literal is { } value ? ExternalizedNames.OfFunctionPrototype(
                        ExternalizedNames.FormInEdition(value, ctx.Edition.Edition.Year), RenamedFunctionPrototypes()) : null,
                    idName.Place, null, idName.Place is null ? [] : RenamedFunctionPrototypes())
                : null;
        // The IDENTIFIER arm (§2023:8.4.3.12.3 SR1): "Identifier-1 shall be of category alphanumeric or national."
        // A reference with no place has its message already, or is a shape the caller's statement is unsupported for.
        var nameAnswer = host.Operand.ResolveSending(operand!);
        if (nameAnswer.Place is not { } namePlace)
        {
            if (nameAnswer.Outcome == RefOutcome.Deferred) unbuilt = nameAnswer;
            return null;
        }
        if (!ScreenAddressName(namePlace, $"{site} ADDRESS OF FUNCTION {wordWritten}", wordWritten,
                DiagnosticCatalog.FunctionAddressOperand, FunctionAddressRule1))
            return null;
        return new BoundFunctionAddress(null, namePlace, null, RenamedFunctionPrototypes());
    }

    /// <summary>The function-prototype-names in scope whose externalized name is another word, each followed by that name, as
    /// <see cref="ExternalizedNames.OfFunctionPrototype"/> reads them (§2023:8.4.3.12.4 GR1a. The PROGRAM-address-identifier has no
    /// twin: §2023:8.3.2.2 lists it among the places an externalized name is written in, and maps identifier-1's value as "a
    /// program-name for which no AS phrase is specified", never through the REPOSITORY paragraph.</summary>
    private string[] RenamedFunctionPrototypes() =>
        [.. ctx.Symbols.Prototypes.RenamedFunctionPrototypes().SelectMany(static p => new[] { p.Word, p.Externalized })];

    /// <summary>⛔ THE ONE BINDER FOR A §2023:8.4.3.13 PROGRAM-ADDRESS-IDENTIFIER OPERAND — the SET
    /// Format-9 sender and the CALL argument (§2023:14.9.4.3 SR3/SR4, an address-identifier being §2023:8.4.3.1.2
    /// identifier Format 9) both bind through it, so the three braced arms and their three syntax rules are
    /// stated once. <paramref name="site"/> is the statement text that precedes the identifier in a message
    /// (<c>SET P TO</c>, <c>CALL … USING</c>). Null having reported.
    /// <para>Three braced operand arms, three syntax rules, all on
    /// <see cref="DiagnosticCatalog.ProgramAddressOperand"/>: SR1 identifier-1, SR2 literal-1, SR3
    /// program-prototype-name-1 — asked FIRST, like the function twin: the name is a user-defined word in a slot
    /// where the standard lists the prototype meaning, and §2023:8.3.2.2 keeps the two name types apart by
    /// context.</para></summary>
    internal BoundProgramAddress? BindProgramAddress(Core.ProgramAddressIdentifierContext pai, string site)
    {
        using var _ = ctx.Edition.At((Antlr4.Runtime.ParserRuleContext?)pai.literal() ?? pai.sendingIdentifier());
        // ── ARM 2: literal-1 (§2023:8.4.3.13.3 SR2 / §2023:8.4.3.13.4 GR1b) — as written, or spelled by a constant-name, which
        //    "may be used anywhere that a format specifies a literal" (§2023:13.10.3 SR2). The alias is asked
        //    before ARM 3, so a word the element declares as a constant is never an inherited prototype's name. ──
        ProgramNameOperand? literal1 = pai.literal() is { } written ? ProgramNameLiteral.Of(host.Literal, written)
            : pai.sendingIdentifier()?.dataReference() is { } aliasRef ? ProgramNameLiteral.Of(host.Literal, aliasRef)
            : null;
        if (literal1 is { } lit)
            return ProgramAddressLiteral(lit, site) is { } value ? new BoundProgramAddress(value, null, null) : null;

        var identifier = pai.sendingIdentifier();
        var operandRef = identifier.dataReference();
        string word = identifier.GetText();
        string wordWritten = WrittenSource.Of(identifier);
        // ── ARM 3: program-prototype-name-1 (§2023:8.4.3.13.3 SR3) — GR2's EXTERNALIZED program-name, never the
        //    source word. The word is a specifier's or, as for CALL and CANCEL, the program-name of a containing program definition
        //    (§2023:8.4.6.8), and §2023:12.3.8.3 SR15 ignores a specifier of that name. That program is contained itself when the
        //    element is two levels down or more, and then it has no address: GR2 gives one to an outermost program. ──
        if (operandRef is not null && ctx.Symbols.Identify(operandRef, NameClasses.ProgramPrototype, report: true)?.Symbol is { } proto)
        {
            if (proto.Container is not { } container) return new BoundProgramAddress(proto.ExternalizedName, null, word);
            ctx.Edition.Error(DiagnosticCatalog.ProgramAddressOperand,
                $"{site} ADDRESS OF PROGRAM {wordWritten}: '{wordWritten}' is here the program contained in {container.Name} "
                + $"({ctx.Edition.Edition.CiteFrom2002("§2002:8.4.5.7", "§2023:8.4.6.8", y2014: "§2014:8.4.5.7")}), and a contained program has no address: \"the address is "
                + $"that of the outermost program identified by the externalized program-name\" ({ProgramAddressRule2}). To take the "
                + $"address of an outermost program of that name, write the name as a literal");
            return null;
        }

        // ── ARM 1b: identifier-1 in a format that references a temporary item (§2023:8.4.3.1.3 SR1) — a reference to a data
        //    item like any other, so SR1's category screen is the same one. ──
        if (host.SendingId.Temporary(identifier, $"{site} ADDRESS OF PROGRAM {wordWritten}:") is { } temporary)
            return AddressNameOfTemporary(temporary, wordWritten, $"{site} ADDRESS OF PROGRAM {wordWritten}",
                    DiagnosticCatalog.ProgramAddressOperand, ProgramAddressRule1) is { } idName
                ? new BoundProgramAddress(idName.Literal, idName.Place, null)
                : null;

        // ── A word a PROGRAM specifier declares that names no data item has no prototype: the sentence names the route
        //    (the one CALL and CANCEL give), and the resolver, which would add its own COBOL1639 "no
        //    declaration gives the name" to a word that IS declared, is not asked. ──
        if (ctx.Refs.NamedItem(operandRef!) is null && ctx.Symbols.Prototypes.DeclaresProgramSpecifier(word))
        {
            if (ctx.Edition.NoteCauseReportedAtEntry(ctx.Symbols.Prototypes.RefusedProgramSpecifier(word))) return null;   // reported at the specifier
            ctx.Edition.Error(DiagnosticCatalog.ProgramAddressOperand,
                $"{site} ADDRESS OF PROGRAM {wordWritten}: '{wordWritten}' is no program-prototype-name here — "
                + $"{ctx.Symbols.Prototypes.WhyNoPrototype(word, ctx.Edition.Edition)} ({ProgramAddressRule3}) — and no resolvable identifier (SR1)");
            return null;
        }
        // ── ARM 1: identifier-1 (§2023:8.4.3.13.3 SR1 / §2023:8.4.3.13.4 GR1a) ───────────────────────────────────────
        // A DEFERRED shape is the resolver's to announce; only a word that identifies nothing earns SR3's reading.
        if (host.Operand.ResolveSending(operandRef!) is var nameAnswer && nameAnswer.Place is not { } namePlace)
        {
            if (nameAnswer.Outcome == RefOutcome.Deferred) { nameAnswer.PlaceOrReported(ctx.Edition); return null; }   // 0899, reported
            if (nameAnswer.DescriptionRefused is not null) return null;   // it names an identifier; the entry's refusal is the one report
            ctx.Edition.Error(DiagnosticCatalog.ProgramAddressOperand,
                $"{site} ADDRESS OF PROGRAM {wordWritten}: '{wordWritten}' is neither a program-prototype-name declared in "
                + $"the REPOSITORY paragraph ({ProgramAddressRule3}) nor a resolvable identifier (SR1)");
            return null;
        }
        if (!ScreenAddressName(namePlace, $"{site} ADDRESS OF PROGRAM {wordWritten}", wordWritten,
                DiagnosticCatalog.ProgramAddressOperand, ProgramAddressRule1))
            return null;
        return new BoundProgramAddress(null, namePlace, null);
    }

    /// <summary>The identifier-1 rule of a function-address-identifier at the edition in force (the format is COBOL-2014's).</summary>
    private string FunctionAddressRule1 => ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.4.2.12.2 SR1", "§2023:8.4.3.12.3 SR1");

    /// <summary>The identifier-1 rule of a program-address-identifier at the edition in force.</summary>
    private string ProgramAddressRule1 => ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.12.2 SR1", "§2023:8.4.3.13.3 SR1", y2014: "§2014:8.4.2.13.2 SR1");

    /// <summary>The rule at the edition in force that the address of a COBOL program is an outermost program's.</summary>
    private string ProgramAddressRule2 => ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.12.3 GR2", "§2023:8.4.3.13.4 GR2", y2014: "§2014:8.4.2.13.3 GR2");

    /// <summary>The program-prototype-name-1 rule of a program-address-identifier at the edition in force.</summary>
    private string ProgramAddressRule3 => ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.12.2 SR3", "§2023:8.4.3.13.3 SR3", y2014: "§2014:8.4.2.13.2 SR3");

    /// <summary>The literal-1 rule of a program-address-identifier at the edition in force. COBOL-2002's words say only that
    /// literal-1 is alphanumeric or national; that it is not zero-length is its literal's own rule (§2002:8.3.1.2.1.2 SR1).</summary>
    private string ProgramAddressLiteralRule => ctx.Edition.Edition.CiteRuleFrom2002(
        "§2002:8.4.2.12.2 SR2; §2002:8.3.1.2.1.2 SR1", "§2023:8.4.3.13.3 SR2", y2014: "§2014:8.4.2.13.2 SR2");

    /// <summary>§2023:8.4.3.13.3 SR2 over the literal arm of a program-address-identifier: "Literal-1 shall be an
    /// alphanumeric or national literal whose length is not zero." The boolean literal is excluded by the sentence, a
    /// figurative constant is not (§2023:8.3.3.6.3 SR1), and a §2023:8.8.3 concatenation expression has folded, because §2023:8.8.3.3 GR3 makes it "equivalent to a literal of
    /// the same class and value". The name is FORMED by the ONE program-name reader CALL and CANCEL use
    /// (<see cref="ProgramNameLiteral"/>): GR1 sends literal-1 through 8.3.2.2 exactly as §2023:14.9.4.4 GR3b does.
    /// Returns null having reported.</summary>
    private string? ProgramAddressLiteral(ProgramNameOperand literal1, string site)
    {
        var (name, fault) = literal1.Form(ctx.Edition.Edition.Year);
        if (fault == ProgramNameFault.RefusedLiteral) return null;   // the literal's gate reported it (kb/Work PB7431)
        if (fault != ProgramNameFault.None)
        {
            ctx.Edition.Error(DiagnosticCatalog.ProgramAddressOperand,
                $"{site} ADDRESS OF PROGRAM {literal1.Spelling}: literal-1 shall be an alphanumeric or national "
                + $"literal whose length is not zero ({ProgramAddressLiteralRule})");
            return null;
        }
        return name;
    }

    /// <summary>⛔ THE ONE §2023:8.4.3.12.3 SR1 / §2023:8.4.3.13.3 SR1 SCREEN — "Identifier-1 shall be of category alphanumeric
    /// or national" — over the data item the name operand of an address-identifier references.
    /// The function-address-identifier and the program-address-identifier print the same sentence, so one
    /// reader answers both: <see cref="ItemCategory.IsAlphanumericOrNational(Place, EditionInfo)"/>, the compiler's ONE category
    /// predicate for this rule. Neither site tests the raw <c>Item.Pic?.Category</c>, which is null for a GROUP
    /// (an alphanumeric or national group item has class and category alphanumeric / national, §2023:8.5.2.1, and would be
    /// refused as "category (none)") and which reads PIC A — category alphabetic, outside SR1's list — as
    /// alphanumeric, accepting it. A reference-modified operand takes §2023:8.4.3.3.4 GR6's category through the same
    /// predicate. Returns false having reported.</summary>
    /// <param name="prefix">The statement as the message opens it, ending before the colon.</param>
    private bool ScreenAddressName(Place name, string prefix, string word, DiagnosticDescriptor code, string rule)
    {
        using var _ = ctx.Edition.On(name);
        if (ItemCategory.IsAlphanumericOrNational(name, ctx.Edition.Edition)) return true;
        ctx.Edition.Error(code,
            $"{prefix}: identifier-1 shall be of category alphanumeric or national ({rule}) — '{word}' is {ItemCategory.Face(name, ctx.Edition.Edition)}");
        return false;
    }

    /// <summary>⛔ identifier-1 OF AN ADDRESS-IDENTIFIER WHEN IT REFERENCES A TEMPORARY ITEM (§2023:8.4.3.1.3 SR1) —
    /// <paramref name="operand"/>, bound by <see cref="SendingIdentifierBinder.Temporary(Core.SendingIdentifierContext, string)"/> and
    /// screened here by <see cref="ScreenAddressName"/>'s rule over the item, whose name <see cref="SendingIdentifierBinder.NameOf"/>
    /// reads. A numeric (or other non-character) result is SR1's refusal. Null having reported; <c>Literal</c> or
    /// <c>Place</c> is set, never both.</summary>
    private (string? Literal, Place? Place)? AddressNameOfTemporary(
        BoundOperand operand, string text, string prefix, DiagnosticDescriptor code, string rule)
    {
        using var _ = ctx.Edition.On(operand);
        if (operand is BoundOperandError) return null;   // the identifier's own binder reported
        var (literal, place) = host.SendingId.NameOf(operand, "addrname");
        if (literal is not null) return (literal, null);
        if (place is not null && ScreenAddressName(place, prefix, text, code, rule)) return (null, place);
        if (place is null)
            ctx.Edition.Error(code,
                $"{prefix}: identifier-1 shall be of category alphanumeric or national ({rule}) — '{text}' is of "
                + $"category {(OperandClass.OperandCategory(operand) is { } category ? ItemCategory.CategoryName(category) : "(none)")}");
        return null;
    }
}
