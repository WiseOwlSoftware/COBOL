// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Emit;
using Microsoft.CodeAnalysis.Text;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.RepoDrift.Architecture;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ NO PRODUCT DEPENDENCY CROSSES A LAYER THE ARCHITECTURE EDGES FILE DOES NOT ALLOW OR TOLERATE, AND A TOLERATED ROW
/// NEVER GROWS (docs/rearchitecture/DESIGN-architecture-review.md §8.1 "The drift test"): a metadata walk
/// over the built product assemblies (<see cref="TypeReferenceWalk"/>) measures every (outermost authored type,
/// outermost product type) pair, and <c>docs/rearchitecture/architecture-edges.json</c> — the ONE place the layers and
/// their allowed edges are written — must place every product namespace, allow or tolerate every cross-layer pair,
/// list every tolerated pair with the kb/Work notes that remove it, and carry each tolerated row's walk count exactly.
/// The removers' register side (each an open note whose Removes line names the row) is <c>work.py check</c>'s
/// (<c>edges_remover_problems</c>), because no test reads kb/Work (scripts/inert_lane.py).
/// </summary>
/// <remarks>
/// <para>
/// A pair the file does not list fails even when its row's count does not grow (a row-level count
/// would let a pair added inside a tolerated row through with no remover), and a pair the walk does not measure fails too,
/// so the file is the code's current dependency picture and only ever shrinks. The file is the UNOPTIMIZED (Debug)
/// image's measure; on a Release build the walk reads an optimized image, which can lack a reference Debug carries, so
/// there only growth is checked and the ratchet refuses (TypeReferenceWalk's "Two images"). The census record is the second
/// observer over the same file (<see cref="ArchCensusDriftTests.TheNewestRecord_CrossesNoLayerTheEdgesFileDoesNotAllowOrTolerate"/>).
/// </para>
/// <para>
/// Two tool modes run this same checker, never a second copy of it. RATCHET (<c>WISEOWL_COBOL_ARCH_EDGES_RATCHET=1</c>,
/// <see cref="ArchitectureEdges.Ratchet"/>) writes the falls the measurement shows — a vanished pair deleted, a count
/// lowered, the file keyed to the newest census record — and then asserts like the gate does; it never adds a pair or
/// a row, raises a count or names a remover, so a new dependency stays red after it (DESIGN-architecture-review §8.1 "The ratchet and the removers"). WHAT-IF
/// (<c>WISEOWL_COBOL_ARCH_EDGES_WHATIF=&lt;map.json&gt;</c>, <see cref="WhatIf"/>) re-keys the pairs by a planned wave's
/// move map and cut list before they aggregate and fails on any row the wave would grow; a Move/rename or Extract
/// wave's brief records that answer before dispatch.
/// </para>
/// </remarks>
[Trait("Sweep", "tree")]
public sealed class ArchitectureEdgesDriftTests
{
    internal static readonly string EdgesFile = TestRepo.Docs("rearchitecture", "architecture-edges.json");

    internal const string RatchetCommand =
        "WISEOWL_COBOL_ARCH_EDGES_RATCHET=1 dotnet test tests/WiseOwl.Cobol.Tests.RepoDrift --no-build --filter "
        + "FullyQualifiedName~ArchitectureEdgesDriftTests.EveryProductDependency";

    internal const string NewDependencyAdvice =
        "A new cross-layer dependency (a pair or row the file does not list, or a grown count) is a layering defect: depend "
        + "on a lower layer instead. The ratchet never admits one; tolerating it is a decision, made by hand in the change "
        + "that files the kb/Work note removing it and names that note (DESIGN-architecture-review §8.1). A pair or count "
        + "that fell is removed work: ratchet the file (" + RatchetCommand + ").";

    private static readonly Regex SolutionProject = new(
        "^Project\\(\"\\{[0-9A-Fa-f-]+\\}\"\\)\\s*=\\s*\"(?<name>WiseOwl\\.Cobol\\.[^\"]+)\",\\s*\"(?<path>(?<dir>src[\\\\/][^\"]+)[\\\\/][^\"\\\\/]+\\.csproj)\"",
        RegexOptions.Multiline | RegexOptions.NonBacktracking);

    private static readonly Regex AssemblyNameElement = new("<AssemblyName>(?<name>[^<]+)</AssemblyName>", RegexOptions.NonBacktracking);

    private static readonly Lazy<Measurement> Measured = new(Measure);

    [Fact]
    public void EveryProductDependency_IsAllowedOrATolerated_ListedPair()
    {
        Measurement m = Measured.Value;
        using JsonDocument record = CensusRecord.Newest();
        var censusEdges = CensusRecord.NamespaceEdges(record.RootElement);
        var edges = ArchitectureEdges.Load(EdgesFile);

        if (Environment.GetEnvironmentVariable("WISEOWL_COBOL_ARCH_EDGES_RATCHET") == "1")
        {
            Assert.False(m.Walk.Optimized,
                "the ratchet writes the unoptimized image's measure, and this test host reads a Release build, which can lack a "
                + "reference Debug carries (TypeReferenceWalk's \"Two images\"): build WiseOwl.Cobol.sln in Debug and ratchet there");
            edges = edges.Ratchet(m.Pairs, censusEdges, record.RootElement.GetProperty("commit").GetString()!);
            WriteIfChanged(EdgesFile, edges.ToJson());
        }

        WhatIf? whatIf = Environment.GetEnvironmentVariable("WISEOWL_COBOL_ARCH_EDGES_WHATIF") is { Length: > 0 } map
            ? WhatIf.Load(map)
            : null;
        var failures = edges.CheckWalk(m.Pairs, m.Namespaces, censusEdges, whatIf, optimizedImage: m.Walk.Optimized);
        Assert.True(failures.Count == 0,
            $"the architecture walk disagrees with docs/rearchitecture/architecture-edges.json ({failures.Count}"
            + (whatIf is null ? "" : ", under the what-if") + (m.Walk.Optimized ? ", on an optimized image: growth only" : "") + "):\n  " + string.Join("\n  ", failures.Take(200))
            + (failures.Count > 200 ? $"\n  … and {failures.Count - 200} more" : "")
            + "\n" + NewDependencyAdvice);
    }

