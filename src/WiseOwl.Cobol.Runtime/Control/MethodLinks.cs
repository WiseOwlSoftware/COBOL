// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The methods of other modules that the deployed ones do not have (ISO §2023:14.9.23.4 GR7b). A module calls each method of another
/// module through a link, a method of its own that does nothing else, so the CLR resolves the method there, when the link is first called, and not with the statements around it. When the CLR reports that it does
/// not find what code names, the filter of the call asks this class whether it is the link that names it. A complete deployment asks nothing.</summary>
[GeneratedCodeCallable]
public static class MethodLinks
{
    /// <summary>What begins the name of the method that is link n, before n (<c>MethodLinkTable</c>).</summary>
    private const string LinkPrefix = "__Link";

    /// <summary>What begins the name of the method through which a SUPER that no base call can make reaches a method of a class (<c>NamingConvention.SuperTargetName</c>).</summary>
    private const string SuperTargetPrefix = "__SUPER_";

    /// <summary>Whether <paramref name="report"/>, which the call of link <paramref name="link"/> of the generated type <paramref name="owner"/> ended with, is the CLR's report that it does not resolve
    /// the method the link names. Then nothing of the invocation has been executed. The question is the CLR's own resolution of the metadata tokens in the link's code: a report from inside the method
    /// that was called is of other code, and the link resolves.</summary>
    /// <param name="owner">The generated type that has the link.</param>
    /// <param name="link">The number of the link in that type.</param>
    /// <param name="report">The exception the call ended with.</param>
    [GeneratedCodeCallable]
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the code read is the module's own, whose methods the annotation keeps.")]
    public static bool Lacks([DynamicallyAccessedMembers(DynamicallyAccessedMemberTypes.NonPublicMethods)] Type owner, int link, Exception report) =>
        RuntimeFeatures.DynamicProbe && (report is AnotherClassException || CodeLoadFaults.IsAnotherVersion(report) && Resolve(LinkOf(owner, link)).Fault is not null);

    /// <summary>The object a link calls its method of, as the class or interface <typeparamref name="T"/> that has the method. The class of the object may have been compiled again without that superclass
    /// or interface. Then nothing of the invocation has been executed, and the method is searched for as one that the link's module lacks (<see cref="Lacks"/>, <see cref="Invoke"/>).</summary>
    /// <param name="reference">The object; null stays null.</param>
    [GeneratedCodeCallable]
    public static T Receiver<T>(object? reference) where T : class => reference is null ? null! : reference as T ?? throw new AnotherClassException();

    /// <summary>What <see cref="Receiver{T}"/> ends a link with. The filter of the link's own call catches it.</summary>
    private sealed class AnotherClassException : Exception;

    private static MethodInfo LinkOf([DynamicallyAccessedMembers(DynamicallyAccessedMemberTypes.NonPublicMethods)] Type owner, int link) =>
        owner.GetMethod(LinkPrefix + link, BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.DeclaredOnly)!;

    /// <summary>The CLR's report for the methods that <paramref name="link"/> names, or null when it resolves them, and what the link reads the factory object with, the one static method it
    /// calls beside this class's own, when it is of a factory method.</summary>
    [RequiresUnreferencedCode("Resolves the methods that generated code names.")]
    private static (string? Fault, MethodBase? Factory) Resolve(MethodInfo link)
    {
        MethodBase? factory = null;
        foreach (int token in Calls(link.GetMethodBody()?.GetILAsByteArray()))
        {
            try { if (link.Module.ResolveMethod(token) is { IsStatic: true } method && method.DeclaringType != typeof(MethodLinks)) factory = method; }
            catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { return (CodeLoadFaults.FaultText(e), factory); }
        }
        return (null, factory);
    }

    /// <summary>The tokens of the methods that <paramref name="il"/> calls. The code is a link's: arguments loaded, the factory object read when the method is a factory's, the object asked (<see cref="Receiver{T}"/>), the call, a return, and what a
    /// compiler adds to that when it does not optimize. Nothing after any other instruction is read, and a link that is not read is called as it is.</summary>
    private static List<int> Calls(byte[]? il)
    {
        var tokens = new List<int>(2);
        for (int at = 0; il is not null && at < il.Length;)
            switch (il[at])
            {
                case 0x28 or 0x6F when at + 5 <= il.Length:   // call, callvirt
                    tokens.Add(BinaryPrimitives.ReadInt32LittleEndian(il.AsSpan(at + 1)));
                    at += 5;
                    break;
                case <= 0x0D or 0x2A: at++; break;                   // nop, ldarg.n, ldloc.n, stloc.n, ret
                case 0x0E or 0x11 or 0x13 or 0x2B: at += 2; break;   // ldarg.s, ldloc.s, stloc.s, br.s
                case 0xFE when at + 1 < il.Length && il[at + 1] == 0x09: at += 4; break;   // ldarg
                default: return tokens;
            }
        return tokens;
    }

