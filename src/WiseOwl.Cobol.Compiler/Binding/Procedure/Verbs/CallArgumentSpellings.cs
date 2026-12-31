// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>Which CALL format prints an argument as it is written (ISO §2023:14.9.4.2), and the report of a spelling the format in hand
/// does not print: the two formats share the grammar's <c>callArgument</c>, so the narrowing is asked here and by no arm that binds an
/// argument.</summary>
internal sealed class CallArgumentSpellings(BinderContext ctx, StatementBindContext host, CallTargetResolver program)
{
    /// <summary>The arguments refused before the target or any operand resolves, or null when the format is not known yet and the
    /// argument loop asks (<see cref="Format2OnlySpellingOf"/>).</summary>
    internal IReadOnlySet<Core.CallArgumentContext>? RefusedUpFront(Core.CallStatementContext call)
    {
        // Below the edition that introduced the program-prototype CALL there is one CALL format.
        // COBOL-85 has no program-prototype-names (ProgramPrototypeNamesExist), so with no AS phrase (itself refused below 2002
        // by `call-as-phrase-2002`) nothing can select Format 2, and every argument's spelling is judged here, each one, before
        // the target or any operand resolves: a CALL whose bind fails on an undefined name, or on an earlier refused argument,
        // still reports every spelling COBOL-85 lacks. From 2002 on the format depends on what the target resolves to (a
        // program-prototype-name is Format 2), so the judgement stays in the argument loop (CallArgumentBinder). The two answers
        // must agree, so the bare program-prototype-name spelling (CallTargetResolver.Resolve) asks the same
        // ProgramPrototypeNamesExist: a disagreement would make a bare self-name at 85 a CALL both judged up front and Format 2.
        if (call.callAsPhrase() is not null || program.ProgramPrototypeNamesExist) return null;
        var refused = new HashSet<Core.CallArgumentContext>();
        foreach (var a in call.callUsingPhrase()?.callArgument() ?? [])
        {
            var reduced = ActivationArguments.Reduce(a.expressionArgument());
            if (Format2OnlySpellingOf(a, reduced) is { } spelling)
            {
                if (!Format1Narrowing(spelling)) refused.Add(a);
            }
            // §1985:X.5.2.3 SR4 (Amendment 1): "Identifier-2 must not be a function-identifier.", the operand of
            // both USING phrases, so BY CONTENT as well as the keyword-less argument. The later editions take one in their
            // program-prototype CALL only, as they take a literal, so the edition gate is a construct row, asked here with the other
            // spellings COBOL-85 lacks, and the argument is skipped so the storage-section rule does not refuse it a second time.
            else if (FunctionIdentifierArgumentOf(a, reduced) is { } fnArg
                     && !ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.CallFunctionIdentifierArgument2002))
            {
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.CallFunctionIdentifierArgument2002,
                    $"CALL USING {WrittenSource.Of(fnArg)}");
                refused.Add(a);
            }
        }
        return refused;
    }

    /// <summary>The general format of the program-prototype CALL at the edition in force: §2023:14.9.4.2 Format 2, Format 3 of
    /// §2002:14.8.4.1 and §2014:14.9.4.1. COBOL-85 has no such format (§1985:X.5.2.2 prints one), and a spelling only it prints is
    /// reported there as the construct the edition lacks, except an OMITTED no edition admits, which is named against the 2023 format.</summary>
    private string PrototypeFormatCitation() =>
        ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.4.1 Format 3", "§2023:14.9.4.2 Format 2", "§2014:14.9.4.1 Format 3");

    /// <summary>A USING argument spelling that only §2023:14.9.4.2 Format 2 prints: BY VALUE, OMITTED, a literal or an expression, and
    /// the refusal text that names it. <paramref name="Written"/> is the argument as written
    /// (<c>CALL USING BY VALUE N</c>), and <paramref name="Construct"/> the construct row of the edition that introduced the
    /// spelling: below it (COBOL-85, which has one CALL format and neither the AS phrase nor program prototypes) the spelling
    /// is not a Format-2 spelling in the wrong format but a construct the edition lacks. <paramref name="Relaxed"/> is the relaxed rule that has a reading of it,
    /// or null.</summary>
    internal readonly record struct Format2OnlySpelling(string Written, DiagnosticMessage Refusal, string Construct, RelaxedRule? Relaxed);

    /// <summary>The predefined NULL an argument writes as its operand, in any of the four places the grammar lets an
    /// argument carry one: BY REFERENCE <c>NULL</c>, and the operand ActivationArguments.Reduce reduces BY CONTENT,
    /// BY VALUE and the bare argument to (§2023:8.4.3.10.3 SR1a; a NULL that reached the boolean node is still the
    /// literal). Null = the argument writes no NULL. One reader, so the edition verdict
    /// (<see cref="UnreservedKeywordReference"/>) is asked once per argument, not once per arm.</summary>
    private static Core.PredefinedNullContext? NullSpellingOf(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bare)
    {
        if (a.callByReference() is { } byRef) return byRef.predefinedNull();
        if (a.callByContent() is { } byContent)
            return ActivationArguments.Reduce(byContent.expressionArgument()).NonNumericLiteral?.predefinedNull();
        if (a.callByValue() is { } byValue)
            return ActivationArguments.Reduce(byValue.literal(), null, null, byValue.arithmeticExpression())
                .NonNumericLiteral?.predefinedNull();
        return bare.NonNumericLiteral?.predefinedNull();
    }

    /// <summary>True when the argument's NULL is an undeclared user word at this edition: §2023:8.9 reserves NULL from COBOL-2002 only,
    /// so below it <see cref="NullSpellingOf"/> names a token that is no predefined address, no literal-2 and no
    /// BY REFERENCE address, but identifier-2 (a Format 1 spelling) whose reference §2023:8.4.2.1 refuses. The one reader of that
    /// verdict: the argument loop reports it, and <see cref="Format2OnlySpellingOf"/> reads it so no pass judges the word as a
    /// literal the edition lacks, in whichever order the passes run.</summary>
    internal bool IsUndeclaredNullWord(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bare) =>
        NullSpellingOf(a, bare) is not null && UnreservedKeywordReference.IsFreeAt("NULL", ctx.Edition);

    /// <summary>The text of the numeric literal an argument consists of, its sign included, wherever the grammar put it: in the literal alternative of the operand or
    /// in its arithmetic one. Null when the argument is anything else, a figurative constant included.</summary>
    internal static string? NumericLiteralText(ActivationArguments.ArgumentOperand operand) => operand.SoleNumericLiteral ?? operand.Literal?.numericLiteral()?.GetText();

    /// <summary>The one question "is this argument spelling Format 2's?", asked once per
    /// argument before any arm binds it. §2023:14.9.4.2 prints Format 1's USING as <c>[ BY REFERENCE ] { identifier-2 } …</c>
    /// or <c>BY CONTENT { identifier-2 } …</c>; Format 2 alone prints BY VALUE, OMITTED, arithmetic-expression-1,
    /// boolean-expression-1 and literal-2. The grammar parses all of them wide because the formats share
    /// <c>callArgument</c>, so every alternative is named here and refused here, never by the arm that binds it: the
    /// per-arm narrowing would leave the two OMITTED arms without one. So every alternative of <c>callArgument</c>,
    /// <c>callByReference</c>, <c>callByContent</c> and <c>callByValue</c> has to be read here.
    /// <para>Null = Format 1 prints the spelling (identifier-2, an address-identifier, a function-identifier, which
    /// §2023:14.9.4.4 GR8 makes an identifier and SR3 then refuses, <see cref="CallOperandScreens.ScreenSoleIdentifier"/>). A NULL the
    /// edition leaves free is none of those but an undeclared identifier-2 (<see cref="IsUndeclaredNullWord"/>), so it is null
    /// here and the argument draws the undefined reference alone.</para></summary>
    internal Format2OnlySpelling? Format2OnlySpellingOf(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bare)
    {
        // The program-prototype format is the one a CALL selects by writing NESTED or program-prototype-name-1 after its optional
        // `{ identifier-1 | literal-1 } AS` (§2023:14.9.4.2 Format 2; Format 3 of §2002:14.8.4.1 and §2014:14.9.4.1); the formats that
        // name no prototype print USING as `[ BY REFERENCE ] { identifier-2 } …` or `BY CONTENT { identifier-2 } …` only.
        string prototypeFormat = PrototypeFormatCitation();
        string shared = $" belongs to the program-prototype CALL ({prototypeFormat}), which a CALL selects by writing NESTED or a "
            + "program-prototype-name";
        if (a.callByValue() is { } byValue)
            return new($"CALL USING {WrittenSource.Of(byValue)}",
                DiagnosticArms.CallContentOperandFormat.CallUsingCallNamesNoPrototype.With(WrittenSource.Of(byValue), shared),
                Constructs.CallByValue2002, CrossesByValue(byValue) ? RelaxedRules.CallByValue : null);
        if (a.callByReference() is { } byRef)
            return byRef.OMITTED() is not null ? OmittedSpelling("BY REFERENCE OMITTED") : null;
        if (a.callByContent() is { } byContent)
        {
            if (byContent.expressionArgument().addressIdentifier() is not null || IsUndeclaredNullWord(a, bare)) return null;
            var (cLit, _, _, cDref, cBool, cArith) = ActivationArguments.Reduce(byContent.expressionArgument());
            bool expressionOperand = cBool is not null || cLit is not null
                || (cDref is not null && host.Literal.LiteralAliasOf(cDref) is not null)
                || (cArith is not null && cDref is null && !CallArgumentBinder.IsSoleIdentifierExpression(cArith));
            return expressionOperand
                ? new($"CALL USING {WrittenSource.Of(byContent)}",
                      DiagnosticArms.CallContentOperandFormat.ExpressionOperandContentPhraseCallNames.With(WrittenSource.Of(byContent),
                shared), Constructs.CallLiteralExpressionArgument2002,
                      LiteralReading(ActivationArguments.Reduce(byContent.expressionArgument())))
                : null;
        }
        if (a.expressionArgument()?.addressIdentifier() is not null || bare.Reference is not null || IsUndeclaredNullWord(a, bare)) return null;
        if (a.OMITTED() is not null) return OmittedSpelling("OMITTED");
        bool bareNonIdentifier = a.expressionArgument()?.literal() is not null || bare.Bool is not null
            || bare.SoleNumericLiteral is not null
            || (bare.Arith is { } arith && !CallArgumentBinder.IsSoleIdentifierExpression(arith));
        return bareNonIdentifier
            ? new($"CALL USING {WrittenSource.Of(a)}",
                  DiagnosticArms.CallContentOperandFormat.KeywordLessLiteralExpressionArgumentBare.With(WrittenSource.Of(a), shared), Constructs.CallLiteralExpressionArgument2002,
                  LiteralReading(bare))
            : null;

        // A literal, whose numeric form is a 32-bit integer: no compatibility mode has a reading of a larger number or of an expression.
        static RelaxedRule? LiteralReading(ActivationArguments.ArgumentOperand operand) =>
            NumericLiteralText(operand) is { } number ? IsBinaryInteger(number) ? RelaxedRules.CallArgumentLiteral : null
            : operand.Bool is not null || operand is { Reference: null, Arith: { } arithmetic } && !CallArgumentBinder.IsSoleIdentifierExpression(arithmetic) ? null
            : RelaxedRules.CallArgumentLiteral;

        // Of what §2023:14.9.4.3 SR22 and SR23 let the program-prototype CALL pass by value: an address, an item, a constant, a numeric function and a 32-bit integer.
        bool CrossesByValue(Core.CallByValueContext value)
        {
            if (value.addressIdentifier() is not null) return true;
            var operand = ActivationArguments.Reduce(value.literal(), null, null, value.arithmeticExpression());
            if (NumericLiteralText(operand) is { } number) return IsBinaryInteger(number);
            if (operand.Literal is { } literal) return CallOperandScreens.ByValueLiteralAdmitted(literal);
            if (operand.Reference is not { } reference) return SoleOperand.FunctionCall(operand.Arith) is { } function && IsNumericFunction(function);
            if (host.Literal.LiteralAliasOf(reference) is { } alias) return alias.IsNumeric;
            // An operand that identifies nothing is reported for that.
            return ctx.Refs.Probe(reference) is not { } item || item.OperandCategory is PicCategory.Numeric or PicCategory.Pointer or PicCategory.ProgramPointer
                or PicCategory.FunctionPointer or PicCategory.ObjectReference;
        }

        bool IsNumericFunction(Core.FunctionCallContext function) =>
            function.lengthOfPhrase() is not null
            || function.refFunctionName1 is { } name && FunctionWord.OfToken(name.Start, ctx.Data.CobolWords).Canonical is { } canonical
                && IntrinsicCatalog.TryGet(canonical, out var signature) && signature.Type is (IntrinsicType.Numeric or IntrinsicType.Integer);

        static bool IsBinaryInteger(string number) =>
            int.TryParse(number, System.Globalization.NumberStyles.AllowLeadingSign, System.Globalization.CultureInfo.InvariantCulture, out _);

        Format2OnlySpelling OmittedSpelling(string spelling) =>
            new($"CALL USING {spelling}", DiagnosticArms.CallContentOperandFormat.OmittedPhraseUsingPhraseCallNames.With(spelling, shared), Constructs.OmittedArguments2002, RelaxedRules.CallArgumentOmitted);
    }

    /// <summary>The function-identifier argument <paramref name="a"/> writes as identifier-2, a sole <c>FUNCTION</c> reference
    /// after BY CONTENT or with no phrase (§2023:14.9.4.4 GR8 regards it as an identifier), or null. The COBOL-85 question of
    /// §1985:X.5.2.3 SR4, "Identifier-2 must not be a function-identifier"; BY REFERENCE prints no function
    /// operand in the grammar (<c>receivingIdentifier</c>), and the function-name without the word FUNCTION needs a REPOSITORY
    /// paragraph, which COBOL-85 has not.</summary>
    private static Core.FunctionCallContext? FunctionIdentifierArgumentOf(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bare)
    {
        var operand = a.callByContent() is { } byContent
            ? ActivationArguments.Reduce(byContent.expressionArgument()).Arith
            : a.callByReference() is null && a.callByValue() is null ? bare.Arith : null;
        // LENGTH OF is no function-identifier of the standard: its vendors pass it BY CONTENT at every edition.
        return operand is not null && SoleOperand.FunctionCall(operand) is { } call && call.lengthOfPhrase() is null ? call : null;
    }

    /// <summary>The one framing of §2023:14.9.4.2 Format 1's narrowing, for every spelling <see cref="Format2OnlySpellingOf"/> names, at
    /// every edition: the edition-conformance pass gates no CALL argument spelling. An error unless a compatibility mode accepts it, under <c>--permissive</c> too
    /// (docs/conformance D-CALLV). Below the edition that introduced the spelling (COBOL-85) there is one CALL format and no
    /// program-prototype CALL to point to, so the report is the construct the edition lacks, COBOL0900 through its row.</summary>
    /// <returns>Whether the spelling is accepted, which only a compatibility mode does (<see cref="Format2OnlySpelling.Relaxed"/>): the argument
    /// then binds as it does in the program-prototype CALL.</returns>
    internal bool Format1Narrowing(Format2OnlySpelling spelling)
    {
        if (ConstructRegistry.IsAvailable(ctx.Edition.Edition, spelling.Construct)) return ctx.Edition.Relaxed(spelling.Relaxed, spelling.Refusal);
        ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, spelling.Construct, spelling.Written);
        return false;
    }
}
