// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ THE ONE VOCABULARY OF AN INTRINSIC ARGUMENT POSITION: what the function's §15.x.3 argument rule
/// requires at that position, as the §2023:15.3 argument types group it. A position has ONE
/// declaration, on the function's catalog row, and every reader — the class screen (<see cref="IntrinsicArgumentRules.Admissible"/>), the binder's
/// polymorphism and locale-name arms, the FLAG-NATIVE-ARITHMETIC pass (<see cref="IntrinsicSig.FlagsAsArithmetic"/>)
/// — asks the same member.</summary>
public enum ArgClass
{
    /// <summary>The function takes no argument (§15.x.2 prints none) — the row exists so the review can close it.</summary>
    None,

    /// <summary>"shall be of class numeric" — §2023:15.3 type 10 (Numeric).</summary>
    Numeric,

    /// <summary>"shall be an integer" — §2023:15.3 type 6 (Integer): class numeric plus the integer test
    /// (<see cref="IntrinsicArgumentRules.IntegerViolation"/>).</summary>
    Integer,

    /// <summary>"shall be of class alphabetic, alphanumeric, or national" — the CLASS-worded string rule.</summary>
    AlphabeticAlphanumericOrNational,

    /// <summary>"shall be of class alphanumeric or national" (class alphabetic left out); a CATEGORY-worded rule adds the
    /// <see cref="ArgPredicateKind.CharacterCategory"/> predicate on top.</summary>
    AlphanumericOrNational,

    /// <summary>CONCAT's set (§2023:15.18.3 AR1): class alphabetic, alphanumeric, boolean, numeric or national.</summary>
    Concat,

    /// <summary>"shall be of class boolean" (§2023:15.45.3 AR1).</summary>
    Boolean,

    /// <summary>The MAX/MIN family's NEGATIVE list (§2023:15.59.3 AR1 and siblings): any class but the excluded ones, the
    /// result type following the arguments.</summary>
    Polymorphic,

    /// <summary>A DECLARED position whose rule is not a class (BASECONVERT argument-1's USAGE, §2023:15.12.3 AR1): no class
    /// screen, the function's own binder arm owns it.</summary>
    Unscreened,

    /// <summary>"a data item of category numeric or numeric-edited" (§2023:15.43.3 AR1, §2023:15.58.3 AR1; SMALLEST-ALGEBRAIC's
    /// §2023:15.83.3 AR1 says "of category numeric") — the ALGEBRAIC family: a CATEGORY rule that
    /// <c>AlgebraicLimitBinder.BindAlgebraicFold</c> enforces in full, so there is no class screen; the operand is a numeric data
    /// item whose PICTURE alone the function reads (§2002:15.33.3 RV1), so it is no arithmetic operand and
    /// FLAG-NATIVE-ARITHMETIC never asks it.</summary>
    NumericDataItem,

    /// <summary>§2023:15.3 type 12, an ordering-name: a NAME the function's own binder resolves, never an operand.</summary>
    OrderingName,

    /// <summary>§2023:15.3 type 8, a locale-name: a NAME the function's own binder resolves, never an operand.</summary>
    LocaleName,
}