    /// <summary>How many times the ratchet's replace is tried again for a reader that holds the edges file open without
    /// sharing its deletion. On Windows a Python reader opens a file so (the C runtime's default share mode), and a
    /// rename over it is refused (access denied) until the reader closes it; each such reader reads the whole file and
    /// closes it (the WORK REGISTER audit, which the gate runs beside the settler, reads it in one call), so the tries
    /// end when the last one closes. The count bounds only a holder that never closes: a count of tries, never a
    /// stopwatch reading (<c>NoWallClockAssertionDriftTests</c>), which with <see cref="ReplacePoll"/> between two tries
    /// stays well inside the settler's own timeout (scripts/gate_host.py <c>SETTLE_TIMEOUT_S</c>), so such a holder
    /// fails the settler with its own error, never the timeout.</summary>
    internal const int ReplaceTries = 2400;

    /// <summary>The pause between two tries of a replace a reader refused.</summary>
    private static readonly TimeSpan ReplacePoll = TimeSpan.FromMilliseconds(25);

    /// <summary>THE RATCHET'S ONE WRITE: nothing when the file already holds <paramref name="text"/>, else the whole file
    /// at once (written beside it and moved over it). The gate settles with the ratchet while its audits read the tree
    /// (scripts/settle.py; DESIGN-landing-pipeline.md section 5.3), so a reader beside it reads the old file or the new
    /// one, never a part, and a ratchet with nothing to lower touches nothing. A replace a reader refuses
    /// (<see cref="IsHeldOpen"/>) is tried again, up to <paramref name="tries"/> times (default
    /// <see cref="ReplaceTries"/>), <paramref name="waiting"/> called before each pause; the refusal of the last try is
    /// thrown. Nothing is left beside the file either way.</summary>
    internal static bool WriteIfChanged(string path, string text, int tries = ReplaceTries, Action? waiting = null)
    {
        if (File.Exists(path) && File.ReadAllText(path) == text)
        {
            return false;
        }

        string beside = path + ".ratchet";
        File.WriteAllText(beside, text);
        try
        {
            for (int refused = 0; ; refused++)
            {
                try
                {
                    File.Move(beside, path, overwrite: true);
                    return true;
                }
                catch (Exception e) when (IsHeldOpen(e) && refused < tries)
                {
                    waiting?.Invoke();
                    Thread.Sleep(ReplacePoll);
                }
            }
        }
        finally
        {
            File.Delete(beside);   // moved away by a replace; a replace refused on its last try leaves nothing beside
        }
    }

    /// <summary>A rename over a file another process holds open without sharing its deletion: access denied (what Windows
    /// answers for a reader that opened it with the C runtime's default share mode), or a sharing or lock
    /// violation.</summary>
    private static bool IsHeldOpen(Exception e) =>
        e is UnauthorizedAccessException || e.HResult is unchecked((int)0x80070020) or unchecked((int)0x80070021);

