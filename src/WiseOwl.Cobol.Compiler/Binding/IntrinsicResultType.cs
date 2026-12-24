// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// HOW A FUNCTION'S §2023:15.2 TYPE IS DECIDED — the shape of the rule, as a catalog COLUMN.
/// </summary>
/// <remarks>
/// <para>
/// ISO §2023:15.2 classifies every intrinsic function by TYPE (alphanumeric · boolean · national · numeric · integer ·
/// index), and <see cref="IntrinsicSig.Type"/> is that column. For most functions the type is a constant. For
/// TWENTY of them it is NOT: their §15.x.1 "General" clause carries a table whose left column is an ARGUMENT
/// property and whose right column is the function type — "The type of this function depends on the type of
/// argument-1 as follows". A national argument makes the function national; an all-integer argument list makes it
/// integer. That table is a RULE, and a rule needs a place to live.
/// </para>
/// <para>
/// ⛔ <b>WHY THIS ENUM EXISTS: THE CATALOG STOPPED BEING THE SINGLE SOURCE OF RESULT-CATEGORY TRUTH.</b>
/// <c>INTRINSICS_DESIGN.md</c> D2 promises "one declarative IntrinsicCatalog table … is the single source
/// of result-category truth". It was not. Three mechanisms decided a result category:
/// <list type="number">
///   <item>the scalar <see cref="IntrinsicSig.Type"/> column;</item>
///   <item>a literal <c>RuntimeMethod is "UpperCase" or "LowerCase" or "Reverse"</c> chain in
///         <c>IntrinsicBinder</c> (added by CA25 for three functions);</item>
///   <item>a <c>sig.Name is "MAX" or "MIN"</c> arm inside the <c>ArgKinds == "p"</c> branch (added by V54).</item>
/// </list>
/// Each new function whose result follows its arguments would need a fourth hand-edit that nothing reminds the
/// author to make, and ten functions would miss it, all as silent under-rejections: a national result
/// mislabelled alphanumeric passes straight through the §2023:14.9.25.3 Table-16 MOVE guard, and
/// <c>MOVE FUNCTION TRIM(national-item) TO alphanumeric-item</c> compiled clean where the standard requires a
/// diagnostic. The hazard is in no one of the three mechanisms; it is in there being three
/// (<c>feedback_one_mechanism_per_job</c>). This column restores D2's promise: the RULE is data on the row, and
/// <see cref="IntrinsicResultType.Resolve"/> is the ONE reader, asked once per call when its node is built
/// (<see cref="Bound.BoundIntrinsicCall.ResultType"/>).
/// </para>
/// <para>
/// ⭐ <b>THE MEMBERS ARE SPEC SHAPES, NOT FUNCTION NAMES.</b> Twenty functions carry a result-type table and they
/// use SEVEN distinct shapes — ten of them share <see cref="FollowsArgument1"/> alone. A member is added only when
/// the standard genuinely states a new shape, and <c>IntrinsicResultTypeDriftTests</c> re-derives the population
/// from <c>specs/ISO_COBOL_2023.md</c> itself, so a function whose §15.x.1 grows a table and whose row still says
/// <see cref="Fixed"/> fails the build. That is the half of CLAUDE.md rule 5 that makes a restructuring stick.
/// </para>
/// </remarks>
public enum IntrinsicResultRule
{
    /// <summary>
    /// The type is a CONSTANT — <see cref="IntrinsicSig.Type"/> is the whole answer. Either §15.x.1 states it
    /// outright ("The function type is boolean", the seven prose-typed clauses: §2023:15.13, §2023:15.45, §2023:15.51–§2023:15.54,
    /// §2023:15.85) or §15.x.1 says nothing and the type comes from the §2023:15.6 summary table. The default.
    /// </summary>
    Fixed,

    /// <summary>
    /// The type FOLLOWS ARGUMENT-1's category through the two-way string table
    /// (<c>Alphabetic → Alphanumeric · Alphanumeric → Alphanumeric · National → National</c>).
    /// <para>
    /// Ten functions, the largest group: §2023:15.12 BASECONVERT · §2023:15.38 FORMATTED-CURRENT-DATE · §2023:15.39
    /// FORMATTED-DATE · §2023:15.40 FORMATTED-DATETIME · §2023:15.41 FORMATTED-TIME · §2023:15.57 LOWER-CASE · §2023:15.78 REVERSE ·
    /// §2023:15.87 SUBSTITUTE · §2023:15.96 TRIM · §2023:15.97 UPPER-CASE.
    /// </para>
    /// <para>
    /// ⚠ For the four FORMATTED-* functions argument-1 is the FORMAT (a national or alphanumeric LITERAL,
    /// §2023:15.38.3 AR1 / §2023:15.39.3 AR1 / §2023:15.40.3 AR1 / §2023:15.41.3 AR1) — so <c>FUNCTION FORMATTED-DATE(N"YYYYMMDD" D)</c>
    /// is a NATIONAL function even though the DATE it renders is an integer. The table keys on argument-1's type,
    /// not on what the function is "about".
    /// </para>
    /// <para>
    /// ⚠ The <c>Alphabetic → Alphanumeric</c> row needs no separate arm: <see cref="PicCategory"/> deliberately
    /// folds <c>PIC A</c> into <see cref="PicCategory.Alphanumeric"/> (see <c>CobolClass</c>'s remarks — inventing
    /// a class the model cannot produce would be dead code reading as coverage), and the row's OUTPUT is
    /// alphanumeric regardless, so the fold is observationally exact here rather than an approximation.
    /// </para>
    /// </summary>
    FollowsArgument1,

