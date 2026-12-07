// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Text.Json;
using System.Text.Json.Nodes;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil;

namespace WiseOwl.Cobol.Tests.Conformance.Census;

/// <summary>The statement-skeleton differential's column (kb/Work PB6862, the plan's W1-6): per compile, whether the Roslyn image's and the writer's images agree statement by statement.
/// The census names the column <c>skeleton</c> and fills it from <see cref="CensusOptions.Skeleton"/>; with none set it reports <see cref="NotMeasured"/>.</summary>
/// <param name="Status"><c>equal</c>, <c>differs</c>, or <c>not-measured</c>.</param>
/// <param name="Statements">How many statement ranges were compared.</param>
/// <param name="Differences">One line per statement range that differs, naming the range and what differs, at most a few.</param>
internal sealed record SkeletonColumn(string Status, int Statements, IReadOnlyList<string> Differences)
{
    /// <summary>The column of a census with no skeleton differential attached.</summary>
    public static SkeletonColumn NotMeasured { get; } = new("not-measured", 0, []);
}

/// <summary>How the census runs.</summary>
internal sealed class CensusOptions
{
    /// <summary>The writers compiled, the first of which is the reference every other is compared against: <c>csharp</c>, <c>cecil</c>, <c>srm</c>.</summary>
    public IReadOnlyList<string> Writers { get; init; } = ["csharp", "cecil", "srm"];

    /// <summary>Whether each compiled program is run (D4). Off, the D4 column reports <c>not-run</c>.</summary>
    public bool Run { get; init; } = true;

    /// <summary>The family statuses admission reads (<see cref="EmitFamilyStatuses.Current"/> unless a test states another table).</summary>
    public EmitFamilyStatuses Statuses { get; init; } = EmitFamilyStatuses.Current;

    /// <summary>A test's admission verdict in place of <see cref="Admission.Decide"/>: how a planted case is forced admitted so every column is exercised while no family is Converted.</summary>
    public Func<EmitModule, AdmissionPolicy, AdmissionResult>? Decide { get; init; }

    /// <summary>The skeleton differential, given the reference writer's image and another writer's (null: <see cref="SkeletonColumn.NotMeasured"/>).</summary>
    public Func<WriterImage, WriterImage, SkeletonColumn>? Skeleton { get; init; }
}

/// <summary>What the census learned of the tree one compile lowered.</summary>
/// <param name="Census">The families that built it and how much is raw text.</param>
/// <param name="Hash">The tree's canonical hash, portable across scratch directories.</param>
/// <param name="Check">The tree checker's findings, one line each.</param>
/// <param name="Auto">The verdict under <see cref="AdmissionPolicy.Auto"/>.</param>
/// <param name="Explicit">The verdict under <see cref="AdmissionPolicy.Explicit"/>.</param>
/// <param name="Moves">The MOVE classification coverage (<see cref="MoveCell.Key"/> to count).</param>
internal sealed record TreeFacts(EmitTreeCensus Census, string Hash, IReadOnlyList<string> Check, AdmissionResult Auto, AdmissionResult Explicit, ImmutableSortedDictionary<string, int> Moves);

