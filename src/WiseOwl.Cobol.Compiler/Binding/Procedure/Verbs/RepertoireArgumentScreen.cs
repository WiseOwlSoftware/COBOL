// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>The argument rules of DISPLAY-OF, NATIONAL-OF and BASECONVERT that a catalog row does not state: the character repertoire of the
/// argument, the substitution character, and the digits and bases of a conversion.</summary>
internal sealed class RepertoireArgumentScreen(BinderContext ctx)
{
    /// <summary>DISPLAY-OF / NATIONAL-OF argument rules — DISPLAY-OF (§2023:15.26.3): argument-1 shall be of class
    /// national (r1); argument-2 shall be of class alphabetic or alphanumeric and one character position in
    /// length (r2 — the alphanumeric SUBSTITUTION character). NATIONAL-OF (§2023:15.66.3): argument-1 shall be of
    /// class alphabetic or alphanumeric (r1) and shall not be a zero-length literal (r3); argument-2 shall be
    /// of category national and one character in length (r2 — the national substitution character). Class
    /// alphanumeric spans the alphanumeric, alphanumeric-edited, and numeric-edited categories (§2023:8.4.2 table 2);
    /// the checks fire on the statically classifiable shapes and skip shapes with no fixed class.</summary>
    internal void CheckRepertoireArgs(IntrinsicSig sig, List<BoundOperand> args)
    {
        using var _ = ctx.Edition.On(args[0]);
        bool toNat = sig.Id == IntrinsicFunction.NationalOf;

        // §2014:15.61.2 rule 3 has the rule and §2002:15.53.2 has not: COBOL 2002 has no zero-length literal, which COBOL0900 says of the literal itself.
        if (toNat && ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ZeroLengthLiteral2014) && args[0] is BoundStringLiteral { IsZeroLength: true })
            ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION NATIONAL-OF: argument-1 shall not be a zero-length "
                + "literal (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.66.3 AR3") + ")");

        // ⛔ CLASS, NOT CATEGORY: every rule below but NATIONAL-OF's argument-2 is worded "class", and
        // §2023:8.5.2.1 Table 2 splits numeric-edited between alphanumeric (usage display) and national (usage national)
        // and puts national-edited in national — which the CATEGORY cannot see: reading it would refuse a national
        // numeric-edited item as DISPLAY-OF's argument-1 and admit it as NATIONAL-OF's. The one class
        // answer is IntrinsicArgumentRules.ClassOf read through TableTwoClass, as every other class-worded screen does.
        if (IntrinsicArgumentRules.ClassOf(args[0]) is { } k1)
        {
            CobolClass c1 = IntrinsicArgumentRules.TableTwoClass(k1);
            if (!toNat && c1 is not CobolClass.National)
                ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION DISPLAY-OF: argument-1 shall be of class national "
                    + "(" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.26.3 AR1") + ") — FUNCTION NATIONAL-OF is the alphanumeric→national conversion");
            else if (toNat && c1 is not (CobolClass.Alphabetic or CobolClass.Alphanumeric))
                ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION NATIONAL-OF: argument-1 shall be of class alphabetic "
                    + "or alphanumeric (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.66.3 AR1") + ") — FUNCTION DISPLAY-OF is the national→alphanumeric "
                    + "conversion");
        }

        if (args.Count < 2) return;
        using var substitution = ctx.Edition.On(args[1]);
        if (!toNat && IntrinsicArgumentRules.ClassOf(args[1]) is { } k2)
        {
            if (IntrinsicArgumentRules.TableTwoClass(k2) is not (CobolClass.Alphabetic or CobolClass.Alphanumeric))
                ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION DISPLAY-OF: argument-2 (the substitution character) "
                    + "shall be of class alphabetic or alphanumeric (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.26.3 AR2") + ")");
        }
        else if (toNat && IntrinsicResultType.OperandCategory(args[1]) is { } c2)
        {
            if (c2 is not PicCategory.National)
                ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION NATIONAL-OF: argument-2 (the substitution character) "
                    + "shall be of category national (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.66.3 AR2") + ")");
        }
        if (OperandWidth.KnownWidth(args[1]) is { } w && w != 1)
            ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, $"FUNCTION {sig.Name}: argument-2 (the substitution character) "
                + $"shall be one character position in length, not {w} "
                + $"({IntrinsicCitations.Rule(ctx.Edition.Edition, toNat ? "§2023:15.66.3 AR2" : "§2023:15.26.3 AR2")})");
    }

    /// <summary>BASECONVERT argument rules (§2023:15.12.3 AR1 and AR2), the COMPILE-TIME halves; the run-time twins (the
    /// digit screen, a data-item base's range and equality, and the below-11 rule under a data-item base) live in
    /// <c>CobolIntrinsics.BaseConvert</c>.
    /// <list type="bullet">
    ///   <item>Argument-1 "shall be a usage display or national data item or literal" — the
    ///   <see cref="IntrinsicArgumentRules.StaticUsageOf"/> axis (a COMP or PACKED item's storage is not a digit string;
    ///   the same reader the CONVERT usage screens ride).</item>
    ///   <item>"if the base specified in argument-2 is less than 11, shall also be an unsigned integer data item or literal" —
    ///   asked here when argument-2 is a literal, through <see cref="IntrinsicArgumentRules.UnsignedIntegerItemOrLiteralViolation"/>.
    ///   The rule names a kind of operand: an alphanumeric or national literal or item is refused whatever its characters
    ///   (an integer literal is a numeric literal, §2023:8.3.3.3.2), as are a signed, scaled, floating-point or
    ///   numeric-edited item and a signed or non-integer literal.</item>
    ///   <item>Argument-2 and argument-3 "shall be positive nonzero numeric integer literals or data items with unequal values
    ///   in the range 2 to 16": every literal violation of the values is flagged at compile time per §2023:4.2.2 (a literal
    ///   base outside 2..16, two equal literal bases). The class half of that sentence (numeric, integer, "integer literals or
    ///   data items", a literal with a decimal point included) is the row's schema and its
    ///   <see cref="ArgPredicateKind.IntegerDataItemOrLiteralOnly"/> predicate, screened by <see cref="IntrinsicCallTail.CheckArgumentClasses"/>
    ///   before this method runs.</item>
    ///   <item>AR2: "The characters used in argument-1 shall be digits in the range appropriate to the base indicated by
    ///   argument-2" — when both are literals the characters are known, and the one digit rule
    ///   (<c>CobolIntrinsics.BaseConvertDigitViolation</c>, the screen the run time applies) flags them here.</item>
    /// </list></summary>
    internal void CheckBaseConvertArgs(List<BoundOperand> args)
    {
        using var _ = ctx.Edition.On(args.Count > 0 ? args[0] : null);
        bool usageRefused = false;
        if (args.Count > 0 && IntrinsicArgumentRules.StaticUsageOf(args[0]) is { } u
            && u is not (Usage.Display or Usage.National))
        {
            usageRefused = true;
            ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: argument-1 shall be a usage display or "
                + $"national data item or literal, not usage {UsageFamilies.UsageWord(u)} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + ")");
        }

        var s2 = StaticIntLiteral(args, 1);
        var s3 = StaticIntLiteral(args, 2);
        if (s2 is { } r2 && r2.Value is < 2 or > 16)
            using (ctx.Edition.On(args[1]))
                ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: argument-2 shall be in the range 2 to 16, "
                    + $"not {r2.Text} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + "; §2023:4.2.2 — a literal violation is flagged at compile time)");
        if (s3 is { } r3 && r3.Value is < 2 or > 16)
            using (ctx.Edition.On(args[2]))
                ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: argument-3 shall be in the range 2 to 16, "
                    + $"not {r3.Text} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + "; §2023:4.2.2 — a literal violation is flagged at compile time)");
        // Equal VALUES, not equal saturated bounds: two different over-range literals both read as HostLimit.
        if (s2 is { Beyond: false } e2 && s3 is { Beyond: false } e3 && e2.Value == e3.Value)
            using (ctx.Edition.On(args[2]))
                ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: argument-2 and argument-3 shall have "
                    + $"unequal values — both are {e2.Value} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + ")");
        // A base that is a data item or a function is the run time's: the call carries argument-1's kind
        // (BoundIntrinsicCall.BaseConvertIntegerSource) and the run time asks the rule of the base's value.
        if (usageRefused || args.Count == 0 || s2 is not { Beyond: false, Value: >= 2 and <= 16 } b2) return;
        if (b2.Value < 11 && IntrinsicArgumentRules.UnsignedIntegerItemOrLiteralViolation(args[0], ctx.Edition.Edition) is { } why)
        {
            ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: when the base in argument-2 is less than "
                + $"11, argument-1 shall be an unsigned integer data item or literal; argument-1 {why} ("
                + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + ")");
            return;
        }
        // AR2 over a literal argument-1: its characters are known at compile time. A numeric literal's characters are its
        // digits as written (the string-argument visitor passes them so). ZERO is the digit 0, valid in every base.
        string? characters = args[0] switch
        {
            BoundStringLiteral { NoValue: false } sl => sl.Value,
            BoundNumericLiteral { FunctionValue: false } nl when NumericLiteral.IsIntegerLiteralForm(nl.Text) && NumericLiteral.IsUnsignedForm(nl.Text) => nl.Text,
            _ => null,
        };
        if (characters is not null && CobolIntrinsics.BaseConvertDigitViolation(characters, b2.Value) is { } bad)
            ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, $"FUNCTION BASECONVERT: argument-1 {bad} ("
                + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR2") + "; §2023:4.2.2 — a literal violation is flagged at compile time)");
    }

    /// <summary>The statically known integer value of argument <paramref name="i"/> — a plain numeric literal
    /// only (a data item or expression is runtime territory); null when absent or not an integer literal. Read
    /// through THE ONE integer-literal reader: a <c>long.TryParse</c> answered "not an integer
    /// literal" for a 20-to-31-digit base, and the compile-time range screen was skipped. <c>Value</c> is the host
    /// value (saturated when <c>Beyond</c>); a diagnostic quotes <c>Text</c>, the literal as written.</summary>
    private static (int Value, bool Beyond, string Text)? StaticIntLiteral(IReadOnlyList<BoundOperand> args, int i) =>
        i < args.Count && args[i] is BoundNumericLiteral nl
        && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(nl.Text, out int v, out bool beyond)
            ? (v, beyond, nl.Text) : null;
}
