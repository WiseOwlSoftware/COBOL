// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ AN OVERRIDE OF A CATALOGUED MEMBER IS CATALOGUED. A generated class derives from a runtime class, and its base call runs the
/// implementation that class has. The IL back ends find that implementation in the catalogue: an override that lacks
/// <c>[GeneratedCodeCallable]</c> would be passed over for the declaration it replaces.
/// </summary>
public sealed class RuntimeOverridesAreCataloguedTests
{
    [Fact]
    public void EveryOverrideInAClassAGeneratedClassMayDeriveFrom_IsMarkedWhenItsDeclarationIs()
    {
        const BindingFlags Declared = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;
        Type[] bases = [.. typeof(CobolObject).Assembly.GetTypes().Where(t => t is { IsPublic: true, IsSealed: false } && t.IsSubclassOf(typeof(CobolObject)))];
        Assert.Contains(typeof(BASE), bases);

        var unmarked = new List<string>();
        int overrides = 0;
        foreach (MethodInfo method in bases.SelectMany(t => t.GetMethods(Declared)))
        {
            MethodInfo declaration = method.GetBaseDefinition();
            if (declaration.DeclaringType == method.DeclaringType || !Marked(declaration)) continue;
            overrides++;
            if (!Marked(method)) unmarked.Add($"{method.DeclaringType}.{method.Name}");
        }
        Assert.True(overrides >= 4, $"only {overrides} overrides found: the search is broken");
        Assert.Empty(unmarked);
    }

    /// <summary>Whether <paramref name="method"/>, or the property it is an accessor of, is marked.</summary>
    private static bool Marked(MethodInfo method) =>
        method.IsDefined(typeof(GeneratedCodeCallableAttribute), inherit: false)
        || method.DeclaringType!.GetProperties(BindingFlags.Instance | BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly)
            .Any(p => p.GetAccessors(nonPublic: true).Contains(method) && p.IsDefined(typeof(GeneratedCodeCallableAttribute), inherit: false));
}
