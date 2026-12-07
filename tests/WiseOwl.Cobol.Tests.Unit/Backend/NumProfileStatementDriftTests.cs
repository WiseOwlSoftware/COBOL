// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>
/// ⛔ EVERY MEMBER OF THE RUNTIME'S <c>NumProfile</c> IS STATED BY THE COMPILER'S ONE LIST (kb/Work PB6834, review R1-1).
/// <see cref="PicInfo.ProfileValues"/> is what an item's profile says; the C# back end spells that list as an initializer
/// (<see cref="PicInfo.ProfileInitializer"/>) and the CIL back ends call each member's init setter with its value, so
/// neither back end holds a member list of its own. This test closes the other side: a member the runtime adds to
/// <c>NumProfile</c> that the list does not state fails here, before either back end can ignore it.
/// </summary>
public sealed class NumProfileStatementDriftTests
{
    /// <summary>A profile that states every member: a little-endian item under a sign encoding that is not the
    /// default, the two conditions under which the optional members are written.</summary>
    private static IReadOnlyList<(string Member, object Value)> EveryMember() =>
        [.. (new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: true) { FloatLittleEndian = true })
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
        var pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: true) { FloatLittleEndian = true };
        string text = pic.ProfileInitializer(SignEncoding.Ascii);
        foreach ((string member, object value) in EveryMember())
        {
            Assert.Equal(typeof(NumProfile).GetProperty(member)!.PropertyType, value.GetType());
            Assert.Contains($"{member} = ", text, StringComparison.Ordinal);
        }
    }

    /// <summary>⛔ NO EMITTER STATES A <c>NumProfile</c> OF ITS OWN (kb/Work PB6857). <c>CallEmitter.ValueMeta</c> wrote one for a literal
    /// CALL argument (member names, enum spellings, the sign-encoding rule) beside <see cref="PicInfo.ProfileValues"/>, so a member the
    /// list gained reached every item's profile but not a literal argument's. The C# emitters hold no <c>new NumProfile</c> in code:
    /// they ask <see cref="PicInfo.ProfileInitializer"/>.</summary>
    [Fact]
    public void NoEmitterWritesItsOwnNumProfileInitializer()
    {
        var offenders = new[] { "WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Backend.CSharp" }
            .SelectMany(project => Directory.EnumerateFiles(TestRepo.Src(project), "*.cs", SearchOption.AllDirectories))
            .Where(file => !file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .SelectMany(file => File.ReadLines(file).Select((line, i) => (file, line, n: i + 1)))
            .Where(l => l.line.Contains("new NumProfile", StringComparison.Ordinal) && !l.line.TrimStart().StartsWith("//", StringComparison.Ordinal))
            .Select(l => $"{Path.GetFileName(l.file)}:{l.n}")
            .ToList();
        Assert.True(offenders.Count == 0, "an emitter states its own NumProfile; use PicInfo.ProfileInitializer: " + string.Join(", ", offenders));
    }
}