    /// <summary>
    /// INTEGER when argument-1 is an integer, otherwise NUMERIC.
    /// <para>
    /// §2023:15.7 ABS and §2023:15.83 SMALLEST-ALGEBRAIC state exactly that two-row table. §2023:15.43 HIGHEST-ALGEBRAIC and
    /// §2023:15.58 LOWEST-ALGEBRAIC state a four-row one — <c>Alphanumeric → Numeric · Integer → Integer ·
    /// National → Numeric · Numeric → Numeric</c> — which is the SAME rule: every non-integer row yields numeric.
    /// The extra rows record which argument categories are ADMITTED, not a different type rule.
    /// </para>
    /// </summary>
    IntegerFollowsArgument1,

    /// <summary>
    /// INTEGER when EVERY argument is an integer, otherwise NUMERIC — the variadic form of
    /// <see cref="IntegerFollowsArgument1"/>. §2023:15.76 RANGE and §2023:15.88 SUM: "All arguments integer → Integer ·
    /// Numeric (some arguments may be integer) → Numeric".
    /// </summary>
    IntegerFollowsAllArguments,

    /// <summary>
    /// The full UNIFORM-ARGUMENT-LIST table of §2023:15.59.1 (MAX) and §2023:15.63.1 (MIN) — six rows, the only shape that
    /// reaches every §2023:15.2 type: <c>Alphabetic → Alphanumeric · Alphanumeric → Alphanumeric · Index → Index ·
    /// All arguments integer → Integer · National → National · Numeric (some arguments may be integer) → Numeric</c>.
    /// The argument list is uniform by §2023:15.59.3 / §2023:15.63.3, so the rule reads all arguments and not just the first.
    /// </summary>
    FollowsUniformArguments,

    /// <summary>
    /// §2023:15.18.1 CONCAT — keyed on CLASS <i>and</i> USAGE, because a numeric or boolean argument of usage national
    /// makes the function national while the same class of usage display makes it alphanumeric:
    /// <c>All alphabetic → Alphabetic · Alphanumeric → Alphanumeric · Boolean usage Display → Alphanumeric ·
    /// Numeric usage Display → Alphanumeric · Boolean usage National → National · Numeric usage National →
    /// National · National → National</c>.
    /// <para>
    /// §2023:15.18.4 RV2 states the same rule in prose and is the authority for the last row, whose Function-type cell is
    /// EMPTY in the transcription: "If argument-1 is of class or usage national, the function will return a
    /// national value." §2023:15.18.3 AR2 makes the argument list uniform in usage, so one national argument decides for all.
    /// </para>
    /// </summary>
    FollowsConcatArguments,

    /// <summary>
    /// §2023:15.19.1 CONVERT — the ODD ONE OUT: the type is keyed on the DESTINATION FORMAT KEYWORDS, not on any
    /// argument's category. <c>ALPHANUMERIC alone → Alphanumeric · ALPHANUMERIC and HEX → Alphanumeric ·
    /// NATIONAL alone → National · NATIONAL and HEX → National · BYTE → Alphanumeric</c>. Reading it as an
    /// argument rule would give <c>FUNCTION CONVERT(x NATIONAL)</c> an alphanumeric result.
    /// </summary>
    FollowsDestinationFormat,
}

