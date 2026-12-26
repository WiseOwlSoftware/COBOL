// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>
/// ⛔ THE ISO §2023:8.8.4.4.2 CLASS-CONDITION ALTERNATIVES AND THEIR §2023:8.8.4.4.3 OPERAND RULES, WRITTEN DOWN ONCE.
/// </summary>
/// <remarks>
/// <para>The general format prints FOURTEEN alternatives in one brace group (the printed page was rendered:
/// PDF page 224 / printed 194 — every keyword alternative underlined, alphabet-name-1 and class-name-1 not,
/// no choice indicator, so exactly one is selected). Which of them this compiler OFFERS is a grammar question
/// (<c>classConditionName</c> in <c>Core/CobolExpressions.g4</c>); which OPERAND each admits is this table, and adding
/// an alternative is a row here plus a grammar alternative plus a renderer arm — never a new screen.</para>
/// <para>⛔ IT REPLACED THREE PARTIAL COPIES. The alternatives were enumerated in the
/// <c>classConditionName</c> grammar rule AND in a second grammar rule <c>classCondition</c> (whose list carried
/// ALPHANUMERIC — which §2023:8.8.4.4.2 does not offer at all — and omitted BOOLEAN, class-name-1 and
/// alphabet-name-1), and the kind was decoded in <c>ClassConditionBinder.BindClassConditionOn</c> AND again in
/// <c>EvaluateBinder.SubjectAsCondition</c>. The operand SCREEN was a third partial: it returned early unless
/// the operand's category was boolean, so §2023:8.8.4.4.3 SR1 — "Identifier-1 shall not reference a data item of
/// class index, message-tag, object, or pointer" — was never asked, and <c>IF IX IS NUMERIC</c> over a USAGE
/// INDEX item compiled clean and printed TRUE, answering a class question about a class-INDEX item as though
/// its class were numeric (§2023:13.18.60.4 GR10: "The class and category of an index data item are index").</para>
/// <para>ALL FOURTEEN ARE OFFERED. The seven COBOL-2014 numeric-content alternatives — FARTHEST-FROM-ZERO,
/// FLOAT-INFINITY, FLOAT-NOT-A-NUMBER[-QUIET|-SIGNALING], IN-ARITHMETIC-RANGE and NEAREST-TO-ZERO — are
/// seven rows over two rules (SR6, SR7), which is what makes them one mechanism and not seven.</para>
/// </remarks>
internal static class ClassConditionModel
{
    /// <summary>NUMERIC (§2023:8.8.4.4.4 GR3n).</summary>
    public const char Numeric = 'N';
    /// <summary>ALPHABETIC (GR3 b).</summary>
    public const char Alphabetic = 'A';
    /// <summary>ALPHABETIC-UPPER (GR3 d).</summary>
    public const char AlphabeticUpper = 'U';
    /// <summary>ALPHABETIC-LOWER (GR3 c).</summary>
    public const char AlphabeticLower = 'L';
    /// <summary>BOOLEAN (GR3 e) — a COBOL-2002 introduction with boolean data.</summary>
    public const char Boolean = 'B';
    /// <summary>class-name-1, a SPECIAL-NAMES user-defined class (GR3 f).</summary>
    public const char ClassName = 'C';
    /// <summary>alphabet-name-1, the coded character set an alphabet identifies (GR3 a). ⚠ A DISTINCT kind from
    /// <see cref="ClassName"/> because SR4 names class-name-1 and NOT alphabet-name-1.</summary>
    public const char AlphabetName = 'S';
    /// <summary>FARTHEST-FROM-ZERO (GR3 g) — COBOL-2014.</summary>
    public const char FarthestFromZero = 'F';
    /// <summary>FLOAT-INFINITY (GR3 h) — COBOL-2014.</summary>
    public const char FloatInfinity = 'I';
    /// <summary>FLOAT-NOT-A-NUMBER (GR3 i) — COBOL-2014.</summary>
    public const char FloatNotANumber = 'X';
    /// <summary>FLOAT-NOT-A-NUMBER-QUIET (GR3 j) — COBOL-2014.</summary>
    public const char FloatNotANumberQuiet = 'Q';
    /// <summary>FLOAT-NOT-A-NUMBER-SIGNALING (GR3 k) — COBOL-2014.</summary>
    public const char FloatNotANumberSignaling = 'G';
    /// <summary>IN-ARITHMETIC-RANGE (GR3 l) — COBOL-2014.</summary>
    public const char InArithmeticRange = 'R';
    /// <summary>NEAREST-TO-ZERO (GR3 m) — COBOL-2014.</summary>
    public const char NearestToZero = 'Z';

