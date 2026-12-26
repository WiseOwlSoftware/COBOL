// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The call of a function the catalog holds: by the binder of its format where the format is no list of operands, and otherwise from its
/// catalog row, with the facts the rules of single functions add to the node.</summary>
internal sealed class IntrinsicCallBinder(BinderContext ctx, StatementBindContext host, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    private readonly DateTimeFormatScreen _dateTimeFormat = new(ctx);
    private readonly AlgebraicLimitBinder _algebraicLimit = new(ctx);
    private readonly LengthBinder _length = new(ctx, arguments, tail);
    private readonly TrimBinder _trim = new(ctx, arguments, tail);
    private readonly FindStringBinder _findString = new(ctx, arguments, tail);
    private readonly SubstituteBinder _substitute = new(ctx, arguments, tail);
    private readonly ConvertBinder _convert = new(ctx, arguments, tail);
    private readonly RepertoireArgumentScreen _repertoire = new(ctx);
    private readonly NumvalCBinder _numvalC = new(ctx, arguments, tail);
    private readonly StandardCompareBinder _standardCompare = new(ctx, arguments, tail);
    private readonly LocaleFunctionBinder _locale = new(ctx, arguments, tail);
    private readonly ExceptionFileBinder _exceptionFile = new(ctx, host, tail);
    private readonly ModuleNameBinder _moduleName = new(ctx, host, arguments, tail);

    internal NumvalCBinder NumvalC => _numvalC;

    /// <summary>Binds the call of <paramref name="sig"/> with the written arguments <paramref name="argCtxs"/>.</summary>
    internal BoundExpr Bind(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        // ANNUITY / PRESENT-VALUE / VARIANCE / STANDARD-DEVIATION evaluate their §2023:15.4.1 r1 equivalent
        // arithmetic expressions on the SDIDI carrier (CobolIntrinsics.Dec.cs, dispatched by
        // IntrinsicRenderer.RenderDec), so a standard-arithmetic program gets the standard-decimal values the
        // rule requires.

        // A.4.9 LOCALE MODULE — fully implemented (owner decision Q1; DESIGN-locale-facility §12):
        // the four LOCALE functions (LocaleFunctionBinder), STANDARD-COMPARE, the
        // case functions' LOCALE phrase, and NUMVAL-C / TEST-NUMVAL-C's LOCALE keyword
        // (NumvalCBinder's r5 arm — §2023:15.94.3 AR1 imports every §2023:15.68.3 rule). Nothing in §15 binds as
        // documented non-support.
        if (BindByItsOwnFormat(sig, argCtxs) is { } own) return own is BoundIntrinsicCall phraseCall ? tail.TypedCall(phraseCall, screened: false) : own;

        var args = arguments.BindIntrinsicArgs(sig, argCtxs);
        int before = ctx.Edition.ErrorsRecorded;   // what follows are this function's own rules about the arguments
        // Arity over the arguments as WRITTEN, with a table(ALL) argument counted as the elements it stands for
        // when its ranges are fixed (the pre-expansion count would make `FUNCTION MOD(E(ALL) B)` read "takes 2
        // argument(s); 4 given" for a 3-element table, an incidental rejection about a count the user never wrote; the
        // §2023:15.3 admissibility screen in TryBindAllArgument fires first, so an ALL only reaches here on a function
        // whose MaxArgs is unbounded). ⛔ A RANGE THAT IS A RUN-TIME VALUE HAS NO COUNT TO REFUSE: `CONCAT(V(ALL))` over an
        // OCCURS 1 TO 3 DEPENDING table stands for three arguments when three occurrences are current ("as if each table
        // element associated with that subscript position were specified"), so the function's minimum is asked at run time,
        // of the list the enumeration gives (IntrinsicArguments.RequireArguments, docs/conformance/3/D-ALL-SUBSCRIPT-ARGUMENTS.md).
        long? given = 0;
        foreach (var arg in args) given += ArgSchema.ElementsOf(arg);   // null, as any sum with a run-time number of elements is
        if (given is { } count && tail.RowArityRefused(sig, count, ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.3 SR1", "§2023:15.3", "§2002:15.2", "§2014:15.3")))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} arity");

        // ISO §2023:15.3 ARGUMENT-CLASS screen. THE catalog-driven enforcement of every catalogued
        // function's argument rule — see IntrinsicArgumentRules for why it is needed: a class code on a catalog row that
        // nothing reads would let `FUNCTION REVERSE` over a numeric item and `FUNCTION ABS`
        // over an alphanumeric one both compile clean and produce garbage.
        // It sits HERE — after arity, before the per-function rules below — so a new catalog row is screened the day it
        // is added rather than the day someone remembers to write its arm. A phrase-bearing function returned above, and
        // its arm ends in PhraseCall, the one tail that screens it the same way.
        var refusedPositions = tail.CheckArgumentClasses(sig, args);

        // §2023:15.38–15.41 / §2023:15.48 / §2023:15.79 / §2023:15.92 rule 1: the date/time FORMAT (argument-1) shall be a LITERAL —
        // the format is analyzed/derived at compile time (SECONDS-FROM-FORMATTED-TIME needs the fraction scale).
        // §2023:8.3.3.6.3 SR1 — "A figurative constant may be used whenever 'literal' appears in a format or when a
        // rule allows it": ALL "hh:mm:ss" IS a literal here,
        // and in a length-unspecified context it takes the literal once (§2023:8.3.3.6.4 GR3c), so it re-binds as
        // that string literal for every downstream format reader.
        // An argument-1 of another class is refused above, and an edition without the function has no rule for its format.
        var format = refusedPositions.Contains(0) || IntrinsicAvailability.Refuses(sig, ctx.Edition) ? null : DateTimeFormatArgument.Of(sig.Id);
        if (format is not null && args.Count > 0 && args[0] is BoundAllLiteral allFmt)
            args[0] = new BoundStringLiteral(allFmt.Literal) { Category = allFmt.Category, IsRefused = allFmt.IsRefused, NoValue = allFmt.NoValue }.PlacedAs(allFmt);
        if (format is not null && args.Count > 0) _dateTimeFormat.ScreenDateTimeFormat(sig, args, format);

        // FUNCTION LENGTH (§2023:15.50; deep-dive D7) and BYTE-LENGTH (§2023:15.14) fold at compile time in BindLengthFamily, which returns
        // before this point; the algebraic family folds below.

        // SMALLEST/HIGHEST/LOWEST-ALGEBRAIC fold at compile time from the argument item's PICTURE metadata
        // (§2023:15.83/§2023:15.43/§2023:15.58; the same Fold discipline as LENGTH).
        if (sig.Bind == IntrinsicBind.Fold
                && sig.Id is IntrinsicFunction.SmallestAlgebraic or IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.LowestAlgebraic)
            return tail.Folded(sig, args, _algebraicLimit.BindAlgebraicFold(sig, args));

        // ⛔ THE ONE RESULT-TYPE RESOLUTION (§15.x.1 result-type tables). Twenty functions have a
        // type that DEPENDS ON THEIR ARGUMENTS; the rule
        // lives on the catalog ROW (IntrinsicSig.Result) and is read HERE and nowhere else; adding a function is
        // a column, not an edit to this method. IntrinsicResultTypeDriftTests re-derives the population from
        // specs/ISO_COBOL_2023.md so a new §15.x.1 table cannot be missed.
        var category = IntrinsicSig.CategoryOf(IntrinsicResultType.Resolve(sig, args, ctx.Options.Arithmetic));
        // ⛔ AN INTEGER-ROW CALL TAKES ITS ARGUMENTS WITHOUT FRACTION DIGITS (§2023:15.2 GR5) - "no digits to the right of the decimal point",
        // e.g. ABS(I2 + 1.0) is Integer by §2023:15.3 AR6 (the expression always results in an integer), and its returned
        // value must then be 4, not 4.0.
        if (IntrinsicResultType.IntegerRowArguments(sig, args, ctx.Options.Arithmetic) is var scaleZero && !ReferenceEquals(scaleZero, args))
        {
            // The argument window keys its entries by the operand AS BOUND (§2023:8.4.3.2.4 GR2, OperandOrder): each operand the rewrite
            // replaced says so, or it is never frozen against a later argument's activation.
            for (int i = 0; i < args.Count; i++)
                if (!ReferenceEquals(args[i], scaleZero[i])) host.OperandOrder.Rebind(args[i], scaleZero[i]);
            args = [.. scaleZero];
        }

        // ⚠ SEPARATE CONCERN, DELIBERATELY NOT MERGED ABOVE: which runtime BODY compares the arguments.
        // MAX/MIN/ORD-MAX/ORD-MIN over string arguments dispatch to the string comparison body; ORD-MAX/ORD-MIN
        // still return an ordinal (§2023:15.71.1/§2023:15.72.1 carry NO result-type table — only MAX/MIN do), which is why
        // this is a fact about the comparison (BoundIntrinsicCall.ComparesStrings) and not a type one, and why the two
        // must not be folded together.
        // ⛔ A CLASS-NEUTRAL ARGUMENT MUST NOT VOTE. Reading `args.All(IsStringOperand)` would
        // silently count the figurative ZERO as a NON-string argument and so force the numeric body on a list
        // that is alphanumeric: `FUNCTION MAX(ZERO "A")` would return "0" — a WRONG ANSWER, since §2023:15.59.4 RV1 takes
        // the greatest by §2023:8.8.4.2 relation rules and "A" (65) exceeds "0" (48) — and `FUNCTION MAX(SPACE "A")`,
        // two plainly alphanumeric arguments, would drive SPACE into the numeric channel and abort at RUN TIME.
        // §2023:15.59.3 AR2 requires all arguments to be of the SAME class, and §2023:8.3.3.6.4 GR4 says ZERO takes its class
        // from the context — so the non-neutral arguments are the context, and they are what chooses the body.
        // With every argument neutral (`FUNCTION MAX(ZERO ZERO)`) there is no such context and the numeric reading
        // stands, which is both GR4's first-listed value and §2023:8.8.1.1's.
        bool comparesStrings = sig.Schema is { IsPolymorphic: true } && args.Count > 0
            && args.All(a => IsStringOperand(a) || IsClassNeutralOperand(a))
            && args.Any(IsStringOperand);

        // CHAR/ORD are PCS-relative (§2023:15.15.4 RV2 / §2023:15.70.4 RV1): flag the call when a NON-identity ALPHANUMERIC
        // program collating sequence is in effect so the backend passes its weights table — and only then
        // (hazard H5: the emitted __COLLATE field exists only under a non-identity PCS; STANDARD-1/2/NATIVE
        // normalize to identity). A NATIONAL ORD argument reads the NATIONAL program collating sequence instead
        // (§2023:15.70.4 RV2), and CHAR-NATIONAL always does (§2023:15.16.4) — so the alphanumeric weights table must NOT
        // be passed for those (its 256-entry domain would alias national characters): they take the H5-twin
        // CollateNat flag, set only under a NON-native national sequence (an ALPHABET … FOR NATIONAL literal
        // phrase — NATIVE/UCS-4 are the D-N3 code-unit identity the parameterless runtime bodies realize).
        // The CLASS decides, so the collating reader is asked: a numeric-edited item of usage national is class national (§2023:8.5.2.1 Table 2).
        bool nationalArg = args.Any(a => CollatingSelection.OperandCategory(a) is PicCategory.National);
        // MAX/MIN/ORD-MAX/ORD-MIN over string arguments compare by the SAME PCS as CHAR/ORD (§2023:15.59.4 RV1 → §2023:8.8.4.2.7
        // alphanumeric / §2023:8.8.4.2.9 national) — flag the STRING form (comparesStrings above) so the backend passes __COLLATE /
        // __COLLATE_NAT, else it silently uses the native ordinal and disagrees with the program's relation conditions. (CA23.)
        bool collate = (sig.Id is IntrinsicFunction.Char or IntrinsicFunction.Ord || comparesStrings) && ctx.Data.State.Configuration.Collating is not null && !nationalArg;
        bool collateNat = ctx.Data.State.Configuration.NationalCollating is not null
            && (sig.Id is IntrinsicFunction.CharNational || ((sig.Id is IntrinsicFunction.Ord || comparesStrings) && nationalArg));
        // An identity sequence over fewer characters than the native set (STANDARD-1 / STANDARD-2, the ASCII code-name)
        // needs no carrier, but its extent bounds CHAR's argument (§2002:15.13.2 AR2, §2023:15.15.3 AR2).
        int? charPositions = sig.Id is IntrinsicFunction.Char && !collate
            ? ctx.Data.State.Configuration.CollatingSequence?.BoundedIdentityPositions : null;

        // DISPLAY-OF / NATIONAL-OF (§2023:15.26.3 / §2023:15.66.3) — the argument class/category rules of the sanctioned
        // national↔alphanumeric repertoire pair.
        if (sig.Id is IntrinsicFunction.DisplayOf or IntrinsicFunction.NationalOf) _repertoire.CheckRepertoireArgs(sig, args);
        // BASECONVERT (§2023:15.12.3 AR1) — the bind-time screen family (AR-15.12.3-1 legs (b)–(f)).
        if (sig.Id is IntrinsicFunction.Baseconvert) _repertoire.CheckBaseConvertArgs(args);

        // A FUNCTION EXCEPTION-* reference reads the runtime last-exception register (§2023:15.28–15.33) — flag the
        // program's EC usage so the generated source carries the Exceptions using (the group EC gate).
        if (sig.Id is IntrinsicFunction.ExceptionFile or IntrinsicFunction.ExceptionFileN or IntrinsicFunction.ExceptionLocation
            or IntrinsicFunction.ExceptionLocationN or IntrinsicFunction.ExceptionStatement or IntrinsicFunction.ExceptionStatus) host.Ec.EcNoteFunction();

        // §2023:15.18.4 RV3 — CONCAT returns an ALPHABETIC value when argument-1 is usage display and argument-1 and
        // all argument-2 are of class alphabetic. Class alphabetic is a PIC A
        // DATA ITEM — §2023:8.3.3 (to which §2023:8.5.2.1 delegates a literal's class) gives no literal that class, a ref-mod view of a PIC A item stays alphabetic
        // (§2023:8.4.3.3.4 GR6's exhaustive exception list), and a nested CONCAT contributes through its own rider — and every PIC A item is usage
        // display, so all-alphabetic subsumes r3's usage-display precondition. Fail-soft: any shape not
        // provably alphabetic keeps r3's "otherwise" arm (alphanumeric).
        bool alphabetic = sig.Id == IntrinsicFunction.Concat && args.Count > 0 && args.All(IsAlphabeticArg);

        // The four 1989 integer-date conversions take the year's upper bound from the edition: the 1989
        // module bounds it below only (§1989:A.2.16.3 AR1), 2002 and later at 9999 (§2023:15.5.2).
        bool integerDateUnbounded = sig.Id is IntrinsicFunction.DateOfInteger or IntrinsicFunction.DayOfInteger or IntrinsicFunction.IntegerOfDate or IntrinsicFunction.IntegerOfDay
            && !DialectBehaviors.IsActive(DialectBehavior.IntegerDateFormBounded, ctx.Edition.Edition.Year);

        // §2023:15.12.3 AR1's below-11 half under a base the binder cannot read: the run time asks it of the base's value.
        bool baseConvertIntegerSource = sig.Id is IntrinsicFunction.Baseconvert && args.Count > 0
            && IntegerArgumentRules.UnsignedIntegerItemOrLiteralViolation(args[0], ctx.Edition.Edition) is null;

        return tail.TypedCall(new BoundIntrinsicCall(sig, args, category, collate)
        {
            Arithmetic = ctx.Options.Arithmetic, CollateNat = collateNat, CharPositions = charPositions, ComparesStrings = comparesStrings,
            ResultIsAlphabetic = alphabetic, IntegerDateFormUnbounded = integerDateUnbounded,
            BaseConvertIntegerSource = baseConvertIntegerSource,
        }, screened: ctx.Edition.ErrorsRecorded != before);
    }

    /// <summary>⛔ THE FUNCTIONS WHOSE GENERAL FORMAT IS NOT A LIST OF OPERANDS: a phrase word, a name of the SPECIAL-NAMES paragraph or a
    /// file-name stands in it, so each is bound by its own reading of the argument list. Null for a reference whose arguments are operands
    /// alone, which the general path binds.</summary>
#pragma warning disable CS8524 // every member has an arm, and Sig.Id holds no other value
    private BoundExpr? BindByItsOwnFormat(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs) => sig.Id switch
    {
        // UPPER-CASE / LOWER-CASE `( argument-1 [ LOCALE locale-name-1 ] )` (§2023:15.97.2 / §2023:15.57.2; A.4.9 items 13 / 6)
        // — the phrase's locale-name is a SPECIAL-NAMES LOCALE clause's name, and the
        // function maps case by that locale's LC_CTYPE (r2).
        IntrinsicFunction.LowerCase or IntrinsicFunction.UpperCase => _locale.HasLocalePhrase(argCtxs) ? _locale.BindCaseFunctionWithLocale(sig, argCtxs) : null,

        // STANDARD-COMPARE (§2023:15.85) — argument-1 argument-2 [ordering-name-1] [argument-4]: the third position
        // is a §2023:15.3 type-12 NAME (an ORDER TABLE ordering-name), not an operand, so the argument list is walked
        // positionally rather than bound as three operands.
        IntrinsicFunction.StandardCompare => _standardCompare.BindStandardCompare(sig, argCtxs),

        // LOCALE-COMPARE / LOCALE-DATE / LOCALE-TIME / LOCALE-TIME-FROM-SECONDS (§2023:15.51–§2023:15.54) — the optional
        // trailing position is a §2023:15.3 type-8 LOCALE-NAME, not an operand.
        IntrinsicFunction.LocaleCompare or IntrinsicFunction.LocaleDate or IntrinsicFunction.LocaleTime or IntrinsicFunction.LocaleTimeFromSeconds =>
            _locale.BindLocaleFunction(sig, argCtxs),

        // TRIM (§2023:15.96) — a phrase keyword (LEADING/TRAILING) after argument-1.
        IntrinsicFunction.Trim => _trim.BindTrim(sig, argCtxs),

        // FIND-STRING (§2023:15.37) — argument-1 argument-2 [LAST] [[START AFTER] argument-3] [ANYCASE]: phrase
        // keywords interleaved with operands.
        IntrinsicFunction.FindString => _findString.BindFindString(sig, argCtxs),

        // SUBSTITUTE (§2023:15.87) — argument-1 { [ANYCASE] [FIRST|LAST] argument-2 argument-3 } …: per-pair phrase
        // keywords ahead of each replacement pair.
        IntrinsicFunction.Substitute => _substitute.BindSubstitute(sig, argCtxs),

        // CONVERT (§2023:15.19) — argument-1 source-format destination-format: two keyword groups after the operand
        // (the result category is computed per §2023:15.19.1).
        IntrinsicFunction.Convert => _convert.BindConvert(sig, argCtxs),

        // MODULE-NAME (§2023:15.65) — one mandatory keyword (ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL), resolved
        // from the runtime module call-name stack.
        IntrinsicFunction.ModuleName => _moduleName.BindModuleName(sig, argCtxs),

        // LENGTH / BYTE-LENGTH (§2023:15.50.2 / §2023:15.14.2) — `( argument-1 [ PHYSICAL ] )`: PHYSICAL is a KEYWORD, not an
        // operand, and counting it as one would refuse the conforming `FUNCTION LENGTH(WS-G PHYSICAL)`.
        IntrinsicFunction.Length or IntrinsicFunction.ByteLength => _length.BindLengthFamily(sig, argCtxs),

        // NUMVAL-C / TEST-NUMVAL-C (§2023:15.68.2 / §2023:15.94.2) — the optional ANYCASE keyword (orthogonal to the
        // argument-2 currency; §2023:15.94.3 AR1 imports every §2023:15.68.3 argument rule), the LOCALE keyword, and the
        // §2023:15.68.3 AR3 compilation-unit currency injection.
        IntrinsicFunction.NumvalC or IntrinsicFunction.TestNumvalC => _numvalC.BindNumvalCFamily(sig, argCtxs),

        // EXCEPTION-FILE / EXCEPTION-FILE-N with a file-connector-name argument (§2023:15.28.4 RV2 / §2023:15.29.4 RV2,
        // COBOL-2023 — E.3.3 items 25/26): the argument is an FD file-name (a file connector, NOT a data
        // reference — it reports the NAMED connector's I-O status).
        IntrinsicFunction.ExceptionFile or IntrinsicFunction.ExceptionFileN => argCtxs.Count == 1 ? _exceptionFile.BindExceptionFileArg(sig, argCtxs[0]) : null,

        IntrinsicFunction.Abs or IntrinsicFunction.Acos or IntrinsicFunction.Annuity or IntrinsicFunction.Asin or IntrinsicFunction.Atan
            or IntrinsicFunction.Baseconvert or IntrinsicFunction.BooleanOfInteger or IntrinsicFunction.Char or IntrinsicFunction.CharNational
            or IntrinsicFunction.CombinedDatetime or IntrinsicFunction.Concat or IntrinsicFunction.Cos or IntrinsicFunction.CurrentDate
            or IntrinsicFunction.DateOfInteger or IntrinsicFunction.DateToYyyymmdd or IntrinsicFunction.DayOfInteger
            or IntrinsicFunction.DayToYyyyddd or IntrinsicFunction.DisplayOf or IntrinsicFunction.E or IntrinsicFunction.ExceptionLocation
            or IntrinsicFunction.ExceptionLocationN or IntrinsicFunction.ExceptionStatement or IntrinsicFunction.ExceptionStatus
            or IntrinsicFunction.Exp or IntrinsicFunction.Exp10 or IntrinsicFunction.Factorial or IntrinsicFunction.FormattedCurrentDate
            or IntrinsicFunction.FormattedDate or IntrinsicFunction.FormattedDatetime or IntrinsicFunction.FormattedTime
            or IntrinsicFunction.FractionPart or IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.Integer
            or IntrinsicFunction.IntegerOfBoolean or IntrinsicFunction.IntegerOfDate or IntrinsicFunction.IntegerOfDay
            or IntrinsicFunction.IntegerOfFormattedDate or IntrinsicFunction.IntegerPart or IntrinsicFunction.Log or IntrinsicFunction.Log10
            or IntrinsicFunction.LowestAlgebraic or IntrinsicFunction.Max or IntrinsicFunction.Mean or IntrinsicFunction.Median
            or IntrinsicFunction.Midrange or IntrinsicFunction.Min or IntrinsicFunction.Mod or IntrinsicFunction.NationalOf
            or IntrinsicFunction.Numval or IntrinsicFunction.NumvalF or IntrinsicFunction.Ord or IntrinsicFunction.OrdMax or IntrinsicFunction.OrdMin
            or IntrinsicFunction.Pi or IntrinsicFunction.PresentValue or IntrinsicFunction.Random or IntrinsicFunction.Range or IntrinsicFunction.Rem
            or IntrinsicFunction.Reverse or IntrinsicFunction.SecondsFromFormattedTime or IntrinsicFunction.SecondsPastMidnight
            or IntrinsicFunction.Sign or IntrinsicFunction.Sin or IntrinsicFunction.SmallestAlgebraic or IntrinsicFunction.Sqrt
            or IntrinsicFunction.StandardDeviation or IntrinsicFunction.Sum or IntrinsicFunction.Tan or IntrinsicFunction.TestDateYyyymmdd
            or IntrinsicFunction.TestDayYyyyddd or IntrinsicFunction.TestFormattedDatetime or IntrinsicFunction.TestNumval
            or IntrinsicFunction.TestNumvalF or IntrinsicFunction.Variance or IntrinsicFunction.WhenCompiled or IntrinsicFunction.YearToYyyy => null,
    };
#pragma warning restore CS8524

    /// <summary>Is this argument provably CLASS ALPHABETIC (§2023:8.5.2.1 Table 2 — category alphabetic, the PIC A
    /// shape)? A field is exactly when its Table-16 position says so, a ref-mod view of a PIC A item included
    /// (§2023:8.4.3.3.4 GR6's exception list is exhaustive and does not rewrite alphabetic); a nested CONCAT is exactly when its own §2023:15.18.4 RV3 rider says so.</summary>
    private static bool IsAlphabeticArg(BoundOperand op) => op switch
    {
        BoundFieldOperand f => Table16Operand.Of(f.Place).IsAlphabetic,
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultIsAlphabetic: true } } => true,
        _ => false,
    };

    /// <summary>An operand whose comparison/result category is alphanumeric (drives MAX/MIN resolution): a string
    /// literal, an alphanumeric/edited/group item, or a nested alphanumeric-result intrinsic.</summary>
    private static bool IsStringOperand(BoundOperand op) => op switch
    {
        BoundStringLiteral => true,
        // National/boolean operands participate through the char pipeline (MAX/MIN over national compares
        // ordinal per D-N3); a nested intrinsic with a string-class result (alphanumeric OR national —
        // NATIONAL-OF/CONVERT-to-NAT) is a string operand likewise. ⛔ The FIELD arm reads the ONE classifier so the BODY choice and UniformArgumentType's TYPE resolution can never split on a
        // shape again: a group takes its §2023:8.5.2.1 category (an alphanumeric group alphanumeric, a national group
        // national, a bit group boolean), and a ref-mod view takes GR6's rewrites —
        // the pre-7b split crashed MAX(G1 G2) at run time ("no numeric render recipe").
        BoundFieldOperand => OperandClass.OperandCategory(op) is PicCategory.Alphanumeric or PicCategory.NumericEdited
            or PicCategory.National or PicCategory.Boolean,
        // A nested intrinsic with a STRING-class result — alphanumeric, national OR boolean (§2023:15.2 types 1/2/4; the
        // boolean image is its '0'/'1' string, D-B1) — is a string operand.
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } } => true,
        // A figurative whose ONLY reading is a character value — SPACE, QUOTE, HIGH-VALUE, LOW-VALUE (§2023:8.3.3.6.4
        // GR5–GR8) — is a string operand exactly as a one-character alphanumeric literal is. ZERO is excluded by
        // the neutrality test rather than by name, so the §2023:8.3.3.6.4 table stays written down once.
        BoundFigurative => !IsClassNeutralOperand(op),
        // ALL "literal" is an alphanumeric literal repeated (§2023:8.3.3.6.4 GR9); never numeric (§2023:8.3.3.6.3 SR1a).
        BoundAllLiteral => true,
        _ => false,
    };

    /// <summary>Can this operand present a NUMERIC class and a character one both — i.e. does it take its class
    /// from the context rather than bringing one (§2023:8.3.3.6.4 GR4)? True for the figurative ZERO and nothing else
    /// the binder can build today.</summary>
    /// <remarks>Derived from <see cref="OperandClass.CandidateClasses"/> rather than testing
    /// <c>Kind == 'Z'</c>, so the §2023:8.3.3.6.4 GR1/GR4–GR8 reading lives in ONE table and a change there cannot
    /// leave this dispatch behind (<c>feedback_one_rule_one_place</c>).</remarks>
    private static bool IsClassNeutralOperand(BoundOperand op) =>
        OperandClass.CandidateClasses(op) is { Length: > 1 } candidates
        && candidates.Contains(Table2Class.Numeric);
}
