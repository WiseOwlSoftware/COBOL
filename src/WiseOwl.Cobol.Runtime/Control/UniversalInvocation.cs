// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// Whether a universal invocation binds one method of its name, and whether it then conforms (ISO §2023:14.9.23.4 GR7b and GR7c): the one
/// question each case of a class's <c>__CobolInvoke</c> switch and the standard class BASE's New and FactoryObject ask.
/// <para><b>The edition of the INVOKE decides.</b> A run unit may hold elements compiled for different editions, and each statement
/// follows the text it is written in, so the rule is the running element's (<see cref="ExceptionEngine.Edition"/>: the invoked method's frame is not
/// pushed yet, so it is the element that contains the INVOKE), whichever edition the object's class was compiled for.</para>
/// <list type="bullet">
/// <item>From COBOL-2014 the method is bound only when the invocation matches it (§2014:9.3.6, §2023:9.3.6): an equal number of parameters, where a trailing OPTIONAL one
/// may go unsupplied, a returning item on both sides or on neither, and <see cref="ActivationMatch.Matches"/> /
/// <see cref="ActivationMatch.ReturningMatches"/> of each pair. Otherwise the search goes on and ends in EC-OO-METHOD at
/// <see cref="CobolObject.__CobolInvoke"/>. A bound method then owes §2023:14.8.2 and §2023:14.8.3.</item>
/// <item>COBOL-2002 binds "a method with the method-name specified in the invocation" found in the class (§2002:9.3.5,
/// <see cref="DialectBehavior.MethodResolutionBySignatureMatch"/>), so what the match refuses is a violation of the §2002:14.7 conformance the bound method
/// owes (§2002:14.8.22.3 GR7c).</item>
/// </list>
/// <para>EC-OO-UNIVERSAL is set to exist "if checking for it is enabled in both the activated method and the activating runtime element"
/// (GR7c): the method's half is a property of its source, <c>enabledInMethod</c>, and the activator's
/// <see cref="CheckedCondition.OoUniversal"/>. Unchecked, no condition exists, and a crossing that does not conform still cannot proceed into
/// typed code, so the run unit stops with no exception-name.</para>
/// </summary>
[GeneratedCodeCallable]
public static class UniversalInvocation
{
    /// <summary>Why no universal invocation meets a method with a BY VALUE parameter.</summary>
    private const string ByValueFormal = "a formal parameter is specified BY VALUE and a universal invocation passes every argument by reference (ISO §2002:14.8.22.2 SR5a, SR6; §2002:14.8.22.3 GR7c)";

    /// <summary>The clauses the two editions' texts state GR7c in.</summary>
    private const string ByNameRule = " (ISO §2002:14.8.22.3 GR7c)", ByMatchRule = " (ISO §2023:14.9.23.4 GR7c)";

    /// <summary>Whether the invocation is one of an element compiled for COBOL-2002.</summary>
    internal static bool ByName => !DialectBehaviors.IsActive(DialectBehavior.MethodResolutionBySignatureMatch, RunUnit.Current.Exceptions.Edition);

    /// <summary>Whether the invocation binds the method described by <paramref name="formals"/> and <paramref name="returned"/>; false hands the search to
    /// the next method of the name. A bound method that the invocation does not conform to stops it here, before the method runs.</summary>
    /// <param name="receiver">The object the method is invoked on.</param>
    /// <param name="what">The INVOKE and method, for a message.</param>
    /// <param name="enabledInMethod">Checking for EC-OO-UNIVERSAL is enabled in the method.</param>
    /// <param name="args">The invocation's arguments, each BY REFERENCE (§2023:14.9.23.3 SR6).</param>
    /// <param name="returning">The invocation's receiving item, or null.</param>
    /// <param name="formals">The method's formal parameters.</param>
    /// <param name="returned">The method's returning item, or null.</param>
    [GeneratedCodeCallable]
    public static bool Binds(CobolObject receiver, string what, bool enabledInMethod, CobolInvokeArg[] args, CobolInvokeArg? returning,
        ActivationDescription[] formals, ActivationDescription? returned)
    {
        ArgumentNullException.ThrowIfNull(args);
        ArgumentNullException.ThrowIfNull(formals);
        // §2023:14.8.2.1, §2023:9.3.6 match rule 1: a formal parameter that is not supplied is OPTIONAL, and so is every one after it.
        int required = Array.FindLastIndex(formals, f => !f.Optional) + 1;
        bool count = args.Length >= required && args.Length <= formals.Length, returns = returning is null == returned is null, byName = ByName;
        if (!byName)
        {
            if (!count || !returns) return false;
            for (int i = 0; i < args.Length; i++)
                if (!ActivationMatch.Matches(args[i].Description, args[i].Value, formals[i], receiver)) return false;
            if (returned is not null && !ActivationMatch.ReturningMatches(returning!.Description, returned)) return false;
        }
        string? violation =
            !count ? "the invocation's number of arguments differs from the method's number of formal parameters "
                + $"({formals.Length}{(required == formals.Length ? "" : $", {required} without the trailing OPTIONAL ones")}) (ISO §2002:14.7.1)"
            : !returns ? "a returning item is specified for the invocation if and only if the method has one (ISO §2002:14.7.2)"
            : null;
        for (int i = 0; i < args.Length && violation is null; i++)
            violation = byName ? ArgumentConformance.NameBoundParameterViolation(args[i].Description, formals[i])
                : ArgumentConformance.ParameterViolation(args[i].Description, formals[i], ConformanceClauses.InForce);
        if (violation is null && returned is not null)
            violation = ReturningConformance.ReturningViolation(returning!.Description, returned, ConformanceClauses.InForce);
        if (violation is not null) Stop(enabledInMethod, $"{what}: {violation}{(byName ? ByNameRule : ByMatchRule)}");
        if (enabledInMethod && RunUnit.Current.Exceptions.IsChecked(CheckedCondition.OoUniversal) && ActiveClassViolation(args, returning, formals, returned) is { } why)
            throw new CobolFatalException("EC-OO-UNIVERSAL", $"{what}: {why}{ByMatchRule}");
        // GR7c bans the description, so an omitted argument's formal parameter is refused too: no activation of the method is made.
        if (returned is { AnyLength: true } || Array.Exists(formals, f => f.AnyLength))
            Stop(enabledInMethod, $"{what}: a formal parameter or the returning item is described with the ANY LENGTH clause, which a method invoked through a "
                + "universal object reference shall not have" + ByMatchRule);
        return true;
    }