/// <summary>One argument POSITION's requirement — the §15.x.3 rule for that ordinal, with the clause it was read
/// from. <paramref name="Class"/> is the member <see cref="IntrinsicArgumentRules.Admissible"/> resolves.</summary>
/// <param name="NoZeroLengthClause">
/// The clause reference for "argument-N shall not be a zero-length literal" when this position carries that
/// rule, else null SIX §15 clauses state it — §2023:15.59.3 AR3 (MAX), §2023:15.63.3 AR3 (MIN), §2023:15.66.3
/// r3 (NATIONAL-OF), §2023:15.71.3 AR2 (ORD-MAX), §2023:15.72.3 AR2 (ORD-MIN) and §2023:15.85.3 AR4 (STANDARD-COMPARE, on
/// argument-1 AND argument-2) — and exactly ONE was enforced, hand-written inside <c>CheckRepertoireArgs</c> for
/// NATIONAL-OF alone. Declaring it HERE, beside the position's class rule, makes the seventh clause a one-line
/// table edit instead of a seventh copy of the check (<c>feedback_one_rule_one_place</c>, CLAUDE.md rule 5).
/// <para>
/// ⛔ IT IS A SEPARATE CLAUSE REFERENCE AND NOT A <c>bool</c>, because it is a DIFFERENT RULE NUMBER from the
/// position's class rule in every one of the six: MAX's class rule is §2023:15.59.3 <b>r1</b> and its zero-length
/// rule is <b>r3</b>. A boolean would have made the diagnostic cite r1 for an r3 violation — a citation that
/// passes <c>cite.py --check</c> (the text is real) while pointing at the wrong rule, which is the precise
/// failure mode CLAUDE.md rule 1 exists for.
/// </para>
/// <para>
/// ⚠ It rides the POSITION, not the function, because the clauses genuinely differ in reach: MAX/MIN/ORD-MAX/
/// ORD-MIN print <c>FUNCTION MAX ( { argument-1 } … )</c>, so "argument-1" IS the whole variadic list and the
/// prohibition covers every argument (it lands on the schema's <see cref="ArgSchema.Tail"/>); NATIONAL-OF's
/// argument-1 is one ordinal of two; STANDARD-COMPARE names two ordinals and not its third.
/// </para>
/// </param>
public readonly record struct ArgRule(ArgClass Class, string Clause, string? NoZeroLengthClause = null)
{
    /// <summary>The position's predicates BEYOND its class kind: each is a rule of a different
    /// SHAPE than "shall be of class X" that the §15.x.3 argument rules state and a class column structurally
    /// could not carry — a minimum or exact WIDTH in character positions, an operand-SHAPE restriction, the
    /// strongly-typed-group exclusion — each with the clause it was read from. Empty for the ordinary row.
    /// <see cref="NoZeroLengthClause"/> predates the list and stays as it is; a second boolean-with-clause
    /// would have been the second copy of the same idea, so the list is the general form and the older field
    /// the one instance that was already written down.</summary>
    public ArgPredicate[] Predicates { get; init; } = [];
}

/// <summary>The KINDS of per-position predicate a §15.x.3 argument rule states beyond the operand's class
/// (five predicate kinds are more than the class column can carry; four are
/// per-position and live here, the fifth is <see cref="CrossArgRule"/>).</summary>
public enum ArgPredicateKind
{
    /// <summary>"shall be at least N character positions in length" (§2023:15.57.3 AR1 / §2023:15.97.3 AR1 / §2023:15.78.3 AR1's
    /// second half). Decided only where the operand's width is STATIC (a literal, a fixed item, a literal-length
    /// reference modification); an operand whose width only the run knows is asked there, by the one run-time length test
    /// (<c>IntrinsicArguments.LengthViolation</c>).</summary>
    MinWidth,
    /// <summary>"shall be [exactly] N character position(s) in length" (§2023:15.70.3 AR1's "one character position",
    /// §2023:15.96.3 AR2's "a single character"). Same static-width discipline as <see cref="MinWidth"/>.</summary>
    ExactWidth,
    /// <summary>"data items or literals" (§2023:15.18.3 AR1) and "data item or literal" (§2023:15.12.3 AR1's argument-1) — the SHAPE
    /// half, which <see cref="IntegerDataItemOrLiteralOnly"/> shares for the integer positions. NARROWER than §2023:15.3 type 6:
    /// an arithmetic expression (a parenthesized item or literal included) is barred outright, whatever it
    /// evaluates to; a nested function-identifier is a
    /// data item (<see cref="IntrinsicArgumentRules.IsDataItem"/>) and its integer-ness is the class
    /// kind's test.</summary>
    DataItemOrLiteralOnly,
    /// <summary>"shall be an integer data item or integer literal" (§2023:15.37.3 AR3) and "numeric integer literals or data
    /// items" (§2023:15.12.3 AR1's bases): the shape half of <see cref="DataItemOrLiteralOnly"/>, and the FORM of the literal. An
    /// integer literal "is a fixed-point numeric literal that contains no decimal point" (§2023:8.3.3.3.2), so <c>2.0</c> is
    /// refused although its value is integral, the one half of "integer literal" the class kind's value test (§2023:15.3 type 6)
    /// cannot see. A literal whose value is not integral (<c>2.5</c>) or that is floating-point is the class kind's to refuse,
    /// so each violation is reported once.</summary>
    IntegerDataItemOrLiteralOnly,
    /// <summary>"shall be a data item" with no literal alternative (§2023:15.48.3 AR3: INTEGER-OF-FORMATTED-DATE's
    /// argument-2; §2023:15.96.3 AR1: TRIM's argument-1). The ONE question is <see cref="IntrinsicArgumentRules.IsDataItem"/>: a literal, a figurative
    /// constant, a boolean expression or an arithmetic expression is not one; a data reference, a counter register
    /// and a function-identifier (§2023:8.4.3.2.4 GR1: "a temporary data item") are.</summary>
    DataItemOnly,
    /// <summary>"nor shall it be a strongly-typed group item" (§2023:15.59.3 AR1 / §2023:15.63.3 AR1 / §2023:15.71.3 AR1 /
    /// §2023:15.72.3 AR1) — a group whose TYPE is STRONG (<c>StrongTypeModel.IsStrongGroup</c>); §2023:15.3 AR2 treats
    /// every OTHER strongly-typed group as an alphanumeric argument, which is why this cannot be a class.</summary>
    NotStrongGroup,
    /// <summary>"shall be of CATEGORY alphanumeric or national" (§2023:15.68.3 AR1 and, through §2023:15.94.3 AR1,
    /// TEST-NUMVAL-C; §2023:15.67.3 AR1 / §2023:15.69.3 AR1 say "an alphanumeric or national … data item", which §2023:8.5.2.1's
    /// closing sentence and §2023:8.5.2.3 GR4 / §2023:8.5.2.10 GR4 — "Such an item is referred to as an alphanumeric [a
    /// national] data item", each item listed being of that CATEGORY — read as the category) — the
    /// FINER axis under the position's class kind. Table 2 puts the edited categories
    /// (numeric-edited, alphanumeric-edited, national-edited) in class alphanumeric or national, so the class kind
    /// admits them; a CATEGORY-worded rule does not. Declared per POSITION beside the class kind, never as a
    /// second kind: the class set is the same for the category-worded and the class-worded rows (TEST-NUMVAL's
    /// "a data item of class alphanumeric or national", §2023:15.93.3 AR1), and only this predicate tells them apart.</summary>
    CharacterCategory,
}