/// <summary>
/// THE ONE READER of <see cref="IntrinsicSig.Result"/> — resolves a call's §2023:15.2 function type from its bound
/// arguments, per the §15.x.1 result-type table the row names.
/// </summary>
/// <remarks>
/// <para>
/// ⭐ <b>IT RESOLVES THE §2023:15.2 TYPE, NOT THE CATEGORY, AND THAT IS DELIBERATE.</b> The obvious shape was to return
/// a <see cref="PicCategory"/> directly, since that is what the binder stores on the bound node. But
/// <see cref="IntrinsicSig.ResultCategory"/> collapses INTEGER and NUMERIC into
/// <see cref="PicCategory.Numeric"/> — a correct collapse for every consumer that exists TODAY, and one that would
/// have made the four integer-following rules unrepresentable, i.e. dead members that read as coverage. Resolving
/// the §2023:15.2 type keeps the standard's own classification intact (design D1: "type every intrinsic by its ISO
/// §2023:15.2 declared function-type"), and the category falls out of it exactly as it does for a fixed row. When a
/// consumer of integer-ness arrives — a function result in a subscript or an §2023:15.3 type-6 argument position — the
/// answer is already correct instead of needing this rule set re-derived.
/// </para>
/// <para>
/// <b>FAIL-SOFT BY CONSTRUCTION.</b> An argument whose category is not statically decidable (a group, a
/// figurative, an ALL literal, an error operand) leaves the row's declared <see cref="IntrinsicSig.Type"/> in
/// place. Every one of these rules can only ever move a result from the declared type to a NARROWER, more
/// specific one; none can invent a type from nothing. A missed resolution is an open inventory row, whereas a
/// wrong one rejects legal source — the same deliberate asymmetry <c>IntrinsicArgumentRules</c> documents.
/// </para>
/// </remarks>
internal static class IntrinsicResultType
{
    /// <summary>⛔ WHAT IS STILL KNOWN OF THE TYPE OF A CALL WHOSE ARGUMENTS WERE REFUSED (kb/Work PB9125). The §15.x.1 result-type tables read the
    /// arguments, so an argument list the compiler refused selects no row: <c>MAX(B "1")</c> over a boolean item is neither alphanumeric nor
    /// numeric. Null means no type is known, and the reference is a refused operand. Otherwise the type every admitted
    /// argument list agrees on: the row's own for a function that has one type, argument-1's where argument-1 is of an admitted category, and
    /// Integer where the table's rows are Integer and Numeric (each rule that tells the two apart admits an integer).</summary>
    public static IntrinsicType? KnownWithRefusedArguments(IntrinsicSig sig, IReadOnlyList<BoundOperand> args, ArithmeticMode arithmetic) => sig.Result switch
    {
        IntrinsicResultRule.Fixed or IntrinsicResultRule.FollowsDestinationFormat => Resolve(sig, args, arithmetic),
        IntrinsicResultRule.IntegerFollowsArgument1 or IntrinsicResultRule.IntegerFollowsAllArguments => IntrinsicType.Integer,
        IntrinsicResultRule.FollowsArgument1 when args.Count > 0 && OperandCategory(args[0]) is PicCategory.Alphanumeric or PicCategory.National =>
            Resolve(sig, args, arithmetic),
        // One class of argument, whatever other rule refused the list: §2023:15.59.3 AR2 / §2023:15.63.3 AR2 ask no more for a row of the table.
        IntrinsicResultRule.FollowsUniformArguments when UniformClass(args) is CobolClass.Alphabetic or CobolClass.Alphanumeric or CobolClass.Index
            or CobolClass.National or CobolClass.Numeric => Resolve(sig, args, arithmetic),
        IntrinsicResultRule.FollowsArgument1 or IntrinsicResultRule.FollowsUniformArguments or IntrinsicResultRule.FollowsConcatArguments => null,
        var rule => throw new ArgumentOutOfRangeException(nameof(sig), rule, "a result rule with no reading for refused arguments"),
    };

    /// <summary>The §2023:8.5.2.1 Table 2 class every argument is of, or null where two differ or one has none.</summary>
    private static CobolClass? UniformClass(IReadOnlyList<BoundOperand> args)
    {
        var classes = args.Select(static a => IntrinsicArgumentRules.ClassOf(a) is { } c ? IntrinsicArgumentRules.TableTwoClass(c) : (CobolClass?)null).Distinct().ToList();
        return classes is [{ } one] ? one : null;
    }

    /// <summary>⛔ THE CATALOG FACTS OF A CALL THAT DECIDE ITS CARRIER: the function, its resolved type, and, for the arguments written, which positions are §2023:15.3 type 6
    /// (integer) positions (its argument schema). The bound layer's carrier rules read them as data
    /// (<see cref="IntrinsicCarrierFacts"/>, on <see cref="BoundIntrinsicCall.CarrierFacts"/>), decided once with the call's type.</summary>
    public static IntrinsicCarrierFacts CarrierFacts(IntrinsicSig sig, IReadOnlyList<BoundOperand> args, IntrinsicType type)
    {
        return new IntrinsicCarrierFacts(sig.Id, type is IntrinsicType.Integer,
            [.. Enumerable.Range(0, args.Count).Select(i => IntrinsicArgumentRules.IsIntegerPosition(sig.Id, i))],
            ValueMayLeaveCarrier(sig.Id, args));
    }

    /// <summary>⛔ CAN THE EXACT VALUE OF A FUNCTION WHOSE ARGUMENT'S SIZE IS NOT ITS VALUE'S PASS THE <see cref="Int128"/> CARRIER? The value of
    /// INTEGER-OF-BOOLEAN is as many bits as argument-1 has positions (§2023:15.45.4 RV1), and n! outgrows every numeric item from 34 on
    /// (§2023:15.36.4 RV1), so the bound the argument's description gives decides the carrier (<c>FunctionValueLane</c>,
    /// <c>IntrinsicRenderer.RenderNum</c>); an argument with no bound may pass it. Every other numeric function's value is bounded by the
    /// values of its arguments, which <see cref="IntrinsicCarrierRules"/> reads.</summary>
    private static bool ValueMayLeaveCarrier(IntrinsicFunction function, IReadOnlyList<BoundOperand> args) =>
#pragma warning disable CS8524 // every member is named
        (NumericProfiles.Of(function)?.Bound ?? ValueBound.ByArguments) switch
        {
            ValueBound.ByArguments => false,
            ValueBound.ByBooleanPositions => args is [{ } boolean, ..]
                && (Procedure.Verbs.BooleanExpressionBinder.GreatestPositions(boolean) is not { } positions || positions > CobolIntrinsics.ScaledBooleanPositions),
            ValueBound.ByFactorial => args switch
            {
                [BoundNumericLiteral literal, ..] => !NumericLiteral.TryGetIntegerValue(literal.Text, out Int128 n) || n > CobolIntrinsics.ScaledFactorialArgument,
                // A one-digit integer item is at most 9; two digits reach 99.
                [BoundFieldOperand { Place: { DenotedItem.Pic: { Category: PicCategory.Numeric, IsFloat: false, Scale: 0, UnscaledDigitBound: 1 } } }, ..] => false,
                _ => true,
            },
        };
#pragma warning restore CS8524