    /// <summary>Whether an invocation that reaches a class with several members of its name binds one of them: <see cref="Binds"/> for a universal one, and for a typed one
    /// (<see cref="CobolObject.ResolvesApart"/>) the match alone, in the step the search is in (<see cref="ActivationMatch.Meets"/>). The conformance rules of §2023:14.9.23.3 SR5c govern
    /// a typed invocation and the method the compiler sees, and what the bound method's parameter receives is the record §2023:14.2.3 GR9 fills; an argument passed by reference shares
    /// its storage with the parameter, so one the storage cannot hold stops the invocation.</summary>
    /// <param name="receiver">The object the method is invoked on.</param>
    /// <param name="what">The INVOKE and method, for a message.</param>
    /// <param name="enabledInMethod">Checking for EC-OO-UNIVERSAL is enabled in the method.</param>
    /// <param name="args">The invocation's arguments, each BY REFERENCE for a universal invocation (§2023:14.9.23.3
    /// SR6).</param>
    /// <param name="returning">The invocation's receiving item, or null.</param>
    /// <param name="formals">The method's formal parameters.</param>
    /// <param name="returned">The method's returning item, or null.</param>
    /// <param name="capacities">What each formal parameter holds of a literal.</param>
    [GeneratedCodeCallable]
    public static bool BindsOneOfSeveral(CobolObject receiver, string what, bool enabledInMethod, CobolInvokeArg[] args, CobolInvokeArg? returning,
        ActivationDescription[] formals, ActivationDescription? returned, LiteralCapacity[] capacities)
    {
        ArgumentNullException.ThrowIfNull(args);
        ArgumentNullException.ThrowIfNull(formals);
        ArgumentNullException.ThrowIfNull(capacities);
        if (!CobolInvokeArg.AreTyped(args, returning))
        {
            if (!Array.Exists(formals, f => f.ByValue)) return Binds(receiver, what, enabledInMethod, args, returning, formals, returned);
            MatchesNone(enabledInMethod, $"{what}: {ByValueFormal}");
            return false;
        }
        int required = Array.FindLastIndex(formals, f => !f.Optional) + 1;
        if (args.Length < required || args.Length > formals.Length || returning is null != returned is null) return false;
        for (int i = 0; i < args.Length; i++)
            if (!(args[i].IsSent ? ActivationMatch.Meets(args[i], formals[i], capacities[i], receiver)
                : ActivationMatch.Matches(args[i].Description, args[i].Value, formals[i], receiver))) return false;
        if (returned is not null && !ActivationMatch.ReturningMatches(returning!.Description, returned)) return false;
        for (int i = 0; i < args.Length; i++)
            if (!args[i].IsSent && !args[i].Omitted && ArgumentConformance.ParameterViolation(args[i].Description, formals[i], ConformanceClauses.InForce) is { } violation)
                Stop(enabledInMethod: false, $"{what}: {violation}");
        return true;
    }

    /// <summary>A method no universal invocation can match, for the reason <paramref name="detail"/> states in COBOL-2002's terms: an invocation that binds by name
    /// stops, and any other goes on to the next method of the name.</summary>
    /// <param name="enabledInMethod">Checking for EC-OO-UNIVERSAL is enabled in the method.</param>
    /// <param name="detail">The reason, for the message.</param>
    [GeneratedCodeCallable]
    public static void MatchesNone(bool enabledInMethod, string detail)
    {
        if (ByName) Stop(enabledInMethod, detail);
    }

    /// <summary>An ACTIVE-CLASS item's CONFORMANCE for a universal invocation, asked before the bound method runs. A returning item so described is sent as a
    /// universal object reference (§2023:14.8.3.3 rule 2 b) 4.), so a receiving item described with a class, an interface or
    /// ACTIVE-CLASS does not conform, whichever class the returned object has; and an ACTIVE-CLASS formal parameter is handed its argument only by an
    /// invocation §2023:14.8.2.3.2 rule 4 names, which a universal one is not. Unchecked, nothing is set and the invocation proceeds: the match required an
    /// object of the class the method runs on, and the delivery narrows the returned one (<see cref="CobolObject.NarrowUniversal{T}"/>).</summary>
    private static string? ActiveClassViolation(CobolInvokeArg[] args, CobolInvokeArg? returning, ActivationDescription[] formals, ActivationDescription? returned)
    {
        if (returned is not null && ReturningConformance.ActiveClassReturningViolation(returning!.Description, returned) is { } sent) return sent;
        for (int i = 0; i < args.Length; i++)
            if (ArgumentConformance.ActiveClassFormalViolation(args[i].Description, formals[i]) is { } handed) return handed;
        return null;
    }

    [System.Diagnostics.CodeAnalysis.DoesNotReturn]
    private static void Stop(bool enabledInMethod, string detail) =>
        throw (enabledInMethod && RunUnit.Current.Exceptions.IsChecked(CheckedCondition.OoUniversal)
            ? new CobolFatalException("EC-OO-UNIVERSAL", detail) : new CobolImplementorFatalException(detail));
}
