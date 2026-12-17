// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
#nullable enable
using Xunit;
using Xunit.Abstractions;

namespace WiseOwl.Cobol.Tests.Shared.Gate;

/// <summary>THE ORDER OF A RUN (DESIGN-test-build-ci.md section 3.14.3): every test collection longest first by the
/// committed weights (a collection weighs the sum of its classes' weights, a class the file does not name the default),
/// ties in discovery order. Longest first keeps a long collection from starting last and running alone at the end. It
/// ORDERS, it never selects: every collection it is handed is returned exactly once (<see cref="GateOrder"/>).</summary>
internal sealed class GateOrderer(string assemblyKey, TestWeights weights)
{
    /// <summary>The collection orderer of one run's cases: each collection's rank from the classes of its cases.</summary>
    public ITestCollectionOrderer Collections(IEnumerable<ITestCase> cases)
    {
        var classes = new Dictionary<Guid, HashSet<string>>();
        foreach (ITestCase c in cases)
        {
            Guid id = c.TestMethod.TestClass.TestCollection.UniqueID;
            if (!classes.TryGetValue(id, out HashSet<string>? set))
            {
                classes[id] = set = new HashSet<string>(StringComparer.Ordinal);
            }

            set.Add(GateShard.ClassOf(c));
        }

        return new GateCollectionOrderer(classes.ToDictionary(e => e.Key, e => Rank(e.Value)));
    }

    /// <summary>A collection's sort key: heavier before lighter.</summary>
    internal long Rank(IEnumerable<string> classes) =>
        -classes.Sum(c => weights.Tenths.TryGetValue((assemblyKey, c), out long w) ? w : weights.DefaultTenths);
}

/// <summary>Orders collections by their rank (<see cref="GateOrderer.Rank"/>); equal ranks keep xunit's order.</summary>
internal sealed class GateCollectionOrderer(IReadOnlyDictionary<Guid, long> ranks) : ITestCollectionOrderer
{
    public IEnumerable<ITestCollection> OrderTestCollections(IEnumerable<ITestCollection> testCollections) =>
        GateOrder.Permutation(testCollections, cs => cs
            .OrderBy(c => ranks.TryGetValue(c.UniqueID, out long r) ? r : 0L));
}
