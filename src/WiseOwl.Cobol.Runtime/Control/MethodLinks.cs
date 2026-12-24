// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using System.Runtime.CompilerServices;

namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ THE METHODS OF OTHER MODULES THAT THE DEPLOYED ONES DO NOT HAVE (DESIGN-external-repository §15.4; ISO §2023:14.9.23.4 GR7b). A module calls each method of another
/// module through a link, a method of its own that does nothing else, so the CLR resolves the method there and not with the statements around it. This class asks the CLR, once a module, at
/// its first such call, whether it resolves what each link names; for a module whose links all resolve there is no instance of it, and a call is the link's. The question is the
/// CLR's own resolution of the metadata token in the link's code, so its answer is the one the call would have, in a process that compiles code and in one whose code was compiled before.</summary>
[GeneratedCodeCallable]
public sealed class MethodLinks
{
    /// <summary>What begins the name of the method that is link n, before n (<c>MethodLinkTable</c>).</summary>
    private const string LinkPrefix = "__Link";

    /// <summary>What begins the name of the method through which a SUPER that no base call can make reaches a method of a class (<c>NamingConvention.SuperTargetName</c>).</summary>
    private const string SuperTargetPrefix = "__SUPER_";

    /// <summary>A link whose method the CLR does not resolve: its method, the CLR's report, and what the link reads the factory object with, when it is of a factory method.</summary>
    private sealed record Unresolved(MethodInfo Link, string Fault, MethodBase? Factory);

    private readonly Dictionary<int, Unresolved> _links;

    private MethodLinks(Dictionary<int, Unresolved> links) => _links = links;

    /// <summary>The links of the generated type <paramref name="owner"/> that the CLR does not resolve, or null when it resolves all. An application whose code was linked with every module it names
    /// (<see cref="RuntimeFeatures.DynamicProbe"/> off, native AOT) has what each names.</summary>
    [GeneratedCodeCallable]
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the code read is the module's own, whose methods the annotation keeps (DESIGN-external-repository §15.5).")]
    public static MethodLinks? Missing([DynamicallyAccessedMembers(DynamicallyAccessedMemberTypes.NonPublicMethods)] Type owner)
    {
        if (!RuntimeFeatures.DynamicProbe || !RuntimeFeature.IsDynamicCodeSupported) return null;
        Dictionary<int, Unresolved>? links = null;
        foreach (var method in owner.GetMethods(BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.DeclaredOnly))
            if (method.Name.StartsWith(LinkPrefix, StringComparison.Ordinal) && int.TryParse(method.Name.AsSpan(LinkPrefix.Length), out int n) && Resolve(method) is { } unresolved)
                (links ??= []).Add(n, unresolved);
        return links is null ? null : new MethodLinks(links);
    }

    [RequiresUnreferencedCode("Resolves the methods that generated code names.")]
    private static Unresolved? Resolve(MethodInfo link)
    {
        MethodBase? factory = null;
        foreach (int token in Calls(link.GetMethodBody()?.GetILAsByteArray()))
        {
            try { factory = link.Module.ResolveMethod(token); }
            catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { return new Unresolved(link, CodeLoadFaults.FaultText(e), factory); }
        }
        return null;
    }

    /// <summary>The tokens of the methods that <paramref name="il"/> calls. The code is a link's: arguments loaded, the factory object read when the method is a factory's, the call, a return, and what a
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

    /// <summary>Whether the CLR does not find the method of link <paramref name="link"/> where the module's code names it.</summary>
    [GeneratedCodeCallable]
    public bool Lacks(int link) => _links.ContainsKey(link);

    /// <summary>Invoke the method that link <paramref name="link"/> names and the CLR does not find there: the method of that name and description that the class of the object has now,
    /// itself or by inheritance, for the search for a method begins in that class (ISO §2023:9.3.6; for SUPER in the superclass, §2023:8.4.3.8.4 GR3). With none the method is not found.</summary>
    /// <param name="link">The link.</param>
    /// <param name="owner">The class or interface, as a user reads it.</param>
    /// <param name="method">The method, as a user reads it.</param>
    /// <param name="name">The name of the .NET method.</param>
    /// <param name="subclass">For an INVOKE of SUPER, the type whose superclass is searched; null otherwise.</param>
    /// <param name="args">What the link is called with: the object first, unless it is a factory object, which the link reads itself.</param>
    [GeneratedCodeCallable]
    [UnconditionalSuppressMessage("Trimming", "IL2075", Justification = "Behind RuntimeFeatures.DynamicProbe; the class is of an untrimmed module deployed beside the application (DESIGN-external-repository §15.5).")]
    public object? Invoke(int link, string owner, string method, string name, Type? subclass, object?[] args)
    {
        var (caller, fault, factory) = _links[link];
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
            throw RunUnit.Current.Exceptions.OoMethodViolation(
                $"the deployed module of '{owner}' has no method '{method}' of the description this program was compiled with ({fault}; ISO §2023:14.9.23.4 GR7b)");
        return found.Invoke(target, BindingFlags.DoNotWrapExceptions, null, args, null);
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