/// <summary>
/// ⛔ THE CIL CENSUS (kb/Work PB6861; the Cecil parity plan's section 4.1 W1-5 and 4.5): for each case of <see cref="ArchOracle.Population"/>, the evidence a family's promotion reads.
/// <list type="bullet">
/// <item><b>The tree</b> (from the C# compile, the one that lowers today): <c>families_used</c> and <c>raw_nodes</c> per family, the tree checker's findings, <c>admitted_auto</c> and
/// <c>admitted_explicit</c> (<see cref="Admission.Decide"/>, the one predicate), and the MOVE classifier's kind by category coverage (the plan's F5).</item>
/// <item><b>Each writer</b> (csharp, cecil, srm; the plan's section 12 compares both IL writers wherever the IL image is compared): the driver's outcome, ILVerify's findings, the public
/// metadata surface, the visible and hidden sequence-point sets, and the program's run (<see cref="WriterImage"/>).</item>
/// <item><b>The comparisons</b>, per compile: D4 (outcome, diagnostics, standard output and error, exit code, files written) of each IL writer against csharp; D5 (surface, visible points,
/// hidden points) likewise; the twin (cecil's decoded view against srm's); and the <c>skeleton</c> column W1-6 fills.</item>
/// <item><b>The nondeterminism control</b> (4.5 item 8): a case with any difference is compiled and run by csharp a second time and compared with itself; one that differs from itself is listed.</item>
/// </list>
/// Nothing here refuses a case: a writer that crashes, a program that cannot be run and a difference are all RECORDED, because the promotion bar counts them. The census is a nightly and
/// promotion tool and never runs in the gate. <c>scripts/arch/cil_census.py</c> aggregates its output.
/// </summary>
internal static class CilCensus
{
    /// <summary>The census of one case.</summary>
    public static JsonObject Observe(ArchOracle.OracleCase c, CensusOptions options)
    {
        var record = new JsonObject { ["id"] = c.Id, ["population"] = c.Population };
        try
        {
            var trees = new List<TreeFacts?>();
            var images = new Dictionary<string, List<WriterImage>>(StringComparer.Ordinal);
            foreach (string writer in options.Writers)
                images[writer] = Capture(c, writer, options, writer == options.Writers[0] ? trees : null);

            string reference = options.Writers[0];
            var compare = new JsonArray();
            bool anyDifference = false;
            int compiles = images[reference].Count;
            for (int i = 0; i < compiles; i++)
            {
                var entry = new JsonObject();
                WriterImage head = images[reference][i];
                var skeleton = new JsonObject();
                foreach (string writer in options.Writers.Skip(1))
                {
                    if (images[writer].Count != compiles)
                    {
                        entry[writer] = new JsonObject { ["compiles"] = $"{images[writer].Count} against {reference}'s {compiles}" };
                        anyDifference = true;
                        continue;
                    }
                    WriterImage other = images[writer][i];
                    if (head.HasImage && !other.HasImage && other.Crash is null)
                    {
                        // The writer declined a program the reference compiled (its own family coverage, until P3): no image to compare, and no difference of the promotion bar's, which reads
                        // admitted programs only. Recorded, with the writer's reason, so the refusal count of every family is visible.
                        entry[writer] = new JsonObject { ["status"] = "refused", ["reason"] = other.Diagnostics.FirstOrDefault() ?? other.Status };
                        continue;
                    }
                    var d4 = RunDifferences(head, other);
                    var surface = SetDifferences(head.Surface, other.Surface);
                    var visible = SetDifferences(head.VisiblePoints, other.VisiblePoints);
                    var hidden = SetDifferences(head.HiddenPoints, other.HiddenPoints);
                    anyDifference |= d4.Count + surface.Count + visible.Count + hidden.Count > 0;
                    entry[writer] = new JsonObject
                    {
                        ["d4"] = Column(d4, head, other),
                        ["d5_surface"] = Column(surface),
                        ["d5_visible_points"] = Column(visible),
                        ["d5_hidden_points"] = Column(hidden),
                    };
                    skeleton[writer] = SkeletonJson(options.Skeleton is null || !head.HasImage || !other.HasImage ? SkeletonColumn.NotMeasured : options.Skeleton(head, other));
                }
                if (skeleton.Count > 0) entry["skeleton"] = skeleton;
                if (options.Writers.Contains("cecil") && options.Writers.Contains("srm") && images["cecil"].Count == compiles && images["srm"].Count == compiles)
                {
                    var twin = TwinDifferences(images["cecil"][i], images["srm"][i]);
                    anyDifference |= twin.Count > 0;
                    entry["twin"] = images["cecil"][i].View is null && images["srm"][i].View is null ? new JsonObject { ["status"] = "not-compared" } : Column(twin);
                }
                compare.Add(entry);
            }

            record["compiles"] = compiles;
            record["tree"] = new JsonArray([.. trees.Select(TreeJson)]);
            var writers = new JsonObject();
            foreach (string writer in options.Writers)
                writers[writer] = new JsonArray([.. images[writer].Select(WriterJson)]);
            record["writers"] = writers;
            record["compare"] = compare;
            record["nondeterministic"] = anyDifference ? Nondeterminism(c, options, images[reference]) : false;
        }
        catch (Exception ex)
        {
            record["error"] = $"{ex.GetType().Name}: {ex.Message.ReplaceLineEndings(" ")}";
        }
        return record;
    }

    /// <summary>Compile the case under one writer, capturing every observed compile (and, for the reference writer, the tree each lowered).</summary>
    private static List<WriterImage> Capture(ArchOracle.OracleCase c, string writer, CensusOptions options, List<TreeFacts?>? trees)
    {
        if (!BackendNames.TryParse(writer, out BackendId backend))
            throw new ArgumentException($"the census names no writer '{writer}'", nameof(writer));
        var images = new List<WriterImage>();
        LoweredProgram? pending = null;
        var prior = ArchOracle.ResultSink.Value;
        ArchOracle.ResultSink.Value = (scratch, r) =>
        {
            images.Add(WriterImage.Capture(writer, scratch, r, options.Run));
            if (trees is null) return;
            trees.Add(pending is null ? null : TreeOf(pending, scratch, options));
            pending = null;
        };
        try
        {
            using (CompiledProgramCache.Census(backend, trees is null ? null : lowered => pending = lowered))
                c.Observe();
        }
        catch (Exception ex)
        {
            // A compile that threw (a writer's crash, or the tree checker in a test host's throwing mode) is a datum of the census, never its failure.
            images.Add(WriterImage.Crashed(writer, ex));
            trees?.Add(null);
        }
        finally { ArchOracle.ResultSink.Value = prior; }
        return images;
    }

