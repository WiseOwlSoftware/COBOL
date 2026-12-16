// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <b>"fatal, checking enabled, not resumed ⇒ abnormal run-unit termination" is decided in ONE
/// place.</b> ISO §2023:14.6.13.1.3 GR5 (a declarative that completes normally) and 7) (no handler) both end the run unit;
/// only RESUME continues. An emitted raise site that rendered the selector (<c>EcDispatchExpr</c>) and the
/// RESUME landing itself would be separately responsible for the fatal default after it; a SET … ADDRESS OF
/// PROGRAM / FUNCTION site that forgot it would CONTINUE the run unit after a failed SET while the CALL arm of the same
/// condition terminated it. The selection renders only through <c>EcEmitter.EmitSelection</c>, and a
/// compile-time-named raise takes its fatality from Table 13 (<c>EcEmitter.EmitConditionRaise</c>). The test below pins
/// that fatality as the default.
/// </summary>
public sealed class EcRaiseSelectionDriftTests
{
    /// <summary>The conditions the SET … ADDRESS OF raise sites name are fatal in Table 13 — the premise the
    /// fix rests on — and <see cref="EcInfo.IsFatal"/> is the one spelling of the test (Imp counts as
    /// fatal, the documented implementor choice).</summary>
    [Theory]
    [InlineData("EC-PROGRAM-NOT-FOUND", true)]
    [InlineData("EC-FUNCTION-NOT-FOUND", true)]
    [InlineData("EC-FUNCTION-PTR-INVALID", true)]
    [InlineData("EC-OVERFLOW-IMP", true)]
    [InlineData("EC-STORAGE-NOT-ALLOC", false)]
    [InlineData("EC-STORAGE-NOT-AVAIL", false)]
    [InlineData("EC-REPORT-NOT-TERMINATED", false)]
    public void Table13Fatality_DrivesTheDefault(string ecName, bool fatal)
    {
        Assert.True(ExceptionCatalog.TryGet(ecName, out var info));
        Assert.Equal(fatal, info.IsFatal);
    }
}
