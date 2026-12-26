// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The ISO §2023:15.3 ARGUMENT-TYPE screen — the one place a catalogued intrinsic's declared per-argument class is
/// checked against the operand actually written.
/// </summary>
/// <remarks>
/// <para>
/// ⛔ WHY THIS EXISTS. The catalog row's <c>ArgKinds</c> string (a column that does not exist) would declare each argument's
/// required class on every catalog row, and nothing would read it. A consumer of such a string would be only <c>IntrinsicBinder</c>'s <c>== "p"</c> MAX/MIN polymorphism test, so
/// the table built to enforce §15's argument rules enforced nothing, and class checking survived only as
/// hand-written arms for a handful of functions (the repertoire pair, CONVERT, CHAR, the ALGEBRAIC family). The
/// Phase-B traceability review surfaced it as 11 separate DIVERGES rows over 11 functions; it is ONE defect
/// (fix-queue <c>PB1</c>). Two reproductions, both silently accepted before this screen existed:
/// <c>MOVE FUNCTION REVERSE(N) TO R</c> with <c>N PIC 9(4)</c> printed <c>4321</c>, and
/// <c>COMPUTE R = FUNCTION ABS(A)</c> with <c>A PIC X(4) VALUE "ABCD"</c> printed <c>0000000{</c>.
/// </para>
/// <para>
/// ⚠ <c>OperandContext.FunctionArgument</c> is NOT the bug and is unchanged. Its doc comment always said "the
/// function's own §15.x argument rule governs, so an alphanumeric operand may be perfectly legal here" — which is
/// correct, and is exactly why the §2023:8.8.1.1 arithmetic screen must stay suppressed for a SOLE argument (an argument that is
/// an arithmetic expression by its written shape is screened: <c>OperandContext.Arithmetic</c> and
/// <c>GroupedFunctionArgument</c>). The design was
/// right; the per-function rule it promised was the missing half. This is that half.
/// </para>
/// <para>
/// <b>ERROR, WITH THE LENIENCY DIALECT-GATED.</b> ISO §2023:4.2.2 paragraph 3: "There are rules in standard COBOL that
/// are not identified as general formats or syntax rules, but nevertheless specify elements that are syntactically
/// distinguishable. This warning mechanism shall indicate violations of such rules."
/// <para>
/// ⚠ Read that paragraph to its END, because it is a DISCRETION clause wrapped around an obligation and the first
/// draft of this comment stated only the obligation: it closes "For elements not specified in general formats or
/// in explicit syntax rules, it is left to the implementor's discretion to determine what is syntactically
/// distinguishable." So the standard does not decree that an argument rule is compile-time checkable — WE
/// determine that, and having determined it, the mechanism "shall indicate violations of such rules". An
/// argument rule qualifies on its merits: it constrains the CLASS of an operand, which is a static property of
/// the source. The obligation is real; it is just downstream of a judgement that is ours to make and to defend.
/// (Caught by an adversarial reviewer reading the clause past the sentence this comment had quoted.)
/// </para>
/// <para>
/// The disposition follows DA6, which settled the
/// sibling §2023:8.8.1.1 question (a wrong-class ARITHMETIC operand) one wave earlier: reject under strict conformance,
/// keep the leniency behind <c>--permissive</c>. Two mechanisms for one question would be the anti-pattern.
/// </para>
/// <para>
/// <b>CLASS, NOT CATEGORY.</b> §15's rules say "shall be of CLASS numeric", and §2023:8.5.2.1 closes with "Use of the
/// name of a data class or data category in the rules of COBOL refers to the category unless class is
/// specifically indicated" — so they resolve through Table 2's CLASS column.
/// </para>
/// <para>
/// <b>FAIL-OPEN BY CONSTRUCTION.</b> An operand whose class cannot be determined statically is never rejected.
/// A false reject turns legal COBOL away, which CLAUDE.md rule 4 forbids outright; a missed one leaves an open
/// inventory row that a later pass revisits. The asymmetry is deliberate.
/// </para>
/// </remarks>
internal static partial class IntrinsicArgumentRules
{
    internal static CobolClass? ClassOfPlace(Place p)
    {
        // ISO §2023:8.4.3.3.4 GR6 — the unique data item reference modification creates has the SAME class and
        // category as identifier-1 except for the three lettered rewrites. This said "class alphanumeric,
        // always", on the authority of a clause number that DOES NOT EXIST (the old text cited "8.4.2.4";
        // cite.py --check reports no such clause). The rule now lives in ONE
        // place; a ref-modified boolean item is class BOOLEAN and a ref-modified national item class NATIONAL.
        // ⛔ A table(ALL) ARGUMENT IS ITS ELEMENT AS A STATIC CLASSIFIER SEES IT (TableAllPlace's own contract):
        // `N-EL (ALL) (1:1)` is a TableAllPlace OVER the reference-modified element, and testing only `p is RefModPlace`
        // fell to the decorator's Item, the numeric element, where §1985:IV.4.3.8.4.4 GR3a applies the reference-modifier
        // to each implicitly specified element and GR5 makes each class and category alphanumeric (§2023:8.4.3.3.4 GR6
        // the same). OperandClass.OperandCategory already peels it, so the two readers of one class now agree.
        if (p is TableAllPlace all)
            return ClassOfPlace(all.Element);
        // A ref-modded GROUP is an elementary alphanumeric item (GR6). A ref-modded ALPHABETIC item stays class
        // alphabetic (GR6 rewrites only the edited and numeric categories; §1985:IV.4.3.8.4.4 GR5 the same): the storage model
        // folds PIC A into PicCategory.Alphanumeric, so the category alone cannot answer and the ONE place classifier's
        // alphabetic rider does, as ClassOfPic reads IsAlphabetic for the whole item.
        if (p is RefModPlace rmp)
            return Table16Operand.Of(rmp).IsAlphabetic ? CobolClass.Alphabetic : OperandClass.ClassOfCategory(rmp.Category);
        return OperandClass.ClassOfItem(p.Item);
    }

    /// <summary>§15's "shall be of class NUMERIC" rows (Numeric and Integer) — <see cref="OperandClass.ByClass"/>-derived, so
    /// numeric-edited stays excluded BY ITS CLASS (Table 2 puts it under alphanumeric) rather than by absence,
    /// which is what preserves the owner decision by construction.</summary>

    /// <summary>§2023:15.45.3 AR1's "shall be of class BOOLEAN" row (Boolean).</summary>

    /// <summary>The CLASS-worded string rows (AlphabeticAlphanumericOrNational) — "class alphabetic, alphanumeric, or national".</summary>

    /// <summary>CONCAT's row (Concat, §2023:15.18.3 AR1) — "class alphabetic, alphanumeric, boolean, numeric or
    /// national": everything Table 2 names but index, object and pointer.</summary>

    /// <summary>The AlphanumericOrNational rows — "class alphanumeric or national", with class ALPHABETIC left out (Table 2 gives it
    /// its own row, and §2023:15.93.3 AR1 / §2023:15.52.3 AR1 write "alphanumeric or national" where §2023:15.96.3 AR1 writes
    /// "alphabetic, alphanumeric, or national"). <see cref="OperandClass.ByClass"/>-derived, so a refined member (the
    /// numeric-edited ones) is admitted by its class. The CATEGORY-worded rows (NUMVAL, NUMVAL-F, NUMVAL-C) share
    /// this set and add the <see cref="ArgPredicateKind.CharacterCategory"/> predicate on top.</summary>

