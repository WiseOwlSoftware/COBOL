// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// Renders the class condition (ISO §2023:8.8.4.4): the standard class tests over an item's storage, the floating-point
/// class tests, FARTHEST-FROM-ZERO / NEAREST-TO-ZERO and IN ARITHMETIC RANGE, and their computed forms over an
/// arithmetic operand. One of the two parts <see cref="ConditionRenderer"/> composes (DESIGN-architecture-review §8.3,
/// kb/Work PB2330); the visitor dispatch stays there.
/// </summary>
internal sealed class ClassConditionRenderer(NumericRenderer num, EmitContext ctx, ConditionRenderer cond)
{

    /// <summary>A class condition (ISO §2023:8.8.4.4). A typed-numeric operand IS NUMERIC folds to <c>true</c> ONLY
    /// when its storage is the native long/Int128 (it can only hold digits — DESIGN §6.6); a numeric item
    /// whose storage is a CHARACTER window (a REDEFINES view, or a whole-group-aliased StoreAsImage leaf) can hold
    /// arbitrary characters and tests its image at run time — sign-aware for a signed zoned item (§2023:8.8.4.4.4 GR3n.1)a,
    /// NC174A CLASS-TEST-GF-8/10: S9(18) REDEFINES X(18) holding letters is NOT numeric).
    /// <para>⛔ A WINDOWED numeric leaf tests through <c>CobolNum.IsNumericImage</c> over its RAW WINDOW — the ONE
    /// §2023:8.8.4.4.4 GR3 n)1 predicate, which §2023:14.6.13.2 GR2's checked sending read also calls, because the standard
    /// defines rule 2's test BY REFERENCE to this one ("would evaluate to false in a numeric class condition").
    /// Writing that rule twice is how the two answers drift, so it is written once (kb/Work PB230).</para>
    /// <para>THE RAW WINDOW IS THE POINT, and it is what the previous form could not reach: <c>arg</c> is
    /// <c>OperandText.AsString</c>, which for a NON-ZONED window DECODES the bytes and re-renders them as a
    /// DISPLAY image — so <c>IsNumeric(arg)</c> was asking whether a reformatted image is all digits, which it
    /// always is. A packed window with a non-decimal nibble, and a binary window whose value exceeds its
    /// PICTURE's range, were both reported NUMERIC; GR3 n)1.c asks instead for "a valid representation for the
    /// usage" and "the numeric value is within the range of values implied by the PICTURE clause", and only the
    /// undecoded bytes can answer either. The ZONED case is unchanged in behaviour: there the window IS its text,
    /// and the predicate delegates straight back to the same two <c>CobolClass</c> helpers this arm used to
    /// spell inline — so the sign-aware answer NC174A pins is the same code it always was.</para>
    /// <para>⛔ WHICH of GR3 n)'s two tests applies is decided by the OPERAND's category, read through THE ONE
    /// operand-category reader (<see cref="StringCategoryOf"/>), never by the ITEM's picture and never by a
    /// place-kind exclusion (kb/Work PB823). §2023:8.4.3.3.4 GR6c makes a reference-modified numeric item "class and
    /// category alphanumeric" (national when its usage is national) and <c>RefModPlace.Category</c> is where that
    /// rewrite lives, so <c>S (1:4)</c> over <c>PIC S9(4)</c> reaches n) 2.'s all-digits test and the over-punched
    /// image "123M" is NOT numeric. The previous chain excluded the ref-mod shape from the WINDOWED arm only and
    /// then asked the ITEM's picture, so the slice fell into the typed-field fold (<c>true</c>) or, over a
    /// StoreAsImage base, a sign-admitting n) 1. test — both answers about the item, not the operand.</para></summary>
    internal string RenderClass(BoundClassCondition c)
    {
        // §2023:8.8.4.4.4 GR3n.1 versus n) 2. is a question about the OPERAND's category (kb/Work PB823): a
        // reference-modified slice answers alphanumeric / national here (§2023:8.4.3.3.4 GR6c), whatever its base
        // item is, and a bit / national group answers its as-if category (§2023:13.18.29.4 GR1b/GR2 b), never numeric.
        // ⛔ ASKED OF EVERY OPERAND SHAPE, NOT ONLY A DATA-ITEM REFERENCE (kb/Work PB1401 / PB1466): §2023:8.5.2.12 items
        // 3–7 make the three counter registers and every numeric / integer function category-numeric data items,
        // and they bind as COMPUTED operands. This renderer used to ask the category of a BoundFieldOperand only,
        // so a register was sent down the n) 2. string arm (a run-time NotImplemented) and FARTHEST-FROM-ZERO /
        // NEAREST-TO-ZERO / IN-ARITHMETIC-RANGE dereferenced a null field (a compiler crash), while
        // `FUNCTION NUMVAL("1.5") IS NUMERIC` applied n) 2.'s all-digits test to the text "1.5" and answered FALSE.
        bool numericCategory = ConditionRenderer.StringCategoryOf(c.Operand) is PicCategory.Numeric;
        if (numericCategory && c.Operand is BoundComputedOperand or BoundNumericLiteral { FunctionValue: true })
            return RenderComputedNumericClass(c.Operand, c.ClassKind, c.Negated);
        var fld = c.Operand as BoundFieldOperand;
        // Total over the operand kinds: a numeric-category operand is a data item or a computed one (above). No
        // other shape reaches identifier-1 with that category, and one that ever did is loud here, never a null
        // dereference in the arms below.
        if (numericCategory && fld is null)
            return EmitText.LoudValue("bool", $"numeric class condition over a '{c.Operand.GetType().Name}' operand");
        // A numeric OPERAND is a whole numeric data item. Its storage is either the native long/Int128, which can
        // only hold a valid value (the fold to true below), or a CHARACTER WINDOW (a REDEFINES view, a whole-
        // group-aliased StoreAsImage leaf), which is tested at run time by the ONE n) 1. predicate over the raw
        // window — its NumProfile carries the item's sign presentation and the compilation's --sign-encoding, so
        // no sign convention is re-spelled here.
        // ⛔ THE FOLD IS SOUND ONLY BECAUSE A NATIVE CARRIER IS NEVER WRITTEN BY A CHARACTER CHANNEL (kb/Work
        // PB1466): StorageFormPass.IsImagePromotable image-stores every DISPLAY, BINARY and PACKED leaf that a group
        // MOVE, a READ or a BY REFERENCE crossing reaches, so the only content a native leaf can hold is a value a
        // numeric store put there. It used to promote DISPLAY alone, and this fold answered TRUE over a packed field
        // READ with nibbles A–F. (A national-form numeric leaf is not yet promoted — the carriage question that
        // method records.)
        bool windowedNumeric = numericCategory && (fld!.Place is RedefViewPlace || fld.Place.Item.StoreAsImage);
        // §2023:14.6.13.2 dash-1 of rules 1, 2 AND 3: a sending item referenced in a CLASS condition is EXEMPT from
        // every one of them — the class test inspects the content precisely in order to CATEGORIZE it, so raising
        // on the very content it was asked to report would leave it unable to answer.
        string arg = OperandText.AsString(c.Operand, num, sending: SendingRef.ClassCondition);
        string numericTest = numericCategory
            // §2023:8.8.4.4.4 GR3n.1.b — "If the usage … is any standard floating-point usage, the condition is true
            // only if the content … represents a finite numeric value" (kb/Work PB225): a FLOAT-BINARY-64 holding
            // an infinity or a NaN is NOT numeric, so the typed-field fold below would answer it wrongly.
            ? IsStandardFloat(fld!) ? FloatTest(fld!, WiseOwl.Cobol.Runtime.FloatClassTest.Finite)
            : windowedNumeric
                ? RuntimeApi.NumIsNumericImage(PlaceRenderer.Read(fld!.Place), fld.Place.Item.ProfileName)
                : "true"
            // §2023:8.8.4.4.4 GR3n.2) — a NON-numeric-category operand (alphanumeric / edited / national, a ref-mod
            // slice included) is numeric iff its content "consists entirely of the characters 0, 1, 2, 3, …, 9",
            // with no operational sign admitted.
            : RuntimeApi.ClassIsNumeric(arg);
        // ALPHABETIC / -UPPER / -LOWER under a CHARACTER CLASSIFICATION (ISO §2023:8.8.4.4.4 GR3 b1/c1/d1 — the classification
        // locale's LC_CTYPE, resolved at the module's activation into __CLASSIFY; kb/Work PB64 T5); without one the
        // coded-character-set rule (b2/c2/d2 — the closed Latin set) stands, exactly as before.
        // WHICH of the two classifications (§2023:12.3.6.4 GR5 a)–e) alphanumeric, f)–j) national) is asked of the
        // ONE selector GR7 a)'s consumer, UPPER-CASE / LOWER-CASE, also calls (kb/Work PB760) — never a local test.
        string classify = ctx.Data.Configuration.Classification is not null ? ObjectComputerEmit.ClassificationArg(c.Operand) : "";
        string test = c.ClassKind switch
        {
            'N' => numericTest,
            'A' => RuntimeApi.ClassIsAlphabetic(arg, classify),
            'U' => RuntimeApi.ClassIsAlphabeticUpper(arg, classify),
            'L' => RuntimeApi.ClassIsAlphabeticLower(arg, classify),
            // §2023:8.8.4.4.4 GR3e — "If BOOLEAN is specified, the condition is true if the content of the data
            // item referenced by identifier-1 consists entirely of the boolean values '0' and '1'." No
            // classification argument: LC_CTYPE governs the three ALPHABETIC forms (GR3 b1/c1/d1) and names no
            // boolean category, and the boolean values are the two characters of the D-B1 substrate, not a
            // locale's letters. CobolClass.IsBoolean is that scan, with §2023:8.8.4.4.4 GR1's zero-length FALSE on
            // it — the same predicate §2023:14.6.13.2 GR1 reads through HasNonBooleanPosition, which is why the
            // two do not share an answer at zero length (kb/Work PB590).
            'B' => RuntimeApi.ClassIsBoolean(arg),
            // §2023:8.8.4.4.4 GR3 h)–k) — the four IEEE special-value tests, over a standard floating-point operand
            // (SR7 has screened every other usage out at bind). Decided on the carrier's raw bits (CobolFloatClass).
            ClassConditionModel.FloatInfinity => FloatTest(fld!, WiseOwl.Cobol.Runtime.FloatClassTest.Infinity),
            ClassConditionModel.FloatNotANumber => FloatTest(fld!, WiseOwl.Cobol.Runtime.FloatClassTest.NotANumber),
            ClassConditionModel.FloatNotANumberQuiet => FloatTest(fld!, WiseOwl.Cobol.Runtime.FloatClassTest.QuietNaN),
            ClassConditionModel.FloatNotANumberSignaling =>
                FloatTest(fld!, WiseOwl.Cobol.Runtime.FloatClassTest.SignalingNaN),
            // §2023:8.8.4.4.4 GR3 g) / m) / l) — the three numeric-content tests over a numeric-category operand (SR6).
            ClassConditionModel.FarthestFromZero or ClassConditionModel.NearestToZero =>
                RenderExtremeClass(fld!, c.ClassKind is ClassConditionModel.FarthestFromZero, numericTest),
            ClassConditionModel.InArithmeticRange => RenderInArithmeticRange(fld!, numericTest),
            _ => EmitText.LoudValue("bool", "class condition"),
        };
        return c.Negated ? $"!({test})" : $"({test})";
    }

