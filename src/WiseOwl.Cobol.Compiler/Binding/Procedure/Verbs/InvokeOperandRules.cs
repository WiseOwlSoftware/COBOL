// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using CobolNames = WiseOwl.Cobol.Runtime.CobolNames;

/// <summary>The rules of the INVOKE statement's operands that every form of receiver asks alike (ISO §2023:14.9.23.3), the name literal-1 gives the
/// method, and the numbers those rules have in the edition in force.</summary>
internal sealed class InvokeOperandRules(BinderContext ctx, StatementBindContext host)
{
    /// <summary><see cref="InvokeSyntaxRule"/> with its standard's name.</summary>
    private string InvokeRule(string sr) => EditionInfo.Designated(InvokeSyntaxRule(sr));

    /// <summary>INVOKE's general rule <paramref name="gr"/> at the edition in force (no "ISO " prefix, for a list).</summary>
    internal string InvokeGeneralRule(string gr) => ctx.Edition.Edition.CiteFrom2002(
        $"§2002:14.8.22.3 {gr}", $"§2023:14.9.23.4 {gr}", y2014: $"§2014:14.9.22.3 {gr}");

    /// <summary>§2023:14.9.23.3 SR16 — "If literal-2 or its corresponding formal parameter is specified with the BY VALUE
    /// phrase, literal-2 shall be a numeric literal" — reported for <paramref name="literal"/> as written (a constant-name
    /// or symbolic-character names what it stands for). One code on every receiver: the typed lane and the NULL
    /// receiver's screen (a universal receiver refuses BY VALUE outright, SR6).</summary>
    internal void ReportByValueLiteral(string subject, string literal) =>
        ctx.Edition.Error(DiagnosticCatalog.InvokeByValueLiteralNotNumeric,
            $"{subject}: BY VALUE {literal}: literal-2 shall be a numeric literal when it or its corresponding formal "
            + $"parameter is specified with the BY VALUE phrase ({InvokeRule("SR16")})");

    /// <summary>§2023:14.9.23.3 SR10 — "Identifier-3 shall not reference a data item defined in the file or working-storage
    /// section of a factory or instance object" — reported for the argument <paramref name="written"/> on every receiver:
    /// an explicit BY REFERENCE through a typed receiver or NULL (where <paramref name="remedy"/> is BY CONTENT), and any
    /// argument through a universal one, which SR6 makes BY REFERENCE.</summary>
    internal void ReportObjectDataByReference(string subject, string written, string remedy) =>
        ctx.Edition.Error(DiagnosticCatalog.InvokeObjectDataByReference,
            $"{subject}: the BY REFERENCE argument '{written}' is OBJECT (factory/instance) data, which may not cross "
            + $"an INVOKE by reference ({InvokeRule("SR10")}); {remedy}");

    /// <summary>§2023:14.9.23.3 SR17 — "Literal-2 shall not be a zero-length literal" — over a literal-2 already mapped by the
    /// one literal mapping; asked by the typed lane's literal arm and the NULL receiver's screen. False having
    /// reported.</summary>
    internal bool ZeroLengthLiteralAdmitted(BoundOperand? literal2, string written, string subject)
    {
        if (literal2 is not BoundStringLiteral { IsZeroLength: true }) return true;
        ctx.Edition.Error(DiagnosticCatalog.InvokeArgumentZeroLengthLiteral,
            $"{subject} {written} is a zero-length literal; " + ctx.Edition.Edition.CiteFrom2002(
                // COBOL-2002's INVOKE has no rule of its own for it: the literal's own rule forbids a zero-length literal.
                "ISO §2002:8.3.1.2.1.2 SR1: an alphanumeric literal's length \"shall be greater than zero\"",
                "ISO §2023:14.9.23.3 SR17: \"Literal-2 shall not be a zero-length literal\"",
                y2014: "ISO §2014:14.9.22.2 SR17: \"Literal-2 shall not be a zero-length literal\""));
        return false;
    }

    /// <summary>§2023:14.9.23.3 SR15 — a BY VALUE identifier-5 "shall be of class message-tag, numeric, object or pointer"
    /// — asked of the operand's CLASS, the answer CALL's SR22 screen reads
    /// (<see cref="OperandClass.ClassOf"/>), and named through <c>OperandClass.ClassNameOf</c>, so
    /// a strongly-typed group is named by its type-name. Shared by the typed lane and the
    /// NULL receiver's screen. False having reported.</summary>
    internal bool ByValueClassAdmitted(BoundOperand operand, string written, string subject)
    {
        if (OperandClass.ClassOf(operand) is not { } valueClass
            || valueClass is Table2Class.MessageTag or Table2Class.Numeric or Table2Class.Object or Table2Class.Pointer)
            return true;
        ctx.Edition.Error(DiagnosticCatalog.InvokeByValueOperandClass,
            $"{subject}: BY VALUE operand '{written}' is of class "
            + $"{OperandClass.ClassNameOf(operand, valueClass)}; "
            + ctx.Edition.Edition.CiteFrom2002(
                "ISO §2002:14.8.22.2 SR15 admits only class numeric, object or pointer by value",
                "ISO §2023:14.9.23.3 SR15 admits only class message-tag, numeric, object or pointer by value",
                y2014: "ISO §2014:14.9.22.2 SR15 admits only class numeric, object or pointer by value"));
        return false;
    }