    /// <summary>The classes a verified class code admits, or <see langword="null"/> for "no general screen" —
    /// the function's rule is a NEGATIVE list and its own arm owns it.</summary>
    /// <remarks>⚠ Every arm returns a SHARED, PRE-COMPUTED array: a <see cref="OperandClass.ByClass"/>-derived set must be
    /// computed once, and the screen runs per argument of every intrinsic call in the compilation unit.</remarks>
    public static CobolClass[]? Admissible(ArgClass cls) => cls switch
    {
        // ⛔ Numeric is for a rule that says CLASS NUMERIC in those words — §2023:15.7.3 AR1 (ABS), §2023:15.9.3 AR1, §2023:15.74.3 AR1,
        // §2023:15.75.3 AR1, §2023:15.76.3 AR1, §2023:15.77.3 AR1 and the trig family. Table 2 puts NUMERIC-EDITED under class
        // ALPHANUMERIC, so such an operand is excluded, however numeric it looks.
        // ⚠ THIS WAS CHALLENGED AND THE CHALLENGE WAS WRONG — recorded so it is not re-argued a third time.
        // The argument for widening it to match Integer runs: §2023:15.3's type 10 "Numeric" admits "an ARITHMETIC
        // EXPRESSION or a numeric data item" (--check verified), which is verbatim what type 6 admits for Integer,
        // so a numeric-edited item should de-edit and be admissible here too. It does not follow, because
        // §2023:8.8.1.1 defines what an arithmetic expression may BE: "an identifier referencing a NUMERIC DATA ITEM,
        // a numeric literal, the figurative constant ZERO …" (--check verified). A numeric-edited item is
        // category numeric-edited and class alphanumeric — not a numeric data item — so it is neither of type
        // 10's two alternatives. The exclusion is correct and `pb1-numeric-arg-numeric-edited` pins it.
        ArgClass.Numeric => Tables.ClassNumeric,
        // ⛔ Boolean — class BOOLEAN, and §2023:15.45.3 AR1 (INTEGER-OF-BOOLEAN) is the only rule in the catalogue that
        // names it. Without this arm the function would be
        // unscreened rather than merely unlisted: a screen cannot reject what its vocabulary cannot describe.
        // ⚠ IT DEPENDS ON THE REF-MOD CLASS RULE. §2023:8.4.3.3.4 GR6 preserves a reference-modified item's class, so
        // `FUNCTION INTEGER-OF-BOOLEAN (bit-item (1:6))` — the standard's own Annex D worked example — passes.
        // A rule that typed EVERY ref-mod result class alphanumeric on the authority of a
        // clause that does not exist would make this arm reject that example, and the screen would reject
        // the specification's own sample program.
        ArgClass.Boolean => Tables.ClassBoolean,
        // ⛔ Integer SCREENS EXACTLY AS Numeric DOES (owner decision). The reading that §2023:15.3 type 6 "admits an ARITHMETIC EXPRESSION — and a numeric-edited item is a legal
        // arithmetic operand, because it DE-EDITS to a defined numeric value" is refuted, as it is for the Numeric ARM BELOW:
        // two arms cannot rest on readings of §2023:8.8.1.1 that cannot both be right, and the
        // agreement of a golden and a test is not independent evidence when both are written from the same
        // premise. All three citations `--check`ed:
        //   · §2023:8.8.1.1 admits "an identifier referencing a NUMERIC DATA ITEM"; §2023:8.5.2.13 says a numeric-edited
        //     item "is referred to as a NUMERIC-EDITED data item" — a distinct defined term — and §2023:8.5.2.1
        //     Table 2 puts category numeric-edited in class ALPHANUMERIC or NATIONAL, never numeric;
        //   · type 6's only other alternative is "an INTEGER DATA ITEM", which it also is not;
        //   · de-editing is granted by the MOVE rules (§2023:14.9.25.4 GR6d.1) and nowhere extended to arithmetic — a
        //     grant that would be unnecessary if de-editing were generally available.
        // So `FUNCTION CHAR(WS-ED)` over a `PIC Z9` is NOT conforming. The distinction between a CLASS rule and
        // §2023:15.3's integer TYPE is still real — it is just not a distinction about numeric-edited.
        ArgClass.Integer => Tables.ClassNumeric,
        // The CLASS-worded string rows (a split of the old union): "class alphabetic,
        // alphanumeric, or national" — UPPER-CASE §2023:15.97.3 AR1, LOWER-CASE §2023:15.57.3 AR1, TRIM §2023:15.96.3 AR1 (whose
        // "data item" half is its DataItemOnly predicate),
        // SUBSTITUTE §2023:15.87.3 AR1, ORD §2023:15.70.3 AR1, REVERSE §2023:15.78.3 AR1, FIND-STRING §2023:15.37.3, STANDARD-COMPARE
        // §2023:15.85.3, LOCALE-COMPARE §2023:15.51.3 — Table 21's cells all print Alph1. Table 2 makes numeric-edited
        // (display) class ALPHANUMERIC, so a class rule admits it as such — and it is ByClass that says so now,
        // not a remembered member.
        ArgClass.AlphabeticAlphanumericOrNational => Tables.ClassStringRules,
        // AlphanumericOrNational — "class alphanumeric or national" (LOCALE-DATE §2023:15.52.3 AR1, LOCALE-TIME §2023:15.53.3 AR1, TEST-NUMVAL
        // §2023:15.93.3 AR1, TEST-NUMVAL-F §2023:15.95.3 AR1) and the string positions of the NUMVAL family and the
        // FORMATTED-* / format-literal functions. Class ALPHABETIC is out (Table 21 prints no Alph in any of their
        // cells; a single union would admit PIC A at every one of these positions — AR-15.3-1's
        // over-admission). ⛔ THERE IS NO CATEGORY-WORDED KIND: a hand-listed
        // CATEGORY set would admit the edited items its own category-worded clauses exclude while a
        // bespoke IntrinsicBinder arm rejected them for NUMVAL-C alone — two mechanisms for one rule. A category-worded
        // position is this class set PLUS the CharacterCategory predicate, so the finer axis is declared in the
        // row beside the clause that states it and screened in ONE place (PredicateViolation).
        ArgClass.AlphanumericOrNational => Tables.ClassAlphanumericOrNational,
        // Concat — CONCAT (§2023:15.18.3 AR1): "class alphabetic, alphanumeric, boolean, numeric or national" — everything
        // Table 2 names but index, object and pointer (the r2/r3 USAGE halves are
        // IntrinsicCallTail.CheckConcatArgs' — a class kind cannot carry them). Alphabetic is a member of the class set — the rule names it, and a fold would make it unreachable.
        ArgClass.Concat => Tables.ClassConcat,
        // Unscreened — a DECLARED position whose rule is not a class (BASECONVERT argument-1's usage): no set.
        // NumericDataItem — the ALGEBRAIC family's category rule, BindAlgebraicFold's in full: no set.
        // Polymorphic — MAX/MIN/ORD-MAX/ORD-MIN, whose rule (§2023:15.71.3 AR1 and siblings) is a NEGATIVE list. An
        // admissible-set cannot express it without also excluding classes the rule permits.
        // None, OrderingName, LocaleName — no operand stands there.
        ArgClass.Unscreened or ArgClass.NumericDataItem or ArgClass.Polymorphic
            or ArgClass.None or ArgClass.OrderingName or ArgClass.LocaleName => null,
        _ => throw new ArgumentOutOfRangeException(nameof(cls), cls, "an ArgClass member with no Admissible disposition"),
    };

