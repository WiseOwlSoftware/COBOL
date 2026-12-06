// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Binding;

/// <summary>
/// The census witness of kb/Work PB6849: <c>Carrier.KeyText</c> of every PICTURE profile the binder can build equals the text
/// the C# type name <c>PicInfo.ClrType</c> gave BEFORE the carrier became a typed fact. The golden
/// (<c>TestData/carrier/carrier-census.txt</c>) was captured once from <c>ClrType</c> at the commit before the change; a change
/// of a spelling here changes every type-identity key a separately compiled program already carries (§2023:14.8.2.2).
/// </summary>
public sealed class CarrierKeyTextDriftTests
{
    private static readonly string GoldenPath = Path.Combine(
        TestRepo.Root, "tests", "WiseOwl.Cobol.Tests.Unit", "TestData", "carrier", "carrier-census.txt");

    /// <summary>One line per profile: the profile's coordinates, a tab, the carrier's text.</summary>
    internal static IEnumerable<(string Id, PicInfo Pic)> Census()
    {
        int[] digits = [1, 4, 9, 18, 19, 31, 38];
        foreach (PicCategory category in Enum.GetValues<PicCategory>())
        foreach (Usage usage in Enum.GetValues<Usage>())
        foreach (int d in digits)
        foreach (int scale in new[] { 0, 2 })
        foreach (bool signed in new[] { false, true })
        {
            var pic = new PicInfo(category, usage, Length: d, Digits: d, Scale: scale, Signed: signed);
            yield return ($"{category}/{usage}/d{d}/s{scale}/{(signed ? "S" : "U")}", pic);
        }
        foreach (var obj in new[]
        {
            ObjectRefDescriptor.Universal,
            ObjectRefDescriptor.ObjectClass("my-class"),
            ObjectRefDescriptor.ObjectClass("my-class", factory: true),
            ObjectRefDescriptor.ObjectClass("my-class", only: true) with { Carried = true },
            ObjectRefDescriptor.ObjectClass("my-class", factory: true) with { Carried = true },
            ObjectRefDescriptor.ObjectClass("my-class") with { ClrName = "global::Ext.Imported" },
            ObjectRefDescriptor.Interface("my-iface"),
            ObjectRefDescriptor.ActiveClass("my-class"),
            ObjectRefDescriptor.ActiveClass(null),
        })
            yield return ($"ObjectReference/{obj.Kind}/{obj.Name}/f{obj.Factory}/o{obj.Only}/c{obj.Carried}",
                new PicInfo(PicCategory.ObjectReference, Usage.ObjectReference, 8, 0, 0, false) { ObjectRef = obj });
    }

    private static string Render(Func<PicInfo, string> text)
    {
        var sb = new StringBuilder();
        foreach (var (id, pic) in Census()) sb.Append(id).Append('\t').Append(text(pic)).Append('\n');
        return sb.ToString();
    }

    [Fact]
    public void CaptureGolden()
    {
        if (Environment.GetEnvironmentVariable("WISEOWL_CAPTURE_CARRIER_CENSUS") != "1") return;
        Directory.CreateDirectory(Path.GetDirectoryName(GoldenPath)!);
        File.WriteAllText(GoldenPath, Render(p => p.ClrType));
    }
}
