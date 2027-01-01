// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Intrinsics;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

using Named = WiseOwl.Cobol.Lowering.Emit.IntrinsicNodes.Named;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>What a function's call takes from the program rather than from its arguments: the optional named arguments of the settings in force, the
/// collating sequence, the character classification, the locale, a file connector's key and the compilation's own facts.</summary>
internal sealed class FunctionSettings(EmitContext ctx)
{
    /// <summary>The <c>DECIMAL-POINT IS COMMA</c> argument of the NUMVAL family's scans, passed only when the program states the clause.</summary>
    internal IEnumerable<Named> CommaFlag => Flag("commaMode", ctx.Data.Configuration.DecimalPointIsComma);

    /// <summary>The ANYCASE named argument (§2023:15.68.3 AR4f / §2023:15.37.4 RV4, the one <see cref="BoundIntrinsicCall.Anycase"/>
    /// flag), passed only when present.</summary>
    internal static IEnumerable<Named> AnycaseFlag(BoundIntrinsicCall ic) => Flag("anycase", ic.Anycase);

    /// <summary>The classification an ANYCASE fold reads (§2023:15.57.4 RV3). ANYCASE is DEFINED as "the rules
    /// for the LOWER-CASE function without the LOCALE argument" (§2023:15.37.4 RV4, §2023:15.87.4 RV5, §2023:15.68.3 AR4f), and that
    /// function maps case through the module's CHARACTER CLASSIFICATION when it has one - so the matchers receive the
    /// same selector the UPPER-CASE / LOWER-CASE arms do (<see cref="Classification"/>, keyed on
    /// argument-1's class), only when the module has a classification and an ANYCASE comparison is in play.</summary>
    internal IEnumerable<Named> AnycaseClassification(BoundIntrinsicCall ic) =>
        ctx.Data.Configuration.Classification is not null
        && (ic.Anycase || (ic.SubstituteModes?.Any(m => (m & 4) != 0) ?? false))
            ? [new Named("classification", Classification(ic.Args[0]))] : [];

    /// <summary>The §2023:15.93.4/§2023:15.94.4 RV1b digit-cap named argument, derived from the mode
    /// (<see cref="ArithmeticModes.NumvalDigitCap"/>, the one table, keyed on the mode the standard keys its
    /// three sub-notes on), omitted when the cap is the runtime's own default.</summary>
    internal IEnumerable<Named> DigitCapFlag =>
        ArithmeticModes.NumvalDigitCap(ctx.CurrentOptions.Arithmetic, ctx.Data.DialectLevel) is var cap && cap != ArithmeticModes.DefaultDigitCap
            ? [new Named("digitCap", Int(cap))] : [];

    /// <summary>NUMVAL's embedded-space rule (<see cref="DialectBehavior.NumvalSpacesBeforeFirstDigitIgnored"/>): named only at 85 and
    /// 2002, whose figure alone admits spaces; omitted at the runtime's default (the 2014 rule).</summary>
    internal IEnumerable<Named> NumvalSpacesFlag =>
        DialectBehaviors.IsActive(DialectBehavior.NumvalSpacesBeforeFirstDigitIgnored, ctx.Data.DialectLevel)
            ? [] : [new Named("spacesBeforeFirstDigitIgnored", Flg(false))];

    /// <summary>The edition's NUMVAL-F argument rules as named arguments (<see cref="NumvalFArgumentRules"/>), omitted at the runtime's own defaults (the 2014
    /// rules), so every later edition's call stays byte-stable.</summary>
    internal IEnumerable<Named> ExponentRulesFlags =>
        NumvalFArgumentRules.Of(ctx.Data.DialectLevel) is var rules && rules != NumvalFArgumentRules.From2014
            ? [new Named("exponentDigits", Int(rules.ExponentDigits)), new Named("embeddedSpacesIgnored", Flg(rules.EmbeddedSpacesIgnored))] : [];

    /// <summary>TEST-NUMVAL-F's magnitude leg named argument (§2014:15.88.3 RV1 NOTE 6), from the one table
    /// <see cref="ArithmeticModes.NumvalFCapacityExponent"/>; omitted where the mode and edition state no such leg.</summary>
    internal IEnumerable<Named> CapacityExponentFlag =>
        ArithmeticModes.NumvalFCapacityExponent(ctx.CurrentOptions.Arithmetic, ctx.Data.DialectLevel) is int cap ? [new Named("capacityExponent", Int(cap))] : [];