    /// <summary>Is the operand described with a STANDARD floating-point usage (§2023:3.166 / §2023:3.167 — the
    /// FLOAT-BINARY and FLOAT-DECIMAL families, read from the ONE place they are written down).</summary>
    private static bool IsStandardFloat(BoundFieldOperand f) =>
        f.Place.Item.OperandPic is { } p && UsageFamilies.IsStandardFloat(p.Usage);

    /// <summary>One floating-point class question over the operand's OWN carrier: its typed <c>float</c>/<c>double</c>
    /// field, or — for a float stored as its IEEE window (a REDEFINES view, a whole-group-aliased leaf) — the
    /// window's raw bits. Never a decoded or widened value (see <c>CobolFloatClass</c>).</summary>
    private static string FloatTest(BoundFieldOperand f, WiseOwl.Cobol.Runtime.FloatClassTest test) =>
        f.Place is RedefViewPlace || f.Place.Item.StoreAsImage
            ? RuntimeApi.FloatClassImage(PlaceRenderer.Read(f.Place), f.Place.Item.ProfileName, test)
            : RuntimeApi.FloatClass(PlaceRenderer.Read(f.Place), test);

    /// <summary>ISO §2023:8.8.4.4.4 GR3g FARTHEST-FROM-ZERO — "the numeric value farthest from zero that may be
    /// contained in that data item, whether that value is positive or negative" — and m) NEAREST-TO-ZERO, "the
    /// nonzero numeric value nearest to zero that may be contained in that data item, whether that value is positive
    /// or negative" (kb/Work PB225).
    /// <para>⛔ THE EXTREMES ARE <see cref="AlgebraicRanges"/>'s, NOT A THIRD COPY. The same quantity already has
    /// two surfaces — the §2023:15.43/§2023:15.83 HIGHEST-/SMALLEST-ALGEBRAIC intrinsics and SET Format 15's
    /// FARTHEST-FROM-ZERO / NEAREST-TO-ZERO (§2023:14.9.39.4 GR32a/GR36 a), which Annex D.32 equates) — and the class
    /// condition is the third question about the one value, so a SET CONTENT OF X TO FARTHEST-FROM-ZERO followed by
    /// IF X IS FARTHEST-FROM-ZERO is TRUE by construction. A float carrier is asked on its own bits instead
    /// (<see cref="WiseOwl.Cobol.Runtime.CobolFloatClass"/>), which are the same extremes AlgebraicRanges states for it.</para>
    /// <para>⚠ DETERMINATION: "whether that value is positive or negative" is read as EITHER direction's extreme
    /// — the positive one and, when the item can hold a sign, the negative one — not only the single value of
    /// greatest magnitude. The readings differ only for a two's-complement container (DOC-A.1-208 / §2023:13.18.60.4 GR12: PIC S9(4)
    /// COMP-5 spans −32768..32767), and the either-direction reading is the one that keeps SET CONTENT … TO
    /// FARTHEST-FROM-ZERO SIGN POSITIVE (GR32 a)'s value "in the direction the SIGN phrase selects") answering TRUE
    /// here.</para>
    /// <para>Each extreme is compared through the ONE relation-condition renderer — an algebraic comparison
    /// (§2023:8.8.4.2.4), so a scaled, P-scaled or binary-capacity item needs no arithmetic of its own here — and it
    /// is guarded by the operand's own NUMERIC test, because a windowed item holding non-numeric bytes has no numeric
    /// content to be an extreme.</para></summary>
    private string RenderExtremeClass(BoundFieldOperand f, bool farthest, string numericTest)
    {
        var pic = f.Place.Item.OperandPic!;
        if (pic.IsFloat)
            return FloatTest(f, farthest ? WiseOwl.Cobol.Runtime.FloatClassTest.FarthestFromZero
                                              : WiseOwl.Cobol.Runtime.FloatClassTest.NearestToZero);
        if (AlgebraicRanges.Of(pic) is not { } range)
            return EmitText.LoudValue("bool", $"{(farthest ? "FARTHEST-FROM-ZERO" : "NEAREST-TO-ZERO")} over a description with no numeric capacity");
        // The negative extreme exists only where the description can hold a sign (AlgebraicRange.FarthestNegative
        // null otherwise) — and it is NOT always the mirror of the positive one (a two's-complement container).
        string?[] values = farthest
            ? [range.Farthest, range.FarthestNegative]
            : [range.Nearest, range.FarthestNegative is null ? null : "-" + range.Nearest];
        string equal = string.Join(" || ", values.OfType<string>().Select(v =>
            cond.RenderRelational(new BoundRelational(f, RelationalOperator.Equal, new BoundNumericLiteral(v)))));
        return numericTest == "true" ? $"({equal})" : $"({numericTest} && ({equal}))";
    }

