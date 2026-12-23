// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE INTRINSIC CARRIER RULES ARE KEYED ON THE FUNCTION, AND EVERY KEY IS A CATALOG FUNCTION-NAME AS ITS ROW SPELLS IT
/// (DESIGN-backend-abstraction.md §1.2 bullet 2, §1.3 L9). <c>IntrinsicCarrierRules</c> lives in the bound
/// layer a second backend consumes, so it names a function by its identity (<c>IntrinsicSig.Name</c>, <c>"MOD"</c>) and
/// never by the runtime body one backend calls for it (<c>"ModScaled"</c>). A key is asked with <c>sig.Name</c> through an
/// ordinal set, so a key that is not exactly a row's name (a runtime spelling, a misspelling, a lower-case spelling the
/// catalog's own lookup would forgive) answers false in silence and drops its function from the SDIDI routing. This holds
/// every key of the native-body and selection sets (<see cref="Sets"/>) to its row, and <see cref="KeyOf"/> is the one
/// place a test asks it of a key.
/// </summary>
public sealed class IntrinsicCarrierRuleKeyDriftTests
{
    /// <summary>Every function-keyed set <c>IntrinsicCarrierRules</c> declares, by its member name.</summary>
    private static readonly (string Set, IReadOnlySet<string> Functions)[] Sets =
    [
        (nameof(IntrinsicCarrierRules.CrossAligningFunctions), IntrinsicCarrierRules.CrossAligningFunctions),
        (nameof(IntrinsicCarrierRules.SdidiQuotientFunctions), IntrinsicCarrierRules.SdidiQuotientFunctions),
        (nameof(IntrinsicCarrierRules.ExactParseFunctions), IntrinsicCarrierRules.ExactParseFunctions),
        (nameof(IntrinsicCarrierRules.StandardArgumentKeepsAllDigits), IntrinsicCarrierRules.StandardArgumentKeepsAllDigits),
        (nameof(IntrinsicCarrierRules.NativeSdidiBodies), IntrinsicCarrierRules.NativeSdidiBodies),
        (nameof(IntrinsicCarrierRules.NativeSdidiBodiesWithExactResult), IntrinsicCarrierRules.NativeSdidiBodiesWithExactResult),
        (nameof(IntrinsicCarrierRules.NativeSdidiBodiesWithWholeResult), IntrinsicCarrierRules.NativeSdidiBodiesWithWholeResult),
        (nameof(IntrinsicCarrierRules.SelectionFunctions), IntrinsicCarrierRules.SelectionFunctions),
        (nameof(IntrinsicCarrierRules.StandardOnlySdidiBodies), IntrinsicCarrierRules.StandardOnlySdidiBodies),
        (nameof(IntrinsicCarrierRules.ExactUnaryBodies), IntrinsicCarrierRules.ExactUnaryBodies),
        (nameof(IntrinsicCarrierRules.StandardExpressionFunctions), IntrinsicCarrierRules.StandardExpressionFunctions),
        (nameof(IntrinsicCarrierRules.StandardValueFixedByRule), IntrinsicCarrierRules.StandardValueFixedByRule),
        (nameof(IntrinsicCarrierRules.EquivalentExpressionUnaryArms), IntrinsicCarrierRules.EquivalentExpressionUnaryArms),
    ];

    /// <summary><paramref name="functionName"/> as a key: the catalog row's name, spelt exactly as the row spells it. Fails when no
    /// row is spelt exactly <paramref name="functionName"/>.</summary>
    internal static string KeyOf(string functionName)
    {
        Assert.True(IntrinsicCatalog.TryGet(functionName, out var sig), $"FUNCTION {functionName} has no IntrinsicCatalog row");
        Assert.True(string.Equals(sig.Name, functionName, StringComparison.Ordinal),
            $"the key {functionName} is not spelt as its catalog row spells it ({sig.Name}), and the carrier rules compare ordinally");
        return sig.Name;
    }

    [Fact]
    public void EveryKey_IsACatalogFunctionName_SpeltAsItsRowSpellsIt()
    {
        var reflected = typeof(IntrinsicCarrierRules)
            .GetFields(System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic)
            .Where(f => typeof(IReadOnlySet<string>).IsAssignableFrom(f.FieldType))
            .Select(f => f.Name)
            .Order(StringComparer.Ordinal);
        Assert.Equal(reflected, Sets.Select(s => s.Set).Order(StringComparer.Ordinal));
        foreach (var (set, functions) in Sets)
        {
            Assert.NotEmpty(functions);
            foreach (string fn in functions)
                Assert.Equal(fn, KeyOf(fn));
        }
    }
}