/// <summary>One per-position predicate: its <see cref="Kind"/>, the clause it was read from, the width
/// operand for the width kinds, and <see cref="Since"/>, the first edition whose rule states it.</summary>
/// <param name="Since">⛔ THE EDITION THE PREDICATE'S WORDING STARTS IN. A function's argument rule can say
/// less in an earlier edition than the clause it was read from: §1989:A.2.31.3 AR1 asks of ORD's argument "class alphabetic or
/// alphanumeric", and the 1985 alphanumeric class holds the numeric edited and alphanumeric edited categories (§1985:IV.4.3.3),
/// where the 2002 text and §2023:15.70.3 AR1 say "category". The screen asks a predicate only at an edition at or after
/// <see cref="Since"/> (<c>IntrinsicCallTail.CheckArgumentClasses</c>), and <c>IntrinsicArgumentClassDriftTests</c> holds each
/// CharacterCategory row's edition to the 1989 module's own wording, so a row cannot carry the later wording backwards.
/// 85 for a predicate every edition that has the function states.</param>
public readonly record struct ArgPredicate(ArgPredicateKind Kind, string Clause, int N = 0, int Since = 85)
{
    public static ArgPredicate MinWidth(int n, string clause) => new(ArgPredicateKind.MinWidth, clause, n);
    public static ArgPredicate ExactWidth(int n, string clause) => new(ArgPredicateKind.ExactWidth, clause, n);
    public static ArgPredicate DataItemOrLiteralOnly(string clause) => new(ArgPredicateKind.DataItemOrLiteralOnly, clause);
    public static ArgPredicate IntegerDataItemOrLiteralOnly(string clause) => new(ArgPredicateKind.IntegerDataItemOrLiteralOnly, clause);
    public static ArgPredicate DataItemOnly(string clause) => new(ArgPredicateKind.DataItemOnly, clause);
    public static ArgPredicate NotStrongGroup(string clause) => new(ArgPredicateKind.NotStrongGroup, clause);
    public static ArgPredicate CharacterCategory(string clause, int since = 85) =>
        new(ArgPredicateKind.CharacterCategory, clause, Since: since);

    /// <summary>Does the rule of <paramref name="editionYear"/> (85, 2002, 2014, 2023) state this predicate?</summary>
    public bool AppliesAt(int editionYear) => new EditionWindow(Since).IsInForceAt(editionYear);

    /// <summary>A message's words where they follow whether the edition states this predicate: <paramref name="stated"/> from
    /// <see cref="Since"/> on, <paramref name="otherwise"/> before it.</summary>
    public string Words(EditionInfo edition, string stated, string otherwise) => edition.Cite(
        AppliesAt(85) ? stated : otherwise, stated, AppliesAt(2002) ? stated : otherwise, AppliesAt(2014) ? stated : otherwise);
}

