// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>The local functions an object-oriented method's USE machinery declares (design SSOT §9.10; kb/Work PB6907), each named before any is built: a method is a source element of
/// its own (§2023:14.2.2 SR10 admits USE declaratives in a method definition), so its selectors, its invoker <c>__RunUse</c>, its input-output checks and its reports' USE BEFORE
/// REPORTING selectors are functions of its body over its data. They call one another and the statements of the body call them, in whatever order they stand, so the identities come
/// first (<see cref="DeclarativeDispatchEmitter.MethodUseFunctions"/>) and each declaration and call names the same one (<see cref="DispatchState.UseMachineryCall"/>).</summary>
internal sealed class MethodUseFunctions(EmitBuilder builder)
{
    private readonly Dictionary<string, LocalFunction> _functions = new(StringComparer.Ordinal);
    private readonly Dictionary<string, Local> _slots = new(StringComparer.Ordinal);

    /// <summary>Name the local function <paramref name="name"/> the method declares.</summary>
    public LocalFunction Declare(string name, EmitType returns)
    {
        var function = builder.NewLocalFunction(name, returns);
        if (!_functions.TryAdd(name, function)) throw new InvalidOperationException($"internal: the method's USE machinery names the local function {name} twice");
        return function;
    }

    /// <summary>The local function <paramref name="name"/>, or null when the method declares none (a call reaches its class's member of that name).</summary>
    public LocalFunction? Find(string name) => _functions.GetValueOrDefault(name);

    /// <summary>The local function <paramref name="name"/>, which the method declares.</summary>
    public LocalFunction Declared(string name) =>
        Find(name) ?? throw new InvalidOperationException($"internal: the method's USE machinery declares no local function {name}");

    /// <summary>Name the local <paramref name="slot"/> of the method (a report's cached selector delegate, the USE re-entrancy guards <c>__useActive</c>) by its name.</summary>
    public void DeclareSlot(Local slot)
    {
        if (!_slots.TryAdd(slot.Name, slot)) throw new InvalidOperationException($"internal: the method's USE machinery names the local {slot.Name} twice");
    }

    /// <summary>The local <paramref name="name"/>, which the method declares.</summary>
    public Local Slot(string name) =>
        _slots.GetValueOrDefault(name) ?? throw new InvalidOperationException($"internal: the method's USE machinery declares no local {name}");
}
