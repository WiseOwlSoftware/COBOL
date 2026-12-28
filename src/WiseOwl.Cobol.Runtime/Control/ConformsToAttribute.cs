// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>What an object reference typed by the generated interface this is on also conforms to. A generated interface extends no other (each class lists every interface its objects are of), so the interface
/// itself states it: an INTERFACE-ID's each interface that its INHERITS clause names (ISO §2023:9.3.10), and a class interface the object type or factory type of its class, whose superclasses and
/// interfaces are the class's own.</summary>
[AttributeUsage(AttributeTargets.Interface, Inherited = false, AllowMultiple = true)]
public abstract class ConformsToAttribute : Attribute
{
    private protected ConformsToAttribute() { }

    /// <summary>The class or interface.</summary>
    private protected abstract Type To { get; }

    private static readonly ConcurrentDictionary<(Type Described, Type To), bool> s_answers = new();

    /// <summary>Whether a class or interface that <paramref name="described"/>, the type of an object reference, stands for is, inherits from or implements <paramref name="to"/>. The answer is the
    /// descriptions', whatever the reference holds, and is found once.</summary>
    internal static bool Conforms(Type described, Type to) =>
        to.IsAssignableFrom(described) || described.IsInterface && s_answers.GetOrAdd((described, to), static pair => Reaches(pair.Described, pair.To));

    private static bool Reaches(Type described, Type to)
    {
        var met = new HashSet<Type> { described };
        var open = new Queue<Type>(met);
        while (open.TryDequeue(out var at))
        {
            if (to.IsAssignableFrom(at)) return true;
            if (at.IsInterface)
                foreach (var next in StatedBy(at))
                    if (met.Add(next)) open.Enqueue(next);
        }
        return false;
    }

    /// <summary>What <paramref name="type"/> states. A module compiled again may lack a class or interface that another one names (§2023:9.3.10): then nothing is known to be stated.</summary>
    private static IEnumerable<Type> StatedBy(Type type)
    {
        try { return [.. type.GetCustomAttributes(typeof(ConformsToAttribute), inherit: false).Select(a => ((ConformsToAttribute)a).To)]; }
        catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { return []; }
    }
}

/// <summary><see cref="ConformsToAttribute"/> for the class or interface <typeparamref name="T"/>.</summary>
/// <typeparam name="T">The class or interface.</typeparam>
[GeneratedCodeCallable]
public sealed class ConformsToAttribute<T> : ConformsToAttribute where T : class
{
    /// <summary>The generated code's statement.</summary>
    [GeneratedCodeCallable]
    public ConformsToAttribute() { }

    private protected override Type To => typeof(T);
}
