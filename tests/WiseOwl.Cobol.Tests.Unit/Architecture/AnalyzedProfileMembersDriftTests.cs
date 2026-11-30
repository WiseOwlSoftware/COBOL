// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;
using Compare = WiseOwl.Cobol.Compiler.Binding.Model.StrongTypeModel.ProfileCompare;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE ANALYZED PROFILE'S MEMBERS ARE ONE LIST, AND EVERY <see cref="PicInfo"/> MEMBER IS CLASSIFIED (kb/Work PB6369).
/// §2023:8.5.3.1's PICTURE / SIGN / USAGE conjunct is answered by <c>StrongTypeModel.SameAnalyzedProfile</c>, and the
/// type-identity key two separately compiled programs compare (§2023:14.8.2.2) renders the same facts. Both read
/// <see cref="StrongTypeModel.AnalyzedProfile"/> through <see cref="StrongTypeModel.ProfileMemberOf"/>; this test holds
/// that list to the record, so a property added to <see cref="PicInfo"/> fails here until it is listed there (compared and
/// keyed as it says) or in <see cref="NotEssential"/> (neither), instead of joining every emitted key silently.
/// </summary>
public sealed class AnalyzedProfileMembersDriftTests
{
    private const BindingFlags Instance = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    /// <summary>The <see cref="PicInfo"/> members that are neither compared nor keyed: a property added to the record for
    /// a purpose other than §2023:8.5.3.1's essential characteristics is named here. Empty while every member is in
    /// <see cref="StrongTypeModel.AnalyzedProfile"/>.</summary>
    private static readonly string[] NotEssential = [];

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

    private static readonly PicInfo[] Samples =
    [
        new(PicCategory.NumericEdited, Usage.Display, Length: 9, Digits: 7, Scale: -2, Signed: true)
        {
            EditMask = "$$,$$9.99-", CurrencyString = "$", PackedNoSign = true, DigitPositions = 5,
        },
        PicInfo.PointerItem("SOME-TYPE"),
        PicInfo.ProgramPointerItem("SOME-PROTO"),
    ];

    [Fact]
    public void EveryPicInfoMember_IsInTheProfileList_OrDeclaredNotEssential()
    {
        var listed = StrongTypeModel.AnalyzedProfile.Select(m => m.ToString()).ToList();
        Assert.Empty(listed.Intersect(NotEssential, StringComparer.Ordinal));

        var members = RecordMembers().Select(p => p.Name).ToHashSet(StringComparer.Ordinal);
        var unclassified = members.Where(n => !listed.Contains(n) && !NotEssential.Contains(n)).ToList();
        Assert.True(unclassified.Count == 0,
            $"PicInfo member(s) {string.Join(", ", unclassified)} are in neither StrongTypeModel.ProfileMember nor this test's "
            + "NotEssential list: decide whether §2023:8.5.3.1 makes each an essential characteristic");
        var stale = listed.Concat(NotEssential).Where(n => !members.Contains(n)).ToList();
        Assert.True(stale.Count == 0, $"listed member(s) {string.Join(", ", stale)} are not PicInfo members");
    }

    [Fact]
    public void EveryStoredFact_IsListed_AndOnlyStoredFactsAreCompared()
    {
        var stored = typeof(PicInfo).GetFields(Instance).Select(StoredMemberOf).ToHashSet(StringComparer.Ordinal);
        var listed = StrongTypeModel.AnalyzedProfile.ToDictionary(m => m.ToString(), StringComparer.Ordinal);
        foreach (var name in stored)
            Assert.True(listed.ContainsKey(name) || NotEssential.Contains(name), $"PicInfo stores '{name}', which is in neither list");
        // A computed property is a function of the stored facts, so comparing it would be a second, hand-kept compare.
        // DigitPositions is the resolved read of the stored WrittenDigitPositions and is the one compared (PB6415).
        foreach (var (name, m) in listed.Where(e => !stored.Contains(e.Key) && e.Key != nameof(PicInfo.DigitPositions)))
            Assert.True(StrongTypeModel.ProfileMemberOf(Samples[0], m).Compare is Compare.Not,
                $"'{name}' is computed, so the relation does not compare it");
    }

    [Fact]
    public void EachEntry_ReadsTheMemberItNames()
    {
        var props = RecordMembers().ToDictionary(p => p.Name, StringComparer.Ordinal);
        foreach (var p in Samples)
            foreach (var m in StrongTypeModel.AnalyzedProfile)
                Assert.Equal(props[m.ToString()].GetValue(p), StrongTypeModel.ProfileMemberOf(p, m).Value);
    }

    [Fact]
    public void ProfilesThatKeyAlike_CompareAlike_WhateverTheDigitPositionBacking()
    {
        var defaulted = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false);
        var written = defaulted with { DigitPositions = 4 };
        Assert.Null(defaulted.WrittenDigitPositions);
        Assert.Equal(4, written.WrittenDigitPositions);
        foreach (var m in StrongTypeModel.AnalyzedProfile)
        {
            var (compare, slot, value) = StrongTypeModel.ProfileMemberOf(defaulted, m);
            if (compare is Compare.Value || slot is StrongTypeModel.ProfileKeySlot.Value)
                Assert.True(Equals(value, StrongTypeModel.ProfileMemberOf(written, m).Value), m.ToString());
        }
    }
}
