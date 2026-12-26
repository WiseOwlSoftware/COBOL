// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The usage of an operand, the axis of the rules that ask how a value is represented and not of what class it is: a data item's, a
/// literal's, and the usage §2023:15.2 describes a function's value with.</summary>
internal static class OperandUsage
{
    /// <summary>The static storage REPRESENTATION of an intrinsic argument, as a <see cref="Usage"/> — the axis
    /// the keyword-keyed §2023:15.19.3 argument rules key on, and the one <see cref="OperandClass.ClassOfCategory"/>
    /// cannot answer twice over: Table 2 collapses pointer and program-pointer into ONE class, and class NUMERIC
    /// spans display digits and binary words. §2023:15.19.3 AR4 names the axis outright ("hexadecimal digits <b>of
    /// display or national usage</b>"); r5's NOTE ("distinct from simply requiring the string to be of class
    /// alphanumeric") cuts by representation, not class — a numeric or edited DISPLAY item holds alphanumeric
    /// characters and qualifies, a COMP item's storage is not characters at all and does not; r7's exclusion
    /// list is six usages. §2023:15.12.3 AR1 (BASECONVERT argument-1, display-or-national) rides the same axis. A literal
    /// answers the usage its category implies (§2023:8.3.3.5 / §2023:8.3.3.2 — an N"…" literal is national characters, any other
    /// string literal display characters), as does an ALL literal of a national literal and a nested intrinsic's STRING result; null = no statically
    /// fixed representation (a group, a figurative, an ALL literal of another class, a numeric value) — every caller reads null
    /// as "leave it to the runtime value screen".</summary>
    public static Usage? StaticUsageOf(BoundOperand op) => op switch
    {
        // ⛔ OperandPic, NOT `IsGroup: false` + raw Pic (D20's ONE category/usage reader). §2023:13.18.29.4 GR1b/GR2b make a bit / national GROUP "an elementary data item of usage
        // bit" / "of usage national", so it HAS a static representation and the keyword-keyed screens must see
        // it. Measured before the change: `FUNCTION CONVERT(<PIC 1(8) USAGE BIT leaf> ANUM NAT)` was correctly
        // rejected COBOL1514 by §2023:15.19.3 AR5, while the byte-identical GROUP-USAGE BIT group was ADMITTED —
        // one rule, one usage, two verdicts, because the group's raw `Pic` is null. An ordinary ALPHANUMERIC
        // group still answers null (OperandPic is null for it), which is the "leave it to the runtime value
        // screen" answer this contract documents.
        // ⚠ DELIBERATELY NOT ItemCategory.UsageOf, which answers the OTHER usage question:
        // that reader gives an alphanumeric group §2023:8.5.2.1's "treated as though it had a usage
        // of display" because the rules it serves — §2023:14.9.18.3 SR6, §2023:8.4.3.3.4 GR6 — ask what usage the item
        // HAS. This one asks whether the argument has a statically fixed REPRESENTATION the §2023:15.19.3 keyword
        // screens may key on, and a group's storage is its leaves', not a character string of its own. The two
        // answers differ for exactly one shape and the divergence is stated here so neither is mistaken for a
        // duplicate of the other.
        BoundFieldOperand { Place.Item.OperandPic: { } pic } => pic.Usage,
        // ⛔ A PARENTHESIZED CLASS-BOOLEAN ITEM, `(BB)`, IS THE BOUND BOOLEAN OPERAND OF §2023:8.8.2 ("a boolean expression enclosed in
        // parentheses"), NOT THE FIELD OPERAND (IntrinsicBinder.OperandOfWritten), yet it holds the
        // item's own bits or characters: it answers the item's usage, so the usage screens (CONCAT §2023:15.18.3 AR2, BASECONVERT
        // §2023:15.12.3 AR1, CONVERT §2023:15.19.3 AR5/r6) refuse `(BT)` as they refuse `BT`. A compound boolean
        // expression (`BB B-AND BC`) is usage display, as a boolean literal is (docs/CONFORMANCE.md D-B3).
        BoundBoolOperand { Expr: BoundBoolRef { Place.Item.OperandPic: { } pic } } => pic.Usage,
        BoundBoolOperand => Usage.Display,
        BoundStringLiteral { Category: PicCategory.National } or BoundAllLiteral { Category: PicCategory.National } => Usage.National,
        BoundStringLiteral => Usage.Display,
        // An ADDRESS-IDENTIFIER "creates a unique data item of class pointer" of category data-pointer
        // (§2023:8.4.3.11.4 GR1), program-pointer (§2023:8.4.3.13.4 GR1) or function-pointer (§2023:8.4.3.12.4 GR1) — the items USAGE
        // POINTER / PROGRAM-POINTER / FUNCTION-POINTER
        // describe — so the §2023:15.19.3 AR7 and §2023:15.12.3 AR1 screens refuse it as they refuse those items. It answered
        // null ("leave it to the runtime"), and `CONVERT(ADDRESS OF X ANY ANUM HEX)` / `BASECONVERT(ADDRESS OF X
        // 16 10)` compiled and aborted in a NotImplemented render (train 1021 review C-2).
        BoundAddressOperand a => a.Usage,
        // §2023:15.2 items 1-3 (GR-15.2-2): "Boolean functions … have an implicit usage bit." A
        // Display answer would let a boolean FUNCTION pass CONCAT's §2023:15.18.3 AR2 usage screen as a display argument, though
        // §2023:15.18.1's own result table enumerates only display and national boolean rows — usage bit satisfies neither of
        // r2's families, so the screen rejects it. A numeric result answers null here (a VALUE, not a stored character
        // string): §2023:15.2 states no usage for it. The usage-by-type table is the ONE IntrinsicSig.ImplicitUsageOf.
        // An INDEX function (§2023:15.2 GR6) is an index data item (§2023:8.5.2.8), whose usage is index: the screens refuse
        // `BASECONVERT(MAX(IX1 IX2) 16 10)` and `CONVERT(MAX(IX1 IX2) ANY ANUM HEX)` as they refuse IX1. Asked before the category,
        // which folds index into numeric.
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultType: IntrinsicType.Index } } => Usage.Index,
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } => IntrinsicSig.ImplicitUsageOf(ic.ResultCategory),
        // ⛔ A COUNTER REGISTER IS AN ITEM WITH A USAGE LINAGE-COUNTER's description is a DISPLAY
        // integer item and LINE-/PAGE-COUNTER's an unsigned 32-bit BINARY one (AlgebraicRanges.CounterRegisterUsage, the ONE
        // statement of the registers' description, which STRING / UNSTRING and the relation already screen by). Answering null
        // let CONCAT (§2023:15.18.3 AR2, r3) and BASECONVERT (§2023:15.12.3 AR1) fail open on a register that has no display or national image.
        BoundComputedOperand { Expr: var register } when AlgebraicRanges.CounterRegisterUsage(register) is { } registerUsage => registerUsage,
        _ => null,
    };

    /// <summary>The §2023:15.2 result category of a FUNCTION-IDENTIFIER operand (§2023:8.4.3.1.2 Format 1), or
    /// <see langword="null"/> when the operand is not one. A function reaches a verb binder in three shapes — the
    /// runtime call (<see cref="BoundIntrinsicCall"/>), an arithmetic tree it was lowered to (FUNCTION LENGTH of a
    /// variable-length group, <see cref="BoundComputedOperand.FunctionValue"/>) and a literal it was FOLDED to at bind
    /// (FUNCTION LENGTH of a fixed item, <see cref="BoundNumericLiteral.FunctionValue"/>) — and only the first carries
    /// its type, so the other two answer numeric, the only category the folds and the lowering produce.</summary>
    public static PicCategory? FunctionIdentifierCategory(BoundOperand op) => op switch
    {
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } => ic.ResultCategory,
        BoundComputedOperand { FunctionValue: true } or BoundNumericLiteral { FunctionValue: true } => PicCategory.Numeric,
        _ => null,
    };

    /// <summary>⛔ ISO §2023:15.2 AS THE ANSWER TO "DESCRIBED IMPLICITLY OR EXPLICITLY AS USAGE DISPLAY OR NATIONAL" FOR A
    /// FUNCTION-IDENTIFIER, the function twin of <see cref="ItemCategory.IsDisplayOrNationalUsage"/>:
    /// true when <paramref name="op"/> is a function-identifier whose result is NOT of usage display or national —
    /// a numeric or integer function (§2023:15.2 4), 5): no usage stated), an index function (6)) or a boolean one
    /// (2): usage bit). <paramref name="category"/> is the result category. STRING SR1 and INSPECT SR2 ask this
    /// beside the data-item predicate, so a rule that refuses a COMP item refuses the function that has no better
    /// description; the folded LENGTH literal is a function-identifier, never "a numeric literal" (§2023:8.4.3.2.1: it
    /// "references the unique data item that results from the evaluation of a function").</summary>
    public static bool FunctionIsNotDisplayOrNational(BoundOperand op, out PicCategory category)
    {
        category = default;
        if (FunctionIdentifierCategory(op) is not { } result) return false;
        category = result;
        return IntrinsicSig.ImplicitUsageOf(result) is not (Usage.Display or Usage.National);
    }

    /// <summary>The words that say WHY a function-identifier of <paramref name="category"/> is not usage display or
    /// national — the one spelling STRING and INSPECT put in their diagnostic, citing the function-type rule of
    /// <paramref name="edition"/>: §2002:15.1 GR2, GR4, GR5 and GR6; §2014:15.2 GR2, GR4, GR5 and GR6; §2023:15.2 GR2, GR4, GR5 and GR6. COBOL-85
    /// defines no intrinsic function (§1985 has no function-type rule), so its reason carries no citation.</summary>
    public static string FunctionUsageReason(PicCategory category, EditionInfo edition) => category == PicCategory.Boolean
        ? edition.Cite("a boolean function, which has no usage description in COBOL-85",
            "a boolean function, which §2023:15.2 GR2 gives the implicit usage bit",
            "a boolean function, which §2002:15.1 GR2 gives the implicit usage bit",
            "a boolean function, which §2014:15.2 GR2 gives the implicit usage bit")
        : edition.Cite("a numeric, integer or index function, which has no usage description in COBOL-85",
            "a numeric, integer or index function, to which §2023:15.2 GR4, GR5 and GR6 give no usage",
            "a numeric, integer or index function, to which §2002:15.1 GR4, GR5 and GR6 give no usage",
            "a numeric, integer or index function, to which §2014:15.2 GR4, GR5 and GR6 give no usage");
}
