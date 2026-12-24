// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using System.Runtime.CompilerServices;

namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ WHETHER THE MEMBER OF ANOTHER MODULE A STATEMENT NAMES IS THERE (DESIGN-external-repository §15.4). The CLR resolves every member a
/// .NET method names when it compiles that method, and a paragraph range is one .NET method, so a member that is gone would stop the program before its
/// first statement. Generated code therefore names each member of another module in a .NET method of its own, its link, and asks here,
/// once and when a statement first needs it, whether the CLR can compile the link. A statement whose link cannot be compiled names a method that is not
/// found: EC-OO-METHOD (ISO §2023:14.9.23.4 GR7b).</summary>
[GeneratedCodeCallable]
public static class MethodLink
{
    /// <summary>Compile the method <paramref name="link"/> of the generated type <paramref name="owner"/>. Null when the CLR resolved everything the method names, else
    /// what it reported. A process that compiles no code (native AOT) was linked with every member it names, so the answer there is null.</summary>
    [GeneratedCodeCallable]
    public static string? Fault([DynamicallyAccessedMembers(DynamicallyAccessedMemberTypes.NonPublicMethods)] Type owner, string link)
    {
        if (!RuntimeFeature.IsDynamicCodeCompiled) return null;
        var method = owner.GetMethod(link, BindingFlags.Static | BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.DeclaredOnly)
            ?? throw new InvalidOperationException($"the generated type {owner} has no link '{link}'");
        try
        {
            RuntimeHelpers.PrepareMethod(method.MethodHandle);
            return null;
        }
        catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { return CodeLoadFaults.FaultText(e); }
    }

    /// <summary>The stop of a statement that names the method <paramref name="method"/> of <paramref name="owner"/>, which <paramref name="fault"/> says is not
    /// there: EC-OO-METHOD when checking for it is enabled, else the abnormal termination of the run unit (<see cref="ExceptionEngine.OoMethodViolation"/>).</summary>
    [GeneratedCodeCallable]
    public static Exception NotFound(string owner, string method, string fault) => RunUnit.Current.Exceptions.OoMethodViolation(
        $"the deployed module of '{owner}' has no method '{method}' of the description this program was compiled with ({fault}; ISO §2023:14.9.23.4 GR7b)");
}
