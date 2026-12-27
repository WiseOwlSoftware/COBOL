// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// The class condition (ISO §2023:8.8.4.4): the operand screen every class test asks (<see cref="CheckClassConditionOperand"/>),
/// the standard class words and a user-defined class-name, written whole or as a partial expression of EVALUATE. One of the
/// four parts <see cref="ConditionBinder"/> composes.
/// </summary>
internal sealed class ClassConditionBinder(BinderContext ctx, RelationConditionBinder relation)
{

    /// <summary>The one ISO §2023:8.8.4.4.3 operand screen for a class condition: SR1, which names every
    /// alternative, and then the rules that name this alternative, read off
    /// <see cref="ClassConditionModel"/>'s table in its own order (category rules before usage rules, so an
    /// operand breaking both is reported against the rule that speaks about its category). The first broken
    /// rule is reported and the screen stops: one condition, one diagnostic.
    /// <para>It is not only the boolean-category screen. A test of just
    /// <c>pic is not { Category: PicCategory.Boolean }</c> would never ask SR1's class list of any operand, and
    /// <c>IF IX IS NUMERIC</c> over a USAGE INDEX item would compile clean and print TRUE. An index data item's storage profile carries category NUMERIC (the occurrence number is a number),
    /// which is exactly why the class question may not be answered from the storage category:
    /// §2023:13.18.60.4 GR10, "The class and category of an index data item are index".</para></summary>
    public void CheckClassConditionOperand(BoundOperand op, char kind)
    {
        using var atOperand = ctx.Edition.On(op);
        // The rules are about the operand the program wrote, not the item that holds an EVALUATE subject's value for the statement.
        op = relation.Written(op);
        using var _ = ctx.Edition.On(op);   // the rules are about the operand, an EVALUATE subject too: a refusal stands on it
        // §2023:8.8.4.4.3 SR1: a strongly-typed group item may not appear in a class condition, it has
        // its own unique class and category (the type-name), not one of the general classes a class condition tests.
        // This arm keeps the COBOL1533 strong-typing family's own code; SR1's other two arms are COBOL2200.
        if (op is BoundFieldOperand fg && StrongTypeModel.IsStrongGroup(fg.Place.Item))
        {
            ctx.Edition.Error(DiagnosticArms.StrongClassCondition.StronglyTypedGroupItemMayNot);
            return;
        }
        // §2023:8.8.4.4.2 prints identifier-1: an operand written as an arithmetic expression, an operator, a sign or
        // enclosing parentheses: `(N) IS NUMERIC`, `(FUNCTION ABS(N)) IS NUMERIC`, `(LINAGE-COUNTER) IS NUMERIC`
        // (each binds as the expression it is), would answer from its decoded value instead of the
        // item's characters. Asked of the binder's statement, never the tree's shape: the
        // expression binder drops grouping parentheses, so the tree of `(FUNCTION ABS(N))` is the function-identifier's
        // own. A function-identifier (also one folded at bind time, BoundNumericLiteral { FunctionValue: true }) and a counter register written sole are identifiers whose value is computed
        // (§2023:8.5.2.12 items 3-7) and stay admitted. A literal or figurative constant is no identifier either
        // (`IF 5 IS NUMERIC` would otherwise compile and abort at run time), and a boolean operand enclosed in parentheses is
        // an expression too (§2023:8.8.2; BooleanExpressionBinder.EnclosedBooleanOperand).
        if (op is BoundOperandError) return;   // refused where it was written (SubjectWrittenAsExpression), and reported
        if (op is { ExpressionAsWritten: true } or BoundStringLiteral or BoundNumericLiteral { FunctionValue: false } or BoundFigurative or BoundAllLiteral)
        {
            ReportSubjectNotIdentifier();
            return;
        }
        if (ClassConditionModel.Sr1Refusal(op, ctx.Edition.Edition) is { } why)
        {
            ctx.Edition.Error(DiagnosticArms.ClassConditionOperandClass.ClassConditionIdentifier1NotReference, why);
            return;
        }
        if (ClassConditionModel.For(kind) is not { } alt) return;
        // The operand's category through the one operand-category reader, and its USAGE off its item's OperandPic.
        // Both are the operand's, never a raw Pic: a GROUP-USAGE BIT operand is category boolean with as-if usage
        // bit (§2023:13.18.29.4 GR1a/b, a raw Pic would let `IF BIT-GROUP IS NUMERIC/ALPHABETIC` compile while the elementary
        // twin is rejected), and a reference-modified slice has its item's usage but the
        // category §2023:8.4.3.3.4 GR6 gives it, a numeric item's slice alphanumeric (national when the usage is national), so
        // `IF NUM (1:2) IS ALPHABETIC` is not an SR4 violation and `IF NUM (1:2) IS NEAREST-TO-ZERO` is an SR6
        // one (the renderer half reads the same reader).
        // Every operand shape is classified, not only a data-item reference. §2023:8.5.2.12 items
        // 3-7 make LINAGE-COUNTER, LINE-COUNTER, PAGE-COUNTER and every numeric / integer function a category-numeric
        // data item, and they bind as computed operands; a null category would make SR4-SR6
        // fail open over them, and `IF FUNCTION UPPER-CASE(A) IS NEAREST-TO-ZERO` would reach a renderer that has no
        // numeric description to test. The one reader already answers them (numeric for a register, the §2023:15.2
        // type for a function), and the renderer asks the same reader, so the two halves cannot disagree.
        PicCategory? category = OperandClass.OperandCategory(op);
        Usage? usage = op switch
        {
            BoundFieldOperand { Place: RefModPlace rm } => rm.Inner.Item.OperandPic?.Usage,
            BoundFieldOperand f => f.Place.Item.OperandPic?.Usage,
            // §2023:15.2 items 1-3: an alphanumeric function has "an implicit usage display", a boolean function "an
            // implicit usage bit", a national function "an implicit usage national"; items 4-5 give a numeric or
            // integer function none, and SR3's function sentence covers it by type below. The §2023:15.2 usage by type is
            // the one IntrinsicSig.ImplicitUsageOf, asked here as STRING SR1 and INSPECT SR2 ask it.
            BoundComputedOperand { Expr: BoundIntrinsicCall ic } => IntrinsicSig.ImplicitUsageOf(ic.ResultCategory),
            _ => null,
        };
        // A function the binder folded (FUNCTION LENGTH (X5), a constant function) is still a function-identifier: the rule asks
        // the operand as written, and a folded one is BoundNumericLiteral { FunctionValue: true }, a
        // numeric function by its type (§2023:15.2), so §1985:VI.6.3.1.2 GR5 refuses it as it refuses FUNCTION NUMVAL ("1").
        // The third lowering, FUNCTION LENGTH of a variable-length group, is BoundComputedOperand { FunctionValue: true, Expr: BoundBinary }
        // (LengthBinder.VariableLengthGroupSum): the binder's FunctionValue statement is read, never the tree shape.
        bool function = op is BoundComputedOperand { Expr: BoundIntrinsicCall } or BoundComputedOperand { FunctionValue: true } or BoundNumericLiteral { FunctionValue: true };
        // The edition's rule set: §1985:VI.6.3.1.2 at COBOL-85, §2023:8.8.4.4.3 (worded so from the 2002 text) after.
        var rules = alt.RulesAt(ctx.Edition.Edition);
        // §1985:VI.6.3.1.2's NUMERIC bar reads two more facts of the operand's own description: an item
        // described as alphabetic, and a group holding an elementary item described with an operational sign.
        // Alphabetic is a category of the operand as referenced, read off the one operand classifier
        // (MoveTable16.SenderPosition: Table16Operand.Of(Place) for a data item), whose alphabetic rider keeps a
        // reference-modified alphabetic item alphabetic: the slice has "the same class and category as that defined for the
        // data item referenced by data-name-1" (§1985:IV.4.3.8.4.4 GR5; only numeric, numeric edited and alphanumeric
        // edited become alphanumeric), so `AB (1:2) NUMERIC` is refused as `AB NUMERIC` is. Read off the base item's
        // description (MoveTable16.OperandItem, null for a slice) it would escape COBOL6917.
        // A slice is never a group (§1985:IV.4.3.8.4.4 GR5: "an elementary data item"), so the signed-group fact reads the one
        // operand-item reader, null for a slice. A description is an attributes question, never the identity half: a
        // no-THROUGH level-66 alias of a signed group has that group's attributes (§1985:VI.5.11.4 GR2) and a THROUGH alias is
        // a group item of its own (GR1), and asked of Place.DenotedItem both escape COBOL6917.
        // The group is walked only when the rule is asked.
        var described = MoveTable16.OperandItem(op);
        // A refused description has no usage, category or sign to judge: its entry's report is the one diagnostic.
        if (described is not null && RecordTree.HasRefusedDescription(described)) return;
        bool signedGroup = described is not null && ItemCategory.IsGroupItem(described)
            && Array.IndexOf(rules, ClassOperandRule.NumericNotAlphabeticOrSignedGroup1985) >= 0
            && RecordTree.SubordinatesOf(described).Any(i => i.Pic is { Signed: true });
        var facts = new ClassOperandFacts(category, usage, function, MoveTable16.SenderPosition(op).IsAlphabetic, signedGroup);
        foreach (var rule in rules)
            if (ClassConditionModel.Violates(rule, facts))
            {
                ctx.Edition.Error(ClassConditionModel.Wording(rule, $"the {alt.Spelling} class condition over '{OperandName(op)}'", ctx.Edition.Edition));
                return;
            }
    }

