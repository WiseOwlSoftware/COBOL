// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ ONLY THE NAMED CODEGEN SITES DECODE A NUMERIC IMAGE THROUGH A RUNTIME LANE.
/// <c>NumericRenderer.WindowedNum</c> is THE reader of a windowed leaf's value, and <c>NumericRenderer.CarrierOfImage</c>
/// THE crossing decode of a native carrier from its item's storage image; a table-SORT comparer carrying a private
/// SIGNED-only copy of the first would miss a lane added to the one reader. Each other file
/// listed decodes for a different job and says why at its call site: the codecs that BUILD the image (a record struct's,
/// and a .NET host's published record's, which decodes the image the activated program left for its host,
/// DESIGN-external-repository §4.3), two STORE-side re-derivations (INSPECT's sign, SET's INDEX augment) that are not
/// sending reads of a numeric value, and the OPTIONS INITIALIZE background (InitialStateBackground), which seeds a native
/// float carrier from its fill image. Any other emitter that needs a value or a carrier from an image
/// asks one of the two readers (an overlapping MOVE's in-place store asks <c>CarrierOfImage</c>). The
/// operand text of a non-zoned windowed leaf (<c>OperandText.NonTextBytes</c>) and a float item's content copy
/// (<c>NumericRenderer.FloatCarrierRead</c>) ask the first and only FORMAT its value, so a lane added to
/// the one reader reaches both.
/// <para>A DRIFT test by name, so the drift-rule index (<c>scripts/spec/drift_rules.py</c>) reads its back-end scope and
/// the gate runs it for every change, as it runs the whole population. Kept inside <c>SortNumericKeyLaneTests</c> it
/// would be in no index, so a change it governs would meet it late, at a whole gate or only in a Linux leg.</para></summary>
[Trait("Sweep", "tree")]
public sealed class NumericImageDecodeSiteDriftTests
{
    /// <summary>The files allowed to call a runtime image-decode lane, each for the job the class summary names.</summary>
    private static readonly HashSet<string> Allowed = new(StringComparer.Ordinal)
    {
        "RuntimeApi.cs", "NumericRenderer.cs", "GroupImageCodec.cs", "InspectEmitter.cs",
        "SetEmitter.cs", "InitialStateBackground.cs", "PublishedRecordEmitter.cs",
    };

    private static readonly Regex Decode = new(@"\bNumParseImage(U128|Float|U)?\(", RegexOptions.Compiled);

    [Fact]
    public void OnlyTheNamedSites_DecodeANumericImage()
    {
        string codegen = TestRepo.Src("WiseOwl.Cobol.Lowering");
        Assert.True(Directory.Exists(codegen), $"The C# back end moved: {codegen} is not a directory.");
        var offenders = new List<string>();
        foreach (string file in Directory.EnumerateFiles(codegen, "*.cs", SearchOption.AllDirectories))
        {
            if (Allowed.Contains(Path.GetFileName(file))) continue;
            string[] lines = File.ReadAllLines(file);
            for (int i = 0; i < lines.Length; i++)
            {
                string code = lines[i].TrimStart();
                if (code.StartsWith("//", StringComparison.Ordinal)) continue;
                if (Decode.IsMatch(code)) offenders.Add($"{Path.GetRelativePath(codegen, file)}:{i + 1}: {code}");
            }
        }
        Assert.True(offenders.Count == 0,
            "A numeric image is decoded outside the named sites — read a windowed leaf's value through "
            + "NumericRenderer.WindowedNum, or a native carrier from its storage image through "
            + "NumericRenderer.CarrierOfImage (kb/Work PB186):\n" + string.Join("\n", offenders));
    }

    /// <summary>The emit tree's twin of the rule: a converted family that needs a windowed fixed-point leaf's value asks <c>NumValue.OfImage</c>, the tree's one windowed
    /// reader (kb/Work PB6874, PB6886), and names no fixed-point image decode of its own. <c>PublishedRecordEmitter.cs</c> decodes a host's published record, the job the
    /// class summary names.</summary>
    [Fact]
    public void OnlyTheTreesOneWindowedReader_DecodesAFixedPointImageAsNodes()
    {
        var allowed = new HashSet<string>(StringComparer.Ordinal) { "NumValue.cs", "PublishedRecordEmitter.cs" };
        var treeDecode = new Regex(@"\bRuntimeRefs\.CobolNum\.ParseImage(U128)?(Sending)?\b", RegexOptions.Compiled);
        string codegen = TestRepo.Src("WiseOwl.Cobol.Lowering");
        var offenders = new List<string>();
        foreach (string file in Directory.EnumerateFiles(codegen, "*.cs", SearchOption.AllDirectories))
        {
            if (allowed.Contains(Path.GetFileName(file))) continue;
            string[] lines = File.ReadAllLines(file);
            for (int i = 0; i < lines.Length; i++)
            {
                string code = lines[i].TrimStart();
                if (code.StartsWith("//", StringComparison.Ordinal)) continue;
                if (treeDecode.IsMatch(code)) offenders.Add($"{Path.GetRelativePath(codegen, file)}:{i + 1}: {code}");
            }
        }
        Assert.True(offenders.Count == 0, "A fixed-point image is decoded as nodes outside NumValue.OfImage:\n" + string.Join("\n", offenders));
        Assert.Contains("RuntimeRefs.CobolNum.ParseImageSending", File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Lowering", "Emit", "NumValue.cs")));
    }

    /// <summary>The two windowed readers that only format a value, the operand text and the float content copy, ask
    /// <c>NumericRenderer.WindowedNum</c> for it as a <c>WindowedRead.Content</c> read and spell no decode of their own
    /// (<c>OperandText.cs</c> is no allowed decode site above, so its spelling a lane would be red there).</summary>
    [Fact]
    public void TheTextAndContentReads_AskTheOneWindowedReader()
    {
        string text = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Lowering", "Emit", "OperandText.cs"));
        Assert.Contains("NumericRenderer.WindowedNum(PlaceRenderer.Read(p), p.Item, pic, sending, WindowedRead.Content)", text);
        string renderer = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Lowering", "Emit", "NumericRenderer.cs"));
        Match carrierRead = Regex.Match(renderer, @"internal static string FloatCarrierRead\(Place p, SendingRef sending\)(?<b>[^;]*);");
        Assert.True(carrierRead.Success, "NumericRenderer.FloatCarrierRead is no longer recognizable");
        Assert.Contains("WindowedNum(PlaceRenderer.Read(p), p.Item, p.Item.Pic!, sending, WindowedRead.Content)", carrierRead.Groups["b"].Value);
        Assert.DoesNotMatch(Decode, carrierRead.Groups["b"].Value);
    }
}