    /// <summary>A syntax rule of the INVOKE statement as the edition in force numbers its clause (the rules and their
    /// sub-items are numbered alike: §2002:14.8.22.2, §2014:14.9.22.2, §2023:14.9.23.3).</summary>
    internal string InvokeSyntaxRule(string rule) =>
        ctx.Edition.Edition.CiteFrom2002("§2002:14.8.22.2 " + rule, "§2023:14.9.23.3 " + rule, y2014: "§2014:14.9.22.2 " + rule);

    /// <summary>The INVOKE general rule that locates the method, or raises EC-OO-METHOD.</summary>
    internal string InvokeResolutionRule => InvokeGeneralRule("GR7b");

    /// <summary>What a rule calls the class-name operand: class-name-1 before COBOL-2023, object-class-name-1 from it.</summary>
    internal string ClassOperand => ctx.Edition.Edition.ObjectClassName + "-1";

    /// <summary>The INVOKE general rule that places the method's result into identifier-4 (§2023:14.9.23.4 GR8), as the edition in
    /// force numbers it; COBOL-85 has no INVOKE statement, so COBOL-2002's number stands there.</summary>
    internal string InvokeReturningRule =>
        ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.22.3 GR8", "§2023:14.9.23.4 GR8", "§2014:14.9.22.3 GR8");

    /// <summary>⛔ THE ONE RESOLUTION OF AN INVOKE'S RETURNING OPERAND (identifier-4), which the typed, the universal and the NULL receiver share: the
    /// receiving chokepoint (<see cref="ReceivingOperandBinder.ResolveReceiving"/>) and then <see cref="OoScreenReturning"/>'s SR11 and SR12. Null having
    /// reported: the chokepoint returns null only once it has reported (kb/Work PB1030), so a refused operand draws its one diagnostic and never a
    /// second one that names no rule (kb/Work PB6340).</summary>
    internal Place? OoResolveReturning(Core.DataReferenceContext retRef, string? methodName) =>
        host.Receiving.ResolveReceiving(retRef) is { } rp && OoScreenReturning(rp, retRef, methodName) ? rp : null;

    /// <summary>ISO §2023:14.9.23.3 SR11 and SR12 over a RESOLVED RETURNING item (identifier-4) — through the typed and the
    /// universal receiver alike, which is why it is one helper: identifier-4 "shall reference a data
    /// item defined in the file, working-storage, local-storage, or linkage section" (a report's PAGE-COUNTER was
    /// accepted), and a bit data item shall be byte-aligned (a misaligned one crossed). Both screens are the ones
    /// CALL's SR7/SR8 ask, from <see cref="ParameterConformance"/>. False having reported.</summary>
    private bool OoScreenReturning(Place rp, Core.DataReferenceContext retRef, string? methodName)
    {
        using var atItem = ctx.Edition.At(retRef);
        string subject = methodName is null ? "INVOKE RETURNING item" : $"INVOKE \"{methodName}\" RETURNING item";
        if (!host.Params.ScreenSection(rp, retRef, DiagnosticCatalog.InvokeOperandSection, subject,
                StorageSectionRule.InvokeReturning(ctx.Edition.Edition), addressAdmitted: false))
            return false;
        if (BitLayout.IsBitItem(rp.Item))
            host.Params.ScreenBitAlignment(rp, DiagnosticCatalog.InvokeBitAlignment, subject, BitAlignmentStatement.Invoke);
        return ActiveClassSubordinateAdmitted(rp, subject);
    }