    /// <summary>
    /// The §2023:15.2 type of this call: the row's declared <see cref="IntrinsicSig.Type"/> for a
    /// <see cref="IntrinsicResultRule.Fixed"/> row, otherwise the type its §15.x.1 table selects for these
    /// arguments.
    /// </summary>
    public static IntrinsicType Resolve(in IntrinsicSig sig, IReadOnlyList<BoundOperand> args, ArithmeticMode arithmetic) => sig.Result switch
    {
        // The §15.x.1 "Argument type National → National" row, read through the ONE class-or-usage reader: for the
        // string functions (LOWER-CASE, TRIM, …) argument-1's class rules exclude every usage-national item that is
        // not also class national, so only BASECONVERT's §2023:15.12.3 AR1 "usage display or national data item" — which
        // admits a `PIC 9 USAGE NATIONAL` unsigned integer — can tell the two readers apart.
        IntrinsicResultRule.FollowsArgument1 =>
            IsNationalArgument(args, 0) ? IntrinsicType.National : IntrinsicType.Alphanumeric,

        // Integer only when it is KNOWN to be an integer — an undecidable argument keeps the declared Numeric.
        IntrinsicResultRule.IntegerFollowsArgument1 =>
            IsIntegerArg(args, 0, arithmetic) ? IntrinsicType.Integer : IntrinsicType.Numeric,

        // §2023:15.76.1 / §2023:15.88.1 "All arguments integer". An empty list cannot satisfy "all" in any useful sense
        // (and the arity model forbids it for both functions), so it keeps the declared type.
        IntrinsicResultRule.IntegerFollowsAllArguments =>
            args.Count > 0 && AllIntegerArgs(args, arithmetic) ? IntrinsicType.Integer : IntrinsicType.Numeric,

        IntrinsicResultRule.FollowsUniformArguments => UniformArgumentType(sig, args, arithmetic),

        // §2023:15.18.4 RV2 — "If argument-1 is of class OR USAGE national, the function will return a national value";
        // §2023:15.18.3 AR2 makes the argument list uniform in usage, so any national argument says argument-1 is one: a figurative
        // constant written first is then "a national character value" (§2023:8.3.3.6.4 GR1). The two
        // "usage National" rows of the §2023:15.18.1 table (Numeric usage National, Boolean usage National) are the
        // USAGE limb: `PIC 9(4) USAGE NATIONAL` answers category Numeric and `PIC 1(4) USAGE NATIONAL` Boolean, so a
        // category-only test labelled their CONCAT alphanumeric and the Table-16 MOVE guard (§2023:14.9.25.3 SR10) let
                // the national result into an alphanumeric receiver without a word (the usage limb: the arm reads class or usage,
                // never the category alone).
        IntrinsicResultRule.FollowsConcatArguments =>
            HasNationalArgument(args) ? IntrinsicType.National : IntrinsicType.Alphanumeric,

        // CONVERT's destination format is NOT an operand — it is a keyword phrase, so there is nothing here for a
        // generic reader to inspect. `BindConvert` resolves §2023:15.19.1 itself (`dst == 3 ? National : Alphanumeric`)
        // and passes the answer to the node it builds. The arm is written out rather than left to fall through,
        // so the rule is visibly ACCOUNTED FOR at the one place rules are read.
        IntrinsicResultRule.FollowsDestinationFormat => sig.Type,

        IntrinsicResultRule.Fixed => sig.Type,

        // ⚠ THIS CATCH-ALL MEANS A NEW ENUM MEMBER FAILS SILENTLY AS `Fixed`, NOT AT COMPILE TIME — a C# switch
        // expression over an enum warns rather than errors, so exhaustiveness cannot be enforced here.
        // `IntrinsicResultTypeDriftTests.EveryResultRule_IsHandledByTheResolver` is the guard that makes it loud;
        // it is a test precisely because the language will not do it.
        _ => sig.Type,
    };

