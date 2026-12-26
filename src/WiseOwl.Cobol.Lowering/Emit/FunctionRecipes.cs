// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;

using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>⛔ THE RECIPE OF EVERY FUNCTION (<see cref="FunctionRecipe"/>): the one place that says which runtime bodies a function has and how
/// their arguments enter them. <see cref="IntrinsicRenderer.RenderNum"/> executes the carrier <see cref="FunctionCarrierLaw"/> chose against a
/// <see cref="NumericRecipe"/>, <see cref="IntrinsicRenderer.RenderStringNode"/> a <see cref="CharacterRecipe"/>.</summary>
/// <remarks>The table is refused when it is built if a recipe's bodies are not the columns the function's <see cref="NumericProfile"/> declares
/// (<see cref="FunctionRecipe.Checked"/>), and the row function has an arm for every function, so the build fails for one without.</remarks>
internal static class FunctionRecipes
{
    private static readonly FunctionTable<FunctionRecipe> Recipes = new(function => FunctionRecipe.Checked(function, RecipeOf(function)));

    /// <summary>The recipe of <paramref name="function"/>.</summary>
    internal static FunctionRecipe Recipe(IntrinsicFunction function) => Recipes[function];

    /// <summary>The recipe of a call whose value is formed on a numeric carrier.</summary>
    internal static NumericRecipe Numeric(BoundIntrinsicCall ic) => Recipes[ic.Sig.Id] as NumericRecipe ?? throw NoBody(ic, "numeric");

    /// <summary>The law chose a column the function's recipe has no body in, which <see cref="FunctionRecipe.Checked"/> refuses when the table is
    /// built.</summary>
    internal static UnreachableException NoBody(BoundIntrinsicCall ic, string column) =>
        new($"FUNCTION {ic.Sig.Name}: the carrier law chose its {column} body, and its recipe has none");

    /// <summary>A function whose value the Int128 carrier always holds.</summary>
    private static NumericRecipe Int128Only(ScaledBody body) => new() { Scaled = body };

    /// <summary>A function whose value is a binary64 under every arithmetic mode.</summary>
    private static NumericRecipe Binary64Only(RuntimeBody body, Binary64Intake intake = Binary64Intake.Doubles, RuntimeBody? wideBody = null) =>
        new() { Binary64 = new(body, intake, wideBody) };

    private static CharacterRecipe Characters(TextBody value) => new(value);