    /// <summary>The operand's COBOL spelling for a class-condition diagnostic, or a neutral phrase for an
    /// operand that is not a data-item reference (a function result, §2023:8.8.4.4.3 SR3's second sentence).</summary>
    private static string OperandName(BoundOperand op) =>
        op is BoundFieldOperand f ? f.Place.Item.WrittenName ?? f.Place.Item.CobolName ?? "identifier-1" : "identifier-1";

    /// <summary>COBOL3318, the one wording: a class condition's subject is not identifier-1 (§2023:8.8.4.4.2).</summary>
    private void ReportSubjectNotIdentifier() =>
        ctx.Edition.Error(DiagnosticArms.ClassConditionSubjectNotIdentifier.ClassConditionSubjectIdentifier1Not);

    /// <summary>The written subject of a class condition when it is an arithmetic expression that is not a sole
    /// unparenthesized primary, an operator, a sign (no <see cref="SoleOperand.Primary"/>) or enclosing parentheses (a
    /// grouping primary), is not identifier-1 (§2023:8.8.4.4.2; §1985:VI.6.3.1.2), so COBOL3318 is reported and a refused
    /// operand returned without binding the expression. Binding it first asked the §2023:8.8.1.1 arithmetic-operand screen of a subject
    /// the class condition never admits, and `IF (ALNUM-ITEM) NUMERIC` drew COBOL0844 in place of COBOL3318.
    /// Null when the subject is not such an expression: the caller binds it, and
    /// <see cref="CheckClassConditionOperand"/> asks the rest (a sole literal, a computed operand).</summary>
    internal BoundOperand? SubjectWrittenAsExpression(Core.ValueOperandContext? written)
    {
        if (written?.arithmeticExpression() is not { } expr || SoleOperand.Primary(expr) is { } p && p.LPAREN() is null) return null;
        ReportSubjectNotIdentifier();
        return BoundFailure.Refused<BoundOperandError>(ctx.Edition, "class condition subject");
    }

