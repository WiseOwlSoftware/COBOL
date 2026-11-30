// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE VALUES LAYER REACHES NO HIGHER LAYER THROUGH AN AMBIENT FACADE BEYOND ITS MEASURED USES (kb/Work PB6247;
/// docs/rearchitecture/DESIGN-architecture-review.md §8.3 (7), "The values layer's raise contract").
///
/// <para>The runtime's layer order is values ← exceptions ← control (DESIGN-runtime-library §2): a value kernel never names
/// a higher layer. Today the kernels raise through the static <c>ExceptionState</c> facade and <c>LocaleCollation</c> reads
/// <c>RunUnit.Current</c>, both a read of the control layer's ambient run unit. The decided route (the values layer's own
/// raise contract, implemented by the engine and handed down by the caller) lands with Cut 3 (kb/Work PB2349), which
/// introduces the captured run unit's handle the emitted call passes. Until then this ratchet holds the line: each
/// <c>Values/</c> file names <c>ExceptionState.</c> or <c>RunUnit.</c> at most its measured count of times (comment lines
/// excluded), a file absent here names neither, and a count that falls is lowered here in the same change.</para>
/// </summary>
public sealed class ValuesLayerRaiseDriftTests
{
    /// <summary>The measured uses at 2026-11-30, per file under <c>src/WiseOwl.Cobol.Runtime/Values</c>.</summary>
    private static readonly Dictionary<string, int> Measured = new(StringComparer.Ordinal)
    {
        ["CobolPosition.cs"] = 3,
        [Path.Combine("Numeric", "CobolEdit.Float.cs")] = 3,
        [Path.Combine("Numeric", "CobolEdit.cs")] = 2,
        [Path.Combine("Numeric", "CobolFloat.cs")] = 5,
        [Path.Combine("Numeric", "CobolLocaleEdit.cs")] = 3,
        [Path.Combine("Numeric", "CobolNum.Image.cs")] = 6,
        [Path.Combine("Numeric", "CobolNum.cs")] = 2,
        [Path.Combine("Tables", "CobolDynTable.cs")] = 4,
        [Path.Combine("Tables", "CobolIndex.cs")] = 5,
        [Path.Combine("Tables", "CobolTable.cs")] = 4,
        [Path.Combine("Text", "CobolBool.cs")] = 2,
        [Path.Combine("Text", "CobolCollation.cs")] = 1,
        [Path.Combine("Text", "CobolDynString.cs")] = 5,
        [Path.Combine("Text", "CobolString.cs")] = 3,
        [Path.Combine("Text", "LocaleCollation.cs")] = 5,
        [Path.Combine("Text", "StorageByte.cs")] = 1,
    };

    private static readonly Regex Ambient = new(@"\b(?:ExceptionState|RunUnit)\.", RegexOptions.Compiled);

    [Fact]
    public void NoValuesFileReachesUpBeyondItsMeasuredUses()
    {
        string root = TestRepo.Src("WiseOwl.Cobol.Runtime", "Values");
        var over = new List<string>();
        var fell = new List<string>();
        int files = 0;
        foreach (string file in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            files++;
            string rel = Path.GetRelativePath(root, file);
            int n = File.ReadAllLines(file).Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal))
                .Sum(l => Ambient.Matches(l).Count);
            int allowed = Measured.GetValueOrDefault(rel);
            if (n > allowed) over.Add($"{rel}: {n} (measured {allowed})");
            else if (n < allowed) fell.Add($"{rel}: {n} (measured {allowed})");
        }
        Assert.True(files > 0, $"no source under {root}: the scan must follow the values layer");
        Assert.True(over.Count == 0,
            "a Values/ file reaches the control layer's ambient run unit (ExceptionState. or RunUnit.) more than its measured "
            + "count: raise through the values layer's own contract handed down by the caller (DESIGN-architecture-review §8.3 (7); "
            + "kb/Work PB6247), never a new ambient read:\n  " + string.Join("\n  ", over));
        Assert.True(fell.Count == 0,
            "a Values/ file now reaches up fewer times than measured: lower its count here so the ratchet holds the gain:\n  "
            + string.Join("\n  ", fell));
    }
}
