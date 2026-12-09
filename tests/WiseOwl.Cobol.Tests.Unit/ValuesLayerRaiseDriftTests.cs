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
    /// <summary>The measured uses at 2026-11-30, per file under <c>src/WiseOwl.Cobol.Runtime/Values</c>, keyed by its relative path
    /// without the <c>.cs</c> extension.</summary>
    private static readonly Dictionary<string, int> Measured = new(StringComparer.Ordinal)
    {
        ["CobolPosition"] = 3,
        [Path.Combine("Numeric", "CobolEdit.Float")] = 3,
        [Path.Combine("Numeric", "CobolEdit")] = 2,
        [Path.Combine("Numeric", "CobolFloat")] = 5,
        [Path.Combine("Numeric", "CobolLocaleEdit")] = 3,
        [Path.Combine("Numeric", "CobolNum.Image")] = 6,
        [Path.Combine("Numeric", "CobolNum")] = 2,
        [Path.Combine("Tables", "CobolDynTable")] = 4,
        [Path.Combine("Tables", "CobolIndex")] = 5,
        [Path.Combine("Tables", "CobolTable")] = 4,
        [Path.Combine("Text", "CobolBool")] = 2,
        [Path.Combine("Text", "CobolCollation")] = 1,
        [Path.Combine("Text", "CobolDynString")] = 5,
        [Path.Combine("Text", "CobolString")] = 3,
        [Path.Combine("Text", "LocaleCollation")] = 5,
        [Path.Combine("Text", "StorageByte")] = 1,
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
            string rel = Path.ChangeExtension(Path.GetRelativePath(root, file), null);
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
