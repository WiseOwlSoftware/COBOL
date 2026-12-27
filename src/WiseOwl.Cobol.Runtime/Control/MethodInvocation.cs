// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// What a typed invocation tells the object it runs on, so that the object's class resolves the method (§2023:9.3.6, §2014:9.3.6: "it is the class of
/// the actual object referenced at runtime that is used in resolving a method invocation to a particular method implementation").
/// A class with several methods of one name and different method resolution signatures presents them under one CLR member, which asks
/// <see cref="Select"/> which of them the invocation binds; every other class's member runs its one method. The class may be compiled after the
/// invocation, so the invocation states how it meets every method such a class can have, not which method to run.
/// <para>Two methods of one name in a lineage conform to each other (§2023:11.7.3 SR9, §2023:9.3.8.2.3), so their signatures can
/// differ in two ways only. A parameter is an alphanumeric group in one and an elementary <c>PIC X(n)</c> item of its length in the
/// other ("considered to be equivalent to an elementary alphanumeric data item of the same length"), and
/// <paramref name="elementary"/> and <paramref name="group"/> say how each argument meets either. A returning item differs so too, or is an object
/// reference of a subclass or an implementing class in one, and <paramref name="returning"/> describes the invocation's.</para>
/// </summary>
/// <param name="elementary">How each argument meets its parameter when that is an elementary item (<see cref="NoMatch"/>,
/// <see cref="Match"/>, <see cref="Exact"/>), one character per parameter; the parameter's own answer where its kind cannot differ.</param>
/// <param name="group">The same when the parameter is an alphanumeric group.</param>
/// <param name="returning">The description of the invocation's returning item when the methods of the name can describe theirs differently, else null.</param>
/// <param name="noMatch">Why the method the compiler sees does not match, when another class's method may; null when it matches.</param>
[GeneratedCodeCallable]
[method: GeneratedCodeCallable]
public sealed class MethodInvocation(string elementary, string group, ActivationDescription? returning, string? noMatch)
{
    /// <summary>The argument does not match the parameter (§2023:9.3.6 match rules 3 to 5).</summary>
    public const char NoMatch = '0';

    /// <summary>The argument matches, and not exactly.</summary>
    public const char Match = '1';

    /// <summary>The argument matches exactly.</summary>
    public const char Exact = '2';

    /// <summary>The parameter is an elementary alphanumeric item.</summary>
    public const char ElementaryKind = 'E';

    /// <summary>The parameter is an alphanumeric group.</summary>
    public const char GroupKind = 'G';

    /// <summary>The parameter has one kind in every method of the name.</summary>
    public const char OnlyKind = '-';

    private readonly string _elementary = elementary, _group = group;
    private readonly ActivationDescription? _returning = returning;
    private readonly string? _noMatch = noMatch;

    /// <summary>The kinds of the parameters of the method the invocation bound, once <see cref="Select"/> has answered, for the values of its
    /// <see cref="Content"/> arguments; null before, and always null in an invocation that has none (<see cref="ForOneCall"/>), which every call shares.</summary>
    private string? _bound;
    private bool _records;

    /// <summary>A copy of this invocation for one call that has a <see cref="Content"/> argument.</summary>
    [GeneratedCodeCallable]
    public MethodInvocation ForOneCall() => new(_elementary, _group, _returning, _noMatch) { _records = true };

    /// <summary>This invocation when its <paramref name="parameter"/>-th argument, a reference-modified item whose length is a run-time value, has the
    /// <paramref name="matching"/> positions at which it matches an elementary parameter (§2023:9.3.6 match rule 3 e)); else one whose argument matches none.</summary>
    /// <param name="parameter">The 0-based position of the argument.</param>
    /// <param name="positions">The evaluated length of the argument, in positions.</param>
    /// <param name="matching">The length the parameter has, in positions.</param>
    [GeneratedCodeCallable]
    public MethodInvocation ForSlice(int parameter, int positions, int matching) => positions == matching ? this
        : new(string.Concat(_elementary.AsSpan(0, parameter), [NoMatch], _elementary.AsSpan(parameter + 1)), _group, _returning,
            _noMatch ?? ActivationMatch.SliceDifference(positions, matching)) { _records = _records };

    /// <summary>The carrier of a BY CONTENT argument whose value the kind of the parameter decides (§2023:14.2.3 GR9: the record the activating element
    /// allocates is the activated method's parameter's): <paramref name="other"/> when the bound method's <paramref name="parameter"/>-th
    /// parameter is of the kind <paramref name="otherKind"/>, else <paramref name="described"/>.</summary>
    /// <param name="parameter">The 0-based position of the argument.</param>
    /// <param name="described">The value for a parameter described as the compiler saw it.</param>
    /// <param name="otherKind">The other kind of parameter, as <see cref="Select"/> codes it.</param>
    /// <param name="other">The value for that kind.</param>
    [GeneratedCodeCallable]
    public ManagedPointer<string> Content(int parameter, string described, char otherKind, string other)
    {
        string? value = null;
        return ManagedPointer<string>.OverField(() => value ??= _bound is { } kinds && kinds[parameter] == otherKind ? other : described, v => value = v);
    }

    /// <summary>The method of the name that <paramref name="invocation"/> binds (§2023:9.3.6 steps 1 to 6): the position, in the order the classes are
    /// inspected, of the first of the <paramref name="candidates"/> methods that is an exact match, else of the first that matches; EC-OO-METHOD
    /// when none does. <paramref name="kinds"/> holds the kind of each parameter of each method, one method after another, and
    /// <paramref name="returning"/> the description of each method's returning item when the methods can describe it differently: it has to match (rules 6 and 7) and
    /// makes no match exact, because "a method invocation is considered to match exactly if all parameters match exactly". The compiler asks
    /// the same steps of the described class (<c>MethodRoster.Resolve</c>). An invocation that states nothing (COBOL-2002 binds by
    /// name, §2002:9.3.5, and so does a .NET caller) binds the first.</summary>
    /// <param name="invocation">What the invocation told the object; null for one that binds the first candidate.</param>
    /// <param name="method">The method-name, for the message.</param>
    /// <param name="kinds">The kind of every parameter, one character each.</param>
    /// <param name="candidates">How many methods have the name.</param>
    /// <param name="returning">The returning item of each candidate, or null when they are described alike.</param>
    [GeneratedCodeCallable]
    public static int Select(MethodInvocation? invocation, string method, string kinds, int candidates, ActivationDescription[]? returning)
    {
        if (invocation is null) return 0;
        int parameters = kinds.Length / candidates, bound = -1;
        // One method's returning item conforms to the one the compiler matched (§2023:9.3.8.2.3 rule 5), so it is asked only of a choice, or when that one did not match.
        var receiving = candidates > 1 || invocation._noMatch is not null ? invocation._returning : null;
        for (int m = 0; m < candidates; m++)
        {
            char met = returning is not null && receiving is not null && !ActivationMatch.ReturningMatches(receiving, returning[m]) ? NoMatch : Exact;
            for (int i = 0; i < parameters && met != NoMatch; i++)
            {
                char argument = (kinds[m * parameters + i] is GroupKind ? invocation._group : invocation._elementary)[i];
                if (argument < met) met = argument;
            }
            if (met == Exact)
            {
                bound = m;
                break;
            }
            if (met == Match && bound < 0) bound = m;
        }
        if (bound < 0) ActivationMatch.NoMatchingMethod(method, invocation._noMatch ?? "an argument or the returning item matches no method of the name the object has");
        else if (invocation._records) invocation._bound = kinds.Substring(bound * parameters, parameters);
        return bound;
    }
}
