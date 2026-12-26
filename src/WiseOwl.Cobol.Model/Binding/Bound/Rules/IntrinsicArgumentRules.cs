// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>
/// The ISO §2023:15.3 ARGUMENT-TYPE screen: the one place a catalogued intrinsic's declared per-argument class is
/// checked against the operand actually written.
/// </summary>
/// <remarks>
/// <para>
/// The screen is driven by the catalog row's per-argument schema (<c>IntrinsicSig.Schema</c>): each position declares an <see cref="ArgClass"/>,
/// which <see cref="Admissible"/> turns into the set of Table 2 classes the operand may have, and optionally predicates and a cross-argument rule.
/// A sole argument written as a bare operand is bound under <c>OperandContext.FunctionArgument</c>, which applies no §2023:8.8.1.1
/// arithmetic class screen because the function's own §15.x argument rule governs it, so an alphanumeric operand may be perfectly legal. This
/// class is that per-function rule. An argument that is an arithmetic expression by its written shape is screened by the arithmetic contexts
/// (<c>OperandContext.Arithmetic</c> and <c>GroupedFunctionArgument</c>).
/// </para>
/// <para>
/// <b>Error, with the leniency dialect-gated.</b> ISO §2023:4.2.2 paragraph 3: "There are rules in standard COBOL that
/// are not identified as general formats or syntax rules, but nevertheless specify elements that are syntactically
/// distinguishable. This warning mechanism shall indicate violations of such rules."
/// </para>
/// <para>
/// The paragraph is a discretion clause wrapped around an obligation: it closes "For elements not specified in general formats or
/// in explicit syntax rules, it is left to the implementor's discretion to determine what is syntactically
/// distinguishable." So the standard does not decree that an argument rule is compile-time checkable, we
/// determine that, and having determined it, the mechanism "shall indicate violations of such rules". An
/// argument rule qualifies on its merits: it constrains the class of an operand, which is a static property of
/// the source. The obligation is real; it is just downstream of a judgement that is ours to make and to defend.
/// </para>
/// <para>
/// The disposition is the one the sibling §2023:8.8.1.1 question (a wrong-class arithmetic operand) takes: reject under strict
/// conformance, keep the leniency behind <c>--permissive</c>. Two mechanisms for one question would be an anti-pattern.
/// </para>
/// <para>
/// <b>Class, not category.</b> §15's rules say "shall be of class numeric", and §2023:8.5.2.1 closes with "Use of the
/// name of a data class or data category in the rules of COBOL refers to the category unless class is
/// specifically indicated", so they resolve through Table 2's class column.
/// </para>
/// <para>
/// <b>Fail-open by construction.</b> An operand whose class cannot be determined statically is never rejected.
/// A false reject turns legal COBOL away, which is worse than a missed one. The asymmetry is deliberate.
/// </para>
/// </remarks>
internal static class IntrinsicArgumentRules
{
    /// <summary>§15's "shall be of class numeric" rows (Numeric and Integer): <see cref="OperandClass.ByClass"/>-derived, so
    /// numeric-edited stays excluded by its class (Table 2 puts it under alphanumeric) rather than by being left out of a list.</summary>
    private static readonly Table2Class[] ClassNumeric = OperandClass.ByClass(Table2Class.Numeric);

    /// <summary>§2023:15.45.3 AR1's "shall be of class boolean" row (Boolean).</summary>
    private static readonly Table2Class[] ClassBoolean = OperandClass.ByClass(Table2Class.Boolean);

    /// <summary>The class-worded string rows (AlphabeticAlphanumericOrNational): "class alphabetic, alphanumeric, or national".</summary>
    private static readonly Table2Class[] ClassStringRules =
        OperandClass.ByClass(Table2Class.Alphabetic, Table2Class.Alphanumeric, Table2Class.National);

    /// <summary>CONCAT's row (Concat, §2023:15.18.3 AR1), "class alphabetic, alphanumeric, boolean, numeric or
    /// national": everything Table 2 names but index, object and pointer.</summary>
    private static readonly Table2Class[] ClassConcat = OperandClass.ByClass(
        Table2Class.Alphabetic, Table2Class.Alphanumeric, Table2Class.National, Table2Class.Numeric,
        Table2Class.Boolean);