    /// <summary>The offered alternatives, each with the §2023:8.8.4.4.3 rules that name it.</summary>
    public static readonly ClassAlternative[] Alternatives =
    [
        new(Numeric, "NUMERIC", [ClassOperandRule.NumericUsageOrCategory],
            [ClassOperandRule.NumericNotAlphabeticOrSignedGroup1985, ClassOperandRule.UsageDisplay1985]),
        new(Alphabetic, "ALPHABETIC",
            [ClassOperandRule.NotBooleanNumericOrNumericEdited, ClassOperandRule.UsageDisplayOrNational],
            [ClassOperandRule.NotNumeric1985, ClassOperandRule.UsageDisplay1985]),
        new(AlphabeticUpper, "ALPHABETIC-UPPER",
            [ClassOperandRule.NotBooleanNumericOrNumericEdited, ClassOperandRule.UsageDisplayOrNational],
            [ClassOperandRule.NotNumeric1985, ClassOperandRule.UsageDisplay1985]),
        new(AlphabeticLower, "ALPHABETIC-LOWER",
            [ClassOperandRule.NotBooleanNumericOrNumericEdited, ClassOperandRule.UsageDisplayOrNational],
            [ClassOperandRule.NotNumeric1985, ClassOperandRule.UsageDisplay1985]),
        new(Boolean, "BOOLEAN",
            [ClassOperandRule.NotNumericOrNumericEdited, ClassOperandRule.UsageDisplayOrNational]),
        new(ClassName, "class-name-1",
            [ClassOperandRule.NotBooleanNumericOrNumericEdited, ClassOperandRule.UsageDisplayOrNational],
            [ClassOperandRule.NotNumeric1985, ClassOperandRule.UsageDisplay1985]),
        new(AlphabetName, "alphabet-name-1", [ClassOperandRule.UsageDisplayOrNational]),
        new(FarthestFromZero, "FARTHEST-FROM-ZERO", [ClassOperandRule.NumericCategory]),
        new(FloatInfinity, "FLOAT-INFINITY", [ClassOperandRule.StandardFloatUsage]),
        new(FloatNotANumber, "FLOAT-NOT-A-NUMBER", [ClassOperandRule.StandardFloatUsage]),
        new(FloatNotANumberQuiet, "FLOAT-NOT-A-NUMBER-QUIET", [ClassOperandRule.StandardFloatUsage]),
        new(FloatNotANumberSignaling, "FLOAT-NOT-A-NUMBER-SIGNALING", [ClassOperandRule.StandardFloatUsage]),
        new(InArithmeticRange, "IN-ARITHMETIC-RANGE", [ClassOperandRule.NumericCategory]),
        new(NearestToZero, "NEAREST-TO-ZERO", [ClassOperandRule.NumericCategory]),
    ];

    /// <summary>The row for <paramref name="kind"/>, or null when the kind is one this table does not offer
    /// (a recovery path's placeholder — the screen then asks SR1 alone, never nothing).</summary>
    public static ClassAlternative? For(char kind)
    {
        foreach (var a in Alternatives) if (a.Kind == kind) return a;
        return null;
    }