    private static TreeFacts TreeOf(LoweredProgram lowered, string scratch, CensusOptions options)
    {
        EmitModule module = lowered.Module;
        AdmissionResult Decide(AdmissionPolicy policy) => options.Decide?.Invoke(module, policy) ?? Admission.Decide(module, policy, options.Statuses);
        return new TreeFacts(EmitCensus.Of(module), ArchOracle.Sha256(ArchOracle.Portable(EmitTreeDump.Dump(module), scratch)),
            [.. EmitTreeChecker.Check(module).Select(f => f.ToString())], Decide(AdmissionPolicy.Auto), Decide(AdmissionPolicy.Explicit), lowered.Moves);
    }

    // ── the comparisons ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>D4: how the writer's compile and run differ from the reference's (the plan's section 4.5 item 2: stdout and stderr, every output file byte for byte, the exit code, the
    /// outcome and the diagnostic records). Empty when they agree.</summary>
    private static List<string> RunDifferences(WriterImage reference, WriterImage other)
    {
        var d = new List<string>();
        if (other.Crash is not null && reference.Crash != other.Crash) d.Add($"{other.Writer} crashed: {other.Crash}");
        if (reference.Crash is not null && reference.Crash != other.Crash) d.Add($"{reference.Writer} crashed: {reference.Crash}");
        if (d.Count > 0) return d;
        if (reference.Status != other.Status) d.Add($"outcome {reference.Status} against {other.Status}");
        if (!reference.Diagnostics.SequenceEqual(other.Diagnostics, StringComparer.Ordinal)) d.Add("the diagnostic records differ");
        if (reference.HasImage != other.HasImage) d.Add($"image written by {(reference.HasImage ? reference.Writer : other.Writer)} only");
        if (!reference.HasImage || !other.HasImage) return d;
        if (reference.Run is null || other.Run is null)
        {
            if ((reference.Run is null) != (other.Run is null)) d.Add($"run: {(reference.Run is null ? reference.Writer : other.Writer)} not run ({reference.RunSkipped ?? other.RunSkipped})");
            return d;
        }
        RunFacts a = reference.Run, b = other.Run;
        if (a.ExitCode != b.ExitCode) d.Add($"exit code {a.ExitCode} against {b.ExitCode}");
        if (a.Stdout != b.Stdout) d.Add("standard output differs");
        if (a.Stderr != b.Stderr) d.Add("standard error differs");
        if (!a.Files.SequenceEqual(b.Files)) d.Add($"files written differ ({string.Join(", ", a.Files.Keys.Except(b.Files.Keys).Concat(b.Files.Keys.Except(a.Files.Keys)).Take(5))})");
        return d;
    }

    /// <summary>The twin: the two IL writers' images decode to one view (the plan's section 4.5 item 3).</summary>
    private static List<string> TwinDifferences(WriterImage cecil, WriterImage srm)
    {
        if (cecil.View is null || srm.View is null)
            return cecil.View is null && srm.View is null ? [] : [$"image written by {(cecil.View is null ? "srm" : "cecil")} only"];
        return cecil.View == srm.View ? [] : [.. IlDecodedView.Difference(cecil.View, srm.View, maxLines: 8).Split('\n', StringSplitOptions.RemoveEmptyEntries)];
    }

    /// <summary>The lines only one side holds, at most a few, each prefixed <c>- </c> (reference) or <c>+ </c> (writer).</summary>
    private static List<string> SetDifferences(IReadOnlyList<string> reference, IReadOnlyList<string> other)
    {
        var onlyReference = reference.Except(other, StringComparer.Ordinal).Take(5).Select(l => "- " + l);
        var onlyOther = other.Except(reference, StringComparer.Ordinal).Take(5).Select(l => "+ " + l);
        return [.. onlyReference.Concat(onlyOther)];
    }

    /// <summary>The nondeterminism control (the plan's section 4.5 item 8): the reference writer's compile repeated against itself. Returns false when it agrees with itself, else what moved.</summary>
    private static JsonNode Nondeterminism(ArchOracle.OracleCase c, CensusOptions options, List<WriterImage> first)
    {
        string reference = options.Writers[0];
        List<WriterImage> second = Capture(c, reference, options, null);
        if (second.Count != first.Count) return new JsonArray($"{reference} compiled {first.Count} then {second.Count} times");
        var moved = new JsonArray();
        for (int i = 0; i < first.Count; i++)
        {
            var d = RunDifferences(first[i], second[i]);
            d.AddRange(SetDifferences(first[i].Surface, second[i].Surface));
            d.AddRange(SetDifferences(first[i].VisiblePoints, second[i].VisiblePoints));
            d.AddRange(SetDifferences(first[i].HiddenPoints, second[i].HiddenPoints));
            foreach (string line in d) moved.Add($"compile {i}: {line}");
        }
        return moved.Count == 0 ? false : moved;
    }