    /// <summary>The clause that bars a constant-name of <paramref name="category"/> from argument <paramref name="position"/>
    /// (0-based) of <paramref name="function"/>, or <see langword="null"/> when the position admits it or has no general class
    /// screen (fail open, like every screen here). The data division has no bound operand for a constant-name written in a
    /// constant entry's subscript, so the class is read from the constant's category through the same
    /// <see cref="IntrinsicSig.Schema"/> schema and <see cref="Admissible"/> set the procedure division's <see cref="Violation"/> uses
    ///.</summary>
    public static string? ConstantArgumentClause(IntrinsicFunction function, int position, PicCategory category, EditionInfo edition)
    {
        if (IntrinsicCatalog.Of(function).Schema is not { } schema
            || schema.At(position) is not { } rule
            || Admissible(rule.Class) is not { } classes
            || OperandClass.ClassOfCategory(category) is not { } cls
            || classes.Contains(cls))
            return null;
        return EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, rule.Clause));
    }

    /// <summary>The classes §2023:15.59.3 / §2023:15.63.3 / §2023:15.71.3 AR1 / §2023:15.72.3 AR1 EXCLUDE from a polymorphic
    /// (MAX/MIN/ORD-MAX/ORD-MIN) argument: "shall not be of class boolean, message-tag, object, or pointer".</summary>

    /// <summary>Why this operand is inadmissible for an argument declaring <paramref name="kind"/>, or
    /// <see langword="null"/> when it is admissible or not statically decidable.</summary>
    /// <remarks>
    /// ⛔ THE TEST IS AN INTERSECTION, NOT AN EQUALITY, and that is what admits a figurative constant. An operand
    /// is inadmissible only when NONE of the classes it is capable of presenting
    /// (<see cref="OperandClass.CandidateClasses"/>) is one the rule permits — so ZERO passes both a class-numeric rule and a
    /// class-alphanumeric one (§2023:8.3.3.6.4 GR4, "depending on context"), while SPACE passes only the second.
    /// For every operand with a fixed class the set is a singleton and the intersection IS the old equality, so
    /// no previously-screened shape changes verdict.
    /// <para>⛔ THE EDITION AXIS. At COBOL-2002 an alphabetic operand "may be specified wherever an elementary
    /// alphanumeric data item is permitted as an operand" (§2002:8.5.2.1), so a position whose set holds class alphanumeric
    /// admits class alphabetic there (<see cref="EditionInfo.AlphabeticIsAlphanumeric"/>), the one place the edition enters
    /// the class screen; §2023:15.3 prints no such sentence.</para>
    /// </remarks>
    public static string? Violation(ArgRule rule, BoundOperand op, EditionInfo edition, ArithmeticMode arithmetic, IntrinsicFunction function)
    {
        ArgClass cls = rule.Class;
        // §2023:15.3 TYPE 6 IS "INTEGER", AND INTEGER IS NOT A CLASS — so the class test below
        // cannot express it. Both an integer function and a numeric function are class NUMERIC
        // (§2023:15.2 items 5 and 6, "these are of the class and category numeric"), so `Integer` would admit both and
        // `FUNCTION CHAR(FUNCTION ABS(<scaled item>))` would compile clean. This arm is the other half.
        if (cls == ArgClass.Integer && IntegerViolation(op, arithmetic, edition) is { } notInteger) return notInteger;

        var candidates = OperandClass.CandidateClasses(op);
        if (candidates.Length == 0) return null;                          // not statically decidable — fail open

        if (cls == ArgClass.Polymorphic)
        {
            // §2023:15.59.3 AR1 and siblings are a NEGATIVE list, so the operand is rejected only when EVERY class it
            // could present is excluded. A figurative that can be alphanumeric is therefore fine here, which is
            // right: `FUNCTION MAX(SPACE "A")` is two alphanumeric arguments (§2023:15.59.3 AR2 — the same class).
            // The clause is the ROW's (for MAX it is §2023:15.59.3 AR1, never §2023:15.71.3).
            return candidates.All(Tables.PolymorphicExcluded.Contains)
                ? $"is of class {OperandClass.Describe(candidates, edition)}, which {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, rule.Clause))} excludes from a MAX/MIN-family argument list"
                : null;
        }

        if (Admissible(cls) is not { } ok) return null;
        bool alphabeticStandsAsAlphanumeric = edition.AlphabeticIsAlphanumeric && ok.Contains(CobolClass.Alphanumeric);
        if (candidates.Any(c => ok.Contains(c) || (alphabeticStandsAsAlphanumeric && c == CobolClass.Alphabetic))) return null;

        string wanted = Wanted(ok, edition);
        string byClass = $"is of class {OperandClass.Describe(candidates, edition)}; {EditionInfo.Designated(IntrinsicCitations.ArgumentTypes(edition))} requires class {wanted}";
        foreach (var p in rule.Predicates)
            if (p.Kind == ArgPredicateKind.CharacterCategory)
                return p.Words(edition, stated: $"is of class {OperandClass.Describe(candidates, edition)}, and shall be of category {wanted}", otherwise: byClass);
        return byClass;
    }

    /// <summary>What a position requires, in the words of its rule: the §2023:8.5.2.1 Table 2 classes of its admissible set, without
    /// the ones the edition does not have. A numeric-edited member is not named: it is a CATEGORY of class alphanumeric or national,
    /// so a class-worded rule admits it by naming its class, and a category-worded one (the position's
    /// <see cref="ArgPredicateKind.CharacterCategory"/> predicate, which the caller reads for the word "category") refuses it.</summary>
    private static string Wanted(CobolClass[] admissible, EditionInfo edition)
    {
        string[] names = [.. admissible.Select(OperandClass.TableTwoClass).Distinct()
            .Where(c => c != CobolClass.National || edition.HasClassNational).Select(OperandClass.Name)];
        return names.Length == 1 ? names[0] : string.Join(", ", names[..^1]) + " or " + names[^1];
    }

    /// <summary>Why this operand violates a per-position <see cref="ArgPredicate"/>, or <see langword="null"/>.
    /// <paramref name="knownWidth"/> is the operand's STATIC width in character positions when
    /// the caller can determine one (<c>OperandWidth.KnownWidth</c>), else null — the width kinds fail OPEN on
    /// a runtime width, like every arm here.</summary>
    public static string? PredicateViolation(ArgPredicate p, BoundOperand op, int? knownWidth, EditionInfo edition, IntrinsicFunction function) => p.Kind switch
    {
        ArgPredicateKind.MinWidth when knownWidth is { } w && w < p.N =>
            $"is {w} character position(s) in length; {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires at least {p.N}",
        ArgPredicateKind.ExactWidth when knownWidth is { } w && w != p.N =>
            $"is {w} character position(s) in length; {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires exactly {p.N}",
        // "an integer data item or integer literal" — an ARITHMETIC EXPRESSION is neither, whatever it evaluates to
        // (a parenthesised function-identifier or bare data reference or literal is written as one, and is refused: the
        // argument binder wraps it as the computed operand it is, IntrinsicArgumentBinder.BindArgOperandCore). A
        // nested FUNCTION-IDENTIFIER is a data item (§2023:8.4.3.2.4 GR1: "a temporary data item"; an integer function's
        // is an integer one, §2023:15.2 GR5) and so is admitted here; whether its function is INTEGER is the class
        // kind's integer test, not this predicate's (this predicate does not bar the function outright).
        // The position's class kind says INTEGER where the rule does (§2023:15.37.3 AR3, §2023:15.12.3 AR1's bases) and class numeric, alphanumeric...
        // where it does not (CONCAT, BASECONVERT argument-1), so the shape verdict names the shape alone. A BOOLEAN expression is refused
        // as the arithmetic one is (kb/Work PB4711): §2023:15.18.3 AR1 says "data items or literals of class ... boolean", and §2023:15.3 type 3's
        // "a boolean expression or literal" belongs to the positions whose class kind is BOOLEAN, which CONCAT's is not; a boolean DATA ITEM or
        // boolean LITERAL is admitted (IsBooleanExpression).
        ArgPredicateKind.DataItemOrLiteralOnly or ArgPredicateKind.IntegerDataItemOrLiteralOnly
                when (op is BoundComputedOperand && !IsDataItem(op)) || IsBooleanExpression(op) =>
            $"is {OperandShapeName(op)}, not a data item or literal, which {EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires",
        ArgPredicateKind.IntegerDataItemOrLiteralOnly when IsIntegralDecimalPointLiteral(op) =>
            $"is the literal {((BoundNumericLiteral)op).Text}, which has a decimal point and so is not an integer literal "
            + "(§2023:8.3.3.3.2; both functions that state the rule are COBOL-2023's), which "
            + $"{EditionInfo.Designated(IntrinsicCitations.Clause(edition, function, p.Clause))} requires",
        // §2023:15.48.3 AR3 "shall be a data item": the literal that rule was written to exclude, and an arithmetic or
        // boolean expression, are not one; a nested function-identifier IS (§2023:8.4.3.2.4 GR1).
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
    /// about the operand's SHAPE, which no coercion relaxes (§2023:15.48.3 AR3). A "data item or literal" rule at an INTEGER
    /// position reads the expression's VALUE, which the computed operand has, so the coercion exists (FIND-STRING argument-3,
    /// BASECONVERT's bases); at a CHARACTER-reading position (CONCAT, BASECONVERT argument-1) it reads an IMAGE of characters, which an
    /// arithmetic or boolean expression does not have, so the shape stays an error. A BOOLEAN expression
    /// has no numeric value at an integer position either, so it stays an error there too.</summary>
    public static bool IsCoercible(ArgPredicate p, ArgRule rule, BoundOperand op) => p.Kind switch
    {
        ArgPredicateKind.DataItemOnly => false,
        ArgPredicateKind.DataItemOrLiteralOnly => rule.Class == ArgClass.Integer && !IsBooleanExpression(op),
        ArgPredicateKind.IntegerDataItemOrLiteralOnly => !IsBooleanExpression(op),
        _ => true,
    };

    /// <summary>A fixed-point numeric literal the source wrote with a decimal point whose value is integral (<c>2.0</c>, <c>16,00</c>
    /// under DECIMAL-POINT IS COMMA): not an integer literal by §2023:8.3.3.3.2's form, though the §2023:15.3 type 6 value test admits
    /// it. A folded function value is no written literal, and a floating-point literal is the value test's.</summary>
    private static bool IsIntegralDecimalPointLiteral(BoundOperand op) =>
        op is BoundNumericLiteral { FunctionValue: false } nl
        && !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(nl.Text)
        && !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsFloatingPointForm(WiseOwl.Cobol.Frontend.Common.NumericLiteral.Normalize(nl.Text, decimalPointIsComma: true, out _))
        && nl.Text[(nl.Text.IndexOfAny(['.', ',']) + 1)..].All(c => c == '0');

    /// <summary>⛔ THE ONE "IS THIS OPERAND A DATA ITEM" QUESTION of the argument screens. A data
    /// reference (a field operand, its reference-modified view and a user function's synthesized result item included),
    /// a LINAGE-/LINE-/PAGE-COUNTER register (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1: "a temporary ... data item"), an
    /// address-identifier (§2023:8.4.3.11.4 GR1: "a unique data item of class pointer") and a FUNCTION-IDENTIFIER
    /// (§2023:8.4.3.2.4 GR1: "A function-identifier references a temporary data item whose value is determined when the
    /// function is referenced at runtime"; a nested intrinsic call and a folded one both) are data items. A literal, a
    /// figurative constant, an ALL literal, a boolean expression and an arithmetic expression are not. A
    /// <see cref="BoundOperandError"/> already drew its diagnostic, so it answers true: no second report on top.
    /// ⚠ Only the rules that say "data item" ask it; a class or integer rule decides by the class lattice.</summary>
    public static bool IsDataItem(BoundOperand op) => op switch
    {
        BoundFieldOperand or BoundAddressOperand or BoundOperandError => true,
        BoundNumericLiteral { FunctionValue: true } => true,
        // The BINDER'S statement (IntrinsicArgumentBinder.IsSoleFunctionIdentifier), never the tree's shape: the
        // expression binder drops grouping parentheses and lowers FUNCTION LENGTH of a variable-length group to a BoundBinary.
        BoundComputedOperand { FunctionValue: true } => true,
        BoundComputedOperand { CounterRegisterValue: true } => true,
        _ => false,
    };

    /// <summary>Is this operand a boolean EXPRESSION (§2023:8.8.2) rather than a boolean data item or a boolean literal (kb/Work PB4711)?
    /// A bare boolean literal binds as a literal operand (IntrinsicArgumentBinder.BindArgOperandCore's nonNumericLiteral arm) and a bare boolean data
    /// item as a field operand, so every <see cref="BoundBoolOperand"/> that reaches an argument screen is an expression: a compound one
    /// (<c>B1 B-AND B0</c>) or a parenthesized item or literal (<c>(BB)</c>, <c>(B"1")</c>: "a boolean expression enclosed in
    /// parentheses", §2023:8.8.2).</summary>
    private static bool IsBooleanExpression(BoundOperand op) => op is BoundBoolOperand;

    /// <summary>What a non-data-item operand IS, in the words a diagnostic names it with.</summary>
    private static string OperandShapeName(BoundOperand op) => op switch
    {
        BoundComputedOperand => "an arithmetic expression",
        BoundBoolOperand => "a boolean expression",
        BoundFigurative or BoundAllLiteral => "a figurative constant",
        _ => "a literal",
    };

    /// <summary>The EDITED category of a data-item operand — numeric-edited, alphanumeric-edited or national-edited
    /// — or <see langword="null"/> for every operand whose category is not one of the three.
    /// Table 2 folds all three into class alphanumeric or national, so the class lattice cannot see them; this is
    /// the category axis the <see cref="ArgPredicateKind.CharacterCategory"/> predicate reads. ⚠ A reference-modified
    /// view is NOT edited (<c>Place.DenotedItem</c> is null for it, so the pattern below never reaches its item):
    /// §2023:8.4.3.3.4 GR6 makes the unique data item reference modification creates an elementary
    /// item of category alphanumeric (national stays national), whatever the underlying item was — so
    /// <c>NUMVAL(ED (1:3))</c> over a numeric-edited <c>ED</c> is legal.
    /// <para>⛔ BOTH EDITED CHARACTER CATEGORIES THROUGH THE ONE PREDICATE:
    /// <see cref="PicInfo.IsCharacterEdited"/> answers alphanumeric-edited and national-edited alike (§2023:8.5.2.11 makes
    /// a national-edited item category NATIONAL-EDITED, which "alphanumeric or national" does not name any more than
    /// it names alphanumeric-edited), and the numeric-edited category is read from the ANALYZED category, so a
    /// recovery profile (no class) fails open.</para></summary>
    private static string? EditedCategoryOf(BoundOperand op) =>
        op is BoundFieldOperand { Place: { DescribedItem: { IsGroup: false, Pic: { } pic } } }
            && ItemCategory.IsEditedCategory(pic)
            ? ItemCategory.CategoryName(pic)
            : null;

    /// <summary>
    /// ⛔ THE ONE PRIMITIVE behind every §2023:15.3 type 6 screen: the reason this ITEM's DESCRIPTION admits a value
    /// that is not an integer, or <see langword="null"/> when the description admits only integers.
    /// Every §2023:15.3 type-6 site reads THIS — the bare-operand arm of <see cref="IntegerViolation"/>, and the item atoms of
    /// the type 6 classifier through <see cref="PicInfo.IsIntegerDescription"/>, the predicate it states (an item admitting a
    /// non-integral value is a scaled integer atom or a real atom there, <see cref="Build"/>) — so no type-6 site can see an item
    /// shape the others do not.
    /// </summary>
    /// <remarks>
    /// <para>
    /// ⛔ THE GOVERNING TEXT IS §2023:15.3 TYPE 6 ITSELF, and the scale arm's argument applies to the arm the scale primitive cannot see. Type 6 admits exactly two things: "an arithmetic expression that will ALWAYS
    /// result in an integer value <b>or</b> an integer data item" (--check verified). A floating-point item is
    /// neither. It is not an always-integral arithmetic expression because §2023:14.6.8.3 sets a floating-point
    /// item's content to "the algebraic value of the sending operand" (--check verified) — its DECLARED value
    /// set contains non-integers, so no reference to it is provably integral. That a particular run happens to
    /// store 7.0 in it is the same irrelevance as a <c>PIC 9V9</c> happening to hold 7.0, which the scale arm
    /// below rejects. IT IS A TYPE TEST, NOT A VALUE TEST — both arms, for the same reason.
    /// </para>
    /// <para>
    /// ⚠ §2023:5.5 2)b)2. CORROBORATES AND DOES NOT GOVERN — the distinction matters, because the tempting move is
    /// to lead with it. It defines the term for an identifier operand as "a <b>fixed-point</b> numeric data
    /// item, other than an intrinsic function, whose description does not include any digit positions to the
    /// right of the radix point" (--check verified), which is exactly this arm plus the scale arm in one
    /// sentence — but §2023:5.5 SR2 scopes itself to "a syntax rule", and §2023:5.3.1 says "Except for intrinsic
    /// functions, rules are categorized as syntax rules and general rules. Intrinsic functions have argument
    /// rules and returned value rules INSTEAD". §2023:15.15.3 AR1 ("Argument-1 shall be an integer") is an ARGUMENT
    /// rule, so §2023:5.5 reaches it only as the standard's own usage of the word, never as its definition here.
    /// </para>
    /// <para>
    /// ⛔ WHY THE OMISSION WAS INVISIBLE BY CONSTRUCTION. A floating-point item — §2023:14.6.8.3, "a data item
    /// described with the FLOAT-SHORT usage, the FLOAT-LONG usage, the FLOAT-EXTENDED usage, or any standard
    /// floating-point usage" (--check verified), plus this implementation's COMP-1/COMP-2 synonyms — is
    /// PICTURE-less, so <see cref="PicInfo.FloatItem"/> builds it with <c>Scale: 0</c>. It therefore passed
    /// <c>Admissible(ArgClass.Integer) = [CobolClass.Numeric]</c> AND missed a scale-only arm, and
    /// <c>FUNCTION TEST-DATE-YYYYMMDD(F)</c> over 20240229.9 truncated at the runtime seam and answered
    /// "valid date". Nothing consulted <see cref="PicInfo.IsFloat"/> here.
    /// </para>
    /// </remarks>
    internal static string? NonIntegralItemReason(PicInfo? pic, EditionInfo edition) =>
        // ⛔ THE PREDICATE IS PicInfo.IsIntegerDescription, NOT A SECOND COPY OF IT. This method adds only the
        // PROSE; the decision is §2023:5.5 2)b)2.'s conjunction, written down once. Usage INDEX cannot reach here
        // anyway (class index, §2023:13.18.60 — the Integer class screen rejects it first), and the primitive excludes it.
        pic is not { Category: PicCategory.Numeric, Usage: not Usage.Index } || pic.IsIntegerDescription ? null
        : pic.IsFloat
            // Each edition's own text: where the item is defined (none at COBOL-85, IntrinsicCitations.FloatingPointItem) and
            // what the integer type admits (no integer data item at COBOL-85, IntrinsicCitations.IntegerTypeAdmits).
            ? $"is a floating-point numeric data item ({IntrinsicCitations.FloatingPointItem(edition)}), which {EditionInfo.Designated(IntrinsicCitations.IntegerType(edition))} does not admit — "
              + $"it requires {IntrinsicCitations.IntegerTypeAdmits(edition)}, and a "
              + "floating-point item's declared value set contains non-integers whatever this reference holds"
            // §2023:15.3 type 6 — "an integer data item". A numeric item with digits to the right of the decimal
            // point is not one, and as an arithmetic expression it does not always result in an integer either.
            : $"is a numeric data item with digits to the right of the decimal point, which {EditionInfo.Designated(IntrinsicCitations.IntegerType(edition))} does "
              + $"not admit — it requires {IntrinsicCitations.IntegerTypeAdmits(edition)}";

    /// <summary>Does this item's DESCRIPTION admit a non-integral value? The boolean face of
    /// <see cref="NonIntegralItemReason"/>, for the expression walks that need the predicate without the prose.</summary>
    private static bool AdmitsNonIntegralValue(PicInfo? pic) => NonIntegralItemReason(pic, EditionInfo.Latest) is not null;

    /// <summary>
    /// Why this operand cannot satisfy a §2023:15.3 <b>type 6 (Integer)</b> position, or <see langword="null"/>.
    /// </summary>
    /// <remarks>
    /// <para>
    /// §2023:15.3 AR6: "An arithmetic expression that will always result in an integer value or an integer data item shall be
    /// specified"; §1989:A.2.2 AR4 at COBOL-85: "An arithmetic expression which will always result in an integer value must be
    /// specified" (both cite.py --check OK). Four operand shapes: a nested numeric function, a data item, a numeric literal and an
    /// arithmetic expression. The expression arm REFUSES ONLY ON A COUNTEREXAMPLE (kb/Work PB5889, <see cref="ClassifyTypeSix"/>):
    /// <c>FUNCTION CHAR(W-I + 1)</c> over an unscaled item is proven, <c>FUNCTION FACTORIAL(N / 2)</c> is refused (at N = 1 it is 0.5),
    /// and <c>FUNCTION FACTORIAL(FUNCTION ORD(A) / 2)</c> is undecided, accepted and checked at run time.
    /// </para>
    /// <para>
    /// ⛔ <b>THE FUNCTION ARM IS NOT A VALUE JUDGEMENT.</b> §2023:8.4.3.2.3 SR11: "A numeric function shall not be specified where an
    /// integer operand is required, even though a particular reference of the numeric function might yield an integer value." The
    /// standard settles it on the function's TYPE, and the expression arm judges a function TERM the same way.
    /// </para>
    /// </remarks>
    public static string? IntegerViolation(BoundOperand op, ArithmeticMode arithmetic, EditionInfo edition) => op switch
    {
        // §2023:8.4.3.2.3 SR11 (§2002:8.4.2.2.2 SR9) — a NUMERIC function, whatever this reference would evaluate to, in every
        // tree a function-identifier reaches this position in (NumericFunctionResult): a value the binder FOLDED (HIGHEST-ALGEBRAIC
        // of a PIC Z9 item is the literal 99, kb/Work PB7653) is judged by its function's type, never by the folded text.
        _ when NumericFunctionResult(op) is (_, var name, IntrinsicType.Numeric) =>
            $"is FUNCTION {name}, a numeric function, which {EditionInfo.Designated(IntrinsicCitations.NumericFunctionAsInteger(edition))} bars from an integer "
            + "operand position even though a particular reference might yield an integer value",
        // §2023:15.3 type 6 — "an integer data item". The item shapes that are NOT one live in the ONE primitive
        // (§2023:5.5 2)b)2.'s two conditions: FIXED-POINT, and no digit positions right of the radix point).
        BoundFieldOperand { Place.DescribedItem: { IsGroup: false } item }
            when NonIntegralItemReason(item.Pic, edition) is { } why => why,
        // A numeric LITERAL whose VALUE is not an integer (the floating form):
        // neither an integer literal (§2023:5.5 2)a) — "an integer literal, as defined in 8.3.3.3.2, Fixed-point
        // numeric literals", which no §2023:8.3.3.3.3 floating-point literal is) nor an arithmetic expression that
        // always results in an integer value. "1.0" and "1.0E2" are left alone — their VALUES are integral and
        // type 6's expression alternative admits them.
        BoundNumericLiteral lit when HasNonIntegralValue(lit.Text) =>
            $"is the numeric literal {lit.Text}, whose value is not an integer — {EditionInfo.Designated(IntrinsicCitations.IntegerType(edition))} requires "
            + IntrinsicCitations.IntegerTypeAdmits(edition),
        // §2023:15.3 AR6's EXPRESSION alternative (kb/Work PB5889): refused only when ClassifyTypeSix REFUTES it, naming a value of the
        // operands at which it is not an integer; a proven one is accepted, and an undecided one is accepted and checked at run time
        // (NeedsRunTimeIntegerCheck). Its doc states what each outcome covers.
        BoundComputedOperand { Expr: { } expr } when ClassifyTypeSix(expr, arithmetic) is { Outcome: TypeSixOutcome.Refuted, Refutation: { } why } =>
            $"{why} — {EditionInfo.Designated(IntrinsicCitations.IntegerType(edition))} admits an arithmetic expression only when it always results in an "
            + "integer value",
        _ => null,
    };

    /// <summary>
    /// ⛔ §2023:8.4.3.2.3 SR12 — the function half of an UNSIGNED-INTEGER position: "An integer
    /// function other than the integer form of the ABS function shall not be specified where an unsigned integer is
    /// required" (cite.py --check 8.4.3.2.3 OK, rule 12). A nested intrinsic is judged by its TYPE, never by the
    /// value this reference would yield — the same standard-set choice SR11 makes for an integer position — so an
    /// integer function (INTEGER, INTEGER-PART, MOD, ORD …) is barred outright and the ONE exempt shape is the
    /// integer form of ABS, whose value is never negative (§2023:15.7.4 RV1: the argument itself when zero or positive,
    /// its negation otherwise). A NUMERIC function is not an integer at all,
    /// so SR11 bars it from this position as it does from any integer operand; the two arms are one screen
    /// because every position that requires an unsigned integer requires an integer first.
    /// <para>The positions that ASK it are the intrinsic argument rules that say "unsigned integer" and admit a
    /// function-identifier — CONCAT §2023:15.18.3 AR3 and BASECONVERT §2023:15.12.3 AR1's below-base-11 half
    /// (<c>IntrinsicCallTail.CheckConcatArgs</c> / <c>CheckBaseConvertArgs</c>) — and the LINE and COLUMN operands of the screen
    /// formats of ACCEPT and DISPLAY (§2023:14.9.1.3 SR5, §2023:14.9.11.3 SR3; <c>ScreenStatementBinder</c>). An operand
    /// "described in the file, working-storage, local-storage, or linkage section" (the clauses of a screen description
    /// entry) is no function-identifier at all, and its own rule refuses it.</para>
    /// </summary>
    public static string? UnsignedIntegerViolation(BoundOperand op, EditionInfo edition) =>
        NumericFunctionResult(op) is not var (function, name, type) ? null
        : type switch
        {
            IntrinsicType.Numeric =>
                $"is FUNCTION {name}, a numeric function, which {EditionInfo.Designated(IntrinsicCitations.NumericFunctionAsInteger(edition))} bars from an integer "
                + "operand position and so from one that requires an unsigned integer",
            IntrinsicType.Integer when function != IntrinsicFunction.Abs =>
                $"is FUNCTION {name}, an integer function, which {EditionInfo.Designated(IntrinsicCitations.IntegerFunctionAsUnsigned(edition))} bars (all but the "
                + "integer form of FUNCTION ABS) from a position that requires an unsigned integer",
            _ => null,
        };

    /// <summary>
    /// "An unsigned integer data item or literal" — §2023:15.12.3 AR1's condition on BASECONVERT argument-1 when the base in
    /// argument-2 is less than 11. Null when <paramref name="op"/> is one; otherwise why not, for the diagnostic.
    /// <para>The rule names a KIND of operand, not a string of digits. An integer literal "is a fixed-point numeric literal
    /// that contains no decimal point" (§2023:8.3.3.3.2), and an unsigned one is written without a sign (SR2), so an
    /// alphanumeric or national literal is never one, whatever characters it holds. An unsigned integer data item is of
    /// category numeric, unsigned, with no positions right of the decimal point: an alphanumeric, national, boolean or group
    /// item, a numeric-edited item and a reference-modified view (alphanumeric or national, §2023:8.4.3.3.4 GR6c) are not. A
    /// counter register is one (§2023:8.4.3.14.4 GR1: LINAGE-COUNTER "a temporary unsigned integer data item"). ZERO is the
    /// one figurative constant admitted where a numeric literal is required (§2023:8.3.3.6.3 SR1a). A function-identifier
    /// is a temporary data item (§2023:8.4.3.2.4 GR1): a numeric one answers §2023:8.4.3.2.3 SR11/SR12
    /// (<see cref="UnsignedIntegerViolation"/>), a function of another type is not of category numeric.</para>
    /// <para>An arithmetic expression, and an operand whose category recovery left unknown, answer null: the data-item-or-literal
    /// predicate (<see cref="ArgPredicateKind.DataItemOrLiteralOnly"/>) and the earlier diagnostic own them.</para>
    /// </summary>
    public static string? UnsignedIntegerItemOrLiteralViolation(BoundOperand op, EditionInfo edition)
    {
        if (NumericFunctionResult(op) is not null) return UnsignedIntegerViolation(op, edition);
        switch (op)
        {
            case BoundNumericLiteral nl:
                return !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(nl.Text) ? $"is the numeric literal {nl.Text}, which is not an integer literal"
                    : !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsUnsignedForm(nl.Text) ? $"is the numeric literal {nl.Text}, which is signed"
                    : null;
            case BoundFigurative { Kind: 'Z' }:
                return null;
            case BoundFigurative or BoundAllLiteral:
                return "is a figurative constant other than ZERO, the one figurative constant a numeric literal position admits";
            case BoundComputedOperand { Expr: var register } when AlgebraicRanges.CounterRegisterUsage(register) is not null:
                return null;
            case BoundComputedOperand { Expr: not BoundIntrinsicCall }:
                return null;
        }
        PicCategory? category = OperandClass.OperandCategory(op);
        if (category is null) return null;
        if (category is not PicCategory.Numeric)
            return op switch
            {
                BoundStringLiteral => $"is a literal of category {ItemCategory.CategoryName(category.Value)}, not a numeric literal",
                BoundFieldOperand { Place: RefModPlace } => $"is a reference-modified data item, which is of category {ItemCategory.CategoryName(category.Value)} (§2023:8.4.3.3.4 GR6c)",
                _ => $"is of category {ItemCategory.CategoryName(category.Value)}, not numeric",
            };
        if (op is BoundFieldOperand { Place.Item.OperandPic: { } pic })
        {
            if (pic.IsFloat) return "is a floating-point data item";
            if (pic.Signed) return "is a signed data item";
            if (!NumericLanes.IsIntegerByValue(NumericLane.Scaled, pic.Scale)) return "is a data item with positions right of the decimal point";
        }
        return null;
    }

    /// <summary>⛔ THE ONE READER OF "THIS OPERAND IS A NUMERIC FUNCTION-IDENTIFIER, AND OF WHAT §2023:15.2 TYPE": a
    /// function-identifier reaches an operand position in THREE trees, and a screen that read one let the others through. The
    /// unfolded call is a <see cref="BoundComputedOperand"/> over a <see cref="BoundIntrinsicCall"/> (its resolved type);
    /// a result the binder folded (<c>FUNCTION LENGTH</c> of a fixed item or a literal) is a <see cref="BoundNumericLiteral"/>
    /// carrying <see cref="BoundNumericLiteral.FunctionType"/> and its function; and the run-time <c>LENGTH</c> /
    /// <c>BYTE-LENGTH</c> of a variable-length group is the binder's <see cref="BoundBinary"/> sum marked
    /// <see cref="BoundComputedOperand.FunctionValue"/> (an INTEGER function's value, §2023:15.50.4 / §2023:15.14.4 — the same reading
    /// <c>IsIntegerOperand</c> makes). Null for every other operand, and for a function of a string class.</summary>
    public static (IntrinsicFunction? Function, string Name, IntrinsicType Type)? NumericFunctionResult(BoundOperand op) => op switch
    {
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Numeric } ic } => (ic.Sig.Id, ic.Sig.Name, ic.ResultType),
        BoundNumericLiteral { FunctionValue: true, FunctionType: { } type, FoldedFunction: { } folded } => (folded, IntrinsicFunctionNames.NameOf(folded), type),
        // A parenthesized function-identifier is the computed operand over its call, folded or not (EnclosedOperand).
        BoundComputedOperand { Expr: BoundNumLiteral { FunctionValue: true, FunctionType: { } type, FoldedFunction: { } folded } } => (folded, IntrinsicFunctionNames.NameOf(folded), type),
        BoundComputedOperand { FunctionValue: true, Expr: BoundBinary } => (null, "LENGTH or BYTE-LENGTH of a variable-length group", IntrinsicType.Integer),
        _ => null,
    };

    /// <summary>⛔ THE ONE RULE OF AN INTEGER POWER: an integer base (the caller has shown it) to an exponent that
    /// cannot be negative is an integer, and the literal 1 to any integer exponent is 1. <paramref name="exponentIntegral"/> says whether the
    /// caller has shown the exponent an integer term. <c>1 ** M</c> over a signed M is admitted; <c>N ** M</c> is not (M = −1 gives 1/N).</summary>
    private static bool IsIntegerPower(BoundExpr @base, BoundExpr exponent, bool exponentIntegral) =>
        IsNonNegativeIntegerExponent(exponent) || (IsLiteralOne(@base) && exponentIntegral);

    /// <summary>Is the expression the literal 1 (a fold whose exact value is 1)?</summary>
    private static bool IsLiteralOne(BoundExpr e) => ExactValue(e) is { IsInteger: true } v && v.Numerator.IsOne && QuotientsAreExact(e);

    /// <summary>Is the exponent a non-negative integer for every valuation: a literal fold that is a non-negative integer the arithmetic
    /// keeps exactly, or an unsigned integer data item under an even number of negations (<c>- (- U)</c> is U)?</summary>
    private static bool IsNonNegativeIntegerExponent(BoundExpr exponent) => exponent switch
    {
        _ when ExactValue(exponent) is { } v => v is { IsInteger: true, Sign: >= 0 } && QuotientsAreExact(exponent),
        BoundNegate { Operand: BoundNegate { Operand: var inner } } => IsNonNegativeIntegerExponent(inner),
        BoundNumRef { Place.DescribedItem: { IsGroup: false, Pic: { Category: PicCategory.Numeric, Signed: false } p } } => !AdmitsNonIntegralValue(p),
        _ => false,
    };

    /// <summary>An arithmetic expression in COBOL notation for a diagnostic, every operation parenthesized but the outermost; an
    /// argument of a nested call that is not an item or a literal prints as "...".</summary>
    private static string ExprText(BoundExpr e) => e switch
    {
        BoundNumRef { Place.Item: { } item } => $"{item.DisplayName}",
        BoundNumLiteral l => l.Text,
        BoundIntrinsicCall call => $"FUNCTION {call.Sig.Name}" + (call.Args.Count == 0 ? ""
            : " (" + string.Join(", ", call.Args.Select(a => a switch
            {
                BoundFieldOperand { Place.Item: { } item } => $"{item.DisplayName}",
                BoundNumericLiteral l => l.Text,
                _ => "...",
            })) + ")"),
        BoundBinary b => $"{OperandText(b.Left)} {b.Op} {OperandText(b.Right)}",
        BoundNegate n => $"- {OperandText(n.Operand)}",
        BoundPower pw => $"{OperandText(pw.Base)} ** {OperandText(pw.Exp)}",
        _ => "...",
    };

    private static string OperandText(BoundExpr e) => e is BoundBinary or BoundNegate or BoundPower ? $"({ExprText(e)})" : ExprText(e);

    /// <summary>Is <paramref name="e"/> an INTEGER TERM — an integer for EVERY valuation of the items it references, by its structure?
    /// True for a literal fold with an integral value the arithmetic keeps exactly, an item whose description admits only integers, an
    /// integer-type function-identifier, a counter register, an index-name, a report VARYING counter and the run-time extent of an
    /// OCCURS DEPENDING table (each a scale-0 integer by its definition), and +, −, ×, unary − over such terms and such a term to a
    /// non-negative integer power (<see cref="IsNonNegativeIntegerExponent"/>). A quotient over an item, a numeric function and every
    /// other shape answer false. The type 6 classifier reads it only for a product or power whose expansion passes
    /// <see cref="Polynomial.MaxMonomials"/> (the node is then an integer atom when this answers true).
    /// <para>It is also what <see cref="IntegralForm"/> reads to know a form is already at scale 0. Whether an expression is an integer
    /// ARGUMENT is <see cref="IsAlwaysIntegral"/>'s question, for the screen and for the result-type rows alike.</para>
    /// <para>A COUNTER REGISTER is an unsigned integer data item (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1), so it answers true as
    /// <c>IntrinsicResultType.IsIntegerOperand</c> does.</para></summary>
    internal static bool ProvablyIntegral(BoundExpr e) => e switch
    {
        // ⛔ AN INTEGRAL FOLD IS PROOF ONLY WHEN THE ARITHMETIC REPRODUCES IT. The fold is the ALGEBRAIC value, and the
        // arithmetic of a statement stores every quotient at a finite number of digits: `1 / 3 * 3` is exactly 1 and the compiler
        // stores 0.9999, so an argument proved integral by the fold alone was rewritten to the literal 1 (`IntegralForm`) and
        // `FUNCTION ABS (1 / 3 * 3)` returned 1 where `COMPUTE X = 1 / 3 * 3` stores 0.9999. A quotient whose exact value has a
        // non-terminating decimal expansion, or a terminating one longer than the fraction digits the arithmetic keeps
        // (`1 / 1048576 * 1048576`), therefore voids the proof (§2023:15.3 AR6) asks for an expression that "will always result in
        // an integer value", and that value is the one the arithmetic produces); the argument stays a Numeric one and the type 6 screen does not prove it (it is undecided: its exact value is 1, so it is checked at run time).
        _ when ExactValue(e) is { } v => v.IsInteger && QuotientsAreExact(e),
        // Category NUMERIC only: any other operand an extension admits (a de-edited numeric-edited item, say) is
        // not provably integral.
        BoundNumRef { Place.DescribedItem: { IsGroup: false, Pic: { Category: PicCategory.Numeric } p } }
            => !AdmitsNonIntegralValue(p),
        BoundBinary { Op: '+' or '-' or '*' } b => ProvablyIntegral(b.Left) && ProvablyIntegral(b.Right),
        BoundNegate n => ProvablyIntegral(n.Operand),
        // An INTEGER-TYPE function-identifier is an integer for every reference (§2023:15.2 type 5 - its value is an integer by the
        // function's TYPE, never by this reference's value), so a sum, product or negation over one is always integral. The
        // ARGUMENTS beneath the call are the call's business, not terms of this sum.
        BoundIntrinsicCall { ResultType: IntrinsicType.Integer } => true,
        BoundIntrinsicCall => false,
        BoundLinageCounterRef or BoundReportCounterRef => AlgebraicRanges.IsCounterRegister(e),
        // An index-name's value is an occurrence number (§2023:13.18.38), a report VARYING counter and an OCCURS DEPENDING extent are
        // scale-0 integers by construction (their node docs).
        BoundIndexRef or BoundVaryingCounterRef or BoundOdoExtent or BoundPositionRead => true,
        BoundPower pw => ProvablyIntegral(pw.Base) && IsIntegerPower(pw.Base, pw.Exp, ProvablyIntegral(pw.Exp)),
        BoundUdfEvaluatedExpr udf => ProvablyIntegral(udf.Inner),
        BoundHeldValue held => ProvablyIntegral(held.Source),
        // ⛔ NOT PROVEN: a literal the fold cannot read, an item that is no numeric item, a quotient (the fold took the
        // literal ones), an operand already refused, and any node kind added later.
        BoundNumLiteral or BoundNumRef or BoundBinary or BoundExprError => false,
        _ => false,
    };

    /// <summary>⛔ THE SCALE-0 FORM OF AN ARGUMENT THAT <see cref="ProvablyIntegral"/> PROVED INTEGRAL.
    /// An integer function "has an operational sign and no digits to the right of the decimal point" (§2023:15.2 GR5), and ABS, MAX, MIN,
    /// RANGE and SUM return their argument's value at the argument's own scale, so an argument integral by VALUE but written with
    /// fraction digits (<c>I2 + 1.0</c>, <c>1.5 + 0.5</c>, <c>4 / 2</c>) would return <c>4.0</c> from a function whose type says it has
    /// none: <c>MOVE FUNCTION ABS(I2 + 1.0) TO A10</c> stored <c>4.0</c>. The rewrite replaces every integral-valued subtree WRITTEN with
    /// fraction digits (a literal of fraction or floating-point form, a quotient) by the integer literal of its exact value (the folds
    /// <see cref="ExactValue"/> makes, the very folds the proof read) and walks the remaining +, −, ×, unary − and ** spine, so the value is
    /// the same and every carrier it reaches is at scale 0. Everything else (an integer-form literal or constant, an item, a register, an
    /// integer function) is returned as the instance it was. Null when the value is an integer wider than the scaled carrier
    /// (<see cref="PicInfo.ScaledCarrierDigits"/>): the argument cannot be given a scale-0 literal, so it is not an Integer argument.</summary>
    internal static BoundExpr? IntegralForm(BoundExpr e, ArithmeticMode arithmetic)
    {
        if (LiteralScaleZeroForm(e) is not { } form) return null;
        // ⛔ AN ARGUMENT THE TYPE 6 CLASSIFIER ADMITS BY A LITERAL FACTOR OR A QUOTIENT BY A LITERAL is an
        // integer by VALUE but is computed at a scale above 0 (`S * 10` at S's scale, `WN / 2 * 2` at the quotient's): its scale-0 form is
        // FUNCTION INTEGER-PART of it, the integer function whose value is the integer part (§2023:15.49.1). ⛔ THE WRAP IS A NO-OP ON
        // EVERY ARGUMENT IT IS GIVEN: IntegerRowArguments wraps only an argument IsAlwaysIntegral admitted under the
        // arithmetic in force, and that admission requires every intermediate to be exact in that arithmetic (the guard digits of a nested
        // quotient, and the significant digits of a standard intermediate), so the value INTEGER-PART receives is the exact integer and
        // it returns it unchanged; it changes only the scale the value is carried at. A form ProvablyIntegral reads is at scale 0 already.
        if (ProvablyIntegral(form)) return form;
        return new BoundIntrinsicCall(IntrinsicCatalog.Of(IntrinsicFunction.IntegerPart), [new BoundComputedOperand(form)], PicCategory.Numeric) { Arithmetic = arithmetic };
    }

    /// <summary>The literal half of <see cref="IntegralForm"/>: every integral-valued subtree written with fraction digits replaced by the
    /// integer literal of its exact value, walking the +, −, ×, unary − and ** spine; null when such a value is wider than the carrier.</summary>
    private static BoundExpr? LiteralScaleZeroForm(BoundExpr e)
    {
        // ⛔ A SUBTREE THAT NEEDS NO REWRITE IS RETURNED AS THE INSTANCE IT WAS: the binder's evaluation-order analysis
        // (OperandOrder, §2023:8.4.3.2.4 GR2) holds an argument by reference, and a rebuilt-but-equal node made it lose
        // the frozen value of `FUNCTION SUM(WS-B * WS-B, FUNCTION RVBMP(WS-B))` (pb3974_expression_subject_frozen_past_carrier);
        // an integer constant such as `10 ** 40` is no business of this rewrite either.
        if (!WrittenWithFraction(e)) return e;
        if (ExactValue(e) is { IsInteger: true } value)
        {
            string text = value.Numerator.ToString(System.Globalization.CultureInfo.InvariantCulture);
            return text.TrimStart('-').Length <= PicInfo.ScaledCarrierDigits ? new BoundNumLiteral(text) : null;
        }
        switch (e)
        {
            case BoundBinary b:
            {
                if (LiteralScaleZeroForm(b.Left) is not { } left || LiteralScaleZeroForm(b.Right) is not { } right) return null;
                return ReferenceEquals(left, b.Left) && ReferenceEquals(right, b.Right) ? b : b with { Left = left, Right = right };
            }
            case BoundNegate n:
            {
                if (LiteralScaleZeroForm(n.Operand) is not { } operand) return null;
                return ReferenceEquals(operand, n.Operand) ? n : n with { Operand = operand };
            }
            case BoundPower pw:
            {
                if (LiteralScaleZeroForm(pw.Base) is not { } @base || LiteralScaleZeroForm(pw.Exp) is not { } exponent) return null;
                return ReferenceEquals(@base, pw.Base) && ReferenceEquals(exponent, pw.Exp) ? pw : pw with { Base = @base, Exp = exponent };
            }
            default:
                return e;
        }
    }

    /// <summary>Does the expression carry a number written with digits to the right of the decimal point, or a quotient, anywhere in its
    /// +, −, ×, ÷, unary − and ** spine? A floating-point literal is such a number (its significand includes a decimal point, §2023:8.3.3.3.3
    /// r2). The leaves beneath an item or a call are not the spine's.</summary>
    private static bool WrittenWithFraction(BoundExpr e) => e switch
    {
        BoundNumLiteral l => l.Carrier is not null || !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(l.Text),
        BoundBinary b => b.Op == '/' || WrittenWithFraction(b.Left) || WrittenWithFraction(b.Right),
        BoundNegate n => WrittenWithFraction(n.Operand),
        BoundPower pw => WrittenWithFraction(pw.Base) || WrittenWithFraction(pw.Exp),
        _ => false,
    };

    /// <summary>The EXACT algebraic value of a literal-only subtree (numeric literals under +, −, ×, ÷, unary −
    /// and an integral literal exponent of modest magnitude), or null when the subtree references anything else,
    /// divides by zero (the zero-divide screen's business) or raises to a power this fold declines.
    /// <para>⚠ DETERMINATION — the value is the ALGEBRAIC one (§2023:8.3.3.3.2 / §2023:8.3.3.3.3 GR5's literal values
    /// combined exactly), not a value rounded to an arithmetic mode's intermediate: §2023:15.3 type 6 asks whether the
    /// expression "will always result in an integer value", a property of the expression, and an exact fold is the
    /// only reading under which the screen's verdict cannot depend on the ARITHMETIC clause.</para></summary>
    private static ExactRational? ExactValue(BoundExpr e)
    {
        switch (e)
        {
            // ⛔ A FOLDED NUMERIC FUNCTION IS NO LITERAL (kb/Work PB7653): HIGHEST-ALGEBRAIC of a PIC Z9 item folds to 99, and a numeric
            // function's value is read as no integer whatever this reference yields (§2023:8.4.3.2.3 SR11; §2002:8.4.2.2.2 SR9), so the
            // classifier takes it as the real atom it takes the unfolded call for (Build) and the verdict cannot depend on the fold.
            case BoundNumLiteral { FunctionType: IntrinsicType.Numeric }:
                return null;
            case BoundNumLiteral lit:
                return TryLiteralValue(lit.Text, out var sig, out int exp10) ? ExactRational.FromScaled(sig, exp10) : null;
            case BoundNegate n:
                return ExactValue(n.Operand) is { } v ? -v : null;
            case BoundBinary b when ExactValue(b.Left) is { } l && ExactValue(b.Right) is { } r:
                return b.Op switch
                {
                    '+' => l + r,
                    '-' => l - r,
                    '*' => l * r,
                    '/' when r.Sign != 0 => l / r,
                    _ => null,
                };
            case BoundPower pw when ExactValue(pw.Base) is { } bv && ExactValue(pw.Exp) is { IsInteger: true } ev
                && System.Numerics.BigInteger.Abs(ev.Numerator) <= MaxFoldedExponent
                && (bv.Sign != 0 || ev.Sign > 0):
                return bv.Pow((int)ev.Numerator);
            // ⛔ THE FOLD READS LITERALS ONLY: every other kind is no literal, and null is "not a constant", never a value.
            case BoundBinary or BoundPower or BoundNumRef or BoundIntrinsicCall or BoundIndexRef or BoundLinageCounterRef
                or BoundReportCounterRef or BoundVaryingCounterRef or BoundOdoExtent or BoundPositionRead or BoundExprError or BoundUdfEvaluatedExpr
                or BoundHeldValue:
            default:
                return null;
        }
    }

    /// <summary>Does every quotient (and negative-exponent power) in a literal-only subtree have a value the arithmetic STORES
    /// EXACTLY, so that it stores what <see cref="ExactValue"/> folded? ⛔ The ONE statement of what makes an exact fold
    /// trustworthy as a VALUE: <see cref="ProvablyIntegral"/> reads it, and <see cref="IntegralForm"/>,
    /// which rewrites a folded value into a literal, is reached only after that proof. False when the subtree cannot be folded.
    /// <para>A value is stored exactly when its decimal expansion TERMINATES (a denominator of 2s and 5s only) within the fraction
    /// digits the arithmetic keeps. A nested quotient is truncated at <see cref="CobolNum.NestedQuotientScale"/>
    /// <c>(receiver scale, operands' precision)</c> (numeric design D2, <c>NumericRenderer.Divide</c>), and this fold does not know the receiver
    /// (an argument has none): the scale it can rely on is the least that rule gives, <see cref="Tables.ExactFractionDigits"/>. A
    /// terminating quotient longer than that (<c>1 / 1048576 * 1048576</c>, 2 ** -20 as a quotient: 20 fraction digits) is cut and
    /// its product with the divisor is 0.99999999999999 where the fold said 1.</para></summary>
    private static bool QuotientsAreExact(BoundExpr e) => e switch
    {
        BoundBinary { Op: '/' } b => IsKeptExactly(ExactValue(b)) && QuotientsAreExact(b.Left) && QuotientsAreExact(b.Right),
        BoundBinary b => QuotientsAreExact(b.Left) && QuotientsAreExact(b.Right),
        BoundNegate n => QuotientsAreExact(n.Operand),
        BoundPower pw => PowerIsKeptExactly(pw) && QuotientsAreExact(pw.Base) && QuotientsAreExact(pw.Exp),
        BoundNumLiteral => true,
        _ => false,
    };

    /// <summary>The fraction digits a nested quotient keeps whatever the receiver and the operands: the working scale of
    /// <see cref="CobolNum.NestedQuotientScale"/> at receiver scale 0 and operand precision 0 (the guard digits alone). ⛔ Read from
    /// the arithmetic's one home, so a change to the guard moves this fold with it.</summary>

    /// <summary>Does the arithmetic store a power as <see cref="ExactValue"/> folded it? A power to an integer exponent is NOT a nested
    /// quotient and is never cut at <see cref="Tables.ExactFractionDigits"/>: a non-negative exponent is the exact power
    /// (<c>CobolExact.Pow</c>), a negative one is the reciprocal <c>1 / (b ** |e|)</c> (<c>CobolExact.Pow</c>), ONE rounding of the exact
    /// quotient to the SDIDI's <see cref="ArithmeticModes.SdidiDigits"/> digits, so <c>2 ** -20</c> (20 fraction digits) is exact. A power that does not fold, or whose value does not terminate, is not kept exactly.</summary>
    private static bool PowerIsKeptExactly(BoundPower pw) => ExactValue(pw) is { FractionDigits: { } digits }
        && (ExactValue(pw.Exp)!.Value.Sign >= 0 || digits <= ArithmeticModes.SdidiDigits);

    /// <summary>Is the value a finite decimal of at most <see cref="Tables.ExactFractionDigits"/> fraction digits?</summary>
    private static bool IsKeptExactly(ExactRational? v) => v is { FractionDigits: { } digits } && digits <= Tables.ExactFractionDigits;

    /// <summary>The largest literal exponent <see cref="ExactValue"/> folds — a bound on the fold's work, never on
    /// what the source may say: a larger exponent is left unfolded, so a power beyond it is no literal fold.</summary>
    private const int MaxFoldedExponent = 64;

    /// <summary>
    /// ⛔ THE ONE EXACT DECODE both literal screens read — <see cref="WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParseExact"/>,
    /// "the ONE exact parser the binder's range checks, the standard-decimal literal operand and the VALUE
    /// initializer share", which handles the FIXED-POINT form (§2023:8.3.3.3.2) and the FLOATING-POINT form
    /// (§2023:8.3.3.3.3, whose GR5 value is "the algebraic product of the value of its significand and the quantity
    /// derived by raising ten to the power of the exponent") alike. Returns the literal's value as an unscaled
    /// significand and a power of ten, or <see langword="false"/> for text that is not a numeric literal.
    /// </summary>
    /// <remarks>⚠ The DECIMAL-POINT IS COMMA radix separator (§2023:12.3.7.4 GR14a — "the character written in
    /// numeric literals to represent the decimal separator shall be the comma") is folded to '.' first: the two
    /// screens below have always treated ',' as the radix point, and §2023:8.3.3.3.2 gives a numeric literal no
    /// grouping separator at all ("digits '0' through '9', the plus sign, the minus sign, and the decimal
    /// point") and at most one decimal point (r3), so the substitution cannot change a literal's value.</remarks>
    private static bool TryLiteralValue(string text, out System.Numerics.BigInteger unscaled, out int exp10)
    {
        unscaled = 0;
        bool ok = WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParseExact(text.Replace(',', '.'), out var sig, out exp10);
        if (ok) unscaled = sig;
        return ok;
    }

    /// <summary>
    /// Is this numeric literal's VALUE not an integer? §2023:15.3 type 6 admits an integer literal (§2023:5.5 2)a) — "an
    /// integer literal, as defined in 8.3.3.3.2, Fixed-point numeric literals") or an arithmetic expression
    /// that always results in an integer value, and a literal IS an arithmetic expression (§2023:8.8.1.1), so the
    /// question the screen must ask is about the VALUE, not the written form: <c>1.0</c> and <c>1.0E2</c> pass,
    /// <c>1.5</c> and <c>2.02402299E7</c> do not.
    /// </summary>
    /// <remarks>⛔ IT DOES NOT OPEN WITH <c>if (text.Contains('E')) return false;</c> — "an E-form literal is left to
    /// the runtime" would disarm the arm for EVERY floating-point literal, and the grammar
    /// admits one directly in the argument region. <c>FUNCTION TEST-DATE-YYYYMMDD(2.02402299E7)</c> would reach the
    /// runtime's <c>TryIntegerArg</c>, be truncated to 20240229, and answer "valid date".</remarks>
    private static bool HasNonIntegralValue(string text) =>
        TryLiteralValue(text, out var sig, out int exp10)
        && exp10 < 0
        && System.Numerics.BigInteger.Abs(sig) % System.Numerics.BigInteger.Pow(10, -exp10) != 0;

    /// <summary>The first argument that violates the schema's cross-argument rule and why, or <see langword="null"/>.</summary>
    /// <remarks>
    /// ⛔ THE CANDIDATE-SET MODEL MAKES THIS AN INTERSECTION, and that is the whole reason it is three lines
    /// rather than a special case per figurative. "All arguments shall be of the same class" is exactly "some
    /// class is available to every argument": <c>MAX(ZERO 5)</c> intersects to {numeric} because §2023:8.3.3.6.4 GR4
    /// lets ZERO be either; <c>MAX(SPACE "A")</c> intersects to {alphanumeric}; <c>MAX(SPACE 5)</c> and
    /// <c>MAX(1 "A")</c> intersect to EMPTY and are rejected. The set model was built for a different
    /// question and answers this one for free (CLAUDE.md rule 5 — the shape that makes the next case automatic).
    /// <para>
    /// ⚠ FAIL-OPEN, like every other arm here: an operand whose class is not statically decidable contributes no
    /// constraint rather than an empty intersection, so an undecidable argument can never turn a legal list into
    /// a rejected one. An operand whose class its own position refuses (<paramref name="refusedPositions"/>) is the same: it has its
    /// message, and an argument of a class the function does take is not at fault for disagreeing with it (kb/Work PB9125).
    /// </para>
    /// </remarks>
    public static (BoundOperand Operand, string Why)? CrossViolation(ArgSchema schema, IReadOnlyList<(BoundOperand Operand, int Position)> args, IReadOnlySet<int> refusedPositions,
        EditionInfo edition, IntrinsicFunction function)
    {
        if (schema.Cross == CrossArgRule.None || args.Count < 2) return null;

        HashSet<int>? governed = schema.Cross == CrossArgRule.AllSameClass ? null : [.. schema.MatchedPositions(args[^1].Position + 1)];

        CobolClass[]? common = null;
        foreach (var (operand, i) in args)
        {
            if (governed?.Contains(i) is false || refusedPositions.Contains(i)) continue;
            var cs = OperandClass.CandidateClasses(operand);
            if (cs.Length == 0) continue;                       // not statically decidable — contributes nothing
            // ⛔ TWO NORMALIZATIONS, AND THEY ARE DIFFERENT THINGS — conflating them into the one-case fold
            // would make ten catalogued functions inherit it. See
            // CrossBlock: the §2023:8.5.2.1 Table-2 CLASS projection runs FIRST, the cross rules' own
            // alphabetic|alphanumeric merge SECOND. Normalizing the candidate keeps the intersection model intact.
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
    /// The BLOCK a candidate class occupies for a CROSS-argument rule: its §2023:8.5.2.1 Table-2 class
    /// (<see cref="OperandClass.TableTwoClass"/>), with class alphabetic and class alphanumeric then merged.
    /// </summary>
    /// <remarks>
    /// <para>
    /// ⛔ THE ORDER IS LOAD-BEARING — project FIRST, merge SECOND — because the two steps rest on different
    /// authorities. The projection is a CLASS FACT: EVERY cross clause in the catalogue is class-worded, so the
    /// operand must be read through Table 2's class column before anything else happens to it. §2023:15.37.3 AR2 makes
    /// argument-2 "a data item or literal of either class alphabetic or alphanumeric"; §2023:15.96.3 AR2 makes it "a
    /// single character that is either class alphabetic or class alphanumeric"; §2023:15.87.3 AR2 says it per
    /// argument-2/argument-3 pair; §2023:15.59.3 AR2, §2023:15.63.3 AR2, §2023:15.71.3 AR3 and §2023:15.72.3 AR3 say "All arguments
    /// shall be of the same class"; §2023:15.68.3 AR2 says "of the same class as argument-1" even though its own r1 is
    /// category-worded; and §2023:15.48.3 AR3 / §2023:15.79.3 AR3 / §2023:15.92.3 AR2's "the same type as argument-1" is read as
    /// the class (each schema row cites it). The merge is a RULE-LEVEL EXCEPTION, not a class fact: §2023:15.59.3 AR2
    /// writes it outright — "with the exception that mixing of arguments of alphabetic and alphanumeric classes
    /// is allowed" — and §2023:15.87.3 AR2 / §2023:15.96.3 AR2 spell the same two blocks per pair. Alphabetic IS its own
    /// Table-2 class; numeric-edited is NOT.
    /// </para>
    /// <para>
    /// ⚠ A merge that ran on the UNPROJECTED member — the one-case fold this replaced — left
    /// <see cref="CobolClass.NumericEditedDeEditing"/> alone in a block of its own, which is how a screen that
    /// had already been told "Table 2 makes numeric-edited (display) class ALPHANUMERIC" (the AlphabeticAlphanumericOrNational arm's own
    /// comment, and the member's own doc) came to reject an alphanumeric literal standing beside it. Written the
    /// other way round the message even said so: "argument-2 is of class alphanumeric (numeric-edited), which
    /// cannot agree with argument-1" (<c>feedback_two_arm_dispatch</c>).
    /// </para>
    /// </remarks>
    private static CobolClass CrossBlock(CobolClass c) =>
        OperandClass.TableTwoClass(c) is var cls && cls == CobolClass.Alphabetic ? CobolClass.Alphanumeric : cls;

    /// <summary>⛔ THE CLASS SETS, HELD IN THEIR OWN CLASS SO THEY ARE BUILT ON FIRST USE: the class reader (<see cref="OperandClass.ClassOf"/>) is asked by every MOVE and every arithmetic
    /// statement, and would otherwise run their initializer with it, though a clean compile that calls no intrinsic function reads none.</summary>
    private static class Tables
    {
        public static readonly CobolClass[] ClassNumeric = OperandClass.ByClass(CobolClass.Numeric);

        public static readonly CobolClass[] ClassBoolean = OperandClass.ByClass(CobolClass.Boolean);

        public static readonly CobolClass[] ClassStringRules =
            OperandClass.ByClass(CobolClass.Alphabetic, CobolClass.Alphanumeric, CobolClass.National);

        public static readonly CobolClass[] ClassConcat = OperandClass.ByClass(
            CobolClass.Alphabetic, CobolClass.Alphanumeric, CobolClass.National, CobolClass.Numeric,
            CobolClass.Boolean);

        public static readonly CobolClass[] ClassAlphanumericOrNational =
            OperandClass.ByClass(CobolClass.Alphanumeric, CobolClass.National);

        public static readonly CobolClass[] PolymorphicExcluded =
            [CobolClass.Boolean, CobolClass.MessageTag, CobolClass.Object, CobolClass.Pointer];

        public static readonly int ExactFractionDigits = CobolNum.NestedQuotientScale(0, 0);
    }
}