    /// <summary>ISO §2023:8.8.4.4.3 SR1 — "Identifier-1 shall not reference a data item of class index, message-tag,
    /// object, or pointer, nor a strongly-typed group, nor a variable-length group" — over EVERY alternative,
    /// which is why it is not a row above. Returns the phrase naming why, or null when SR1 admits the operand.
    /// <para>⛔ THE CLASS HALF DELEGATES TO THE TWO EXISTING DEFINITIONS AND WRITES NO THIRD LIST.
    /// <see cref="ItemCategory.IsIndexMessageTagObjectOrPointer"/> is §2023:13.18.60.3 SR4's phrase reader — the
    /// population that answers for MESSAGE-TAG and FUNCTION-POINTER, whose entries never gain a
    /// <see cref="PicInfo"/> at all — and <see cref="OperandClass.ClassOf"/> is the §2023:8.5.2.1 Table-2
    /// classifier, which answers for the operand shapes that are not a plain data-item reference (an index-NAME,
    /// an intrinsic of §2023:15.2 GR6's index class, the NULL predefined address). Neither alone is total, and a
    /// hand-written class list beside them would be the third copy this table exists to prevent.</para>
    /// <para>The strongly-typed-group arm keeps its own catalog entry (the COBOL1533 strong-typing family,
    /// which is split by rule); the class and variable-length-group arms share this one. SR1 is therefore ONE
    /// rule reported through two codes, stated here so it is not re-argued.</para></summary>
    public static string? Sr1Refusal(BoundOperand op, EditionInfo edition)
    {
        // Class message-tag is COBOL-2023's (§2002:8.8.4.1.3.2 SR1 and §2014:8.8.4.1.3.2 SR1 name the other three classes).
        string classes = edition.Choose("index", "index, message-tag, object, or pointer", y2002: "index, object, or pointer", y2014: "index, object, or pointer");
        if (op is BoundFieldOperand f)
        {
            var item = f.Place.Item;
            if (ItemCategory.IsIndexMessageTagObjectOrPointer(item))
                return edition.Choose("an index data item", $"a data item of class {classes}");
            if (item.IsGroup && RecordTree.HasVariableLengthSubordinate(item))
                return "a variable-length group";
        }
        return OperandClass.ClassOf(op) is Table2Class.Index or Table2Class.MessageTag or Table2Class.Object or Table2Class.Pointer
            ? $"an operand of class {classes}"
            : null;
    }

    /// <summary>Whether <paramref name="rule"/> is BROKEN by a DATA-ITEM operand whose operand CATEGORY and USAGE are
    /// <paramref name="operand"/>'s.
    /// <para>⛔ THE CATEGORY IS THE OPERAND'S, NOT ITS BASE ITEM'S (the screen has the same rule): the caller
    /// reads it through THE ONE operand-category reader, so a reference-modified slice is category alphanumeric
    /// (national when its usage is national) per §2023:8.4.3.3.4 GR6c while keeping its item's usage per GR6's
    /// opening sentence ("the same class, category, and usage as that defined for identifier-1, except that…").
    /// The screen does not read the BASE item's picture: <c>IF NUM (1:2) IS ALPHABETIC</c> would be refused under SR4
    /// as though the slice were category numeric.</para>
    /// <para>A null argument is a shape the rule cannot classify (an operand that is not a data-item reference,
    /// an ordinary group's usage) and fails OPEN for the NEGATIVE rules — SR3/SR4/SR5/SR8 exist to reject what
    /// they name, never what this compiler cannot classify. The two POSITIVE rules (SR6, SR7) name what the
    /// operand SHALL be, so a data item whose category is known and is not that fails them: an alphanumeric
    /// group is category alphanumeric (§2023:8.5.2.1) and has no standard floating-point usage.</para>
    /// <para><c>Function</c> marks an intrinsic FUNCTION-IDENTIFIER operand, for SR3's second sentence —
    /// "If identifier-1 is a function-identifier, it shall reference an alphanumeric or national function" — which
    /// states the function's half of the usage rule by its TYPE (§2023:15.2), not by a usage clause it cannot have.
    /// A COUNTER REGISTER is not a function-identifier, has no usage clause, and so keeps the
    /// fail-open usage answer; SR4–SR6 reach it through its category.</para></summary>
    public static bool Violates(ClassOperandRule rule, in ClassOperandFacts operand) =>
        Violates(rule, operand.Category, operand.Usage, operand.Function, operand.Alphabetic, operand.SignedGroup);