    /// <summary>THE RATCHET'S ONE WRITE (<see cref="WriteIfChanged"/>): a file that already holds the text keeps its
    /// time stamp, and a changed one is replaced whole with nothing left beside it.</summary>
    [Fact]
    public void TheRatchetWrite_TouchesAnUnchangedFileNot_AndReplacesAChangedOneWhole()
    {
        string dir = ScratchDirectory.Create("edges-ratchet-");
        try
        {
            string file = Path.Combine(dir, "architecture-edges.json");
            File.WriteAllText(file, "{}\n");
            var stamp = new DateTime(2020, 1, 1, 0, 0, 0, DateTimeKind.Utc);
            File.SetLastWriteTimeUtc(file, stamp);
            Assert.False(WriteIfChanged(file, "{}\n"));
            Assert.Equal(stamp, File.GetLastWriteTimeUtc(file));
            Assert.True(WriteIfChanged(file, "{ \"census\": \"c\" }\n"));
            Assert.Equal("{ \"census\": \"c\" }\n", File.ReadAllText(file));
            Assert.Equal(new[] { file }, Directory.GetFiles(dir));
        }
        finally
        {
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>THE RATCHET'S WRITE WAITS FOR A READER (<see cref="WriteIfChanged"/>): a reader holding the file open as
    /// a Python reader does on Windows (sharing reading and writing, never deletion) makes the replace wait, and
    /// it lands once the reader closes; a holder that outlasts the tries fails the write with its refusal, the file as it
    /// was and nothing beside it. Elsewhere a rename over a file a reader holds never waits.</summary>
    [Fact]
    public void TheRatchetWrite_WaitsForAReaderThatHoldsTheFile_WithinItsTries()
    {
        string dir = ScratchDirectory.Create("edges-ratchet-held-");
        try
        {
            string file = Path.Combine(dir, "architecture-edges.json");
            File.WriteAllText(file, "{}\n");
            var reader = new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            int waits = 0;
            Assert.True(WriteIfChanged(file, "{ \"census\": \"c\" }\n", waiting: () => { waits++; reader.Dispose(); }));
            reader.Dispose();
            Assert.True(OperatingSystem.IsWindows() ? waits >= 1 : waits == 0, $"the replace waited {waits} time(s)");
            Assert.Equal("{ \"census\": \"c\" }\n", File.ReadAllText(file));
            Assert.Equal(new[] { file }, Directory.GetFiles(dir));

            using (new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
            {
                if (OperatingSystem.IsWindows())
                {
                    Assert.Throws<UnauthorizedAccessException>(() => WriteIfChanged(file, "{}\n", tries: 0));
                }
                else
                {
                    Assert.True(WriteIfChanged(file, "{}\n", tries: 0));
                }
            }

            Assert.Equal(OperatingSystem.IsWindows() ? "{ \"census\": \"c\" }\n" : "{}\n", File.ReadAllText(file));
            Assert.Equal(new[] { file }, Directory.GetFiles(dir));
        }
        finally
        {
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>The walk applies the census's population rule: every type both name agrees on generated-ness, and the
    /// walk reads every type the newest census record lists that the built assemblies still define (a type added or
    /// deleted since the record is drift the next census records, not a disagreement of rules).</summary>
    [Fact]
    public void TheWalk_AppliesTheCensusPopulationRule()
    {
        Measurement m = Measured.Value;
        using JsonDocument record = CensusRecord.Newest();
        var census = CensusRecord.GeneratedFlags(record.RootElement);
        var walked = m.Walk.Types;
        var common = census.Keys.Where(walked.ContainsKey).ToList();
        Assert.True(common.Count * 10 >= census.Count * 9,
            $"the walk reads only {common.Count} of the census's {census.Count} types: the walk and the census do not read the same population");
        var disagree = common.Where(t => census[t] != walked[t].Generated)
            .Select(t => $"{t}: census {(census[t] ? "generated" : "authored")}, walk {(walked[t].Generated ? "generated" : "authored")}")
            .ToList();
        Assert.True(disagree.Count == 0,
            $"the walk's generated rule disagrees with the census's on {disagree.Count} type(s):\n  " + string.Join("\n  ", disagree.Take(50)));
    }

    /// <summary>The planted input of the self-tests: four layers (low, mid, high and a composition root), one tolerated
    /// row low -> mid holding the one pair A -> B that PB1 removes, and the clean measurement that file describes.</summary>
    private static readonly ArchitectureEdges Planted = new(1, "planted", "c0ffee000000",
        [new EdgesLayer("low", ["P.Low", "P.Low.*"]), new EdgesLayer("mid", ["P.Mid"]), new EdgesLayer("high", ["P.High"]), new EdgesLayer("root", ["P"])],
        ["root"], [],
        [["mid", "low"], ["high", "mid"], ["high", "low"]],
        [new EdgesRow("P.Low", "P.Mid", 1, 1, ["PB1"], "planted", [new EdgesPair("P.Low.A", "P.Mid.B", ["PB1"])])]);

    private static readonly MeasuredPair[] PlantedClean =
    [
        new("P.Mid.B", "P.Mid", "P.Low.A", "P.Low"),
        new("P.High.C", "P.High", "P.Mid.B", "P.Mid"),
        new("P.High.C", "P.High", "P.Low.Deep.D", "P.Low.Deep"),
        new("P.Low.A", "P.Low", "P.Mid.B", "P.Mid"),
    ];

    private static readonly HashSet<string> PlantedNamespaces = ["P.Low", "P.Low.Deep", "P.Mid", "P.High", "P"];

    /// <summary>The checker fails on a planted cross-layer edge, a planted growth inside a tolerated row, a planted pair
    /// with no remover, a census-only row with no remover, an unplaced namespace, a dead allowance and a vanished pair —
    /// and passes the clean input — so a green run of the walk is evidence (brent-tools:architecture-audit Phase 3: seen
    /// failing before it lands).</summary>
    [Fact]
    public void TheChecker_FailsOnEveryPlantedViolation_AndPassesTheCleanInput()
    {
        ArchitectureEdges file = Planted;
        MeasuredPair[] clean = PlantedClean;
        var namespaces = PlantedNamespaces;
        var noCensus = new Dictionary<(string, string), int>();

        Assert.Empty(file.CheckWalk(clean, namespaces, noCensus));

        // a planted edge: low -> high is neither allowed nor tolerated
        Assert.Contains(file.CheckWalk([.. clean, new("P.Low.A", "P.Low", "P.High.C", "P.High")], namespaces, noCensus),
            f => f.Contains("a new cross-layer dependency", StringComparison.Ordinal));
        // a planted growth: a second pair inside the tolerated row
        var grown = file.CheckWalk([.. clean, new("P.Low.Deep.D", "P.Low.Deep", "P.Mid.B", "P.Mid"), new("P.Low.E", "P.Low", "P.Mid.B", "P.Mid")],
            namespaces, noCensus);
        Assert.Contains(grown, f => f.Contains("does not list", StringComparison.Ordinal));
        Assert.Contains(grown, f => f.Contains("grew", StringComparison.Ordinal));
        // a planted pair with no remover
        var orphan = file with { Tolerated = [new EdgesRow("P.Low", "P.Mid", 1, 1, [], "planted", [new EdgesPair("P.Low.A", "P.Mid.B", [])])] };
        Assert.Contains(orphan.CheckWalk(clean, namespaces, noCensus), f => f.Contains("has no remover", StringComparison.Ordinal));
        // a row the census alone sees (no walked pair: an inlined const) names its own removers, and fails with none
        var censusOnly = file with { Tolerated = [.. file.Tolerated, new EdgesRow("P.Mid", "P.High", 1, 0, ["PB2"], "planted", [])] };
        Assert.Empty(censusOnly.CheckWalk(clean, namespaces, noCensus));
        Assert.Contains((file with { Tolerated = [.. file.Tolerated, new EdgesRow("P.Mid", "P.High", 1, 0, [], "planted", [])] })
            .CheckWalk(clean, namespaces, noCensus), f => f.Contains("seen only by the census", StringComparison.Ordinal));
        // a product namespace no layer places
        Assert.Contains(file.CheckWalk(clean, new HashSet<string>(namespaces) { "Q" }, noCensus),
            f => f.Contains("placed in no layer", StringComparison.Ordinal));
        // a dead allowance: no pair from mid to low in either observer
        Assert.Contains(file.CheckWalk([.. clean.Where(p => p.From != "P.Mid.B")], namespaces, noCensus),
            f => f.Contains("dead allowance", StringComparison.Ordinal));
        // the census observer alone keeps an allowance alive
        Assert.Empty(file.CheckWalk([.. clean.Where(p => p.From != "P.Mid.B")], namespaces,
            new Dictionary<(string, string), int> { [("P.Mid", "P.Low")] = 1 }));
        // a vanished pair: the ratchet only falls, and the file says so
        Assert.Contains(file.CheckWalk([.. clean.Where(p => p.From != "P.Low.A")], namespaces, noCensus),
            f => f.Contains("no longer measures", StringComparison.Ordinal));
        // the what-if: moving B down to low dissolves the row's pair and grows nothing; moving A up re-keys it onto an unlisted row
        Assert.Empty(file.CheckWalk(clean, namespaces, noCensus, new WhatIf(new Dictionary<string, string> { ["P.Mid.B"] = "P.Low" }, [])));
        Assert.Contains(file.CheckWalk(clean, namespaces, noCensus, new WhatIf(new Dictionary<string, string> { ["P.High.C"] = "P.Low" }, [])),
            f => f.Contains("does not list", StringComparison.Ordinal));
        // a cut removes the pair an Extract ends
        Assert.Empty(file.CheckWalk(clean, namespaces, noCensus, new WhatIf(new Dictionary<string, string>(), [["P.Low.A", "P.Mid.B"]])));
        // the census observer: a grown row and an edge no row admits
        Assert.Contains(file.CheckCensus("c0ffee000000", new Dictionary<(string, string), int> { [("P.Low", "P.Mid")] = 2 }),
            f => f.Contains("grew in the census", StringComparison.Ordinal));
        Assert.Contains(file.CheckCensus("c0ffee000000", new Dictionary<(string, string), int> { [("P.Low", "P.Mid")] = 1, [("P.Mid", "P.High")] = 1 }),
            f => f.Contains("no tolerated row admits", StringComparison.Ordinal));
        Assert.Empty(file.CheckCensus("c0ffee000000", new Dictionary<(string, string), int> { [("P.Low", "P.Mid")] = 1, [("P.Mid", "P.Low")] = 3 }));
    }

    /// <summary>THE RATCHET ONLY FALLS (DESIGN-architecture-review §8.1 "The ratchet and the removers"): run on a
    /// measurement that adds a pair, swaps one pair for another inside a row (the reviewer's plant: the from type already
    /// has a pair in the row, so a reach rule would have named its remover), adds a row, or grows a census count, the
    /// ratchet writes none of it — the new pair is not listed, gets no remover and stays red, and the grown count stays
    /// red at the census recording — while it writes every fall: a vanished pair, a lowered count, a row both observers
    /// read zero, the census key.</summary>
    [Fact]
    public void TheRatchet_OnlyFalls_AndNeverAdmitsAPairARowOrAGrownCount()
    {
        var census = new Dictionary<(string, string), int> { [("P.Low", "P.Mid")] = 1 };
        const string Next = "c0ffee000001";

        // a pair added inside the row, from a type that already has one there
        MeasuredPair[] added = [.. PlantedClean, new("P.Low.A", "P.Low", "P.Mid.New", "P.Mid")];
        var afterAdd = Planted.Ratchet(added, census, Next);
        Assert.Equal(Planted.Tolerated[0].Pairs, Assert.Single(afterAdd.Tolerated).Pairs);
        Assert.Equal(1, afterAdd.Tolerated[0].WalkUses);
        var addFailures = afterAdd.CheckWalk(added, PlantedNamespaces, census);
        Assert.Contains(addFailures, f => f.Contains("P.Low.A -> P.Mid.New is a pair the tolerated row", StringComparison.Ordinal));
        Assert.Contains(addFailures, f => f.Contains("grew", StringComparison.Ordinal));

        // the reviewer's plant: a move removes A -> B and adds A -> New in the same row, so neither count moves
        MeasuredPair[] swapped = [.. PlantedClean.Where(p => p.From != "P.Low.A"), new("P.Low.A", "P.Low", "P.Mid.New", "P.Mid")];
        var afterSwap = Planted.Ratchet(swapped, census, Next);
        EdgesRow row = Assert.Single(afterSwap.Tolerated);
        Assert.Empty(row.Pairs);                    // the vanished pair goes, the new one never arrives
        Assert.Equal(0, row.WalkUses);
        Assert.Equal<string>(["PB1"], row.RemovedBy);       // the census still reads the row: it keeps its removers, no new one
        Assert.Contains(afterSwap.CheckWalk(swapped, PlantedNamespaces, census),
            f => f.Contains("P.Low.A -> P.Mid.New is a pair the tolerated row", StringComparison.Ordinal));
        Assert.Equal(afterSwap.ToJson(), afterSwap.Ratchet(swapped, census, Next).ToJson());
        Assert.DoesNotContain(afterSwap.Tolerated.SelectMany(r => r.Pairs), p => p.RemovedBy.Count == 0);

        // a row the file does not tolerate, in either observer
        MeasuredPair[] newRow = [.. PlantedClean, new("P.Low.A", "P.Low", "P.High.C", "P.High")];
        var withNewEdge = new Dictionary<(string, string), int>(census) { [("P.Mid", "P.High")] = 1 };
        var afterRow = Planted.Ratchet(newRow, withNewEdge, Next);
        Assert.Single(afterRow.Tolerated);
        Assert.Contains(afterRow.CheckWalk(newRow, PlantedNamespaces, withNewEdge), f => f.Contains("a new cross-layer dependency", StringComparison.Ordinal));
        Assert.Contains(afterRow.CheckCensus(Next, withNewEdge), f => f.Contains("no tolerated row admits", StringComparison.Ordinal));

        // census growth is not absorbed at the next recording
        var grown = new Dictionary<(string, string), int> { [("P.Low", "P.Mid")] = 2 };
        var afterGrowth = Planted.Ratchet(PlantedClean, grown, Next);
        Assert.Equal(1, Assert.Single(afterGrowth.Tolerated).Uses);
        Assert.Contains(afterGrowth.CheckCensus(Next, grown), f => f.Contains("grew in the census", StringComparison.Ordinal));

        // the falls: a lowered census count is written and the file is keyed to the new record
        var lowered = new Dictionary<(string, string), int> { [("P.Low", "P.Mid")] = 2 };
        var afterFall = (Planted with { Tolerated = [Planted.Tolerated[0] with { Uses = 3 }] }).Ratchet(PlantedClean, lowered, Next);
        Assert.Equal(2, Assert.Single(afterFall.Tolerated).Uses);
        Assert.Equal(Next, afterFall.Census);
        Assert.Empty(afterFall.CheckCensus(Next, lowered));
        Assert.Empty(afterFall.CheckWalk(PlantedClean, PlantedNamespaces, lowered));

        // a row whose last pair vanished and whose census count is zero is deleted
        MeasuredPair[] removed = [.. PlantedClean.Where(p => p.From != "P.Low.A")];
        var noCensus = new Dictionary<(string, string), int>();
        var afterRemoval = Planted.Ratchet(removed, noCensus, Next);
        Assert.Empty(afterRemoval.Tolerated);
        Assert.Empty(afterRemoval.CheckWalk(removed, PlantedNamespaces, noCensus));
    }

    /// <summary>THE LANDING OF A REMOVER (DESIGN-architecture-review §8.1 "The landing of a remover"), where the
    /// remover's landing takes a row's last walked pair while the newest census still counts the row
    /// (a record older than the landing, or consts and <c>nameof</c>s the walk cannot see). Ratcheted at that census the
    /// row stays, census-only, naming the landed remover: both observers pass and <c>work.py check</c> refuses the
    /// terminal remover. Deleting the remover is refused too (a census-only row no note removes), with the census landing
    /// named as the way out. Only a census recorded in the landing ends the row: at zero the ratchet deletes it and both
    /// observers pass; a census that still counts a use keeps the row and its remover, so the note that left the use is
    /// still the one named and still refused.</summary>
    [Fact]
    public void TheRemoversLanding_RecordsACensus_TheOnlyWayACensusOnlyRowEnds()
    {
        MeasuredPair[] landed = [.. PlantedClean.Where(p => p.From != "P.Low.A")];
        var oldCensus = new Dictionary<(string, string), int> { [("P.Low", "P.Mid")] = 1 };

        var atOld = Planted.Ratchet(landed, oldCensus, Planted.Census);
        EdgesRow row = Assert.Single(atOld.Tolerated);
        Assert.Empty(row.Pairs);
        Assert.Equal(1, row.Uses);
        Assert.Equal<string>(["PB1"], row.RemovedBy);
        Assert.Empty(atOld.CheckWalk(landed, PlantedNamespaces, oldCensus));
        Assert.Empty(atOld.CheckCensus(Planted.Census, oldCensus));

        var stripped = atOld with { Tolerated = [row with { RemovedBy = [] }] };
        Assert.Contains(stripped.CheckWalk(landed, PlantedNamespaces, oldCensus),
            f => f.Contains("seen only by the census", StringComparison.Ordinal) && f.Contains(ArchitectureEdges.CensusLanding, StringComparison.Ordinal));

        const string Landing = "c0ffee000002";
        var none = new Dictionary<(string, string), int>();
        var atLanding = atOld.Ratchet(landed, none, Landing);
        Assert.Empty(atLanding.Tolerated);
        Assert.Equal(Landing, atLanding.Census);
        Assert.Empty(atLanding.CheckWalk(landed, PlantedNamespaces, none));
        Assert.Empty(atLanding.CheckCensus(Landing, none));
        Assert.Contains(atOld.CheckCensus(Landing, none), f => f.Contains(RatchetCommand, StringComparison.Ordinal));

        var left = atOld.Ratchet(landed, oldCensus, Landing);
        Assert.Equal<string>(["PB1"], Assert.Single(left.Tolerated).RemovedBy);
        Assert.Empty(left.CheckCensus(Landing, oldCensus));
    }

    /// <summary>TWO IMAGES, ONE FILE (TypeReferenceWalk's remarks, "Two images"; DESIGN-architecture-review §8.1): the
    /// local gate builds Debug and CI's Windows unit job Release, and pull request #930's merge group failed on a pair
    /// only Debug's local slot carried. One source in the <c>OoEmitter.PointerBackings</c> shape (an enum local
    /// compared twice, never stored) is compiled at both optimization levels; the control proves the plant (Debug's
    /// local signature names the enum, Release's does not). The walk names each image, the optimized image's pairs are
    /// the unoptimized one's less the erased one, and over a file measured on the unoptimized image the strict check
    /// fails on the optimized image exactly as the merge group did, the optimized check passes, and a planted new pair is
    /// red on the optimized image too.</summary>
    [Fact]
    public void TheWalk_ReadsEitherImage_AndAnOptimizedOneOnlyForGrowth()
    {
        const string Source = """
            namespace P.Low
            {
                public enum Lifetime { Static, Activation, Instance }
                public static class Classifier { public static Lifetime Of(int cell) => (Lifetime)(cell % 3); }
            }
            namespace P.High
            {
                public static class Emitter
                {
                    public static string Modifier(int cell)
                    {
                        var lifetime = P.Low.Classifier.Of(cell);
                        bool isStatic = lifetime == P.Low.Lifetime.Static;
                        bool perActivation = lifetime == P.Low.Lifetime.Activation;
                        return isStatic ? "static" : perActivation ? "activation" : "instance";
                    }
                }
            }
            """;
        string dir = ScratchDirectory.Create("pb2417walk");
        try
        {
            var walks = new Dictionary<OptimizationLevel, TypeReferenceWalk>();
            foreach (OptimizationLevel level in new[] { OptimizationLevel.Debug, OptimizationLevel.Release })
            {
                string outDir = Path.Combine(dir, level.ToString());
                Directory.CreateDirectory(outDir);
                string dll = Path.Combine(outDir, "Walked.dll");
                var compilation = CSharpCompilation.Create("Walked",
                    [CSharpSyntaxTree.ParseText(SourceText.From(Source, System.Text.Encoding.UTF8), path: Path.Combine(outDir, "Emitter.cs"))],
                    [MetadataReference.CreateFromFile(typeof(object).Assembly.Location)],
                    new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, optimizationLevel: level));
                using (var pe = File.Create(dll))
                using (var pdb = File.Create(Path.ChangeExtension(dll, ".pdb")))
                {
                    var emitted = compilation.Emit(pe, pdb, options: new EmitOptions(debugInformationFormat: DebugInformationFormat.PortablePdb));
                    Assert.True(emitted.Success, string.Join("\n", emitted.Diagnostics));
                }

                Assert.Equal(level == OptimizationLevel.Debug, LocalSlotNames(dll, "Modifier", "Lifetime"));
                walks[level] = TypeReferenceWalk.Read([dll], _ => outDir);
                Assert.Equal(level == OptimizationLevel.Release, walks[level].Optimized);
            }

            TypeReferenceWalk debug = walks[OptimizationLevel.Debug], release = walks[OptimizationLevel.Release];
            var erased = new TypePair("P.High.Emitter", "P.Low.Lifetime");
            Assert.True(release.Pairs.IsSubsetOf(debug.Pairs) && debug.Pairs.Except(release.Pairs).SequenceEqual([erased]),
                $"Debug {string.Join(", ", debug.Pairs)}; Release {string.Join(", ", release.Pairs)}");

            var file = new ArchitectureEdges(1, "planted", "c0ffee000000",
                [new EdgesLayer("low", ["P.Low"]), new EdgesLayer("high", ["P.High"])], [], [], [],
                [new EdgesRow("P.High", "P.Low", 2, 2, ["PB1"], "planted",
                    [new EdgesPair("P.High.Emitter", "P.Low.Classifier", ["PB1"]), new EdgesPair("P.High.Emitter", "P.Low.Lifetime", ["PB1"])])]);
            var census = new Dictionary<(string, string), int> { [("P.High", "P.Low")] = 2 };
            HashSet<string> namespaces = ["P.Low", "P.High"];
            Assert.Empty(file.CheckWalk(PairsOf(debug), namespaces, census));
            Assert.Contains(file.CheckWalk(PairsOf(release), namespaces, census),
                f => f.Contains("lists P.High.Emitter -> P.Low.Lifetime, which the walk no longer measures", StringComparison.Ordinal));
            Assert.Empty(file.CheckWalk(PairsOf(release), namespaces, census, optimizedImage: true));
            MeasuredPair[] grown = [.. PairsOf(release), new("P.High.Emitter", "P.High", "P.Low.Planted", "P.Low")];
            Assert.Contains(file.CheckWalk(grown, namespaces, census, optimizedImage: true),
                f => f.Contains("P.High.Emitter -> P.Low.Planted is a pair the tolerated row", StringComparison.Ordinal));
        }
        finally
        {
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>Whether method <paramref name="method"/>'s local signature in <paramref name="dll"/> holds a slot typed
    /// by the type definition named <paramref name="type"/> (ECMA-335 II.23.2.6: a value-type local is
    /// <c>ELEMENT_TYPE_VALUETYPE</c> followed by its compressed TypeDefOrRefOrSpec coded index).</summary>
    private static bool LocalSlotNames(string dll, string method, string type)
    {
        using var pe = new PEReader(File.OpenRead(dll));
        MetadataReader md = pe.GetMetadataReader();
        TypeDefinitionHandle typeDef = md.TypeDefinitions.Single(t => md.GetString(md.GetTypeDefinition(t).Name) == type);
        MethodDefinition body = md.GetMethodDefinition(md.MethodDefinitions.Single(m => md.GetString(md.GetMethodDefinition(m).Name) == method));
        StandaloneSignatureHandle locals = pe.GetMethodBody(body.RelativeVirtualAddress).LocalSignature;
        if (locals.IsNil)
        {
            return false;
        }

        var encoded = new BlobBuilder();
        encoded.WriteByte((byte)SignatureTypeKind.ValueType);
        encoded.WriteCompressedInteger(CodedIndex.TypeDefOrRefOrSpec(typeDef));
        byte[] needle = encoded.ToArray();
        byte[] blob = md.GetBlobBytes(md.GetStandaloneSignature(locals).Signature);
        return Enumerable.Range(0, blob.Length - needle.Length + 1).Any(i => blob.AsSpan(i, needle.Length).SequenceEqual(needle));
    }

    /// <summary>
    /// ⛔ THE BACK ENDS STAY APART, AT THE ASSEMBLY LEVEL (kb/Work PB6832, PB6834; docs/rearchitecture/DESIGN-backend-abstraction.md):
    /// every built product assembly's AssemblyRef table and the compiler's <c>InternalsVisibleTo</c> grants are read from
    /// metadata and held to the edges file's <c>assemblies</c> object (<see cref="EdgesAssemblies"/>): the compiler references
    /// no back end, no back-end library and no toolchain; no back end references another (the SRM and Cecil back ends never
    /// each other); Roslyn is the C# back end's alone and Mono.Cecil the Cecil back end's; the CIL lowering references no
    /// back end and no writer library (System.Reflection.Metadata); only the host composes the compiler with a back end; and
    /// the compiler's friends are exactly the pinned list. The namespace walk cannot state these: a back end is a whole
    /// assembly, and a reference to Roslyn crosses no product namespace.
    /// </summary>
    [Fact]
    public void EveryProductAssemblyReference_KeepsTheCompilerFreeOfEveryBackEnd()
    {
        var edges = ArchitectureEdges.Load(EdgesFile);
        Assert.True(edges.Assemblies is not null, $"{EdgesFile} carries no assemblies object: the assembly edges are unstated");
        var product = ProductProjects(edges).ToDictionary(p => p.Assembly,
            p => AssemblyFacts.Read(Path.Combine(AppContext.BaseDirectory, p.Assembly + ".dll")), StringComparer.Ordinal);
        Assert.Contains(edges.Assemblies.Compiler, product.Keys);
        var failures = edges.Assemblies.Check(product);
        Assert.True(failures.Count == 0,
            $"the built assemblies disagree with the assemblies object of docs/rearchitecture/architecture-edges.json ({failures.Count}):\n  "
            + string.Join("\n  ", failures));
    }

    /// <summary>The assembly checker fails on each planted violation (the compiler referencing a back end or a toolchain, a
    /// back end referencing another, a non-host composing, a back-end library referencing a back end or referenced by an
    /// assembly that is neither a back end nor a host, a toolchain referenced by a back end that does not own it, a forbidden
    /// reference, an unlisted <c>WiseOwl.Cobol.Backend.*</c> assembly, a friend the file does not pin) and passes the clean
    /// input, so a green run is evidence.</summary>
    [Fact]
    public void TheAssemblyChecker_FailsOnEveryPlantedViolation_AndPassesTheCleanInput()
    {
        const string A = "WiseOwl.Cobol.Backend.A", B = "WiseOwl.Cobol.Backend.B", D = "WiseOwl.Cobol.Backend.D", L = "WiseOwl.Cobol.Backend.L";
        var rules = new EdgesAssemblies("planted", "C", [A, B, D], [L],
            [new EdgesToolchain([A], ["Roslyn", "Roslyn.*"]), new EdgesToolchain([D], ["Cecil", "Cecil.*"])],
            [new EdgesForbidden(L, ["Meta", "Meta.*"], "the seam names no writer library")],
            ["Host"], [A, L, "Tests"]);
        static AssemblyFacts Facts(string[] references, string[]? friends = null) =>
            new(references.ToHashSet(StringComparer.Ordinal), friends ?? []);
        var clean = new Dictionary<string, AssemblyFacts>(StringComparer.Ordinal)
        {
            ["C"] = Facts(["Lower", "Meta"], [A, L, "Tests"]),
            ["Lower"] = Facts([]),
            [A] = Facts(["C", "Roslyn.CSharp"]),
            [L] = Facts(["C"]),
            [B] = Facts(["C", L, "Meta"]),
            [D] = Facts(["C", L, "Cecil"]),
            ["Host"] = Facts(["C", A, B, D, L]),
        };
        Assert.Empty(rules.Check(clean));

        Dictionary<string, AssemblyFacts> With(string name, AssemblyFacts facts) =>
            new(clean, StringComparer.Ordinal) { [name] = facts };
        Assert.Contains(rules.Check(With("C", Facts(["Lower", A], [.. rules.CompilerFriends]))),
            f => f.Contains($"C references back end {A}: only a host", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With("C", Facts(["Lower", "Roslyn"], [.. rules.CompilerFriends]))),
            f => f.Contains($"C references Roslyn, a back end's toolchain: only {A}", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With("Lower", Facts(["Roslyn.CSharp"]))),
            f => f.Contains("Lower references Roslyn.CSharp", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With(B, Facts(["C", L, A]))),
            f => f.Contains($"back end {B} references back end {A}: no back end references another", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With(B, Facts(["C", L, D]))),
            f => f.Contains($"back end {B} references back end {D}: no back end references another", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With(D, Facts(["C", L, "Cecil", B]))),
            f => f.Contains($"back end {D} references back end {B}: no back end references another", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With(B, Facts(["C", L, "Cecil.Rocks"]))),
            f => f.Contains($"{B} references Cecil.Rocks, a back end's toolchain: only {D}", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With(D, Facts(["C", L, "Cecil", "Roslyn"]))),
            f => f.Contains($"{D} references Roslyn, a back end's toolchain: only {A}", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With(L, Facts(["C", "Cecil"]))),
            f => f.Contains($"{L} references Cecil, a back end's toolchain: only {D}", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With(L, Facts(["C", "Meta"]))),
            f => f.Contains($"{L} references Meta, which the assemblies' forbidden list denies it: the seam names no writer library",
                StringComparison.Ordinal));
        Assert.Contains(rules.Check(With(L, Facts(["C", B]))),
            f => f.Contains($"back-end library {L} references back end {B}: a library the back ends share references none",
                StringComparison.Ordinal));
        Assert.Contains(rules.Check(With("C", Facts(["Lower", L], [.. rules.CompilerFriends]))),
            f => f.Contains($"C references back-end library {L}: only a back end or a host", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With("Lower", Facts([B]))),
            f => f.Contains($"Lower references back end {B}: only a host", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With("WiseOwl.Cobol.Backend.E", Facts(["C"]))),
            f => f.Contains("WiseOwl.Cobol.Backend.E is named as a back end", StringComparison.Ordinal));
        Assert.Contains(rules.Check(With("C", Facts(["Lower"], [.. rules.CompilerFriends, B]))),
            f => f.Contains("but the assemblies' compilerFriends pin", StringComparison.Ordinal));
        Assert.Contains((rules with { CompilerFriends = [.. rules.CompilerFriends, "Host"] })
                .Check(With("C", Facts(["Lower"], [.. rules.CompilerFriends, "Host"]))),
            f => f.Contains("to product assembly Host, which is no back end and no back-end library", StringComparison.Ordinal));
        Assert.Contains((rules with { Backends = [.. rules.Backends, "Gone"] }).Check(clean),
            f => f.Contains("back end Gone is no product assembly", StringComparison.Ordinal));
        Assert.Contains((rules with { BackendLibraries = [.. rules.BackendLibraries, "Gone"] }).Check(clean),
            f => f.Contains("back-end library Gone is no product assembly", StringComparison.Ordinal));
        Assert.Contains((rules with { Forbidden = [.. rules.Forbidden, new EdgesForbidden("Gone", ["X"], "r")] }).Check(clean),
            f => f.Contains("the forbidden references of Gone", StringComparison.Ordinal));
    }

    /// <summary>The product projects of WiseOwl.Cobol.sln the edges file does not exclude, each with its source directory
    /// and the assembly it builds.</summary>
    private static List<(string Name, string Directory, string Assembly)> ProductProjects(ArchitectureEdges edges)
    {
        var excluded = edges.Excluded.Select(e => e.Assembly).ToHashSet(StringComparer.Ordinal);
        var projects = SolutionProject.Matches(File.ReadAllText(TestRepo.At("WiseOwl.Cobol.sln")))
            .Select(m => (Name: m.Groups["name"].Value, Path: TestRepo.At(m.Groups["path"].Value.Replace('\\', '/')),
                Directory: TestRepo.At(m.Groups["dir"].Value.Replace('\\', '/'))))
            .Where(p => !excluded.Contains(p.Name))
            .Select(p => (p.Name, p.Directory,
                Assembly: AssemblyNameElement.Match(File.ReadAllText(p.Path)) is { Success: true } a ? a.Groups["name"].Value : p.Name))
            .ToList();
        Assert.NotEmpty(projects);
        return projects;
    }

    private static Measurement Measure()
    {
        var projects = ProductProjects(ArchitectureEdges.Load(EdgesFile));
        var directoryOf = projects.ToDictionary(p => p.Assembly, p => p.Directory, StringComparer.Ordinal);
        var walk = TypeReferenceWalk.Read([.. projects.Select(p => Path.Combine(AppContext.BaseDirectory, p.Assembly + ".dll"))],
            assembly => directoryOf[assembly]);
        var namespaces = walk.Types.Values.Select(t => t.Namespace).ToHashSet(StringComparer.Ordinal);
        return new Measurement(walk, PairsOf(walk), namespaces);
    }

    /// <summary>The walk's type pairs, each with the namespaces of its two ends.</summary>
    private static List<MeasuredPair> PairsOf(TypeReferenceWalk walk) =>
        walk.Pairs.Select(p => new MeasuredPair(p.From, walk.NamespaceOf(p.From), p.To, walk.NamespaceOf(p.To))).ToList();

    private sealed record Measurement(TypeReferenceWalk Walk, IReadOnlyCollection<MeasuredPair> Pairs, IReadOnlySet<string> Namespaces);
}
