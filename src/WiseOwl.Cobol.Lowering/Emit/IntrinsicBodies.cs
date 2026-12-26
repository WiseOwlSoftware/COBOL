// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Emit;

// ⛔ THE RUNTIME BODIES THE FUNCTION RENDERERS EMIT ARE NAMED HERE, THROUGH nameof. The catalog row names no
// runtime member: the recipe table (FunctionRecipes) is keyed on the function (an IntrinsicFunction), and its rows pass one of these constants to
// the IntrinsicNodes builders (Body, Date, Locale, Ec), so a renamed or deleted body breaks the build in this file, and the reachability census
// sees exactly the bodies a program can reach. These are the intrinsic entries of the one runtime-member catalogue
// DESIGN-architecture-review §8.3 (9) names RuntimeMembers.

/// <summary>A static body of the runtime: the type that declares it and its name.</summary>
internal readonly record struct RuntimeBody(string Type, string Method);

/// <summary>The bodies of the function families <c>IntrinsicRenderer</c> emits, each anchored here with the type that declares it.</summary>
internal static class IntrinsicBody
{
    internal static readonly RuntimeBody IntegerArg = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArg));
    internal static readonly RuntimeBody IntegerArgReal = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgReal));
    internal static readonly RuntimeBody IntegerArgDec = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgDec));
    internal static readonly RuntimeBody IntegerArgScaled = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgScaled));
    internal static readonly RuntimeBody IntegerArgWide = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgWide));
    internal static readonly RuntimeBody IntegerArgWideReal = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgWideReal));
    internal static readonly RuntimeBody IntegerArgWideDec = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgWideDec));
    internal static readonly RuntimeBody IntegerArgWideScaled = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgWideScaled));
    internal static readonly RuntimeBody IntegerArgExact = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgExact));
    internal static readonly RuntimeBody IntegerArgSaturatingReal = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgSaturatingReal));
    internal static readonly RuntimeBody IntegerArgSaturatingDec = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgSaturatingDec));
    internal static readonly RuntimeBody IntegerArgUnboundedDec = new(nameof(NumericArguments), nameof(NumericArguments.IntegerArgUnboundedDec));
    internal static readonly RuntimeBody CheckedIntegerArgumentReal = new(nameof(NumericArguments), nameof(NumericArguments.CheckedIntegerArgumentReal));
    internal static readonly RuntimeBody CheckedIntegerArgumentDec = new(nameof(NumericArguments), nameof(NumericArguments.CheckedIntegerArgumentDec));
    internal static readonly RuntimeBody CheckedIntegerArgumentScaled = new(nameof(NumericArguments), nameof(NumericArguments.CheckedIntegerArgumentScaled));
    internal static readonly RuntimeBody CheckedIntegerArgumentWide = new(nameof(NumericArguments), nameof(NumericArguments.CheckedIntegerArgumentWide));
    internal static readonly RuntimeBody CheckedIntegerArgumentExact = new(nameof(NumericArguments), nameof(NumericArguments.CheckedIntegerArgumentExact));
    internal static readonly RuntimeBody DomainDec = new(nameof(NumericArguments), nameof(NumericArguments.DomainDec));
    internal static readonly RuntimeBody DomainReal = new(nameof(NumericArguments), nameof(NumericArguments.DomainReal));
    internal static readonly RuntimeBody DomainScaled = new(nameof(NumericArguments), nameof(NumericArguments.DomainScaled));
    internal static readonly RuntimeBody DomainDecAdmitted = new(nameof(NumericArguments), nameof(NumericArguments.DomainDecAdmitted));
    internal static readonly RuntimeBody DomainWideAdmitted = new(nameof(NumericArguments), nameof(NumericArguments.DomainWideAdmitted));
    internal static readonly RuntimeBody DomainExactAdmitted = new(nameof(NumericArguments), nameof(NumericArguments.DomainExactAdmitted));
    internal static readonly RuntimeBody AbsDec = new(nameof(NumericFunctions), nameof(NumericFunctions.AbsDec));
    internal static readonly RuntimeBody AbsExact = new(nameof(NumericFunctions), nameof(NumericFunctions.AbsExact));
    internal static readonly RuntimeBody AbsReal = new(nameof(NumericFunctions), nameof(NumericFunctions.AbsReal));
    internal static readonly RuntimeBody AbsScaled = new(nameof(NumericFunctions), nameof(NumericFunctions.AbsScaled));
    internal static readonly RuntimeBody AbsWide = new(nameof(NumericFunctions), nameof(NumericFunctions.AbsWide));
    internal static readonly RuntimeBody Acos = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.Acos));
    internal static readonly RuntimeBody AcosWide = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.AcosWide));
    internal static readonly RuntimeBody Annuity = new(nameof(FinancialFunctions), nameof(FinancialFunctions.Annuity));
    internal static readonly RuntimeBody AnnuityDec = new(nameof(FinancialFunctions), nameof(FinancialFunctions.AnnuityDec));
    internal static readonly RuntimeBody AnnuityExact = new(nameof(FinancialFunctions), nameof(FinancialFunctions.AnnuityExact));
    internal static readonly RuntimeBody Asin = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.Asin));
    internal static readonly RuntimeBody AsinWide = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.AsinWide));
    internal static readonly RuntimeBody Atan = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.Atan));
    internal static readonly RuntimeBody BaseConvert = new(nameof(ConversionFunctions), nameof(ConversionFunctions.BaseConvert));
    internal static readonly RuntimeBody BooleanOfInteger = new(nameof(ConversionFunctions), nameof(ConversionFunctions.BooleanOfInteger));
    internal static readonly RuntimeBody BooleanOfIntegerExact = new(nameof(ConversionFunctions), nameof(ConversionFunctions.BooleanOfIntegerExact));
    internal static readonly RuntimeBody ByteLength = new(nameof(TextFunctions), nameof(TextFunctions.ByteLength));
    internal static readonly RuntimeBody ByteLengthBoolean = new(nameof(TextFunctions), nameof(TextFunctions.ByteLengthBoolean));
    internal static readonly RuntimeBody ByteLengthNational = new(nameof(TextFunctions), nameof(TextFunctions.ByteLengthNational));
    internal static readonly RuntimeBody Char = new(nameof(TextFunctions), nameof(TextFunctions.Char));
    internal static readonly RuntimeBody CharNational = new(nameof(TextFunctions), nameof(TextFunctions.CharNational));
    internal static readonly RuntimeBody CombinedDatetimeReal = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.CombinedDatetimeReal));
    internal static readonly RuntimeBody Concat = new(nameof(TextFunctions), nameof(TextFunctions.Concat));
    internal static readonly RuntimeBody Convert = new(nameof(ConversionFunctions), nameof(ConversionFunctions.Convert));
    internal static readonly RuntimeBody Cos = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.Cos));
    internal static readonly RuntimeBody CosWide = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.CosWide));
    internal static readonly RuntimeBody DisplayOf = new(nameof(ConversionFunctions), nameof(ConversionFunctions.DisplayOf));
    internal static readonly RuntimeBody E = new(nameof(NumericFunctions), nameof(NumericFunctions.E));
    internal static readonly RuntimeBody Exp = new(nameof(NumericFunctions), nameof(NumericFunctions.Exp));
    internal static readonly RuntimeBody ExpWide = new(nameof(NumericFunctions), nameof(NumericFunctions.ExpWide));
    internal static readonly RuntimeBody Exp10 = new(nameof(NumericFunctions), nameof(NumericFunctions.Exp10));
    internal static readonly RuntimeBody Exp10Wide = new(nameof(NumericFunctions), nameof(NumericFunctions.Exp10Wide));
    internal static readonly RuntimeBody Factorial = new(nameof(NumericFunctions), nameof(NumericFunctions.Factorial));
    internal static readonly RuntimeBody FactorialDec = new(nameof(NumericFunctions), nameof(NumericFunctions.FactorialDec));
    internal static readonly RuntimeBody FactorialExact = new(nameof(NumericFunctions), nameof(NumericFunctions.FactorialExact));
    internal static readonly RuntimeBody FindString = new(nameof(TextFunctions), nameof(TextFunctions.FindString));
    internal static readonly RuntimeBody Floor = new(nameof(NumericFunctions), nameof(NumericFunctions.Floor));
    internal static readonly RuntimeBody FloorDec = new(nameof(NumericFunctions), nameof(NumericFunctions.FloorDec));
    internal static readonly RuntimeBody FloorExact = new(nameof(NumericFunctions), nameof(NumericFunctions.FloorExact));
    internal static readonly RuntimeBody FloorReal = new(nameof(NumericFunctions), nameof(NumericFunctions.FloorReal));
    internal static readonly RuntimeBody FloorWide = new(nameof(NumericFunctions), nameof(NumericFunctions.FloorWide));
    internal static readonly RuntimeBody FractionPart = new(nameof(NumericFunctions), nameof(NumericFunctions.FractionPart));
    internal static readonly RuntimeBody FractionPartDec = new(nameof(NumericFunctions), nameof(NumericFunctions.FractionPartDec));
    internal static readonly RuntimeBody FractionPartExact = new(nameof(NumericFunctions), nameof(NumericFunctions.FractionPartExact));
    internal static readonly RuntimeBody FractionPartReal = new(nameof(NumericFunctions), nameof(NumericFunctions.FractionPartReal));
    internal static readonly RuntimeBody FractionPartU = new(nameof(NumericFunctions), nameof(NumericFunctions.FractionPartU));
    internal static readonly RuntimeBody FractionPartWide = new(nameof(NumericFunctions), nameof(NumericFunctions.FractionPartWide));
    internal static readonly RuntimeBody FromDouble = new(nameof(NumericResults), nameof(NumericResults.FromDouble));
    internal static readonly RuntimeBody IntegerOfBoolean = new(nameof(ConversionFunctions), nameof(ConversionFunctions.IntegerOfBoolean));
    internal static readonly RuntimeBody IntegerOfBooleanDec = new(nameof(ConversionFunctions), nameof(ConversionFunctions.IntegerOfBooleanDec));
    internal static readonly RuntimeBody IntegerOfBooleanExact = new(nameof(ConversionFunctions), nameof(ConversionFunctions.IntegerOfBooleanExact));
    internal static readonly RuntimeBody IntegerPartU = new(nameof(NumericFunctions), nameof(NumericFunctions.IntegerPartU));
    internal static readonly RuntimeBody Length = new(nameof(TextFunctions), nameof(TextFunctions.Length));
    internal static readonly RuntimeBody Log = new(nameof(NumericFunctions), nameof(NumericFunctions.Log));
    internal static readonly RuntimeBody LogWide = new(nameof(NumericFunctions), nameof(NumericFunctions.LogWide));
    internal static readonly RuntimeBody Log10 = new(nameof(NumericFunctions), nameof(NumericFunctions.Log10));
    internal static readonly RuntimeBody Log10Wide = new(nameof(NumericFunctions), nameof(NumericFunctions.Log10Wide));
    internal static readonly RuntimeBody LowerCase = new(nameof(TextFunctions), nameof(TextFunctions.LowerCase));
    internal static readonly RuntimeBody MaxAt = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MaxAt));
    internal static readonly RuntimeBody MaxDec = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MaxDec));
    internal static readonly RuntimeBody MaxExact = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MaxExact));
    internal static readonly RuntimeBody MaxReal = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MaxReal));
    internal static readonly RuntimeBody MaxString = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MaxString));
    internal static readonly RuntimeBody MaxWide = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MaxWide));
    internal static readonly RuntimeBody MeanDec = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MeanDec));
    internal static readonly RuntimeBody MeanExact = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MeanExact));
    internal static readonly RuntimeBody MeanReal = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MeanReal));
    internal static readonly RuntimeBody MeanWide = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MeanWide));
    internal static readonly RuntimeBody MedianDec = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MedianDec));
    internal static readonly RuntimeBody MedianExact = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MedianExact));
    internal static readonly RuntimeBody MedianReal = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MedianReal));
    internal static readonly RuntimeBody MedianScaled = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MedianScaled));
    internal static readonly RuntimeBody MedianWhole = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MedianWhole));
    internal static readonly RuntimeBody MedianWide = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MedianWide));
    internal static readonly RuntimeBody MidrangeDec = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MidrangeDec));
    internal static readonly RuntimeBody MidrangeExact = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MidrangeExact));
    internal static readonly RuntimeBody MidrangeReal = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MidrangeReal));
    internal static readonly RuntimeBody MidrangeScaled = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MidrangeScaled));
    internal static readonly RuntimeBody MidrangeWhole = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MidrangeWhole));
    internal static readonly RuntimeBody MidrangeWide = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.MidrangeWide));
    internal static readonly RuntimeBody MinAt = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MinAt));
    internal static readonly RuntimeBody MinDec = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MinDec));
    internal static readonly RuntimeBody MinExact = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MinExact));
    internal static readonly RuntimeBody MinReal = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MinReal));
    internal static readonly RuntimeBody MinString = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MinString));
    internal static readonly RuntimeBody MinWide = new(nameof(SelectionFunctions), nameof(SelectionFunctions.MinWide));
    internal static readonly RuntimeBody ModDec = new(nameof(NumericFunctions), nameof(NumericFunctions.ModDec));
    internal static readonly RuntimeBody ModScaled = new(nameof(NumericFunctions), nameof(NumericFunctions.ModScaled));
    internal static readonly RuntimeBody ModWhole = new(nameof(NumericFunctions), nameof(NumericFunctions.ModWhole));
    internal static readonly RuntimeBody ModWide = new(nameof(NumericFunctions), nameof(NumericFunctions.ModWide));
    internal static readonly RuntimeBody NationalOf = new(nameof(ConversionFunctions), nameof(ConversionFunctions.NationalOf));
    internal static readonly RuntimeBody NumvalCDec = new(nameof(NumvalFunctions), nameof(NumvalFunctions.NumvalCDec));
    internal static readonly RuntimeBody NumvalCLocaleDec = new(nameof(NumvalFunctions), nameof(NumvalFunctions.NumvalCLocaleDec));
    internal static readonly RuntimeBody NumvalDec = new(nameof(NumvalFunctions), nameof(NumvalFunctions.NumvalDec));
    internal static readonly RuntimeBody NumvalFDec = new(nameof(NumvalFunctions), nameof(NumvalFunctions.NumvalFDec));
    internal static readonly RuntimeBody Ord = new(nameof(TextFunctions), nameof(TextFunctions.Ord));
    internal static readonly RuntimeBody OrdMaxAt = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMaxAt));
    internal static readonly RuntimeBody OrdMaxDec = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMaxDec));
    internal static readonly RuntimeBody OrdMaxExact = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMaxExact));
    internal static readonly RuntimeBody OrdMaxReal = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMaxReal));
    internal static readonly RuntimeBody OrdMaxString = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMaxString));
    internal static readonly RuntimeBody OrdMaxWide = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMaxWide));
    internal static readonly RuntimeBody OrdMinAt = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMinAt));
    internal static readonly RuntimeBody OrdMinDec = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMinDec));
    internal static readonly RuntimeBody OrdMinExact = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMinExact));
    internal static readonly RuntimeBody OrdMinReal = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMinReal));
    internal static readonly RuntimeBody OrdMinString = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMinString));
    internal static readonly RuntimeBody OrdMinWide = new(nameof(SelectionFunctions), nameof(SelectionFunctions.OrdMinWide));
    internal static readonly RuntimeBody Pi = new(nameof(NumericFunctions), nameof(NumericFunctions.Pi));
    internal static readonly RuntimeBody PresentValue = new(nameof(FinancialFunctions), nameof(FinancialFunctions.PresentValue));
    internal static readonly RuntimeBody PresentValueBase = new(nameof(FinancialFunctions), nameof(FinancialFunctions.PresentValueBase));
    internal static readonly RuntimeBody PresentValueDec = new(nameof(FinancialFunctions), nameof(FinancialFunctions.PresentValueDec));
    internal static readonly RuntimeBody PresentValueExact = new(nameof(FinancialFunctions), nameof(FinancialFunctions.PresentValueExact));
    internal static readonly RuntimeBody Random = new(nameof(NumericFunctions), nameof(NumericFunctions.Random));
    internal static readonly RuntimeBody RandomSeed = new(nameof(NumericFunctions), nameof(NumericFunctions.RandomSeed));
    internal static readonly RuntimeBody RangeDec = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.RangeDec));
    internal static readonly RuntimeBody RangeExact = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.RangeExact));
    internal static readonly RuntimeBody RangeReal = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.RangeReal));
    internal static readonly RuntimeBody RangeScaled = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.RangeScaled));
    internal static readonly RuntimeBody RangeWhole = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.RangeWhole));
    internal static readonly RuntimeBody RangeWide = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.RangeWide));
    internal static readonly RuntimeBody RealResult = new(nameof(NumericResults), nameof(NumericResults.RealResult));
    internal static readonly RuntimeBody RemDec = new(nameof(NumericFunctions), nameof(NumericFunctions.RemDec));
    internal static readonly RuntimeBody RemWhole = new(nameof(NumericFunctions), nameof(NumericFunctions.RemWhole));
    internal static readonly RuntimeBody RemReal = new(nameof(NumericFunctions), nameof(NumericFunctions.RemReal));
    internal static readonly RuntimeBody RemScaled = new(nameof(NumericFunctions), nameof(NumericFunctions.RemScaled));
    internal static readonly RuntimeBody RemWide = new(nameof(NumericFunctions), nameof(NumericFunctions.RemWide));
    internal static readonly RuntimeBody Reverse = new(nameof(TextFunctions), nameof(TextFunctions.Reverse));
    internal static readonly RuntimeBody SignDec = new(nameof(NumericFunctions), nameof(NumericFunctions.SignDec));
    internal static readonly RuntimeBody SignExact = new(nameof(NumericFunctions), nameof(NumericFunctions.SignExact));
    internal static readonly RuntimeBody SignOf = new(nameof(NumericFunctions), nameof(NumericFunctions.SignOf));
    internal static readonly RuntimeBody SignOfReal = new(nameof(NumericFunctions), nameof(NumericFunctions.SignOfReal));
    internal static readonly RuntimeBody SignOfU = new(nameof(NumericFunctions), nameof(NumericFunctions.SignOfU));
    internal static readonly RuntimeBody SignWide = new(nameof(NumericFunctions), nameof(NumericFunctions.SignWide));
    internal static readonly RuntimeBody Sin = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.Sin));
    internal static readonly RuntimeBody SinWide = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.SinWide));
    internal static readonly RuntimeBody Sqrt = new(nameof(NumericFunctions), nameof(NumericFunctions.Sqrt));
    internal static readonly RuntimeBody SqrtDec = new(nameof(NumericFunctions), nameof(NumericFunctions.SqrtDec));
    internal static readonly RuntimeBody SqrtWide = new(nameof(NumericFunctions), nameof(NumericFunctions.SqrtWide));
    internal static readonly RuntimeBody StandardCompare = new(nameof(TextFunctions), nameof(TextFunctions.StandardCompare));
    internal static readonly RuntimeBody StandardDeviation = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.StandardDeviation));
    internal static readonly RuntimeBody StdDevDec = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.StdDevDec));
    internal static readonly RuntimeBody StdDevExact = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.StdDevExact));
    internal static readonly RuntimeBody Substitute = new(nameof(TextFunctions), nameof(TextFunctions.Substitute));
    internal static readonly RuntimeBody SubstituteFlat = new(nameof(TextFunctions), nameof(TextFunctions.SubstituteFlat));
    internal static readonly RuntimeBody TrimEnumerated = new(nameof(TextFunctions), nameof(TextFunctions.TrimEnumerated));
    internal static readonly RuntimeBody SumDec = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.SumDec));
    internal static readonly RuntimeBody SumExact = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.SumExact));
    internal static readonly RuntimeBody SumReal = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.SumReal));
    internal static readonly RuntimeBody SumScaled = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.SumScaled));
    internal static readonly RuntimeBody SumWhole = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.SumWhole));
    internal static readonly RuntimeBody SumWide = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.SumWide));
    internal static readonly RuntimeBody Tan = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.Tan));
    internal static readonly RuntimeBody TanWide = new(nameof(TrigonometricFunctions), nameof(TrigonometricFunctions.TanWide));
    internal static readonly RuntimeBody TestNumval = new(nameof(NumvalFunctions), nameof(NumvalFunctions.TestNumval));
    internal static readonly RuntimeBody TestNumvalC = new(nameof(NumvalFunctions), nameof(NumvalFunctions.TestNumvalC));
    internal static readonly RuntimeBody TestNumvalCLocale = new(nameof(NumvalFunctions), nameof(NumvalFunctions.TestNumvalCLocale));
    internal static readonly RuntimeBody TestNumvalF = new(nameof(NumvalFunctions), nameof(NumvalFunctions.TestNumvalF));
    internal static readonly RuntimeBody Trim = new(nameof(TextFunctions), nameof(TextFunctions.Trim));
    internal static readonly RuntimeBody TruncDec = new(nameof(NumericFunctions), nameof(NumericFunctions.TruncDec));
    internal static readonly RuntimeBody Truncate = new(nameof(NumericFunctions), nameof(NumericFunctions.Truncate));
    internal static readonly RuntimeBody TruncateExact = new(nameof(NumericFunctions), nameof(NumericFunctions.TruncateExact));
    internal static readonly RuntimeBody TruncateReal = new(nameof(NumericFunctions), nameof(NumericFunctions.TruncateReal));
    internal static readonly RuntimeBody TruncateWide = new(nameof(NumericFunctions), nameof(NumericFunctions.TruncateWide));
    internal static readonly RuntimeBody UpperCase = new(nameof(TextFunctions), nameof(TextFunctions.UpperCase));
    internal static readonly RuntimeBody Variance = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.Variance));
    internal static readonly RuntimeBody VarianceDec = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.VarianceDec));
    internal static readonly RuntimeBody VarianceExact = new(nameof(StatisticalFunctions), nameof(StatisticalFunctions.VarianceExact));
}

