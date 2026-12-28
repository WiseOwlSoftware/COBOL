// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using static WiseOwl.Cobol.Runtime.Values.Tables.CobolTable;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The intrinsic-function argument list (ISO §2023:15.3): the <c>table(… ALL …)</c> enumeration, the concatenation of written operands
/// and enumerations into the one array a <c>params</c> body receives, the single-evaluation binding and the empty-list rule. It
/// belongs to the intrinsics layer (values &lt;- exceptions &lt;- control &lt;- I/O, verbs and intrinsics), which
/// may use the value library; <see cref="Values.Tables.CobolTable"/> keeps only the subscript law and the whole-table walk it shares.
/// </summary>
[GeneratedCodeCallable]
public static class IntrinsicArguments
{
    /// <summary>
    /// The argument list a <c>table(… ALL …)</c> intrinsic argument stands for (ISO §2023:15.3, "When ALL is specified
    /// as a subscript, the effect is as if each table element associated with that subscript position were
    /// specified. The order … is from left to right, with the first … specification being the identifier with
    /// each subscript specified by the word ALL replaced by one, the next … the rightmost subscript specified by
    /// the word ALL incremented by one …"): a row-major enumeration over the ALL levels' ranges, outermost first.
    /// Each level's range is read when the level is entered, as a function of the outer indices: a fixed OCCURS
    /// count, an OCCURS DEPENDING table's current count, or a dynamic-capacity table's current capacity ("from 1 to
    /// the current capacity of the table"), which for a table nested inside another depends on the outer occurrence.
    /// <para>"The evaluation of an ALL subscript shall result in at least one argument, otherwise the result of the
    /// reference to the function-identifier is undefined." Wise Owl COBOL defines the undefined case as
    /// EC-ARGUMENT-FUNCTION (set when checking is on) and terminates the reference with that name either way, a
    /// zero-argument list is never handed to a body whose result over nothing is itself undefined.</para>
    /// <para><paramref name="lead"/>, when given, renders the first element enumerated in place of
    /// <paramref name="element"/>: the table(ALL) is then the function's leading argument, and its first implicit
    /// element is argument-1 (the enumeration order above), which a body such as PRESENT-VALUE screens against its
    /// argument-1 value domain on the element's exact carrier before it joins the binary64 list.
    /// Which element is first is known only here (an inner ALL level may range over nothing for the first outer
    /// occurrence) so the choice is made by the walk, not by the caller's subscripts.</para>
    /// </summary>
    /// <param name="counts">One function for each ALL subscript, the leftmost first. It gets the subscripts chosen so far
    /// and answers how many occurrences its level has.</param>
    /// <param name="element">Answers the argument the given subscripts select; they count from 1.</param>
    /// <param name="lead">Answers the first argument in place of <paramref name="element"/>, or null when the first is like
    /// the others.</param>
    [GeneratedCodeCallable]
    public static T[] AllArgs<T>(Func<long[], long>[] counts, Func<long[], T> element, Func<long[], T>? lead = null)
    {
        var list = new List<T>();
        EnumerateOccurrences(counts, idx => list.Add(list.Count == 0 && lead is not null ? lead(idx) : element(idx)));
        RequireOccurrences(list.Count);
        return list.ToArray();
    }

    /// <summary>"The evaluation of an ALL subscript shall result in at least one argument, otherwise the result of the reference to the
    /// function-identifier is undefined" (§2023:15.3 AR14), defined here as EC-ARGUMENT-FUNCTION (set when checking is on, fatal,
    /// USE-dispatchable) ending the reference either way - raised by the enumeration that ranged over nothing (<see cref="AllArgs{T}"/>)
    /// and by the held form of the argument (<c>BoundHoldTableAll</c>) when its copy found nothing, which is the same evaluation, at the
    /// argument's place in the list (§2023:8.4.3.2.4 GR2), before a later argument's activation.</summary>
    /// <param name="count">The number of arguments the ALL subscript gave.</param>
    [GeneratedCodeCallable]
    public static void RequireOccurrences(long count)
    {
        if (count != 0) return;
        throw EmptyArgumentList("a table(ALL) intrinsic argument ranged over no occurrences");
    }

