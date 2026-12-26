// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>Whether an operand satisfies a position that takes an integer (§2023:15.3 type 6), or an unsigned integer item or literal, and why not.
/// Integer is no class: a numeric and an integer function are both of class numeric (§2023:15.2), so the class screen cannot tell them apart.</summary>
internal static class IntegerArgumentRules
{
    /// <summary>
    /// ⛔ THE ONE PRIMITIVE behind every §2023:15.3 type 6 screen: the reason this ITEM's DESCRIPTION admits a value
    /// that is not an integer, or <see langword="null"/> when the description admits only integers.
    /// Every §2023:15.3 type-6 site reads THIS — the bare-operand arm of <see cref="IntegerViolation"/>, and the item atoms of
    /// the type 6 classifier through <see cref="PicInfo.IsIntegerDescription"/>, the predicate it states (an item admitting a
    /// non-integral value is a scaled integer atom or a real atom there, <see cref="TypeSixClassifier.Build"/>) — so no type-6 site can see an item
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
    /// <c>Admissible(ArgClass.Integer) = [Table2Class.Numeric]</c> AND missed a scale-only arm, and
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
    internal static bool AdmitsNonIntegralValue(PicInfo? pic) => NonIntegralItemReason(pic, EditionInfo.Latest) is not null;

    /// <summary>
    /// Why this operand cannot satisfy a §2023:15.3 <b>type 6 (Integer)</b> position, or <see langword="null"/>.
    /// </summary>
    /// <remarks>
    /// <para>
    /// §2023:15.3 AR6: "An arithmetic expression that will always result in an integer value or an integer data item shall be
    /// specified"; §1989:A.2.2 AR4 at COBOL-85: "An arithmetic expression which will always result in an integer value must be
    /// specified" (both cite.py --check OK). Four operand shapes: a nested numeric function, a data item, a numeric literal and an
    /// arithmetic expression. The expression arm REFUSES ONLY ON A COUNTEREXAMPLE (kb/Work PB5889, <see cref="TypeSixClassifier.ClassifyTypeSix"/>):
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
        BoundNumericLiteral lit when IntegralExpression.HasNonIntegralValue(lit.Text) =>
            $"is the numeric literal {lit.Text}, whose value is not an integer — {EditionInfo.Designated(IntrinsicCitations.IntegerType(edition))} requires "
            + IntrinsicCitations.IntegerTypeAdmits(edition),
        // §2023:15.3 AR6's EXPRESSION alternative (kb/Work PB5889): refused only when ClassifyTypeSix REFUTES it, naming a value of the
        // operands at which it is not an integer; a proven one is accepted, and an undecided one is accepted and checked at run time
        // (NeedsRunTimeIntegerCheck). Its doc states what each outcome covers.
        BoundComputedOperand { Expr: { } expr } when TypeSixClassifier.ClassifyTypeSix(expr, arithmetic) is { Outcome: TypeSixClassifier.TypeSixOutcome.Refuted, Refutation: { } why } =>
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
}