    // ── the record ─────────────────────────────────────────────────────────────────────────────────────────────────

    private static JsonObject Column(List<string> differences, WriterImage? reference = null, WriterImage? other = null)
    {
        string status = differences.Count == 0 ? "equal" : "differs";
        if (differences.Count == 0 && reference is { HasImage: true } && other is { HasImage: true } && (reference.Run is null || other.Run is null))
            status = "not-run";
        return new JsonObject { ["status"] = status, ["differences"] = new JsonArray([.. differences.Take(8).Select(d => (JsonNode?)d)]) };
    }

    private static JsonObject SkeletonJson(SkeletonColumn column) => new()
    {
        ["status"] = column.Status,
        ["statements"] = column.Statements,
        ["differences"] = new JsonArray([.. column.Differences.Take(8).Select(d => (JsonNode?)d)]),
    };

    private static JsonNode? TreeJson(TreeFacts? tree)
    {
        if (tree is null) return null;
        var families = new JsonObject();
        foreach (var (family, count) in tree.Census.Families)
            families[family.ToString()] = new JsonObject { ["nodes"] = count.Nodes, ["raw"] = count.RawNodes };
        var sites = new JsonObject();
        foreach (var (site, n) in tree.Census.RawSites) sites[site] = n;
        var moves = new JsonObject();
        foreach (var (cell, n) in tree.Moves) moves[cell] = n;
        return new JsonObject
        {
            ["families_used"] = new JsonArray([.. tree.Census.FamiliesUsed.Select(f => (JsonNode?)f.ToString())]),
            ["families"] = families,
            ["raw_nodes"] = tree.Census.RawNodes,
            ["raw_sites"] = sites,
            ["tree_hash"] = tree.Hash,
            ["tree_check"] = new JsonArray([.. tree.Check.Take(8).Select(f => (JsonNode?)f)]),
            ["admitted_auto"] = tree.Auto.Admitted,
            ["admitted_explicit"] = tree.Explicit.Admitted,
            ["declined"] = new JsonArray([.. tree.Explicit.Reasons.Take(3).Select(r => (JsonNode?)r.ToString())]),
            ["moves"] = moves,
        };
    }

    private static JsonObject WriterJson(WriterImage image)
    {
        var verify = new JsonObject
        {
            ["findings"] = image.Verify.Count(f => f.Class is null),
            ["tagged"] = image.Verify.Count(f => f.Class is not null),
            ["first"] = new JsonArray([.. image.Verify.Where(f => f.Class is null).Take(3).Select(f => (JsonNode?)f.Text)]),
        };
        var json = new JsonObject
        {
            ["status"] = image.Status,
            ["crash"] = image.Crash,
            ["tree_check"] = new JsonArray([.. image.TreeCheck.Take(8).Select(f => (JsonNode?)f)]),
            ["image"] = image.HasImage,
            ["verify"] = verify,
            ["surface"] = image.Surface.Count,
            ["visible_points"] = image.VisiblePoints.Count,
            ["hidden_points"] = image.HiddenPoints.Count,
        };
        if (image.Run is { } run)
            json["run"] = new JsonObject { ["exit"] = run.ExitCode, ["stdout"] = run.Stdout.Length, ["stderr"] = run.Stderr.Length, ["files"] = run.Files.Count };
        else
            json["run"] = image.RunSkipped;
        return json;
    }

    // ── the verb ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The census of <paramref name="cases"/>, one JSON object per line in id order, into <paramref name="outPath"/>. Returns 0, or 4 when the census itself failed on a case
    /// (a case that carries an <c>error</c>; a writer's crash is a datum, never that).</summary>
    public static int Run(IReadOnlyList<ArchOracle.OracleCase> cases, int jobs, CensusOptions options, string outPath, TextWriter stdout)
    {
        var lines = new string[cases.Count];
        int failed = 0;
        Parallel.For(0, cases.Count, new ParallelOptions { MaxDegreeOfParallelism = jobs }, i =>
        {
            JsonObject record = Observe(cases[i], options);
            if (record.ContainsKey("error")) Interlocked.Increment(ref failed);
            lines[i] = record.ToJsonString(new JsonSerializerOptions { WriteIndented = false });
        });
        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(outPath))!);
        File.WriteAllText(outPath, lines.Length == 0 ? "" : string.Join("\n", lines) + "\n");
        stdout.WriteLine($"cil census of {cases.Count} cases written to {outPath} ({failed} with a census error)");
        return failed == 0 ? 0 : 4;
    }
}