    /// <summary>ISO §2023:8.8.4.4.4 GR3l IN-ARITHMETIC-RANGE — "the numeric content of the data item referenced by
    /// identifier-1 is neither farther from zero nor closer to zero than is permitted for the form of an intermediate
    /// data item appropriate to the mode of arithmetic in effect" (kb/Work PB225).
    /// <para>The mode's intermediate extremes are <see cref="ArithmeticModes.IntermediateExtremes"/> — the table
    /// SET Format 15's IN-ARITHMETIC-RANGE phrase (§2023:14.9.39.4 GR32b/GR36 b)) already clamps against — and the
    /// item's own are <see cref="AlgebraicRanges"/>'s. Where the item's whole range lies inside the intermediate's
    /// (compared EXACTLY, as scaled decimal text), every numeric value the item can hold is in range, and the rule
    /// reduces to "the content IS a numeric value": finite for a float carrier (zero is permitted — the
    /// intermediate holds zero exactly, so "closer to zero than is permitted" cannot be zero itself), the operand's
    /// own NUMERIC test for a fixed-point one. That containment holds for every description this compiler can
    /// declare under every mode it accepts — binary64 is the widest carrier and its extremes ARE the native
    /// intermediate's — which is the same measurement SetContentBinder.ClampToArithmeticRange records. A description
    /// that ever escapes it is rendered LOUD here rather than guessed at, so the day a wider carrier lands this arm
    /// says so instead of answering.</para></summary>
    private string RenderInArithmeticRange(BoundFieldOperand f, string numericTest)
    {
        var pic = f.Place.Item.OperandPic!;
        if (AlgebraicRanges.Of(pic) is not { } range)
            return EmitText.LoudValue("bool", "IN-ARITHMETIC-RANGE over a description with no numeric capacity");
        var (modeFarthest, modeNearest) = ArithmeticModes.IntermediateExtremes(ctx.CurrentOptions.Arithmetic);
        bool contained = AlgebraicRanges.CompareMagnitude(range.Farthest, modeFarthest) <= 0
            && (range.FarthestNegative is null || AlgebraicRanges.CompareMagnitude(range.FarthestNegative, modeFarthest) <= 0)
            && (range.Nearest is null || AlgebraicRanges.CompareMagnitude(range.Nearest, modeNearest) >= 0);
        if (!contained)
            return EmitText.LoudValue("bool", "IN-ARITHMETIC-RANGE over a description wider than the intermediate data item");
        return pic.IsFloat ? FloatTest(f, WiseOwl.Cobol.Runtime.FloatClassTest.Finite) : numericTest;
    }

