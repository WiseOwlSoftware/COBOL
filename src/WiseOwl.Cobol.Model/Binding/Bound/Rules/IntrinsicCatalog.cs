// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

using static ArgSchema;

/// <summary>
/// The ONE declarative intrinsic-function table (ISO §2023:15.6 summary of functions; deep-dive D2 — replaces the
/// legacy's ad-hoc AlphanumericFunctions set + scattered special cases). Adding a function is one row. Every
/// catalogued ISO function is LIVE (P11 drove the <see cref="IntrinsicBind.Deferred"/> backlog to zero): each row
/// binds <see cref="IntrinsicBind.Runtime"/> (a runtime body) or <see cref="IntrinsicBind.Fold"/> (a compile-time
/// fold — LENGTH/BYTE-LENGTH/the ALGEBRAIC family/WHEN-COMPILED); the A.4.9 locale rows bind Runtime (there is no
/// Unsupported member — the module is claimed). The
/// <see cref="IntrinsicBind.Deferred"/> member remains only as the renderer's never-hit backstop. Edition windows for post-85 rows beyond the 2023 seven-function
/// delta (docs/VERSION_CHANGE_REFERENCE.md rows 65–73) are firmed against the 2002/2014/2023 standards per the
/// docs/rearchitecture/PHASE-11 §7 window-authority table.
/// </summary>
public static class IntrinsicCatalog
{
    /// <summary>The function a written name denotes. An intrinsic-function-name is a word the standard defines (§2023:8.11), not
    /// a user-defined word, so it matches on the BASIC LETTERS ALONE (ISO §2023:8.1.3.2 3) a), 4)): <c>İNTEGER</c>
    /// (U+0130) is no INTEGER, and it is no user-defined word that folds to INTEGER either: the Annex C fold applies no pair
    /// from an extended letter to a basic one (kb/Work PB4420), so a USER-DEFINED word asks this same question.</summary>
    public static bool TryGet(string name, out IntrinsicSig sig)
    {
        var function = IntrinsicFunctionNames.Named(name);
        sig = function is { } known ? Table[known] : default;
        return function is not null;
    }

    /// <summary>The row of <paramref name="function"/>.</summary>
    public static IntrinsicSig Of(IntrinsicFunction function) => Table[function];

    /// <summary>⛔ THE PARAGRAPH OF THE 1989 INTRINSIC FUNCTION MODULE THAT DEFINES A FUNCTION (kb/Work PB4950): ANSI X3.23a-1989
    /// Section A prints one paragraph per function, <c>2.5 THE ACOS FUNCTION</c> through <c>2.46 THE WHEN-COMPILED FUNCTION</c>, in
    /// ALPHABETICAL order, after 2.1 to 2.4 (the module's introduction, ARGUMENTS, TYPES OF FUNCTIONS and the summary table). The
    /// module's functions are the rows introduced at COBOL-85, so the number is derived from the table, never listed:
    /// the n-th by ordinal name is paragraph 5 + n, and <c>Intrinsic1989ModuleDriftTests</c> reads every heading of the standard
    /// against it. Null for a function the 1989 module does not define (every one a later edition introduced).</summary>
    public static int? Paragraph1989(IntrinsicFunction function) => Numbering.Module1989.TryGetValue(function, out int n) ? n : null;

    /// <summary>⛔ THE CLAUSE OF ISO/IEC 1989:2002, 1989:2014 OR 1989:2023 THAT DEFINES A FUNCTION, <c>15.n</c> (PB4950's "cite the
    /// rule of the edition the program was compiled under"): each edition's §15 prints one clause per function in ALPHABETICAL order after its
    /// introduction (2002: 15.1 to 15.5, so ABS is 15.6; 2014 and 2023: 15.1 to 15.6, so ABS is 15.7), so the number is the function's place by
    /// ordinal name among the functions the edition has, never listed: <c>IntrinsicEditionClausesDriftTests</c> reads every heading of the three
    /// editions against it. Null for a function the edition lacks (introduced later, or removed before it) and for any other edition.</summary>
    public static int? Paragraph(int editionYear, IntrinsicFunction function) =>
        Numbering.ClausesOf(editionYear) is { } clauses && clauses.ByFunction.TryGetValue(function, out int n) ? n : null;

    /// <summary>The function <paramref name="editionYear"/>'s clause <c>15.</c><paramref name="clause"/> defines (<see cref="Paragraph"/> read the
    /// other way), or null when that clause defines none.</summary>
    public static IntrinsicFunction? FunctionAt(int editionYear, int clause) =>
        Numbering.ClausesOf(editionYear) is { } clauses && clauses.ByClause.TryGetValue(clause, out var function) ? function : null;

    /// <summary>The catalog: a row for every function, which states what the function is and never its name or its edition window
    /// (<see cref="IntrinsicFunctionNames"/> has those).</summary>
    private static readonly FunctionTable<IntrinsicSig> Table = new(function =>
    {
        var row = Build(function);
        if (row.Schema is { } schema && row.MaxArgs == Unbounded != schema.Repeated is not null)
            throw new InvalidOperationException($"IntrinsicCatalog: {function} takes {(row.MaxArgs == Unbounded ? "any number of" : "a limited number of")} "
                + "arguments, and its schema says otherwise (ArgSchema.Repeating)");
        return row with { Id = function, Window = IntrinsicFunctionNames.WindowOf(function) };
    });

    /// <summary>Every function's row.</summary>
    public static IEnumerable<IntrinsicSig> All => FunctionTable<IntrinsicSig>.Functions.Select(Of);

    /// <summary><see cref="IntrinsicSig.MaxArgs"/> of a function whose argument repeats without limit.</summary>
    private const int Unbounded = int.MaxValue;

    /// <summary>⛔ THE CITATION NUMBERING, BUILT ON FIRST USE AND PER EDITION: only a diagnostic's citation paragraph reads these maps, and only
    /// for the one edition it cites, so a compile that cites none builds none, and one that cites builds that edition's map alone.</summary>
    private static class Numbering
    {
        public static readonly FrozenDictionary<IntrinsicFunction, int> Module1989 =
            InAlphabeticalOrder(s => s.IntroducedIn == 85).ToFrozenDictionary(p => p.Function, p => 5 + p.Place);

        // The first function clause of each edition whose numbers Paragraph derives: the clauses before the first function (15.1 General
        // format of functions and the like) differ by edition. One lazy map per edition, so an edition not asked for is never built.
        private static readonly Dictionary<int, Lazy<(FrozenDictionary<IntrinsicFunction, int> ByFunction, FrozenDictionary<int, IntrinsicFunction> ByClause)>> Maps = new()
        {
            [2002] = new(() => Build(2002, 6)),
            [2014] = new(() => Build(2014, 7)),
            [2023] = new(() => Build(2023, 7)),
        };

        /// <summary>The clause maps of <paramref name="editionYear"/>, or null for an edition whose §15 this does not number.</summary>
        public static (FrozenDictionary<IntrinsicFunction, int> ByFunction, FrozenDictionary<int, IntrinsicFunction> ByClause)? ClausesOf(int editionYear) =>
            Maps.TryGetValue(editionYear, out var map) ? map.Value : null;

        private static (FrozenDictionary<IntrinsicFunction, int> ByFunction, FrozenDictionary<int, IntrinsicFunction> ByClause) Build(int editionYear, int firstFunctionClause)
        {
            var inOrder = InAlphabeticalOrder(s => s.Window.IsInForceAt(editionYear)).ToArray();
            return (inOrder.ToFrozenDictionary(p => p.Function, p => firstFunctionClause + p.Place),
                inOrder.ToFrozenDictionary(p => firstFunctionClause + p.Place, p => p.Function));
        }