    /// <summary>
    /// §2023:15.59.1 / §2023:15.63.1. The rows of the table are CLASSES (§2023:8.5.2.1 Table 2), so the arguments answer through THE
    /// one class reader, <see cref="IntrinsicArgumentRules.ClassOf"/> projected by <see cref="IntrinsicArgumentRules.TableTwoClass"/>,
    /// and never through a <see cref="PicCategory"/>, which cannot see two of the rows: an index data item and an index function
    /// (§2023:8.5.2.8) are carried with category Numeric, and a numeric-edited item is class national "if usage is national".
    /// <para>The list is uniform in class (§2023:15.59.3 AR2 / §2023:15.63.3 AR2; alphabetic and alphanumeric share a row), so the first
    /// argument that HAS a class has the list's. A figurative constant takes its class from the context (§2023:8.3.3.6.4 GR4) and
    /// defers to the arguments after it. When every argument is one, a figurative that is only ever a character value (SPACE, QUOTE,
    /// HIGH-VALUE, LOW-VALUE: §2023:8.3.3.6.4 GR1, "Otherwise ... represents an alphanumeric character value") makes the function
    /// alphanumeric, and ZERO alone is "the numeric value '0'" (GR4).</para>
    /// </summary>
    private static IntrinsicType UniformArgumentType(in IntrinsicSig sig, IReadOnlyList<BoundOperand> args, ArithmeticMode arithmetic)
    {
        if (args.Count == 0) return sig.Type;
        CobolClass? uniform = null;
        bool characterFigurative = false;
        foreach (var a in args)
        {
            uniform = IntrinsicArgumentRules.ClassOf(a);
            if (uniform is not null) break;
            characterFigurative |= a is BoundFigurative && IntrinsicArgumentRules.CandidateClasses(a) is { Length: > 0 } candidates
                && !candidates.Contains(CobolClass.Numeric);
        }
        if (uniform is null && characterFigurative) return IntrinsicType.Alphanumeric;
        return uniform is { } cls ? IntrinsicArgumentRules.TableTwoClass(cls) switch
        {
            CobolClass.Index => IntrinsicType.Index,
            CobolClass.National => IntrinsicType.National,
            CobolClass.Alphabetic or CobolClass.Alphanumeric => IntrinsicType.Alphanumeric,
            _ => NumericRow(),
        } : NumericRow();

        // Only this row reads every argument: "All arguments integer", else "Numeric (some arguments may be integer)".
        IntrinsicType NumericRow() => AllIntegerArgs(args, arithmetic) ? IntrinsicType.Integer : IntrinsicType.Numeric;
    }

    /// <summary>"Argument-<paramref name="i"/> is of class OR USAGE national" (§2023:15.18.4 RV2's wording; the §15.x.1
    /// "Argument type National" row) — THE one reader, so the result type and the §2023:15.18.3 AR2 argument screen
    /// (<c>IntrinsicBinder.CheckConcatArgs</c>, over the same <see cref="IntrinsicArgumentRules.StaticUsageOf"/>)
    /// cannot disagree about which arguments are national. The category limb covers a national literal, item,
    /// group and nested national function result; the usage limb a numeric or boolean item of usage national,
    /// whose category is Numeric / Boolean.</summary>
    private static bool IsNationalArgument(IReadOnlyList<BoundOperand> args, int i) =>
        i < args.Count
        && (OperandCategory(args[i]) is PicCategory.National
            || IntrinsicArgumentRules.StaticUsageOf(args[i]) is Usage.National);

    /// <summary>Whether an argument of <paramref name="args"/> is of class or usage national: the context of the figurative constants written beside it in a
    /// list uniform in class or usage (§2023:8.3.3.6.4 GR1).</summary>
    internal static bool HasNationalArgument(IReadOnlyList<BoundOperand> args) => Enumerable.Range(0, args.Count).Any(i => IsNationalArgument(args, i));