/// <summary>The bodies of <c>DateTimeFunctions</c> <c>IntrinsicRenderer</c> emits, each anchored here.</summary>
internal static class DateBody
{
    internal static readonly RuntimeBody CombinedDatetime = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.CombinedDatetime));
    internal static readonly RuntimeBody CombinedDatetimeDec = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.CombinedDatetimeDec));
    internal static readonly RuntimeBody CombinedDatetimeWhole = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.CombinedDatetimeWhole));
    internal static readonly RuntimeBody CurrentDate = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.CurrentDate));
    internal static readonly RuntimeBody DateOfInteger = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.DateOfInteger));
    internal static readonly RuntimeBody DateToYyyymmdd = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.DateToYyyymmdd));
    internal static readonly RuntimeBody DayOfInteger = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.DayOfInteger));
    internal static readonly RuntimeBody DayToYyyyddd = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.DayToYyyyddd));
    internal static readonly RuntimeBody FormattedCurrentDate = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.FormattedCurrentDate));
    internal static readonly RuntimeBody FormattedDate = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.FormattedDate));
    internal static readonly RuntimeBody FormattedDatetime = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.FormattedDatetime));
    internal static readonly RuntimeBody FormattedTime = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.FormattedTime));
    internal static readonly RuntimeBody IntegerOfDate = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.IntegerOfDate));
    internal static readonly RuntimeBody IntegerOfDay = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.IntegerOfDay));
    internal static readonly RuntimeBody IntegerOfFormattedDate = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.IntegerOfFormattedDate));
    internal static readonly RuntimeBody SecondsFromFormattedTime = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.SecondsFromFormattedTime));
    internal static readonly RuntimeBody SecondsPastMidnight = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.SecondsPastMidnight));
    internal static readonly RuntimeBody TestDateYyyymmdd = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.TestDateYyyymmdd));
    internal static readonly RuntimeBody TestDayYyyyddd = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.TestDayYyyyddd));
    internal static readonly RuntimeBody TestFormattedDatetime = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.TestFormattedDatetime));
    internal static readonly RuntimeBody YearToYyyy = new(nameof(DateTimeFunctions), nameof(DateTimeFunctions.YearToYyyy));
}

/// <summary>The names of the <c>CobolLocale</c> bodies (the LOCALE functions and the locale case maps) the function renderers emit, each anchored here.</summary>
internal static class LocaleBody
{
    internal const string Compare = nameof(CobolLocale.Compare);
    internal const string Date = nameof(CobolLocale.Date);
    internal const string HeldTag = nameof(CobolLocale.HeldTag);
    internal const string LowerCase = nameof(CobolLocale.LowerCase);
    internal const string Time = nameof(CobolLocale.Time);
    internal const string TimeFromSeconds = nameof(CobolLocale.TimeFromSeconds);
    internal const string UpperCase = nameof(CobolLocale.UpperCase);
}

/// <summary>The names of the <c>EcFunctions</c> reads (the last-exception functions) the function renderers emit, each anchored here.</summary>
internal static class EcBody
{
    internal const string File = nameof(EcFunctions.File);
    internal const string FileN = nameof(EcFunctions.FileN);
    internal const string Location = nameof(EcFunctions.Location);
    internal const string LocationN = nameof(EcFunctions.LocationN);
    internal const string Statement = nameof(EcFunctions.Statement);
    internal const string Status = nameof(EcFunctions.Status);
}
