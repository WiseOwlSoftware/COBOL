// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The StorageForm agreement HARNESS — the bind-and-check half, held in ONE non-generic type so the crafted
/// cases, the sixteen NIST-corpus partitions and <see cref="StringCarrierDriftTests"/> share it rather than duplicating it.
/// <para>⛔ WHAT IT CHECKS: every elementary item the binder reaches is classified (it has a
/// <see cref="StorageForm"/>), and its form agrees with the ONE carrier decision — a leaf is
/// <see cref="DataItem.IsStringCarrier"/> exactly when its form holds characters (<see cref="StorageForm.CharImage"/>, a
/// Tier-B window, a DYNAMIC LENGTH string, or a dynamic table of one). The two are written by different code: the form by
/// <c>StorageFormPass.BaseElementary</c>'s category switch and the promotion, the carrier by
/// <see cref="PicInfo.IsStringCarrier"/>'s category list and the form's numeric projection. The pass once carried a
/// second, test-only spelling of the item's .NET type and character-image fact (identities #2 and #4 of the PHASE-05
/// prove-then-delete gate); it disagreed with <see cref="DataItem.Carrier"/> on the unsigned-binary carriers
/// (<c>ulong</c>, <c>UInt128</c>) and is deleted, so the oracle here is the form's character-ness, not a type name.</para>
/// </summary>
internal static class StorageFormEquivalence
{
    /// <summary>Bind <paramref name="source"/> via the full pipeline and assert zero StorageForm divergences.</summary>
    internal static void VerifySource(string source, int dialect)
    {
        var (divergences, ok) = WithSourceFile(source, path => Analyze(path, dialect));
        Assert.True(ok, $"frontend failed to parse the crafted source");
        Assert.True(divergences.Count == 0,
            $"{divergences.Count} StorageForm divergence(s):\n" + string.Join("\n", divergences.Take(10)));
    }

    /// <summary>Bind <paramref name="source"/> via the full pipeline and return every elementary item the binder reached.</summary>
    internal static List<DataItem> BindElementaryItems(string source, int dialect) =>
        WithSourceFile(source, path =>
        {
            var results = Bind(path, dialect, nistTestName: null);
            Assert.True(results is not null, "frontend failed to parse the crafted source");
            return results.SelectMany(ItemsOf).Where(i => i.IsElementary).ToList();
        });