    /// <summary>The rule table <see cref="Violates(ClassOperandRule, in ClassOperandFacts)"/> reads, over the operand's facts
    /// unpacked.</summary>
    private static bool Violates(ClassOperandRule rule, PicCategory? category, Usage? usage, bool function, bool alphabetic,
        bool signedGroup) => rule switch
    {
        ClassOperandRule.NotBooleanNumericOrNumericEdited =>
            category is PicCategory.Boolean or PicCategory.Numeric or PicCategory.NumericEdited,
        ClassOperandRule.NotNumericOrNumericEdited =>
            category is PicCategory.Numeric or PicCategory.NumericEdited,
        ClassOperandRule.UsageDisplayOrNational => function
            ? category is not (PicCategory.Alphanumeric or PicCategory.National)
            : usage is { } u && !UsageFamilies.IsDisplayOrNational(u),
        ClassOperandRule.NumericUsageOrCategory =>
            usage is { } u2 && !UsageFamilies.IsDisplayOrNational(u2) && category is not PicCategory.Numeric,
        ClassOperandRule.NumericCategory => category is { } c && c is not PicCategory.Numeric,
        ClassOperandRule.StandardFloatUsage => category is not null
            && !(usage is { } u3 && UsageFamilies.IsStandardFloat(u3)),
        ClassOperandRule.NotNumeric1985 => !function && category is PicCategory.Numeric,   // a function answers to UsageDisplay1985
        ClassOperandRule.NumericNotAlphabeticOrSignedGroup1985 => alphabetic || signedGroup,
        ClassOperandRule.UsageDisplay1985 => function
            ? category is not PicCategory.Alphanumeric
            : usage is { } u4 && u4 is not Usage.Display,
        _ => false,
    };

