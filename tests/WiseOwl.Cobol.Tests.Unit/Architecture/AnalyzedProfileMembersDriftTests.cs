// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE ANALYZED PROFILE'S MEMBERS ARE ONE LIST, AND EVERY <see cref="PicInfo"/> MEMBER IS CLASSIFIED (kb/Work PB6369).
/// §2023:8.5.3.1's PICTURE / SIGN / USAGE conjunct is answered by <c>StrongTypeModel.SameAnalyzedProfile</c>, and the
/// type-identity key two separately compiled programs compare (§2023:14.8.2.2) renders the same facts. Both read
/// <see cref="StrongTypeModel.AnalyzedProfile"/>; this test holds that list to the record, so a property added to
/// <see cref="PicInfo"/> fails here until it is listed there (compared and keyed) or in
/// <see cref="StrongTypeModel.NotEssentialProfileMembers"/> (neither), instead of joining every emitted key silently.
/// </summary>
public sealed class AnalyzedProfileMembersDriftTests
{
    private const BindingFlags Instance = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    /// <summary>The record's members a profile can hold: its public instance properties, and the internal
    /// <see cref="PicInfo.WrittenDigitPositions"/>, the stored fact behind <see cref="PicInfo.DigitPositions"/>.</summary>
    private static IEnumerable<PropertyInfo> RecordMembers() =>
        typeof(PicInfo).GetProperties(Instance)
            .Where(p => p.GetIndexParameters().Length == 0 && p.Name != "EqualityContract"
                        && (p.GetMethod?.IsPublic == true || p.Name == nameof(PicInfo.WrittenDigitPositions)));

    /// <summary>The member a stored field holds: an auto-property's backing field names its property, and the one
    /// hand-written backing field is <see cref="PicInfo.WrittenDigitPositions"/>'s.</summary>
    private static string StoredMemberOf(FieldInfo field) =>
        field.Name.StartsWith('<') ? field.Name[1..field.Name.IndexOf('>', StringComparison.Ordinal)]
        : field.Name == "_digitPositions" ? nameof(PicInfo.WrittenDigitPositions)
        : throw new InvalidOperationException($"PicInfo field '{field.Name}' is neither an auto-property's backing field nor _digitPositions: "
                                              + "name the member it stores here");

    [Fact]
    public void EveryPicInfoMember_IsInTheProfileList_OrDeclaredNotEssential()
    {
        var listed = StrongTypeModel.AnalyzedProfile.Select(m => m.Name).ToList();
        var notEssential = StrongTypeModel.NotEssentialProfileMembers;
        Assert.Equal(listed.Count, listed.Distinct(StringComparer.Ordinal).Count());
        Assert.Empty(listed.Intersect(notEssential, StringComparer.Ordinal));

        var members = RecordMembers().Select(p => p.Name).ToHashSet(StringComparer.Ordinal);
        var unclassified = members.Where(n => !listed.Contains(n) && !notEssential.Contains(n)).ToList();
        Assert.True(unclassified.Count == 0,
            $"PicInfo member(s) {string.Join(", ", unclassified)} are in neither StrongTypeModel.AnalyzedProfile nor "
            + "StrongTypeModel.NotEssentialProfileMembers: decide whether §2023:8.5.3.1 makes each an essential characteristic");
        var stale = listed.Concat(notEssential).Where(n => !members.Contains(n)).ToList();
        Assert.True(stale.Count == 0, $"listed member(s) {string.Join(", ", stale)} are not PicInfo members");
    }

    [Fact]
    public void EveryStoredFact_IsListed_AndOnlyStoredFactsAreCompared()
    {
        var byName = StrongTypeModel.AnalyzedProfile.ToDictionary(m => m.Name, StringComparer.Ordinal);
        var stored = typeof(PicInfo).GetFields(Instance).Select(StoredMemberOf).ToHashSet(StringComparer.Ordinal);
        foreach (var name in stored)
            Assert.True(byName.ContainsKey(name) || StrongTypeModel.NotEssentialProfileMembers.Contains(name),
                $"PicInfo stores '{name}', which is in neither list");
        // A computed property is a function of the stored facts, so comparing it would be a second, hand-kept compare.
        foreach (var m in StrongTypeModel.AnalyzedProfile.Where(m => !stored.Contains(m.Name)))
            Assert.True(m.Compare is StrongTypeModel.ProfileCompare.Not, $"'{m.Name}' is computed, so the relation does not compare it");
    }

    [Fact]
    public void EachEntry_ReadsTheMemberItNames()
    {
        PicInfo[] samples =
        [
            new(PicCategory.NumericEdited, Usage.Display, Length: 9, Digits: 7, Scale: -2, Signed: true)
            {
                EditMask = "$$,$$9.99-", CurrencyString = "$", IsAlphabetic = false, PackedNoSign = true, DigitPositions = 5,
            },
            PicInfo.PointerItem("SOME-TYPE"),
            PicInfo.ProgramPointerItem("SOME-PROTO"),
        ];
        var props = RecordMembers().ToDictionary(p => p.Name, StringComparer.Ordinal);
        foreach (var p in samples)
            foreach (var m in StrongTypeModel.AnalyzedProfile)
                Assert.Equal(props[m.Name].GetValue(p), m.Of(p));
    }
}
