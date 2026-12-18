// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The typed, <c>nameof</c>-anchored façade over the emitted runtime surface (P7 Step 4b;
/// DESIGN-codegen-backend §3): every C# fragment that names a runtime member routes through here, so a runtime
/// rename breaks THIS file at compile time instead of silently mis-emitting text. The guard test
/// (<c>tests/WiseOwl.Cobol.Tests.Characterization/RuntimeApiGuardTests.cs</c>) forbids a bare <c>Cobol*.</c> access in
/// every other CodeGen file but the anchored writers it names.
/// </summary>
internal static class RuntimeApi
{
    // ── The CALL-site exception carrier (ISO §2023:14.9.4.4 GR3h/GR3i). Its two classification
    //    predicates are asked in BOTH directions, and both route here so the runtime member is named once:
    //    at COMPILE time to split the statement's enabled name set into catch arms, and as EMITTED TEXT in the
    //    arm that must test the raised name at run time. ──

    /// <summary>ISO §2023:14.9.4.4 GR3h item 1's family partition — "if the exception condition is any of the
    /// EC-PROGRAM or EC-EXTERNAL exception conditions" — asked at COMPILE time over one enabled name.</summary>
    public static bool CallEcIsProgramOrExternal(string ec) => CobolCallException.IsProgramOrExternal(ec);

    /// <summary>Can a <see cref="CobolCallException"/> actually raise <paramref name="ec"/>? A COMPILE-time
    /// question: an enabled name with no raise site on this carrier would contribute a catch-filter disjunct
    /// that can never be true (<see cref="CobolCallException.CarriedNames"/>).</summary>
    public static bool CallEcIsCarried(string ec) => CobolCallException.CanCarry(ec);

    // ── Numeric (CobolNum) ──

    // ── A numeric function's returned value under DISPLAY's decimal device form (DOC-A.1-92) ─────────────

