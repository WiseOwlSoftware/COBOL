// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ A BOUND SHARING MODE BECOMES A RUNTIME <c>FileSharing</c> MEMBER IN ONE SWITCH, <c>SequentialIoEmitter.RuntimeSharing</c>
/// (kb/Work PB714, PB6343). The file-control registration once spelled its own copy of the switch, and the two copies
/// disagreed on their default: a <see cref="SharingMode"/> member added later would have registered as the undetermined
/// implementor default and opened as ALL OTHER, silently. These guards keep the one rendering: the two restricting
/// modes are written into emitted C# by that switch alone, every named mode renders to its own member, and
/// <see cref="SharingMode.None"/>, which names no mode, fails loudly instead of rendering as ALL OTHER. The scan walks
/// the whole compiler project, so the class is a tree-wide sweep (kb/Work PB3022).</summary>
[Trait("Sweep", "tree")]
public sealed class SharingModeRenderingDriftTests
{
    // Emitted text names a runtime type through RuntimeApi.Access (kb/Work PB6373), so a write of a restricting member is
    // a use of its Access constant; the constant's own declaration in RuntimeApi.cs is not a write.
    private static readonly Regex RestrictingMember = new(@"\bRuntimeApi\.Access\.FileSharing(NoOther|ReadOnly)\b", RegexOptions.Compiled);

    [Fact]
    public void TheRestrictingSharingMembers_AreWrittenOnlyByRuntimeSharing()
    {
        var writes = new List<string>();
        foreach (string root in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") })
        foreach (string file in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            string rel = Path.GetRelativePath(root, file).Replace('\\', '/');
            if (rel.StartsWith("obj/", StringComparison.Ordinal) || rel.StartsWith("bin/", StringComparison.Ordinal)) continue;
            foreach (Match m in RestrictingMember.Matches(File.ReadAllText(file)))
                writes.Add($"{rel}: {m.Groups[1].Value}");
        }
        Assert.Equal(
            ["Verbs/SequentialIoEmitter.cs: NoOther", "Verbs/SequentialIoEmitter.cs: ReadOnly"],
            writes.Order(StringComparer.Ordinal).ToArray());
    }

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