    /// <summary>
    /// ISO §2023:8.5.2.1 — the data category of a bound OPERAND, TOTAL over the statically categorized
    /// shapes THE one definition; <c>IntrinsicBinder</c> reads it from here rather
    /// than keeping its own copy (<c>feedback_one_rule_one_place</c>), and so does
    /// <see cref="CollatingSelection.OperandCategory"/>, the comparison/collation face of the same question.
    /// <para>⛔ IT WAS WRITTEN DOWN TWICE, AND THE SECOND COPY DROPPED THREE SHAPES.
    /// <c>CollatingSelection.OperandCategory</c> carried its own switch that answered NULL for a
    /// <c>BoundComputedOperand</c>, for a numeric-result <c>BoundIntrinsicCall</c> and for a
    /// <c>BoundBoolOperand</c>, and <see cref="CollatingSelection.ForComparison"/> reads a null as the
    /// ALPHANUMERIC arm — so an EVALUATE THROUGH range with ARITHMETIC-EXPRESSION ends (§2023:14.9.13.2's
    /// arithmetic-expression-3/-4, numeric by §2023:8.8.1.1) classified ALPHANUMERIC and slipped past §2023:14.9.13.3
    /// SR3's class screen: <c>EVALUATE N WHEN A + 1 THRU B + 2 IN AL</c> compiled clean and was evaluated as a
    /// STRING range under AL (measured). One reader now, so a shape added here is seen by both faces.</para>
    /// A categorized literal (plain or ALL —
    /// §2023:8.3.3.6.4 GR9 gives an ALL literal its literal's category), a field reference, a nested intrinsic's own
    /// result category, or numeric for a computed arithmetic expression; null only for the genuinely
    /// context-dependent shapes (figuratives, §2023:8.3.3.6.4 GR1/GR4; error operands).
    /// <para>
    /// ⛔ A REF-MOD VIEW TAKES §2023:8.4.3.3.4 GR6's REWRITES THROUGH THE ONE READER (<see cref="RefModPlace.CategoryOf"/>).
    /// An earlier revision read the INNER item's category while its own comment cited GR6 — GR6c rewrites a
    /// numeric view to class-and-category ALPHANUMERIC, so <c>FUNCTION MAX(N9(1:1) "A")</c> is a UNIFORM
    /// alphanumeric list (§2023:15.59.3 AR2) whose answer is "A" by the §2023:8.8.4.2.7 relation — and the skipped rewrite
    /// sent it down the numeric row, where it ANSWERED 0 (measured). One citation, two behaviors — the code now
    /// implements the clause it names.
    /// </para>
    /// <para>
    /// ⛔ A GROUP ANSWERS ITS §2023:8.5.2.1 CLASS — "an alphanumeric group item has class and category alphanumeric"
    /// — NOT null. The former null was defended as "the honest answer", and its OWN analysis refuted that: a group
    /// with no GROUP-USAGE clause that is not strongly typed is an alphanumeric group item (§2023:13.18.29.4 GR3), a
    /// fixed, statically-known category that null mis-reported as unknowable. The cost was measured twice:
    /// <c>FUNCTION MAX(G1 G2)</c> resolved its TYPE through the numeric row while <c>IsStringOperand</c> chose the string
    /// BODY, and the two halves of one decision disagreeing crashed at run time ("no numeric render recipe" —
        /// the shape both sites' comments warn about); and <c>DISPLAY-OF(group)</c> sailed past the
    /// §2023:15.26.3 AR1 class-national screen. A bit or national group never reaches the Alphanumeric fallback: it
    /// answers its as-if picture's category through <c>OperandPic</c> (§2023:13.18.29.4 GR1b/GR2b). A strongly-typed
    /// group does reach it, though its class is its type-name (§2023:8.5.2.1): Alphanumeric is §2023:15.3 AR2's reading
    /// of it as an argument ("treated as though they were of class and category alphanumeric"), and the relation
    /// screen asks <c>StrongTypeModel</c> before this (§2023:8.8.4.2.3 SR1).
    /// </para>
    /// </summary>
    public static PicCategory? OperandCategory(BoundOperand op) => op switch
    {
        // A literal its edition gate refuses has no category a rule may judge (kb/Work PB7431): "not statically decidable",
        // as a recovery profile is.
        BoundStringLiteral { IsRefused: true } or BoundAllLiteral { IsRefused: true } => null,
        BoundStringLiteral sl => sl.Category,
        BoundNumericLiteral => PicCategory.Numeric,
        BoundFieldOperand { Place: RefModPlace rmp } => rmp.Category,
        // ⛔ A table(ALL) ARGUMENT IS ITS ELEMENT AS A STATIC CLASSIFIER SEES IT (TableAllPlace's own contract): `NE (ALL) (3:1)` is a
        // TableAllPlace OVER the reference-modified element, and reading the decorator's Item answered the numeric item's category
        // where §2023:8.4.3.3.4 GR6c makes the view alphanumeric — so `FUNCTION MAX (NE (ALL) (3:1))` typed NUMERIC while
        // `MAX (NE (1) (3:1) NE (2) (3:1))` typed alphanumeric (the COBOL-85 placement screen asks the type).
        BoundFieldOperand { Place: TableAllPlace all } => OperandCategory(new BoundFieldOperand(all.Element)),
        // D20 — THE ONE READER: a bit / national group answers its as-if picture's category (§2023:13.18.29.4
        // GR1a/GR2a), an alphanumeric group ALPHANUMERIC (§2023:8.5.2.1), an elementary item its own.
        // ⛔ THROUGH <c>DataItem.OperandPic</c>, NEVER <c>Pic</c> GUARDED BY <c>IsGroup</c>. The
        // guarded pair spells out exactly what OperandPic (<c>Pic ?? AsIfPic</c>) already is — the same two
        // spellings of one reading that D20 keeps out of the renderer — and the ONLY part that is not
        // OperandPic's is the alphanumeric-group fallback, which is §2023:8.5.2.1's own answer for the item whose
        // OperandPic is null BECAUSE it is an ordinary group (an elementary PICTURE-less usage — INDEX — keeps
        // its honest null).
        // The ANALYZED category: a recovery profile answers null — "not statically decidable" —
        // never its storage placeholder's Alphanumeric.
        BoundFieldOperand f => f.Place.Item.OperandPic is { } opPic ? opPic.AnalyzedCategory
            : f.Place.Item.IsGroup ? PicCategory.Alphanumeric : null,
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } => ic.ResultCategory,
        BoundComputedOperand => PicCategory.Numeric,
        BoundAllLiteral al => al.Category,
        // A boolean EXPRESSION operand (the B-op tier, §2023:8.8.2) is class and category boolean — the classifier is
        // TOTAL over the operand kinds so the relation checkpoint asks it instead of re-deriving.
        BoundBoolOperand => PicCategory.Boolean,
        // An ADDRESS-IDENTIFIER operand: §2023:8.4.3.11.4 GR1 data-pointer / §2023:8.4.3.13.4 GR1
        // program-pointer — the category §2023:8.8.4.2.3 SR5's same-category test reads.
        BoundAddressOperand ao => ao.Category,
        _ => null,
    };

    /// <summary>
    /// §2023:15.2 type 5 — an INTEGER argument: a numeric value with no digit positions to the right of the decimal
    /// point. A numeric literal written without a decimal point is one (§2023:8.3.3.3.2), a numeric item is one when its
    /// PICTURE has scale 0, and a nested INTEGER-typed function is one. Anything not provably an integer answers
    /// false, which keeps the numeric row — the fail-soft direction.
    /// </summary>
    private static bool IsIntegerArg(IReadOnlyList<BoundOperand> args, int i, ArithmeticMode arithmetic) =>
        i < args.Count && IsIntegerArgument(args[i], arithmetic);

    /// <summary>The §2023:15.3 type-6 reading of one ARGUMENT for the result-type rows: <see cref="IsIntegerOperand(BoundOperand)"/>,
    /// and any ARITHMETIC EXPRESSION the intrinsic binder makes a computed operand of (<c>ABS((I2))</c>,
    /// <c>ABS(I2 + 1)</c>, <c>ABS(- I2)</c>, <c>MAX(I2 + 1 1)</c>) — "an arithmetic expression that will always
    /// result in an integer value" (§2023:15.3 AR6; at COBOL-85 §1989:A.2.2 AR4, "An arithmetic expression which will always result in an
    /// integer value") — when <see cref="IntrinsicArgumentRules.IsAlwaysIntegral"/>, the ONE reading of "always" that the type 6 screen also
    /// asks (<c>MAX (WN / 2 * 2)</c> is Integer exactly as <c>WN / 2 * 2</c> is an integer argument), admits it
    /// and <see cref="IntrinsicArgumentRules.IntegralForm"/> can give it the scale-0 value the Integer row needs, so the
    /// function keeps the Integer row it has when the argument is a bare integer item or literal (the per-function tables of §2023:15.7.1 and
    /// its siblings, summarized by §2023:15.6 Table 21: "Both Int and Num are listed in the arguments column when the type of the argument
    /// determines the type of the function"). A parenthesized sole LITERAL is read as the bare literal is, by its FORM
    /// (<see cref="IsIntegerOperand(BoundOperand)"/>, §2023:8.3.3.3.2): <c>ABS((1.0))</c> and <c>ABS(1.0)</c> take one row, which keeps a floating-point literal's established device image (<c>pb99_floating_literal_operand_exact</c>).
    /// ⚠ NOT folded into <see cref="IsIntegerOperand(BoundOperand)"/>: the statement positions that read it (the §2023:8.8.4.2.5 relation
    /// screen, PERFORM TIMES) want an integer ITEM or literal and keep a parenthesized one out.</summary>
    private static bool IsIntegerArgument(BoundOperand op, ArithmeticMode arithmetic) =>
        IsIntegerOperand(op) || op switch
        {
            BoundComputedOperand { EnclosedOperand: BoundNumericLiteral enclosed } => IsIntegerOperand(enclosed),
            BoundComputedOperand { Expr: var expr } => IntrinsicArgumentRules.IsAlwaysIntegral(expr, arithmetic)
                && IntrinsicArgumentRules.IntegralForm(expr, arithmetic) is not null,
            _ => false,
        };

    /// <summary>⛔ THE ARGUMENTS OF A CALL THAT RESOLVED TO THE INTEGER ROW, IN THE SCALE-0 FORM THAT ROW'S VALUE NEEDS. An integer function "has an operational sign and no digits to the right of the decimal point" (§2023:15.2 GR5), and ABS,
    /// MAX, MIN, RANGE and SUM return their argument's value at the argument's own scale; an argument integral by VALUE but written
    /// with fraction digits (<c>I2 + 1.0</c>) is Integer through <see cref="IsIntegerArgument"/> (§2023:15.3 AR6) and so must reach the
    /// function without the digits (<see cref="IntrinsicArgumentRules.IntegralForm"/>), or <c>MOVE FUNCTION ABS(I2 + 1.0) TO A10</c>
    /// stores <c>4.0</c>. The type is read from the arguments as WRITTEN and is unchanged by the rewrite (the value is the same). The
    /// list is returned as the instance it was when no argument changes.</summary>
    public static IReadOnlyList<BoundOperand> IntegerRowArguments(in IntrinsicSig sig, IReadOnlyList<BoundOperand> args, ArithmeticMode arithmetic)
    {
        // A row DECLARED Integer takes type-6 arguments, which the renderer's intake already reads as their integers (FACTORIAL, MOD);
        // a row that RESOLVES to Integer (ABS, MAX, MIN, RANGE, SUM) takes its type-10 arguments at their own scale.
        if (sig.Type is IntrinsicType.Integer || Resolve(sig, args, arithmetic) is not IntrinsicType.Integer)
            return args;
        BoundOperand[]? rewritten = null;
        for (int i = 0; i < args.Count; i++)
        {
            if (args[i] is not BoundComputedOperand { Expr: var expr } computed
                || IntrinsicArgumentRules.IntegralForm(expr, arithmetic) is not { } form || ReferenceEquals(form, expr))
                continue;
            rewritten ??= [.. args];
            rewritten[i] = computed with { Expr = form };
        }
        return rewritten ?? args;
    }

    /// <summary>The ONE "is this operand an integer" classifier (§2023:15.2 type 5 for a function result; a scale-0
    /// numeric elementary item for a data item; a literal without a decimal point) — the §15.x integer-argument
    /// rows ask it, and so does every statement rule that says "shall be an integer" (§2023:14.9.28.3 SR2 for the
    /// PERFORM … TIMES count).</summary>
    public static bool IsIntegerOperand(BoundOperand op) => op switch
    {
        // §2023:8.3.3.3.2's closing sentence IS this test: "An integer literal is a fixed-point numeric literal that
        // contains no decimal point" (--check verified). ⚠ It is deliberately the FORM, not the value: `1.0` is
        // not an integer literal though its value is integral, and no §2023:8.3.3.3.3 floating-point literal can be
        // one either — r2 requires its significand to "include a decimal point", so the test excludes the whole
        // floating form without naming it.
        // A FOLDED function value answers by its function's §2023:15.2 type, never by its text's form: §2023:8.4.3.2.3 SR11
        // refuses a numeric function where an integer is required "even though a particular reference … might
        // yield an integer value" (HIGHEST-ALGEBRAIC of a numeric-edited item folds to 999).
        BoundNumericLiteral { FunctionType: { } ft } => ft is IntrinsicType.Integer,
        BoundNumericLiteral n => WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(n.Text),
        // ⛔ THE ONE §2023:5.5 2)b)2. PRIMITIVE. This arm read the SCALE alone —
        // `{ Category: Numeric, Scale: <= 0, Usage: not Index }` — and a floating-point item is PICTURE-less, so
        // PicInfo.FloatItem gives it Scale 0 and it answered TRUE: `PERFORM … F TIMES` over a COMP-2 holding 3.7
        // iterated three times with no diagnostic (§2023:14.9.28.3 SR2), and every all-integer-arguments result row
        // selected INTEGER for a floating-point argument. The missing "fixed-point" conjunct now lives in
        // PicInfo.IsIntegerDescription, which the §2023:15.3 type-6 argument screen reads as its complement.
        // ⛔ A REFERENCE-MODIFIED operand is never one: the unique data item it creates takes "class and
        // category national if the usage is national; otherwise ... alphanumeric" for a numeric base (§2023:8.4.3.3.4 GR6;
        // RefModPlace.CategoryOf rewrites numeric away in both directions), so reading the base item's PICTURE through
        // the reference modification let `PERFORM N2 (1:1) TIMES` and SEND's `WITH I9 (1:1)` pass as integer items.
        BoundFieldOperand { Place: RefModPlace } => false,
        BoundFieldOperand { Place.Item: { IsGroup: false } item } =>
            item.Pic is { IsIntegerDescription: true },
        // ⚠ A NESTED CALL IS ASKED FOR ITS RESOLVED TYPE, NOT ITS DECLARED ONE. Reading `ic.Sig.Type` here would
        // answer NUMERIC for `FUNCTION SUM(FUNCTION ABS(I) J)` — ABS's row DECLARES Numeric and resolves to
        // Integer only against its own argument — so the outer "all arguments integer" row would never be
        // selected through a nested integer function. The recursion is bounded by expression nesting depth.
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } =>
            ic.ResultType is IntrinsicType.Integer,
        // The run-time LENGTH / BYTE-LENGTH of a variable-length group is the binder's BoundBinary sum marked
        // FunctionValue: an INTEGER function's value (§2023:15.50.4 RV1 and §2023:15.14.4: the returned value is an integer).
        BoundComputedOperand { FunctionValue: true, Expr: BoundBinary } => true,
        BoundComputedOperand { Expr: BoundHeldValue held } computed => IsIntegerOperand(computed with { Expr = held.Source }),
        // A COUNTER REGISTER is "a temporary unsigned integer data item" (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1) that
        // the binder carries as a computed operand, and §2023:8.4.3.15.3 SR1 admits PAGE-COUNTER / LINE-COUNTER "in any
        // context where an integer data item may appear" — `PERFORM PAGE-COUNTER TIMES` among them, which this
        // classifier accepts.
        BoundComputedOperand { Expr: var register } when AlgebraicRanges.IsCounterRegister(register) => true,
        // The figurative ZERO read numerically IS the integer 0 (§2023:8.3.3.6.4 GR4 — "the numeric value '0'";
        // §2023:8.8.1.1 admits it as an arithmetic operand). It reaches here only in an all-numeric list, because any
        // argument with a character category makes AllIntegerArgs fail on that argument first.
        BoundFigurative { Kind: 'Z' } => true,
        _ => false,
    };

    /// <summary>The EXPRESSION-side entry to the ONE integer classifier above (§2023:14.9.28.3 SR4a
    /// "shall reference an integer data item", SR4 c) / SR5 c) "shall be a … integer"). The varying-phrase's
    /// FROM/BY operands are bound as <see cref="BoundExpr"/>, so this REDUCES the shapes that slot can hold to
    /// their <see cref="BoundOperand"/> twins and asks <see cref="IsIntegerOperand(BoundOperand)"/> — it does not
    /// restate the test. ⛔ A hand-written second copy is how one of two arms rots (feedback two_arm_dispatch):
    /// the §2023:5.5 2)b) primitive stays in exactly one place. A leading sign is part of the numeric literal for this
    /// purpose (§2023:8.3.3.3.2 SR2), so <see cref="BoundNegate"/> asks its operand.</summary>
    public static bool IsIntegerOperand(BoundExpr e) => e switch
    {
        BoundNumLiteral l => IsIntegerOperand(l.AsOperand()),
        BoundNumRef r => IsIntegerOperand(r.AsOperand()),
        BoundIntrinsicCall c => IsIntegerOperand(new BoundComputedOperand(c)),
        BoundNegate n => IsIntegerOperand(n.Operand),
        BoundHeldValue h => IsIntegerOperand(h.Source),
        _ when AlgebraicRanges.IsCounterRegister(e) => IsIntegerOperand(new BoundComputedOperand(e)),
        _ => false,
    };

    private static bool AllIntegerArgs(IReadOnlyList<BoundOperand> args, ArithmeticMode arithmetic)
    {
        foreach (var a in args)
            if (!IsIntegerArgument(a, arithmetic)) return false;
        return true;
    }
}