        /// <summary>The functions <paramref name="has"/> admits, each with its place among them by ordinal name.</summary>
        private static IEnumerable<(IntrinsicFunction Function, int Place)> InAlphabeticalOrder(Func<IntrinsicSig, bool> has) =>
            All.Where(has).OrderBy(s => s.Name, StringComparer.Ordinal).Select((s, place) => (s.Id, place));
    }

#pragma warning disable CS8524 // a FunctionTable's row function: every member has an arm, and no other value reaches it
    private static IntrinsicSig Build(IntrinsicFunction function) => function switch
    {
        // ── The 1989 Intrinsic Function Module (IntroducedIn 85 — the NIST IF101A..IF142A surface) ──────────
        // §2023:15.4.1 floating-math family (NativeFamily.Binary64: double + FromDouble quantization).
        IntrinsicFunction.Acos => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.8
            Uniform(ArgClass.Numeric, "§2023:15.8.3 AR1"),   // shall be of class numeric
            Domain: IntrinsicDomain.ClosedUnit, DomainRule: "§2023:15.8.3 rule 2", DomainRule1989: 2),
        IntrinsicFunction.Asin => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.10
            Uniform(ArgClass.Numeric, "§2023:15.10.3 AR1"),   // shall be of class numeric
            Domain: IntrinsicDomain.ClosedUnit, DomainRule: "§2023:15.10.3 rule 2", DomainRule1989: 2),
        IntrinsicFunction.Atan => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.11
            Uniform(ArgClass.Numeric, "§2023:15.11.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.Cos => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.20
            Uniform(ArgClass.Numeric, "§2023:15.20.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.Sin => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.82
            Uniform(ArgClass.Numeric, "§2023:15.82.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.Tan => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.89
            Uniform(ArgClass.Numeric, "§2023:15.89.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.Sqrt => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.84
            Uniform(ArgClass.Numeric, "§2023:15.84.3 AR1"),   // shall be of class numeric
            Domain: IntrinsicDomain.NonNegative, DomainRule: "§2023:15.84.3 rule 2", DomainRule1989: 2),
        IntrinsicFunction.Log => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.55
            Uniform(ArgClass.Numeric, "§2023:15.55.3 AR1"),   // shall be of class numeric
            Domain: IntrinsicDomain.Positive, DomainRule: "§2023:15.55.3 rule 2", DomainRule1989: 2),
        IntrinsicFunction.Log10 => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.56
            Uniform(ArgClass.Numeric, "§2023:15.56.3 AR1"),   // shall be of class numeric
            Domain: IntrinsicDomain.Positive, DomainRule: "§2023:15.56.3 rule 2", DomainRule1989: 2),
        // §2023:15.9.3 AR1 — argument-1 class numeric; r3 — "Argument-2 shall be a positive integer": a per-position
        // schema (a Uniform Numeric row would let ANNUITY(0.05, 12.50) through, a non-integer period count).
        IntrinsicFunction.Annuity => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.9
            Schema("§2023:15.9.3 AR1/AR3", [ArgClass.Numeric, ArgClass.Integer]),
            Domain: IntrinsicDomain.NonNegative, DomainRule: "§2023:15.9.3 rule 2", DomainRule1989: 2),
        IntrinsicFunction.PresentValue => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 2, Unbounded, IntrinsicBind.Runtime,   // §2023:15.74
            Uniform(ArgClass.Numeric, "§2023:15.74.3 AR1").Repeating(2),   // argument-1 and argument-2 class numeric
            Domain: IntrinsicDomain.AboveMinusOne, DomainRule: "§2023:15.74.3 rule 2", DomainRule1989: 2),
        // ⛔ RANDOM's argument is §2023:15.3 type 6, INTEGER — Table 21 prints "Int1" — and r1 ("class numeric") is
        // only the class half of it, with r2 ("zero or a positive integer") the value half (a
        // Numeric row would let `FUNCTION RANDOM(FUNCTION SQRT(4))` compile although §2023:8.4.3.2.3 SR11 bars a numeric
        // function from an integer operand position). The Table 21 drift test holds every Int position to Integer.
        IntrinsicFunction.Random => new(IntrinsicType.Numeric, IntrinsicArity.OptionalTrailing, 0, 1, IntrinsicBind.Runtime,   // §2023:15.75
            Uniform(ArgClass.Integer, "§2023:15.75.3 AR1/AR2"),
            ValueSource: IntrinsicValueSource.RunUnitState),
        // The statistical trio — "Argument-1 shall be of class numeric" (variadic tail form):
        IntrinsicFunction.StandardDeviation => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.86
            Uniform(ArgClass.Numeric, "§2023:15.86.3 AR1").Repeating(1)),
        IntrinsicFunction.Variance => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.98
            Uniform(ArgClass.Numeric, "§2023:15.98.3 AR1").Repeating(1)),

        // Exact numeric / integer family (unscaled Int128 at a known scale — deep-dive D1).
        // ⚠ PARTIAL by construction: §2023:15.36.3 AR1 is "an integer GREATER THAN OR EQUAL TO ZERO". The Integer kind
        // screens the CLASS half (§2023:15.3 type 6); the VALUE half is a run-time property this compile-time
        // screen cannot see, so FACTORIAL(-1) still passes here and is EC-ARGUMENT-FUNCTION's business.
        IntrinsicFunction.Factorial => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.36
            Uniform(ArgClass.Integer, "§2023:15.36.3 AR1")),   // shall be an integer (>= 0 is a value rule)
        IntrinsicFunction.Integer => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.44
            Uniform(ArgClass.Numeric, "§2023:15.44.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.IntegerPart => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.49
            Uniform(ArgClass.Numeric, "§2023:15.49.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.Mod => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.64
            Uniform(ArgClass.Integer, "§2023:15.64.3 AR1")),   // argument-1 and argument-2 integers
        IntrinsicFunction.Rem => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.77
            Uniform(ArgClass.Numeric, "§2023:15.77.3 AR1")),   // argument-1 and argument-2 class numeric
        // §2023:15.59.3 / §2023:15.63.3 AR1 is the NEGATIVE class list (Polymorphic); r2 is the list-wide agreement. Both halves
        // fire: `FUNCTION MAX(1 "A")` would be accepted if every argument passed its own position's
        // check while the LIST was illegal.
        // r1's "nor shall it be a strongly-typed group item" is the NotStrongGroup predicate and r3's "argument-1 shall
        // not be a zero-length literal" the NoZeroLengthClause.
        IntrinsicFunction.Max => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.59.1
            Uniform(ArgClass.Polymorphic, "§2023:15.59.3 AR1", CrossArgRule.AllSameClass, "§2023:15.59.3 AR2", "§2023:15.59.3 AR3").Repeating(1)
                .WithTailPredicate(ArgPredicate.NotStrongGroup("§2023:15.59.3 AR1")),
            Result: IntrinsicResultRule.FollowsUniformArguments, DeviceForm: FunctionDeviceForm.Argument, Length: IntrinsicResultLength.OfOneArgument),
        IntrinsicFunction.Min => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.63.1
            Uniform(ArgClass.Polymorphic, "§2023:15.63.3 AR1", CrossArgRule.AllSameClass, "§2023:15.63.3 AR2", "§2023:15.63.3 AR3").Repeating(1)
                .WithTailPredicate(ArgPredicate.NotStrongGroup("§2023:15.63.3 AR1")),
            Result: IntrinsicResultRule.FollowsUniformArguments, DeviceForm: FunctionDeviceForm.Argument, Length: IntrinsicResultLength.OfOneArgument),
        // r1's negative class list (Polymorphic) + "nor shall it be a strongly-typed group item" (the predicate);
        // r2 no zero-length literal; r3 all-same-class (ORD-MAX/ORD-MIN carry the cross rule MAX
        // and MIN carry: one arm of a two-arm dispatch).
        IntrinsicFunction.OrdMax => new(IntrinsicType.Integer, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.71
            Uniform(ArgClass.Polymorphic, "§2023:15.71.3 AR1", CrossArgRule.AllSameClass, "§2023:15.71.3 AR3", "§2023:15.71.3 AR2").Repeating(1)
                .WithTailPredicate(ArgPredicate.NotStrongGroup("§2023:15.71.3 AR1"))),
        IntrinsicFunction.OrdMin => new(IntrinsicType.Integer, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.72
            Uniform(ArgClass.Polymorphic, "§2023:15.72.3 AR1", CrossArgRule.AllSameClass, "§2023:15.72.3 AR3", "§2023:15.72.3 AR2").Repeating(1)
                .WithTailPredicate(ArgPredicate.NotStrongGroup("§2023:15.72.3 AR1"))),
        IntrinsicFunction.Sum => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.88.1
            Uniform(ArgClass.Numeric, "§2023:15.88.3 AR1").Repeating(1),
            Result: IntrinsicResultRule.IntegerFollowsAllArguments),
        IntrinsicFunction.Mean => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.60
            Uniform(ArgClass.Numeric, "§2023:15.60.3 AR1").Repeating(1),   // shall be of class numeric
            DeviceForm: FunctionDeviceForm.Argument),
        IntrinsicFunction.Median => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.61
            Uniform(ArgClass.Numeric, "§2023:15.61.3 AR1").Repeating(1),   // shall be of class numeric
            DeviceForm: FunctionDeviceForm.Argument),
        IntrinsicFunction.Midrange => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.62
            Uniform(ArgClass.Numeric, "§2023:15.62.3 AR1").Repeating(1)),   // shall be of class numeric
        IntrinsicFunction.Range => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.76.1
            Uniform(ArgClass.Numeric, "§2023:15.76.3 AR1").Repeating(1),   // shall be of class numeric
            Result: IntrinsicResultRule.IntegerFollowsAllArguments),
        // The NUMVAL family — argument-1 "an alphanumeric or national literal or … data item":
        // ⛔ CATEGORY vs CLASS, ROW BY ROW. §2023:15.67.3 AR1 / §2023:15.69.3 AR1 say "an alphanumeric or
        // national … data item" and §2023:15.68.3 AR1 says "of category alphanumeric or national": the CATEGORY
        // column (§2023:8.5.2.1's closing sentence; §2023:8.5.2.3 GR4 / §2023:8.5.2.10 GR4 name the data item by category), so
        // the edited categories are out — the CharacterCategory predicate. §2023:15.93.3 AR1 and §2023:15.95.3 AR1 say "a
        // data item of CLASS alphanumeric or national", which Table 2 gives numeric-edited (display), so the
        // two TEST- twins of the class-worded kind carry NO predicate; the golden
        // `l1_test_numval_f_class_screen` pins that admission.
        IntrinsicFunction.Numval => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.67
            Uniform(ArgClass.AlphanumericOrNational, "§2023:15.67.3 AR1").WithTailPredicate(ArgPredicate.CharacterCategory("§2023:15.67.3 AR1"))),
        // §2023:15.68.3 AR1 makes argument-1 "of category alphanumeric or national"; r2 makes argument-2 "of the
        // same class as argument-1" — a cross-argument rule, so the currency string cannot be national while
        // the subject is alphanumeric. ⚠ The screen runs BEFORE the §2023:15.68.3 AR3 default-currency injection,
        // deliberately: that operand is compiler-supplied, not written by the user, and screening it would
        // report a class disagreement on source that contains no argument-2 at all.
        IntrinsicFunction.NumvalC => new(IntrinsicType.Numeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime,   // §2023:15.68
            Schema("§2023:15.68.3 AR1/AR2", [ArgClass.AlphanumericOrNational, ArgClass.AlphanumericOrNational], cross: CrossArgRule.MatchArgument1,
                crossClause: "§2023:15.68.3 AR2")
                .WithPredicate(0, ArgPredicate.CharacterCategory("§2023:15.68.3 AR1"))),

        // Character family + LENGTH/ORD.
        IntrinsicFunction.Char => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.15
            Uniform(ArgClass.Integer, "§2023:15.15.3 AR1"),   // shall be an integer
            Length: IntrinsicResultLength.Fixed(1)),
        // §2023:15.70.3 AR1 is ONE sentence with TWO halves — "shall be ONE CHARACTER POSITION IN LENGTH and shall
        // be of category alphabetic, alphanumeric, or national".
        // …and "of CATEGORY alphabetic, alphanumeric, or national" — a category wording, so the edited categories
        // (a one-position PIC Z item is class alphanumeric and category numeric-edited) are out.
        // From 2002: the 1989 module says "class alphabetic or alphanumeric" (§1989:A.2.31.3 AR1), and the 1985
        // alphanumeric class holds the edited categories (§1985:IV.4.3.3), so at --std 85 a one-character PIC Z item is
        // an ORD argument.
        IntrinsicFunction.Ord => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.70
            Uniform(ArgClass.AlphabeticAlphanumericOrNational, "§2023:15.70.3 AR1").WithTailPredicate(ArgPredicate.ExactWidth(1, "§2023:15.70.3 AR1"))
                .WithTailPredicate(ArgPredicate.CharacterCategory("§2023:15.70.3 AR1", since: 2002))),
        IntrinsicFunction.Length => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold,   // §2023:15.50 (D7 compile-time fold)
            new ArgumentRule.Unscreened("§2023:15.50.3 r1 admits an alphanumeric/national/boolean literal, a data item of ANY class or category, a based entry, or a type-name — nothing a class screen could reject; BindLengthFamily owns it"),
            DeviceForm: FunctionDeviceForm.Literal),
        // §2023:15.57.3 AR1 / §2023:15.97.3 AR1 are ONE sentence with TWO halves — "of class alphabetic, alphanumeric, or
        // national" (the class) AND "at least one character position in length" (the width predicate), as REVERSE's is.
        IntrinsicFunction.LowerCase => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.57.1
            Uniform(ArgClass.AlphabeticAlphanumericOrNational, "§2023:15.57.3 AR1").WithTailPredicate(ArgPredicate.MinWidth(1, "§2023:15.57.3 AR1")),
            Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.SameAsArgument1),
        IntrinsicFunction.UpperCase => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.97.1
            Uniform(ArgClass.AlphabeticAlphanumericOrNational, "§2023:15.97.3 AR1").WithTailPredicate(ArgPredicate.MinWidth(1, "§2023:15.97.3 AR1")),
            Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.SameAsArgument1),
        // §2023:15.78.3 AR1 — class alphabetic/alphanumeric/national AND "at least one character position in
        // length" (the width half).
        IntrinsicFunction.Reverse => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.78.1
            Uniform(ArgClass.AlphabeticAlphanumericOrNational, "§2023:15.78.3 AR1").WithTailPredicate(ArgPredicate.MinWidth(1, "§2023:15.78.3 AR1")),
            Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.SameAsArgument1),

        // Date/time family (DateTimeFunctions; integer date form §2023:15.5.2).
        IntrinsicFunction.CurrentDate => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime,   // §2023:15.21
            Uniform(ArgClass.None, "§2023:15.21.2 — no arguments"),
            Length: IntrinsicResultLength.Fixed(21), ValueSource: IntrinsicValueSource.RunUnitState),
        IntrinsicFunction.WhenCompiled => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Fold,   // §2023:15.99 (compile-time constant, r2)
            Uniform(ArgClass.None, "§2023:15.99.2 — no arguments"),
            Length: IntrinsicResultLength.Fixed(21), ValueSource: IntrinsicValueSource.RunUnitState),
        // The date family — §2023:15.6 Table 21 types every argument Int (§2023:15.3 type 6):
        IntrinsicFunction.DateOfInteger => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.22
            Uniform(ArgClass.Integer, "§2023:15.22.3 AR1"),   // a value in integer date form
            DeviceForm: FunctionDeviceForm.FixedDigits, DeviceDigits: 8),
        IntrinsicFunction.DayOfInteger => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.24
            Uniform(ArgClass.Integer, "§2023:15.24.3 AR1"),   // a value in integer date form
            DeviceForm: FunctionDeviceForm.FixedDigits, DeviceDigits: 7),
        IntrinsicFunction.IntegerOfDate => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.46
            Uniform(ArgClass.Integer, "§2023:15.46.3 AR1")),   // an integer of the form YYYYMMDD
        IntrinsicFunction.IntegerOfDay => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.47
            Uniform(ArgClass.Integer, "§2023:15.47.3 AR1")),   // an integer of the form YYYYDDD

        // ── COBOL-2002 additions (every row binds Runtime or Fold; IntrinsicBindDriftTests holds it) ─────────
        // ABS is a 2002 function (ISO/IEC 1989:2002 Annex F.2 item 78 heads the new-function list with it), NOT a
        // 2014 one: the introduction of every row is IntrinsicFunctionNames', held to the committed per-edition introduction
        // lists by IntrinsicIntroductionDriftTests.
        IntrinsicFunction.Abs => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.7.1
            Uniform(ArgClass.Numeric, "§2023:15.7.3 AR1"),   // shall be of class numeric
            Result: IntrinsicResultRule.IntegerFollowsArgument1, DeviceForm: FunctionDeviceForm.Argument),
        IntrinsicFunction.E => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime,   // §2023:15.27
            Uniform(ArgClass.None, "§2023:15.27.2 — no arguments")),
        IntrinsicFunction.Pi => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime,   // §2023:15.73
            Uniform(ArgClass.None, "§2023:15.73.2 — no arguments")),
        IntrinsicFunction.Exp => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.34
            Uniform(ArgClass.Numeric, "§2023:15.34.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.Exp10 => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.35
            Uniform(ArgClass.Numeric, "§2023:15.35.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.Sign => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.81
            Uniform(ArgClass.Numeric, "§2023:15.81.3 AR1")),   // shall be of class numeric
        IntrinsicFunction.FractionPart => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.42
            Uniform(ArgClass.Numeric, "§2023:15.42.3 AR1")),   // shall be of the class numeric
        // BOOLEAN-OF-INTEGER (§2023:15.13) — argument-1's binary value as a boolean item of argument-2 positions
        // (rightmost = low-order digit; zero-filled or TRUNCATED ON THE LEFT — the result is arg-1 mod
        // 2^arg-2, Annex D.10). A boolean function result IS class/category boolean (§2023:15.2 GR2).
        IntrinsicFunction.BooleanOfInteger => new(IntrinsicType.Boolean, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.13
            Uniform(ArgClass.Integer, "§2023:15.13.3 AR1/AR2")),   // both arguments positive integers
        // BYTE-LENGTH (§2023:15.14) — a COMPILE-TIME FOLD like LENGTH (§2023:15.50), but counting BYTES, not character
        // positions (the D7 distinction). The per-usage byte widths are IMPLEMENTOR-DEFINED (§2023:13.18.60.4 GR4/6/7/
        // 8/11/12; §2023:8.1.2) — WiseOwl COBOL pins them in DataItem.ByteWidth (documented in INTRINSICS_DESIGN):
        // 1 byte/character-position for DISPLAY (and boolean/BIT, the §2023:13.18.40.4 R14 one-character
        // representation), 2 bytes/position for NATIONAL (UTF-16, D-N1), the binary/packed StorageWidth,
        // 4/8 for the float trio, 8 for index/pointer/object-reference carriers. Runtime-length shapes
        // (ref-mod / ODO / ANY LENGTH) stay loud by name (§2023:15.14.4 RV2/r5, the LENGTH discipline).
        IntrinsicFunction.ByteLength => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold,   // §2023:15.14 (byte size ≠ FUNCTION LENGTH, D7); the runtime body serves the runtime-length shapes
            new ArgumentRule.Unscreened("§2023:15.14.3 r1 admits an argument of ANY class or category"),
            DeviceForm: FunctionDeviceForm.Literal),
        // CHAR-NATIONAL (§2023:15.16) — the national twin of CHAR: the character at the 1-based ordinal position of
        // the NATIONAL program collating sequence (native UTF-16 order; a non-native ALPHABET … FOR NATIONAL
        // sequence rides the CollateNat/__COLLATE_NAT channel, P10 Step 4). Result class national (§2023:15.16.1).
        IntrinsicFunction.CharNational => new(IntrinsicType.National, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.16
            Uniform(ArgClass.Integer, "§2023:15.16.3 AR1")),   // shall be an integer
        // The Y2K windowing trio (§2023:15.23/§2023:15.25/§2023:15.100) — ONE windowing core (DateTimeFunctions.YearToYyyy); the
        // composite pair is defined BY REFERENCE to it (§2023:15.23.4 RV1 / §2023:15.25.4 RV1). The window is ALWAYS 100
        // years ending at maximum-year = argument-2 + argument-3 (argument-2 = a SIGNED offset, default 50 —
        // NOT a window size; argument-3 defaults to the year at EXECUTION time, §2023:15.100.3 AR5).
        IntrinsicFunction.DateToYyyymmdd => new(IntrinsicType.Integer, IntrinsicArity.OptionalTrailing, 1, 3, IntrinsicBind.Runtime,   // §2023:15.23
            Schema("§2023:15.23.3 AR1/AR2/AR4", [ArgClass.Integer, ArgClass.Integer, ArgClass.Integer]),   // positive integer < 1000000; integer; integer 1600<x<10000
            ValueSource: IntrinsicValueSource.ArgumentsOrCurrentYear),
        IntrinsicFunction.DayToYyyyddd => new(IntrinsicType.Integer, IntrinsicArity.OptionalTrailing, 1, 3, IntrinsicBind.Runtime,   // §2023:15.25
            Schema("§2023:15.25.3 AR1/AR2/AR4", [ArgClass.Integer, ArgClass.Integer, ArgClass.Integer]),   // positive integer < 100000; integer; integer 1600<x<10000
            ValueSource: IntrinsicValueSource.ArgumentsOrCurrentYear),
        IntrinsicFunction.YearToYyyy => new(IntrinsicType.Integer, IntrinsicArity.OptionalTrailing, 1, 3, IntrinsicBind.Runtime,   // §2023:15.100
            Schema("§2023:15.100.3 AR1/AR2/AR4", [ArgClass.Integer, ArgClass.Integer, ArgClass.Integer]),   // nonnegative integer < 100; integer; integer 1600<x<10000
            ValueSource: IntrinsicValueSource.ArgumentsOrCurrentYear),
        // DISPLAY-OF (§2023:15.26) / NATIONAL-OF (§2023:15.66) — the sanctioned national↔alphanumeric repertoire pair
        // (P10 national wave). Argument-2 is a one-character SUBSTITUTION CHARACTER (§2023:15.26.3 AR2 / §2023:15.66.3 AR2 —
        // the 2023 text names no codeset facility), so both argument forms are fully implemented.
        IntrinsicFunction.DisplayOf => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime,   // §2023:15.26
            new ArgumentRule.Unscreened("§2023:15.26.3 r1/r2 (national argument-1; a one-character alphabetic/alphanumeric argument-2) are enforced by CheckRepertoireArgs, a static width included; a width only the run knows is ConversionFunctions.DisplayOf's"),
            Length: IntrinsicResultLength.UpToArgument1),
        IntrinsicFunction.NationalOf => new(IntrinsicType.National, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime,   // §2023:15.66
            new ArgumentRule.Unscreened("§2023:15.66.3 r1/r2/r3 (alphabetic/alphanumeric argument-1; a one-character national argument-2; no zero-length literal) are enforced by CheckRepertoireArgs, a static width included; a width only the run knows is ConversionFunctions.NationalOf's"),
            Length: IntrinsicResultLength.UpToArgument1),
        IntrinsicFunction.ExceptionFile => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 0, 1, IntrinsicBind.Runtime,   // §2023:15.28 (no-arg form r1; the 2023 file-connector-arg form renders loud — VCR row 68)
            new ArgumentRule.Unscreened("§2023:15.28.3 r1 — the optional argument is a FILE-CONNECTOR NAME (a word, not an operand); BindExceptionFile resolves it against the FDs"),
            ValueSource: IntrinsicValueSource.RunUnitState, ArgumentsIntroducedBy: Constructs.ExceptionFileArgument2023),
        // The EXCEPTION-* family renders the runtime last-exception register (EcFunctions, the §11 EC model).
        // The -N national twins — EXCEPTION-FILE-N §2023:15.29 / EXCEPTION-LOCATION-N §2023:15.31, the ONLY two ISO
        // defines (no -N exists for EXCEPTION-STATEMENT/-STATUS) — are the same renderings projected national
        // through the ONE NationalOf repertoire translator (P10 Step-11 EC-N wave); their National type rows
        // carry the category-national result. EXCEPTION-FILE-N's 2023 file-connector-argument form (§2023:15.29.4
        // r2, E.3.3 item 26) renders loud like the base's — VCR row 69, PHASE-13 Step 9.
        IntrinsicFunction.ExceptionFileN => new(IntrinsicType.National, IntrinsicArity.OptionalTrailing, 0, 1, IntrinsicBind.Runtime,   // §2023:15.29
            new ArgumentRule.Unscreened("§2023:15.29.3 r1 — the optional argument is a FILE-CONNECTOR NAME (a word, not an operand); BindExceptionFile resolves it against the FDs"),
            ValueSource: IntrinsicValueSource.RunUnitState, ArgumentsIntroducedBy: Constructs.ExceptionFileNArgument2023),
        IntrinsicFunction.ExceptionLocation => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime,   // §2023:15.30
            Uniform(ArgClass.None, "§2023:15.30.2 — no arguments"),
            ValueSource: IntrinsicValueSource.RunUnitState),
        IntrinsicFunction.ExceptionLocationN => new(IntrinsicType.National, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime,   // §2023:15.31
            Uniform(ArgClass.None, "§2023:15.31.2 — no arguments"),
            ValueSource: IntrinsicValueSource.RunUnitState),
        IntrinsicFunction.ExceptionStatement => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime,   // §2023:15.32
            Uniform(ArgClass.None, "§2023:15.32.2 — no arguments"),
            ValueSource: IntrinsicValueSource.RunUnitState, Length: IntrinsicResultLength.UpTo(31)),
        IntrinsicFunction.ExceptionStatus => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime,   // §2023:15.33
            Uniform(ArgClass.None, "§2023:15.33.2 — no arguments"),
            ValueSource: IntrinsicValueSource.RunUnitState, Length: IntrinsicResultLength.UpTo(31)),
        // ⛔ THE ALGEBRAIC FAMILY'S RULE IS A CATEGORY RULE THAT ITS OWN ARM ENFORCES IN FULL. They are not unscreened "until a kind can express 'category numeric or numeric-edited'": BindAlgebraicFold
        // enforces §2023:15.43.3 AR1 / §2023:15.58.3 AR1 / §2023:15.83.3 AR1 IN FULL — the category test, the index exclusion,
        // and the half a class screen structurally cannot express ("shall be a data item … and shall not be an integer
        // function or numeric function"). An admissible set here would be a SECOND mechanism for that rule, so the position's
        // class (ArgClass.NumericDataItem) has no Admissible set; it is declared so the one schema answers every
        // per-position question, the FLAG-NATIVE-ARITHMETIC pass's among them.
        IntrinsicFunction.HighestAlgebraic => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold,   // §2023:15.43.1 (compile-time PICTURE fold)
            Schema("§2023:15.43.3 AR1", [ArgClass.NumericDataItem]),
            Result: IntrinsicResultRule.IntegerFollowsArgument1),
        IntrinsicFunction.LowestAlgebraic => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold,   // §2023:15.58.1 (compile-time PICTURE fold)
            Schema("§2023:15.58.3 AR1", [ArgClass.NumericDataItem]),
            Result: IntrinsicResultRule.IntegerFollowsArgument1),
        // ⛔ THE ONE THAT DEPENDS ON THE REF-MOD CLASS RULE. §2023:15.45.3 AR1 is "Argument-1 shall be of class BOOLEAN" — the only
        // rule in the catalogue that names that class, and `Admissible` needs an arm able to say it. It is
        // listed last because it depends on the ref-mod rule: a reference-modified operand typed class
        // ALPHANUMERIC on the authority of a clause that does not exist would make this screen
        // reject the standard's OWN Annex D worked example, `FUNCTION INTEGER-OF-BOOLEAN (bit (1:6))`.
        // §2023:8.4.3.3.4 GR6 preserves the category, so a ref-modified boolean item is class boolean and the
        // example is admitted.
        IntrinsicFunction.IntegerOfBoolean => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.45 — the unsigned MSB-first value of the bit configuration (r1)
            Uniform(ArgClass.Boolean, "§2023:15.45.3 AR1")),   // shall be of class boolean
        // The A.4.9 locale module (optional, claimed: DESIGN-locale-facility): the four locale functions take a bare POSITIONAL
        // [locale-name-1], no LOCALE keyword (§2023:15.51.2 `FUNCTION LOCALE-COMPARE ( argument-1 argument-2 [ locale-name-1 ] )`,
        // and .52.2/.53.2/.54.2 alike). STANDARD-COMPARE (§2023:15.85) is A.4.9 item 11 but NOT locale-dependent: it consumes
        // an ISO/IEC 14651:2020 cultural ordering table (SPECIAL-NAMES ORDER TABLE, §2023:12.3.7.4 GR17), and its support is
        // claimed under A.3 item 25 over the derived CLDR/UCA collation engine, so its row binds Runtime.
        // ⛔ LOCALE-DATE AND LOCALE-TIME BOTH TAKE ARGUMENT-1 AS ALPHANUMERIC OR NATIONAL, NEVER AN INTEGER.
        // §2023:15.52.3 AR1 and §2023:15.53.3 AR1 each say "Argument-1 shall be of class ALPHANUMERIC OR
        // NATIONAL and shall be 8 [resp. 6] CHARACTER POSITIONS in length", and the normative Table 21 agrees
        // for both: `Anum1 or Nat1, Loc2`; the two rows carry the same value.
        // ⚠ ANNEX D DISAGREES AND DOES NOT GOVERN: D.31.4.2 describes argument-1 as "a date in standard date
        // form (YYYYMMDD)", which reads as an integer — but Annex D is marked `(informative)` and §1167 calls it
        // an explanation of features, so clause 15 and Table 21 decide. A concepts annex is not a rule.
        // DESIGN-locale-facility §4.7/§4.8: the trailing position is §2023:15.3 argument type 8 (AR8), a
        // LOCALE-NAME — a word resolved in the SPECIAL-NAMES locale table by LocaleFunctionBinder.BindLocaleFunction, never an
        // operand (ArgClass.LocaleName in the function's argument schema). The runtime methods are CobolLocale.*.
        // The LOCALE functions: the trailing locale-name-1 is a NAME (ArgClass.LocaleName — §2023:15.51.3 AR4,
        // §2023:15.52.3 AR3, §2023:15.53.3 AR4, §2023:15.54.3 AR2) that LocaleFunctionBinder.BindLocaleFunction consumes; ArgSchema.At
        // screens the operands before it.
        // §2023:15.51.3 AR1/r2 (class alphabetic/alphanumeric/national, r3 the two may differ — no cross rule);
        // §2023:15.52.3 AR1 "class alphanumeric or national and shall be 8 character positions in length";
        // §2023:15.53.3 AR1 "… 6 character positions in length"; §2023:15.54.3 AR1 "a numeric value in standard numeric time
        // form" — Numeric, not Integer (a fractional seconds value is legal; its RANGE is the runtime's screen).
        IntrinsicFunction.LocaleCompare => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 2, 3, IntrinsicBind.Runtime,   // §2023:15.51 (A.4.9 item 2) — Table 21 `Alph1/Anum1/Nat1, Alph2/Anum2/Nat2, Loc3`
            Schema("§2023:15.51.3 AR1/AR2", [ArgClass.AlphabeticAlphanumericOrNational, ArgClass.AlphabeticAlphanumericOrNational, ArgClass.LocaleName])),
        IntrinsicFunction.LocaleDate => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime,   // §2023:15.52 (A.4.9 item 3) — §2023:15.52.3 AR1: alphanumeric/national, 8 character positions
            Schema("§2023:15.52.3 AR1", [ArgClass.AlphanumericOrNational, ArgClass.LocaleName]).WithPredicate(0, ArgPredicate.ExactWidth(8, "§2023:15.52.3 AR1"))),
        IntrinsicFunction.LocaleTime => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime,   // §2023:15.53 (A.4.9 item 4) — §2023:15.53.3 AR1: alphanumeric/national, 6 character positions
            Schema("§2023:15.53.3 AR1", [ArgClass.AlphanumericOrNational, ArgClass.LocaleName]).WithPredicate(0, ArgPredicate.ExactWidth(6, "§2023:15.53.3 AR1"))),
        // ⛔ 2014, not 2002: §2014:E.2 item 13 lists LOCALE-TIME-FROM-SECONDS and SECONDS-PAST-MIDNIGHT among
        // "the following new intrinsic function names". A 2002 window would over-accept at --std 2002.
        IntrinsicFunction.LocaleTimeFromSeconds => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime,   // §2023:15.54 (A.4.9 item 5)
            Schema("§2023:15.54.3 AR1", [ArgClass.Numeric, ArgClass.LocaleName])),
        IntrinsicFunction.SecondsPastMidnight => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime,   // §2023:15.80 — NUMERIC (fractional seconds); the RunUnit.Clock seam, scale 7
            Uniform(ArgClass.None, "§2023:15.80.2 — no arguments"),
            ValueSource: IntrinsicValueSource.RunUnitState),
        // STANDARD-COMPARE (§2023:15.85.2: `FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ]
        // [ argument-4 ] )`) binds through StandardCompareBinder.BindStandardCompare onto TextFunctions.StandardCompare.
        // ⛔ THE ARGUMENT SCHEMA IS READ FROM THE FORMAT (the row's argument column): position 3 is the ORDERING-NAME
        // (§2023:15.3 argument type 12 (AR12), a NAME, never an operand — ArgClass.OrderingName) and position 4 the integer
        // ordering level (§2023:15.85.3 AR6). The bespoke binder consumes the word, so it never reaches an operand list,
        // and ArgSchema.NonOperandArgumentKinds carries its disposition. IntroducedIn 2002: the 1985 text has neither the function
        // nor the ORDER TABLE clause, and the 2002 text has both (§2002:12.2.6.2 SR9); the word ORDER is reserved at every
        // edition and dates neither. VERSION_CHANGE_REFERENCE row 7.19 records the derivation.
        // §2023:15.85.3 — STANDARD-COMPARE. r1/r2: argument-1 and argument-2 "shall be of class
        // alphabetic, alphanumeric, or national"; r3 says they "may be of different classes", so there is
        // deliberately NO cross-argument rule here — adding MatchArgument1 by analogy with TRIM would reject
        // the exact case r3 permits. r4 prohibits a zero-length LITERAL on both, and r6 makes the ordering
        // LEVEL a positive nonzero integer — the value half is BindStandardCompare's (a class kind cannot say
        // "positive nonzero"), the class half is argument-4's Integer.
        // ⚠ THE POSITIONS ARE WRITTEN ONES, A NAME INCLUDED: §2023:15.85.2's ordering-name-1 sits between
        // argument-2 and argument-4 (Table 21 numbers it argument-3, "Ord3"), and it is a NAME (§2023:15.3 argument type 12;
        // §2023:15.85.3 AR5) that BindStandardCompare consumes, so it is no operand: ArgSchema.At counts operands past it and
        // screens argument-4 by its Integer rule, while a parse-tree walk asks ArgSchema.WrittenAt.
        IntrinsicFunction.StandardCompare => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 2, 4, IntrinsicBind.Runtime,   // §2023:15.85 (A.4.9 item 11 + A.3 item 25 — support claimed)
            Schema("§2023:15.85.3 AR1/AR2/AR6", [ArgClass.AlphabeticAlphanumericOrNational, ArgClass.AlphabeticAlphanumericOrNational, ArgClass.OrderingName, ArgClass.Integer])
                .WithNoZeroLength("§2023:15.85.3 AR4", 0, 1)),
        // The TEST validators (§2023:15.90/§2023:15.91/§2023:15.93/§2023:15.94) — verdict chains beside their value parsers:
        // the date pair is year-before-month-before-day (D.31.3.8/9 confirm codes 0/1/2[/3]); the NUMVAL
        // pair is 0 / first-error position (the "0 1"→3 embedded-space sub-note; arithmetic-mode digit caps)
        // / LENGTH+1 (the r1c leg — zero-length, all-spaces, incomplete like " +."). TEST-NUMVAL-C rides the
        // ONE BindNumvalCFamily bespoke bind (currency injection + ANYCASE, §2023:15.94.3 AR1 → §2023:15.68.3).
        IntrinsicFunction.TestDateYyyymmdd => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.90
            Uniform(ArgClass.Integer, "§2023:15.90.3 AR1")),   // shall be an integer
        IntrinsicFunction.TestDayYyyyddd => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.91
            Uniform(ArgClass.Integer, "§2023:15.91.3 AR1")),   // shall be an integer
        IntrinsicFunction.TestNumval => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.93
            Uniform(ArgClass.AlphanumericOrNational, "§2023:15.93.3 AR1")),
        // §2023:15.94.3 AR1 imports §2023:15.68's argument rules whole — the NUMVAL-C row's shape, verbatim — and §2014:15.87.2 AR1
        // the same for NUMVAL-C's 15.63. ⛔ The 2002 text states its own, narrower rules: §2002:15.76.2 AR1 "Argument-1
        // shall be of CLASS alphanumeric or national" (the edited categories are class alphanumeric, so no category predicate) and AR2
        // "argument-2 ... of the same class as argument-1" (the cross rule), hence the predicate starts at 2014.
        IntrinsicFunction.TestNumvalC => new(IntrinsicType.Integer, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime,   // §2023:15.94
            Schema("§2023:15.94.3 AR1 → §2023:15.68.3 AR1/AR2", [ArgClass.AlphanumericOrNational, ArgClass.AlphanumericOrNational], cross: CrossArgRule.MatchArgument1,
                crossClause: "§2023:15.68.3 AR2 (via §2023:15.94.3 AR1)")
                .WithPredicate(0, ArgPredicate.CharacterCategory("§2023:15.94.3 AR1 → §2023:15.68.3 AR1", since: 2014))),
        // NOTE — CONCATENATE is NOT an ISO/IEC 1989 function and is intentionally ABSENT from this catalog.
        // The P11 anchor re-scout established (docs/rearchitecture/PHASE-11-scout-notes.md, spec:concat-smallest)
        // that the string "CONCATENATE" has ZERO occurrences anywhere in ISO/IEC 1989:2023 — not in §15, not in
        // the §2023:8.9 intrinsic-function-name list, not in the Annex E incompatibility/substitution lists, not in
        // the archaic/obsolete lists. §2023:15.18 CONCAT is a NEW-IN-2023 function (Annex E.3 item 23 "has been
        // added"); there is no evidence CONCATENATE was ever an ISO name at any edition. The earlier catalog row
        // (window [2002,2023), premised on "CONCATENATE = the 2002/2014 name removed in 2023") was audit drift —
        // a 2023 removal of a real 2002 function would appear in the E.2 incompatibility list, and it does not.
        // CONCATENATE is a vendor extension (Micro Focus / GnuCOBOL / ACUCOBOL); a reference to it correctly
        // draws COBOL1501 ("not an intrinsic function of ISO/IEC 1989"). Adding it as a dialect-gated vendor
        // extension is a SEPARATE decision for a future vendor-extension wave, not an ISO edition window.

        // ── COBOL-2014 additions: the eleven names of §2014:E.2 item 13 ("the following new intrinsic function
        // names"). NUMVAL-F/TEST-NUMVAL-F are not in this block but 2002 (§2002:F.2 item 78 names them among the new
        // functions), and LOCALE-TIME-FROM-SECONDS/SECONDS-PAST-MIDNIGHT are 2014 here. ──────────────────────────
        // §2023:15.17.3 AR1/r2 — argument-1 "in integer date form", argument-2 "in standard numeric time form".
        // Table 21 types them Int1 and Num2 (§2023:15.3 type 6 and type 10): an integer date, and a time that may
        // carry fractional seconds (§2023:15.3.3), so position 1 is Integer and position 2 Numeric (a
        // Uniform Numeric row would let a numeric function stand where the integer date form is required).
        IntrinsicFunction.CombinedDatetime => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.17
            Schema("§2023:15.17.3 AR1/AR2", [ArgClass.Integer, ArgClass.Numeric])),
        // ⚠ The FORMATTED-* family's result type follows argument-1 — the FORMAT literal (§2023:15.38.1/§2023:15.39.1/
        // §2023:15.40.1/§2023:15.41.1) — so FUNCTION FORMATTED-DATE(N"YYYYMMDD" D) is a NATIONAL function even though the
        // date it renders is an integer. §2023:15.38.3 AR1 and siblings admit "a national or alphanumeric literal".
        // The FORMATTED-* family (§2023:15.38–15.41): argument-1 is "a national or alphanumeric literal" (its
        // LITERAL-ness is the existing COBOL1517 arm, its CONTENT the format screen); the remaining
        // positions are date/time VALUES — integer date form (§2023:15.39.3 AR3, §2023:15.40.3 AR3), standard numeric
        // time form (§2023:15.40.3 AR4, §2023:15.41.3 AR3), and the integer UTC offset (§2023:15.40.3 AR5, §2023:15.41.3 AR4).
        // ⚠ Standard numeric time form is Numeric, not Integer: §2023:15.3.3 admits a fractional-seconds representation,
        // so screening it as an integer would reject a legal fractional time.
        IntrinsicFunction.FormattedCurrentDate => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.38.1
            Schema("§2023:15.38.3 AR1", [ArgClass.AlphanumericOrNational]),
            Result: IntrinsicResultRule.FollowsArgument1, ValueSource: IntrinsicValueSource.RunUnitState, Length: IntrinsicResultLength.UpToArgument1),
        IntrinsicFunction.FormattedDate => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.39.1
            Schema("§2023:15.39.3 AR1/AR3", [ArgClass.AlphanumericOrNational, ArgClass.Integer]),
            Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.UpToArgument1),
        IntrinsicFunction.FormattedDatetime => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 3, 4, IntrinsicBind.Runtime,   // §2023:15.40.1 (a4 = optional offset minutes)
            Schema("§2023:15.40.3 AR1/AR3/AR4/AR5", [ArgClass.AlphanumericOrNational, ArgClass.Integer, ArgClass.Numeric, ArgClass.Integer]),
            Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.UpToArgument1),
        IntrinsicFunction.FormattedTime => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 2, 3, IntrinsicBind.Runtime,   // §2023:15.41.1 (a3 = optional offset minutes)
            Schema("§2023:15.41.3 AR1/AR3/AR4", [ArgClass.AlphanumericOrNational, ArgClass.Numeric, ArgClass.Integer]),
            Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.UpToArgument1),
        // §2023:15.48.3 AR1 makes argument-1 a national or alphanumeric LITERAL (its literal-ness is the existing
        // COBOL1517 arm, its CONTENT the COBOL1631 format screen); r3 makes argument-2 "a data item of
        // the same type as argument-1". Both positions are therefore in the string family, so one kind serves
        // both — the same shape SECONDS-FROM-FORMATTED-TIME already uses.
        // ⚠ RESIDUE: r3 is a CROSS-ARGUMENT rule ("the SAME type as argument-1"), which a per-position screen
        // cannot express — the sibling of `AR-15.79.3-3`. This closes the class half, which is the half that
        // was silently accepting a class-numeric argument-2; the cross-argument half stays PARTIAL.
        // …r3's cross-argument half now rides MatchArgument1 (the class reading of "the same type as
        // argument-1"), and its "shall be a DATA ITEM" half the DataItemOnly predicate (an arm in
        // BindIntrinsicCore that admitted a field operand ONLY would refuse the function-identifier that
        // §2023:8.4.3.2.4 GR1 makes a temporary data item).
        IntrinsicFunction.IntegerOfFormattedDate => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.48
            Schema("§2023:15.48.3 AR1/AR3", [ArgClass.AlphanumericOrNational, ArgClass.AlphanumericOrNational],
                cross: CrossArgRule.MatchArgument1, crossClause: "§2023:15.48.3 AR3")
                .WithPredicate(1, ArgPredicate.DataItemOnly("§2023:15.48.3 AR3"))),
        // ⛔ 2002, not 2014: §2002:F.2 item 78 names NUMVAL-F and TEST-NUMVAL-F among the new intrinsic functions,
        // and neither is in the 2014 list of new names (§2014:E.2 item 13). A 2014 window would reject legal 2002 COBOL.
        IntrinsicFunction.NumvalF => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.69
            Uniform(ArgClass.AlphanumericOrNational, "§2023:15.69.3 AR1").WithTailPredicate(ArgPredicate.CharacterCategory("§2023:15.69.3 AR1"))),
        // §2023:15.79.3 AR1/r3 — argument-1 is a national or alphanumeric LITERAL (its literal-ness is enforced by
        // the existing COBOL1517 arm); argument-2 "shall have the same type as argument-1" — the class
        // reading of "type", the cross-argument agreement (MatchArgument1 is the shape).
        IntrinsicFunction.SecondsFromFormattedTime => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.79
            Schema("§2023:15.79.3 AR1/AR3", [ArgClass.AlphanumericOrNational, ArgClass.AlphanumericOrNational],
                cross: CrossArgRule.MatchArgument1, crossClause: "§2023:15.79.3 AR3")),
        // §2023:15.92.3 AR1/r2 — a format LITERAL (the COBOL1517 arm) and argument-2 "of the same type as
        // argument-1" (the class reading, MatchArgument1).
        IntrinsicFunction.TestFormattedDatetime => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime,   // §2023:15.92
            Schema("§2023:15.92.3 AR1/AR2", [ArgClass.AlphanumericOrNational, ArgClass.AlphanumericOrNational], cross: CrossArgRule.MatchArgument1,
                crossClause: "§2023:15.92.3 AR2")),
        IntrinsicFunction.TestNumvalF => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.95 — 2002 per the R28 research (see NUMVAL-F above)
            Uniform(ArgClass.AlphanumericOrNational, "§2023:15.95.3 AR1")),
        // §2023:15.96.3 AR1 — argument-1 a data item of class alphabetic/alphanumeric/national; r2 — argument-2 "a
        // single character" of the SAME family as argument-1 (the width predicate + the cross rule).
        // ⛔ ARGUMENT-2 REPEATS, so it needs a TAIL. §2023:15.96.2 prints `[ argument-2 ] …` and
        // the catalog row is Variadic 1..∞, but this schema declared only TWO positions with no `tail:`, so
        // ArgSchema.At returned null for every position past the second and MatchedPositions stopped at the
        // declared ones: `FUNCTION TRIM(X "A" "BC")` was class-unscreened, width-unscreened AND
        // cross-unscreened, and the runtime silently kept 'B'. r2 governs EVERY argument-2 identically —
        // it is one sentence about "argument-2", not about the first one — so the tail carries the same
        // kind, the same ExactWidth(1) and (through MatchedPositions' tail arm) the same cross rule.
        IntrinsicFunction.Trim => new(IntrinsicType.Alphanumeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime,   // §2023:15.96.1 — arg-1 + the LEADING/TRAILING phrase + one-or-more argument-2 trim chars (special bind path)
            Schema("§2023:15.96.3 AR1/AR2", [ArgClass.AlphabeticAlphanumericOrNational, ArgClass.AlphabeticAlphanumericOrNational], tail: ArgClass.AlphabeticAlphanumericOrNational,
                cross: CrossArgRule.MatchArgument1, crossClause: "§2023:15.96.3 AR2").Repeating(2)
                // AR1's "shall be a DATA ITEM" (§2014:15.89.2 AR1 too) is narrower than its class-worded siblings, which
                // admit any argument of the class: a literal or figurative constant is refused; a nested function-identifier
                // is a temporary data item (§2023:8.4.3.2.4 GR1) and is admitted.
                .WithPredicate(0, ArgPredicate.DataItemOnly("§2023:15.96.3 AR1"))
                .WithPredicate(1, ArgPredicate.ExactWidth(1, "§2023:15.96.3 AR2"))
                .WithTailPredicate(ArgPredicate.ExactWidth(1, "§2023:15.96.3 AR2")),
            Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.PartOfArgument1),

        // ── COBOL-2023 additions (docs/VERSION_CHANGE_REFERENCE.md rows 65–73) ────────────────────────────────
        // §2023:15.12.3 AR1 — TWO sentences, two axes. Argument-1 "shall be a usage display or national data item or
        // literal" (+ the sub-11 unsigned-integer half) constrains USAGE, which no class kind expresses: its
        // position is ArgClass.Unscreened and RepertoireArgumentScreen.CheckBaseConvertArgs owns it over StaticUsageOf.
        // "Argument-2 and argument-3 shall be positive nonzero numeric integer literals or data items" is an
        // ordinary class rule (§2023:15.3 type 6 — Table 21 prints Int2, Int3), so both positions ride the ONE
        // screen: class numeric + the §2023:15.3 integer test, and "literals or data items" bars an arithmetic
        // expression as it does FIND-STRING's integer; a nested integer function-identifier is a
        // data item and stays legal. The value halves
        // (positive, range 2 to 16, unequal) stay in CheckBaseConvertArgs and the runtime twins.
        // Argument-1 is "a usage display or national data item or literal" (the shape half rides position 1's predicate below,
        // beside the usage half CheckBaseConvertArgs owns): a parenthesized item or literal is neither.
        IntrinsicFunction.Baseconvert => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 3, 3, IntrinsicBind.Runtime,   // §2023:15.12.1
            Schema("§2023:15.12.3 AR1", [ArgClass.Unscreened, ArgClass.Integer, ArgClass.Integer])
                .WithPredicate(0, ArgPredicate.DataItemOrLiteralOnly("§2023:15.12.3 AR1"))
                .WithPredicate(1, ArgPredicate.IntegerDataItemOrLiteralOnly("§2023:15.12.3 AR1"))
                .WithPredicate(2, ArgPredicate.IntegerDataItemOrLiteralOnly("§2023:15.12.3 AR1")),
            Result: IntrinsicResultRule.FollowsArgument1),
        // §2023:15.18.3 AR1 — CONCAT admits "class alphabetic, alphanumeric, boolean, numeric or national" (the
        // Concat kind: everything but index/object/pointer); r2's usage agreement and r3's usage-display +
        // unsigned-integer conditions are the StaticUsageOf-axis screen in IntrinsicCallTail.CheckConcatArgs.
        // r1 also says argument-1 and argument-2 "shall be data items or literals": every CONCAT argument is one or the other, so
        // the shape predicate rides the tail. A parenthesized item or literal is an arithmetic expression (§2023:8.8.1.1) and so
        // neither, although the class kind admits class numeric.
        IntrinsicFunction.Concat => new(IntrinsicType.Alphanumeric, IntrinsicArity.Variadic, 2, Unbounded, IntrinsicBind.Runtime,   // §2023:15.18.1
            Uniform(ArgClass.Concat, "§2023:15.18.3 AR1").Repeating(2).WithTailPredicate(ArgPredicate.DataItemOrLiteralOnly("§2023:15.18.3 AR1")),
            Result: IntrinsicResultRule.FollowsConcatArguments),
        IntrinsicFunction.Convert => new(IntrinsicType.Alphanumeric, IntrinsicArity.Variadic, 3, 4, IntrinsicBind.Runtime,   // §2023:15.19.1/.2 — arg-1 source-format destination-format = 3 arguments minimum, 4 with the trailing HEX (bespoke positional bind; the destination keywords, not an argument, decide the type)
            new ArgumentRule.Unscreened("§2023:15.19.3 keys the admissible argument-1 on the source-format KEYWORD, an axis this "
                + "ordinal table cannot express; enforced IN FULL at bind by BindConvert's own positional walk "
                + "plus its r4/r5/r6/r7 screens over StaticUsageOf. The value halves (r4's digit validity, "
                + "r5/r6 membership of the coded set) are the runtime screens' territory"),
            Result: IntrinsicResultRule.FollowsDestinationFormat),
        // §2023:15.37.3 — r1: argument-1 of class alphabetic, alphanumeric, or national; r2: argument-2 in the
        // SAME family as argument-1; r3: "argument-3 shall be an integer data item or integer literal".
        // ⛔ THIS ROW IS THE WHOLE ARGUMENT FOR THE SCHEMA. Under one-kind-per-function it would have
        // screened argument-3 as a string and REJECTED the legal `FUNCTION FIND-STRING(a b 2)`.
        // …r3 is NARROWER than §2023:15.3 type 6 — "an integer DATA ITEM or integer LITERAL" — so argument-3 also
        // carries the operand-shape predicate: an arithmetic expression is barred outright; a nested
        // integer function-identifier is a data item (§2023:8.4.3.2.4 GR1) and is admitted.
        IntrinsicFunction.FindString => new(IntrinsicType.Integer, IntrinsicArity.Variadic, 2, 3, IntrinsicBind.Runtime,   // §2023:15.37 — arg-1 arg-2 [LAST] [[START AFTER] arg-3] [ANYCASE] (special bind path)
            Schema("§2023:15.37.3 AR1/AR2/AR3", [ArgClass.AlphabeticAlphanumericOrNational, ArgClass.AlphabeticAlphanumericOrNational, ArgClass.Integer],
                cross: CrossArgRule.MatchArgument1, crossClause: "§2023:15.37.3 AR2")
                .WithPredicate(2, ArgPredicate.IntegerDataItemOrLiteralOnly("§2023:15.37.3 AR3"))),
        IntrinsicFunction.ModuleName => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime,   // §2023:15.65 — the ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL keyword (special bind path)
            new ArgumentRule.Unscreened("§2023:15.65.3 takes ONE phrase keyword (ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL), never an operand — BindModuleName owns it, incl. r1's NESTED-in-a-nested-program rule")),
        IntrinsicFunction.SmallestAlgebraic => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold,   // §2023:15.83.1 (compile-time PICTURE fold)
            Schema("§2023:15.83.3 AR1", [ArgClass.NumericDataItem]),
            Result: IntrinsicResultRule.IntegerFollowsArgument1),
        // §2023:15.87.3 AR1 — argument-1 class alphabetic/alphanumeric/national or a string literal; r2 — every
        // argument-2/argument-3 pair in argument-1's family (the variadic pairs are the tail); r3 — neither
        // argument-1 nor argument-2 of zero LENGTH: argument-1's half is the MinWidth predicate here, and
        // EVERY pair's argument-2 (the odd tail positions, which one tail kind cannot single out) is
        // BindSubstitute's own walk.
        IntrinsicFunction.Substitute => new(IntrinsicType.Alphanumeric, IntrinsicArity.Variadic, 3, Unbounded, IntrinsicBind.Runtime,   // §2023:15.87.1 — arg-1 + one-or-more [ANYCASE][FIRST|LAST] arg-2 arg-3 pairs (special bind path)
            Schema("§2023:15.87.3 AR1/AR2", [ArgClass.AlphabeticAlphanumericOrNational, ArgClass.AlphabeticAlphanumericOrNational, ArgClass.AlphabeticAlphanumericOrNational], tail: ArgClass.AlphabeticAlphanumericOrNational,
                cross: CrossArgRule.MatchArgument1, crossClause: "§2023:15.87.3 AR2").Repeating(2, 2)
                .WithPredicate(0, ArgPredicate.MinWidth(1, "§2023:15.87.3 AR3")),
            Result: IntrinsicResultRule.FollowsArgument1),
    };
#pragma warning restore CS8524
}