/// <summary>A §15.x.3 rule about the argument list AS A WHOLE, which no per-position code can express.</summary>
/// <remarks>
/// ⛔ THIS EXISTS BECAUSE THE RULES DO, AND A PER-POSITION SCREEN WAS SILENTLY IGNORING THEM. §2023:15.59.3 AR2 and §2023:15.63.3 AR2
/// are not decoration: without them <c>FUNCTION MAX(1 "A")</c> is accepted, and every argument passes its own
/// position's check while the LIST is illegal.
/// </remarks>
public enum CrossArgRule
{
    /// <summary>No cross-argument constraint beyond the per-position kinds.</summary>
    None,

    /// <summary>§2023:15.59.3 AR2 / §2023:15.63.3 AR2 — "All arguments shall be of the same class with the exception that
    /// mixing of arguments of alphabetic and alphanumeric classes is allowed." (The exception is free here:
    /// <see cref="PicCategory"/> folds alphabetic into alphanumeric, so the two are one class in this model.)</summary>
    AllSameClass,

    /// <summary>§2023:15.37.3 AR2 / §2023:15.68.3 AR2 / §2023:15.48.3 AR3 / §2023:15.79.3 AR3 — the positions that share argument-1's
    /// declared kind shall agree in class with argument-1. Positions declared with a DIFFERENT kind (FIND-STRING's
    /// integer argument-3) are governed by their own rule and are not part of this one.</summary>
    MatchArgument1,
}

/// <summary>What a function's catalog row says of its arguments (<see cref="IntrinsicSig.Arguments"/>): the class screen its argument rules
/// give, or why they give none.</summary>
public closed record ArgumentRule
{
    /// <summary>The argument rule names a class for a position: the function's schema.</summary>
    public sealed record Screened(ArgSchema Schema) : ArgumentRule;

    /// <summary>The argument rule was read and is no class rule, for <paramref name="Reason"/>.</summary>
    public sealed record Unscreened(string Reason) : ArgumentRule;

    public static implicit operator ArgumentRule(ArgSchema schema) => new Screened(schema);
}

/// <summary>
/// A catalogued function's §15.x.3 ARGUMENT SCHEMA: what each POSITION requires, what a variadic tail requires,
/// and the cross-argument rule the clause carries.
/// </summary>
/// <remarks>
/// ⛔ ONE KIND PER FUNCTION CANNOT SCREEN SIX FUNCTIONS.
/// FIND-STRING and the four FORMATTED-* functions take MIXED argument classes — an
/// alphanumeric/national format string PLUS integer operands — so a single-kind row would have screened every
/// position by the first one's class and REJECTED LEGAL SOURCE.
/// <para>The uniform case is a one-liner (<see cref="Uniform"/>): a schema whose <see cref="Positions"/> is empty and whose
/// <see cref="Tail"/> carries the one kind.</para>
/// </remarks>
public sealed record ArgSchema(ArgRule[] Positions, ArgRule? Tail, CrossArgRule Cross, string CrossClause)
{
    /// <summary>The rule governing OPERAND <paramref name="operand"/> (0-based, counting the operands the function's binder
    /// hands the screen — a NAME position (<see cref="IsName"/>: STANDARD-COMPARE's ordering-name, a
    /// LOCALE function's locale-name) is consumed by that binder and is no operand), or null when the schema says nothing
    /// about it — a position past the declared ones with no variadic tail is UNSCREENED, never screened by the previous
    /// position's class.</summary>
    public ArgRule? At(int operand)
    {
        foreach (var rule in Positions)
        {
            if (IsName(rule.Class)) continue;
            if (operand-- == 0) return rule;
        }
        return Tail;
    }