    /// <summary>Encode an unscaled value as the BYTES the item occupies at a byte boundary — the record/group
    /// image, a file record, a SORT key window, a Tier-B REDEFINES backing (<c>CobolNum.FormatImage</c>,
    /// DESIGN §14.4). Zoned items render exactly as <see cref="NumFormatDisplay"/>; BINARY and PACKED
    /// render their radix-2 / BCD bytes.</summary>
    public static string NumFormatImage(string value, string profile) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.FormatImage)}({value}, {profile})";

    /// <summary>⛔ THE BOOLEAN CLASS CONDITION — <c>CobolClass.IsBoolean</c> (ISO §2023:8.8.4.4.4 GR3e): "the
    /// condition is true if the content of the data item referenced by identifier-1 consists entirely of the
    /// boolean values '0' and '1'", with GR1's zero-length FALSE already on it. Anchored here rather than
    /// emitted bare because it is the class condition's NEWEST alternative; its three ALPHABETIC siblings are
    /// <see cref="ClassIsAlphabetic"/>, <see cref="ClassIsAlphabeticUpper"/> and <see cref="ClassIsAlphabeticLower"/>.</summary>
    public static string ClassIsBoolean(string value) =>
        $"{nameof(CobolClass)}.{nameof(CobolClass.IsBoolean)}({value})";

    /// <summary>⛔ THE FLOATING-POINT CLASS CONDITIONS — <c>CobolFloatClass.Is</c> over a float carrier read (ISO
    /// §2023:8.8.4.4.4 GR3g to GR3m and GR3n). <paramref name="carrier"/> is the item's OWN
    /// <c>float</c>/<c>double</c> field, never a widened value: a binary32 → binary64 widening quiets a signaling
    /// NaN.</summary>
    public static string FloatClass(string carrier, FloatClassTest test) =>
        $"{nameof(CobolFloatClass)}.{nameof(CobolFloatClass.Is)}({carrier}, {nameof(FloatClassTest)}.{test})";

    /// <summary>The <see cref="FloatClass"/> twin for a float item stored as its IEEE window image —
    /// <c>CobolFloatClass.IsImage</c>, which reads the image's raw bits.</summary>
    public static string FloatClassImage(string image, string profile, FloatClassTest test) =>
        $"{nameof(CobolFloatClass)}.{nameof(CobolFloatClass.IsImage)}({image}, {profile}, {nameof(FloatClassTest)}.{test})";

    // ── Strings (CobolString) ──

    /// <summary>The alphanumeric MOVE-rules store (left-justify, right space-fill/truncate) —
    /// <c>CobolString.Store</c>.</summary>
    public static string StrStore(string value, string width) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Store)}({value}, {width})";

    /// <summary>The DYNAMIC LENGTH receiving store (ISO §2023:8.5.1.10.4 — replace, truncate on the right at the
    /// maximum size, NO padding) — <c>CobolDynString.Store</c>. <paramref name="limit"/> is the item's
    /// §2023:8.5.1.10.1 MAXIMUM SIZE (<c>DataItem.DynMaxSize</c>, from <c>CobolDynString.MaxSizeOf</c>) — always a real
    /// character count, never a "-1 = no LIMIT phrase" sentinel.</summary>
    public static string DynStore(string value, string limit) =>
        $"{nameof(CobolDynString)}.{nameof(CobolDynString.Store)}({value}, {limit})";

    /// <summary>CONTINUE AFTER n SECONDS (ISO §2023:14.9.9.4 GR1) — the timed pause for an interval carried as ONE value: a
    /// binary64 or a standard-decimal <c>CobolDec</c>. A negative interval sets the nonfatal
    /// EC-CONTINUE-LESS-THAN-ZERO when checking is enabled — <c>CobolTiming.ContinueAfter(seconds, check)</c>.</summary>
    public static string ContinueAfter(string seconds, string checkLessThanZero) =>
        $"{nameof(CobolTiming)}.{nameof(CobolTiming.ContinueAfter)}({seconds}, {checkLessThanZero})";

    /// <summary>The interval of CONTINUE AFTER's value carried as ONE value (a binary64 or a standard-decimal <c>CobolDec</c>) — the shared
    /// <c>CobolTiming.Interval(seconds)</c> a RECEIVE's wait reads (DESIGN-message-control.md §0 Q5).</summary>
    public static string TimingInterval(string seconds) =>
        $"{nameof(CobolTiming)}.{nameof(CobolTiming.Interval)}({seconds})";

    /// <summary>The scaled-integer interval — <c>CobolTiming.Interval(unscaled, scale)</c>.</summary>
    public static string TimingIntervalScaled(string unscaledOfCarrierType, string scale) =>
        $"{nameof(CobolTiming)}.{nameof(CobolTiming.Interval)}({unscaledOfCarrierType}, {scale})";

    /// <summary>Set the run-unit termination status passed to the OS as the process exit code (ISO §2023:14.9.42.4 GR5 /
    /// §2023:14.9.18.4 GR10) — <c>RunUnit.SetExitStatus(status)</c>.</summary>
    public static string SetExitStatus(string status) =>
        $"{nameof(RunUnit)}.{nameof(RunUnit.SetExitStatus)}({status})";

    // ── Editing (CobolEdit) ──

    /// <summary>Edit a numeric value into a PICTURE mask — <c>CobolEdit.Format</c>. <paramref name="cfgArgs"/> is
    /// the per-item editing-config suffix (<see cref="Emit.EmitContext.EditCfg"/>), possibly empty.</summary>
    public static string EditFormat(string value, string scale, string maskLiteral, string cfgArgs) =>
        $"{nameof(CobolEdit)}.{nameof(CobolEdit.Format)}({value}, {scale}, {maskLiteral}{cfgArgs})";


    /// <summary>The floating-point numeric-edited form's entry (unchecked and checked method names and the leading
    /// value arguments) for a value's carrier — ONE choice for <see cref="EditTryFormatFloat"/>, total over <see cref="Emit.NumXCarrier"/> (the <see cref="FloatResultantEntry"/>
    /// shape). The unsigned-wide carrier takes its own distinctly named entries (so a <c>UInt128</c> is never handed to the <c>Int128</c> overload, as a MOVE or an
    /// arithmetic store of a 16-byte unsigned COMP-5 item into a floating-point edited receiver would otherwise do).</summary>
    private static (string Store, string Try, string Args) FloatEditEntry(Emit.NumX value) => value.Carrier switch
    {
        // An engine-produced approximation (a function's returned value, a non-integer power) is its SHORTEST ROUND-TRIP
        // decimal - 0.3 is +3.0000000000000000E-01, not the binary expansion's +2.9999999999999998E-01 - exactly as
        // beside an operator (CobolDec.FromApproximation); only a floating-point DATA ITEM is read by its
        // exact binary value (the Binary64 arm below).
        Emit.NumXCarrier.Binary64 when value.Approximate =>
            (nameof(CobolEdit.FormatFloatStore), nameof(CobolEdit.TryFormatFloat), DecFromApproximation(value.Expr)),
        Emit.NumXCarrier.Binary64 or Emit.NumXCarrier.Sdidi =>
            (nameof(CobolEdit.FormatFloatStore), nameof(CobolEdit.TryFormatFloat), value.Expr),
        Emit.NumXCarrier.UnsignedWide =>
            (nameof(CobolEdit.FormatFloatStoreU), nameof(CobolEdit.TryFormatFloatU), $"{value.Expr}, {value.Scale}"),
        Emit.NumXCarrier.Scaled =>
            (nameof(CobolEdit.FormatFloatStore), nameof(CobolEdit.TryFormatFloat), $"{value.Expr}, {value.Scale}"),
        var c => throw new InvalidOperationException($"no floating-point edited entry for the {c} carrier"),
    };

    /// <summary>A locale-name reference rendered for a runtime call: the L1-normalized tag as a string literal,
    /// or <c>null</c> for the current-locale form (the runtime resolves the category's current locale at use —
    /// §2023:13.18.40.5 GR11 / §2023:14.6.6 GR6). The ONE renderer of a <see cref="Binding.Model.LocaleRef"/> argument.</summary>
    public static string LocaleTagArg(Binding.Model.LocaleRef locale) =>
        locale.Tag is { } t ? Emit.EmitText.CsLiteral(t) : "null";

    /// <summary>The CORRECTLY-ROUNDED scaled-value→double conversion — <c>CobolFloat.ScaledToDouble</c> (the ONE conversion <c>NumericRenderer.Real</c> emits for a scaled float-lane argument).</summary>
    public static string ScaledToDouble(string unscaled, int scale) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.ScaledToDouble)}({unscaled}, {scale})";

    /// <summary>The CORRECTLY-ROUNDED scaled-value→binary32 conversion, ONE rounding — <c>CobolFloat.ScaledToSingle</c>,
    /// the twin of <see cref="ScaledToDouble"/> for a binary32 receiver.</summary>
    public static string ScaledToSingle(string unscaled, int scale) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.ScaledToSingle)}({unscaled}, {scale})";

    /// <summary>A floating-point literal as the EXACT standard-decimal operand (ISO §2023:8.8.1.5.2 GR1 — the literal's
    /// value, significand × 10^exponent, lifted through the ONE range-checking funnel <c>CobolDec.FromParsed</c>; a
    /// 35/36-digit significand rounds to decimal128's 34 under the intermediate rounding mode). Under STANDARD-DECIMAL
    /// arithmetic this replaces the binary64 form a floating literal takes natively (D16), so a 20-digit significand or
    /// a 4-digit exponent reaches the intermediate exactly.</summary>
    public static string DecFromParsedLiteral(Int128 sig, int exp10, string modeExpr) =>
        $"CobolDec.FromParsed({Emit.EmitText.IntLiteral(sig.ToString())}, {exp10}, {modeExpr})";

    /// <summary>The trailing <c>edits:</c> named argument for a numeric-edited store carrying PICTURE EDITING
    /// phrases (ISO §2023:13.18.40.2 Format 1) — the resolved render rules serialized as a
    /// <c>CobolEdit.EditRule[]</c>. Empty for every non-editing item, so the generated code of an ordinary program
    /// is byte-identical. ⛔ Edited stores do NOT append it themselves: <see cref="Emit.EmitContext.EditCfg"/>
    /// carries it, so every fixed- AND floating-point edited call site gets it from the one producer.
    /// <para>literal-2 / literal-3 / literal-1 travel as STRING literals (§2023:13.18.40.3 SR9 allows 50 characters)
    /// and the FLOATING flag travels beside them, because §2023:13.18.40.5 GR6 makes an extended editing sign
    /// control symbol a floating insertion symbol and only the binder saw the character-string that decides it.</para></summary>
    public static string EditsArg(IReadOnlyList<CobolEdit.EditRule>? rules)
    {
        if (rules is null || rules.Count == 0) return "";
        static string Ch(char c) => CSharpLiteral.Format(c, quote: true);
        static string Str(string s) => CSharpLiteral.Format(s, quote: true);
        string items = string.Join(", ", rules.Select(r =>
            $"new {nameof(CobolEdit)}.{nameof(CobolEdit.EditRule)}({Ch(r.Char1)}, {Str(r.Neg)}, {Str(r.Pos)}, "
            + $"{(r.SimpleInsertion ? "true" : "false")}, {(r.Floating ? "true" : "false")})"));
        return $", edits: new {nameof(CobolEdit)}.{nameof(CobolEdit.EditRule)}[] {{ {items} }}";
    }

    /// <summary>The §2023:15.3 integer-argument landing — <c>CobolIntrinsics.IntegerArg</c>, which RAISES on a
    /// value outside the <c>long</c> range instead of letting an unchecked cast wrap it past the function's own
    /// range guard. A double-typed twin takes a distinct name, not an overload — an
    /// integer literal converts to both carriers and would be a CS0121 ambiguity).</summary>
    public static string IntegerArg(string value) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArg)}({value})";

    /// <summary>The CLAMPING binary64 intake of a total integer argument whose function answers the same past a bound —
    /// <c>CobolIntrinsics.IntegerArgSaturatingReal</c>: its integer on the <c>Int128</c> carrier, clamped rather than
    /// raised past the carrier. Only <c>IntrinsicRenderer.IntArgWideSaturating</c> may emit it.</summary>
    public static string IntegerArgSaturatingReal(string value) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgSaturatingReal)}({value})";

    /// <summary>The SDIDI twin of <see cref="IntegerArgSaturatingReal"/> — <c>CobolIntrinsics.IntegerArgSaturatingDec</c>,
    /// for the same arms and emitted from the same one renderer member.</summary>
    public static string IntegerArgSaturatingDec(string value) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgSaturatingDec)}({value})";

    /// <summary>The §2023:15.3 type-6 intake of an SDIDI operand that STAYS on the SDIDI — <c>CobolIntrinsics.IntegerArgUnboundedDec</c>:
    /// the integrality test, then the integer as a <c>CobolDec</c>, never landed on <c>Int128</c> (an SDIDI integer
    /// reaches far past it). Only <c>IntrinsicRenderer.RawArg</c> emits it.</summary>
    public static string IntegerArgUnboundedDec(string value) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgUnboundedDec)}({value})";

    /// <summary>⛔ THE RUN-TIME CHECK OF AN UNDECIDED INTEGER ARGUMENT (kb/Work PB5889), one landing per carrier kind of
    /// <see cref="IntegerArgOf"/> and the wide and run-time-scaled exact forms: <c>CobolIntrinsics.CheckedIntegerArgument*</c>, which
    /// returns the value unchanged after naming <paramref name="site"/>'s function and argument if it is not an integer.</summary>
    public static string CheckedIntegerArgument(IntegerArgCarrier carrier, string value, int scale, IntegerArgumentSite site) => carrier switch
    {
        IntegerArgCarrier.Real => $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentReal)}({value}, {site})",
        IntegerArgCarrier.Dec => $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentDec)}({value}, {site})",
        IntegerArgCarrier.Scaled => $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentScaled)}({value}, {scale}, {site})",
        _ => throw new ArgumentOutOfRangeException(nameof(carrier)),
    };

    /// <summary>The check of <see cref="CheckedIntegerArgument"/> on the exact wide carrier at <paramref name="scale"/>.</summary>
    public static string CheckedIntegerArgumentWide(string value, int scale, IntegerArgumentSite site) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentWide)}({value}, {scale}, {site})";

    /// <summary>The check of <see cref="CheckedIntegerArgument"/> on the run-time-scaled exact form.</summary>
    public static string CheckedIntegerArgumentExact(string value, IntegerArgumentSite site) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentExact)}({value}, {site})";

    /// <summary>Where a run-time integer check stands (kb/Work PB5889): the function and the argument's 1-based position, rendered as
    /// the check's trailing arguments. What a failure does is the activation's edition's, decided at run time by the one answer to
    /// every broken argument rule (<c>ExceptionEngine.ArgumentError</c>), never by the site. A function name is a
    /// catalogued intrinsic name (letters, digits and hyphens), so it needs no escape.</summary>
    internal readonly record struct IntegerArgumentSite(string Function, int Argument)
    {
        public override string ToString() => $"\"{Function}\", {Argument}";
    }

    /// <summary>⛔ THE ONE SPELLING OF THE POSITION READ'S USE: <c>CobolPosition&lt;PositionUse.Subscript&gt;</c>
    /// (§2023:8.4.2.3.4 GR1b, EC-BOUND-SUBSCRIPT) or <c>CobolPosition&lt;PositionUse.RefMod&gt;</c> (§2023:8.4.3.3.4 GR5,
    /// EC-BOUND-REF-MOD) — the one runtime read, specialized by the Table 13 condition its use raises.</summary>
    private static string PositionOf(bool refMod) =>
        $"{nameof(CobolPosition)}<{nameof(PositionUse)}.{(refMod ? nameof(PositionUse.RefMod) : nameof(PositionUse.Subscript))}>";

    /// <summary>The operand carriers an integer-argument intake is total over (<see cref="IntegerArgOf"/>): the
    /// exact scaled <c>Int128</c>, the SDIDI, and binary64 — the unsigned-wide lane funnels into the first through
    /// <c>NumericRenderer.DeU</c> before it reaches the intake.</summary>
    public enum IntegerArgCarrier { Scaled, Dec, Real }

    /// <summary>⛔ THE argument-1 domain screen (ISO §2023:15.3 AR14) — <c>CobolIntrinsics.DomainScaled</c>
    /// / <c>DomainDec</c> / <c>DomainReal</c> over the operand on its OWN carrier, returning the binary64 the body
    /// computes on. The carrier picks the overload by NAME (an integer expression converts to Int128 and to double
    /// alike — CS0121): the exact scaled integer at its scale, the SDIDI, or a binary64 that is already the value.
    /// A UInt128 operand (a 16-byte unsigned COMP-5, scale 0) is its own double's integer, which no correctly-rounded
    /// conversion moves across −1, 0 or +1, so it takes the binary64 arm.</summary>
    public static string DomainArg(Emit.NumX x, WiseOwl.Cobol.Compiler.Binding.IntrinsicDomain domain, string function, string rule)
    {
        string tail = DomainTail(domain, function, rule);
        return x.Dec ? $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainDec)}({x.Expr}, {tail})"
            : x.Real || x.U ? $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainReal)}({Emit.NumericRenderer.Real(x)}, {tail})"
            : $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainScaled)}((Int128)({x.Expr}), {x.Scale}, {tail})";
    }

    /// <summary>The SAME screen over an SDIDI operand whose body takes the carrier UNNARROWED
    /// (<c>IntrinsicRenderer.WholeRangeBodies</c>) — <c>CobolIntrinsics.DomainDecAdmitted</c>, which
    /// shares <c>DomainDec</c>'s predicate and returns the admitted <c>CobolDec?</c> (null = rejected) instead of
    /// its binary64.</summary>
    public static string DomainArgAdmitted(Emit.NumX x, WiseOwl.Cobol.Compiler.Binding.IntrinsicDomain domain, string function, string rule) =>
        x.Dec
            ? $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainDecAdmitted)}({x.Expr}, {DomainTail(domain, function, rule)})"
            : throw new InvalidOperationException("DomainArgAdmitted screens an SDIDI operand only");

    /// <summary>The SAME screen over an EXACT WIDE operand (<c>NumX.Wide</c>) whose body takes it unnarrowed —
    /// <c>CobolIntrinsics.DomainWideAdmitted</c>, sharing the predicate of <see cref="DomainArgAdmitted"/>'s and returning the
    /// admitted <c>CobolWide?</c> (null = rejected).</summary>
    public static string DomainWideAdmitted(string wide, int scale, WiseOwl.Cobol.Compiler.Binding.IntrinsicDomain domain, string function, string rule) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainWideAdmitted)}({wide}, {scale}, {DomainTail(domain, function, rule)})";

    private static string DomainTail(WiseOwl.Cobol.Compiler.Binding.IntrinsicDomain domain, string function, string rule) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.ArgumentDomain)}.{domain}, "
        + $"{Emit.EmitText.CsLiteral(function)}, {Emit.EmitText.CsLiteral(rule)}";

    /// <summary>An SDIDI intermediate landed to an unscaled value — the instance <c>CobolDec.ToUnscaled</c> (the
    /// UNCHECKED §2023:14.7 final transfer: MOVE, alignment, an arithmetic store with no size-error checking).</summary>
    public static string DecToUnscaled(string decExpr, string scale, CobolRounding mode) =>
        $"({decExpr}).{nameof(CobolDec.ToUnscaled)}({scale}, {RoundingText(mode)})";

    /// <summary>SDIDI exponentiation (ISO §2023:8.8.1.5.4; P10 Step 12) — <c>CobolDec.Pow</c>. <paramref name="mode"/>
    /// is the pre-rendered INTERMEDIATE ROUNDING fragment (<c>CobolRounding.X</c>).</summary>
    public static string DecPow(string baseOperand, string expOperand, string mode, bool standardIntermediate = false) =>
        $"{nameof(CobolDec)}.{(standardIntermediate ? nameof(CobolDec.PowStandard) : nameof(CobolDec.Pow))}({baseOperand}, {expOperand}, {mode})";

    /// <summary>The FINAL TRANSFER of a native product past the Int128 carrier — <c>CobolDec.MulAtScale</c>:
    /// the exact product rounded once to <paramref name="resultScale"/> with <paramref name="mode"/>,
    /// as an unscaled Int128 at that scale. <paramref name="checkedTransfer"/> is the statement's ON SIZE ERROR /
    /// EC-SIZE checking (PROHIBITED raises only when it is on).</summary>
    public static string DecMulAtScale(string left, int leftScale, string right, int rightScale, int resultScale,
                                       CobolRounding mode, bool checkedTransfer) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.MulAtScale)}({left}, {leftScale}, {right}, {rightScale}, {resultScale}, "
        + $"{RoundingText(mode)}, {(checkedTransfer ? "true" : "false")})";

    /// <summary>A NESTED native quotient formed on the SDIDI — <c>CobolDec.DivTruncatedToOdd</c>: the quotient truncated at
    /// <paramref name="resultScale"/>, held to 34 digits by round-to-odd, the same value the scaled and wide lanes form.</summary>
    public static string DecDivTruncatedToOdd(string leftOperand, string rightOperand, int resultScale) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.DivTruncatedToOdd)}({leftOperand}, {rightOperand}, {resultScale})";

    /// <summary>The trailing significand argument of the two final-transfer quotients: a FLOATING-POINT EDITED receiver's significand digits,
    /// omitted for every other receiver (0, the callee's default).</summary>
    private static string FloatSignificandArg(int floatSignificandDigits) => floatSignificandDigits > 0 ? $", {floatSignificandDigits}" : "";

    /// <summary>The FINAL-TRANSFER native quotient of two SDIDI values — <c>CobolDec.DivFinal</c>: round-to-odd at 34 digits, so the
    /// receiver's one rounding is the exact quotient's; PROHIBITED screens it as every SDIDI intermediate is. A
    /// floating-point edited receiver whose significand passes 32 digits widens the reduction to its significand plus two.</summary>
    public static string DecDivFinal(string leftOperand, string rightOperand, string modeExpr, int floatSignificandDigits) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.DivFinal)}({leftOperand}, {rightOperand}, {modeExpr}{FloatSignificandArg(floatSignificandDigits)})";

    /// <summary>The negation of an SDIDI value, its operand evaluated once — <c>CobolDec.Negate</c>.</summary>
    public static string DecNegate(string operand) => $"{nameof(CobolDec)}.{nameof(CobolDec.Negate)}({operand})";

    // ── An SDIDI value WITH THE PRECISION its operands carry, when only the run time knows it (CobolDecWithPrecision) — the form a nested quotient reads the precision of.

    /// <summary>An SDIDI value whose precision is the fraction digits it is held at — <c>CobolDecWithPrecision.Own</c>.</summary>
    public static string DecOwnPrecision(string value) =>
        $"{nameof(CobolDecWithPrecision)}.{nameof(CobolDecWithPrecision.Own)}({value})";

    /// <summary>An SDIDI value paired with the precision the compiler knows.</summary>
    public static string DecWithKnownPrecision(string value, int precision) =>
        $"new {nameof(CobolDecWithPrecision)}({value}, {precision})";

    /// <summary>A sum, difference or product of two precision-carrying values — <c>CobolDecWithPrecision.Add</c> /
    /// <c>Sub</c> / <c>Mul</c> at the INTERMEDIATE ROUNDING mode.</summary>
    public static string DecWithPrecisionOperation(char op, string left, string right, string modeExpr) =>
        $"{nameof(CobolDecWithPrecision)}.{op switch
        {
            '+' => nameof(CobolDecWithPrecision.Add),
            '-' => nameof(CobolDecWithPrecision.Sub),
            '*' => nameof(CobolDecWithPrecision.Mul),
            _ => throw new ArgumentOutOfRangeException(nameof(op), op, "a precision-carrying operation is +, - or *"),
        }}({left}, {right}, {modeExpr})";

    /// <summary>The negation of a precision-carrying value — <c>CobolDecWithPrecision.Negate</c>.</summary>
    public static string DecWithPrecisionNegate(string operand) =>
        $"{nameof(CobolDecWithPrecision)}.{nameof(CobolDecWithPrecision.Negate)}({operand})";

    /// <summary>A NESTED native quotient over an operand whose precision only the run time knows —
    /// <c>CobolDecWithPrecision.DivTruncatedToOdd</c>: the same truncated quotient as <see cref="DecDivTruncatedToOdd"/>, at
    /// the working scale <c>CobolNum.NestedQuotientScale</c> takes from <paramref name="receiverScale"/> and the operands'
    /// run-time precision.</summary>
    public static string DecWithPrecisionDivTruncatedToOdd(string left, string right, int receiverScale) =>
        $"{nameof(CobolDecWithPrecision)}.{nameof(CobolDecWithPrecision.DivTruncatedToOdd)}({left}, {right}, {receiverScale})";

    /// <summary>The SDIDI value of a precision-carrying expression.</summary>
    public static string DecWithPrecisionValue(string pair) => $"{pair}.{nameof(CobolDecWithPrecision.Value)}";

    // ── The EXACT WIDE intermediate (CobolWide) — one spelling per operation, so the renderer never
    //    writes the runtime type's member names out for itself.

    /// <summary>An <c>Int128</c>-lane value lifted into the exact wide form (same unscaled magnitude; the caller tracks the scale).</summary>
    public static string WideFrom(string int128Expr) => $"{nameof(CobolWide)}.{nameof(CobolWide.From)}({int128Expr})";

    /// <summary>An unsigned-wide (<c>UInt128</c>) value lifted into the exact wide form (<c>CobolWide.FromUnsigned</c>).</summary>
    public static string WideFromUnsigned(string uint128Expr) => $"{nameof(CobolWide)}.{nameof(CobolWide.FromUnsigned)}({uint128Expr})";

    /// <summary>The §2023:15.3 type-6 intake of an exact wide argument: its integer at scale 0, on the wide form, behind
    /// the one integrality test (<c>CobolIntrinsics.IntegerArgWide</c>).</summary>
    public static string IntegerArgWide(string wide, int scale) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgWide)}({wide}, {scale})";

    /// <summary>The exact product of two wide values (the caller adds the scales).</summary>
    public static string WideMul(string left, string right) =>
        $"{nameof(CobolWide)}.{nameof(CobolWide.Mul)}({left}, {right})";

    /// <summary>The exact power of a wide value to a compile-time integer exponent ≥ 1 (the caller multiplies the scale by
    /// <paramref name="exponent"/>).</summary>
    public static string WidePow(string wide, int exponent) =>
        $"{nameof(CobolWide)}.{nameof(CobolWide.Pow)}({wide}, {exponent})";

    /// <summary>The quotient of two wide values TRUNCATED at <paramref name="resultScale"/> (<c>CobolWide.DivTruncated</c>):
    /// a nested quotient whose digit bound passes the Int128 lane.</summary>
    public static string WideDivTruncated(string left, int leftScale, string right, int rightScale, int resultScale) =>
        $"{nameof(CobolWide)}.{nameof(CobolWide.DivTruncated)}({left}, {leftScale}, {right}, {rightScale}, {resultScale})";

    /// <summary>A wide value aligned UP by <paramref name="digits"/> decimal places (× 10^digits).</summary>
    public static string WideUp(string wide, int digits) =>
        digits == 0 ? wide : $"{nameof(CobolWide)}.{nameof(CobolWide.Up)}({wide}, {digits})";

    /// <summary>The exact sum (<paramref name="subtract"/> false) or difference of two wide values at one scale.</summary>
    public static string WideAdditive(string left, bool subtract, string right) =>
        $"{nameof(CobolWide)}.{(subtract ? nameof(CobolWide.Sub) : nameof(CobolWide.Add))}({left}, {right})";

    public static string WideNegate(string wide) => $"{nameof(CobolWide)}.{nameof(CobolWide.Negate)}({wide})";

    /// <summary>The exact comparison (−1/0/+1) of two scaled wide values.</summary>
    public static string WideCompare(string left, int leftScale, string right, int rightScale) =>
        $"{nameof(CobolWide)}.{nameof(CobolWide.Compare)}({left}, {leftScale}, {right}, {rightScale})";

    /// <summary>The FINAL TRANSFER of an exact wide value: rounded once from <paramref name="scale"/> to
    /// <paramref name="toScale"/> with <paramref name="mode"/>, as an unscaled Int128 at <paramref name="toScale"/>
    /// (<c>CobolWide.ToUnscaled</c>; <paramref name="checkedTransfer"/> as <see cref="DecMulAtScale"/>).</summary>
    public static string WideToUnscaled(string wide, int scale, int toScale, CobolRounding mode, bool checkedTransfer) =>
        $"({wide}).{nameof(CobolWide.ToUnscaled)}({scale}, {toScale}, {RoundingText(mode)}, {(checkedTransfer ? "true" : "false")})";

    /// <summary>A wide value lowered to the SDIDI by round-to-odd (<c>CobolWide.ToDec</c>).</summary>
    public static string WideToDec(string wide, int scale) => $"({wide}).{nameof(CobolWide.ToDec)}({scale})";

    /// <summary>A wide value as binary64 (<c>CobolWide.ToDouble</c>).</summary>
    public static string WideToDouble(string wide, int scale) => $"({wide}).{nameof(CobolWide.ToDouble)}({scale})";

    // ── The EXACT VALUE of a native operand (CobolExact): the intake of the native SDIDI lane's
    //    …Exact bodies, one spelling per carrier, and the run-time-scaled exact carrier (NumX.Exact) of an expression in which an
    //    exact wide intermediate meets an SDIDI-carried operand. A precision is written only where it is not the scale (or, for an
    //    SDIDI value, the places it is held at): the runtime's default is that rule.

    /// <summary>The runtime type of an exact value, for an emitted <c>CobolExact[]</c> (a table(ALL) enumeration) or a snapshot.</summary>
    public const string ExactType = nameof(CobolExact);

    private static string PrecisionArg(int? precision, int? unlessItIs = null) =>
        precision is { } p && p != unlessItIs ? $", {p}" : "";

    /// <summary>A scaled <c>Int128</c> value's exact value (<c>CobolExact.From</c>), with the fraction digits its operands carry.</summary>
    public static string ExactFrom(string int128Expr, int scale, int precision) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.From)}({int128Expr}, {scale}{PrecisionArg(precision, scale)})";

    /// <summary>An unsigned 16-byte value's exact value (<c>CobolExact.FromUnsigned</c>).</summary>
    public static string ExactFromUnsigned(string uint128Expr, int scale) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromUnsigned)}({uint128Expr}, {scale})";

    /// <summary>An exact wide intermediate's exact value (<c>CobolExact.FromWide</c>), with its precision as <see cref="ExactFrom"/>.</summary>
    public static string ExactFromWide(string wide, int scale, int precision) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromWide)}({wide}, {scale}{PrecisionArg(precision, scale)})";

    /// <summary>An SDIDI value's exact value at its own exponent (<c>CobolExact.FromDec</c>), with the precision the compiler knows
    /// (<c>null</c>: the places the value is held at).</summary>
    public static string ExactFromDec(string dec, int? precision = null) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromDec)}({dec}{PrecisionArg(precision)})";

    /// <summary>An SDIDI value whose precision only the run time knows, from its <c>CobolDecWithPrecision</c> spelling.</summary>
    public static string ExactFromDecWithPrecision(string withPrecision) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromDec)}({withPrecision})";

    /// <summary>The native sum, difference or product of two exact values (<c>CobolExact.Add</c> / <c>Sub</c> / <c>Mul</c>): exact on
    /// the wide form and, past it, on the arbitrary-precision one - no intermediate rounding is left to take.</summary>
    public static string ExactOperation(char op, string left, string right) =>
        $"{nameof(CobolExact)}.{op switch
        {
            '+' => nameof(CobolExact.Add),
            '-' => nameof(CobolExact.Sub),
            '*' => nameof(CobolExact.Mul),
            _ => throw new ArgumentOutOfRangeException(nameof(op), op, "an exact operation is +, - or *"),
        }}({left}, {right})";

    /// <summary>The NESTED native quotient of two exact values (<c>CobolExact.DivTruncated</c>): truncated at the working scale the
    /// run time derives from <paramref name="receiverScale"/> and the precision the values carry.</summary>
    public static string ExactDivTruncated(string left, string right, int receiverScale) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.DivTruncated)}({left}, {right}, {receiverScale})";

    /// <summary>The FINAL-TRANSFER native quotient of two exact values, the SDIDI of the exact quotient's round-to-odd 34 digits
    /// (<c>CobolExact.DivToOdd</c>), screened by <paramref name="modeExpr"/> when it is PROHIBITED.</summary>
    public static string ExactDivToOdd(string left, string right, string modeExpr, int floatSignificandDigits) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.DivToOdd)}({left}, {right}, {modeExpr}{FloatSignificandArg(floatSignificandDigits)})";

    /// <summary>The SUBSIDIARY quotient of a native <c>DIVIDE ... REMAINDER</c> over exact values (<c>CobolExact.SubsidiaryQuotient</c>): the exact quotient truncated at identifier-3's <paramref name="scale"/>.</summary>
    public static string ExactSubsidiaryQuotient(string left, string right, int scale) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.SubsidiaryQuotient)}({left}, {right}, {scale})";

    /// <summary>The FINAL TRANSFER of a native quotient of two exact values into a fixed-point resultant, landed from the exact quotient
    /// rounded once at <paramref name="scale"/> in <paramref name="mode"/> (<c>CobolExact.QuotientAtScale</c>).</summary>
    public static string ExactQuotientAtScale(string left, string right, int scale, CobolRounding mode, bool checkedTransfer) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.QuotientAtScale)}({left}, {right}, {scale}, {RoundingText(mode)}, {(checkedTransfer ? "true" : "false")})";

    /// <summary>The negation of an exact value (<c>CobolExact.Negate</c>).</summary>
    public static string ExactNegate(string exact) => $"{nameof(CobolExact)}.{nameof(CobolExact.Negate)}({exact})";

    /// <summary>An exact value raised to an <c>Int128</c> integer exponent (<c>CobolExact.Pow</c>): the exact power, reduced once
    /// wherever a consumer lowers it.</summary>
    public static string ExactPow(string exact, string int128Exponent) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.Pow)}({exact}, {int128Exponent})";

    /// <summary>An exact value raised to a non-integer exponent (<c>CobolExact.PowReal</c>): the binary64 approximation in
    /// the kind of its operands; <paramref name="taken"/> is the enabled range conditions' spelling, or null for the unchecked power;
    /// <paramref name="negativeBaseRealRoots"/> the COBOL-85 negative-base rule.</summary>
    public static string ExactPowReal(string exact, string exponent, string? taken, bool negativeBaseRealRoots) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.PowReal)}({exact}, {exponent}{(taken is null ? "" : ", " + taken)}"
        + $"{(negativeBaseRealRoots ? ", negativeBaseRealRoots: true" : "")})";

    /// <summary>The arithmetic operator <c>**</c> on the binary64 carrier (<c>CobolPower.Binary64</c>), screened by
    /// §2023:8.8.1.2 GR6; <paramref name="taken"/> is the enabled range conditions' spelling (<c>CobolPower.Binary64Checked</c>), or
    /// null for the unchecked power.</summary>
    public static string Binary64Pow(string b, string exponent, string? taken) => taken is null
        ? $"{nameof(CobolPower)}.{nameof(CobolPower.Binary64)}({b}, {exponent})"
        : $"{nameof(CobolPower)}.{nameof(CobolPower.Binary64Checked)}({b}, {exponent}, {taken})";

    /// <summary>A float ITEM's content as an exact value, every digit of its binary expansion (<c>CobolExact.FromBinary64</c>).</summary>
    public static string ExactFromBinary64(string doubleExpr) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromBinary64)}({doubleExpr})";

    /// <summary>An engine's approximation (a function's binary64 returned value) on the exact lane: its shortest round-trip decimal,
    /// remembering the binary64 (<c>CobolExact.FromApproximation</c>).</summary>
    public static string ExactFromApproximation(string doubleExpr) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromApproximation)}({doubleExpr})";

    /// <summary>The FINAL TRANSFER of an exact value into a FLOAT receiver (<c>FloatResultant.FromExact</c>): rounded ONCE
    /// into the binary64 (<paramref name="single"/>: binary32) item by <paramref name="mode"/> from every digit of the value; a checked
    /// transfer raises the size error a value past the format's range is (<c>FromExactOrRaise</c>).</summary>
    public static string ExactToBinary64(string exact, CobolRounding mode, bool single, bool checkedTransfer) =>
        $"{nameof(FloatResultant)}.{(checkedTransfer ? nameof(FloatResultant.FromExactOrRaise) : nameof(FloatResultant.FromExact))}"
        + $"({exact}, {RoundingText(mode)}, {(single ? "true" : "false")})";

    /// <summary>The FINAL TRANSFER of an exact value (<c>CobolExact.ToUnscaled</c>), as <see cref="WideToUnscaled"/>.</summary>
    public static string ExactToUnscaled(string exact, int toScale, CobolRounding mode, bool checkedTransfer) =>
        $"({exact}).{nameof(CobolExact.ToUnscaled)}({toScale}, {RoundingText(mode)}, {(checkedTransfer ? "true" : "false")})";

    /// <summary>An exact value lowered to the SDIDI by round-to-odd (<c>CobolExact.Image</c>).</summary>
    public static string ExactImage(string exact) => $"({exact}).{nameof(CobolExact.Image)}";

    /// <summary>The same lowering with the precision the value carries (<c>CobolExact.ImageWithPrecision</c>).</summary>
    public static string ExactImageWithPrecision(string exact) => $"({exact}).{nameof(CobolExact.ImageWithPrecision)}";

    /// <summary>An exact value as binary64 (<c>CobolExact.ToDouble</c>).</summary>
    public static string ExactToDouble(string exact) => $"({exact}).{nameof(CobolExact.ToDouble)}()";

    /// <summary>The exact comparison (−1/0/+1) of two exact values (<c>CobolExact.Compare</c>; §2023:8.8.4.2.4).</summary>
    public static string ExactCompare(string left, string right) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.Compare)}({left}, {right})";

    /// <summary>The §2023:15.3 type-6 intake of an exact value (<c>CobolIntrinsics.IntegerArgExact</c>).</summary>
    public static string IntegerArgExact(string exact) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgExact)}({exact})";

    /// <summary>The exact §2023:15.27.3 RV3 FUNCTION E constant under a standard mode — <c>CobolDec.E</c> (kb/Work R18).</summary>
    public static string DecE => $"{nameof(CobolDec)}.{nameof(CobolDec.E)}";

    /// <summary>The exact §2023:15.73.3 RV3 FUNCTION PI constant under a standard mode — <c>CobolDec.Pi</c> (kb/Work R18).</summary>
    public static string DecPi => $"{nameof(CobolDec)}.{nameof(CobolDec.Pi)}";

    /// <summary>An exact fixed-point value lifted into SDIDI form — <c>CobolDec.From(unscaled, scale)</c>.</summary>
    public static string DecFrom(string unscaled, string scale) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.From)}({unscaled}, {scale})";

    /// <summary>A fixed-point value of UNBOUNDED width lifted into SDIDI form as a STANDARD-DECIMAL operand —
    /// <c>CobolDec.FromParsed(unscaled, -scale, mode)</c>, which rounds a significand past the SDIDI's 34 digits under
    /// the INTERMEDIATE ROUNDING mode (ISO §2023:8.8.1.5.2 GR1). <see cref="DecFrom"/> is the exact lift for
    /// an operand proven to fit.</summary>
    public static string DecLiftRounded(string unscaled, int scale, string modeExpr) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.FromParsed)}({unscaled}, {-scale}, {modeExpr})";

    /// <summary>The unsigned-wide twin of <see cref="DecLiftRounded"/> — <c>CobolDec.FromUnsigned</c>.</summary>
    public static string DecLiftRoundedUnsigned(string unsigned, int scale, string modeExpr) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.FromUnsigned)}({unsigned}, {scale}, {modeExpr})";

    /// <summary>A value as the standard intermediate data item of ARITHMETIC IS STANDARD holds it — <c>CobolDec.ToSidi</c>:
    /// truncated to 32 significant digits, in the 10^-999 to 10^1000 - 10^968 range (§2002:8.8.1.3.1.1),
    /// inexact being a size error under INTERMEDIATE ROUNDING IS PROHIBITED (<paramref name="modeExpr"/>).</summary>
    public static string DecToSidi(string value, string modeExpr) => $"{value}.{nameof(CobolDec.ToSidi)}({modeExpr})";

    /// <summary>A standard intermediate data item ROUNDED to 31 digits — <c>CobolDec.ToSidiRounded</c> — where the rounding rules
    /// of standard arithmetic apply (§2002:8.8.1.3.1.3: a comparison, a function argument with no equivalent expression, a move
    /// to a resultant without ROUNDED).</summary>
    public static string DecToSidiRounded(string value, string modeExpr) => $"{value}.{nameof(CobolDec.ToSidiRounded)}({modeExpr})";

    /// <summary>The §2023:8.8.1.5.1 implementor-defined float→SDIDI conversion of a floating-point DATA ITEM's value -
    /// <c>CobolDec.FromBinary64</c>: the binary64's exact value rounded once to 34 digits under the INTERMEDIATE
    /// ROUNDING mode (§2023:8.8.1.5.2 GR1).</summary>
    public static string DecFromBinary64(string doubleExpr, string modeExpr) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.FromBinary64)}({doubleExpr}, {modeExpr})";

    /// <summary>The lift of a binary64 that is an implementor-defined APPROXIMATION (a §2023:15.4.1 function's returned
    /// value, a non-integer power) - <c>CobolDec.FromApproximation</c>, the shortest round-trip decimal.</summary>
    public static string DecFromApproximation(string doubleExpr) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.FromApproximation)}({doubleExpr})";

    /// <summary>A Try store as an EXPRESSION that raises: <paramref name="tryCall"/>'s image when it answers true, else
    /// a thrown EC-SIZE-TRUNCATION <c>CobolSizeError</c> carrying <paramref name="detail"/> — the edited receivers'
    /// counterpart of <see cref="NumStoreOrRaise"/>, for a final transfer that has no SIZE ERROR flag to latch (a report
    /// printable item's implicit COMPUTE under the presenting statement's checking).</summary>
    public static string SizeRaisingImage(string tryCall, string imgVar, string detail) =>
        $"({tryCall} ? {imgVar} : throw {nameof(CobolSizeError)}.{nameof(CobolSizeError.Truncation)}({Emit.EmitText.CsLiteral(detail)}))";

    /// <summary>The presenting statement's EC-SIZE enablement as the report compose reads it at run time —
    /// <c>ExceptionState.SizeChecksEnabled</c>: the <see cref="SizeChecks"/> it passes to every
    /// checked operator it runs, and, compared with <c>SizeChecks.None</c>, the selector of its checked renders.</summary>
    public const string SizeChecksEnabled =
        $"{nameof(Runtime.Exceptions.ExceptionState)}.{nameof(Runtime.Exceptions.ExceptionState.SizeChecksEnabled)}";

    /// <summary>The presenting statement's EC-SIZE-TRUNCATION enablement as the report compose reads it at run time —
    /// <c>ExceptionState.SizeTruncationChecking</c>.</summary>
    public const string SizeTruncationChecking =
        $"{nameof(Runtime.Exceptions.ExceptionState)}.{nameof(Runtime.Exceptions.ExceptionState.SizeTruncationChecking)}";

    /// <summary>Alphanumeric/national THROUGH-range membership under the effective collating sequence —
    /// <c>CobolString.ThruMember(read, lo, hi{collate})</c>: sets the nonfatal EC-RANGE-INVALID and returns false when
    /// <c>lo</c> collates after <c>hi</c> (§2023:14.7.8 GR2), else the inclusive bound test. <paramref name="collate"/>
    /// is the trailing collating-arg fragment (empty for the default, <c>, __COLLATE</c> / <c>, __COLLATE_NAT</c>
    /// otherwise) selecting the matching <c>Compare</c> overload.</summary>
    public static string ThruMember(string read, string lo, string hi, string collate) =>
        $"{nameof(CobolString)}.{nameof(CobolString.ThruMember)}({read}, {lo}, {hi}{collate})";

    /// <summary>The same carrier when one or both range ends is a FIGURATIVE SEED —
    /// <c>CobolString.ThruMemberFig(read, lo, hi, loFig:, hiFig:{collate})</c>, which sizes each figurative end to
    /// <c>read</c>'s own runtime character-position count (ISO §2023:8.3.3.6.4 GR2) before §2023:14.7.8 GR2's inversion
    /// test. A SEPARATE runtime name for the same reason <c>CompareFig</c> is one beside <c>Compare</c> — the
    /// collating overload set stays collapsed to its two sequence channels. The flags are named so the generated
    /// text says which end carries the seed.</summary>
    public static string ThruMemberFig(string read, string lo, string hi, bool loFig, bool hiFig, string collate) =>
        $"{nameof(CobolString)}.{nameof(CobolString.ThruMemberFig)}({read}, {lo}, {hi}, "
        + $"loFig: {(loFig ? "true" : "false")}, hiFig: {(hiFig ? "true" : "false")}{collate})";

    /// <summary>The emitted-text reference to a <see cref="CobolRounding"/> value — <c>nameof</c>-anchored so a
    /// member rename breaks HERE, never the generated text.</summary>
    public static string RoundingText(CobolRounding mode) => $"{nameof(CobolRounding)}.{mode}";

    /// <summary>A floating-point intermediate landed to a scaled integer at a target fraction scale for a STORE — the
    /// CHECKED <c>CobolFloat.ToScaled</c> (RAISES the size error past the carrier — an ON SIZE ERROR / EC-SIZE
    /// store; never a saturated sentinel) or the UNCHECKED <c>CobolFloat.ToScaledUnchecked</c> (the
    /// low-order digits — a MOVE, §2023:14.6.8.2 GR4; the no-phrase store; INVOKE BY CONTENT). The caller names the LANDING
    /// — there is no default, so a new site has to say which store it is. An INTERMEDIATE consumer
    /// (no store, no capacity check) takes <see cref="FloatToScaledIntermediate"/>.
    /// <para>⛔ <paramref name="approximation"/> IS THE VALUE'S KIND, AND THERE IS NO DEFAULT FOR THE SAME REASON:
    /// <c>NumX.Approximate</c> - an engine-produced approximation (a function's returned value, a non-integer
    /// power), which lands by its shortest round-trip decimal (<c>CobolFloat.ToScaledApproximation*</c>) - against a
    /// floating-point DATA ITEM's content, which lands by its exact binary value. The kind decides the landing's NAME here,
    /// in the one place that spells it.</para></summary>
    public static string FloatToScaled(string value, bool approximation, string scale, CobolRounding mode, bool checkedLanding) =>
        $"{nameof(CobolFloat)}.{(approximation, checkedLanding) switch
        {
            (false, true) => nameof(CobolFloat.ToScaled),
            (false, false) => nameof(CobolFloat.ToScaledUnchecked),
            (true, true) => nameof(CobolFloat.ToScaledApproximation),
            (true, false) => nameof(CobolFloat.ToScaledApproximationUnchecked),
        }}({value}, {scale}, {RoundingText(mode)})";

    /// <summary>A floating-point operand landed for an INTERMEDIATE consumer — an alignment, an argument, a subscript
    /// (<c>NumericRenderer.Align</c> / <c>AlignRoundedUp</c>): <c>CobolFloat.ToScaledIntermediate</c>, the landing that
    /// raises EC-SIZE-OVERFLOW past the carrier, as the SDIDI's <c>DecToUnscaledIntermediate</c> does — never a
    /// sentinel a later comparison or selection would mistake for a value.</summary>
    public static string FloatToScaledIntermediate(string value, bool approximation, string scale, CobolRounding mode) =>
        $"{nameof(CobolFloat)}.{(approximation ? nameof(CobolFloat.ToScaledApproximationIntermediate) : nameof(CobolFloat.ToScaledIntermediate))}({value}, {scale}, {RoundingText(mode)})";

    /// <summary>An arithmetic value transferred into a FLOATING-POINT resultant identifier under the receiver's
    /// §2023:14.7.4.3 mode — <c>FloatResultant</c>'s entry for the value's carrier (binary64, SDIDI, scaled signed or
    /// unsigned-wide). With <paramref name="tryOut"/> it is the CHECKED form, a <c>bool</c> (false = the size error
    /// condition: past the format's range, or PROHIBITED and inexact) that declares the landed binary64 as
    /// <paramref name="tryOut"/>; without it, the unchecked no-phrase landing's <c>double</c>. A binary32 receiver's
    /// landed value is exactly representable, so the caller's <c>(float)</c> cast is exact.</summary>
    public static string FloatResultantStore(Emit.NumX value, CobolRounding mode, bool single, string? tryOut = null)
    {
        var (method, args) = FloatResultantEntry(value);
        string tail = $"{RoundingText(mode)}, {(single ? "true" : "false")}";
        return tryOut is null
            ? $"{nameof(Runtime.FloatResultant)}.{method}({args}, {tail})"
            : $"{nameof(Runtime.FloatResultant)}.Try{method}({args}, {tail}, out double {tryOut})";
    }

    /// <summary>The <c>FloatResultant</c> entry (method stem and leading arguments) for a value's carrier — ONE choice
    /// for the checked, unchecked and raising renderings.</summary>
    private static (string Method, string Args) FloatResultantEntry(Emit.NumX value) => value switch
    {
        { Real: true } => (nameof(Runtime.FloatResultant.FromReal), value.Expr),
        { Dec: true } => (nameof(Runtime.FloatResultant.FromDec), value.Expr),
        { U: true } => (nameof(Runtime.FloatResultant.FromUnsignedScaled), $"(UInt128)({value.Expr}), {value.Scale}"),
        _ => (nameof(Runtime.FloatResultant.FromScaled), $"(Int128)({value.Expr}), {value.Scale}"),
    };

    /// <summary>The checked read of a standard-float SENDING operand — <c>CobolFloat.Sending(value)</c>: raises the
    /// fatal EC-DATA-NOT-FINITE for a NaN/±Infinity content under checking (ISO §2023:14.6.13.2 GR3), else returns the
    /// value. Wrapped at both float read chokepoints (the numeric-value read and the string-image read); the exempt
    /// sites (class/sign condition, same-usage MOVE) emit the raw read instead.</summary>
    public static string FloatSending(string value) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.Sending)}({value})";

    /// <summary>A float value's DISPLAY image — <c>CobolFloat.Display(value)</c> (invariant-culture shortest
    /// round-trip, §2023:14.9.11.4 GR1 implementor-defined).</summary>
    public static string FloatDisplay(string value) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.Display)}({value})";

    /// <summary>A float carrier's value FROM ITS INTERCHANGE BITS — <c>CobolFloat.FromBinary32Bits</c> /
    /// <c>FromBinary64Bits</c> over an unsigned hex literal (binary32 in the low 32 bits of <paramref name="bits"/>).
    /// The SET Format-15 canonical values (ISO §2023:14.9.39.4 rules 33–35, <c>IeeeSpecials.Bits</c>) are spelled ONLY
    /// through this: an opaque runtime call, because an inline <c>BitConverter</c> reinterpretation of a constant
    /// is a JIT floating constant, and the JIT's binary64 constant quiets a binary32 signaling NaN.</summary>
    public static string FloatFromBits(ulong bits, bool single) =>
        single
            ? $"{nameof(CobolFloat)}.{nameof(CobolFloat.FromBinary32Bits)}(0x{(uint)bits:X8}u)"
            : $"{nameof(CobolFloat)}.{nameof(CobolFloat.FromBinary64Bits)}(0x{bits:X16}UL)";

    /// <summary>⛔ THE BOOLEAN-receiver store (§2023:14.6.8.6 — "after any necessary conversion", boolean-ZERO pad, explicit
    /// justification) — <c>CobolBool.Store</c>: each sending character converts to a boolean position ('1' to one, every
    /// other character to zero, determination D-B5) and the result is fitted with boolean zeros. Every
    /// emitter that stores CHARACTERS into a boolean item asks THIS (a storage-area store, a GR4 group move or a READ, asks
    /// <c>ReceivingStore.StorageCharacters</c>, which converts through <c>BoolFromCharacters</c>). The determination, word
    /// for word in docs/DATA_MODEL_DESIGN.md D19 and docs/CONFORMANCE.md D-B5, pinned by
    /// the DOC AUDITS gate audit (<c>scripts/docchecks/design.py</c>):
    /// <para>Every STORE into a boolean item converts its characters. That includes a GR4 group move (the decoded
    /// characters of a national or display receiver; a USAGE BIT receiver's bits are all valid) and a READ or RETURN into
    /// an elementary record area that no other description shares. A boolean item can still hold a character other than 0
    /// or 1 only through another description of the same storage, which no store into the item reaches: a group receiver
    /// (GR4 moves the group's bytes), a REDEFINES view, a record area shared with another record of its file or with a
    /// SAME RECORD AREA peer (a READ or RETURN fills the area's bytes), an APPLY COMMIT restore (ROLLBACK returns the
    /// saved image), or storage shared through a BY REFERENCE argument, EXTERNAL, BASED or ADDRESS OF. That
    /// content is undefined (§2023:14.6.13.2 GR1), and the boolean operators read such a position as zero.</para></summary>
    public static string StrStoreBoolean(string value, string width, bool justifiedRight) =>
        $"{nameof(CobolBool)}.{nameof(CobolBool.Store)}({value}, {width}, justifiedRight: {(justifiedRight ? "true" : "false")})";

    /// <summary>The boolean-position conversion alone (<c>CobolBool.FromCharacters</c>, D-B5): for a store whose
    /// fitting is another rule's (a reference-modified slice's splice, a STRING image that already carries every
    /// untouched position), so only the characters need converting.</summary>
    public static string BoolFromCharacters(string chars) =>
        $"{nameof(CobolBool)}.{nameof(CobolBool.FromCharacters)}({chars})";

    // ── INSPECT (CobolInspect; ISO §2023:14.9.22) ──

    // ── STRING / UNSTRING (CobolStringOps; ISO §2023:14.9.43 / §2023:14.9.48) ──

    /// <summary>One receiving area's extraction — <c>CobolStringOps.UnstringExtract</c> (out-vars for the examined
    /// field, the matched delimiter's content and its position in the DELIMITED list, −1 for none; the call's value
    /// is −1 = not acted upon; <paramref name="initiating"/> is the first receiving area's).</summary>
    public static string UnstringExtract(string src, string dels, string noDelimSize,
        string ptrVar, string fldVar, string dlmVar, string matchedVar, bool initiating) =>
        $"{nameof(CobolStringOps)}.{nameof(CobolStringOps.UnstringExtract)}({src}, {dels}, {noDelimSize}, " +
        $"ref {ptrVar}, out var {fldVar}, out var {dlmVar}, out var {matchedVar}, {(initiating ? "true" : "false")})";

    /// <summary>The contiguous repeats of a matched ALL delimiter — <c>CobolStringOps.UnstringSkipRun</c>, run after the
    /// receiving area's INTO store (D-UNS2).</summary>
    public static string UnstringSkipRun(string src, string dels, string alls, string matchedVar, string ptrVar) =>
        $"{nameof(CobolStringOps)}.{nameof(CobolStringOps.UnstringSkipRun)}({src}, {dels}, {alls}, {matchedVar}, ref {ptrVar});";

    /// <summary>The JUSTIFIED-right alphanumeric store (§2023:14.9.25.4 GR6c) — <c>CobolString.Store</c> with
    /// <c>justifiedRight: true</c>.</summary>
    public static string StrStoreJustified(string value, string width) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Store)}({value}, {width}, justifiedRight: true)";

    /// <summary>The ONE alignment dispatch for a character store (§2023:14.9.25.4 GR6/GR6c via §2023:13.18.32): a
    /// JUSTIFIED receiver right-justifies (left space-fill / left truncation), otherwise left-justified with
    /// right space-fill / right truncation. Every emitter storing a character image into an
    /// alphanumeric/national receiver routes here — MOVE, STRING, the INVOKE formal copy-back, ACCEPT
    /// temporal.</summary>
    public static string StrStoreAligned(string value, string width, bool justified) =>
        justified ? StrStoreJustified(value, width) : StrStore(value, width);

    // ── Pointers (CobolPtr; ISO §2023:14.9.39 F7/F10, §2023:14.9.3, §2023:14.9.15) ──

    // ── Indexes (CobolIndex; ISO §2023:14.9.39.4 GR2a.1, GR3, GR4 a), GR29 · §2023:13.18.38.4 GR2) ──

    // ── More strings / tables ──

    /// <summary>A reference-modification slice — <c>CobolString.RefMod</c> (1-based start, length).
    /// <paramref name="allowZeroLength"/> (the REF-MOD-ZERO-LENGTH directive, §2023:7.3.23) emits the named argument only
    /// when true, so every existing site stays byte-identical.</summary>
    public static string StrRefMod(string s, string start, string len, bool allowZeroLength = false) =>
        $"{nameof(CobolString)}.{nameof(CobolString.RefMod)}({s}, {start}, {len}{(allowZeroLength ? ", allowZeroLength: true" : "")})";

    /// <summary>The OMITTED-length ref-mod sentinel (<c>identifier(start:)</c> "to the end") as an emit expression —
    /// routed through the façade (the P7 Step 4b ratchet) so a rename of the runtime const breaks HERE at compile time.
    /// Distinct from −1 so a specified negative length raises EC-BOUND-REF-MOD (review C14).</summary>
    public static string OmittedRefModLength => $"{nameof(CobolString)}.{nameof(CobolString.OmittedRefModLength)}";

    /// <summary>The value of the OMITTED-length sentinel, for an emit tree that states it as a constant (<c>PlaceTree</c>'s slice length).</summary>
    public const int OmittedRefModLengthValue = CobolString.OmittedRefModLength;

    /// <summary>⛔ THE ONE EMIT of a COBOL integer VALUE narrowed to a host <c>int</c>: the
    /// runtime's saturating <see cref="CobolNum.Position32"/>, never a C# <c>(int)</c> cast, which WRAPS a value
    /// past the carrier back into range. <paramref name="integerExpr"/> is an integer-valued expression — the
    /// integer landing <c>NumericRenderer.Align(…, 0)</c> or a scale-0 field read. An expression that is already
    /// an <c>int</c> literal is emitted as written.</summary>
    public static string HostInt32(string integerExpr) =>
        int.TryParse(integerExpr, System.Globalization.NumberStyles.AllowLeadingSign, provider: null, out _)
            ? integerExpr
            : $"{nameof(CobolNum)}.{nameof(CobolNum.Position32)}({integerExpr})";

    /// <summary>The <see cref="HostInt32"/> twin for a host <c>long</c> — <see cref="CobolNum.Position(Int128)"/>,
    /// the runtime's ONE saturating narrowing to <c>long</c>.</summary>
    public static string HostInt64(string integerExpr) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.Position)}((Int128)({integerExpr}))";

    // The ref-mod positions are integer-valued COBOL expressions and the runtime takes them as `Occurrence`, the
    // saturating long that carries the exact value of a position past it, so the range test names
    // the position the program holds; C# converts the rendered `long` (or the `Occurrence` a position read returns)
    // implicitly, and NO narrowing to `int` happens before the runtime's range test. An omitted length renders the
    // distinct sentinel above rather than −1. Both rules live HERE and nowhere else: a ref-mod attaches to a storage
    // PLACE (PlaceRenderer, readable and writable), to a ref-modified FUNCTION RESULT (IntrinsicRenderer, read-only —
    // §2023:8.4.3.3.3 SR2) and to a slice's evaluated length (PlaceRenderer.SliceLength — an ACCEPT receiver's transfer
    // width and a CALL / INVOKE argument's area extent), and they must agree.

    /// <summary>The leftmost-position argument of the runtime's range-checked reference modification, from the typed
    /// start position (§2023:8.4.3.3.4 GR5b). A value past the carrier saturates inside the position read, so it stays
    /// out of range and raises EC-BOUND-REF-MOD (item 5c) rather than wrapping onto a position inside the item,
    /// and its exact value reaches the detail.</summary>
    public static string RefModStart(Position start) => PositionRenderer.Render(start);

    /// <summary>The length argument from the typed length position, or the OMITTED sentinel when the "to the end" form
    /// was written (§2023:8.4.3.3.4 GR5c). A specified length passes through <see cref="CobolString.SpecifiedRefModLength"/>,
    /// which can never be the omitted sentinel and keeps the exact value for the detail.</summary>
    public static string RefModLength(Position? length) =>
        length is null ? OmittedRefModLength
        : length.Int32Literal is >= 0
            ? PositionRenderer.Render(length)
            : $"{nameof(CobolString)}.{nameof(CobolString.SpecifiedRefModLength)}({PositionRenderer.Render(length)})";

    /// <summary>A reference-modification slice over an already-rendered VALUE, from the model's
    /// <see cref="RefModSpec"/>. The value form has no splice counterpart: §2023:8.4.3.2.3 SR1 makes a
    /// function-identifier a non-receiving operand, so a ref-modified function result is read-only.</summary>
    public static string StrRefMod(string s, RefModSpec rm) =>
        StrRefMod(s, RefModStart(rm.Start), RefModLength(rm.Length), rm.AllowZeroLength);

    /// <summary>Splice <paramref name="rhs"/> into <paramref name="s"/> at a 1-based start/length, preserving the
    /// rest of the width — <c>CobolString.SpliceInto</c>. <paramref name="pad"/> is the optional fill-char argument
    /// (a C# <c>char</c> literal, e.g. boolean-zero <c>'0'</c>); null emits the default space fill.</summary>
    public static string StrSpliceInto(string s, string start, string len, string rhs, string? pad = null,
        bool allowZeroLength = false, bool repeat = false) =>
        $"{nameof(CobolString)}.{nameof(CobolString.SpliceInto)}({s}, {start}, {len}, {rhs}"
        + $"{(pad is null ? "" : $", pad: {pad}")}{(allowZeroLength ? ", allowZeroLength: true" : "")}"
        + $"{(repeat ? ", repeat: true" : "")})";

    /// <summary>⛔ A COMPILER-CHOSEN WINDOW over a character image — <c>CobolString.Window</c>; the emit for every
    /// slice the compiler computes (a REDEFINES view, an occurs-depending group's current extent, an INVOKE/CALL
    /// boundary prefix, a READ … INTO current record) as opposed to a reference modification the PROGRAM wrote,
    /// which is <see cref="StrRefMod(string, string, string, bool)"/>. The first is lenient by design (a short
    /// image pads); the second ends the run unit on a range violation.</summary>
    public static string StrWindow(string s, string start, string len) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Window)}({s}, {start}, {len})";

    /// <summary>The receiving twin of <see cref="StrWindow"/> — <c>CobolString.WindowInto</c>;
    /// <paramref name="pad"/> is an optional C# <c>char</c> literal (boolean-zero <c>'0'</c>), null = space.</summary>
    public static string StrWindowInto(string s, string start, string len, string rhs, string? pad = null) =>
        $"{nameof(CobolString)}.{nameof(CobolString.WindowInto)}({s}, {start}, {len}, {rhs}"
        + $"{(pad is null ? "" : $", pad: {pad}")})";

    /// <summary>The three-way alphanumeric comparison — <c>CobolString.Compare</c>. <paramref name="weightsArg"/>
    /// is the trailing collation argument (", __COLLATE" — the program's CobolCollation carrier), possibly empty.</summary>
    public static string StrCompare(string a, string b, string weightsArg) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Compare)}({a}, {b}{weightsArg})";

    /// <summary>⚠ NOT a text fragment — the COMPILE-TIME FOLD of ISO §2023:8.3.3.6.4 GR2, evaluated by calling the very
    /// function the emitted code would call (<c>CobolString.FigToWidth</c>). A figurative sized against a VALUE
    /// clause or a fixed-width receiver folds to a constant at compile time while a relation condition sizes it at
    /// runtime; those two answers must be the same answer, and one implementation is how that is
    /// guaranteed rather than asserted. It lives HERE, in the one CodeGen file the P7 Step 4b ratchet lets name the
    /// runtime, for the reason the façade exists at all: a runtime rename breaks exactly this file.</summary>
    public static string FigToWidthFold(string seed, int width) => CobolString.FigToWidth(seed, width);

    /// <summary>A NUMERIC item read as a position through its own profile (the checked §2023:14.6.13.2 GR2 read: the item's value, never its unscaled storage) — <c>CobolPosition&lt;use&gt;.Read(x, profile)</c>:
    /// <c>PlaceRenderer.CountRead</c>'s OCCURS DEPENDING count and <c>PositionRenderer</c>'s subscript and
    /// reference-modifier reads.</summary>
    public static string PositionRead(string expr, string profile, bool refMod) =>
        $"{PositionOf(refMod)}.{nameof(CobolPosition<PositionUse.Subscript>.Read)}({expr}, {profile})";

    /// <summary>A NON-numeric <c>--permissive</c> position operand's digit decode (COBOL0844) —
    /// <c>CobolPosition.Digits(x)</c>, whatever the position's use.</summary>
    public static string PositionDigits(string expr) => $"{nameof(CobolPosition)}.{nameof(CobolPosition.Digits)}({expr})";

    /// <summary>The carrier kinds <see cref="PositionRead"/>'s <c>CobolPosition&lt;use&gt;.Read(x, in NumProfile)</c> declares
    /// a parameter for, each spelled by the C# printer (<c>CSharpTypes.EmitType</c>, kb/Work PB6849): the field types a NUMERIC
    /// position read may name. The text names the field and C#
    /// overload resolution supplies the conversion, which lets one text serve a carrier the post-bind whole-group analysis
    /// chooses later, so it is good only for the carriers listed here. <c>PositionCarrierOverloadDriftTests</c> holds the list
    /// to the runtime method's overloads by reflection and the binder's description test (<c>PositionBinder.HasDirectRead</c>) to the list. <c>Int128</c> is here for a second reason: the D18 segment temporary is a 19-digit integer
    /// position item, the wide tier, read back through the same read.</summary>
    public static readonly FrozenSet<CarrierKind> PositionReadCarriers = FrozenSet.Create(
        CarrierKind.Int64, CarrierKind.String, CarrierKind.Int128, CarrierKind.UInt64, CarrierKind.UInt128);

    /// <summary>The carrier kinds <see cref="PositionDigits"/>'s <c>CobolPosition.Digits(x)</c> declares a parameter for: a
    /// NON-numeric position operand, which only <c>--permissive</c> admits (COBOL0844), held to the runtime overloads by the
    /// same drift test.</summary>
    public static readonly FrozenSet<CarrierKind> PositionDigitsCarriers = FrozenSet.Create(CarrierKind.Int64, CarrierKind.String);

    /// <summary>An integer literal past <c>long</c> as a position — <c>Occurrence.OfLiteral</c>: the saturated <c>long</c>
    /// every accessor positions by, with the literal's exact text for the diagnostic.</summary>
    public static string OccurrenceOfLiteral(string integerText) =>
        $"{nameof(Occurrence)}.{nameof(Occurrence.OfLiteral)}({EmitText.CsLiteral(integerText)})";

    /// <summary>A FIXED OCCURS element access — the ref-returning <c>CobolTable.At(path, oneBasedIndex)</c>
    /// (ISO §2023:8.4.2.3.4 GR2 — a benign out-of-range occurrence, subscript-checking off in COBOL-85).</summary>
    public static string TableAt(string path, string oneBasedIndex) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.At)}({path}, {oneBasedIndex})";

    /// <summary>An OCCURS DEPENDING element access that also tests data-name-1 against integer-1..integer-2 at the
    /// reference (ISO §2023:13.18.38.4 GR7, EC-BOUND-ODO) — <c>CobolTable.At(path, index, count, min,
    /// max)</c>.</summary>
    public static string TableAtOdo(string path, string oneBasedIndex, string count, int minOccurs, int maxOccurs) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.At)}({path}, {oneBasedIndex}, {count}, {minOccurs}, {maxOccurs})";

    /// <summary>A Tier-B window's subscript tested against its table's range — <c>CobolTable.Subscript</c> (ISO §2023:8.4.2.3.4 GR2;
    /// with <paramref name="odo"/> also §2023:13.18.38.4 GR7), the value of the subscript as a <c>long</c>.</summary>
    public static string WindowSubscript(string oneBasedIndex, int highest, (string Count, int Min, int Max)? odo) =>
        odo is { } o
            ? $"{nameof(CobolTable)}.{nameof(CobolTable.Subscript)}({oneBasedIndex}, {highest}, {o.Count}, {o.Min}, {o.Max})"
            : $"{nameof(CobolTable)}.{nameof(CobolTable.Subscript)}({oneBasedIndex}, {highest})";

    /// <summary>The current POSITION extent of an occurs-depending GROUP operand (ISO §2023:13.18.38.4 GR8) — the fixed
    /// prefix plus data-name-1's clamped value × the element width — <c>CobolTable.OdoExtent</c>. The unit is the
    /// group's own (bit positions for a subtree holding USAGE BIT leaves, character positions otherwise) — the CHARACTER channel uses <see cref="TableOdoExtentChars"/>.</summary>
    public static string TableOdoExtent(string occ, int minOccurs, int maxOccurs, int fixedUnits, int elemUnits) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.OdoExtent)}({occ}, {minOccurs}, {maxOccurs}, {fixedUnits}, {elemUnits})";

    /// <summary>The same extent where the LAST occurrence's <paramref name="trailingUnits"/> of filler (a bit table's
    /// with an ALIGNED subject or member, §2023:13.18.1.4 GR2) is not counted — <c>CobolTable.OdoExtentTrimmed</c>, the extent in POSITIONS the bit
    /// channel and FUNCTION LENGTH of a bit group read.</summary>
    public static string TableOdoExtentTrimmed(string occ, int minOccurs, int maxOccurs, int fixedUnits, int elemUnits,
        int trailingUnits) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.OdoExtentTrimmed)}({occ}, {minOccurs}, {maxOccurs}, {fixedUnits}, {elemUnits}, {trailingUnits})";

    /// <summary>The current CHARACTER extent of an occurs-depending GROUP operand — <see cref="TableOdoExtentTrimmed"/>
    /// rounded up to whole characters (<c>CobolTable.OdoExtentChars</c>; the trailing filler is given back before the
    /// ceiling). Identity when the positions ARE characters, so the image channel has ONE arm rather
    /// than a units branch.</summary>
    public static string TableOdoExtentChars(
        string occ, int minOccurs, int maxOccurs, int fixedUnits, int elemUnits, int trailingUnits, int positionsPerChar) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.OdoExtentChars)}"
        + $"({occ}, {minOccurs}, {maxOccurs}, {fixedUnits}, {elemUnits}, {trailingUnits}, {positionsPerChar})";

    /// <summary>A table(ALL) intrinsic argument's enumeration (ISO §2023:15.3) — <c>IntrinsicArguments.AllArgs&lt;T&gt;</c>
    /// over one range lambda per ALL level (each <c>Func&lt;long[], long&gt;</c>, the index vector in) and the element
    /// lambda; yields the <c>T[]</c> a <c>params ReadOnlySpan&lt;T&gt;</c> body takes.</summary>
    public static string TableAllArgs(string csType, IEnumerable<string> countLambdas, string elementLambda, string? leadLambda = null) =>
        $"{nameof(IntrinsicArguments)}.{nameof(IntrinsicArguments.AllArgs)}<{csType}>(new Func<long[], long>[] {{ {string.Join(", ", countLambdas)} }}, {elementLambda}"
        + (leadLambda is null ? ")" : $", {leadLambda})");

    /// <summary>Bind an evaluated value to a name inside an expression — <c>IntrinsicArguments.With(value, name => body)</c>
    /// (an enumerated argument list read twice: MEAN's sum and count, a leading positional argument and its tail).</summary>
    public static string With(string value, string name, string body) =>
        $"{nameof(IntrinsicArguments)}.{nameof(IntrinsicArguments.With)}({value}, {name} => {body})";

    // ── Keyed file I/O (CobolFile; ISO §2023:14.9.10/.30/.35/.41/.51) ──

    /// <summary>Bytes per national character position — <c>NationalImage.BytesPerNational</c> (ISO §2023:13.18.60.4 GR8
    /// leaves a national character's storage size to the implementor; D-N1 pins TWO, UTF-16BE). Re-exported
    /// through the façade for the same reason every emitted fragment routes here (the P7 Step 4b ratchet,
    /// <c>RuntimeApiGuardTests</c>): an emitter that needs the SIZE must not name the runtime member itself, or
    /// a rename stops breaking exactly one file. Used where a national POSITION count and a BYTE count meet —
    /// the §2023:14.9.41.4 GR13 START length, the national group's ODO extent, the record codec's per-occurrence
    /// stride.</summary>
    public const int BytesPerNational = NationalImage.BytesPerNational;

    // ⛔ THERE IS NO UNGOVERNED RENDERER FOR A RECORD VERB, AND THERE MUST NEVER BE ONE AGAIN.
    // READ, WRITE, REWRITE and DELETE each have EXACTLY ONE runtime entry — CobolFile.ReadShared / WriteShared /
    // RewriteShared / DeleteShared, and ReadKeyedShared for the Format-2 random read (ONE governed entry, never an ungoverned ReadKeyed plus a post-read status patch) —
    // because whether a connector is open FOR FILE SHARING is a RUN-TIME fact: ISO §2023:9.1.15,
    // "The SHARING phrase on an OPEN statement overrides the SHARING clause in the file control entry for
    // establishing the sharing mode". No property of the file control entry or of the statement can see it, so
    // an emitter that CHOOSES between a governed and an ungoverned entry is guessing. It guessed wrong for every
    // connector opened `SHARING WITH READ ONLY` / `NO OTHER` by the OPEN's own phrase, which then read a record
    // another connector had locked with '00' where §2023:14.9.30.4 GR9/GR10 b) require '51'. So there is nothing to
    // choose: render the governed one and let the runtime, one layer down, decide where the OPEN is visible.
    // ⛔ AND THE RUNTIME DOES NOT "FALL THROUGH TO THE PLAIN BODY" ON A `_connectorShares` MISS: a connector with no
    // SHARING and no LOCK MODE clause still consults the physical file's lock table, so it cannot read, rewrite or
    // DELETE records another connector holds locked. `FileRegistry.ShareOf` gives a miss the
    // §2023:12.4.5.9.4 GR1b.2 implementor default and the governed body runs for EVERY connector; only lock
    // ACQUISITION is still gated, by `LocksEffective`.
    // ⛔ The same rule holds for a verb's SHAPE: the ADVANCING phrase rides INSIDE FileWriteShared as a
    // `WriteAdvance` argument: a separate FileWriteAdvancing/FileWriteBeforeAndAfter renderer
    // would have no lock or RETRY parameter, so `WRITE R AFTER ADVANCING 1 LINE WITH LOCK` — one
    // legal statement of §2023:14.9.51.2 Format 1 — would silently lose both phrases. (The descriptor carries ONE amount
    // and the GR25 e)/f) placement: §2023:14.9.51.2 prints one ADVANCING operand.)

    // ⛔ NO MODE-SPECIFIC "IMPLICIT OPEN" RENDERER LIVES HERE. `FileOpenInput` / `FileOpenOutput` would serve
    // the SORT/MERGE USING and GIVING transfers alone, and their whole defect would be the parameter they do NOT
    // take: §2023:14.9.40.4 GR12a/GR15 a) and §2023:14.9.24.4 GR7a/GR12 a) each render the initiation "as if an OPEN
    // statement with the … SHARING WITH READ ONLY / SHARING WITH NO OTHER phrase had been executed", and an
    // entry point with no sharing parameter would silently drop every one of them. The implicit
    // opens render through the SAME two entries an explicit OPEN does — <see cref="FileOpen"/> for the
    // "without a SHARING phrase" arm and <see cref="FileOpenShared"/> for a phrase-bearing one — so the DRIFT IS
    // COMPILE-ENFORCED: there is no phrase-less implicit-open renderer left for a new call site to reach.

    /// <summary>The connector's two-character I-O status — <c>CobolFile.Status</c>.</summary>
    public static string FileStatus(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.Status)}({name})";

    /// <summary>Terminate the run unit on a fatal I-O status that nothing covers (a file with no FILE STATUS clause
    /// and no applicable USE procedure; A.1 item 103) — <c>CobolFile.TerminateOnUncoveredFatalStatus</c>.
    /// <paramref name="verbLiteral"/> is the statement's name as a C# string literal.</summary>
    public static string TerminateOnUncoveredFatalStatus(string name, string verbLiteral) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.TerminateOnUncoveredFatalStatus)}({name}, {verbLiteral})";

    // ── COMMIT AND ROLLBACK (ISO §2023:9.1.18) — TransactionEmitter's calls ───────────────────────────────
    //    Each names the facade by its FULL name: a COMMIT or ROLLBACK statement acts on the run unit's clauses whatever
    //    element executes it (§2023:14.9.7.1), and an APPLY COMMIT clause may name only data items, so an element that
    //    emits these calls need not describe a file, and the file-I/O namespace import is emitted only for one that does.
    private const string TransactionFacade = "global::WiseOwl.Cobol.Runtime.IO." + nameof(CobolFile);

    /// <summary>Activate the element's APPLY COMMIT clause — <c>CobolFile.ActivateApplyCommit</c>.</summary>
    public static string ActivateApplyCommit(string keyedFilesArray, string save, string restore, string storeStatus) =>
        $"{TransactionFacade}.{nameof(CobolFile.ActivateApplyCommit)}(this, {keyedFilesArray}, {save}, {restore}, {storeStatus})";

    /// <summary>Retire the element instance's clause (canceled, or an INITIAL program returned) — <c>CobolFile.RetireApplyCommit</c>.</summary>
    public static string RetireApplyCommit() => $"{TransactionFacade}.{nameof(CobolFile.RetireApplyCommit)}(this)";

    // ── The communication facility (ISO/IEC 1989:2002 Annex A.2). ──

    /// <summary>The characters in standard data format (§1985:IV.4.3.4) of the group whose storage image is <paramref name="storage"/>,
    /// composed from its layout (<see cref="ItemLength.StandardLayout"/>) by <c>CobolStandardData.Image</c>.</summary>
    public static string StandardDataImage(string storage, IReadOnlyList<ItemLength.StandardPart> layout) =>
        $"{nameof(CobolStandardData)}.{nameof(CobolStandardData.Image)}({storage}, {StandardParts(layout)})";

    /// <summary>The characters in standard data format of an elementary binary or packed item whose DISPLAY image is <paramref name="image"/>
    /// (<c>CobolStandardData.Characters</c>): the same characters <see cref="StandardDataImage"/> gives the item inside a group.</summary>
    public static string StandardDataCharacters(string image, string profile) =>
        $"{nameof(CobolStandardData)}.{nameof(CobolStandardData.Characters)}({image}, {profile})";

    private static string StandardParts(IReadOnlyList<ItemLength.StandardPart> parts) =>
        $"new {nameof(StandardDataPart)}[] {{ {string.Join(", ", parts.Select(StandardPart))} }}";

    private static string StandardPart(ItemLength.StandardPart part) =>
        $"new {nameof(StandardDataPart)}({part.Offset}, {part.Width}"
        + (part.Converted is { } item ? $", profile: {item.ProfileName}" : "")
        + (part.Count != 1 ? $", count: {part.Count}" : "")
        + (part.Members is { } members ? $", members: {StandardParts(members)}" : "")
        + ")";

    /// <summary>The COMMIT statement — <c>CobolFile.Commit</c>; the refused file's connector name or null.</summary>
    public static string Commit() => $"{TransactionFacade}.{nameof(CobolFile.Commit)}()";

    /// <summary>The ROLLBACK statement — <c>CobolFile.Rollback</c>; the refused file's connector name or null.</summary>
    public static string Rollback() => $"{TransactionFacade}.{nameof(CobolFile.Rollback)}()";

    /// <summary>§2023:14.6.13.1.3 GR8's question, asked at the raise — <c>CobolFile.RollbackDueOnFatal</c>.</summary>
    public static string RollbackDueOnFatal(string name, string checkingEnabled) =>
        $"{TransactionFacade}.{nameof(CobolFile.RollbackDueOnFatal)}({name}, {checkingEnabled})";

    /// <summary>§2023:14.6.13.1.3 GR8's unconditional ROLLBACK statement — <c>CobolFile.RollbackOnFatal</c>.</summary>
    public static string RollbackOnFatal() => $"{TransactionFacade}.{nameof(CobolFile.RollbackOnFatal)}()";

    /// <summary>A refused COMMIT/ROLLBACK on another element's file with no FILE STATUS item — <c>CobolFile.TerminateOnRefusalWithoutStatusItem</c>.</summary>
    public static string TerminateOnRefusalWithoutStatusItem(string name, string verbLiteral) =>
        $"{TransactionFacade}.{nameof(CobolFile.TerminateOnRefusalWithoutStatusItem)}({name}, {verbLiteral})";

    /// <summary>The just-read record's frame length — <c>CobolFile.LastReadLength</c>.</summary>
    public static string FileLastReadLength(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.LastReadLength)}({name})";

    // ── SORT / MERGE (CobolSort; ISO §2023:14.9.40 / §2023:14.9.24) ──

    /// <summary>The just-returned record's length (§2023:13.18.43.4 GR15) — <c>CobolSort.LastReturnedLength</c>.</summary>
    public static string SortLastReturnedLength(string sd) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.LastReturnedLength)}({sd})";

    // ── Report Writer (CobolReport; ISO §2023:13.14–§2023:13.18) ──

    /// <summary>The per-program-instance engine field of the report at <paramref name="reportIndex"/>
    /// (<c>ReportModel.CsIndex</c>) — the ONE spelling of that field, so the emitter and the place renderer
    /// cannot drift apart.
    /// <para><paramref name="depth"/> is the containment distance to the DECLARING program (0 = this one): a GLOBAL
    /// report (ISO §2023:13.18.27.4 GR2) is one engine, owned by the program that declares it and reached
    /// from a contained program through the <c>__outer</c> chain.</para></summary>
    public static string ReportEngine(int reportIndex, int depth = 0) => OuterChain(depth) + ReportEngineField(reportIndex);

    /// <summary>The name of the engine field of the report at <paramref name="reportIndex"/>, a member of its declaring program's class: <see cref="ReportEngine"/>'s, and
    /// the name <c>PlaceTree.ReportEngine</c> gives the field a tree reads.</summary>
    public static string ReportEngineField(int reportIndex) => $"__RPT_{reportIndex}";

    /// <summary>The instance-chain prefix from a contained program's class to its <paramref name="depth"/>-th
    /// container (<c>__outer.</c> repeated; empty for 0) — the ONE spelling of the walk the generated contained
    /// classes expose (<see cref="OuterField"/>).</summary>
    public static string OuterChain(int depth) => depth == 0 ? "" : string.Concat(Enumerable.Repeat(OuterField + ".", depth));

    /// <summary>The name of a contained program class's field that holds its directly containing program's instance, where GLOBAL storage, a GLOBAL report's engine
    /// and a USE GLOBAL declarative live (§2023:13.18.27.4 GR2): the one spelling <c>ProgramClassEmitter</c> declares it by and every walk out of a contained program reads.</summary>
    public const string OuterField = "__outer";

    /// <summary>Read a report counter (ISO §2023:8.4.3.15.4 GR1 — "PAGE-COUNTER and LINE-COUNTER reference temporary
    /// unsigned integer data items of class and category numeric, which are maintained for each report"): the
    /// engine's <c>PageCounter</c> / <c>LineCounter</c>. THE ONE SPELLING — the numeric renderer's sending
    /// <c>BoundReportCounterRef</c> and the place renderer's receiving <c>ReportPageCounterPlace</c> both read
    /// through here, so the two directions cannot name different members.</summary>
    public static string ReportCounterRead(int reportIndex, int depth, bool isPage) =>
        $"{ReportEngine(reportIndex, depth)}.{(isPage ? nameof(CobolReport.PageCounter) : nameof(CobolReport.LineCounter))}";

    /// <summary>Assign PAGE-COUNTER from the procedure division (ISO §2023:8.4.3.15.3 SR1; SR3 bars LINE-COUNTER and
    /// ONLY LINE-COUNTER from the receiving side) — <c>CobolReport.SetPageCounter</c>.</summary>
    public static string ReportPageCounterWrite(int reportIndex, int depth, string valueExpr) =>
        $"{ReportEngine(reportIndex, depth)}.{nameof(CobolReport.SetPageCounter)}((long)({valueExpr}));";

    /// <summary>The argument list that ADDRESSES one SUM counter for <c>CobolReport.SumImage</c> /
    /// <c>SetSumImage</c> — THE ONE SPELLING, so a read and a write of the same reference cannot select different
    /// counters. With no <paramref name="subscripts"/> it is the counter's id (GR1's identity: an entry occurrence). With subscripts it is a REPEATING entry's family: the first id of the family's
    /// block, the extent of each OCCURS level (outermost first) and the one-based subscript values, which the engine
    /// turns into the occurrence's id with §2023:8.4.2.3.4 GR2's EC-BOUND-SUBSCRIPT test. The two lists are collection
    /// expressions over <c>ReadOnlySpan</c> parameters, so the access allocates nothing.</summary>
    public static string ReportSumAddress(int counterId, IReadOnlyList<int> extents, IReadOnlyList<string> subscripts) =>
        subscripts.Count == 0
            ? counterId.ToString()
            : $"{counterId}, [{string.Join(", ", extents.Select(e => e.ToString()))}], "
              + $"[{string.Join(", ", subscripts)}]";

    /// <summary>Read a SUM counter's content as its character image under its GR1 profile <paramref name="profile"/>
    /// (ISO §2023:13.18.54.4 GR1/GR4) — <c>CobolReport.SumImage</c>. <paramref name="counterAddress"/> is
    /// <see cref="ReportSumAddress"/>'s. The counter's register is an image-carried numeric item
    /// (<c>DataItem.StoreAsImage</c>), so every consumer reads it as it reads any such item.</summary>
    public static string ReportSumImage(int reportIndex, int depth, string counterAddress, string profile) =>
        $"{ReportEngine(reportIndex, depth)}.{nameof(CobolReport.SumImage)}({counterAddress}, {profile})";

    /// <summary>A report writer OCCURS … DEPENDING repetition count (ISO §2023:13.18.38.4 GR13) —
    /// <c>CobolReport.DependingCount</c> over data-name-1's integer value, evaluated once.</summary>
    public static string ReportDependingCount(string valueExpr, int minOccurs, int maxOccurs) =>
        $"{nameof(CobolReport)}.{nameof(CobolReport.DependingCount)}({valueExpr}, {minOccurs}, {maxOccurs})";

    /// <summary>Alter a SUM counter's content from the procedure division (ISO §2023:13.18.54.4 GR12) —
    /// <c>CobolReport.SetSumImage</c>: the character image the writing statement stored through the counter's GR1
    /// profile <paramref name="profile"/>, kept as stored. <paramref name="counterAddress"/> is
    /// <see cref="ReportSumAddress"/>'s.</summary>
    public static string ReportSumStoreImage(int reportIndex, int depth, string counterAddress, string image, string profile) =>
        $"{ReportEngine(reportIndex, depth)}.{nameof(CobolReport.SetSumImage)}({counterAddress}, {image}, {profile});";

    /// <summary>Decode a spliced RECORD IMAGE back into a numeric leaf — <c>CobolNum.StoreImage</c>, the write
    /// half of <see cref="NumFormatImage"/> (the <paramref name="current"/> dummy selects the storage form's
    /// conversion, exactly as <c>CobolNum.StoreDisplay</c>'s does).</summary>
    public static string NumStoreImage(string image, string profile, string current) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.StoreImage)}({image}, {profile}, {current})";

    // ── Inter-program ABI (CobolArgAdapt / CobolPassMode; interprogram design D1/D2) — Step 9-final sweep ──

    // ── The VARIABLE-LENGTH GROUP boundary carrier (ISO §2023:8.5.1.12). A third crossing form
    //    beside the native cell and the character image, because a variable-length group has neither a fixed
    //    record window nor an invertible flat image — see CobolVarGroup.

    /// <summary>The C# type of the variable-length-group boundary carrier.</summary>
    public static string VarGroupType => nameof(CobolVarGroup);

    /// <summary>The inverse of <c>CobolDynStructure.FrameWith</c> (<see cref="RecordAreaImage.SendImageExpr"/>, ISO §2023:12.3.7.4 GR18, GR19) — the data of the READ record
    /// (<c>CobolDynStructure.UnframeWith</c>).</summary>
    public static string DynStructureUnframe(int code, string recordExpr) =>
        $"{nameof(CobolDynStructure)}.{nameof(CobolDynStructure.UnframeWith)}({code}, {recordExpr})";

    /// <summary>The empty carrier value (an unbound formal's seed).</summary>
    public static string VarGroupEmpty => $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.Empty)}";

    /// <summary>The ISO §2023:8.8.4.2.17 comparison of two compatible groups' carriers, each in its own shape —
    /// <c>VarGroupComparison.Compare</c>, &lt;0 / 0 / &gt;0; <paramref name="collateArg"/> is the <c>, __COLLATE</c> suffix or
    /// empty.</summary>
    public static string VarGroupCompare(string left, string leftShape, string right, string rightShape,
                                         string collateArg) =>
        $"{nameof(VarGroupComparison)}.{nameof(VarGroupComparison.Compare)}({left}, {leftShape}, {right}, {rightShape}{collateArg})";

    // ── The MANAGED-SLOT boundary carrier (class pointer / class object-reference). The FOURTH
    //    crossing form: its value is a managed reference with no byte image, so neither the native numeric cell
    //    nor the character image can carry it — see CobolArgAdapt.Slot.

    /// <summary>A text carrier that READS <paramref name="read"/> each time it is asked and stores nowhere — the BY CONTENT
    /// carrier of a group whose record crosses as its detached area: only a formal that cannot be laid
    /// over that record reads it, and §2023:14.2.3 GR9's record never stores back into the argument.</summary>
    public static string ReadOnlyTextView(string read) =>
        $"ManagedPointer<string>.OverField(() => {read}, static _ => {{ }})";

    /// <summary>An ANY LENGTH item's initial character — a clear bit for a boolean item, a space otherwise (the alphanumeric and national initial state). ONE answer
    /// for the program ABI's <c>CobolArgAdapt.ReturningSeed</c> (<c>ActivatedFormalEmitter</c>) and the method ABI's <c>__retLen</c> seed.</summary>
    public static char AnyLengthFillChar(PicInfo pic) => pic.Category is PicCategory.Boolean ? '0' : ' ';

    /// <summary><c>CobolArg.Unstated</c> — a boundary item with no fixed character length: the ONE
    /// spelling the emitters compare a <c>CallEmitter.BoundaryLength</c> against.</summary>
    public const int UnstatedBoundaryLength = CobolArg.Unstated;

    // ── Run-unit lifecycle (CobolFile) ──

    /// <summary>The entry wrapper's one run-unit statement: <c>ProgramRegistry.RunModule(registrar.EnsureRegistered,
    /// mainPath)</c> — the module's registration member and its main program's path literal (a module
    /// with no main is a library and has no entry wrapper, DESIGN-external-repository §7.2), handed to the runtime
    /// boundary that owns the §2023:14.6.11 / §2023:14.6.12 run-unit termination, so the module's own registration is inside it.</summary>
    public static string RunModule(string registrarEnsureRegistered, string mainPathLiteral) =>
        $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.RunModule)}({registrarEnsureRegistered}, {mainPathLiteral})";

    // ── The module's one registration member (DESIGN-external-repository §4.5, §11.2). It states the
    //    versions this compiler's runtime declares, as compiled against, as the module's repository record does
    //    (RepositoryAttributes.ModuleAttribute), so the run unit a module joins can refuse it when its
    //    runtime major or call ABI differs (RuntimeAbi.Skew). ──

    /// <summary>The body of a module's <c>EnsureRegistered()</c>: <c>ProgramRegistry.RegisterModule(registrar,
    /// runtimeVersion, callAbi, register)</c> over the module's private registrar body.</summary>
    public static string RegisterModule(string registrarClrName, string registerBody) =>
        $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.RegisterModule)}({EmitText.CsLiteral(registrarClrName)}, "
        + $"{EmitText.CsLiteral(RuntimeAbi.Version.ToString())}, {RuntimeAbi.CallAbi}, {registerBody})";

    // ── Pointers / objects ──

    /// <summary>The character offset a data-address pointer currently points at in its storage cell — the run-time
    /// displacement of a BASED item's window (<c>CobolPtr.OffsetOf</c>; <c>Binding.Model.PositionPointerOffset</c>).</summary>
    public static string PtrOffsetOf(string ptr) => $"{nameof(CobolPtr)}.{nameof(CobolPtr.OffsetOf)}({ptr})";

    /// <summary>The first cell component a data-address pointer currently addresses — the run-time base of a BASED or
    /// area-formal class's component ordinals (<c>CobolPtr.DynBaseOf</c>; <c>Binding.Model.PositionPointerDynBase</c>).</summary>
    public static string PtrDynBaseOf(string ptr) => $"{nameof(CobolPtr)}.{nameof(CobolPtr.DynBaseOf)}({ptr})";

    /// <summary>Read a pointer-class member's MANAGED SLOT of a shared storage area — <c>CobolPtr.SlotRead</c>.
    /// A class-pointer / class-object member holds a managed reference and
    /// has no byte image, so its value rides the cell's slot at the same byte offset its RESERVED bytes occupy;
    /// <paramref name="nullStateExpr"/> is the item's own <c>PicInfo.DefaultInitializer</c>, which makes ISO
    /// §2023:14.9.3.4 GR9's "data items of class object or class pointer in the allocated storage are initialized to
    /// null" the value an unwritten slot simply has. The pointer counterpart of <see cref="NatReadWindow"/>.</summary>
    public static string PtrSlotRead(string cellExpr, string byteOffsetExpr, string carrierType, string nullStateExpr) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.SlotRead)}<{carrierType}>({cellExpr}, {byteOffsetExpr}, {nullStateExpr})";

    /// <summary>Store a pointer-class member's MANAGED SLOT — <c>CobolPtr.SlotWrite</c>, the receiving twin of
    /// <see cref="PtrSlotRead"/>. The runtime stores the slot AND the member's 8 positions' pointer
    /// image; a class-object member has no image and its reserved positions are left alone, so a write
    /// through one description cannot disturb another's characters. <paramref name="carrierType"/> is the member's own
    /// carrier type, as for <see cref="PtrSlotRead"/>.</summary>
    public static string PtrSlotWrite(string cellExpr, string byteOffsetExpr, string carrierType, string valueExpr) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.SlotWrite)}<{carrierType}>({cellExpr}, {byteOffsetExpr}, {valueExpr})";

    /// <summary>The storage image of the VALUE expression of the slot-carried item <paramref name="slot"/> (a
    /// <see cref="SlotWindow.CarriesTokenImage"/> item): <c>MessageTagImage.Of</c> for a message tag, else <c>PointerImage.Of</c>
    /// (data-, program- or function-pointer by the expression's static type; DOC-A.1-216, DOC-A.1-212).</summary>
    public static string SlotImageOf(DataItem slot, string valueExpr) =>
        slot.Pic!.Category is PicCategory.MessageTag
            ? $"{nameof(MessageTagImage)}.{nameof(MessageTagImage.Of)}({valueExpr})"
            : $"{nameof(PointerImage)}.{nameof(PointerImage.Of)}({valueExpr})";

    /// <summary>The slot VALUE the eight positions <paramref name="imageExpr"/> stand for - the inverse of <see cref="SlotImageOf"/>:
    /// the decoder of the slot-carried item's own category, as the file record codec's FromImage calls it.</summary>
    public static string SlotFromImage(DataItem slot, string imageExpr) => slot.Pic!.Category switch
    {
        PicCategory.MessageTag => $"{nameof(MessageTagImage)}.{nameof(MessageTagImage.TagOf)}({imageExpr})",
        PicCategory.Pointer => $"{nameof(PointerImage)}.{nameof(PointerImage.DataPointerOf)}({imageExpr})",
        PicCategory.ProgramPointer => $"{nameof(PointerImage)}.{nameof(PointerImage.ProgramPointerOf)}({imageExpr})",
        PicCategory.FunctionPointer => $"{nameof(PointerImage)}.{nameof(PointerImage.FunctionPointerOf)}({imageExpr})",
        _ => throw new InvalidOperationException($"'{slot.CobolName}' is slot-carried with no token image (kb/Work PB4838)"),
    };

    // ── A CELL-BACKED area's VARIABLE-LENGTH half — StorageCell's component slots ──────────

    /// <summary>The current content of a dynamic-length member of a cell-backed area — <c>StorageCell.DynAt</c>.
    /// <paramref name="ordinal"/> is the component ordinal expression (<c>Place.CellComponents</c>).
    /// <para>⛔ THE SLOT HOLDS THE MEMBER'S IMAGE, NOT ITS CHARACTERS: the cell is a byte-addressed
    /// storage area, and the slot of a NATIONAL item is its UTF-16BE image (two image characters a position, D-N1), the
    /// form every other reader of the slot - the group's contiguous image, its carrier, a record image - takes as it
    /// is. <paramref name="national"/> decodes it to the item's national characters (<see cref="NatFromStorage"/>), and
    /// <see cref="CellDynWrite"/> and the cell seeds encode them.</para></summary>
    public static string CellDynRead(string cellExpr, string ordinal, bool national = false) =>
        national ? NatFromStorage($"{cellExpr}.{nameof(StorageCell.DynAt)}((int)({ordinal}))")
                 : $"{cellExpr}.{nameof(StorageCell.DynAt)}((int)({ordinal}))";

    /// <summary>The SENDING read of a dynamic-length item through a description that does not own its storage —
    /// <c>CobolDynString.Agree</c>, ISO §2023:14.6.13.2 GR5's agreement with THIS description's maximum size.
    /// <paramref name="valueExpr"/> is the plain read; the result is the same content.</summary>
    public static string DynAgree(string valueExpr, int maxSize) =>
        $"{nameof(CobolDynString)}.{nameof(CobolDynString.Agree)}({valueExpr}, {maxSize})";

    /// <summary>Store a dynamic-length member's new content — <c>StorageCell.SetDynAt</c>, the receiving twin of
    /// <see cref="CellDynRead"/>. <paramref name="valueExpr"/> already carries §2023:8.5.1.10.4's receiving rule;
    /// <paramref name="national"/> stores the item's UTF-16BE image (<see cref="NatBytes"/>), which is what the slot holds.</summary>
    public static string CellDynWrite(string cellExpr, string ordinal, string valueExpr, bool national = false) =>
        $"{cellExpr}.{nameof(StorageCell.SetDynAt)}((int)({ordinal}), {(national ? NatBytes(valueExpr) : valueExpr)})";

    /// <summary>A cell-backed area's dynamic-capacity table, asked to agree with the referencing description's FROM
    /// minimum and element width (ISO §2023:14.6.13.2 GR6) — <c>StorageCell.DynTableAt</c>.</summary>
    public static string CellDynTable(string cellExpr, string ordinal, int min, int elementWidth) =>
        $"{cellExpr}.{nameof(StorageCell.DynTableAt)}((int)({ordinal}), {min}, {elementWidth})";

    /// <summary>A C# collection expression of int constants — the <c>ReadOnlySpan&lt;int&gt;</c> layout arguments
    /// of the cell's variable-length group helpers (constant data, so no allocation at the call).</summary>
    private static string IntSpan(IEnumerable<int> xs) => $"[{string.Join(", ", xs)}]";

    /// <summary>A cell-backed variable-length group's CONTIGUOUS image (§2023:8.5.1.11.2) — <c>StorageCell.ContiguousAt</c>.
    /// <paramref name="dynTable"/> is each component's table element width, 0 for a dynamic-length item.</summary>
    public static string CellVarContiguous(string cellExpr, string fixedAtExpr, int width, string dynBase,
                                           IEnumerable<int> dynFixedAt, IEnumerable<int> dynTable,
                                           OdoTail odo, string count, IReadOnlyList<CellGroupShape?> dynElem) =>
        $"{cellExpr}.{nameof(StorageCell.ContiguousAt)}({fixedAtExpr}, {width}, (int)({dynBase}), {IntSpan(dynFixedAt)}, {IntSpan(dynTable)}, {OdoTailOf(odo)}, {count}{CellElemShapes(dynElem)})";

    /// <summary>The trailing <c>elems</c> argument of <c>StorageCell.ContiguousAt</c>, <c>VarGroupAt</c> and
    /// <c>StoreVarGroupAt</c>: for each component that is a
    /// dynamic-capacity table of VARIABLE-LENGTH elements, the element's window shape (<c>CellGroupShape</c>); nothing when no component has one.</summary>
    private static string CellElemShapes(IReadOnlyList<CellGroupShape?> shapes) =>
        shapes.All(s => s is null) ? "" : $", [{string.Join(", ", shapes.Select(CellShapeText))}]";

    private static string CellShapeText(CellGroupShape? s) => s is null ? "null"
        : $"new {nameof(CellGroupShape)}({s.Width}, {IntSpan(s.DynFixedAt)}, {IntSpan(s.DynTable)}, {IntSpan(s.DynMax)}, {IntSpan(s.DynLayout)}"
          + (s.Elems is null || s.Elems.All(e => e is null) ? ")" : $", [{string.Join(", ", s.Elems.Select(CellShapeText))}])");

    /// <summary>The OCCURS DEPENDING table a variable-length group holds as its trailing storage (<c>OdoTail</c>), as the argument of the cell's group helpers and of a record layout; <c>default</c> for
    /// a group that holds none. <paramref name="odo"/> is the table's element width, maximum count and components per
    /// occurrence (zero when absent), and for a table counted in bits its lead bits, unit and the last occurrence's
    /// trailing filler.</summary>
    private static string OdoTailOf(OdoTail odo) =>
        odo.Max <= 0 ? "default"
        : odo.PositionsPerCharacter <= 1 ? $"new {nameof(OdoTail)}({odo.Elem}, {odo.Max}, {odo.Comps})"
        : $"new {nameof(OdoTail)}({odo.Elem}, {odo.Max}, {odo.Comps}, {odo.Lead}, {odo.PositionsPerCharacter}"
          + (odo.Trailing == 0 ? ")" : $", {odo.Trailing})");

    /// <summary>Make a contiguous image a cell-backed variable-length group's content — <c>StorageCell.StoreContiguousAt</c>,
    /// whose value says whether the image stated its own OCCURS DEPENDING count. <paramref name="count"/> is the count
    /// to decompose a table of variable-length elements at when it did not, null for the default.</summary>
    public static string CellVarStoreContiguous(string cellExpr, string fixedAtExpr, int width, string dynBase,
                                                IEnumerable<int> dynFixedAt, IEnumerable<int> dynMax,
                                                IEnumerable<int> dynStructure, IEnumerable<int> dynTable,
                                                OdoTail odo, string imageExpr,
                                                string? extentsExpr = null, bool fixedForm = false, string? count = null) =>
        $"{cellExpr}.{nameof(StorageCell.StoreContiguousAt)}({fixedAtExpr}, {width}, (int)({dynBase}), "
        + $"{IntSpan(dynFixedAt)}, {IntSpan(dynMax)}, {IntSpan(dynStructure)}, {IntSpan(dynTable)}, {OdoTailOf(odo)}, {imageExpr}, {extentsExpr ?? "null"}"
        + $"{(fixedForm ? ", true" : "")}{(count is null ? "" : $", count: {count}")})";

    /// <summary>The checked narrowing of an object reference delivered back across a UNIVERSAL invocation into a
    /// receiving item of CLR type <paramref name="clrType"/> (no trailing <c>?</c>) — see
    /// <see cref="CobolObject.NarrowUniversal{T}"/>.</summary>
    public static string ObjNarrowUniversal(string clrType, string box, string what, string rule) =>
        $"{nameof(CobolObject)}.{nameof(CobolObject.NarrowUniversal)}<{clrType}>({box}, "
        + $"{CSharpLiteral.Format(what, quote: true)}, "
        + $"{CSharpLiteral.Format(rule, quote: true)})";

    /// <summary>An object-reference value AS AN EXCEPTION OBJECT — the <c>CobolObject?</c> the runtime's
    /// exception-object slots take (<c>ExceptionState.SetObject</c> for RAISE identifier-1, §2023:14.9.29.4;
    /// <c>SetPropagatingObject</c> for GOBACK/EXIT RAISING identifier-1, §2023:14.9.18.4 GR1b.2). An
    /// interface-described reference (§2023:13.18.60.4 GR22c) is emitted as its C# INTERFACE type, which has no
    /// implicit conversion to the class root, so the explicit reference conversion is written here once for every
    /// raise site (without it `GOBACK RAISING` and `RAISE` of an interface-typed identifier fail with a
    /// Roslyn CS1503 on conforming source). Every object a COBOL reference can hold is a <c>CobolObject</c>, so
    /// the conversion cannot fail at run time.</summary>
    public static string AsExceptionObject(string objectRefExpr) => $"({nameof(CobolObject)}?)({objectRefExpr})";

    // ── USAGE BIT record images (ISO §2023:13.18.60.4 GR5 / §2023:8.5.1.6.3; design D19) ──
    // The VALUE carrier stays a '0'/'1' string for both boolean usages; only USAGE BIT's IMAGE is packed.

    /// <summary>Pack a bit run's carrier into its packed record image — <c>CobolBits.Pack</c>.</summary>
    public static string BitsPack(string bitsExpr, string countExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.Pack)}({bitsExpr}, {countExpr})";

    /// <summary>Pack every boolean position the carrier holds — <c>CobolBits.Pack(bits)</c>. For an operand
    /// whose position count is the carrier's own length (a reference-modified usage-bit slice, §2023:8.4.3.3.4 GR5c), so the slice expression is evaluated once and no count is re-derived at the call site.</summary>
    public static string BitsPackAll(string bitsExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.Pack)}({bitsExpr})";

    /// <summary>Unpack a packed image slice back to the run's carrier — <c>CobolBits.Unpack</c>.</summary>
    public static string BitsUnpack(string imageExpr, string countExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.Unpack)}({imageExpr}, {countExpr})";

    /// <summary>The UTF-16BE byte serialization of a national string — <c>NationalImage.Bytes</c> (D-N1; the ONE
    /// national→bytes reduction, shared with the runtime CONVERT NAT arm).</summary>
    public static string NatBytes(string expr) =>
        $"{nameof(NationalImage)}.{nameof(NationalImage.Bytes)}({expr})";

    /// <summary>Read a Tier-B REDEFINES member's BIT window out of the class's ONE byte backing —
    /// <c>CobolBits.ReadWindow</c>. The §2023:13.18.44.4 GR1 storage association is stated in BITS, and
    /// §2023:13.18.29.4 GR1c sends a bit group's members through §2023:8.5.1.6.3, so a bit member of a redefines class
    /// is located at a BIT offset in the shared area, not a byte one.</summary>
    public static string BitsReadWindow(string imageExpr, string startBitExpr, string countExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.ReadWindow)}({imageExpr}, {startBitExpr}, {countExpr})";

    /// <summary>Splice a Tier-B REDEFINES member's BIT window back into the class's ONE byte backing, leaving
    /// every other bit of it untouched — <c>CobolBits.WriteWindow</c>, the receiving twin of
    /// <see cref="BitsReadWindow"/>. Leaving the neighbouring bits alone is what makes two
    /// same-level bit members that SHARE a byte (§2023:8.5.1.6.3) independent receivers.</summary>
    public static string BitsWriteWindow(string imageExpr, string startBitExpr, string bitsExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.WriteWindow)}({imageExpr}, {startBitExpr}, {bitsExpr})";

    /// <summary>The national read of a Tier-B window over the class's one byte backing —
    /// <c>NationalImage.ReadWindow</c>. A national character position occupies TWO bytes of the
    /// byte-addressed backing (ISO §2023:13.18.60.4 GR8 leaves the size to the implementor; D-N1 pins two), so the
    /// window's bytes are transcoded back to the member's value carrier — the inverse of
    /// <see cref="NatBytes"/>, and the national counterpart of <see cref="BitsReadWindow"/>. The offset is
    /// 0-BASED (the window helpers' convention, unlike the 1-based <see cref="StrRefMod"/>).</summary>
    public static string NatReadWindow(string imageExpr, string startByteExpr, string positionsExpr) =>
        $"{nameof(NationalImage)}.{nameof(NationalImage.ReadWindow)}({imageExpr}, {startByteExpr}, {positionsExpr})";

    /// <summary>The national content of a WHOLE storage image, for a receiver whose length is its content's (a
    /// dynamic-length national item, §2023:8.5.1.10.4) — <c>NationalImage.FromStorage</c>, an odd tail completed with the
    /// alphanumeric space (design D-N8).</summary>
    public static string NatFromStorage(string imageExpr) =>
        $"{nameof(NationalImage)}.{nameof(NationalImage.FromStorage)}({imageExpr})";

    /// <summary>Splice a value into a national window of the class backing, leaving every other byte untouched —
    /// <c>NationalImage.WriteWindow</c>, the receiving twin of <see cref="NatReadWindow"/>. The
    /// fit to exactly the member's position count is the helper's, done in POSITIONS before serialization.</summary>
    public static string NatWriteWindow(string imageExpr, string startByteExpr, string positionsExpr, string valueExpr) =>
        $"{nameof(NationalImage)}.{nameof(NationalImage.WriteWindow)}({imageExpr}, {startByteExpr}, {positionsExpr}, {valueExpr})";

    /// <summary>A <c>CobolIntrinsics</c> call. <paramref name="method"/> is an <see cref="IntrinsicBody"/> constant, so a
    /// renamed member and the TYPE both break the build here.</summary>
    public static string Intrinsic(string method, string args) =>
        ConstantFold.Call($"{nameof(CobolIntrinsics)}.{method}({args})");

    /// <summary>The predefined object reference EXCEPTION-OBJECT (ISO §2023:8.4.3.6.4 GR1/GR2 — "the current
    /// exception object", one instance per run unit), read from the run unit's ONE exception state.
    /// <para>⛔ FULLY QUALIFIED, AND THAT IS THE FIX RATHER THAN THE STYLE. Every other
    /// <c>ExceptionState</c> emission is reachable only when the EC model is active or a class exists, which is
    /// exactly when <c>ProgramEmitter</c> writes <c>using WiseOwl.Cobol.Runtime.Exceptions;</c> — but a reference to
    /// this register needs NEITHER: <c>SET U TO EXCEPTION-OBJECT</c> in a declarative-free, class-free program
    /// emitted a bare <c>ExceptionState.ExceptionObject</c> and the backend failed with CS0103 on generated C#
    /// the user cannot see. Qualifying the name here makes the emission independent of the conditional using,
    /// and keeps the zero-scaffolding invariant (SSOT §18.16) intact for programs that reference nothing.</para></summary>
    public static string ExceptionObjectRead { get; } =
        $"global::WiseOwl.Cobol.Runtime.Exceptions.{nameof(Runtime.Exceptions.ExceptionState)}"
        + $".{nameof(Runtime.Exceptions.ExceptionState.ExceptionObject)}";

    /// <summary>The SDIDI lane's subsidiary quotient (§2023:14.9.12.4 GR6c) - the SDIDI quotient truncated
    /// at the GIVING receiver's scale.</summary>
    public static string DecSubsidiaryQuotient(string quotient, int scale) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.SubsidiaryQuotient)}({quotient}, {scale})";

    /// <summary>The COMPILE-TIME WHEN-COMPILED stamp format (a typed passthrough):
    /// the §2023:15.99.3 RV2 compilation timestamp is baked as a constant with the SAME runtime formatter the
    /// generated CURRENT-DATE call uses.</summary>
    public static string DateFormat21(DateTimeOffset t) => CobolDate.Format21(t);

    /// <summary>The COMPILE-TIME fractional-second count of a literal time format (§2023:15.79 — the result scale
    /// is format-derived at compile time), through the ONE runtime format analyzer.</summary>
    public static int DateFormatFractionDigits(string format) => CobolDate.FormatFractionDigits(format);

    // ── The expression and condition renderers' runtime names: every name
    //    NumericRenderer, ConditionRenderer and OperandText wrote out for themselves, so RuntimeApiGuardTests holds them at zero.
    //    A member that answers at COMPILE time calls the runtime (so a runtime change of the rule is the compiler's too); every
    //    other one returns the emitted text.

    /// <summary>The decimal lane's dyadic operation for the arithmetic operator <paramref name="op"/> (<c>CobolDec.Add</c>,
    /// <c>Sub</c>, <c>Mul</c>, <c>Div</c>) under the intermediate rounding <paramref name="modeExpr"/>.</summary>
    public static string DecDyadic(string op, string left, string right, string modeExpr) => op switch
    {
        "+" => $"{nameof(CobolDec)}.{nameof(CobolDec.Add)}({left}, {right}, {modeExpr})",
        "-" => $"{nameof(CobolDec)}.{nameof(CobolDec.Sub)}({left}, {right}, {modeExpr})",
        "*" => $"{nameof(CobolDec)}.{nameof(CobolDec.Mul)}({left}, {right}, {modeExpr})",
        "/" => $"{nameof(CobolDec)}.{nameof(CobolDec.Div)}({left}, {right}, {modeExpr})",
        _ => throw new ArgumentException($"no decimal operator '{op}'", nameof(op)),
    };

    /// <summary>A binary64 dyadic operation (ISO §2023:8.8.1.3, native arithmetic): with <paramref name="taken"/> null, the bare IEEE
    /// operator for a sum, difference or product and <c>CobolFloat.Div</c> for a quotient (a zero divisor is a size error whether
    /// or not checking is enabled); with the checks taken, <c>CobolFloat.AddChecked</c>, <c>SubChecked</c>,
    /// <c>MulChecked</c> or <c>DivChecked</c>.</summary>
    public static string FloatBinary(string op, string x, string y, string? taken)
    {
        string? fn = (op, taken is not null) switch
        {
            ("/", false) => nameof(CobolFloat.Div),
            ("+" or "-" or "*", false) => null,
            ("+", true) => nameof(CobolFloat.AddChecked),
            ("-", true) => nameof(CobolFloat.SubChecked),
            ("*", true) => nameof(CobolFloat.MulChecked),
            ("/", true) => nameof(CobolFloat.DivChecked),
            _ => throw new InvalidOperationException($"no binary64 operator '{op}'"),
        };
        return fn is null ? $"({x} {op} {y})" : $"{nameof(CobolFloat)}.{fn}({x}, {y}{(taken is null ? "" : ", " + taken)})";
    }

    /// <summary>⚠ COMPILE TIME: the digits-only characters a numeric literal sends to a group (<c>CobolNum.GroupDigits</c>;
    /// <see cref="NumGroupDigits"/> is the run-time spelling).</summary>
    public static string NumGroupDigitsOf(string literalText) => CobolNum.GroupDigits(literalText);

    /// <summary>The equality of two boolean values (<c>CobolBool.Equal</c>; ISO §2023:8.8.4.2.8).</summary>
    public static string BoolEqual(string left, string right) => $"{nameof(CobolBool)}.{nameof(CobolBool.Equal)}({left}, {right})";

    /// <summary>The NUMERIC class test of a non-numeric operand (<c>CobolClass.IsNumeric</c>; ISO §2023:8.8.4.4.4 GR3).</summary>
    public static string ClassIsNumeric(string operand) => $"{nameof(CobolClass)}.{nameof(CobolClass.IsNumeric)}({operand})";

    /// <summary>The ALPHABETIC class test (<c>CobolClass.IsAlphabetic</c>; ISO §2023:8.8.4.4.4 GR3). <paramref name="classification"/>
    /// is the trailing classification argument, possibly empty.</summary>
    public static string ClassIsAlphabetic(string operand, string classification) =>
        $"{nameof(CobolClass)}.{nameof(CobolClass.IsAlphabetic)}({operand}{classification})";

    /// <summary>⛔ THE MEMBER ANCHORS OF EMITTED TEXT (DESIGN-architecture-review §8.3 (9)): one constant per
    /// runtime member an emitter spells into the C# it writes, <c>Type.Member</c>, built from <c>nameof</c> so that a runtime
    /// rename breaks THIS file at compile time instead of every compiled program at Roslyn time. An emitter writes
    /// <c>{RuntimeApi.Access.ExceptionStateSet}(…)</c> where it once wrote <c>ExceptionState.Set(…)</c>, and the text it
    /// emits is the same. <c>RuntimeApiGuardTests</c> counts every runtime type name (read from the runtime assembly, not
    /// by a <c>Cobol</c> prefix) in a CodeGen file's string literals, so a new bare one fails there. A constant no source in
    /// <c>src/</c> reads fails <c>RuntimeAccessReaderDriftTests</c>, so the change that converts its last emitter deletes it.</summary>
    public static class Access
    {
        public const string AcceptSourceDate = $"{nameof(AcceptSource)}.{nameof(AcceptSource.Date)}";
        public const string AcceptSourceDateYYYYMMDD = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DateYYYYMMDD)}";
        public const string AcceptSourceDay = $"{nameof(AcceptSource)}.{nameof(AcceptSource.Day)}";
        public const string AcceptSourceDayOfWeek = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DayOfWeek)}";
        public const string AcceptSourceDayYYYYDDD = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DayYYYYDDD)}";
        public const string AcceptSourceDevice = $"{nameof(AcceptSource)}.{nameof(AcceptSource.Device)}";
        public const string AcceptSourceDeviceBoolean = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DeviceBoolean)}";
        public const string AcceptSourceDeviceFloat = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DeviceFloat)}";
        public const string AcceptSourceTime = $"{nameof(AcceptSource)}.{nameof(AcceptSource.Time)}";

        public const string DispatchResultHandledNonfatal = $"{nameof(DispatchResult)}.{nameof(DispatchResult.HandledNonfatal)}";
        public const string DispatchResultIsTransfer = $"{nameof(DispatchResult)}.{nameof(DispatchResult.IsTransfer)}";
        public const string DispatchResultNoHandler = $"{nameof(DispatchResult)}.{nameof(DispatchResult.NoHandler)}";
        public const string DispatchResultNormal = $"{nameof(DispatchResult)}.{nameof(DispatchResult.Normal)}";
        public const string DispatchResultRanAHandler = $"{nameof(DispatchResult)}.{nameof(DispatchResult.RanAHandler)}";
        public const string DispatchResultResumeNext = $"{nameof(DispatchResult)}.{nameof(DispatchResult.ResumeNext)}";
        public const string DispatchResultSuppressesFatal = $"{nameof(DispatchResult)}.{nameof(DispatchResult.SuppressesFatal)}";
        public const string DispatchResultTerminatesSortMerge = $"{nameof(DispatchResult)}.{nameof(DispatchResult.TerminatesSortMerge)}";

        public const string ElementReturnReturned = $"{nameof(ElementReturn)}.{nameof(ElementReturn.Returned)}";

        public const string ExceptionCatalogIoBit = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.IoBit)}";
        public const string ExceptionCatalogIsFatalIoStatus = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.IsFatalIoStatus)}";
        public const string ExceptionCatalogIsIoName = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.IsIoName)}";
        public const string ExceptionCatalogUnderLevel2 = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.UnderLevel2)}";

        public const string ExceptionStateClear = $"{nameof(ExceptionState)}.{nameof(ExceptionState.Clear)}";
        public const string ExceptionStateConvertObjectPropagationToNamed = $"{nameof(ExceptionState)}.{nameof(ExceptionState.ConvertObjectPropagationToNamed)}";
        public const string ExceptionStateDataIncompatibleDeferBegin = $"{nameof(ExceptionState)}.{nameof(ExceptionState.DataIncompatibleDeferBegin)}";
        public const string ExceptionStateDataIncompatibleDeferEnd = $"{nameof(ExceptionState)}.{nameof(ExceptionState.DataIncompatibleDeferEnd)}";
        public const string ExceptionStateDataIncompatibleError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.DataIncompatibleError)}";
        public const string ExceptionStateEnterStatement = $"{nameof(ExceptionState)}.{nameof(ExceptionState.EnterStatement)}";
        public const string ExceptionStateExceptionObject = $"{nameof(ExceptionState)}.{nameof(ExceptionState.ExceptionObject)}";
        public const string ExceptionStateExitStatement = $"{nameof(ExceptionState)}.{nameof(ExceptionState.ExitStatement)}";
        public const string ExceptionStateFlowGlobalExitError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.FlowGlobalExitError)}";
        public const string ExceptionStateFlowGlobalGobackError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.FlowGlobalGobackError)}";
        public const string ExceptionStateLastStatement = $"{nameof(ExceptionState)}.{nameof(ExceptionState.LastStatement)}";
        public const string ExceptionStateMarkDeclarativesNotNormal = $"{nameof(ExceptionState)}.{nameof(ExceptionState.MarkDeclarativesNotNormal)}";
        public const string ExceptionStateOoUniversalChecking = $"{nameof(ExceptionState)}.{nameof(ExceptionState.OoUniversalChecking)}";
        public const string ExceptionStatePerformVaryingIndexError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.PerformVaryingIndexError)}";
        public const string ExceptionStatePopPerformFrame = $"{nameof(ExceptionState)}.{nameof(ExceptionState.PopPerformFrame)}";
        public const string ExceptionStatePushAllCheckingOff = $"{nameof(ExceptionState)}.{nameof(ExceptionState.PushAllCheckingOff)}";
        public const string ExceptionStatePushPerformFrame = $"{nameof(ExceptionState)}.{nameof(ExceptionState.PushPerformFrame)}";
        public const string ExceptionStateRaiseNotEnabled = $"{nameof(ExceptionState)}.{nameof(ExceptionState.RaiseNotEnabled)}";
        public const string ExceptionStateRestoreChecking = $"{nameof(ExceptionState)}.{nameof(ExceptionState.RestoreChecking)}";
        public const string ExceptionStateRunTopFrame = $"{nameof(ExceptionState)}.{nameof(ExceptionState.RunTopFrame)}";
        public const string ExceptionStateSaveChecking = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SaveChecking)}";
        // Fully qualified, as ExceptionObjectRead is: an ON SIZE ERROR phrase enables checking itself (§2002:14.6.4, §2023:14.7.5), so a
        // statement with the phrase records the last exception status in a program whose EC model is otherwise inactive, where
        // ProgramEmitter writes no `using WiseOwl.Cobol.Runtime.Exceptions;`.
        public const string ExceptionStateSet = $"global::WiseOwl.Cobol.Runtime.Exceptions.{nameof(ExceptionState)}.{nameof(ExceptionState.Set)}";
        public const string ExceptionStateSetObject = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetObject)}";
        public const string ExceptionStateSetPropagating = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetPropagating)}";
        public const string ExceptionStateSetPropagatingLast = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetPropagatingLast)}";
        public const string ExceptionStateSetPropagatingObject = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetPropagatingObject)}";
        public const string ExceptionStateStageAutomaticPropagation = $"{nameof(ExceptionState)}.{nameof(ExceptionState.StageAutomaticPropagation)}";
        public const string ExceptionStateTakePropagatedObject = $"{nameof(ExceptionState)}.{nameof(ExceptionState.TakePropagatedObject)}";
        public const string ExceptionStateTakeRaisedPropagation = $"{nameof(ExceptionState)}.{nameof(ExceptionState.TakeRaisedPropagation)}";

        public const string ExternalSwitchesGet = $"{nameof(ExternalSwitches)}.{nameof(ExternalSwitches.Get)}";
        public const string ExternalSwitchesSet = $"{nameof(ExternalSwitches)}.{nameof(ExternalSwitches.Set)}";

        public const string FileLockModeAutomatic = $"{nameof(FileLockMode)}.{nameof(FileLockMode.Automatic)}";
        public const string FileLockModeManual = $"{nameof(FileLockMode)}.{nameof(FileLockMode.Manual)}";
        public const string FileLockModeNone = $"{nameof(FileLockMode)}.{nameof(FileLockMode.None)}";

        public const string FileRecordLockNone = $"{nameof(FileRecordLock)}.{nameof(FileRecordLock.None)}";
        public const string FileRecordLockWithLock = $"{nameof(FileRecordLock)}.{nameof(FileRecordLock.WithLock)}";
        public const string FileRecordLockWithNoLock = $"{nameof(FileRecordLock)}.{nameof(FileRecordLock.WithNoLock)}";

        public const string FileRetryKindForever = $"{nameof(FileRetryKind)}.{nameof(FileRetryKind.Forever)}";
        public const string FileRetryKindNone = $"{nameof(FileRetryKind)}.{nameof(FileRetryKind.None)}";
        public const string FileRetryKindSeconds = $"{nameof(FileRetryKind)}.{nameof(FileRetryKind.Seconds)}";
        public const string FileRetryKindTimes = $"{nameof(FileRetryKind)}.{nameof(FileRetryKind.Times)}";

        public const string FileSharingAllOther = $"{nameof(FileSharing)}.{nameof(FileSharing.AllOther)}";
        public const string FileSharingNoOther = $"{nameof(FileSharing)}.{nameof(FileSharing.NoOther)}";
        public const string FileSharingReadOnly = $"{nameof(FileSharing)}.{nameof(FileSharing.ReadOnly)}";

        public const string FunctionPointerNull = $"{nameof(FunctionPointer)}.{nameof(FunctionPointer.Null)}";
        public const string FunctionPointerSameTarget = $"{nameof(FunctionPointer)}.{nameof(FunctionPointer.SameTarget)}";

        public const string LocaleCategorySetAll = $"{nameof(LocaleCategorySet)}.{nameof(LocaleCategorySet.All)}";

        public const string ManagedPointerAt = $"{nameof(ManagedPointer)}.{nameof(ManagedPointer.At)}";
        public const string ManagedPointerNull = $"{nameof(ManagedPointer)}.{nameof(ManagedPointer.Null)}";
        public const string ManagedPointerSameTarget = $"{nameof(ManagedPointer)}.{nameof(ManagedPointer.SameTarget)}";

        public const string MessageTagNull = $"{nameof(MessageTag)}.{nameof(MessageTag.Null)}";
        public const string MessageTagSameParty = $"{nameof(MessageTag)}.{nameof(MessageTag.SameParty)}";

        public const string NotImplementedRun = $"{nameof(NotImplemented)}.{nameof(NotImplemented.Run)}";
        public const string NotImplementedValue = $"{nameof(NotImplemented)}.{nameof(NotImplemented.Value)}";

        public const string OpenTapePhraseNone = $"{nameof(OpenTapePhrase)}.{nameof(OpenTapePhrase.None)}";

        public const string ProgramPointerNull = $"{nameof(ProgramPointer)}.{nameof(ProgramPointer.Null)}";
        public const string ProgramPointerSameTarget = $"{nameof(ProgramPointer)}.{nameof(ProgramPointer.SameTarget)}";

        public const string ProgramRegistryAddressNotLocated = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.AddressNotLocated)}";
        public const string ProgramRegistryCallFunctionPointer = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.CallFunctionPointer)}";
        public const string ProgramRegistryCallPointer = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.CallPointer)}";
        public const string ProgramRegistryCallProgram = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.CallProgram)}";
        public const string ProgramRegistryCancel = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.Cancel)}";
        public const string ProgramRegistryEntryOf = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.EntryOf)}";
        public const string ProgramRegistryFunctionAddressOf = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.FunctionAddressOf)}";
        public const string ProgramRegistryFunctionSignatureMatches = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.FunctionSignatureMatches)}";
        public const string ProgramRegistryRegister = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.Register)}";

        public const string RecordFormatKindsNone = $"{nameof(RecordFormatKinds)}.{nameof(RecordFormatKinds.None)}";

        public const string RunUnitCurrent = $"{nameof(RunUnit)}.{nameof(RunUnit.Current)}";

        public const string StorageEndActivationEnded = $"{nameof(StorageEnd)}.{nameof(StorageEnd.ActivationEnded)}";

        public const string WriteAdvanceNone = $"{nameof(WriteAdvance)}.{nameof(WriteAdvance.None)}";
    }
}
