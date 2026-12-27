// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>
/// ⛔ EVERY MEMBER OF THE RUNTIME'S <c>NumProfile</c> IS STATED BY THE COMPILER'S ONE LIST.
/// <see cref="PicInfo.ProfileValues"/> is what an item's profile says; the C# back end spells that list as an initializer
/// (<c>NumProfileTree.Of</c>) and the CIL back ends call each member's init setter with its value, so
/// neither back end holds a member list of its own. This test closes the other side: a member the runtime adds to
/// <c>NumProfile</c> that the list does not state fails here, before either back end can ignore it.
/// </summary>
public sealed class NumProfileStatementDriftTests
{
    /// <summary>A profile that states every member: a little-endian item of a standard floating-point usage under a sign encoding that is not the
    /// default, the three conditions under which the optional members are written.</summary>
    private static IReadOnlyList<(string Member, object Value)> EveryMember() =>
        [.. (new PicInfo(PicCategory.Numeric, Usage.FloatBinary64, Length: 8, Digits: 4, Scale: 0, Signed: true) { FloatLittleEndian = true })
            .ProfileValues(SignEncoding.Ascii)];

    [Fact]
    public void EveryInitMemberOfNumProfile_IsStatedByProfileValues_AndNothingElseIs()
    {
        string[] runtime = [.. typeof(NumProfile).GetProperties(BindingFlags.Public | BindingFlags.Instance)
            .Where(p => p.SetMethod is { IsPublic: true }).Select(p => p.Name).Order(StringComparer.Ordinal)];
        string[] stated = [.. EveryMember().Select(v => v.Member).Order(StringComparer.Ordinal)];
        Assert.True(runtime.SequenceEqual(stated),
            $"NumProfile's init members are [{string.Join(", ", runtime)}] but PicInfo.ProfileValues states [{string.Join(", ", stated)}]: "
            + "state the new member in PicInfo.ProfileValues (both back ends write what it lists), or remove the one the runtime dropped");
    }

    [Fact]
    public void EachStatedValue_HasTheTypeOfItsMember_AndTheCSharpSpellingNamesEveryMember()
    {
        var pic = new PicInfo(PicCategory.Numeric, Usage.FloatBinary64, Length: 8, Digits: 4, Scale: 0, Signed: true) { FloatLittleEndian = true };
        string text = NumProfileText.Of(pic, SignEncoding.Ascii);
        foreach ((string member, object value) in EveryMember())
        {
            Assert.Equal(typeof(NumProfile).GetProperty(member)!.PropertyType, value.GetType());
            Assert.Contains($"{member} = ", text, StringComparison.Ordinal);
        }
    }
}