    // A statistic of the list with an equivalent expression: the exact list, rounded once in the intermediate mode, under native arithmetic,
    // and the SDIDI evaluation under a standard mode.
    private static SdidiBody NativeList(RuntimeBody body) => new(body, SdidiIntake.ModeExactList);
    private static SdidiBody StandardList(RuntimeBody body) => new(body, SdidiIntake.ArithmeticDecList);

#pragma warning disable CS8524 // every member is named, and the table calls the row function for the members alone
    private static FunctionRecipe RecipeOf(IntrinsicFunction function) => function switch
    {
        // ── One argument, and one value of it: one SDIDI body in every mode ────────────────────────────────────
        IntrinsicFunction.Abs => new NumericRecipe
        {
            Scaled = static (r, ic) => r.AbsScaled(ic),
            Wide = IntrinsicBody.AbsWide,
            ExactUnary = IntrinsicBody.AbsExact,
            Sdidi = new(IntrinsicBody.AbsDec, SdidiIntake.Dec),
            Binary64 = new(IntrinsicBody.AbsReal),
        },
        IntrinsicFunction.Sign => new NumericRecipe
        {
            Scaled = static (r, ic) => r.SignScaled(ic),
            Wide = IntrinsicBody.SignWide,
            ExactUnary = IntrinsicBody.SignExact,
            Sdidi = new(IntrinsicBody.SignDec, SdidiIntake.Dec),
            Binary64 = new(IntrinsicBody.SignOfReal),
        },
        IntrinsicFunction.Integer => new NumericRecipe
        {
            Scaled = static (r, ic) => r.IntegralScaled(ic, IntrinsicBody.Floor),
            Wide = IntrinsicBody.FloorWide,
            ExactUnary = IntrinsicBody.FloorExact,
            Sdidi = new(IntrinsicBody.FloorDec, SdidiIntake.Dec),
            Binary64 = new(IntrinsicBody.FloorReal),
        },
        IntrinsicFunction.IntegerPart => new NumericRecipe
        {
            Scaled = static (r, ic) => r.IntegralScaled(ic, IntrinsicBody.Truncate),
            Wide = IntrinsicBody.TruncateWide,
            ExactUnary = IntrinsicBody.TruncateExact,
            Sdidi = new(IntrinsicBody.TruncDec, SdidiIntake.ArithmeticDec),   // the arithmetic: INTEGER-PART's equivalent expression under ARITHMETIC IS STANDARD
            Binary64 = new(IntrinsicBody.TruncateReal),
        },
        IntrinsicFunction.FractionPart => new NumericRecipe
        {
            Scaled = static (r, ic) => r.FractionPartScaled(ic),
            Wide = IntrinsicBody.FractionPartWide,
            ExactUnary = IntrinsicBody.FractionPartExact,
            Sdidi = new(IntrinsicBody.FractionPartDec, SdidiIntake.ArithmeticDec),
            Binary64 = new(IntrinsicBody.FractionPartReal),
        },

        // ── MOD and REM: the exact values under native arithmetic, the SDIDI operands under a standard mode ────
        IntrinsicFunction.Mod => new NumericRecipe
        {
            Scaled = static (r, ic) => r.PairScaled(ic, IntrinsicBody.ModScaled),
            Wide = IntrinsicBody.ModWide,
            WholeAligned = IntrinsicBody.ModWhole,
            NativeSdidi = new(IntrinsicBody.ModWhole, SdidiIntake.ExactPair),
            StandardSdidi = new(IntrinsicBody.ModDec, SdidiIntake.ArithmeticDecPair),
        },
        IntrinsicFunction.Rem => new NumericRecipe
        {
            Scaled = static (r, ic) => r.PairScaled(ic, IntrinsicBody.RemScaled),
            Wide = IntrinsicBody.RemWide,
            WholeAligned = IntrinsicBody.RemWhole,
            NativeSdidi = new(IntrinsicBody.RemWhole, SdidiIntake.ExactPair),
            StandardSdidi = new(IntrinsicBody.RemDec, SdidiIntake.ArithmeticDecPair),
            Binary64 = new(IntrinsicBody.RemReal),
        },

        // ── The selections: the content of an argument (§2023:15.59.4 RV1, §2023:15.63.4 RV1), whose string form compares under the program
        //    collating sequence, or its ordinal (§2023:15.71.4 RV1, §2023:15.72.4 RV1) ─────────────────────────────
        IntrinsicFunction.Max => new NumericRecipe
        {
            Scaled = static (r, ic) => r.SelectionScaled(ic, IntrinsicBody.MaxAt),
            Wide = IntrinsicBody.MaxWide,
            WholeAligned = IntrinsicBody.MaxExact,
            NativeSdidi = new(IntrinsicBody.MaxExact, SdidiIntake.ExactList),
            StandardSdidi = new(IntrinsicBody.MaxDec, SdidiIntake.DecList),
            Binary64 = new(IntrinsicBody.MaxReal),
            OfCharacters = static (r, ic) => Body(IntrinsicBody.MaxString, [.. r.Settings.Collate(ic), .. r.Texts.StrArgList(ic)]),
        },
        IntrinsicFunction.Min => new NumericRecipe
        {
            Scaled = static (r, ic) => r.SelectionScaled(ic, IntrinsicBody.MinAt),
            Wide = IntrinsicBody.MinWide,
            WholeAligned = IntrinsicBody.MinExact,
            NativeSdidi = new(IntrinsicBody.MinExact, SdidiIntake.ExactList),
            StandardSdidi = new(IntrinsicBody.MinDec, SdidiIntake.DecList),
            Binary64 = new(IntrinsicBody.MinReal),
            OfCharacters = static (r, ic) => Body(IntrinsicBody.MinString, [.. r.Settings.Collate(ic), .. r.Texts.StrArgList(ic)]),
        },
        IntrinsicFunction.OrdMax => new NumericRecipe
        {
            Scaled = static (r, ic) => r.OrdinalScaled(ic, IntrinsicBody.OrdMaxAt, IntrinsicBody.OrdMaxString),
            Wide = IntrinsicBody.OrdMaxWide,
            NativeSdidi = new(IntrinsicBody.OrdMaxExact, SdidiIntake.ExactList),
            StandardSdidi = new(IntrinsicBody.OrdMaxDec, SdidiIntake.DecList),
            Binary64 = new(IntrinsicBody.OrdMaxReal),
        },
        IntrinsicFunction.OrdMin => new NumericRecipe
        {
            Scaled = static (r, ic) => r.OrdinalScaled(ic, IntrinsicBody.OrdMinAt, IntrinsicBody.OrdMinString),
            Wide = IntrinsicBody.OrdMinWide,
            NativeSdidi = new(IntrinsicBody.OrdMinExact, SdidiIntake.ExactList),
            StandardSdidi = new(IntrinsicBody.OrdMinDec, SdidiIntake.DecList),
            Binary64 = new(IntrinsicBody.OrdMinReal),
        },

        // ── The statistics with an equivalent arithmetic expression over the list ─────────────────────────────
        IntrinsicFunction.Sum => new NumericRecipe
        {
            Scaled = static (r, ic) => r.AlignedScaled(ic, IntrinsicBody.SumScaled),
            Wide = IntrinsicBody.SumWide,
            WholeAligned = IntrinsicBody.SumWhole,
            NativeSdidi = NativeList(IntrinsicBody.SumExact),
            StandardSdidi = StandardList(IntrinsicBody.SumDec),
            Binary64 = new(IntrinsicBody.SumReal),
        },
        IntrinsicFunction.Range => new NumericRecipe
        {
            Scaled = static (r, ic) => r.AlignedScaled(ic, IntrinsicBody.RangeScaled),
            Wide = IntrinsicBody.RangeWide,
            WholeAligned = IntrinsicBody.RangeWhole,
            NativeSdidi = NativeList(IntrinsicBody.RangeExact),
            StandardSdidi = StandardList(IntrinsicBody.RangeDec),
            Binary64 = new(IntrinsicBody.RangeReal),
        },
        IntrinsicFunction.Median => new NumericRecipe
        {
            Scaled = static (r, ic) => r.AlignedScaled(ic, IntrinsicBody.MedianScaled, halved: true),
            Wide = IntrinsicBody.MedianWide,
            WholeAligned = IntrinsicBody.MedianWhole,
            NativeSdidi = NativeList(IntrinsicBody.MedianExact),
            StandardSdidi = StandardList(IntrinsicBody.MedianDec),
            Binary64 = new(IntrinsicBody.MedianReal),
        },
        IntrinsicFunction.Midrange => new NumericRecipe
        {
            Scaled = static (r, ic) => r.AlignedScaled(ic, IntrinsicBody.MidrangeScaled, halved: true),
            Wide = IntrinsicBody.MidrangeWide,
            WholeAligned = IntrinsicBody.MidrangeWhole,
            NativeSdidi = NativeList(IntrinsicBody.MidrangeExact),
            StandardSdidi = StandardList(IntrinsicBody.MidrangeDec),
            Binary64 = new(IntrinsicBody.MidrangeReal),
        },
        // No Int128 body: the value is the SDIDI quotient of the equivalent expression for every receiver (ValueShape.Mean), and a body here is where a
        // receiver-scale read would live.
        IntrinsicFunction.Mean => new NumericRecipe
        {
            Wide = IntrinsicBody.MeanWide,
            NativeSdidi = NativeList(IntrinsicBody.MeanExact),
            StandardSdidi = StandardList(IntrinsicBody.MeanDec),
            Binary64 = new(IntrinsicBody.MeanReal),
        },
        IntrinsicFunction.Variance => new NumericRecipe
        {
            NativeSdidi = NativeList(IntrinsicBody.VarianceExact),
            StandardSdidi = StandardList(IntrinsicBody.VarianceDec),
            Binary64 = new(IntrinsicBody.Variance, Binary64Intake.ExactList),
        },
        IntrinsicFunction.StandardDeviation => new NumericRecipe
        {
            NativeSdidi = NativeList(IntrinsicBody.StdDevExact),
            StandardSdidi = StandardList(IntrinsicBody.StdDevDec),
            Binary64 = new(IntrinsicBody.StandardDeviation, Binary64Intake.ExactList),
        },
        IntrinsicFunction.PresentValue => new NumericRecipe
        {
            NativeSdidi = new(IntrinsicBody.PresentValueExact, SdidiIntake.ModeExactLeadTail),
            StandardSdidi = new(IntrinsicBody.PresentValueDec, SdidiIntake.ArithmeticDecLeadTail),
            Binary64 = new(IntrinsicBody.PresentValue, Binary64Intake.PresentValue),
        },
        // Argument-2 rides the SDIDI: §2023:15.9.3 AR3's "positive integer" is a sign rule, so the argument is total and never lands on a native
        // integer carrier.
        IntrinsicFunction.Annuity => new NumericRecipe
        {
            NativeSdidi = new(IntrinsicBody.AnnuityExact, SdidiIntake.ModeExactThenDec),
            StandardSdidi = new(IntrinsicBody.AnnuityDec, SdidiIntake.ArithmeticDecPair),
            Binary64 = new(IntrinsicBody.Annuity, Binary64Intake.ExactThenDec),
        },

        // ── The exact parses, on the SDIDI in every mode and channel, so no compile-time working scale exists for them to be wrong about
        //    (ValueShape.Parse) ──────────────────────────────────────────────────────────────────────────────────
        IntrinsicFunction.Numval => new NumericRecipe { Sdidi = new(IntrinsicBody.NumvalDec, SdidiIntake.Numval) },
        IntrinsicFunction.NumvalC => new NumericRecipe { Sdidi = new(IntrinsicBody.NumvalCDec, SdidiIntake.NumvalC, IntrinsicBody.NumvalCLocaleDec) },
        IntrinsicFunction.NumvalF => new NumericRecipe { Sdidi = new(IntrinsicBody.NumvalFDec, SdidiIntake.NumvalF) },

        // ── The integers whose value outgrows their argument: the Int128 body for an argument of at most 33 (§2023:15.36) or 127 boolean positions
        //    (§2023:15.45.4 RV1, the unsigned MSB-first value), past them the exact one under native arithmetic ──────
        IntrinsicFunction.Factorial => new NumericRecipe
        {
            Scaled = static (r, ic) => new NumX(Body(IntrinsicBody.Factorial, r.Numbers.IntArg(ic, 0)), 0),
            NativeSdidi = new(IntrinsicBody.FactorialExact, SdidiIntake.Int),
            StandardSdidi = new(IntrinsicBody.FactorialDec, SdidiIntake.ArithmeticInt),
        },
        IntrinsicFunction.IntegerOfBoolean => new NumericRecipe
        {
            Scaled = static (r, ic) => new NumX(Body(IntrinsicBody.IntegerOfBoolean, r.Texts.Str(ic.Args[0])), 0),
            NativeSdidi = new(IntrinsicBody.IntegerOfBooleanExact, SdidiIntake.Text),
            StandardSdidi = new(IntrinsicBody.IntegerOfBooleanDec, SdidiIntake.ArithmeticText),
        },

        // ── The floating-math family of §2023:15.4.1 ──────────────────────────────────────────────────────────
        IntrinsicFunction.Acos => Binary64Only(IntrinsicBody.Acos, Binary64Intake.WideLead, IntrinsicBody.AcosWide),
        IntrinsicFunction.Asin => Binary64Only(IntrinsicBody.Asin, Binary64Intake.WideLead, IntrinsicBody.AsinWide),
        IntrinsicFunction.Atan => Binary64Only(IntrinsicBody.Atan),
        IntrinsicFunction.Cos => Binary64Only(IntrinsicBody.Cos, Binary64Intake.WideLead, IntrinsicBody.CosWide),
        IntrinsicFunction.Sin => Binary64Only(IntrinsicBody.Sin, Binary64Intake.WideLead, IntrinsicBody.SinWide),
        IntrinsicFunction.Tan => Binary64Only(IntrinsicBody.Tan, Binary64Intake.WideLead, IntrinsicBody.TanWide),
        IntrinsicFunction.Log => Binary64Only(IntrinsicBody.Log, Binary64Intake.WideLead, IntrinsicBody.LogWide),
        IntrinsicFunction.Log10 => Binary64Only(IntrinsicBody.Log10, Binary64Intake.WideLead, IntrinsicBody.Log10Wide),
        IntrinsicFunction.Random => Binary64Only(IntrinsicBody.Random, Binary64Intake.Seed),
        IntrinsicFunction.Sqrt => new NumericRecipe
        {
            StandardSdidi = new(IntrinsicBody.SqrtDec, SdidiIntake.ArithmeticDec),
            Binary64 = new(IntrinsicBody.Sqrt, Binary64Intake.WideLead, IntrinsicBody.SqrtWide),
        },
        // Under a standard mode: the exact 34-digit constants (§2023:15.27.3 RV3, §2023:15.73.3 RV3) and the powers of the equivalent expressions
        // (§2023:15.34.4 RV1, §2023:15.35.4 RV1), through the same CobolDec.Pow the hand-written ** uses (§2023:8.8.1.5.4), so the function and
        // its written-out expression agree by construction. The exponent lifts from the raw operand: a landing at a working scale would quantize it
        // first. Under ARITHMETIC IS STANDARD the expression's FUNCTION E is the 32-digit standard intermediate data item, and an integer power
        // develops one standard intermediate per multiplication (§2002:15.29.3 RV1, §2002:8.8.1.3.6).
        IntrinsicFunction.E => new NumericRecipe { StandardExpression = static (_, _) => K.DecE(), Binary64 = new(IntrinsicBody.E) },
        IntrinsicFunction.Pi => new NumericRecipe { StandardExpression = static (_, _) => K.DecPi(), Binary64 = new(IntrinsicBody.Pi) },
        IntrinsicFunction.Exp => new NumericRecipe
        {
            StandardExpression = static (r, ic) => r.PowerOfE(ic),
            Binary64 = new(IntrinsicBody.Exp, Binary64Intake.WideLead, IntrinsicBody.ExpWide),
        },
        IntrinsicFunction.Exp10 => new NumericRecipe
        {
            StandardExpression = static (r, ic) => r.PowerOfTen(ic),
            Binary64 = new(IntrinsicBody.Exp10, Binary64Intake.WideLead, IntrinsicBody.Exp10Wide),
        },

        // ── Characters measured, tested and searched ──────────────────────────────────────────────────────────
        IntrinsicFunction.Length => Int128Only(static (r, ic) => r.Length(ic)),
        IntrinsicFunction.ByteLength => Int128Only(static (r, ic) => r.ByteLength(ic)),
        IntrinsicFunction.Ord => Int128Only(static (r, ic) => new NumX(Body(IntrinsicBody.Ord, [r.Texts.Str(ic.Args[0]), .. r.Settings.Collate(ic)]), 0)),   // §2023:15.70 — PCS-relative ordinal (H5: weights only when flagged)
        IntrinsicFunction.FindString => Int128Only(static (r, ic) => r.FindString(ic)),
        IntrinsicFunction.TestNumval => Int128Only(static (r, ic) => r.TestNumval(ic)),
        IntrinsicFunction.TestNumvalC => Int128Only(static (r, ic) => r.TestNumvalC(ic)),
        IntrinsicFunction.TestNumvalF => Int128Only(static (r, ic) => r.TestNumvalF(ic)),

        // ── Dates and times as numbers ────────────────────────────────────────────────────────────────────────
        IntrinsicFunction.TestDateYyyymmdd => Int128Only(static (r, ic) => r.TestDate(ic, DateBody.TestDateYyyymmdd)),
        IntrinsicFunction.TestDayYyyyddd => Int128Only(static (r, ic) => r.TestDate(ic, DateBody.TestDayYyyyddd)),
        IntrinsicFunction.DateOfInteger => Int128Only(static (r, ic) => r.DateConversion(ic, DateBody.DateOfInteger)),
        IntrinsicFunction.DayOfInteger => Int128Only(static (r, ic) => r.DateConversion(ic, DateBody.DayOfInteger)),
        IntrinsicFunction.IntegerOfDate => Int128Only(static (r, ic) => r.DateConversion(ic, DateBody.IntegerOfDate)),
        IntrinsicFunction.IntegerOfDay => Int128Only(static (r, ic) => r.DateConversion(ic, DateBody.IntegerOfDay)),
        IntrinsicFunction.DateToYyyymmdd => Int128Only(static (r, ic) => r.WindowedYear(ic, DateBody.DateToYyyymmdd)),
        IntrinsicFunction.DayToYyyyddd => Int128Only(static (r, ic) => r.WindowedYear(ic, DateBody.DayToYyyyddd)),
        IntrinsicFunction.YearToYyyy => Int128Only(static (r, ic) => r.WindowedYear(ic, DateBody.YearToYyyy)),
        // SECONDS-PAST-MIDNIGHT (§2023:15.80), type NUMERIC in standard numeric time form: the runtime returns the local time-of-day TICK count, the
        // unscaled value at SCALE 7 (the documented 100 ns WiseOwl COBOL precision, §2023:15.80.3 RV3).
        IntrinsicFunction.SecondsPastMidnight => Int128Only(static (_, _) => new NumX(DateB(DateBody.SecondsPastMidnight), 7)),
        IntrinsicFunction.SecondsFromFormattedTime => Int128Only(static (r, ic) => r.SecondsFromFormattedTime(ic)),
        IntrinsicFunction.IntegerOfFormattedDate => Int128Only(static (r, ic) =>                 // §2023:15.48 — analyze a2 per format a1 → integer date
            new NumX(DateN(DateBody.IntegerOfFormattedDate, [r.Texts.Str(ic.Args[0]), r.Texts.Str(ic.Args[1])], r.Settings.LeapSecondFlag), 0)),
        IntrinsicFunction.TestFormattedDatetime => Int128Only(static (r, ic) =>                  // §2023:15.92 — 0 (valid) or the 1-based error position
            new NumX(DateN(DateBody.TestFormattedDatetime, [r.Texts.Str(ic.Args[0]), r.Texts.Str(ic.Args[1])], r.Settings.LeapSecondFlag), 0)),
        IntrinsicFunction.CombinedDatetime => new NumericRecipe
        {
            Scaled = static (r, ic) => r.CombinedDatetime(ic),
            Sdidi = new(DateBody.CombinedDatetimeDec, SdidiIntake.CombinedDatetime),
            Binary64 = new(IntrinsicBody.CombinedDatetimeReal, Binary64Intake.CombinedDatetime),
        },

        IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.LowestAlgebraic or IntrinsicFunction.SmallestAlgebraic => new FoldedRecipe(),

        // ── Characters ────────────────────────────────────────────────────────────────────────────────────────
        IntrinsicFunction.UpperCase => Characters(static (r, ic) => r.CaseMapped(ic, LocaleBody.UpperCase, IntrinsicBody.UpperCase)),   // §2023:15.97
        IntrinsicFunction.LowerCase => Characters(static (r, ic) => r.CaseMapped(ic, LocaleBody.LowerCase, IntrinsicBody.LowerCase)),   // §2023:15.57
        IntrinsicFunction.Reverse => Characters(static (r, ic) => Body(IntrinsicBody.Reverse, r.Texts.Str(ic.Args[0]))),                       // §2023:15.78
        IntrinsicFunction.Char => Characters(static (r, ic) => ic.CharPositions is int positions
            ? Body(IntrinsicBody.Char, r.Numbers.ArgInt(ic.Args[0]), Int(positions))                    // §2002:15.13.2 AR2 — a bounded identity PCS's extent
            : Body(IntrinsicBody.Char, [r.Numbers.ArgInt(ic.Args[0]), .. r.Settings.Collate(ic)])),              // §2023:15.15 — PCS-relative (H5 conditional weights)
        IntrinsicFunction.CharNational => Characters(static (r, ic) =>                          // §2023:15.16 — the NATIONAL PCS ordinal (native UTF-16 order,
            Body(IntrinsicBody.CharNational, [r.Numbers.ArgInt(ic.Args[0]), .. r.Settings.Collate(ic)])),        //   or __COLLATE_NAT under a non-native ALPHABET … FOR NATIONAL)
        IntrinsicFunction.CurrentDate => Characters(static (_, _) => DateB(DateBody.CurrentDate)),   // §2023:15.21 — the runtime clock
        // WHEN-COMPILED is the COMPILATION timestamp (§2023:15.99.3 RV2) — a constant in the generated source,
        // captured ONCE PER COMPILATION on ProgramEmitter, not per process. (The legacy's
        // runtime-clock placeholder also passes IF142A's plausibility checks; the constant is the
        // spec-correct form — scout brief §4.4.)
        IntrinsicFunction.WhenCompiled => Characters(static (r, _) => Txt(r.Settings.WhenCompiledStamp)),
        IntrinsicFunction.Concat => Characters(static (r, ic) =>                                // §2023:15.18 — concatenate all argument images (2023);
            Body(IntrinsicBody.Concat, r.Texts.StrArgList(ic, admitNumeric: true))),                  //   r1 admits class NUMERIC → the admitting list
        IntrinsicFunction.BooleanOfInteger => Characters(static (r, ic) => r.BooleanOfInteger(ic)),
        // DISPLAY-OF (§2023:15.26) / NATIONAL-OF (§2023:15.66) — the national↔alphanumeric repertoire pair (2002);
        // the optional argument-2 is the one-character substitution string (§2023:15.26.3 AR2 / §2023:15.66.3 AR2).
        IntrinsicFunction.DisplayOf => Characters(static (r, ic) => Body(IntrinsicBody.DisplayOf, r.Texts.StrArgList(ic))),
        IntrinsicFunction.NationalOf => Characters(static (r, ic) => Body(IntrinsicBody.NationalOf, r.Texts.StrArgList(ic))),
        // BASECONVERT (§2023:15.12) — argument-1 crosses the numeric-admitting string entry (§2023:15.12.3 AR1 requires an
        // unsigned integer item or literal below base 11), and carries whether it is one for the run time's below-11 screen.
        IntrinsicFunction.Baseconvert => Characters(static (r, ic) =>
            Body(IntrinsicBody.BaseConvert, r.Texts.StrNum(ic.Args[0]), r.Numbers.ArgInt(ic.Args[1]), r.Numbers.ArgInt(ic.Args[2]), Flg(ic.BaseConvertIntegerSource))),
        IntrinsicFunction.Trim => Characters(static (r, ic) => r.Trim(ic)),
        IntrinsicFunction.Substitute => Characters(static (r, ic) => r.RenderSubstitute(ic)),    // §2023:15.87 — replace argument-2 pairs (2023)
        IntrinsicFunction.Convert => Characters(static (r, ic) =>                               // §2023:15.19 — repertoire / hex / byte conversion (2023);
            Body(IntrinsicBody.Convert,                                                         //   an ANY source takes the RAW STORAGE image (r7)
                ic.ConvertSource == 0 ? r.Texts.StorageArg(ic.Args[0]) : r.Texts.StrNum(ic.Args[0]),        //   and every other source its characters
                Int(ic.ConvertSource), Int(ic.ConvertDest), Flg(ic.ConvertDestHex))),
        IntrinsicFunction.ModuleName => Characters(static (_, ic) =>                            // §2023:15.65 — the runtime module call-name stack (2023)
            N.StaticUnfolded("CobolModule", nameof(CobolModule.Name), B.Constant(RuntimeRefs.Types.ModuleNameKeyword, (int)(ic.ModuleNameKeyword
                ?? throw new InvalidOperationException("a MODULE-NAME call bound with no keyword (ModuleNameBinder.BindModuleName binds one)"))))),
        IntrinsicFunction.StandardCompare => Characters(static (r, ic) => r.StandardCompare(ic)),
        // The LOCALE functions (§2023:15.51–§2023:15.54): the bound LocaleRef travels as the named locale's
        // L1-normalized tag (null ⇒ the locale current for the category at use — §2023:14.6.6 GR7/r8); the runtime
        // resolves availability (EC-LOCALE-MISSING) and content (EC-LOCALE-INVALID) at use.
        IntrinsicFunction.LocaleCompare => Characters(static (r, ic) => LocaleB(LocaleBody.Compare, r.Texts.Str(ic.Args[0]), r.Texts.Str(ic.Args[1]), r.Settings.LocaleTagArg(ic))),
        IntrinsicFunction.LocaleDate => Characters(static (r, ic) => LocaleB(LocaleBody.Date, r.Texts.Str(ic.Args[0]), r.Settings.LocaleTagArg(ic))),
        IntrinsicFunction.LocaleTime => Characters(static (r, ic) => LocaleB(LocaleBody.Time, r.Texts.Str(ic.Args[0]), r.Settings.LocaleTagArg(ic))),
        IntrinsicFunction.LocaleTimeFromSeconds => Characters(static (r, ic) => r.RenderLocaleTimeFromSeconds(ic)),   // §2023:15.54 — standard numeric time form per t_fmt
        IntrinsicFunction.FormattedDate => Characters(static (r, ic) =>                         // §2023:15.39 — integer date per a date format (2014)
            DateB(DateBody.FormattedDate, r.Texts.Str(ic.Args[0]), r.Numbers.ArgInt(ic.Args[1]))),
        IntrinsicFunction.FormattedTime => Characters(static (r, ic) => r.RenderFormattedTime(ic)),           // §2023:15.41
        IntrinsicFunction.FormattedDatetime => Characters(static (r, ic) => r.RenderFormattedDatetime(ic)),   // §2023:15.40
        IntrinsicFunction.FormattedCurrentDate => Characters(static (r, ic) => DateB(DateBody.FormattedCurrentDate, r.Texts.Str(ic.Args[0]))),   // §2023:15.38 — the runtime clock per a combined format
        // The last-exception interrogation functions (§2023:15.28–15.33 — the EC model, incl. the national
        // twins EXCEPTION-FILE-N/EXCEPTION-LOCATION-N §2023:15.29/§2023:15.31): zero-argument reads of the runtime
        // register; the binder's EcNoteFunction flagged the group EC gate, so the generated source
        // carries the WiseOwl.Cobol.Runtime.Exceptions using.
        IntrinsicFunction.ExceptionStatus => Characters(static (_, _) => EcB(EcBody.Status)),              // §2023:15.33
        IntrinsicFunction.ExceptionLocation => Characters(static (_, _) => EcB(EcBody.Location)),          // §2023:15.30
        IntrinsicFunction.ExceptionLocationN => Characters(static (_, _) => EcB(EcBody.LocationN)),        // §2023:15.31 — the national twin
        IntrinsicFunction.ExceptionStatement => Characters(static (r, _) => EcB(EcBody.Statement,          // §2023:15.32.3 RV1 and RV2 (63), §2002:15.27.2 RV1 and RV2 (31)
            Int(r.Settings.ExceptionStatementLength))),
        // §2023:15.28.4 / §2023:15.29.4: the no-argument form (r1) reads the last-exception register; the 2023
        // file-connector-argument form (r2) reads the NAMED connector — the SAME FileKeyExpr the file verbs use.
        IntrinsicFunction.ExceptionFile => Characters(static (r, ic) => ic.FileArg is { } file
            ? EcB(EcBody.File, r.Settings.FileKey(file)) : EcB(EcBody.File)),
        IntrinsicFunction.ExceptionFileN => Characters(static (r, ic) => ic.FileArg is { } file
            ? EcB(EcBody.FileN, r.Settings.FileKey(file)) : EcB(EcBody.FileN)),
    };
#pragma warning restore CS8524
}
