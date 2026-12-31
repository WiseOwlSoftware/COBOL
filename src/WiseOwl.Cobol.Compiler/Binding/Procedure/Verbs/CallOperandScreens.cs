// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>The rules a CALL statement puts on an operand once it is bound: the storage section of identifier-2 and identifier-3
/// (ISO §2023:14.9.4.3 SR3), the class of a BY VALUE operand (SR22), the numeric literal-2 (SR23), and the answer to an operand that
/// names nothing.</summary>
internal sealed class CallOperandScreens(BinderContext ctx, StatementBindContext host, CallTargetResolver program)
{
    /// <summary>The one answer to "may this literal-position operand cross BY VALUE?": CALL §2023:14.9.4.3 SR23 and
    /// its INVOKE twin §2023:14.9.23.3 SR16 are the same sentence ("If literal-2 or its corresponding formal parameter
    /// is specified with the BY VALUE phrase, literal-2 shall be a numeric literal"), so both screens ask here
    /// (BY VALUE ZERO is admitted, not only NULL).
    /// <list type="bullet">
    /// <item>A numeric literal.</item>
    /// <item>The figurative ZERO without ALL. It is a numeric literal wherever a literal is restricted to numeric
    /// (§2023:8.3.3.6.3 SR1a, <see cref="LiteralOperandBinder.IsNumericRestrictedZero"/>). <c>ALL ZERO</c> is not one.</item>
    /// <item>NULL, which is not literal-2 at all. §2023:8.4.3.1.2 makes it an IDENTIFIER (Format 8,
    /// predefined-address; Format 6, predefined-object) of class pointer (§2023:8.4.3.10.1) or object (§2023:8.4.3.7.3
    /// SR2), carried by the grammar's `predefinedNull` rule. As identifier-4 it answers to §2023:14.9.4.3 SR22
    /// ("identifier-4 shall be of class numeric, object, or pointer"), which both of its classes satisfy.</item>
    /// </list></summary>
    internal static bool ByValueLiteralAdmitted(Core.LiteralContext lit) =>
        lit.numericLiteral() is not null || lit.nonNumericLiteral() is { } nn && ByValueLiteralAdmitted(nn);

    /// <summary>The nonnumeric literal's half of <see cref="ByValueLiteralAdmitted(Core.LiteralContext)"/>: the
    /// figurative ZERO without ALL, or NULL. It is asked of a literal the §2023:14.9.4.4 GR8 reduction recovered from a
    /// boolean node, which carries no <c>literal</c> context of its own.</summary>
    internal static bool ByValueLiteralAdmitted(Core.NonNumericLiteralContext nn) =>
        LiteralOperandBinder.IsNumericRestrictedZero(nn.figurativeConstant()) || nn.predefinedNull() is not null;

    /// <summary>ISO §2023:14.9.4.3 SR23, "If literal-2 or its corresponding formal parameter is specified with the
    /// BY VALUE phrase, literal-2 shall be a numeric literal." The refusal names the rule. Leaving it to the
    /// grammar's expression spine, which bottoms out at
    /// <c>numericLiteral | ZERO_ARITH | functionCall | dataReference | ( … )</c>, would give a raw ANTLR
    /// "no viable alternative" that names no rule, and could not reach the rule's second subject (a keyword-less
    /// literal-2 whose formal carries the phrase).</summary>
    internal void Sr23LiteralIsNumeric(Core.LiteralContext lit, string subject)
    {
        if (ByValueLiteralAdmitted(lit)) return;
        Sr23Refusal(WrittenSource.Of(lit), subject);
    }

    /// <summary><see cref="Sr23LiteralIsNumeric(Core.LiteralContext, string)"/> for a nonnumeric literal the §2023:14.9.4.4
    /// GR8 reduction recovered from a boolean node.</summary>
    internal void Sr23LiteralIsNumeric(Core.NonNumericLiteralContext lit, string subject)
    {
        if (ByValueLiteralAdmitted(lit)) return;
        Sr23Refusal(WrittenSource.Of(lit), subject);
    }

    private void Sr23Refusal(string spelling, string subject) =>
        ctx.Edition.Error(DiagnosticArms.CallByValueLiteralKind.Literal2NumericLiteral, spelling, subject,
        CallSyntaxRules.Rule(ctx.Edition.Edition, 23));