    /// <summary>The numeric class conditions over a COMPUTED category-numeric operand — a LINAGE-COUNTER,
    /// LINE-COUNTER or PAGE-COUNTER register, or a numeric / integer function-identifier (ISO §2023:8.5.2.12 items 3–7;
    /// kb/Work PB1401, PB1466). Such an operand has a VALUE and no storage, so every question is asked of the value,
    /// and of that value ONCE — the runtime helpers take it as one argument, so a function with an effect (RANDOM's
    /// seed, an EC-ARGUMENT-FUNCTION raise) runs exactly as often as it is written, which a pair of relation
    /// conditions over the operand would not guarantee.
    /// <list type="bullet">
    /// <item>A binary64 value (the float function family, DOC-A.1-92) is asked on its own bits by
    /// <c>CobolFloatClass</c>, as a float data item is: NUMERIC is §2023:8.8.4.4.4 GR3n) 1.'s "valid representation" (a
    /// finite value), FARTHEST-FROM-ZERO / NEAREST-TO-ZERO are binary64's extremes, and IN-ARITHMETIC-RANGE is
    /// finiteness because binary64's range lies inside every mode's intermediate (the containment
    /// <see cref="RenderInArithmeticRange"/> states for a float item).</item>
    /// <item>Every other value is lifted EXACTLY into the decimal form (<c>NumericRenderer.DecOperand</c>) and asked
    /// there: NUMERIC is GR3 n) 1. c. — true, the content being a value its carrier holds; g) / m) compare it with
    /// the extremes of the data item the operand references (<see cref="AlgebraicRanges.OfCounterRegister"/> /
    /// <see cref="AlgebraicRanges.OfFunctionReturnedValue"/>); l) compares its magnitude with the mode's
    /// intermediate extremes (<see cref="ArithmeticModes.IntermediateExtremes"/>) — the rule's own words, "neither
    /// farther from zero nor closer to zero than is permitted for the form of an intermediate data item".</item>
    /// </list>
    /// The other alternatives cannot reach here: §2023:8.8.4.4.3 SR3–SR5 and SR7 refuse a numeric operand for each of
    /// them at bind (<see cref="ClassConditionModel"/>), and an arm that is reached anyway is loud.</summary>
    private string RenderComputedNumericClass(BoundOperand op, char kind, bool negated)
    {
        // §2023:14.6.13.2 dash-1 of rules 1–3: a class condition's operand is exempt from the checked sending reads.
        NumX v = num.AsNum(op, ReceiverContext.None, SendingRef.ClassCondition);
        string test;
        if (v.Real)
        {
            string carrier = NumericRenderer.Real(v);
            test = kind switch
            {
                ClassConditionModel.Numeric or ClassConditionModel.InArithmeticRange =>
                    RuntimeApi.FloatClass(carrier, WiseOwl.Cobol.Runtime.FloatClassTest.Finite),
                ClassConditionModel.FarthestFromZero =>
                    RuntimeApi.FloatClass(carrier, WiseOwl.Cobol.Runtime.FloatClassTest.FarthestFromZero),
                ClassConditionModel.NearestToZero =>
                    RuntimeApi.FloatClass(carrier, WiseOwl.Cobol.Runtime.FloatClassTest.NearestToZero),
                _ => EmitText.LoudValue("bool", $"class condition '{kind}' over a computed numeric operand"),
            };
        }
        else
        {
            string dec = num.DecOperand(v);
            test = kind switch
            {
                ClassConditionModel.Numeric => RuntimeApi.ValueClassIsNumeric(dec),
                ClassConditionModel.FarthestFromZero or ClassConditionModel.NearestToZero =>
                    ComputedExtremeTest(op, v, dec, kind is ClassConditionModel.FarthestFromZero),
                ClassConditionModel.InArithmeticRange => ComputedInArithmeticRangeTest(dec),
                _ => EmitText.LoudValue("bool", $"class condition '{kind}' over a computed numeric operand"),
            };
        }
        return negated ? $"!({test})" : $"({test})";
    }