    /// <summary>The AlphanumericOrNational rows: "class alphanumeric or national", with class alphabetic left out (Table 2 gives it
    /// its own row, and §2023:15.93.3 AR1 / §2023:15.52.3 AR1 write "alphanumeric or national" where §2023:15.96.3 AR1 writes
    /// "alphabetic, alphanumeric, or national"). <see cref="OperandClass.ByClass"/>-derived, so a refined member (the
    /// numeric-edited ones) is admitted by its class. The category-worded rows (NUMVAL, NUMVAL-F, NUMVAL-C) share
    /// this set and add the <see cref="ArgPredicateKind.CharacterCategory"/> predicate on top.</summary>
    private static readonly Table2Class[] ClassAlphanumericOrNational =
        OperandClass.ByClass(Table2Class.Alphanumeric, Table2Class.National);

    /// <summary>The classes §2023:15.59.3 / §2023:15.63.3 / §2023:15.71.3 AR1 / §2023:15.72.3 AR1 exclude from a polymorphic
    /// (MAX/MIN/ORD-MAX/ORD-MIN) argument: "shall not be of class boolean, message-tag, object, or pointer".</summary>
    private static readonly Table2Class[] PolymorphicExcluded =
        [Table2Class.Boolean, Table2Class.MessageTag, Table2Class.Object, Table2Class.Pointer];