    /// <summary>The <see cref="Sr23LiteralIsNumeric(Core.LiteralContext, string)"/> twin for a literal-alias argument. A
    /// constant-name is literal-2 by substitution (§2023:13.10.4 GR1) with the substituted literal's class and category
    /// (GR2), so SR23 is a question about that literal and never about the name (§2023:13.10.3 SR2 is the admission, a
    /// constant-name "may be used anywhere that a format specifies a literal of [its] class and category"); a
    /// symbolic-character is a figurative constant other than ZERO, the only one §2023:8.3.3.6.3 SR1a admits where a
    /// literal is restricted to numeric, so it never satisfies SR23.</summary>
    internal void Sr23AliasIsNumeric(LiteralOperandBinder.LiteralAlias alias, string subject)
    {
        if (alias.IsNumeric) return;
        ctx.Edition.Error(DiagnosticArms.CallByValueLiteralKind.ArgumentRequiresLiteral2NumericLiteral, alias.Word, subject,
            alias.Described, CallSyntaxRules.Rule(ctx.Edition.Edition, 23));
    }

    /// <summary>
    /// ISO §2023:14.9.4.3 SR22: a BY VALUE operand "shall be of class numeric, object, or pointer": the one class screen,
    /// shared by the explicit by value arm and the Format-2 bare argument whose formal is BY VALUE (so the
    /// two arms do not each run half the rule).
    /// </summary>
    /// <remarks>
    /// <para>
    /// Classify the underlying reference, not the wrapper: <see cref="ParameterConformance.ValueArgumentClass"/>
    /// unwraps a bare identifier (BoundNumRef) and an index-name (BoundIndexRef, class index). It is
    /// the same class answer the function-identifier's §2023:8.4.3.2.3 SR10 screen asks, and every arm
    /// asks it, so no arm classifies by its own reading. The refusal names the class through
    /// <c>OperandClass.ClassNameOf</c>: a strongly-typed group's class is its type-name (§2023:8.5.2.1).
    /// </para>
    /// <para>
    /// An error, under <c>--permissive</c> too. A CALL passes BY VALUE only in its program-prototype format, whose formal
    /// parameter is itself of class numeric, object or pointer (§2023:14.2.2 SR2), and an operand of another class does not
    /// conform to one (§2023:14.8.2.3.3). GnuCOBOL accepts an alphanumeric operand as an extension and assumes BY CONTENT, a
    /// different passing mode from the one written.
    /// </para>
    /// <para>
    /// Fail-open on an undecidable class, exactly as the intrinsic screen does: a false reject turns legal
    /// COBOL away, a missed one leaves a rule unenforced, and only the first is forbidden outright.
    /// </para>
    /// </remarks>
    internal void ValueClassScreen(BoundOperand operand, string what)
    {
        using var atOperand = ctx.Edition.On(operand);
        if (ParameterConformance.ValueArgumentClass(operand) is not { } actual
            || actual is Table2Class.Numeric or Table2Class.Object or Table2Class.Pointer) return;
        string rule = $"CALL USING BY VALUE operand '{what}' is of class {OperandClass.ClassNameOf(operand, actual)}; "
            + $"{CallSyntaxRules.Rule(ctx.Edition.Edition, 22)} admits only class numeric, object or pointer by value";
        ctx.Edition.Error(DiagnosticArms.CallByValueOperandClass.OperandClassRequires, rule);
    }

    /// <summary>An unresolved CALL operand: a SCREEN SECTION name draws the cited §2023:14.9.4.3
    /// SR3/SR7 rejection at bind time, which distinguishes "declared in an unsupported section"
    /// from "not defined" (a BoundUnsupported would put the answer off to run time, the wrong stage).
    /// Everything else gets the resolver's refusal, or a rejection already reported.</summary>
    /// <param name="dref">The operand as written.</param>
    /// <param name="role">What the operand is in the statement, as the message names it.</param>
    /// <param name="answer">The sending resolver's closed answer; absent for a receiving operand,
    /// whose chokepoint (<see cref="ReceivingOperandBinder.ResolveReceiving(Core.DataReferenceContext)"/>) reports every null it returns.</param>
    internal BoundStatement OperandUnresolved(Core.DataReferenceContext dref, string role, RefResolution? answer = null)
    {
        using var atOperand = ctx.Edition.At(dref);
        if (dref.cobolWord() is { } screenWord && ctx.Data.Symbols.DataNames.DeclaresScreenName(screenWord.GetText()))
        {
            string text = WrittenSource.Of(dref);
            var sections = role.StartsWith("RETURNING") ? StorageSectionRule.CallReturning(ctx.Edition.Edition) : StorageSectionRule.CallUsing(ctx.Edition.Edition);
            return BoundRejected.Report(ctx.Edition, DiagnosticArms.CallOperandSection.CallNamesScreenSectionEntryRequires, role, text,
                EditionInfo.Designated(sections.Clause), sections.Sections);
        }
        return answer?.Refusal(ctx.Edition) ?? BoundRejected.Reported(ctx.Edition);
    }