    /// <summary>The rule governing WRITTEN argument <paramref name="written"/> (0-based, in the order §15.x.2 prints them, a
    /// name position included: §2023:15.85's Table 21 row numbers STANDARD-COMPARE's ordering-name argument-3) of a call that writes
    /// <paramref name="count"/> arguments, or null past the declared positions with no variadic tail. The parse-tree walks ask this.
    /// <para>Every name position is optional in its format (§2023:15.85.2 "[ ordering-name-1 ] [ argument-4 ]"), so in a call with fewer
    /// arguments than positions the argument written there can be the operand the format prints after the name, whose rule is answered.
    /// If the word is the name after all it denotes no data item, so an operand's rule asked of it says nothing false.</para></summary>
    public ArgRule? WrittenAt(int written, int count)
    {
        if (written >= Positions.Length) return Tail;
        bool nameOmitted = count < Positions.Length && written + 1 < Positions.Length && IsName(Positions[written].Class);
        return Positions[nameOmitted ? written + 1 : written];
    }

    /// <summary>The number the general format gives OPERAND <paramref name="operand"/> (0-based, as <see cref="At"/> counts), which a
    /// message names it by. A name position counts, written or not: STANDARD-COMPARE's format is "argument-1 argument-2
    /// [ ordering-name-1 ] [ argument-4 ]" (§2023:15.85.2), so its third operand is argument-4 always. An operand of the repeated tail
    /// is numbered on from the declared positions, by its place in the list.</summary>
    public int NumberOf(int operand)
    {
        for (int written = 0; written < Positions.Length; written++)
            if (!IsName(Positions[written].Class) && operand-- == 0) return written + 1;
        return Positions.Length + operand + 1;
    }

    /// <summary>⛔ THE ARGUMENT LIST A TABLE(ALL) WRITES, FOR EVERY POSITION RULE. "The effect is as if each table element associated
    /// with that subscript position were specified" (§2023:15.3), so an operand over a fixed number of elements stands at that many
    /// positions and moves each later operand along: the third element of <c>TRIM (V (ALL))</c> is an argument-2, as V (3) written out
    /// is. Each position is an operand index of <see cref="At"/>. The elements past the declared positions are under one rule, the
    /// tail's, and give one entry. An operand whose number of elements is a run-time value stands at one position, that of the
    /// element its reference must have; the run time asks the rest.</summary>
    public static IEnumerable<(BoundOperand Operand, int Position)> WrittenOut(ArgSchema? schema, IReadOnlyList<BoundOperand> args)
    {
        int declared = schema?.OperandCount ?? 0;
        long position = 0;
        foreach (var operand in args)
        {
            long end = position + (ElementsOf(operand) ?? 1);
            for (long at = position; at < end; at++)
            {
                yield return (operand, (int)at);
                if (at >= declared) break;
            }
            position = end;
        }
    }

    /// <summary>The number of arguments <paramref name="operand"/> stands for: the elements a table(ALL) refers to, null when their
    /// number is a run-time value (<see cref="TableAllPlace.StaticCount"/>); one for any other operand.</summary>
    public static long? ElementsOf(BoundOperand operand) =>
        operand is BoundFieldOperand { Place: TableAllPlace all } ? all.StaticCount : 1;

    /// <summary>The number of DECLARED operand positions — the declared positions that are no name.</summary>
    public int OperandCount
    {
        get
        {
            int n = 0;
            foreach (var rule in Positions)
                if (!IsName(rule.Class)) n++;
            return n;
        }
    }

    /// <summary>Does the general format end in an optional locale-name (§2023:15.3 type 8; the LOCALE functions)?</summary>
    public bool HasLocaleName => Positions is [.., { Class: ArgClass.LocaleName }];

    /// <summary>Is this the MAX/MIN family's shape — every argument of the polymorphic class, the result type following them?</summary>
    public bool IsPolymorphic => Positions.Length == 0 && Tail is { Class: ArgClass.Polymorphic };

