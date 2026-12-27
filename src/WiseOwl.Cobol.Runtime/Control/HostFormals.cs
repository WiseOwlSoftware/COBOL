// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Numerics;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The <c>ref</c> parameters of a .NET host entry that can refer to one variable: those whose .NET type another one has too. A host entry declares them once and asks each call's
/// <see cref="Variables"/>.
/// <para>Two formals of one description that are given one variable share one storage, so <c>Call(ref a, ref a)</c> is the host's <c>CALL … USING A A</c> (ISO §2023:14.2.3 GR8: the activated
/// element "operates as if the formal parameter occupies the same storage area as the argument"). One storage cannot be two different descriptions, so such a variable is refused before
/// anything is landed or activated.</para>
/// <para>A parameter list has no limit of length, so the variables are found by their addresses in one pass, never by a test of each pair.</para>
/// </summary>
/// <param name="types">For each parameter, a number that parameters of one .NET type share.</param>
/// <param name="descriptions">For each parameter, a number that formals of one description share.</param>
/// <param name="names">The parameters' names, for the exception.</param>
[GeneratedCodeCallable]
[EditorBrowsable(EditorBrowsableState.Never)]
[method: GeneratedCodeCallable]
public sealed class HostFormals(int[] types, int[] descriptions, string[] names)
{
    /// <summary>The variables of one call, or null when a garbage collection ran while their addresses were read: the entry then reads them again.</summary>
    /// <param name="collections"><see cref="HostLanding.Collections"/> before the first address was read.</param>
    /// <param name="addresses">Each parameter's <see cref="HostLanding.Address"/>.</param>
    /// <exception cref="ArgumentException">Two parameters refer to one variable, and their formals have different descriptions.</exception>
    [GeneratedCodeCallable]
    public HostVariables? Variables(int collections, long[] addresses)
    {
        if (HostLanding.Collections() != collections) return null;
        var variables = new int[addresses.Length];
        // the parameters by a hash of their addresses: a list's last one, and the one before each in its list, each plus one
        var last = new int[BitOperations.RoundUpToPowerOf2((uint)addresses.Length + 1)];
        var before = new int[addresses.Length];
        int shift = 64 - BitOperations.Log2((uint)last.Length);
        for (int i = 0; i < addresses.Length; i++)
        {
            ref int end = ref last[(ulong)addresses[i] * 0x9E3779B97F4A7C15 >> shift];
            int earlier = end - 1;
            while (earlier >= 0 && (addresses[earlier] != addresses[i] || types[earlier] != types[i])) earlier = before[earlier] - 1;
            (before[i], end) = (end, i + 1);
            if (earlier < 0) variables[i] = i;
            else if (descriptions[earlier] == descriptions[i]) variables[i] = variables[earlier];
            else
                throw new ArgumentException(
                    $"The parameters '{names[earlier]}' and '{names[i]}' refer to one variable, and their formals have different "
                    + "descriptions, which one storage cannot be (ISO §2023:14.2.3 GR8).", names[i]);
        }
        return new HostVariables(variables);
    }
}

/// <summary>The variables one call of a host entry was given, and the storage landed for each (<see cref="HostFormals"/>).</summary>
[GeneratedCodeCallable]
[EditorBrowsable(EditorBrowsableState.Never)]
public sealed class HostVariables
{
    private readonly int[] _variables;   // for each parameter, the first that refers to its variable
    private readonly object?[] _storages;

    internal HostVariables(int[] variables) => (_variables, _storages) = (variables, new object?[variables.Length]);

    /// <summary>The storage an earlier parameter landed for this parameter's variable; null when there is none (an OPTIONAL formal given null has none).</summary>
    /// <param name="parameter">The position in the <see cref="HostFormals"/>.</param>
    [GeneratedCodeCallable]
    public T? Landed<T>(int parameter) where T : class => (T?)_storages[_variables[parameter]];

    /// <summary>Records the storage landed for a parameter's variable, and returns it.</summary>
    /// <param name="parameter">The position in the <see cref="HostFormals"/>.</param>
    /// <param name="storage">The storage.</param>
    [GeneratedCodeCallable]
    public T Land<T>(int parameter, T storage) where T : class
    {
        _storages[_variables[parameter]] = storage;
        return storage;
    }
}
