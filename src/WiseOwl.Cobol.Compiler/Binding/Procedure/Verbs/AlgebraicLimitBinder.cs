// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>HIGHEST-ALGEBRAIC, LOWEST-ALGEBRAIC and SMALLEST-ALGEBRAIC (§2023:15.43, §2023:15.58, §2023:15.83): the value is known from the
/// description of argument-1, so the call binds to a literal.</summary>
internal sealed class AlgebraicLimitBinder(BinderContext ctx)
{
    /// <summary>SMALLEST/HIGHEST/LOWEST-ALGEBRAIC (§2023:15.83 / §2023:15.43 / §2023:15.58) — a compile-time PICTURE fold, like
    /// LENGTH. Argument-1 must be a category-numeric DATA ITEM (SMALLEST §2023:15.83.3 AR1) or numeric/numeric-edited
    /// DATA ITEM (HIGHEST/LOWEST §2023:15.43.3/§2023:15.58.3 AR1) — never a literal, expression, group, ref-mod, or function.
    /// SMALLEST = 10^(−scale) (the smallest positive increment, r2). HIGHEST/LOWEST = the greatest/lowest value the
    /// PICTURE represents: all-nines (10^Digits−1) for a DigitCount item, the two's-complement container range for a
    /// BinaryCapacity item (COMP-5 / BINARY-CHAR family), the mask capacity for a numeric-edited item; LOWEST is the
    /// negated magnitude for a sign-representable item, else 0 (Annex D.32). The value returns as a numeric literal
    /// at the correct scale (BoundNumLiteral — the LENGTH-fold precedent).</summary>
    internal BoundExpr BindAlgebraicFold(IntrinsicSig sig, List<BoundOperand> args)
    {
        using var _ = ctx.Edition.On(args[0]);
        if (IntrinsicCallTail.IsRefusedOperand(args[0])) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument-1");
        // §2023:8.5.2.12 items 3/4/5 make the LINAGE-/LINE-/PAGE-COUNTER registers category-numeric DATA ITEMS, so
        // §2023:15.43.3/§2023:15.58.3/§2023:15.83.3 AR1 ADMITS them. Their
        // extremes are AlgebraicRanges.OfCounterRegister's — the ONE statement of the registers' capacity, which
        // the §2023:8.8.4.4.4 class conditions read too.
        if (args[0] is BoundComputedOperand { CounterRegisterValue: true, Expr: var register } && AlgebraicRanges.OfCounterRegister(register) is { } counter)
            return CounterRegisterFold(sig, counter);
        if (args[0] is not BoundFieldOperand f || f.Place is RefModPlace || f.Place.Item.IsGroup
            || f.Place.Item.Pic is not { } pic)
            return AlgebraicArgError(sig);
        // r1 admits "a data item … and shall not be an integer function or numeric function" — an exclusion
        // that must be WRITTEN because §2023:8.5.2.12 items 6/7 make functions category numeric too. A USER-DEFINED
        // function's result binds to a synthesized caller temp that wears BoundFieldOperand exactly like
        // declared data, so `FUNCTION HIGHEST-ALGEBRAIC(FUNCTION MY-FN)` would fold a constant from the TEMP's
        // PICTURE. The temp flag is the positive is-a-declared-item test — placed
        // HERE, not in OperandOf: every other verb legitimately needs the temp→operand mapping.
        if (f.Place.Item.IsCompilerTemp)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name}: argument-1 is a FUNCTION RESULT, and "
                + $"{AlgebraicRule(sig, 1)} admits a data item and \"shall not be an integer function or numeric "
                + "function\" — name the data item whose description defines the range instead");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} function argument");
        }
        // §2023:15.83.3 AR1: SMALLEST admits ONLY category numeric; HIGHEST/LOWEST also admit numeric-edited.
        bool edited = pic.Category is PicCategory.NumericEdited;
        if (pic.Category is not PicCategory.Numeric && !(edited && sig.Id != IntrinsicFunction.SmallestAlgebraic))
            return AlgebraicArgError(sig);
        if (pic.Usage is Usage.Index)   // class index — not category numeric (§2023:13.18.60)
            return AlgebraicArgError(sig);

        // Float usage — ALL THREE functions share one mode-aware path —
        // the r2/r3 usage bars, the §15.x.4 r1 IN-ARITHMETIC-RANGE screen, then the per-function fold. Under
        // NATIVE arithmetic nothing bars any float (§2023:8.5.2.12 GR2 makes every float usage category
        // numeric); §2023:15.43.4 RV2 / §2023:15.58.4 RV2 define HIGHEST/LOWEST as the greatest finite magnitude
        // representable in argument-1 (negated for LOWEST — every float usage is signed), §2023:15.83.4 RV2
        // SMALLEST as the smallest. Rule 2 bars only the §2023:3.166 STANDARD BINARY usages, not COMP-1/COMP-2 under
        // STANDARD-DECIMAL, and the r4 native latitude cannot license refusing a float under the STANDARD modes
        // (A.1 item 180's documented restriction is "none beyond rules 2 and 3", CONFORMANCE.md).
        if (pic.IsFloat)
        {
            // The two families through the ONE place they are written down (UsageFamilies, PicInfo.cs) — §2023:3.166
            // and §2023:3.167 name them as terms and several rules key on those exact sets, so a second spelling here
            // is a set that can silently disagree when a member is added.
            bool stdBinaryUsage = UsageFamilies.IsStandardBinaryFloat(pic.Usage);
            bool stdDecimalUsage = UsageFamilies.IsStandardDecimalFloat(pic.Usage);
            // §2014:15.39.2 AR2 and §2014:15.54.2 AR2: "If standard arithmetic is in effect, argument-1 shall not be a data item whose data
            // description entry specifies FLOAT-BINARY-32, FLOAT-BINARY-64, FLOAT-BINARY-128, FLOAT-DECIMAL-16, or FLOAT-DECIMAL-34." The rule is
            // COBOL-2014's alone: those usages arrive with it, and COBOL-2023 has neither the rule nor ARITHMETIC IS STANDARD.
            if (ctx.ArithmeticIsStandard && ctx.Edition.Edition.AlgebraicLimitsBarStandardFloats && (stdBinaryUsage || stdDecimalUsage))
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name}: under ARITHMETIC IS STANDARD argument-1 shall not be "
                    + "a data item whose data description entry specifies FLOAT-BINARY-32, FLOAT-BINARY-64, FLOAT-BINARY-128, FLOAT-DECIMAL-16 or "
                    + $"FLOAT-DECIMAL-34 (ISO {(sig.Id == IntrinsicFunction.HighestAlgebraic ? "§2014:15.39.2 AR2" : "§2014:15.54.2 AR2")})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} float argument");
            }
            if (ctx.Options.Arithmetic == ArithmeticMode.StandardDecimal && stdBinaryUsage)
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name}: under STANDARD-DECIMAL arithmetic "
                    + "argument-1 shall not specify a standard binary floating-point usage "
                    + $"({AlgebraicRule(sig, 2)})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} float argument");
            }
            if (ctx.Options.Arithmetic == ArithmeticMode.StandardBinary && stdDecimalUsage)
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name}: under STANDARD-BINARY arithmetic "
                    + "argument-1 shall not specify a standard decimal floating-point usage "
                    + $"({AlgebraicRule(sig, 3)})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} float argument");
            }
            // SMALLEST — §2023:15.83.1/§2023:15.83.4 RV2: the smallest algebraic difference between two values the item
            // can represent = the CARRIER's smallest positive (subnormal) value — a property of the FORMAT,
            // like 10^(−scale) for fixed-point (not an "exponent-dependent" increment: that confuses ULP-of-a-value with the format
            // minimum, and r4's implementor latitude covers only NATIVE arithmetic).
            // The constants themselves are AlgebraicRanges' — SET format 15 needs the same
            // three values and a second table would be the same rule written twice.
            return FoldFrom(sig, pic, AlgebraicRanges.Of(pic));
        }

        // (SMALLEST needs no early return of its own: §2023:15.83.3 AR1 admits category numeric ONLY, so the
        // float-edited screen below cannot fire for it, and its 10^(−scale) increment is one of the three
        // extremes AlgebraicRanges computes.)
        // A FLOATING-POINT numeric-edited argument-1 (D21; §2023:15.43.4 RV1-r2 / §2023:15.58.4 RV1-r2): the extreme is the
        // all-nines significand at the maximum exponent (LOWEST = 0 for an unsigned mask, as the standard's own
        // fixed-point NOTE table shows for `$**,**9.99`); FoldFrom screens it by r1.
        return FoldFrom(sig, pic, AlgebraicRanges.Of(pic));
    }

    /// <summary>⛔ RV1 OF THE ALGEBRAIC FUNCTIONS, a condition on the entry that describes argument-1: the extreme value of the
    /// description that the intermediate data item of the mode in effect cannot hold (<see cref="ArithmeticModes.IntermediateExtremes"/>),
    /// or null when the entry conforms. Each function names the values it asks of: HIGHEST-ALGEBRAIC "the positive value farthest from
    /// zero" of a floating-point numeric-edited item (§2023:15.43.4 RV1), LOWEST-ALGEBRAIC the negative one of a signed such item
    /// (§2023:15.58.4 RV1: the lowest value of an unsigned one is zero), SMALLEST-ALGEBRAIC "any value" of a floating-point numeric item
    /// (§2023:15.83.4 RV1). The rule is COBOL-2014's: COBOL-2002 has no IN-ARITHMETIC-RANGE test
    /// (<c>DialectBehavior.AlgebraicArgumentInArithmeticRange</c>).</summary>
    private string? AlgebraicEntryOutOfRange(IntrinsicSig sig, PicInfo pic, AlgebraicRange range)
    {
        if (!DialectBehaviors.IsActive(DialectBehavior.AlgebraicArgumentInArithmeticRange, ctx.Edition.Edition.Year)) return null;
        var (farthest, nearest) = ArithmeticModes.IntermediateExtremes(ctx.Options.Arithmetic);
        string? asked = sig.Id switch
        {
            IntrinsicFunction.HighestAlgebraic when pic.IsFloatEdited => range.Farthest,
            IntrinsicFunction.LowestAlgebraic when pic.IsFloatEdited => range.FarthestNegative,
            IntrinsicFunction.SmallestAlgebraic when pic.IsFloat => range.Farthest,
            _ => null,
        };
        if (asked is not null && AlgebraicRanges.CompareMagnitude(asked, farthest) > 0) return asked;
        return sig.Id == IntrinsicFunction.SmallestAlgebraic && pic.IsFloat && range.Nearest is { } near
            && AlgebraicRanges.CompareMagnitude(near, nearest) < 0 ? near : null;
    }

    /// <summary>Pick the §2023:15.43.4 / §2023:15.58.4 / §2023:15.83.4 RV2 value this FUNCTION names out of the description's
    /// extremes, which <see cref="AlgebraicRanges"/> computes for BOTH surfaces the standard gives them (this and
    /// §2023:14.9.39 SET format 15 — Annex D.32 states the equivalence). The three r2s differ only in
    /// WHICH extreme they name, and that difference is this method.</summary>
    private BoundExpr FoldFrom(IntrinsicSig sig, PicInfo pic, AlgebraicRange? range)
    {
        if (range is not { } r) return AlgebraicArgError(sig);   // no numeric capacity — screened above, belt and braces
        if (AlgebraicEntryOutOfRange(sig, pic, r) is { } beyond)
        {
            ctx.Edition.Error(DiagnosticCatalog.AlgebraicFloatEditedRange, $"FUNCTION {sig.Name}: argument-1's "
                + (pic.IsFloatEdited ? $"picture {pic.EditMask}" : "usage") + $" describes the value {beyond}, outside the "
                + $"{ArithmeticModes.IntermediateName(ctx.Options.Arithmetic)} intermediate's range — the entry shall be such that it passes "
                + $"an IN-ARITHMETIC-RANGE test ({AlgebraicRangeRule(sig)}; "
                + $"{ctx.Edition.Edition.CiteFrom2014("§2014:8.8.4.1.3.3 GR3l", "§2023:8.8.4.4.4 GR3l")})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} floating-point argument");
        }
        // A BINARY float usage's extreme is a carrier value the text only images (BoundNumLiteral.Carrier): §2023:15.43.4 RV2's "represented in argument-1" is that exact binary32/binary64 value.
        var carrier = AlgebraicRanges.BinaryCarrierOf(pic);
        switch (sig.Id)
        {
            case IntrinsicFunction.HighestAlgebraic:
                return new BoundNumLiteral(r.Farthest, carrier);
            case IntrinsicFunction.SmallestAlgebraic:
                // §2023:15.83.3 AR1 admits category numeric ONLY, so the edited descriptions whose Nearest is
                // deliberately unmodelled are already refused above; this arm never sees one.
                return r.Nearest is { } n ? new BoundNumLiteral(n, carrier) : AlgebraicArgError(sig);
            case IntrinsicFunction.LowestAlgebraic:
                // LOWEST: sign-representable → −magnitude; else zero AT THE ITEM'S SCALE (§2023:15.58.4 / Annex D.32).
                // Routed through the range's own Zero rather than a bare "0" literal so the folded text carries
                // the scale (a 9V99 item's lowest value is "0.00", not "0"), matching the runtime rule and
                // keeping the literal's precision for any arithmetic it feeds.
                return new BoundNumLiteral(r.FarthestNegative ?? r.Zero, carrier);
            default:
                throw NotAlgebraic(sig);
        }
    }

    /// <summary>The HIGHEST/LOWEST/SMALLEST fold for a counter register, read off the register's
    /// <see cref="AlgebraicRange"/>: the registers are UNSIGNED integers (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1), so
    /// LOWEST is its zero (0) and SMALLEST its nearest nonzero value (1, scale 0); HIGHEST is its capacity.</summary>
    private static BoundExpr CounterRegisterFold(IntrinsicSig sig, AlgebraicRange counter) => sig.Id switch
    {
        IntrinsicFunction.SmallestAlgebraic => new BoundNumLiteral(counter.Nearest!),
        IntrinsicFunction.LowestAlgebraic => new BoundNumLiteral(counter.Zero),
        IntrinsicFunction.HighestAlgebraic => new BoundNumLiteral(counter.Farthest),
        _ => throw NotAlgebraic(sig),
    };

    private BoundExpr AlgebraicArgError(IntrinsicSig sig)
    {
        string cat = sig.Id == IntrinsicFunction.SmallestAlgebraic ? "category numeric" : "category numeric or numeric-edited";
        ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name} argument-1 shall be a {cat} DATA ITEM — not a "
            + "literal, an arithmetic expression, a group item, a reference-modified item, an index, or another "
            + $"function ({AlgebraicRule(sig, 1)})");
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
    }

    /// <summary>Argument rule <paramref name="rule"/> (1 to 3) of HIGHEST-ALGEBRAIC (§2023:15.43.3), LOWEST-ALGEBRAIC (§2023:15.58.3) or
    /// SMALLEST-ALGEBRAIC (§2023:15.83.3), as the edition in force numbers it: the one spelling of the three (COBOL1516's sites wrote it
    /// three times).</summary>
    private string AlgebraicRule(IntrinsicSig sig, int rule) => IntrinsicCitations.Rule(ctx.Edition.Edition, (sig.Id, rule) switch
    {
        (IntrinsicFunction.SmallestAlgebraic, 1) => "§2023:15.83.3 AR1",
        (IntrinsicFunction.SmallestAlgebraic, 2) => "§2023:15.83.3 AR2",
        (IntrinsicFunction.SmallestAlgebraic, 3) => "§2023:15.83.3 AR3",
        (IntrinsicFunction.HighestAlgebraic, 1) => "§2023:15.43.3 AR1",
        (IntrinsicFunction.HighestAlgebraic, 2) => "§2023:15.43.3 AR2",
        (IntrinsicFunction.HighestAlgebraic, 3) => "§2023:15.43.3 AR3",
        (IntrinsicFunction.LowestAlgebraic, 1) => "§2023:15.58.3 AR1",
        (IntrinsicFunction.LowestAlgebraic, 2) => "§2023:15.58.3 AR2",
        (IntrinsicFunction.LowestAlgebraic, 3) => "§2023:15.58.3 AR3",
        _ => throw NotAlgebraic(sig),
    });

    /// <summary>The returned-value rule 1 of the same three functions (the IN-ARITHMETIC-RANGE test, §2023:15.43.4, §2023:15.58.4, §2023:15.83.4).</summary>
    private string AlgebraicRangeRule(IntrinsicSig sig) => IntrinsicCitations.Rule(ctx.Edition.Edition, sig.Id switch
    {
        IntrinsicFunction.SmallestAlgebraic => "§2023:15.83.4 RV1",
        IntrinsicFunction.HighestAlgebraic => "§2023:15.43.4 RV1",
        IntrinsicFunction.LowestAlgebraic => "§2023:15.58.4 RV1",
        _ => throw NotAlgebraic(sig),
    });

    private static UnreachableException NotAlgebraic(IntrinsicSig sig) => new($"FUNCTION {sig.Name} is not of the ALGEBRAIC family");
}