    /// <summary>The classes a verified class code admits, or <see langword="null"/> for "no general screen",
    /// no set applies (for a polymorphic position the rule is a negative list, which <see cref="Violation"/> screens).</summary>
    /// <remarks>Every arm returns a shared, PRE-COMPUTED array: a <see cref="OperandClass.ByClass"/>-derived set must be
    /// computed once, and the screen runs per argument of every intrinsic call in the compilation unit.</remarks>
    public static Table2Class[]? Admissible(ArgClass cls) => cls switch
    {
        // Numeric is for a rule that says class numeric in those words: §2023:15.7.3 AR1 (ABS), §2023:15.9.3 AR1, §2023:15.74.3 AR1,
        // §2023:15.75.3 AR1, §2023:15.76.3 AR1, §2023:15.77.3 AR1 and the trig family. Table 2 puts numeric-edited under class
        // alphanumeric, so such an operand is excluded, however numeric it looks.
        // It is not admitted through §2023:15.3 type 10 ("Numeric": "An arithmetic expression or a numeric data item shall be
        // specified") either: §2023:8.8.1.1 builds an arithmetic expression from "an identifier referencing a numeric data item,
        // a numeric literal, the figurative constant ZERO …", and a numeric-edited item is category numeric-edited and class
        // alphanumeric, so it is neither of type 10's two alternatives.
        // The conformance case `pb1-numeric-arg-numeric-edited` pins the exclusion.
        ArgClass.Numeric => ClassNumeric,
        // Boolean: class boolean. §2023:15.45.3 AR1 (INTEGER-OF-BOOLEAN) is the only rule in the catalogue that
        // names it. Without this arm the function would be unscreened rather than merely unlisted: a screen cannot
        // reject what its vocabulary cannot describe.
        // It depends on the reference-modification class rule. §2023:8.4.3.3.4 GR6 preserves a reference-modified item's class, so
        // `FUNCTION INTEGER-OF-BOOLEAN (bit-item (1:6))` (the standard's own Annex D worked example) passes. Typing every
        // reference-modified result as class alphanumeric would make this arm reject the specification's own sample program.
        ArgClass.Boolean => ClassBoolean,
        // Integer screens exactly as Numeric does: §2023:15.3 type 6 admits an arithmetic expression that always results in an
        // integer value, or an integer data item, and a numeric-edited item is neither:
        //   · §2023:8.8.1.1 admits "an identifier referencing a numeric data item"; §2023:8.5.2.13 says a numeric-edited
        //     item "is referred to as a numeric-edited data item", a distinct defined term, and §2023:8.5.2.1
        //     Table 2 puts category numeric-edited in class alphanumeric or national, never numeric;
        //   · type 6's only other alternative is an integer data item, which it also is not;
        //   · de-editing is granted by the MOVE rules (§2023:14.9.25.4 GR6d.1) and nowhere extended to arithmetic, a
        //     grant that would be unnecessary if de-editing were generally available.
        // So `FUNCTION CHAR(WS-ED)` over a `PIC Z9` is not conforming. The integer test itself is IntegerArgumentRules' (see Violation).
        ArgClass.Integer => ClassNumeric,
        // The class-worded string rows: "class alphabetic, alphanumeric, or national", UPPER-CASE §2023:15.97.3 AR1,
        // LOWER-CASE §2023:15.57.3 AR1, TRIM §2023:15.96.3 AR1 (whose "data item" half is its DataItemOnly predicate),
        // SUBSTITUTE §2023:15.87.3 AR1, ORD §2023:15.70.3 AR1, REVERSE §2023:15.78.3 AR1, FIND-STRING §2023:15.37.3, STANDARD-COMPARE
        // §2023:15.85.3, LOCALE-COMPARE §2023:15.51.3, Table 21's cells all print Alph1. Table 2 makes numeric-edited
        // (display) class alphanumeric, so a class rule admits it as such, and it is ByClass that says so.
        ArgClass.AlphabeticAlphanumericOrNational => ClassStringRules,
        // AlphanumericOrNational: "class alphanumeric or national" (LOCALE-DATE §2023:15.52.3 AR1, LOCALE-TIME §2023:15.53.3 AR1, TEST-NUMVAL
        // §2023:15.93.3 AR1, TEST-NUMVAL-F §2023:15.95.3 AR1) and the string positions of the NUMVAL family and the
        // formatted-* / format-literal functions. Class alphabetic is out (Table 21 prints no Alph in any of their
        // cells; a single union with the set above would admit PIC A at every one of these positions). There is no
        // category-worded kind: a category-worded position is this class set plus the CharacterCategory predicate, so the
        // finer axis is declared in the row beside the clause that states it and screened in one place
        // (PredicateViolation).
        ArgClass.AlphanumericOrNational => ClassAlphanumericOrNational,
        // Concat, CONCAT (§2023:15.18.3 AR1): "class alphabetic, alphanumeric, boolean, numeric or national", everything
        // Table 2 names but index, object and pointer (the AR2/AR3 USAGE halves are
        // IntrinsicCallTail.CheckConcatArgs', which a class kind cannot carry). Alphabetic is a member of the class set because the rule names it.
        ArgClass.Concat => ClassConcat,
        // Unscreened: a declared position whose rule is not a class (BASECONVERT argument-1's usage): no set.
        // NumericDataItem: the algebraic family's category rule, BindAlgebraicFold's in full: no set.
        // Polymorphic: MAX/MIN/ORD-MAX/ORD-MIN, whose rule (§2023:15.71.3 AR1 and siblings) is a negative list. An
        // admissible-set cannot express it without also excluding classes the rule permits.
        // None, OrderingName, LocaleName: no operand stands there.
        ArgClass.Unscreened or ArgClass.NumericDataItem or ArgClass.Polymorphic
            or ArgClass.None or ArgClass.OrderingName or ArgClass.LocaleName => null,
        _ => throw new ArgumentOutOfRangeException(nameof(cls), cls, "an ArgClass member with no Admissible disposition"),
    };

