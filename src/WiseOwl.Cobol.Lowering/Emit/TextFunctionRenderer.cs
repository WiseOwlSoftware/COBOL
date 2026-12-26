// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The functions that return characters or bits (<see cref="CharacterRecipe"/>) and need more than one body call of their arguments.</summary>
internal sealed class TextFunctionRenderer(EmitContext ctx, NumericRenderer num, FunctionArgumentLists lists, FunctionNumericArguments numbers,
    FunctionTextArguments texts, FunctionSettings settings)
{
    /// <summary>The numeric arguments, which the recipe table's bodies take.</summary>
    internal FunctionNumericArguments Numbers => numbers;

    /// <summary>The character arguments, which the recipe table's bodies take.</summary>
    internal FunctionTextArguments Texts => texts;

    /// <summary>The program's settings, which the recipe table's bodies pass on.</summary>
    internal FunctionSettings Settings => settings;

    /// <summary>UPPER-CASE / LOWER-CASE (§2023:15.97 / §2023:15.57), length-preserving: with a LOCALE phrase, the named locale's LC_CTYPE
    /// (r2); else, when this module has a CHARACTER CLASSIFICATION, the classification's LC_CTYPE for the
    /// operand's class (r3 — __CLASSIFY, resolved at activation); else the implementor's correspondence (r4 —
    /// the invariant map the function always used).</summary>
    internal EmitExpr CaseMapped(BoundIntrinsicCall ic, string ofLocale, RuntimeBody invariant) =>
        ic.Locale.Tag is { } tag ? LocaleB(ofLocale, texts.Str(ic.Args[0]), Txt(tag))
        : ctx.Data.Configuration.Classification is not null ? LocaleB(ofLocale, texts.Str(ic.Args[0]), settings.Classification(ic.Args[0]))
        : Body(invariant, texts.Str(ic.Args[0]));

    /// <summary>TRIM (§2023:15.96): delete leading, trailing or both of the characters of argument-2 (default: space).</summary>
    internal EmitExpr Trim(BoundIntrinsicCall ic)
    {
        if (ic is { TrimMode: not 0, Args: [BoundFieldOperand { Place: TableAllPlace lead }, ..] })   // the keyword stands after the enumeration in argument-1's place
            return Body(IntrinsicBody.TrimEnumerated, [lists.AllArgsExpr(lead, NumNodes.Str, texts.Str), Int(ic.TrimMode),
                .. lists.ArgArray(ic, 1, NumNodes.Str, texts.Str) is { } tail ? [tail] : ic.Args.Skip(1).Select(texts.Str)]);
        return ic.Args.Any(a => a is BoundFieldOperand { Place: TableAllPlace })   // a table(ALL) argument-2 list enumerates
            ? lists.LeadThenTail(ic, IntrinsicBody.Trim, [], NumNodes.Str, texts.Str, mid: [Int(ic.TrimMode)])
            : Body(IntrinsicBody.Trim, [texts.Str(ic.Args[0]), Int(ic.TrimMode), .. ic.Args.Skip(1).Select(texts.Str)]);
    }

    /// <summary>STANDARD-COMPARE (§2023:15.85) — the cultural-ordering comparison over the derived CLDR/UCA engine.</summary>
    /// <remarks>The ordering TABLE travels as its bind-time-resolved name (literal-9, or the default table of the edition in
    /// force, §2023:15.85.3 AR5); the ordering LEVEL travels as 0 when argument-4 is omitted, which §2023:15.85.4 RV1
    /// defines as "the highest level defined in the ordering table". Both are complete on the bound node,
    /// so the backend never consults the SPECIAL-NAMES model.</remarks>
    internal EmitExpr StandardCompare(BoundIntrinsicCall ic) =>
        Body(IntrinsicBody.StandardCompare, texts.Str(ic.Args[0]), texts.Str(ic.Args[1]), N.SOrNull(ic.OrderingTable),
            ic.Args.Count > 2 ? B.New(RuntimeRefs.Nullable_1.New.On(NumNodes.Long), numbers.ArgInt(ic.Args[2])) : B.Default(NullableOf(NumNodes.Long)));   // null = argument-4 unspecified (§2023:15.85.4 RV1); a specified 0 is §2023:15.85.3 AR6's violation

    /// <summary>BOOLEAN-OF-INTEGER (§2023:15.13.4 RV1): the bits of argument-1, an integer of any size (§2023:15.13.3 AR1), on the
    /// Int128 lane where it is on it and as its exact value elsewhere.</summary>
    /// <remarks>INTAKE(INTEGRAL) — the STRING channel's integer on its own carrier (<see cref="FunctionIntegerIntake.AtIntegerPosition"/>).</remarks>
    internal EmitExpr BooleanOfInteger(BoundIntrinsicCall ic)
    {
        NumX operand = numbers.StandardArgument(ic, num.AsNum(ic.Args[0], ReceiverContext.None, keepWide: true));
        NumX value = FunctionIntegerIntake.AtIntegerPosition(operand, site: null);
        return FunctionIntegerIntake.ExactInteger(value) is { } exact
            ? Body(IntrinsicBody.BooleanOfIntegerExact, exact, numbers.ArgInt(ic.Args[1]))
            : Body(IntrinsicBody.BooleanOfInteger, FunctionIntegerIntake.AsIntWide(value), numbers.ArgInt(ic.Args[1]));
    }

    /// <summary>FORMATTED-TIME (§2023:15.41): seconds as (unscaled, scale) via <see cref="FunctionNumericArguments.SecondsArg"/> — NOT the
    /// truncating ArgInt, so the fractional seconds survive — plus the optional offset-minutes (a3).</summary>
    internal EmitExpr RenderFormattedTime(BoundIntrinsicCall ic)
    {
        var (secExpr, secScale) = FunctionNumericArguments.SecondsArg(numbers.ArgNum(ic.Args[1]));
        return DateN(DateBody.FormattedTime, [texts.Str(ic.Args[0]), secExpr, Int(secScale), numbers.OffsetMinutesArg(ic, 2)], settings.LeapSecondFlag);
    }

    /// <summary>LOCALE-TIME-FROM-SECONDS (§2023:15.54): the seconds argument through the ONE <see cref="FunctionNumericArguments.SecondsArg"/> pair
    /// (fraction-preserving — the nanosecond note of Annex D.31.4.5), the locale tag, the LEAP-SECOND flag.</summary>
    internal EmitExpr RenderLocaleTimeFromSeconds(BoundIntrinsicCall ic)
    {
        var (secExpr, secScale) = FunctionNumericArguments.SecondsArg(numbers.ArgNum(ic.Args[0]));
        return LocaleN(LocaleBody.TimeFromSeconds, [secExpr, Int(secScale), settings.LocaleTagArg(ic)], settings.LeapSecondFlag);
    }

    /// <summary>FORMATTED-DATETIME (§2023:15.40): integer date a2 + seconds a3 (via <see cref="FunctionNumericArguments.SecondsArg"/>) + the
    /// optional offset-minutes a4.</summary>
    internal EmitExpr RenderFormattedDatetime(BoundIntrinsicCall ic)
    {
        var (secExpr, secScale) = FunctionNumericArguments.SecondsArg(numbers.ArgNum(ic.Args[2]));
        return DateN(DateBody.FormattedDatetime, [texts.Str(ic.Args[0]), numbers.ArgInt(ic.Args[1]), secExpr, Int(secScale), numbers.OffsetMinutesArg(ic, 3)], settings.LeapSecondFlag);
    }

    /// <summary>SUBSTITUTE (§2023:15.87): the source (Args[0]) plus parallel from/to/mode arrays over the pair operands
    /// (Args[1..] taken two at a time; one <see cref="BoundIntrinsicCall.SubstituteModes"/> entry per pair). With a table(ALL)
    /// argument (<see cref="BoundIntrinsicCall.SubstituteFlat"/>) every argument is a part of the one list the runtime splits.</summary>
    internal EmitExpr RenderSubstitute(BoundIntrinsicCall ic)
    {
        var stringArray = new ArrayType(NumNodes.Str);
        if (ic.SubstituteFlat)
        {
            var parts = ic.Args.Select(a => a is BoundFieldOperand { Place: TableAllPlace all }
                ? lists.AllArgsExpr(all, NumNodes.Str, texts.Str)
                : ArrayOfItems(NumNodes.Str, [texts.StrBeside(ic, a)]));
            return BodyN(IntrinsicBody.SubstituteFlat, [ArrayOfItems(stringArray, parts),
                ArrayOfItems(NumNodes.Int, (ic.SubstituteModes ?? []).Select(Int))], settings.AnycaseClassification(ic));
        }
        var froms = new List<EmitExpr>();
        var tos = new List<EmitExpr>();
        for (int i = 1; i + 1 < ic.Args.Count; i += 2)
        {
            froms.Add(texts.StrBeside(ic, ic.Args[i]));
            tos.Add(texts.StrBeside(ic, ic.Args[i + 1]));
        }
        return BodyN(IntrinsicBody.Substitute, [texts.StrBeside(ic, ic.Args[0]), ArrayOfItems(NumNodes.Str, froms), ArrayOfItems(NumNodes.Str, tos),
            ArrayOfItems(NumNodes.Int, (ic.SubstituteModes ?? []).Select(Int))], settings.AnycaseClassification(ic));
    }
}