    /// <summary>The one place a variadic intrinsic body asserts that its argument list is not empty (§2023:15.3 AR14), the invariant
    /// every statistical body silently depends on when it indexes <c>xs[0]</c> or divides by <c>xs.Length</c>. A function whose
    /// repeated argument stands after a required one (CONCAT, PRESENT-VALUE, SUBSTITUTE) asks it of the arguments after
    /// argument-1, <paramref name="n"/>: a table(ALL) that is the whole list and has one element in its range gives none
    /// (docs/conformance/3/D-ALL-SUBSCRIPT-ARGUMENTS.md).
    /// <para>The written lane is held by the arity gate (<c>IntrinsicBinder</c>, COBOL1504 at
    /// <c>MinArgs</c>); the table(ALL) lane's first argument is held by <see cref="AllArgs{T}"/>. The arity gate alone does not hold it:
    /// <c>TableAllPlace.StaticCount</c> is null for an OCCURS DEPENDING or DYNAMIC ALL level, so <c>FUNCTION VARIANCE(TBL(ALL))</c>
    /// passes it whatever the run-time count is. Every body therefore asserts it at its own entry, delegating
    /// bodies included, so every carrier (<c>double</c>, <c>CobolDec</c>, <c>Int128</c>) answers the empty case the one way, the raise, and none invents a value or
    /// indexes <c>xs[0]</c> past the end.</para></summary>
    internal static void RequireArguments(int n, string function)
    {
        if (n != 0) return;
        throw EmptyArgumentList($"FUNCTION {function} was evaluated over an EMPTY argument list");
    }

    /// <summary>The one raise of the §2023:15.3 AR14 empty-argument-list condition, read by <see cref="RequireOccurrences"/> and
    /// <see cref="RequireArguments"/>: the detail text, the edition arm of its citation (§1989:A.2.2 p5 for 1985) and
    /// EC-ARGUMENT-FUNCTION when checking is on (fatal, USE-dispatchable), else a stop that raises none.</summary>
    private static Exception EmptyArgumentList(string subject) =>
        RunUnit.Current.Exceptions.Arguments.ArgumentFunctionViolation(subject + " — the evaluation of an ALL subscript shall result in at least one argument ("
            + RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 p5", "ISO §2023:15.3") + ")");

    /// <summary>The one run-time test of an argument's LENGTH, for every function whose argument rule states one: exactly one character
    /// position (ORD, DISPLAY-OF, NATIONAL-OF, TRIM), at least one (UPPER-CASE, LOWER-CASE, REVERSE, CONVERT), eight (LOCALE-DATE) or six
    /// (LOCALE-TIME). The compile-time width predicates (<c>ArgPredicateKind.MinWidth</c>, <c>ArgPredicateKind.ExactWidth</c>) decide the
    /// operands whose width is static and leave the rest to the run: a reference modification of a computed length, an ANY LENGTH or
    /// DYNAMIC LENGTH item, an OCCURS DEPENDING group, a function's result. A length the rule does not admit is an incorrect value for
    /// that argument (§2002:15.2 p3, §2014:15.3 p5, §2023:15.3 AR14).
    /// <para>Null when <paramref name="value"/> has from <paramref name="minimum"/> to <paramref name="maximum"/> positions (a null
    /// maximum is no upper limit); otherwise the breach in words, the rule cited in the activation's edition
    /// (<paramref name="rule1985"/> null for a function COBOL-85 does not have). The caller hands it to the raise of its own substituted
    /// result (<see cref="ArgumentExceptions.ArgumentError(string)"/> or a text twin): the result's length differs by function
    /// (docs/conformance row DOC-A.1-90).</para></summary>
    internal static string? LengthViolation(string function, int argument, string value, int minimum, int? maximum, string? rule1985, string rule)
    {
        if (value.Length >= minimum && value.Length <= (maximum ?? int.MaxValue)) return null;
        string actual = value.Length == 0 ? "is of zero length" : $"is {Positions(value.Length)} in length";
        return $"FUNCTION {function} argument-{argument} {actual}, and shall be {(maximum is null ? "at least " : "")}{Positions(minimum)} in length "
            + $"({(rule1985 is null ? rule : RunUnit.Current.Exceptions.EditionRule(rule1985, rule))})";

        static string Positions(int n) => n == 1 ? "1 character position" : $"{n} character positions";
    }

    /// <summary>The intrinsic argument list assembled from written operands and <see cref="AllArgs{T}"/> enumerations,
    /// in source order: the one array a <c>params T[]</c> body receives.</summary>
    /// <param name="parts">The arguments, each written operand as an array of one element.</param>
    [GeneratedCodeCallable]
    public static T[] ArgConcat<T>(params T[][] parts)
    {
        int n = 0;
        foreach (var p in parts) n += p.Length;
        var all = new T[n];
        int at = 0;
        foreach (var p in parts) { Array.Copy(p, 0, all, at, p.Length); at += p.Length; }
        return all;
    }

    /// <summary>Bind an evaluated argument list to a name inside an expression (the C# analogue of <c>let</c>): the
    /// intrinsic renderers use it when a body needs the same enumerated list twice (MEAN's sum and its count, a
    /// leading positional argument and the tail) so a runtime table(ALL) enumeration is evaluated exactly once.</summary>
    /// <param name="value">The evaluated argument list.</param>
    /// <param name="body">What to compute from it.</param>
    [GeneratedCodeCallable]
    public static R With<T, R>(T value, Func<T, R> body) => body(value);
}
