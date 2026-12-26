// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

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
    /// [ ordering-name-1 ] [ argument-4 ]" (§2023:15.85.2), so its third operand is argument-4 always. An argument the format repeats
    /// (<see cref="Repeated"/>) has one number however often it is written, so from its second occurrence on the occurrence is named
    /// with it: the third operand of TRIM is <c>2 (occurrence 2)</c> (§2023:15.96.2).</summary>
    public string NumberOf(int operand)
    {
        for (int written = 0; written < Positions.Length; written++)
            if (!IsName(Positions[written].Class) && operand-- == 0) return Numbered(written + 1);
        return Numbered(Positions.Length + operand + 1);
    }

    private string Numbered(int place)
    {
        if (Repeated is not { } group || place < group.First + group.Count)
            return place.ToString(System.Globalization.CultureInfo.InvariantCulture);
        int past = place - group.First;
        return string.Create(System.Globalization.CultureInfo.InvariantCulture, $"{group.First + past % group.Count} (occurrence {past / group.Count + 1})");
    }

    /// <summary>The arguments the general format prints under an ellipsis: the number of the first and how many repeat together
    /// (<c>{ argument-1 } …</c> of §2023:15.59.2 is (1, 1); the argument-2 argument-3 pair of §2023:15.87.2 is (2, 2)). Null for a format
    /// that repeats none. Every function of unbounded arity states it (<c>IntrinsicCatalog</c> refuses a row that does not).</summary>
    public (int First, int Count)? Repeated { get; private init; }

    /// <summary>This schema for a general format that repeats <paramref name="count"/> argument(s) from argument
    /// <paramref name="first"/> on (<see cref="Repeated"/>).</summary>
    public ArgSchema Repeating(int first, int count = 1) => this with { Repeated = (first, count) };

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
