// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The BEHAVIOUR register (<see cref="DialectBehaviors"/>, the runtime's table of named per-edition behaviour
/// changes) answers by edition: a behaviour change has no diagnostic, because the source is legal at every edition
/// and only the ANSWER differs, so the compiler must not ship a 2023 rule to <c>--std 85/2002/2014</c>. Each row is
/// active exactly from the edition it declares.
/// </summary>
public sealed class DialectBehaviorRegistryDriftTests
{
    [Fact]
    public void IsActive_IsTheEditionWindowTheRowDeclares()
    {
        foreach (var row in DialectBehaviors.All.ToArray())
            foreach (int edition in new[] { 85, 2002, 2014, 2023 })
                Assert.Equal(edition >= row.ChangedIn, DialectBehaviors.IsActive(row.Behavior, edition));
    }
}
