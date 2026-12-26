// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Emit;

// ⛔ THE RUNTIME BODIES THE INTRINSIC RENDERER EMITS ARE NAMED HERE, THROUGH nameof. The catalog row names no
// runtime member: IntrinsicRenderer's arms are keyed on the function (an IntrinsicFunction) and pass one of these constants to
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
    internal static readonly RuntimeBody AbsDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AbsDec));
    internal static readonly RuntimeBody AbsExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AbsExact));
    internal static readonly RuntimeBody AbsReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AbsReal));
    internal static readonly RuntimeBody AbsScaled = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AbsScaled));
    internal static readonly RuntimeBody AbsWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AbsWide));
    internal static readonly RuntimeBody Acos = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Acos));
    internal static readonly RuntimeBody AcosWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AcosWide));
    internal static readonly RuntimeBody Annuity = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Annuity));
    internal static readonly RuntimeBody AnnuityDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AnnuityDec));
    internal static readonly RuntimeBody AnnuityExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AnnuityExact));
    internal static readonly RuntimeBody Asin = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Asin));
    internal static readonly RuntimeBody AsinWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.AsinWide));
    internal static readonly RuntimeBody Atan = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Atan));
    internal static readonly RuntimeBody BaseConvert = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.BaseConvert));
    internal static readonly RuntimeBody BooleanOfInteger = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.BooleanOfInteger));
    internal static readonly RuntimeBody BooleanOfIntegerExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.BooleanOfIntegerExact));
    internal static readonly RuntimeBody ByteLength = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.ByteLength));
    internal static readonly RuntimeBody ByteLengthBoolean = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.ByteLengthBoolean));
    internal static readonly RuntimeBody ByteLengthNational = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.ByteLengthNational));
    internal static readonly RuntimeBody Char = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Char));
    internal static readonly RuntimeBody CharNational = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.CharNational));
    internal static readonly RuntimeBody CombinedDatetimeReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.CombinedDatetimeReal));
    internal static readonly RuntimeBody Concat = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Concat));
    internal static readonly RuntimeBody Convert = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Convert));
    internal static readonly RuntimeBody Cos = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Cos));
    internal static readonly RuntimeBody CosWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.CosWide));
    internal static readonly RuntimeBody DisplayOf = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.DisplayOf));
    internal static readonly RuntimeBody E = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.E));
    internal static readonly RuntimeBody Exp = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Exp));
    internal static readonly RuntimeBody ExpWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.ExpWide));
    internal static readonly RuntimeBody Exp10 = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Exp10));
    internal static readonly RuntimeBody Exp10Wide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Exp10Wide));
    internal static readonly RuntimeBody Factorial = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Factorial));
    internal static readonly RuntimeBody FactorialDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FactorialDec));
    internal static readonly RuntimeBody FactorialExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FactorialExact));
    internal static readonly RuntimeBody FindString = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FindString));
    internal static readonly RuntimeBody Floor = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Floor));
    internal static readonly RuntimeBody FloorDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FloorDec));
    internal static readonly RuntimeBody FloorExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FloorExact));
    internal static readonly RuntimeBody FloorReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FloorReal));
    internal static readonly RuntimeBody FloorWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FloorWide));
    internal static readonly RuntimeBody FractionPart = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FractionPart));
    internal static readonly RuntimeBody FractionPartDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FractionPartDec));
    internal static readonly RuntimeBody FractionPartExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FractionPartExact));
    internal static readonly RuntimeBody FractionPartReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FractionPartReal));
    internal static readonly RuntimeBody FractionPartU = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FractionPartU));
    internal static readonly RuntimeBody FractionPartWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.FractionPartWide));
    internal static readonly RuntimeBody FromDouble = new(nameof(NumericResults), nameof(NumericResults.FromDouble));
    internal static readonly RuntimeBody IntegerOfBoolean = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.IntegerOfBoolean));
    internal static readonly RuntimeBody IntegerOfBooleanDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.IntegerOfBooleanDec));
    internal static readonly RuntimeBody IntegerOfBooleanExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.IntegerOfBooleanExact));
    internal static readonly RuntimeBody IntegerPartU = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.IntegerPartU));
    internal static readonly RuntimeBody Length = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Length));
    internal static readonly RuntimeBody Log = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Log));
    internal static readonly RuntimeBody LogWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.LogWide));
    internal static readonly RuntimeBody Log10 = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Log10));
    internal static readonly RuntimeBody Log10Wide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Log10Wide));
    internal static readonly RuntimeBody LowerCase = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.LowerCase));
    internal static readonly RuntimeBody MaxAt = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MaxAt));
    internal static readonly RuntimeBody MaxDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MaxDec));
    internal static readonly RuntimeBody MaxExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MaxExact));
    internal static readonly RuntimeBody MaxReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MaxReal));
    internal static readonly RuntimeBody MaxString = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MaxString));
    internal static readonly RuntimeBody MaxWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MaxWide));
    internal static readonly RuntimeBody MeanDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MeanDec));
    internal static readonly RuntimeBody MeanExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MeanExact));
    internal static readonly RuntimeBody MeanReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MeanReal));
    internal static readonly RuntimeBody MeanWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MeanWide));
    internal static readonly RuntimeBody MedianDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MedianDec));
    internal static readonly RuntimeBody MedianExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MedianExact));
    internal static readonly RuntimeBody MedianReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MedianReal));
    internal static readonly RuntimeBody MedianScaled = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MedianScaled));
    internal static readonly RuntimeBody MedianWhole = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MedianWhole));
    internal static readonly RuntimeBody MedianWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MedianWide));
    internal static readonly RuntimeBody MidrangeDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MidrangeDec));
    internal static readonly RuntimeBody MidrangeExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MidrangeExact));
    internal static readonly RuntimeBody MidrangeReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MidrangeReal));
    internal static readonly RuntimeBody MidrangeScaled = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MidrangeScaled));
    internal static readonly RuntimeBody MidrangeWhole = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MidrangeWhole));
    internal static readonly RuntimeBody MidrangeWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MidrangeWide));
    internal static readonly RuntimeBody MinAt = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MinAt));
    internal static readonly RuntimeBody MinDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MinDec));
    internal static readonly RuntimeBody MinExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MinExact));
    internal static readonly RuntimeBody MinReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MinReal));
    internal static readonly RuntimeBody MinString = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MinString));
    internal static readonly RuntimeBody MinWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.MinWide));
    internal static readonly RuntimeBody ModDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.ModDec));
    internal static readonly RuntimeBody ModScaled = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.ModScaled));
    internal static readonly RuntimeBody ModWhole = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.ModWhole));
    internal static readonly RuntimeBody ModWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.ModWide));
    internal static readonly RuntimeBody NationalOf = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.NationalOf));
    internal static readonly RuntimeBody NumvalCDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.NumvalCDec));
    internal static readonly RuntimeBody NumvalCLocaleDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.NumvalCLocaleDec));
    internal static readonly RuntimeBody NumvalDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.NumvalDec));
    internal static readonly RuntimeBody NumvalFDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.NumvalFDec));
    internal static readonly RuntimeBody Ord = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Ord));
    internal static readonly RuntimeBody OrdMaxAt = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMaxAt));
    internal static readonly RuntimeBody OrdMaxDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMaxDec));
    internal static readonly RuntimeBody OrdMaxExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMaxExact));
    internal static readonly RuntimeBody OrdMaxReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMaxReal));
    internal static readonly RuntimeBody OrdMaxString = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMaxString));
    internal static readonly RuntimeBody OrdMaxWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMaxWide));
    internal static readonly RuntimeBody OrdMinAt = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMinAt));
    internal static readonly RuntimeBody OrdMinDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMinDec));
    internal static readonly RuntimeBody OrdMinExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMinExact));
    internal static readonly RuntimeBody OrdMinReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMinReal));
    internal static readonly RuntimeBody OrdMinString = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMinString));
    internal static readonly RuntimeBody OrdMinWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.OrdMinWide));
    internal static readonly RuntimeBody Pi = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Pi));
    internal static readonly RuntimeBody PresentValue = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.PresentValue));
    internal static readonly RuntimeBody PresentValueBase = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.PresentValueBase));
    internal static readonly RuntimeBody PresentValueDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.PresentValueDec));
    internal static readonly RuntimeBody PresentValueExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.PresentValueExact));
    internal static readonly RuntimeBody Random = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Random));
    internal static readonly RuntimeBody RandomSeed = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RandomSeed));
    internal static readonly RuntimeBody RangeDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RangeDec));
    internal static readonly RuntimeBody RangeExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RangeExact));
    internal static readonly RuntimeBody RangeReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RangeReal));
    internal static readonly RuntimeBody RangeScaled = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RangeScaled));
    internal static readonly RuntimeBody RangeWhole = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RangeWhole));
    internal static readonly RuntimeBody RangeWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RangeWide));
    internal static readonly RuntimeBody RealResult = new(nameof(NumericResults), nameof(NumericResults.RealResult));
    internal static readonly RuntimeBody RemDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RemDec));
    internal static readonly RuntimeBody RemWhole = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RemWhole));
    internal static readonly RuntimeBody RemReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RemReal));
    internal static readonly RuntimeBody RemScaled = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RemScaled));
    internal static readonly RuntimeBody RemWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.RemWide));
    internal static readonly RuntimeBody Reverse = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Reverse));
    internal static readonly RuntimeBody SignDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SignDec));
    internal static readonly RuntimeBody SignExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SignExact));
    internal static readonly RuntimeBody SignOf = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SignOf));
    internal static readonly RuntimeBody SignOfReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SignOfReal));
    internal static readonly RuntimeBody SignOfU = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SignOfU));
    internal static readonly RuntimeBody SignWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SignWide));
    internal static readonly RuntimeBody Sin = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Sin));
    internal static readonly RuntimeBody SinWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SinWide));
    internal static readonly RuntimeBody Sqrt = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Sqrt));
    internal static readonly RuntimeBody SqrtDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SqrtDec));
    internal static readonly RuntimeBody StandardCompare = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.StandardCompare));
    internal static readonly RuntimeBody StandardDeviation = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.StandardDeviation));
    internal static readonly RuntimeBody StdDevDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.StdDevDec));
    internal static readonly RuntimeBody StdDevExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.StdDevExact));
    internal static readonly RuntimeBody Substitute = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Substitute));
    internal static readonly RuntimeBody SubstituteFlat = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SubstituteFlat));
    internal static readonly RuntimeBody TrimEnumerated = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TrimEnumerated));
    internal static readonly RuntimeBody SumDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SumDec));
    internal static readonly RuntimeBody SumExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SumExact));
    internal static readonly RuntimeBody SumReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SumReal));
    internal static readonly RuntimeBody SumScaled = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SumScaled));
    internal static readonly RuntimeBody SumWhole = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SumWhole));
    internal static readonly RuntimeBody SumWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.SumWide));
    internal static readonly RuntimeBody Tan = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Tan));
    internal static readonly RuntimeBody TanWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TanWide));
    internal static readonly RuntimeBody TestNumval = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TestNumval));
    internal static readonly RuntimeBody TestNumvalC = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TestNumvalC));
    internal static readonly RuntimeBody TestNumvalCLocale = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TestNumvalCLocale));
    internal static readonly RuntimeBody TestNumvalF = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TestNumvalF));
    internal static readonly RuntimeBody Trim = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Trim));
    internal static readonly RuntimeBody TruncDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TruncDec));
    internal static readonly RuntimeBody Truncate = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Truncate));
    internal static readonly RuntimeBody TruncateExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TruncateExact));
    internal static readonly RuntimeBody TruncateReal = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TruncateReal));
    internal static readonly RuntimeBody TruncateWide = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.TruncateWide));
    internal static readonly RuntimeBody UpperCase = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.UpperCase));
    internal static readonly RuntimeBody Variance = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.Variance));
    internal static readonly RuntimeBody VarianceDec = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.VarianceDec));
    internal static readonly RuntimeBody VarianceExact = new(nameof(CobolIntrinsics), nameof(CobolIntrinsics.VarianceExact));
}