    /// <summary>⛔ ISO §2023:14.9.23.3 SR13, ITS OWN SCREEN: "If Identifier-3, identifier-4, or identifier-5
    /// references a group item, there shall not be an item subordinate to that group item that is an object reference
    /// described with the ACTIVE-CLASS phrase." Asked of every INVOKE operand the rule names — a BY REFERENCE
    /// (identifier-3) or BY CONTENT (identifier-5) argument, typed or universal, and the RETURNING item (identifier-4,
    /// through <see cref="OoScreenReturning"/>) — before any conformance question. Nothing asked it before: such a group
    /// was refused only because the crossing has no character image for a group with an object leaf (the Tier-C
    /// reason), which named the wrong rule and would have turned into a silent acceptance the moment the carrier learned
    /// to cross a strongly-typed group (§2023:13.18.60.3 confines a subordinate object reference to one). False having
    /// reported.</summary>
    internal bool ActiveClassSubordinateAdmitted(Place p, string subject)
    {
        // The group and its subordinates through the ONE readers a level-66 alias answers too
        // (a no-THROUGH alias of such a group has its attributes, §2023:13.18.45.4 GR1, so asking IsGroup over the
        // alias's own entry, which has no Children, would admit it).
        if (p.DescribedItem is not { } g || !ItemCategory.IsGroupItem(g)) return true;
        if (RecordTree.SubordinatesOf(g).FirstOrDefault(d => d.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass })
            is not { } leaf)
            return true;
        ctx.Edition.Error(DiagnosticCatalog.InvokeActiveClassSubordinate,
            $"{subject} '{(p.DenotedItem ?? g).DisplayName}' is a group item with the subordinate object reference '{leaf.DisplayName}' "
            + "described with the ACTIVE-CLASS phrase (ISO §2023:14.9.23.3 SR13: \"there shall not be an item subordinate "
            + "to that group item that is an object reference described with the ACTIVE-CLASS phrase\")");
        return false;
    }

    /// <summary>The VALUE of literal-1, the method name — for the INVOKE statement (§2023:14.9.23.3 SR2: "Literal-1 shall
    /// be of class alphanumeric or national and shall not be a zero-length literal") and for every segment of the
    /// inline form, whose literal-1 §2023:8.4.3.4.3 SR3 holds to the same rule. Null when the literal is of neither class
    /// (a boolean literal or concatenation, <c>ALL</c> of a boolean literal), so the caller reports it under its own code. A
    /// figurative constant is a literal of class alphanumeric or national here (§2023:8.3.3.6.3 SR1, §2023:8.3.3.6.4 GR1) and names
    /// the method its characters spell (<see cref="LiteralCharacters"/>).
    /// <para>ONE decoder, the literal codec's: an alphanumeric, national, hexadecimal-alphanumeric or
    /// hexadecimal-national token decodes through <see cref="CobolLiteral.Decode"/>, so <c>NX"0047…"</c> has one
    /// national character per four-digit group (§2023:8.3.3.5.4 GR4) exactly as it does in a MOVE or a DISPLAY — a private
    /// copy here stripped the N and ran the ALPHANUMERIC hex codec, making every digit pair a character. An
    /// alphanumeric or national concatenation expression stands wherever a literal of that class may (§2023:8.8.3.3 GR3),
    /// in BOTH spellings.</para>
    /// <para>The value is written in the EDITION's spelling (<see cref="CobolNames.EditionSpelling"/>): the
    /// literal names a method as the word in its METHOD-ID does, and the lexer wrote that word in the edition's Annex C
    /// spelling, so below 2023 INVOKE O "X&lt;final sigma&gt;" finds METHOD-ID X&lt;sigma&gt; (Annex E.2 item 14 deleted
    /// the pair's mapping at 2023 only). The ONE producer of a method-name literal's value, so the statement form and
    /// every inline segment agree. A <paramref name="probe"/> (the statement funnel's diagnostic-free reading)
    /// folds a concatenation without reporting its §2023:8.8.3.2 length rule, which the binding reports once.</para></summary>
    internal string? OoMethodNameOf(Core.LiteralContext? lit, bool probe = false) =>
        OoMethodNameValueOf(lit, probe) is { } value ? CobolNames.EditionSpelling(value, ctx.Edition.Edition.Year) : null;

    /// <summary>The method-name a literal-alias word spells where literal-1 stands (ISO §2023:13.10.3 SR2; §2023:13.10.4 GR1 —
    /// "as if literal-1 … were written"): an alphanumeric or national constant-name's value, or the character of a symbolic-character
    /// (a figurative constant, §2023:12.3.7.4 GR11a), written in
    /// the edition's spelling exactly as <see cref="OoMethodNameOf(Core.LiteralContext?, bool)"/> writes a written literal.
    /// Null for a numeric or boolean constant, no literal "of class alphanumeric or national" (§2023:14.9.23.3 SR2).</summary>
    internal string? OoMethodNameOf(LiteralOperandBinder.LiteralAlias alias) =>
        LiteralCharacters.OfCharacterClass(host.Literal.AliasOperand(alias)) is { } name
            ? CobolNames.EditionSpelling(name, ctx.Edition.Edition.Year) : null;

    /// <summary>The literal's decoded value, before <see cref="OoMethodNameOf"/> writes it in the edition's spelling.</summary>
    private string? OoMethodNameValueOf(Core.LiteralContext? lit, bool probe)
    {
        if (lit?.nonNumericLiteral() is not { } nn) return null;
        if (nn.concatenationExpression() is { } concat)
            return ConcatFolder.ClassOf(concat, ctx.Data.LiteralEnv) is PicCategory.Boolean ? null
                : probe ? ConcatFolder.Peek(concat, ctx.Data.LiteralEnv).Value
                : ConcatFolder.Fold(concat, ctx.Edition, ctx.Data.LiteralEnv).Value;
        if (nn.figurativeConstant() is { } figurative)
            return LiteralCharacters.OfCharacterClass(
                probe ? host.Literal.PeekNonNumericLiteralOperand(nn) : host.Literal.FigurativeOperand(figurative));
        return QuotedLiteral.In(nn) is { Class: not LiteralClass.Boolean } literal ? literal.Value : null;
    }
}
