// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;
using Compare = WiseOwl.Cobol.Compiler.Binding.Model.StrongTypeModel.ProfileCompare;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// THE ANALYZED PROFILE READS THE FACTS IT NAMES, AND PROFILES THAT KEY ALIKE COMPARE ALIKE.
/// §2023:8.5.3.1's PICTURE / SIGN / USAGE conjunct is answered by <c>StrongTypeModel.SameAnalyzedProfile</c>, and the
/// type-identity key two separately compiled programs compare (§2023:14.8.2.2) renders the same facts. Both read
/// <see cref="StrongTypeModel.AnalyzedProfile"/> through <see cref="StrongTypeModel.ProfileMemberOf"/>; these tests hold
/// each entry to the <see cref="PicInfo"/> member it names and the comparison to the key.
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