    /// <summary>SR3 of the CALL that names no prototype, asked of an argument that is no reference to storage. "Identifier-2 shall reference
    /// an address-identifier or a data item defined in the file, working-storage, local-storage, or linkage section" (§2023:14.9.4.3 SR3; §2014:14.9.4.2
    /// SR3; §2002:14.8.4.2 SR3 with the communication section) stands before the rule's BY REFERENCE sentence and has no condition, so it governs the BY
    /// CONTENT operand of that format, whose only operand is identifier-2 (the program-prototype format's BY CONTENT operand is identifier-4, which no
    /// section rule names). <c>--permissive</c> refuses it too (docs/conformance D-CALLV). <paramref name="kind"/> says what the operand references instead; null when it meets the rule. An object property is
    /// "specified wherever a data item with that description would be valid" (§2023:8.4.3.9.3 SR5) and never comes here. <paramref name="relaxed"/> is the relaxed rule
    /// that describes such an argument, or null.</summary>
    internal void ScreenNoSection(string? kind, Antlr4.Runtime.ParserRuleContext written, RelaxedRule? relaxed = null)
    {
        if (kind is null) return;
        using var atOperand = ctx.Edition.At(written);
        var rule = StorageSectionRule.CallUsing(ctx.Edition.Edition);
        ctx.Edition.Relaxed(relaxed, DiagnosticArms.CallOperandSection.CallUsingArgumentReferencesRequiresAddress.With(WrittenSource.Of(written), kind,
            EditionInfo.Designated(rule.Clause), rule.Sections));
    }

    /// <summary><see cref="ScreenNoSection"/> of an argument that is a function-identifier, an inline method invocation, an object-view
    /// or SELF. An object-view is a reference of its identifier-1 (§2023:8.4.3.5.4 GR1), so the rule is asked of that. SUPER and NULL
    /// have rules of their own, which their binding reports.</summary>
    internal void ScreenSoleIdentifier(Core.ArithmeticExpressionContext expression)
    {
        switch (SoleOperand.OoIdentifier(expression))
        {
            case null:
                ScreenNoSection(SectionDataItem.FunctionValueKind(ctx.Edition.Edition), expression, RelaxedRules.CallArgumentFunction);
                break;
            case Core.InlineMethodInvocationContext:
                ScreenNoSection("a temporary data item, the value the method returns", expression);
                break;
            case Core.SelfAndSuperContext self when self.SELF() is not null:
                ScreenNoSection(SelfKind, expression);
                break;
            case Core.ObjectViewContext { } view when view.objectReferenceTerm() is var term:
                if (term.functionCall() is not null)
                    ScreenNoSection(SectionDataItem.FunctionValueKind(ctx.Edition.Edition), expression);
                else if (term.selfAndSuper()?.SELF() is not null)
                    ScreenNoSection(SelfKind, expression);
                else if (term.dataReference() is { } viewed && !ctx.Refs.ObjectProperties.IsObjectPropertyReference(viewed))
                    ScreenNoSection(ctx.Refs.Probe(viewed)?.NonSectionKind, expression);
                break;
        }
    }

    private const string SelfKind = "the predefined object reference SELF, which no DATA DIVISION entry describes";

    /// <summary>ISO §2023:14.9.4.3 SR20, broken by a keyword-less identifier of the program-prototype CALL for which GR9 a)2 assumes BY
    /// CONTENT: the phrase "shall not be omitted when identifier-4 is an identifier that is permitted as a receiving operand, except
    /// that BY CONTENT may be omitted when identifier-4 is an object property". Such an identifier is one that may receive and that SR3 keeps
    /// from BY REFERENCE: PAGE-COUNTER, a sum counter, and the working-storage and file data of a factory or an instance object. A
    /// BY VALUE formal parameter gives the argument BY VALUE (GR9 b) and the question does not arise.</summary>
    internal void ReportOmittedContent(Core.DataReferenceContext written)
    {
        using var atOperand = ctx.Edition.At(written);
        ctx.Edition.Error(DiagnosticArms.CallContentPhraseOmitted.CallUsingArgumentPermittedReceivingOperand, WrittenSource.Of(written),
            CallSyntaxRules.Rule(ctx.Edition.Edition, 3), CallSyntaxRules.Rule(ctx.Edition.Edition, 20), WrittenSource.Of(written));
    }