    /// <summary>The <c>&gt;&gt;LEAP-SECOND ON</c> argument every §2023:15.3 date/time function that reads a seconds subfield or
    /// a standard numeric time form takes (ISO §2023:7.3.17 / §2023:15.3.3.3): the compilation group's one
    /// directive fact (<c>DataBindResult.LeapSecond</c>), passed as a trailing named argument only when ON.</summary>
    internal IEnumerable<Named> LeapSecondFlag => Flag("leapSecond", ctx.Data.LeapSecond);

    /// <summary>The weights argument of a function relative to the program collating sequence, trailing for CHAR, ORD and CHAR-NATIONAL and first for the
    /// string forms of MAX, MIN, ORD-MAX and ORD-MIN (whose <c>params</c> list can take no trailing one), or none (the binder
    /// sets <see cref="BoundIntrinsicCall.Collate"/>/<see cref="BoundIntrinsicCall.CollateNat"/> only when the
    /// matching non-identity PCS exists, exactly when the program class emitted its <c>__COLLATE</c> /
    /// <c>__COLLATE_NAT</c> table; the two never coexist on one call, CHAR/alphanumeric-ORD read the
    /// alphanumeric sequence, CHAR-NATIONAL/national-ORD the national one, §2023:15.15.4/§2023:15.16.4/§2023:15.70.4).</summary>
    internal EmitExpr[] Collate(BoundIntrinsicCall ic) =>
        ic.Collate ? [Collation(national: false)] : ic.CollateNat ? [Collation(national: true)] : [];

    /// <summary>The unit's program collating sequence carrier (<see cref="ObjectComputerEmit.CollationCarrier"/>), the national one when <paramref name="national"/>.</summary>
    private EmitExpr Collation(bool national)
    {
        using var own = Own();
        return ObjectComputerEmit.CollationCarrier(B, ctx.RequiredTree("a collating sequence argument"), national);
    }

    /// <summary>The character classification that governs <paramref name="operand"/> (<see cref="ObjectComputerEmit.Classification"/>).</summary>
    internal EmitExpr Classification(BoundOperand operand)
    {
        using var own = Own();
        return ObjectComputerEmit.Classification(B, ctx.RequiredTree("a classification argument"), operand);
    }

    /// <summary>A file connector's key (<see cref="UseTierEmitter.FileKey"/>).</summary>
    internal EmitExpr FileKey(FileModel file)
    {
        using var own = Own();
        return UseTierEmitter.FileKey(B, file, ctx.RequiredTree("a file connector's key").Self);
    }

    /// <summary>The bound <see cref="BoundIntrinsicCall.Locale"/> as the runtime's <c>localeTag</c> argument: the named
    /// locale's normalized tag literal, the category's tag of the locale the statement held before the arguments were evaluated
    /// (<see cref="BoundIntrinsicCall.HeldLocale"/>), or <c>null</c> for the current-locale form.</summary>
    internal EmitExpr LocaleTagArg(BoundIntrinsicCall ic) => ic.HeldLocale is { } held
        ? LocaleB(LocaleBody.HeldTag, ctx.RequiredTree("a held locale").Places.Read(held),
            B.Constant(RuntimeRefs.Types.LocaleCategory, (int)(ic.CurrentLocaleCategory
                ?? throw new InvalidOperationException($"FUNCTION {ic.Sig.Name} holds a locale and reads no category of it"))))
        : N.SOrNull(ic.Locale.Tag);

    /// <summary>The compilation's timestamp in <paramref name="form"/>, WHEN-COMPILED's value among them.</summary>
    internal string CompiledAt(CompileStampForm form)
    {
        string stamp = ctx.WhenCompiledStamp;   // YYYYMMDDhhmmsscc and the difference from Coordinated Universal Time
        return form switch
        {
            CompileStampForm.WhenCompiled => stamp,
            CompileStampForm.Date => stamp[..8],
            CompileStampForm.Time => stamp[8..14],
            CompileStampForm.Readable => $"{CultureInfo.InvariantCulture.DateTimeFormat.GetAbbreviatedMonthName(int.Parse(stamp[4..6], CultureInfo.InvariantCulture))} "
                + $"{stamp[6..8].TrimStart('0'),2} {stamp[..4]} {stamp[8..10]}:{stamp[10..12]}:{stamp[12..14]}",
            _ => throw new System.Diagnostics.UnreachableException($"{form} is no form of the compilation's timestamp"),
        };
    }

    /// <summary>The length of EXCEPTION-STATEMENT's value at the edition in force.</summary>
    [EditionDerived]
    internal int ExceptionStatementLength => EcFunctions.StatementLength(ctx.Data.DialectLevel);
}
