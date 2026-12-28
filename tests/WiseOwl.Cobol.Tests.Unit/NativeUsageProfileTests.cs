// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Native arithmetic applies to a formal parameter "described with usage binary-char, binary-short, binary-long, binary-double, float-short, float-long, or
/// float-extended" (§2002:8.8.1.3, §2014:8.8.1.3). The compiler reads that from the usage; the activation boundary, which has only the formal's profile, from what the
/// profile says of the container. The two answers are one for every numeric description.</summary>
public sealed class NativeUsageProfileTests
{
    [Fact]
    public void TheProfileOfAnItem_TellsANativeUsage_AsItsUsageDoes()
    {
        List<string> wrong = [];
        int native = 0;
        foreach (PicInfo pic in Descriptions())
        {
            bool expected = NativeOperands.IsNativeOperand(pic);
            if (expected) native++;
            if (ProfileOf(pic).IsNativeUsage != expected) wrong.Add($"{pic.Usage} {(pic.Signed ? "S" : "")}9({pic.Digits}): {!expected}");
        }
        Assert.Empty(wrong);
        Assert.Equal(13, native);   // the five floating-point words, and the four binary ones signed and unsigned
    }

    private static IEnumerable<PicInfo> Descriptions()
    {
        foreach (Usage usage in new[] { Usage.Float, Usage.Double, Usage.FloatShort, Usage.FloatLong, Usage.FloatExtended, Usage.FloatBinary32, Usage.FloatBinary64 })
            yield return PicInfo.FloatItem(usage);
        foreach (bool signed in new[] { true, false })
        {
            foreach (Usage usage in new[] { Usage.BinaryChar, Usage.BinaryShort, Usage.BinaryLong, Usage.BinaryDouble }) yield return PicInfo.BinaryItem(usage, signed);
            foreach (Usage usage in new[] { Usage.Display, Usage.National, Usage.Binary, Usage.Computational, Usage.Comp5, Usage.Packed })
                for (int digits = 1; digits <= 31; digits++)
                    foreach (int scale in new[] { 0, digits })
                        yield return new PicInfo(PicCategory.Numeric, usage, Length: digits, Digits: digits, Scale: scale, Signed: signed);
        }
    }

    private static NumProfile ProfileOf(PicInfo pic)
    {
        object profile = RuntimeHelpers.GetUninitializedObject(typeof(NumProfile));
        foreach ((string member, object value) in pic.ProfileValues(SignEncoding.Ascii)) typeof(NumProfile).GetProperty(member)!.SetValue(profile, value);
        return (NumProfile)profile;
    }
}