/// <summary>The bodies of <c>CobolDate</c> (the date and time family) <c>IntrinsicRenderer</c> emits, each anchored here.</summary>
internal static class DateBody
{
    internal static readonly RuntimeBody CombinedDatetime = new(nameof(CobolDate), nameof(CobolDate.CombinedDatetime));
    internal static readonly RuntimeBody CombinedDatetimeDec = new(nameof(CobolDate), nameof(CobolDate.CombinedDatetimeDec));
    internal static readonly RuntimeBody CombinedDatetimeWhole = new(nameof(CobolDate), nameof(CobolDate.CombinedDatetimeWhole));
    internal static readonly RuntimeBody CurrentDate = new(nameof(CobolDate), nameof(CobolDate.CurrentDate));
    internal static readonly RuntimeBody DateOfInteger = new(nameof(CobolDate), nameof(CobolDate.DateOfInteger));
    internal static readonly RuntimeBody DateToYyyymmdd = new(nameof(CobolDate), nameof(CobolDate.DateToYyyymmdd));
    internal static readonly RuntimeBody DayOfInteger = new(nameof(CobolDate), nameof(CobolDate.DayOfInteger));
    internal static readonly RuntimeBody DayToYyyyddd = new(nameof(CobolDate), nameof(CobolDate.DayToYyyyddd));
    internal static readonly RuntimeBody FormattedCurrentDate = new(nameof(CobolDate), nameof(CobolDate.FormattedCurrentDate));
    internal static readonly RuntimeBody FormattedDate = new(nameof(CobolDate), nameof(CobolDate.FormattedDate));
    internal static readonly RuntimeBody FormattedDatetime = new(nameof(CobolDate), nameof(CobolDate.FormattedDatetime));
    internal static readonly RuntimeBody FormattedTime = new(nameof(CobolDate), nameof(CobolDate.FormattedTime));
    internal static readonly RuntimeBody IntegerOfDate = new(nameof(CobolDate), nameof(CobolDate.IntegerOfDate));
    internal static readonly RuntimeBody IntegerOfDay = new(nameof(CobolDate), nameof(CobolDate.IntegerOfDay));
    internal static readonly RuntimeBody IntegerOfFormattedDate = new(nameof(CobolDate), nameof(CobolDate.IntegerOfFormattedDate));
    internal static readonly RuntimeBody SecondsFromFormattedTime = new(nameof(CobolDate), nameof(CobolDate.SecondsFromFormattedTime));
    internal static readonly RuntimeBody SecondsPastMidnight = new(nameof(CobolDate), nameof(CobolDate.SecondsPastMidnight));
    internal static readonly RuntimeBody TestDateYyyymmdd = new(nameof(CobolDate), nameof(CobolDate.TestDateYyyymmdd));
    internal static readonly RuntimeBody TestDayYyyyddd = new(nameof(CobolDate), nameof(CobolDate.TestDayYyyyddd));
    internal static readonly RuntimeBody TestFormattedDatetime = new(nameof(CobolDate), nameof(CobolDate.TestFormattedDatetime));
    internal static readonly RuntimeBody YearToYyyy = new(nameof(CobolDate), nameof(CobolDate.YearToYyyy));
}

/// <summary>The names of the <c>CobolLocale</c> bodies (the LOCALE functions and the locale case maps) <c>IntrinsicRenderer</c> emits, each anchored here.</summary>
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

/// <summary>The names of the <c>EcFunctions</c> reads (the last-exception functions) <c>IntrinsicRenderer</c> emits, each anchored here.</summary>
internal static class EcBody
{
    internal const string File = nameof(EcFunctions.File);
    internal const string FileN = nameof(EcFunctions.FileN);
    internal const string Location = nameof(EcFunctions.Location);
    internal const string LocationN = nameof(EcFunctions.LocationN);
    internal const string Statement = nameof(EcFunctions.Statement);
    internal const string Status = nameof(EcFunctions.Status);
}
