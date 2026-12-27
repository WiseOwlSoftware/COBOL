// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>Every row of a partitioned test family of this assembly is run, once, by one of its partition classes: a partition class that is
/// lost would leave its share of the conformance suite or the NIST corpus unrun, and the run green.</summary>
public sealed class PartitionCoverageTests
{
    [Fact]
    public void EveryRowOfEveryFamily_IsRunOnce() => TestPartitionAudit.AssertClean(typeof(PartitionCoverageTests).Assembly);
}