    /// <summary>The diagnostic code, the clause reference and the rule's own words for
    /// <paramref name="rule"/> — declared beside the predicate that tests it, so a message can never name a
    /// rule the predicate does not test and a code can never outlive its rule (CLAUDE.md rule 1: a citation
    /// that passes <c>--check</c> while pointing at the wrong rule is the failure mode).
    /// <para>Every operand rule has its own code: SR4 and SR8 once shared COBOL0844, the
    /// arithmetic-operand rule of §2023:8.8.1.1, which the catalogue row named.</para></summary>
    public static (string Code, string Clause, string Text) Wording(ClassOperandRule rule, EditionInfo edition) => rule switch
    {
        ClassOperandRule.NotBooleanNumericOrNumericEdited => (DiagnosticCatalog.ClassConditionAlphabeticCategory.Code,
            edition.CiteRuleFrom2002("§2002:8.8.4.1.3.2 SR5", "§2023:8.8.4.4.3 SR4", y2014: "§2014:8.8.4.1.3.2 SR4"),
            "ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, or class-name-1 shall not be specified if the "
            + "category of the data item referenced by identifier-1 is boolean, numeric, or numeric-edited"),
        ClassOperandRule.NotNumericOrNumericEdited =>
            (DiagnosticCatalog.ClassConditionBooleanCategory.Code,
            edition.CiteRuleFrom2002("§2002:8.8.4.1.3.2 SR4", "§2023:8.8.4.4.3 SR5", y2014: "§2014:8.8.4.1.3.2 SR5"),
            "BOOLEAN shall not be specified if the category of the data item referenced by identifier-1 is "
            + "numeric or numeric-edited"),
        ClassOperandRule.UsageDisplayOrNational =>
            (DiagnosticCatalog.ClassConditionOperandUsage.Code,
            edition.CiteRuleFrom2002("§2002:8.8.4.1.3.2 SR3", "§2023:8.8.4.4.3 SR3", y2014: "§2014:8.8.4.1.3.2 SR3"),
            // COBOL-2002 words the rule by the one phrase it does not apply to.
            edition.Choose(
                "if the NUMERIC phrase is not specified, identifier-1 shall reference a data item whose usage is display or "
                + "national. If identifier-1 is a function-identifier, it shall reference an alphanumeric or national function",
                "if the alphabet-name-1, ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, BOOLEAN, or class-name-1 "
                + "phrase is specified, identifier-1 shall reference a data-item whose usage is display or national. If "
                + "identifier-1 is a function-identifier, it shall reference an alphanumeric or national function",
                y2002: "if the NUMERIC phrase is not specified, identifier-1 shall reference a data item whose usage is display or "
                + "national. If identifier-1 is a function-identifier, it shall reference an alphanumeric or national function",
                y2014: "if the alphabet-name-1, ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, BOOLEAN, or class-name-1 "
                + "phrase is specified, identifier-1 shall reference a data-item whose usage is display or national. If "
                + "identifier-1 is a function-identifier, it shall reference an alphanumeric or national function")),
        ClassOperandRule.NumericCategory =>
            (DiagnosticCatalog.ClassConditionNotNumericCategory.Code,
            edition.CiteRuleFrom2014("§2014:8.8.4.1.3.2 SR6", "§2023:8.8.4.4.3 SR6"),
            "if FARTHEST-FROM-ZERO, IN-ARITHMETIC-RANGE, or NEAREST-TO-ZERO is specified, identifier-1 shall "
            + "reference a data item whose category is numeric"),
        ClassOperandRule.NotNumeric1985 => (DiagnosticCatalog.ClassConditionAlphabeticNumeric1985.Code, "§1985:VI.6.3.1.2",
            "the ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER and class-name-1 tests \"cannot be used with an item whose "
            + "data description describes the item as numeric\" (a numeric edited item is of the alphanumeric class, "
            + "§1985:IV.4.3.3)"),
        ClassOperandRule.NumericNotAlphabeticOrSignedGroup1985 =>
            (DiagnosticCatalog.ClassConditionNumericAlphabeticOrSignedGroup1985.Code, "§1985:VI.6.3.1.2",
            "\"The NUMERIC test cannot be used with an item whose data description describes the item as alphabetic or as a "
            + "group item composed of elementary items whose data description indicates the presence of operational sign(s)\""),
        ClassOperandRule.UsageDisplay1985 => (DiagnosticCatalog.ClassConditionUsageDisplay1985.Code, "§1985:VI.6.3.1.2",
            "\"Identifier-1 must reference a data item whose usage is explicitly or implicitly DISPLAY. If identifier-1 is a "
            + "function-identifier, it must reference an alphanumeric function\""),
        ClassOperandRule.StandardFloatUsage =>
            (DiagnosticCatalog.ClassConditionNotStandardFloat.Code,
            edition.CiteRuleFrom2014("§2014:8.8.4.1.3.2 SR7", "§2023:8.8.4.4.3 SR7"),
            "if the FLOAT-INFINITY, FLOAT-NOT-A-NUMBER, FLOAT-NOT-A-NUMBER-QUIET, or FLOAT-NOT-A-NUMBER-SIGNALING "
            + "phrase is specified, identifier-1 shall reference a data item described with a standard "
            + "floating-point usage (FLOAT-BINARY-32/-64/-128, FLOAT-DECIMAL-16/-34 — not FLOAT-SHORT, "
            + "FLOAT-LONG, FLOAT-EXTENDED, COMP-1 or COMP-2)"),
        _ => (DiagnosticCatalog.ClassConditionNumericOperandUsage.Code,
            edition.CiteRuleFrom2002("§2002:8.8.4.1.3.2 SR2", "§2023:8.8.4.4.3 SR8", y2014: "§2014:8.8.4.1.3.2 SR8"),
            "if the NUMERIC phrase is specified, identifier-1 shall reference a data item whose usage is "
            + "display or national or whose category is numeric"),
    };
}
