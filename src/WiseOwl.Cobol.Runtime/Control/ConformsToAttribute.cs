// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The type that an object reference typed by the class interface this is on stands for: the object type or the factory type of its class, whose superclasses and interfaces are the class's own.
/// A class interface extends no other (each class lists every interface its objects are of), so it states this itself.</summary>
[AttributeUsage(AttributeTargets.Interface, Inherited = false)]
public abstract class ConformsToAttribute : Attribute
{
    private protected ConformsToAttribute() { }

    /// <summary>The object type or factory type.</summary>
    private protected abstract Type To { get; }

    private static readonly ConcurrentDictionary<Type, Type> s_stated = new();

    /// <summary>Whether a class or interface that <paramref name="described"/>, the type of an object reference, stands for is, inherits from or implements <paramref name="to"/>. The answer is the
    /// descriptions', whatever the reference holds.</summary>
    internal static bool Conforms(Type described, Type to) =>
        to.IsAssignableFrom(described) || described.IsInterface && to.IsAssignableFrom(s_stated.GetOrAdd(described, StatedBy));

    /// <summary>What <paramref name="type"/> states, or itself. A module compiled again may lack the class: then nothing is known to be stated.</summary>
    private static Type StatedBy(Type type)
    {
        try { return type.GetCustomAttributes(typeof(ConformsToAttribute), inherit: false) is [ConformsToAttribute stated] ? stated.To : type; }
        catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { return type; }
    }
}

/// <summary><see cref="ConformsToAttribute"/> for the type <typeparamref name="T"/>.</summary>
/// <typeparam name="T">The object type or factory type of the class.</typeparam>
[GeneratedCodeCallable]
public sealed class ConformsToAttribute<T> : ConformsToAttribute where T : class
{
    /// <summary>The generated code's statement.</summary>
    [GeneratedCodeCallable]
    public ConformsToAttribute() { }

    private protected override Type To => typeof(T);
}
