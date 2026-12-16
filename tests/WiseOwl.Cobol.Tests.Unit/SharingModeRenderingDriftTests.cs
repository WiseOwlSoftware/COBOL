// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ A BOUND SHARING MODE BECOMES A RUNTIME <c>FileSharing</c> MEMBER IN ONE SWITCH, <c>SequentialIoEmitter.RuntimeSharing</c>.
/// The file-control registration once spelled its own copy of the switch, and the two copies
/// disagreed on their default: a <see cref="SharingMode"/> member added later would have registered as the undetermined
/// implementor default and opened as ALL OTHER, silently. These tests pin the one rendering: every named mode renders to
/// its own member, and <see cref="SharingMode.None"/>, which names no mode, fails loudly instead of rendering as ALL
/// OTHER.</summary>
[Trait("Sweep", "tree")]
public sealed class SharingModeRenderingDriftTests
{
    [Theory]
    [InlineData(SharingMode.AllOther, "FileSharing.AllOther")]
    [InlineData(SharingMode.NoOther, "FileSharing.NoOther")]
    [InlineData(SharingMode.ReadOnly, "FileSharing.ReadOnly")]
    public void EveryNamedSharingMode_RendersToItsOwnRuntimeMember(SharingMode mode, string expected) =>
        Assert.Equal(expected, SequentialIoEmitter.RuntimeSharing(mode));

    [Fact]
    public void EveryNamedSharingMode_IsCoveredByTheRendering()
    {
        foreach (SharingMode mode in Enum.GetValues<SharingMode>().Where(m => m != SharingMode.None))
            Assert.StartsWith("FileSharing.", SequentialIoEmitter.RuntimeSharing(mode), StringComparison.Ordinal);
    }

    [Fact]
    public void SharingModeNone_FailsLoudly_AndIsNeverRenderedAsAllOther() =>
        Assert.Throws<InvalidOperationException>(() => SequentialIoEmitter.RuntimeSharing(SharingMode.None));
}
