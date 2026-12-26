// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.Loader;

namespace WiseOwl.Cobol.Runtime;

/// <summary>Gives "deployed" one meaning, both for a module that a CALL names and for a module whose classes the code names: the module is part of
/// the application, or it is in <see cref="AppContext.BaseDirectory"/>, where <see cref="SiblingModuleProbe"/> looks. The CLR's own meaning is
/// narrower: an application with a <c>.deps.json</c>, or one published as a single file, has the assemblies named there and no others, even when a
/// COBOL module is beside it. So the load context of each registered module asks this class for an assembly the CLR does not find
/// (<see cref="AssemblyLoadContext.Resolving"/>), before the CLR reports that there is no such assembly.</summary>
internal static class SiblingAssemblies
{
    private static readonly ConditionalWeakTable<AssemblyLoadContext, object> Served = [];

    /// <summary>Have the load context of <paramref name="module"/> find the modules beside the application. Behind <see cref="RuntimeFeatures.DynamicProbe"/>.</summary>
    public static void Serve(Assembly module)
    {
        var context = AssemblyLoadContext.GetLoadContext(module) ?? AssemblyLoadContext.Default;
        lock (Served)
            if (Served.TryAdd(context, Served)) context.Resolving += Find;
    }

    /// <summary>The COBOL module beside the application whose assembly is <paramref name="name"/>, or null. It is loaded where a CALL loads it, in the default context, so that
    /// the class a statement names and the program a CALL names are of one assembly.</summary>
    /// <exception cref="FileLoadException">Two different assemblies there have the name.</exception>
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; an application that keeps the probe roots the whole runtime (DESIGN-external-repository §15.5).")]
    private static Assembly? Find(AssemblyLoadContext context, AssemblyName name)
    {
        if (name.Name is not { } simple || Repository.RepositoryLocator.FindAssembly(AppContext.BaseDirectory, simple, out string? collision) is not { } path) return null;
        if (collision is not null) throw new FileLoadException($"'{path}' and '{collision}' are different assemblies that both have the name {simple}");
        return AssemblyLoadContext.Default.LoadFromAssemblyPath(path);
    }
}