    private static T WithSourceFile<T>(string source, Func<string, T> body)
    {
        string path = Path.Combine(Path.GetTempPath(), "cn_sf_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, source);
        try { return body(path); }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>Bind one .cob file and return (divergences, parsed-ok). A program that fails the FRONTEND (parse /
    /// missing COPY) is skipped (parsed-ok=false) — it exercises no StorageForm.</summary>
    /// <param name="path">The absolute path of the program.</param>
    /// <param name="dialect">The edition bound at, as its year (85 for COBOL-85).</param>
    /// <param name="nistTestName">A NIST CCVS program is read as the NIST harness reads it (<c>--nist</c>): its
    /// column-7 letters are CCVS conventions only in that dialect, never §2023:6.2.2 indicators.</param>
    internal static (List<string> Divergences, bool Ok) Analyze(string path, int dialect, string? nistTestName = null)
    {
        if (Bind(path, dialect, nistTestName) is not { } results) return ([], false);
        var divergences = new List<string>();
        foreach (var item in results.SelectMany(ItemsOf))
            if (Divergence(item) is { } d) divergences.Add(d);
        return (divergences, true);
    }

    /// <summary>Bind one .cob file through the FULL <c>CompilationGroupBinder.Bind</c> path (the group tail runs
    /// <c>StorageFormPass</c>); null when the frontend fails.</summary>
    private static List<DataBindResult>? Bind(string path, int dialect, string? nistTestName)
    {
        var diags = new DiagnosticBag();
        // Resolve the NIST COPY library the SM/COPY suite needs (sibling copylib/, the CLI convention).
        string[] copyPaths = Path.GetDirectoryName(Path.GetFullPath(path)) is { } srcDir
            && Path.GetFullPath(Path.Combine(srcDir, "..", "copylib")) is { } copylib && Directory.Exists(copylib) ? [copylib] : [];
        var frontend = new FrontendDriver(new FrontendOptions
        {
            // A NIST CCVS program is fixed form; a crafted source is a test's own text.
            InitialFormat = nistTestName is null ? TestSourceFormat.Inline : InitialReferenceFormat.Fixed,
            Edition = EditionInfo.Of(dialect), NistTestName = nistTestName, CopySearchPaths = copyPaths,
        });
        var parsed = frontend.Parse(path, diags);
        var tree = parsed.Tree;
        if (tree is null || diags.HasErrors) return null;

        var edition = new EditionContext(EditionInfo.Of(dialect, permissive: false));
        var bound = new CompilationGroupBinder().Bind(tree, edition, parsed.Directives);
        return [.. bound.Units.Select(u => u.Data)
            .Concat(bound.ClassUnits.SelectMany(c => new[] { c.Data, c.FactoryData }))];
    }

    /// <summary>Every item under a unit's roots and its report print items (synthetic items off the roots, which carry
    /// image promotions too), each once.</summary>
    private static IEnumerable<DataItem> ItemsOf(DataBindResult data)
    {
        var visited = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        var printItems = data.Reports.Declared.SelectMany(r => r.Groups).SelectMany(g => g.Lines)
            .SelectMany(l => l.Fields).Select(f => f.PrintItem);
        foreach (var root in data.Forest.Roots.Concat(printItems))
            foreach (var item in RecordTree.SelfAndDescendantsOf(root))
                if (visited.Add(item)) yield return item;
    }

    /// <summary>The one divergence an item can show, or null: an elementary item with no form, or a form whose
    /// character-ness disagrees with the carrier decision.</summary>
    private static string? Divergence(DataItem item)
    {
        if (!item.IsElementary) return null;
        if (item.Storage is not { } form) return $"NO-STORAGE: {Desc(item)}";
        return HoldsCharacters(form) == item.IsStringCarrier ? null
            : $"CARRIER: {Desc(item)} form={form.GetType().Name} IsStringCarrier={item.IsStringCarrier} Carrier={item.Carrier.KeyText}";
    }

    private static bool HoldsCharacters(StorageForm form) => form switch
    {
        StorageForm.CharImage or StorageForm.TierBWindow or StorageForm.DynamicString => true,
        StorageForm.DynamicTable table => HoldsCharacters(table.Element),
        _ => false,
    };

    private static string Desc(DataItem item) =>
        $"{item.CobolName ?? "FILLER"}#{item.Uid} (pic={item.Pic?.Category.ToString() ?? "group"}/{item.Pic?.Usage.ToString() ?? "-"})";

    /// <summary>The NIST corpus as theory rows — one row per program path, ordered so the partition stride is
    /// stable across runs.</summary>
    internal static IEnumerable<object[]> NistPrograms()
    {
        string dir = TestRepo.Nist("programs");
        Assert.True(Directory.Exists(dir), $"NIST corpus dir not found: {dir}");
        return Directory.GetFiles(dir, "*.cob").OrderBy(p => p, StringComparer.Ordinal)
            .Select(p => new object[] { p });
    }

    internal const string WholeGroupMove = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. WGM.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 GRP.
           05 A PIC 9(4).
           05 B PIC X(3).
        01 DEST PIC X(7).
        PROCEDURE DIVISION.
        MAIN.
            MOVE GRP TO DEST.
            STOP RUN.
        """;

    internal const string FixedOccursUnderWholeGroup = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. FOW.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 GRP.
           05 T PIC 9(2) OCCURS 3 TIMES.
        01 DEST PIC X(6).
        PROCEDURE DIVISION.
        MAIN.
            MOVE GRP TO DEST.
            STOP RUN.
        """;

    internal const string SignSeparate = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SGS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 GRP.
           05 S PIC S9(4) SIGN LEADING SEPARATE.
           05 F PIC X(2).
        01 DEST PIC X(7).
        PROCEDURE DIVISION.
        MAIN.
            MOVE GRP TO DEST.
            STOP RUN.
        """;

    internal const string MixedNativeUsages = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MNU.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 WS.
           05 N1 PIC 9(4).
           05 N2 PIC 9(6) COMP.
           05 N3 PIC 9(8) COMP-3.
           05 N4 COMP-1.
           05 N5 PIC S9(18).
           05 A1 PIC X(5).
        PROCEDURE DIVISION.
        MAIN.
            DISPLAY N1 N2 N3 N4 N5 A1.
            STOP RUN.
        """;

    internal const string RedefinesView = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RDV.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 REC.
           05 PART-A PIC X(6).
           05 PART-B REDEFINES PART-A.
              10 P1 PIC 9(3).
              10 P2 PIC X(3).
        PROCEDURE DIVISION.
        MAIN.
            MOVE "ABCDEF" TO PART-A.
            DISPLAY P1.
            STOP RUN.
        """;
}

/// <summary>
/// The StorageForm agreement gate (a prove-then-delete gate): every
/// elementary item is classified and its <see cref="StorageForm"/> agrees with the one carrier decision
/// (<see cref="StorageFormEquivalence"/>). Drives the FULL <c>CompilationGroupBinder.Bind</c> path (whose group tail runs
/// <c>StorageFormPass</c>: the promotion and the classification), NOT the bare
/// <c>DataBinder.Bind</c>, which skips the middle-end passes.
/// <para>This class holds the CRAFTED cases only; the corpus-wide sweep is the partitioned
/// <see cref="StorageFormNistEquivalenceTestsBase{TSlot}"/> below.</para>
/// </summary>
public sealed class StorageFormEquivalenceTests
{
    [Theory]
    // A whole-group MOVE promotes the group's numeric-DISPLAY leaf to its string image (§2023:14.9.25.4 GR4) — Storage must be
    // CharImage(Numeric), and the leaf string-carried.
    [InlineData(StorageFormEquivalence.WholeGroupMove)]
    // A fixed-OCCURS numeric-DISPLAY element under a whole group is promoted per occurrence (element type string[]).
    [InlineData(StorageFormEquivalence.FixedOccursUnderWholeGroup)]
    // SIGN IS SEPARATE adds a character position — the amended NativeInt.Width (digits + 1) must reproduce ImageWidth.
    [InlineData(StorageFormEquivalence.SignSeparate)]
    // Mixed native usages NOT under a whole group stay native (NativeInt/NativeFloat), a group summing their widths.
    [InlineData(StorageFormEquivalence.MixedNativeUsages)]
    // A REDEFINES view (Tier classification → TierBWindow / CharImage) — each member's form agrees with its carrier.
    [InlineData(StorageFormEquivalence.RedefinesView)]
    public void CraftedCases(string source) => StorageFormEquivalence.VerifySource(source, 2002);
}

/// <summary>
/// The corpus-wide half of the StorageForm agreement gate: every NIST program binds through the full pipeline and must
/// show zero divergences between an elementary item's form and its carrier decision.
/// </summary>
/// <remarks>
/// ⛔ THIS SWEEP IS PARTITIONED — see <see cref="TestPartitioning"/> (plan §11 A13). As ONE test it took
/// <b>171.5 s</b> on the battery #41 trx and <i>was</i> the Unit assembly's entire 171 s wall clock while 31 cores
/// idled (the leg's average concurrency was 1.9x). Splitting it eight ways put each collection at ≈21 s, below
/// the leg's next-largest class (<c>GrammarDiagramGeneratorDriftTests</c>, 35.7 s, a single indivisible test).
/// <para>⚠ THE POPULATION ASSERTION SURVIVES THE SPLIT, and that is deliberate — a MISSING observation is not a
/// negative one. The whole-corpus form asserted <c>parsed &gt;= 50</c>, i.e. that the sweep actually bound
/// programs rather than skipping all of them; each partition now asserts its PROPORTIONAL share of that bar
/// (rounded UP), so the partitions together still prove ≥50 programs were bound. A partition that silently
/// stopped parsing goes RED instead of green-and-empty.</para>
/// </remarks>
/// <typeparam name="TSlot">This partition's slot.</typeparam>
public abstract class StorageFormNistEquivalenceTestsBase<TSlot>
    where TSlot : ITestPartitionSlot
{
    /// <summary>Partition count, chosen from the MEASURED serial cost: about 21 s per collection when the
    /// serial run is split eight ways, but 131 s for the slowest of the eight under a loaded gate, so sixteen
    /// partitions put the slowest near 65 s.</summary>
    public const int Partitions = 16;

    /// <summary>The whole-corpus parse bar the unpartitioned sweep asserted, apportioned below.</summary>
    private const int WholeCorpusMinParsed = 50;

    [PartitionedRowSource(nameof(NistPrograms))]
    public static IEnumerable<object[]> AllNistPrograms() => StorageFormEquivalence.NistPrograms();

    /// <summary>This partition's share of the NIST corpus.</summary>
    public static IEnumerable<object[]> NistPrograms() =>
        TestPartitioning.SliceRows<TSlot>(AllNistPrograms(), Partitions);

    [Fact]
    public void NistCorpus_StorageFormAgreesWithCarrier()
    {
        var slice = NistPrograms().Select(r => (string)r[0]).ToList();
        int total = AllNistPrograms().Count();
        Assert.NotEmpty(slice);

        int parsed = 0;
        var allDivergences = new List<string>();
        foreach (string p in slice)
        {
            var (divergences, ok) = StorageFormEquivalence.Analyze(p, 85, Path.GetFileNameWithoutExtension(p));
            if (!ok) continue;
            parsed++;
            allDivergences.AddRange(divergences.Select(d => $"{Path.GetFileName(p)}: {d}"));
        }

        // This partition's proportional share of the whole-corpus `parsed >= 50` bar, rounded UP so the
        // partitions together are never weaker than the sweep they replaced.
        int minParsed = ((WholeCorpusMinParsed * slice.Count) + total - 1) / total;
        Assert.True(parsed >= minParsed,
            $"expected ≥{minParsed} of this partition's {slice.Count} NIST programs to parse, got {parsed}");
        Assert.True(allDivergences.Count == 0,
            $"{allDivergences.Count} StorageForm divergence(s) across {parsed} NIST programs:\n"
            + string.Join("\n", allDivergences.Take(15)));
    }
}

// ⛔ THE SIXTEEN PARTITIONS — each its own xUnit collection. TestPartitionAudit proves they cover the corpus
// exactly once; a deleted partition class silently drops a sixteenth of the NIST corpus from this gate without it.

/// <summary>StorageForm NIST partition 0 of
/// <see cref="StorageFormNistEquivalenceTestsBase{TSlot}.Partitions"/>.</summary>
public sealed class StorageFormNistEquivalenceTests_P0 : StorageFormNistEquivalenceTestsBase<Slot0>;

/// <summary>StorageForm NIST partition 1.</summary>
public sealed class StorageFormNistEquivalenceTests_P1 : StorageFormNistEquivalenceTestsBase<Slot1>;

/// <summary>StorageForm NIST partition 2.</summary>
public sealed class StorageFormNistEquivalenceTests_P2 : StorageFormNistEquivalenceTestsBase<Slot2>;

/// <summary>StorageForm NIST partition 3.</summary>
public sealed class StorageFormNistEquivalenceTests_P3 : StorageFormNistEquivalenceTestsBase<Slot3>;

/// <summary>StorageForm NIST partition 4.</summary>
public sealed class StorageFormNistEquivalenceTests_P4 : StorageFormNistEquivalenceTestsBase<Slot4>;

/// <summary>StorageForm NIST partition 5.</summary>
public sealed class StorageFormNistEquivalenceTests_P5 : StorageFormNistEquivalenceTestsBase<Slot5>;

/// <summary>StorageForm NIST partition 6.</summary>
public sealed class StorageFormNistEquivalenceTests_P6 : StorageFormNistEquivalenceTestsBase<Slot6>;

/// <summary>StorageForm NIST partition 7.</summary>
public sealed class StorageFormNistEquivalenceTests_P7 : StorageFormNistEquivalenceTestsBase<Slot7>;

/// <summary>StorageForm NIST partition 8.</summary>
public sealed class StorageFormNistEquivalenceTests_P8 : StorageFormNistEquivalenceTestsBase<Slot8>;

/// <summary>StorageForm NIST partition 9.</summary>
public sealed class StorageFormNistEquivalenceTests_P9 : StorageFormNistEquivalenceTestsBase<Slot9>;

/// <summary>StorageForm NIST partition 10.</summary>
public sealed class StorageFormNistEquivalenceTests_P10 : StorageFormNistEquivalenceTestsBase<Slot10>;

/// <summary>StorageForm NIST partition 11.</summary>
public sealed class StorageFormNistEquivalenceTests_P11 : StorageFormNistEquivalenceTestsBase<Slot11>;

/// <summary>StorageForm NIST partition 12.</summary>
public sealed class StorageFormNistEquivalenceTests_P12 : StorageFormNistEquivalenceTestsBase<Slot12>;

/// <summary>StorageForm NIST partition 13.</summary>
public sealed class StorageFormNistEquivalenceTests_P13 : StorageFormNistEquivalenceTestsBase<Slot13>;

/// <summary>StorageForm NIST partition 14.</summary>
public sealed class StorageFormNistEquivalenceTests_P14 : StorageFormNistEquivalenceTestsBase<Slot14>;

/// <summary>StorageForm NIST partition 15.</summary>
public sealed class StorageFormNistEquivalenceTests_P15 : StorageFormNistEquivalenceTestsBase<Slot15>;