    /// <summary>The CALL operand chokepoint, ISO §2023:14.9.4.3 SR3/SR6/SR7/SR8/SR10/SR11/SR12/SR18
    /// over the resolved mode (after GR5's transitivity or GR9's formal derivation), for every Place-carrying
    /// USING argument and the RETURNING item, so both arms of every dispatch meet the same law.</summary>
    /// <param name="p">The operand's place.</param>
    /// <param name="written">The operand's reference as written, the storage-section screen's object-property
    /// test and its diagnostic text.</param>
    /// <param name="mode">How the argument is passed, once GR5 or GR9 has decided it.</param>
    /// <param name="formatTwo">Whether the statement is Format 2, which names a program-prototype.</param>
    /// <param name="isReturning">Whether the operand is the RETURNING item, not a USING argument.</param>
    internal void ScreenCallOperand(Place p, Core.DataReferenceContext written, CobolPassMode mode, bool formatTwo,
                                   bool isReturning)
    {
        using var atOperand = ctx.Edition.At(written);
        var item = p.Item;
        string? name = item.DisplayName;
        string role = isReturning ? "RETURNING item" : "USING argument";

        // SR3 sentence 1 / SR7: "a data item defined in the file, working-storage, local-storage, or linkage
        // section" (a report's PAGE-COUNTER crossing BY REFERENCE is refused as a RETURNING item). SR3
        // governs identifier-2, which is every USING operand of Format 1 and the BY REFERENCE operand of Format 2
        // (Format 2's BY CONTENT / BY VALUE operand is identifier-4, which no section rule names); SR7 governs the
        // RETURNING item of both formats. The one screen (ParameterConformance) INVOKE's SR9/SR11 ask too.
        // At COBOL-85 the same requirement is the edition's own §1985:X.5.2.3 SR3, which names every operand of the
        // USING phrase and admits no address-identifier (the 1985 CALL has no 2002+ Format 2, so formatTwo is
        // false and every operand is screened): the '85
        // DEBUG-ITEM register is refused under that rule, not under a 2023 rule about a register that edition lacks.
        if (ctx.Edition.Edition.CallUsingHasOneSectionRule)
            host.Params.ScreenSection(p, written, DiagnosticCatalog.CallOperandSection, $"CALL {role}",
                StorageSectionRule.CallUsing(ctx.Edition.Edition), addressAdmitted: false);
        else if (isReturning || !formatTwo || mode is CobolPassMode.Reference)
            host.Params.ScreenSection(p, written, DiagnosticCatalog.CallOperandSection, $"CALL {role}",
                isReturning ? StorageSectionRule.CallReturning(ctx.Edition.Edition) : StorageSectionRule.CallUsing(ctx.Edition.Edition),
                addressAdmitted: !isReturning);

        // The any length screen is exactly as wide as the two rules that state it:
        //   SR11 (FORMAT 1), "Identifier-2 and identifier-3 shall not be described with the ANY LENGTH clause":
        //        every USING operand in every mode, and the RETURNING item.
        //   SR18 (FORMAT 2): "Identifier-4 shall not be described with the ANY LENGTH clause": identifier-4 is
        //        the BY CONTENT / BY VALUE operand of the Format-2 figure, so only those modes.
        // A FORMAT-2 BY REFERENCE identifier-2 and a Format-2 identifier-3 are not screened here, because no
        // syntax rule forbids them: SR25 hands both to §2023:14.8's conformance rules, which admit an ANY LENGTH
        // operand against an ANY LENGTH formal/returning item, §2023:14.8.2.3.2 rule e) ("If the argument is
        // described with the ANY LENGTH clause, the corresponding formal parameter shall be described with the
        // ANY LENGTH clause") and §2023:14.8.3.3 rule 4 (the receiving returning item likewise), and the
        // run-time relations the CallConformanceScreen checks ask (ArgumentConformance / ReturningConformance) state exactly those.
        // Firing the screen for every Format-2 operand would refuse a contained program that forwards its own ANY
        // LENGTH formal `CALL "C" AS NESTED USING BY REFERENCE L` to another ANY LENGTH formal: legal source
        // (§2023:13.18.2.3 SR2/SR3 make such a formal exist only in a contained program, function or method).
        // The split by format is 2014's (§2014:14.9.4.2 SR11 / SR18). COBOL-2002 states one rule under all formats,
        // "Identifier-2, identifier-3, and identifier-4 shall not be described with the ANY LENGTH clause"
        // (§2002:14.8.4.2 SR10), so there every USING operand and the RETURNING item of every format is screened
        // (DialectBehavior.CallAnyLengthOperandRuleByFormat).
        bool byFormat = DialectBehaviors.IsActive(DialectBehavior.CallAnyLengthOperandRuleByFormat, ctx.Edition.DialectLevel);
        bool anyLengthBanned = !byFormat || !formatTwo || (!isReturning && mode is CobolPassMode.Content or CobolPassMode.Value);
        // The rule asks the description of the argument, and the item a reference modifier makes has no ANY LENGTH clause (docs/conformance D-RM1).
        // COBOL-85 has no ANY LENGTH clause; the first edition to state the rule is cited there.
        if (p.DescribedItem is { IsAnyLength: true } && anyLengthBanned)
        {
            var refusal = DiagnosticArms.AnyLengthCallArgument.CallDescribedAnyLengthClause.With(role, name, formatTwo ? 18 : 11, formatTwo ? 18 : 11);
            if (formatTwo || isReturning) ctx.Edition.Error(refusal);
            else ctx.Edition.Relaxed(RelaxedRules.AnyLengthArgument, refusal);
        }

        // SR3 sentence 2: BY REFERENCE (specified or implied) shall not carry factory/instance object data.
        if (!isReturning && mode is CobolPassMode.Reference && ctx.Data.Oo.IsObjectData(item))
            ctx.Edition.Error(DiagnosticArms.CallByReferenceObjectData.Identifier2NotDefinedWorkingStorage, name,
                CallSyntaxRules.Rule(ctx.Edition.Edition, 3));

        // SR10 (Format 1, BY REFERENCE specified or implied).
        // The kinds it names are COBOL-2002's: below it the clause that gives an operand one is refused at its entry, and that is the one report.
        if (!isReturning && !formatTwo && mode is CobolPassMode.Reference && program.ProgramPrototypeNamesExist)
        {
            string? kind =
                StrongTypeModel.IsStrongGroup(item) ? "a strongly-typed group item"
                : p.Pic?.Category is PicCategory.ObjectReference ? "a data item of class object"
                : p.Pic?.Category is PicCategory.Pointer or PicCategory.ProgramPointer
                                     or PicCategory.FunctionPointer ? "a data item of class pointer"
                : null;
            if (kind is not null)
                ctx.Edition.Error(DiagnosticArms.CallByReferenceOperandKind.CallUsingReferenceFormat1Pass, name, kind,
                    CallSyntaxRules.Rule(ctx.Edition.Edition, 10), CallSyntaxRules.Conformance(ctx.Edition.Edition));
        }

        // SR12 (Format 1, any mode): no variable-length group (§2023:8.5.1.12.1), the one predicate.
        // Both conjuncts of the `!isReturning && !formatTwo` gate follow the standard, and this screen must not be
        // copied to INVOKE. In the printed standard SR12 sits under the Format 1 heading, which opens
        // at SR10 and closes at SR13's `FORMAT 2`, and its sentence names identifier-2 only, never
        // identifier-3, the RETURNING item of SR7/SR9. Format 2's own law is SR25: "The rules for conformance
        // specified in 14.8.2, Parameters and 14.8.3, Returning items apply", and §2023:14.8.2.2 / §2023:14.8.3.2 admit
        // a variable-length group subject to the §2023:8.5.1.12 compatibility relation rather than forbidding it,
        // with §2023:14.9.4.4 GR3d making the verdict a runtime EC-PROGRAM-ARG-MISMATCH where the callee's
        // description is not statically visible. §2023:14.9.23.3 SR1-SR17 (INVOKE) contains no such prohibition at
        // all; an SR12 copy there would reject legal source. The compatibility relation itself is the
        // §2023:8.5.1.12 walk (ActivationClauses.VariableLengthViolation) asked at all three Format-2 / INVOKE
        // boundaries, with the crossing carried by CobolVarGroup, so this gate stays
        // exactly as narrow as SR12's own sentence.
        if (!isReturning && !formatTwo && VariableLengthCompatibility.IsVariableLength(item))
            ctx.Edition.Error(DiagnosticArms.CallVariableLengthGroup.CallUsingArgumentReferencesVariableLength, name,
                CallSyntaxRules.Rule(ctx.Edition.Edition, 12));

        // SR6 (BY REFERENCE argument) / SR8 (RETURNING): a bit item must sit statically on a byte boundary, the
        // proof the function-identifier's §2023:8.4.3.2.3 SR14 asks too, so it lives in ParameterConformance.
        if ((isReturning || mode is CobolPassMode.Reference) && BitLayout.IsBitItem(item))
            host.Params.ScreenBitAlignment(p, DiagnosticCatalog.CallBitAlignment, $"CALL {role}",
                isReturning ? BitAlignmentStatement.CallReturning : BitAlignmentStatement.CallReference);
    }
}