    /// <summary>The positions <see cref="CrossArgRule.MatchArgument1"/> governs: those declaring the SAME kind as
    /// argument-1. Derived from the table rather than listed beside it, so a new row cannot forget to say which
    /// positions participate — and it is the honest reading, since "argument-2 shall be of the same class as
    /// argument-1" is only meaningful where both were declared in the same family.</summary>
    public IEnumerable<int> MatchedPositions(int argCount)
    {
        int declared = OperandCount;
        if (declared == 0) yield break;
        ArgClass first = At(0)!.Value.Class;
        for (int i = 0; i < declared; i++)
            if (At(i)!.Value.Class == first) yield return i;
        // ⛔ The variadic TAIL is governed too: §2023:15.87.3 AR2's class agreement covers EVERY
        // (argument-2, argument-3) pair — §2023:15.87.2 repeats the pair — but this enumerator stopped at the three
        // DECLARED positions, so from the second pair onward a national/alphanumeric mismatch bound clean.
        // Any MatchArgument1 schema whose tail kind matches position 0's is extended the same way.
        if (Tail is { } t && t.Class == first)
            for (int i = declared; i < argCount; i++)
                yield return i;
    }

    /// <summary>This schema with <paramref name="p"/> added to WRITTEN position <paramref name="position"/> (0-based) —
    /// the per-position predicate attach. A position the schema does not declare cannot carry a
    /// predicate: that is a table error, and it throws at static-initialization so the drift tests see it.</summary>
    public ArgSchema WithPredicate(int position, ArgPredicate p)
    {
        if (position >= Positions.Length)
            throw new InvalidOperationException($"IntrinsicCatalog: predicate {p.Kind} attached to undeclared position {position + 1}");
        var copy = (ArgRule[])Positions.Clone();
        copy[position] = copy[position] with { Predicates = [.. copy[position].Predicates, p] };
        return this with { Positions = copy };
    }

    /// <summary>This schema with the "argument-N shall not be a zero-length literal" rule attached to the given
    /// 0-based POSITIONS, citing <paramref name="clause"/> — the per-position twin of <see cref="Uniform"/>'s
    /// <c>noZeroLen</c> tail argument. §2023:15.85.3 AR4 names TWO ordinals of four and not the rest,
    /// which a tail cannot express and a constructor argument would have expressed only for position 0.</summary>
    public ArgSchema WithNoZeroLength(string clause, params int[] positions)
    {
        var copy = (ArgRule[])Positions.Clone();
        foreach (int position in positions)
        {
            if (position >= copy.Length)
                throw new InvalidOperationException(
                    $"IntrinsicCatalog: zero-length rule {clause} attached to undeclared position {position + 1}");
            copy[position] = copy[position] with { NoZeroLengthClause = clause };
        }
        return this with { Positions = copy };
    }

    /// <summary>This schema with <paramref name="p"/> added to the variadic TAIL (every position past the
    /// declared ones — for a Uniform row, every argument).</summary>
    public ArgSchema WithTailPredicate(ArgPredicate p)
    {
        if (Tail is not { } t)
            throw new InvalidOperationException($"IntrinsicCatalog: tail predicate {p.Kind} on a schema with no tail");
        return this with { Tail = t with { Predicates = [.. t.Predicates, p] } };
    }

    /// <summary>ONE class for every position — the shape most §15.x.3 argument rules actually have ("argument-1
    /// shall be of class numeric", with argument-1 repeating for a variadic list). Expressed as a variadic TAIL
    /// with no fixed positions, so every argument is held to the one rule.</summary>
    public static ArgSchema Uniform(ArgClass cls, string clause, CrossArgRule cross = CrossArgRule.None,
        string crossClause = "", string? noZeroLen = null) =>
        new([], new ArgRule(cls, clause, noZeroLen), cross, crossClause);

