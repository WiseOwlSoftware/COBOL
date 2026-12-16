// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <b>THE DECLARATIVE DISPATCH-RESULT PROTOCOL IS ONE NAMED TYPE.</b> Every selection
/// path answers its raise site with one <c>int</c> — <c>-1</c> normal, <c>-2</c> RESUME NEXT, <c>-3</c> no handler,
/// <c>-4</c> handled nonfatal, <c>≥ 0</c> a RESUME AT pc — and the emitters spelled those as bare literals at a dozen
/// sites, so adding a value (<c>NotNormal</c>) would mean finding every literal by hand. The emitters
/// render <see cref="DispatchResult"/>'s names and predicates. These tests pin each predicate's answer for every value
/// of the protocol.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class DispatchResultProtocolDriftTests
{
    /// <summary>The documented semantics of the predicates, as values (they are emitted into every EC-model program,
    /// so a change here is a change to every generated raise site).</summary>
    [Theory]
    [InlineData(DispatchResult.Normal, false, false, false, false)]
    [InlineData(DispatchResult.ResumeNext, false, true, true, true)]
    [InlineData(DispatchResult.NoHandler, false, false, false, false)]
    [InlineData(DispatchResult.HandledNonfatal, false, false, false, false)]
    [InlineData(DispatchResult.NotNormal, false, false, true, true)]
    [InlineData(0, true, true, false, true)]
    [InlineData(57, true, true, false, true)]
    public void Predicates_AnswerPerTheProtocol(int result, bool transfer, bool suppressesFatal, bool terminatesSortMerge,
        bool completedNotNormally)
    {
        Assert.Equal(transfer, DispatchResult.IsTransfer(result));
        Assert.Equal(suppressesFatal, DispatchResult.SuppressesFatal(result));
        Assert.Equal(terminatesSortMerge, DispatchResult.TerminatesSortMerge(result));
        Assert.Equal(completedNotNormally, DispatchResult.CompletedNotNormally(result));
    }

    [Theory]
    [InlineData(DispatchResult.NoHandler, DispatchResult.Normal)]
    [InlineData(DispatchResult.Normal, DispatchResult.HandledNonfatal)]
    [InlineData(DispatchResult.ResumeNext, DispatchResult.ResumeNext)]
    [InlineData(12, 12)]
    public void ForHandledWarning_MapsTheSuccessfulArm(int selected, int expected) =>
        Assert.Equal(expected, DispatchResult.ForHandledWarning(selected));
}