    /// <summary>The one class-condition body (ISO §2023:8.8.4.4), over an operand the caller names. Two callers
    /// ask the same question about different spellings of the same condition: the relation binder for
    /// the written form <c>identifier-1 IS [NOT] class</c>, and the partial-comparison binder for
    /// §2023:14.9.13.3 SR5's "class condition without the identifier" (the EVALUATE selection subject's own class test
    /// reaches it through the latter). One body holds the rules (the §2023:8.8.4.4.3 operand screen, the SR2
    /// LOCALE-alphabet refusal, the §2023:12.3.7 user-class membership and the §2023:8.8.4.4.4 GR3a coded-set class),
    /// so the two spellings cannot diverge.
    /// <para><paramref name="operand"/> is a thunk so the operand is bound only on the arms that reach it: the
    /// LOCALE refusal reports a rule about the class-name and must not also drag the operand's own diagnostics
    /// into the same statement.</para></summary>
    internal BoundCondition BindClassConditionOn(Core.ClassConditionNameContext cls, bool not,
        System.Func<BoundOperand> operand, AbbrevCarry carry)
    {
        carry.Reset();   // a class condition is a complete simple condition (it terminates the abbreviation)
        // The §2023:8.8.4.4.2 alternatives this compiler offers, tagged by ClassConditionModel's own kind constants
        // (the table that also carries each alternative's §2023:8.8.4.4.3 operand rules), so a new alternative cannot
        // arrive here without arriving there.
        char? kind = cls.NUMERIC() is not null ? ClassConditionModel.Numeric
            : cls.ALPHABETIC() is not null ? ClassConditionModel.Alphabetic
            : cls.ALPHABETIC_UPPER() is not null ? ClassConditionModel.AlphabeticUpper
            : cls.ALPHABETIC_LOWER() is not null ? ClassConditionModel.AlphabeticLower
            : cls.BOOLEAN() is not null ? ClassConditionModel.Boolean
            // The seven COBOL-2014 numeric-content alternatives (§2023:8.8.4.4.4 GR3 g)-m)). Keywords
            // at 2014+ only: below that the spelling is a SPECIAL-NAMES class-name (the edition check below).
            : cls.FARTHEST_FROM_ZERO() is not null ? ClassConditionModel.FarthestFromZero
            : cls.FLOAT_INFINITY() is not null ? ClassConditionModel.FloatInfinity
            : cls.FLOAT_NOT_A_NUMBER() is not null ? ClassConditionModel.FloatNotANumber
            : cls.FLOAT_NOT_A_NUMBER_QUIET() is not null ? ClassConditionModel.FloatNotANumberQuiet
            : cls.FLOAT_NOT_A_NUMBER_SIGNALING() is not null ? ClassConditionModel.FloatNotANumberSignaling
            : cls.IN_ARITHMETIC_RANGE() is not null ? ClassConditionModel.InArithmeticRange
            : cls.NEAREST_TO_ZERO() is not null ? ClassConditionModel.NearestToZero
            : null;
        // BOOLEAN is a class of COBOL-2002 and the seven numeric-content words are classes of COBOL-2014; below, §2023:8.9 leaves the
        // word free. A class or an alphabet the program declares by that spelling arrives as an IDENTIFIER (the reservation gate retypes a
        // declared word), so a keyword token here is no name of the program: it is the later edition's test, and its introduction is the report.
        if (IntroductionOf(kind) is { } introduction && !ConstructRegistry.IsAvailable(ctx.Edition.Edition, introduction))
        {
            using (ctx.Edition.At(cls))
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, introduction, $"the class condition {CobolNames.UpperFold(cls.Start.Text)}");
            return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"class condition '{WrittenSource.Of(cls)}'");
        }
        if (kind is { } k)
        {
            var opnd = operand();
            CheckClassConditionOperand(opnd, k);
            return new BoundClassCondition(opnd, k, not);
        }
        // Every other alternative is a user-defined word: the class condition's alphabet-name-1 / class-name-1.
        return BindUserWordClassCondition(cls, not, operand);
    }

    /// <summary>The construct that introduced the class test <paramref name="kind"/>, or null for the tests of COBOL-85.</summary>
    private static string? IntroductionOf(char? kind) => kind switch
    {
        ClassConditionModel.Boolean => Constructs.ClassConditionBoolean2002,
        ClassConditionModel.FarthestFromZero or ClassConditionModel.NearestToZero or ClassConditionModel.InArithmeticRange
            or ClassConditionModel.FloatInfinity or ClassConditionModel.FloatNotANumber or ClassConditionModel.FloatNotANumberQuiet
            or ClassConditionModel.FloatNotANumberSignaling => Constructs.ClassConditionNumericContent2014,
        _ => null,
    };

    /// <summary>§2023:14.9.13.3 SR5's "class condition without the identifier" written as a bare user-defined word
    /// (<c>EVALUATE WS-X WHEN MY-CLASS</c>): the spelling the grammar cannot tell from identifier-2, because
    /// <c>evaluateWhenItem</c>'s <c>valueOperand</c> and <c>partialComparison</c>'s <c>classConditionName</c> both match
    /// one word. <see cref="ConditionBinder.AnalyzeBareOperand"/> has already resolved the word to a class-name or alphabet-name
    /// (<see cref="BareOperandForm.ClassName"/>); SR8 then splices the selection subject in, exactly as for the
    /// <c>IS</c>-led spelling, and the one user-word class body binds it.</summary>
    public BoundCondition BindPartialClassName(Core.CobolWordContext word, AbbreviatedConditionBinder.PartialSubjectOperand subject) =>
        BindUserWordClassCondition(word, not: false, () => subject.Value);

    /// <summary>The §2023:8.8.4.4.2 alternatives that are user-defined words (alphabet-name-1 and class-name-1) over
    /// an operand the caller names. One body for the written <c>classConditionName</c> spelling and the bare EVALUATE
    /// object, so the LOCALE refusal, the operand screens and the undeclared-name diagnostic
    /// cannot drift between them. <paramref name="written"/> is the word as written, one token: the class-name or alphabet-name
    /// it identifies through the symbol table is a §2023:8.3.2.2 use in that source element.</summary>
    internal BoundCondition BindUserWordClassCondition(Antlr4.Runtime.ParserRuleContext written, bool not,
        System.Func<BoundOperand> operand)
    {
        using var atWord = ctx.Edition.At(written);
        string word = written.GetText();
        string wordWritten = WrittenSource.Of(written);
        // §2023:8.8.4.4.3 SR2, "Alphabet-name-1 shall not reference an alphabet associated with a locale": a LOCALE
        // alphabet is a collating sequence, not a coded character set (Table 6), so it names no character set a
        // class condition could test membership of (the same rule family as §2023:12.3.7.3 SR16g/SR17d,
        // SpecialNamesBinder.IsLocaleAlphabet is the one predicate, over both classes of alphabet).
        if (ctx.Data.SpecialNames.IsLocaleAlphabet(word))
        {
            ctx.Edition.Error(DiagnosticArms.LocaleAlphabetNotACharacterSet.AlphabetName1NotReferenceAlphabet, wordWritten);
            return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"class condition '{wordWritten}'");
        }
        // A SPECIAL-NAMES user-defined class (§2023:12.3.7): membership over the expanded character set.
        if (ctx.Symbols.Identify(written, NameClasses.ClassName, report: true)?.Symbol is { } userClass)
        {
            var opnd = operand();
            CheckClassConditionOperand(opnd, ClassConditionModel.ClassName);   // SR3 + SR4 name class-name-1
            return new BoundUserClassCondition(opnd, userClass.Members, not);
        }
        // An alphabet-name class (§2023:8.8.4.4.4 GR3a): membership of the coded character set the
        // alphabet identifies (the LOCALE refusal above already took Table 6's blank row).
        if ((ctx.Symbols.Identify(written, NameClasses.Alphabet, report: true)?.Symbol
                ?? ctx.Symbols.Identify(written, NameClasses.NationalAlphabet, report: true)?.Symbol)?.CodedSet is { } set)
        {
            // ISO/IEC 1989:2002 Annex F.2 item 16: "The content of a data item can be tested against the coded
            // character set named as alphabet-name", a COBOL-2002 introduction (class-condition-alphabet-name-2002).
            // The gate stands at the alphabet-name's own word, not at the enclosing IF / WHEN
            // statement.
            using (ctx.Edition.At(written))
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.ClassConditionAlphabetName2002,
                    $"the class condition testing the alphabet-name '{wordWritten}'");
            var opnd = operand();
            // Its own kind, not the class-name's. SR3 names alphabet-name-1 beside class-name-1, but SR4
            // ("ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, or class-name-1 shall not be specified if the
            // category … is boolean, numeric, or numeric-edited") does NOT, so sharing the class-name kind
            // would reject `IF NUM-ITEM IS SOME-ALPHABET`, which the standard admits.
            // The gate first and alone. Where the gate's report is an error (below COBOL-2002, the test is no class condition of
            // the edition: §1985:VI.6.3.1.2 prints NUMERIC, ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER and class-name only),
            // that error is the one report: the operand rules of the edition that introduced the test are not asked of it
            // (ConstructRegistry.GateErrorCodeAt).
            if (!ctx.Edition.GateRefuses(Constructs.ClassConditionAlphabetName2002))
                CheckClassConditionOperand(opnd, ClassConditionModel.AlphabetName);
            string setKind = set.Phrase switch
            {
                "STANDARD-1" or "STANDARD-2" => "Ascii",
                "UCS-4" or "UTF-8" => "ScalarValues",
                _ => "AllNative",   // NATIVE / UTF-16 / a literal phrase: GR7 k4's total set
            };
            return new BoundCodedSetClassCondition(opnd, setKind, not);
        }
        // A name that declares nothing is a bind error, not a run-time one. §2023:8.8.4.4.2 offers exactly two
        // user-defined words here (alphabet-name-1 and class-name-1) and both arms above have refused this
        // spelling, so it identifies no resource: ISO §2023:8.4.2.1, "In order to use a resource, a statement shall
        // contain a reference that uniquely identifies that resource". That is COBOL1639's own rule, and
        // this is one more site of it rather than a new code.
        // The error is reported before the condition is refused. A BoundConditionError with no diagnostic would let
        // `IF X IS NOSUCHCLASS` compile with zero diagnostics and abort at run time with
        // NotImplementedCobolFeatureException "class condition 'NOSUCHCLASS'".
        ctx.Edition.Error(DiagnosticArms.UndefinedReference.WordNamesNeitherAlphabetNameNor, wordWritten, ctx.Edition.Edition.QuotedDash());
        return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"class condition '{wordWritten}'");
    }
}
