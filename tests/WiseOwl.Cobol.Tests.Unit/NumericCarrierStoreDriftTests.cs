// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ A NUMERIC CARRIER VALUE IS STORED IN ITS RECEIVER'S STORAGE FORM BY ONE FUNCTION (kb/Work PB3236). Whether a
/// receiver holds its storage image (an image-stored leaf, an identity-coded window, a numeric item viewed as its bytes) is
/// <c>PlaceRenderer.HoldsNumericImage</c>, the store of a native carrier into a place is <c>PlaceRenderer.WriteCarrier</c>, the
/// same answer for an item rather than a place is <c>NumericRenderer.StorageFormOf</c>, and the float-or-fixed encoder choice
/// is <c>NumericRenderer.ImageOfCarrier</c>. Fourteen verb-emitter sites used to ask the question themselves with four different
/// predicates (StoreAsImage alone, with a REDEFINES view, with the numeric-image place) and two encoder spellings, so a storage
/// form added to one predicate silently missed the others. No file of the C# emitters (WiseOwl.Cobol.Lowering) but those two owners may decide an encode on the
/// image-stored flag.</summary>
[Trait("Sweep", "tree")]
public sealed class NumericCarrierStoreDriftTests
{
    /// <summary>The owners of the store decision and the encoder choice, and the group image codec, which BUILDS a record's
    /// image from its native members (an image-stored member is already its image) and so asks the flag for a different job.</summary>
    private static readonly HashSet<string> Owners = new(StringComparer.Ordinal)
    {
        "PlaceRenderer.cs", "NumericRenderer.cs", "GroupImageCodec.cs",
    };

    /// <summary>A conditional on the image-stored flag whose arms encode a carrier: the statement from a <c>StoreAsImage</c> read
    /// to its end (<c>;</c>) holding a <c>?</c> and an image encoder.</summary>
    private static readonly Regex Decision = new(
        @"StoreAsImage\b[^;]*?\?[^;]*?\b(NumFormatImage(Float)?|ImageOfCarrier)\(", RegexOptions.Compiled | RegexOptions.Singleline);

    /// <summary>The image encoder's float-or-fixed choice restated: a float test whose arms are the two encode lanes.</summary>
    private static readonly Regex EncoderChoice = new(
        @"IsFloat\s*\?\s*RuntimeApi\.NumFormatImageFloat\([^;]*?:\s*RuntimeApi\.NumFormatImage\(", RegexOptions.Compiled | RegexOptions.Singleline);

    [Fact]
    public void OnlyTheOwners_DecideACarriersStorageForm()
    {
        string codegen = TestRepo.Src("WiseOwl.Cobol.Lowering");
        Assert.True(Directory.Exists(codegen), $"the C# emitters moved: {codegen} is not a directory.");
        var offenders = new List<string>();
        int scanned = 0;
        foreach (string file in Directory.EnumerateFiles(codegen, "*.cs", SearchOption.AllDirectories))
        {
            if (Owners.Contains(Path.GetFileName(file))) continue;
            scanned++;
            string code = WithoutLineComments(File.ReadAllText(file));
            foreach (Regex rule in new[] { Decision, EncoderChoice })
                foreach (Match m in rule.Matches(code))
                    offenders.Add($"{Path.GetRelativePath(codegen, file)}:{LineOf(code, m.Index)}: {m.Value.Split('\n')[0].Trim()}");
        }
        Assert.True(scanned > 50, $"only {scanned} emitter files scanned: the scan lost its population.");
        Assert.True(offenders.Count == 0,
            "A numeric carrier's storage form is decided outside its owners — store into a place through "
            + "PlaceRenderer.WriteCarrier, convert for an item through NumericRenderer.StorageFormOf, and encode through "
            + "NumericRenderer.ImageOfCarrier (kb/Work PB3236):\n" + string.Join("\n", offenders));
    }

    [Fact]
    public void TheRules_CatchTheShapesTheyForbid()
    {
        Assert.Matches(Decision, "Write(p, p.Item.StoreAsImage\n    ? RuntimeApi.NumFormatImage(v, p.Item.ProfileName)\n    : v);");
        Assert.Matches(Decision, "return target.StoreAsImage ? RuntimeApi.NumFormatImageFloat(raw, prof, s) : raw;");
        Assert.Matches(Decision, "string s = place.Item.StoreAsImage ? NumericRenderer.ImageOfCarrier(r, place.Item) : r;");
        Assert.DoesNotMatch(Decision, "if (item.StoreAsImage) return; string s = RuntimeApi.NumFormatImage(v, prof);");
        Assert.Matches(EncoderChoice, "d.Pic.IsFloat ? RuntimeApi.NumFormatImageFloat(\"__e\", p, s)\n : RuntimeApi.NumFormatImage(\"__e\", p)");
    }

    private static string WithoutLineComments(string text) =>
        Regex.Replace(text, @"^\s*//.*$", "", RegexOptions.Multiline);

    private static int LineOf(string text, int index) => text.AsSpan(0, index).Count('\n') + 1;
}