    /// <summary>The clause that bars a constant-name of <paramref name="category"/> from argument <paramref name="position"/>
    /// (0-based) of <paramref name="function"/>, or <see langword="null"/> when the position admits it or has no general class
    /// screen (fail open, like every screen here). The data division has no bound operand for a constant-name written in a
    /// constant entry's subscript, so the class is read from the constant's category through the same
    /// <see cref="IntrinsicSig.Schema"/> schema and <see cref="Admissible"/> set the procedure division's <see cref="Violation"/> uses.</summary>
    public static string? ConstantArgumentClause(IntrinsicFunction function, int position, PicCategory category, EditionInfo edition)
    {
        if (IntrinsicCatalog.Of(function).Schema is not { } schema
            || schema.At(position) is not { } rule
            || Admissible(rule.Class) is not { } classes
            || ItemClass.ClassOfCategory(category) is not { } cls
            || classes.Contains(cls))
            return null;
        return EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, rule.Clause));
    }

    /// <summary>Why this operand is inadmissible for an argument declaring <paramref name="kind"/>, or
    /// <see langword="null"/> when it is admissible or not statically decidable.</summary>
    /// <remarks>
    /// The test is an intersection, not an equality, and that is what admits a figurative constant. An operand
    /// is inadmissible only when none of the classes it is capable of presenting
    /// (<see cref="OperandClass.CandidateClasses"/>) is one the rule permits, so ZERO passes both a class-numeric rule and a
    /// class-alphanumeric one (§2023:8.3.3.6.4 GR4, "depending on context"), while SPACE passes only the second.
    /// For every operand with a fixed class the set is a singleton and the intersection is a plain equality.
    /// <para>The edition axis. At COBOL-2002 an alphabetic operand "may be specified wherever an elementary
    /// alphanumeric data item is permitted as an operand" (§2002:8.5.2.1), so a position whose set holds class alphanumeric
    /// admits class alphabetic there (<see cref="EditionInfo.AlphabeticIsAlphanumeric"/>), the one place the edition enters
    /// the class screen; §2023:15.3 prints no such sentence.</para>
    /// </remarks>
    public static string? Violation(ArgRule rule, BoundOperand op, EditionInfo edition, ArithmeticMode arithmetic, IntrinsicFunction function)
    {
        ArgClass cls = rule.Class;
        // §2023:15.3 type 6 is "Integer", and integer is not a class, so the class test below
        // cannot express it. Both an integer function and a numeric function are class NUMERIC
        // (§2023:15.2 items 5 and 6, "these are of the class and category numeric"), so `Integer` would admit both and
        // `FUNCTION CHAR(FUNCTION ABS(<scaled item>))` would compile clean. This arm is the other half.
        if (cls == ArgClass.Integer && IntegerArgumentRules.IntegerViolation(op, arithmetic, edition) is { } notInteger) return notInteger;

        var candidates = OperandClass.CandidateClasses(op);
        if (candidates.Length == 0) return null;                          // not statically decidable: fail open

        if (cls == ArgClass.Polymorphic)
        {
            // §2023:15.59.3 AR1 and siblings are a negative list, so the operand is rejected only when every class it
            // could present is excluded. A figurative that can be alphanumeric is therefore fine here, which is
            // right: `FUNCTION MAX(SPACE "A")` is two alphanumeric arguments (§2023:15.59.3 AR2, the same class).
            // The clause is the row's (for MAX it is §2023:15.59.3 AR1, never §2023:15.71.3).
            return candidates.All(PolymorphicExcluded.Contains)
                ? $"is of class {OperandClass.Describe(candidates, edition)}, which {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, rule.Clause))} excludes from a MAX/MIN-family argument list"
                : null;
        }

        if (Admissible(cls) is not { } ok) return null;
        bool alphabeticStandsAsAlphanumeric = edition.AlphabeticIsAlphanumeric && ok.Contains(Table2Class.Alphanumeric);
        if (candidates.Any(c => ok.Contains(c) || (alphabeticStandsAsAlphanumeric && c == Table2Class.Alphabetic))) return null;

        string wanted = Wanted(ok, edition);
        string byClass = $"is of class {OperandClass.Describe(candidates, edition)}; {EditionInfo.Designated(IntrinsicCitations.ArgumentTypes(edition))} requires class {wanted}";
        foreach (var p in rule.Predicates)
            if (p.Kind == ArgPredicateKind.CharacterCategory)
                return p.Words(edition, stated: $"is of class {OperandClass.Describe(candidates, edition)}, and shall be of category {wanted}", otherwise: byClass);
        return byClass;
    }

    /// <summary>What a position requires, in the words of its rule: the §2023:8.5.2.1 Table 2 classes of its admissible set, without
    /// the ones the edition does not have. A numeric-edited member is not named: it is a category of class alphanumeric or national,
    /// so a class-worded rule admits it by naming its class, and a category-worded one (the position's
    /// <see cref="ArgPredicateKind.CharacterCategory"/> predicate, which the caller reads for the word "category") refuses it.</summary>
    private static string Wanted(Table2Class[] admissible, EditionInfo edition)
    {
        string[] names = [.. admissible.Select(ItemClass.TableTwoClass).Distinct()
            .Where(c => c != Table2Class.National || edition.HasClassNational).Select(OperandClass.Name)];
        return names.Length == 1 ? names[0] : string.Join(", ", names[..^1]) + " or " + names[^1];
    }

    /// <summary>Why this operand violates a per-position <see cref="ArgPredicate"/>, or <see langword="null"/>.
    /// <paramref name="knownWidth"/> is the operand's static width in character positions when
    /// the caller can determine one (<c>OperandWidth.KnownWidth</c>), else null: the width kinds fail OPEN on
    /// a runtime width, like every arm here.</summary>
    public static string? PredicateViolation(ArgPredicate p, BoundOperand op, int? knownWidth, EditionInfo edition, IntrinsicFunction function) => p.Kind switch
    {
        ArgPredicateKind.MinWidth when knownWidth is { } w && w < p.N =>
            $"is {w} character position(s) in length; {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires at least {p.N}",
        ArgPredicateKind.ExactWidth when knownWidth is { } w && w != p.N =>
            $"is {w} character position(s) in length; {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires exactly {p.N}",
        // "an integer data item or integer literal" - an ARITHMETIC expression is neither, whatever it evaluates to
        // (a parenthesised function-identifier or bare data reference or literal is written as one, and is refused: the
        // argument binder wraps it as the computed operand it is, IntrinsicArgumentBinder.BindArgOperandCore). A
        // nested function-identifier is a data item (§2023:8.4.3.2.4 GR1: "a temporary data item"; an integer function's
        // is an integer one, §2023:15.2 GR5) and so is admitted here; whether its function is integer is the class
        // kind's integer test, not this predicate's (this predicate does not bar the function outright).
        // The position's class kind says integer where the rule does (§2023:15.37.3 AR3, §2023:15.12.3 AR1's bases) and class numeric, alphanumeric...
        // where it does not (CONCAT, BASECONVERT argument-1), so the shape verdict names the shape alone. A boolean expression is refused
        // as the arithmetic one is: §2023:15.18.3 AR1 says "data items or literals of class ... boolean", and §2023:15.3 type 3's
        // "a boolean expression or literal" belongs to the positions whose class kind is Boolean, which CONCAT's is not; a boolean data item or
        // boolean literal is admitted (IsBooleanExpression).
        ArgPredicateKind.DataItemOrLiteralOnly or ArgPredicateKind.IntegerDataItemOrLiteralOnly
                when (op is BoundComputedOperand && !IsDataItem(op)) || IsBooleanExpression(op) =>
            $"is {OperandShapeName(op)}, not a data item or literal, which {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires",
        ArgPredicateKind.IntegerDataItemOrLiteralOnly when IsIntegralDecimalPointLiteral(op) =>
            $"is the literal {((BoundNumericLiteral)op).Text}, which has a decimal point and so is not an integer literal "
            + "(§2023:8.3.3.3.2; both functions that state the rule are COBOL-2023's), which "
            + $"{EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires",
        // §2023:15.48.3 AR3 "shall be a data item": the literal that rule was written to exclude, and an arithmetic or
        // boolean expression, are not one; a nested function-identifier is (§2023:8.4.3.2.4 GR1).
        ArgPredicateKind.DataItemOnly when !IsDataItem(op) =>
            $"is {OperandShapeName(op)}, not a data item, which {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires",
        ArgPredicateKind.NotStrongGroup when op is BoundFieldOperand { Place.DescribedItem: { } it }
                                             && StrongTypeModel.IsStrongGroup(it) =>
            $"is a strongly-typed group item, which {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} does not admit",
        ArgPredicateKind.CharacterCategory when EditedCategoryOf(op) is { } edited =>
            $"is of an EDITED category ({edited}), which the CATEGORY wording of {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} does not admit",
        _ => null,
    };

    /// <summary>Does <c>--permissive</c> offer a coercion for a violation of this predicate at this position? A "data item" rule is
    /// about the operand's shape, which no coercion relaxes (§2023:15.48.3 AR3). A "data item or literal" rule at an integer
    /// position reads the expression's value, which the computed operand has, so the coercion exists (FIND-STRING argument-3,
    /// BASECONVERT's bases); at a character-reading position (CONCAT, BASECONVERT argument-1) it reads an image of characters, which an
    /// arithmetic or boolean expression does not have, so the shape stays an error. A boolean expression
    /// has no numeric value at an integer position either, so it stays an error there too.</summary>
    public static bool IsCoercible(ArgPredicate p, ArgRule rule, BoundOperand op) => p.Kind switch
    {
        ArgPredicateKind.DataItemOnly => false,
        ArgPredicateKind.DataItemOrLiteralOnly => rule.Class == ArgClass.Integer && !IsBooleanExpression(op),
        ArgPredicateKind.IntegerDataItemOrLiteralOnly => !IsBooleanExpression(op),
        _ => true,
    };

    /// <summary>Does <c>--permissive</c> offer a coercion for an operand of another class than the position's? Only where the generated program
    /// can read the operand as what the position takes, or the program compiles with a warning and stops at the call. A numeric position reads
    /// digits (<see cref="OperandClass.IsDigitDecodable"/>, the question the §2023:8.8.1.1 operand screen asks) and a character position
    /// characters (<see cref="OperandClass.HasCharacters"/>). A MAX family position refuses only a class whose values have no order
    /// (§2023:15.59.3 AR1; a boolean relation is one of equality alone, §2023:8.8.4.2.2 Format 2), so there is no greatest one to return.</summary>
    public static bool IsClassCoercible(ArgRule rule, BoundOperand op) => rule.Class switch
    {
        ArgClass.Numeric or ArgClass.Integer or ArgClass.NumericDataItem => OperandClass.IsDigitDecodable(op),
        ArgClass.Polymorphic => false,
        _ => OperandClass.HasCharacters(op),
    };

    /// <summary>A fixed-point numeric literal the source wrote with a decimal point whose value is integral (<c>2.0</c>, <c>16,00</c>
    /// under DECIMAL-POINT IS COMMA): not an integer literal by §2023:8.3.3.3.2's form, though the §2023:15.3 type 6 value test admits
    /// it. A folded function value is no written literal, and a floating-point literal is the value test's.</summary>
    private static bool IsIntegralDecimalPointLiteral(BoundOperand op) =>
        op is BoundNumericLiteral { FunctionValue: false } nl
        && !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(nl.Text)
        && !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsFloatingPointForm(WiseOwl.Cobol.Frontend.Common.NumericLiteral.Normalize(nl.Text, decimalPointIsComma: true, out _))
        && nl.Text[(nl.Text.IndexOfAny(['.', ',']) + 1)..].All(c => c == '0');

    /// <summary>The one "is this operand a data item" question of the argument screens. A data
    /// reference (a field operand, its reference-modified view and a user function's synthesized result item included),
    /// a LINAGE-/LINE-/PAGE-COUNTER register (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1: "a temporary ... data item"), an
    /// address-identifier (§2023:8.4.3.11.4 GR1: "a unique data item of class pointer") and a function-identifier
    /// (§2023:8.4.3.2.4 GR1: "A function-identifier references a temporary data item whose value is determined when the
    /// function is referenced at runtime"; a nested intrinsic call and a folded one both) are data items. A literal, a
    /// figurative constant, an ALL literal, a boolean expression and an arithmetic expression are not. A
    /// <see cref="BoundOperandError"/> already drew its diagnostic, so it answers true: no second report on top.
    /// Only the rules that say "data item" ask it; a class or integer rule decides by the class lattice.</summary>
    public static bool IsDataItem(BoundOperand op) => op switch
    {
        BoundFieldOperand or BoundAddressOperand or BoundOperandError => true,
        BoundNumericLiteral { FunctionValue: true } => true,
        // The binder's statement (IntrinsicArgumentBinder.IsSoleFunctionIdentifier), never the tree's shape: the
        // expression binder drops grouping parentheses and lowers FUNCTION LENGTH of a variable-length group to a BoundBinary.
        BoundComputedOperand { FunctionValue: true } => true,
        BoundComputedOperand { CounterRegisterValue: true } => true,
        _ => false,
    };

    /// <summary>Is this operand a boolean expression (§2023:8.8.2) rather than a boolean data item or a boolean literal ?
    /// A bare boolean literal binds as a literal operand (IntrinsicArgumentBinder.BindArgOperandCore's nonNumericLiteral arm) and a bare boolean data
    /// item as a field operand, so every <see cref="BoundBoolOperand"/> that reaches an argument screen is an expression: a compound one
    /// (<c>B1 B-AND B0</c>) or a parenthesized item or literal (<c>(BB)</c>, <c>(B"1")</c>: "a boolean expression enclosed in
    /// parentheses", §2023:8.8.2).</summary>
    private static bool IsBooleanExpression(BoundOperand op) => op is BoundBoolOperand;

    /// <summary>What a non-data-item operand is, in the words a diagnostic names it with.</summary>
    private static string OperandShapeName(BoundOperand op) => op switch
    {
        BoundComputedOperand => "an arithmetic expression",
        BoundBoolOperand => "a boolean expression",
        BoundFigurative or BoundAllLiteral => "a figurative constant",
        _ => "a literal",
    };

    /// <summary>The edited category of a data-item operand (numeric-edited, alphanumeric-edited or national-edited)
    /// or <see langword="null"/> for every operand whose category is not one of the three.
    /// Table 2 folds all three into class alphanumeric or national, so the class lattice cannot see them; this is
    /// the category axis the <see cref="ArgPredicateKind.CharacterCategory"/> predicate reads. A reference-modified
    /// view is not edited (<c>Place.DenotedItem</c> is null for it, so the pattern below never reaches its item):
    /// §2023:8.4.3.3.4 GR6 makes the unique data item reference modification creates an elementary
    /// item of category alphanumeric (national stays national), whatever the underlying item was, so
    /// <c>NUMVAL(ED (1:3))</c> over a numeric-edited <c>ED</c> is legal.
    /// <para>Both edited character categories through the one predicate:
    /// <see cref="PicInfo.IsCharacterEdited"/> answers alphanumeric-edited and national-edited alike (§2023:8.5.2.11 makes
    /// a national-edited item category NATIONAL-EDITED, which "alphanumeric or national" does not name any more than
    /// it names alphanumeric-edited), and the numeric-edited category is read from the analyzed category, so a
    /// recovery profile (no class) fails open.</para></summary>
    private static string? EditedCategoryOf(BoundOperand op) =>
        op is BoundFieldOperand { Place: { DescribedItem: { IsGroup: false, Pic: { } pic } } }
            && ItemCategory.IsEditedCategory(pic)
            ? ItemCategory.CategoryName(pic)
            : null;

    /// <summary>The first argument that violates the schema's cross-argument rule and why, or <see langword="null"/>.</summary>
    /// <remarks>
    /// The candidate-set model makes this an intersection, with no special case per figurative. "All arguments shall be of the same class" is exactly "some
    /// class is available to every argument": <c>MAX(ZERO 5)</c> intersects to {numeric} because §2023:8.3.3.6.4 GR4
    /// lets ZERO be either; <c>MAX(SPACE "A")</c> intersects to {alphanumeric}; <c>MAX(SPACE 5)</c> and
    /// <c>MAX(1 "A")</c> intersect to empty and are rejected.
    /// <para>
    /// Fail-open, like every other arm here: an operand whose class is not statically decidable contributes no
    /// constraint rather than an empty intersection, so an undecidable argument can never turn a legal list into
    /// a rejected one. An operand whose class its own position refuses (<paramref name="refusedPositions"/>) is the same: it has its
    /// message, and an argument of a class the function does take is not at fault for disagreeing with it.
    /// </para>
    /// </remarks>
    public static (BoundOperand Operand, string Why)? CrossViolation(ArgSchema schema, IReadOnlyList<(BoundOperand Operand, int Position)> args, IReadOnlySet<int> refusedPositions,
        EditionInfo edition, IntrinsicFunction function)
    {
        if (schema.Cross == CrossArgRule.None || args.Count < 2) return null;

        HashSet<int>? governed = schema.Cross == CrossArgRule.AllSameClass ? null : [.. schema.MatchedPositions(args[^1].Position + 1)];

        Table2Class[]? common = null;
        foreach (var (operand, i) in args)
        {
            if (governed?.Contains(i) is false || refusedPositions.Contains(i)) continue;
            var cs = OperandClass.CandidateClasses(operand);
            if (cs.Length == 0) continue;                       // not statically decidable (contributes nothing
            // CrossBlock applies two different normalizations to each candidate: the §2023:8.5.2.1 Table 2 class
            // projection first, the cross rules' own alphabetic/alphanumeric merge second. Normalizing the candidates
            // keeps the intersection model intact.
            cs = [.. cs.Select(CrossBlock).Distinct()];
            common = common is null ? cs : [.. common.Intersect(cs)];
            if (common.Length == 0)
                return (operand, schema.Cross == CrossArgRule.AllSameClass
                    ? $"argument-{schema.NumberOf(i)} is of class {OperandClass.Describe(cs, edition)}, which cannot agree with the earlier "
                      + $"arguments; {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, schema.CrossClause))} requires all arguments to be of the same class"
                    : $"argument-{schema.NumberOf(i)} is of class {OperandClass.Describe(cs, edition)}, which cannot agree with argument-1; "
                      + $"{EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, schema.CrossClause))} requires it to be of the same class as argument-1");
        }
        return null;
    }

    /// <summary>
    /// The block a candidate class occupies for a cross-argument rule: its §2023:8.5.2.1 Table-2 class
    /// (<see cref="ItemClass.TableTwoClass"/>), with class alphabetic and class alphanumeric then merged.
    /// </summary>
    /// <remarks>
    /// <para>
    /// The order is load-bearing (project first, merge second) because the two steps rest on different
    /// authorities. The projection is a class fact: every cross clause in the catalogue is class-worded, so the
    /// operand must be read through Table 2's class column before anything else happens to it. §2023:15.37.3 AR2 makes
    /// argument-2 "a data item or literal of either class alphabetic or alphanumeric"; §2023:15.96.3 AR2 makes it "a
    /// single character that is either class alphabetic or class alphanumeric"; §2023:15.87.3 AR2 says it per
    /// argument-2/argument-3 pair; §2023:15.59.3 AR2, §2023:15.63.3 AR2, §2023:15.71.3 AR3 and §2023:15.72.3 AR3 say "All arguments
    /// shall be of the same class"; §2023:15.68.3 AR2 says "of the same class as argument-1" even though its own r1 is
    /// category-worded; and §2023:15.48.3 AR3 / §2023:15.79.3 AR3 / §2023:15.92.3 AR2's "the same type as argument-1" is read as
    /// the class (each schema row cites it). The merge is a rule-level exception, not a class fact: §2023:15.59.3 AR2
    /// writes it outright ("with the exception that mixing of arguments of alphabetic and alphanumeric classes
    /// is allowed") and §2023:15.87.3 AR2 / §2023:15.96.3 AR2 spell the same two blocks per pair. Alphabetic is its own
    /// Table 2 class; numeric-edited is not.
    /// </para>
    /// <para>
    /// Merging on the unprojected member would leave <see cref="Table2Class.NumericEditedDeEditing"/> alone in a block of
    /// its own, although Table 2 makes numeric-edited (display) class alphanumeric, and so would reject an alphanumeric
    /// literal standing beside a numeric-edited item.
    /// </para>
    /// </remarks>
    private static Table2Class CrossBlock(Table2Class c) =>
        ItemClass.TableTwoClass(c) is var cls && cls == Table2Class.Alphabetic ? Table2Class.Alphanumeric : cls;
}