    /// <summary>§2023:8.8.4.4.4 GR3 g) / m) over a computed operand's decimal value — its extremes read from the data item
    /// the operand references (the either-direction reading <see cref="RenderExtremeClass"/> documents).</summary>
    private string ComputedExtremeTest(BoundOperand op, NumX v, string dec, bool farthest)
    {
        // A function-identifier folded at bind time (BoundNumericLiteral { FunctionValue: true }) is the same function value.
        AlgebraicRange? described = (op as BoundComputedOperand) is { } computed && AlgebraicRanges.OfCounterRegister(computed.Expr) is { } register ? register
            : op is BoundComputedOperand { Expr: BoundIntrinsicCall } or BoundComputedOperand { FunctionValue: true, Expr: BoundBinary }
                    or BoundNumericLiteral { FunctionValue: true }
                ? AlgebraicRanges.OfFunctionReturnedValue(IntrinsicResultType.IsIntegerOperand(op), v.Dec)
                : null;
        if (described is not { } range || range.Nearest is null)
            return EmitText.LoudValue("bool", $"{(farthest ? "FARTHEST-FROM-ZERO" : "NEAREST-TO-ZERO")} over a computed operand with no described capacity");
        string positive = farthest ? range.Farthest : range.Nearest;
        string? negative = range.FarthestNegative is null ? null : farthest ? range.FarthestNegative : "-" + range.Nearest;
        return RuntimeApi.ValueClassIsExtreme(dec, DecLiteral(positive), negative is null ? null : DecLiteral(negative));
    }

    /// <summary>§2023:8.8.4.4.4 GR3l over a computed operand's decimal value, against the mode's intermediate.</summary>
    private string ComputedInArithmeticRangeTest(string dec)
    {
        var (farthest, nearest) = ArithmeticModes.IntermediateExtremes(ctx.CurrentOptions.Arithmetic);
        return RuntimeApi.ValueClassIsInArithmeticRange(dec, DecLiteral(farthest), DecLiteral(nearest));
    }

    /// <summary>An exact decimal-literal TEXT (the forms <see cref="AlgebraicRanges"/> and
    /// <see cref="ArithmeticModes.IntermediateExtremes"/> produce) as a decimal-form constant — every one of them
    /// has at most 34 significant digits, so the lift is exact.</summary>
    private string DecLiteral(string text) =>
        NumericLiteral.TryParseExact(text, out var sig, out int exp10)
            ? RuntimeApi.DecFromParsedLiteral(sig, exp10, num.IntermediateMode)
            : EmitText.LoudValue("CobolDec", $"decimal constant '{text}'");
}