    /// <summary>Per-POSITION classes, in WRITTEN order, for a rule that constrains its ordinals differently — FIND-STRING's
    /// two string operands plus an integer, the FORMATTED-* family's format literal plus its numeric values, a NAME position
    /// (<see cref="ArgClass.OrderingName"/>, <see cref="ArgClass.LocaleName"/>) where the general format prints one.
    /// <paramref name="tail"/> is the class for positions past the declared ones (a variadic tail), or null for none — and
    /// NONE is the honest default: a position the clause does not describe is UNSCREENED, never screened by whatever the
    /// last declared position happened to be. A position whose rule is not a class rule (<see cref="ArgClass.Unscreened"/>,
    /// <see cref="ArgClass.NumericDataItem"/>) is declared all the same, so the positions after it keep their index and
    /// <c>IntrinsicArgumentClassDriftTests</c> can hold it to the bespoke screen that owns it.</summary>
    public static ArgSchema Schema(string clause, ArgClass[] classes, ArgClass? tail = null,
        CrossArgRule cross = CrossArgRule.None, string crossClause = "") =>
        new([.. classes.Select(c => new ArgRule(c, clause))],
            tail is { } t ? new ArgRule(t, clause) : null, cross, crossClause);

    /// <summary>
    /// The <see cref="ArgClass"/> members that are NOT operand classes at all — a §2023:15.3 argument TYPE that is a NAME,
    /// consumed by the function's own bespoke binder and never present in the operand list <c>CheckArgumentClasses</c>
    /// screens — each with the type it models and the binder that resolves it. <see cref="IsName"/> reads this table, so
    /// <see cref="At"/> counts operands past a name position by the same fact the drift test holds.
    /// </summary>
    /// <remarks>
    /// ⛔ THIS EXISTS SO A NEW NAME CLASS CANNOT BE A DEAD DECLARATION (the PB1 trap in its general form).
    /// §2023:15.3 enumerates fourteen argument types and four of them — Keyword (7), Locale-name (8), Ordering-name
    /// (12), Type declaration (14) — are not operands, so <see cref="IntrinsicArgumentRules.Admissible"/> can never have an arm for
    /// them: it answers "which CLASSES", and a name has none. <c>IntrinsicArgumentClassDriftTests</c> requires every
    /// member a schema uses to have either an <see cref="IntrinsicArgumentRules.Admissible"/> disposition or an entry HERE, and requires the
    /// named binder to exist.
    /// <para>⚠ It is keyed on the CLASS, not on the function: the locale increments (DESIGN-locale-facility §12
    /// T1/T4) add a locale-name position across four functions, and one row here covers all of them.</para>
    /// </remarks>
    public static IReadOnlyDictionary<ArgClass, string> NonOperandArgumentKinds { get; } =
        new Dictionary<ArgClass, string>
        {
            [ArgClass.OrderingName] = "§2023:15.3 argument type 12 (Ordering-name) — \"An ordering-name defined in the SPECIAL-NAMES "
                + "paragraph shall be specified\": a NAME, resolved by StandardCompareBinder.BindStandardCompare "
                + "through the symbol table (SymbolTable.Identify, NameClass.OrderingName; §2023:15.85.3 AR5; §2023:12.3.7.3 SR9 makes STANDARD-COMPARE its only "
                + "legal reference site). It never reaches the operand list, so no class screen applies to it",
            [ArgClass.LocaleName] = "§2023:15.3 argument type 8 (Locale-name) — \"A locale-name defined in the SPECIAL-NAMES paragraph shall "
                + "be specified\": a NAME, resolved by LocaleFunctionBinder.BindLocaleFunction through the symbol table "
                + "(SymbolTable.Identify, NameClass.Locale, from SpecialNamesBinder.ResolveLocaleName — the ONE undeclared-locale-name diagnostic, COBOL1664) "
                + "for LOCALE-COMPARE (§2023:15.51.3 r4), LOCALE-DATE (§2023:15.52.3 r3), LOCALE-TIME (§2023:15.53.3 r4) and "
                + "LOCALE-TIME-FROM-SECONDS (§2023:15.54.3 r2) — and by LocaleFunctionBinder.BindCaseFunctionWithLocale (the T5 case-function phrase) and NumvalCBinder.BindNumvalCFamily (the T6 NUMVAL-C/TEST-NUMVAL-C LOCALE keyword). It never reaches the "
                + "operand list, so no class screen applies to it",
        };

    /// <summary>Is <paramref name="cls"/> a NAME position (<see cref="NonOperandArgumentKinds"/>) — consumed by the function's
    /// own binder, never an operand?</summary>
    public static bool IsName(ArgClass cls) => NonOperandArgumentKinds.ContainsKey(cls);
}