    /// <summary>Invoke the method that link <paramref name="link"/> names and the CLR does not find there: the method of that name and description that the class of the object has now,
    /// itself or by inheritance, for the search for a method begins in that class (ISO §2023:9.3.6; for SUPER in the superclass, §2023:8.4.3.8.4 GR3). With none the method is not found.</summary>
    /// <param name="links">The generated type that has the link.</param>
    /// <param name="link">The link.</param>
    /// <param name="owner">The class or interface, as a user reads it.</param>
    /// <param name="method">The method, as a user reads it.</param>
    /// <param name="name">The name of the .NET method.</param>
    /// <param name="subclass">For an INVOKE of SUPER, the type whose superclass is searched; null otherwise.</param>
    /// <param name="args">What the link is called with: the object first, unless it is a factory object, which the link reads itself.</param>
    [GeneratedCodeCallable]
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; as Lacks.")]
    [UnconditionalSuppressMessage("Trimming", "IL2075", Justification = "Behind RuntimeFeatures.DynamicProbe; the class is of an untrimmed module deployed beside the application.")]
    public static object? Invoke([DynamicallyAccessedMembers(DynamicallyAccessedMemberTypes.NonPublicMethods)] Type links, int link, string owner, string method, string name, Type? subclass, object?[] args)
    {
        var caller = LinkOf(links, link);
        var (fault, factory) = Resolve(caller);
        MethodInfo? found = null;
        object? target = null;
        try
        {
            Type[] operands = [.. caller.GetParameters().Select(p => p.ParameterType)];
            if (factory is not null) target = factory.Invoke(null, BindingFlags.DoNotWrapExceptions, null, null, null);
            else if (args.Length > 0) (target, args, operands) = (args[0], args[1..], operands[1..]);
            if (target is not null)
                found = subclass is null ? target.GetType().GetMethod(name, operands) : InSuperclass(subclass, name, operands);
        }
        catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { fault = CodeLoadFaults.FaultText(e); }
        if (found is null || found.IsStatic || found.ReturnType != caller.ReturnType)
            throw RunUnit.Current.Exceptions.Violation(CheckedCondition.OoMethod, fault is null
                ? $"the class of the object does not inherit from or implement '{owner}', as it did when this program was compiled, and has no method '{method}' of its own (ISO §2023:14.9.23.4 GR7b)"
                : $"the deployed module of '{owner}' has no method '{method}' of the description this program was compiled with ({fault}; ISO §2023:14.9.23.4 GR7b)");
        return found.Invoke(target, BindingFlags.DoNotWrapExceptions, null, args, null);
    }

    /// <summary>What a method of a generated interface throws when it answers itself: the class of <paramref name="receiver"/> has no method of that name and description, which its compiler saw, so the
    /// module of that class or of a superclass is another now, or is not deployed (ISO §2023:14.9.23.4 GR7b). The CLR loads no class that leaves a method of its interfaces without one, and with this one
    /// the class is loaded and only the invocation of the method that is gone fails.</summary>
    /// <param name="receiver">The object.</param>
    /// <param name="owner">The class or interface that states the method, as a user reads it.</param>
    /// <param name="method">The method, as a user reads it.</param>
    [GeneratedCodeCallable]
    public static Exception NotInClass(object receiver, string owner, string method)
    {
        for (var type = receiver.GetType(); type is not null; type = type.BaseType)
            if (ModuleStandIns.IdOf(type.Assembly) is { } standIn) return RunUnit.Current.Programs.ModuleNotAvailable(standIn);
        return RunUnit.Current.Exceptions.Violation(CheckedCondition.OoMethod,
            $"the class of the object has no method '{method}' of the description that '{owner}' states (ISO §2023:14.9.23.4 GR7b)");
    }

    /// <summary>The SUPER target of the method <paramref name="name"/> in the nearest superclass of <paramref name="subclass"/> that defines one: a virtual method cannot be called of a superclass by
    /// reflection, and each class whose module other modules compile against has these beside its methods. The target's name is the prefix, the length of the class's name, that name and the method's.</summary>
    [UnconditionalSuppressMessage("Trimming", "IL2070", Justification = "As Invoke.")]
    [UnconditionalSuppressMessage("Trimming", "IL2075", Justification = "As Invoke.")]
    private static MethodInfo? InSuperclass(Type subclass, string name, Type[] operands)
    {
        for (var type = subclass.BaseType; type is not null; type = type.BaseType)
            foreach (var candidate in type.GetMethods(BindingFlags.Instance | BindingFlags.Public | BindingFlags.DeclaredOnly))
                if (candidate.Name.StartsWith(SuperTargetPrefix, StringComparison.Ordinal)
                    && candidate.Name.IndexOf('_', SuperTargetPrefix.Length) is var end and > 0
                    && int.TryParse(candidate.Name.AsSpan(SuperTargetPrefix.Length, end - SuperTargetPrefix.Length), out int length)
                    && end + 1 + length is var rest && rest < candidate.Name.Length && candidate.Name.AsSpan(rest) is var tail && tail[0] == '_' && tail[1..].SequenceEqual(name)
                    && candidate.GetParameters().Select(p => p.ParameterType).SequenceEqual(operands))
                    return candidate;
        return null;
    }
}
