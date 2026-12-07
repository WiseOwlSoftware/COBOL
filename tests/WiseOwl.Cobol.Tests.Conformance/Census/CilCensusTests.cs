// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json.Nodes;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance.Census;

/// <summary>
/// THE CIL CENSUS, PROVEN END TO END (kb/Work PB6861; the Cecil parity plan, section 4.1 W1-5): the census runs over cases it builds itself, and every column of its record is
/// exercised. While no construct family is Converted, <see cref="Admission"/> declines every real program, so the columns an admitted program fills (the D4 run, the D5 sets, the twin, the
/// skeleton hook) would be read by nobody; the PLANTED case forces admission (<see cref="CensusOptions.Decide"/>) so they are, and the PLANTED nondeterministic case makes the
/// reference writer differ from itself so the control of section 4.5 item 8 runs. The tests state no fact about which families are converted (a package that converts one must not
/// edit them), only the invariants of the record.
/// </summary>
public sealed class CilCensusTests
{
    private static string Fixed(string body) =>
        string.Join("\n", body.Replace("\r\n", "\n").Split('\n').Select(line => line.Length == 0 ? "" : "       " + line)) + "\n";

    private static ArchOracle.OracleCase Case(string id, Func<string> source) => new(id, "planted", () => ArchOracle.InScratch(dir =>
    {
        string path = Path.Combine(dir, "planted.cob");
        File.WriteAllText(path, source());
        return CompiledProgramCache.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023), Path.Combine(dir, "planted.dll"), SourceFormat: InitialReferenceFormat.Fixed));
    }));

    /// <summary>The program every IL writer takes today (it uses only what the CIL lowering covers: an elementary numeric DISPLAY integer item, MOVE to it, DISPLAY of a literal and the item):
    /// one MOVE of a numeric literal to a numeric item, and one DISPLAY.</summary>
    private static string Hello() => Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PLANTED.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9(4).
        PROCEDURE DIVISION.
            MOVE 5 TO A.
            DISPLAY "HELLO" A.
            STOP RUN.

        """);

    private static JsonObject Census(ArchOracle.OracleCase c, CensusOptions options) => CilCensus.Observe(c, options);

    /// <summary>The tree columns are read from the lowered tree: the families that built it, its raw-text nodes and the admission verdicts, which obey the policies' order (a program auto takes,
    /// explicit takes) and agree with <see cref="Admission.Decide"/> read directly.</summary>
    [Fact]
    public void TheTreeColumns_ReadTheLoweredTree()
    {
        JsonObject record = Census(Case("planted/tree", Hello), new CensusOptions { Run = false, Writers = ["csharp"] });
        Assert.False(record.ContainsKey("error"), record["error"]?.ToString());
        JsonObject tree = record["tree"]!.AsArray().Single()!.AsObject();
        JsonObject families = tree["families"]!.AsObject();
        Assert.NotEmpty(families);
        Assert.Equal([.. families.Select(f => f.Key)], tree["families_used"]!.AsArray().Select(f => f!.GetValue<string>()));
        Assert.Equal(families.Sum(f => f.Value!["raw"]!.GetValue<int>()), tree["raw_nodes"]!.GetValue<int>());
        Assert.Equal(tree["raw_sites"]!.AsObject().Sum(s => s.Value!.GetValue<int>()), tree["raw_nodes"]!.GetValue<int>());
        Assert.True(!tree["admitted_auto"]!.GetValue<bool>() || tree["admitted_explicit"]!.GetValue<bool>(), "auto's floor (Lowered) is above explicit's (Converted)");
        if (tree["raw_nodes"]!.GetValue<int>() > 0)
            Assert.False(tree["admitted_explicit"]!.GetValue<bool>(), "a module with a raw-text node is declined under every policy");
        Assert.Empty(tree["tree_check"]!.AsArray());
        // One MOVE of a numeric literal to a numeric item: a Convert store from a numeric literal to the numeric category.
        Assert.Equal(1, tree["moves"]!["Convert|NumericLiteral|Numeric"]!.GetValue<int>());
    }

    /// <summary>A planted admitted case exercises the writer columns: each IL writer compiled and ran the program, ILVerify and the sets were read, the twin compared, and the skeleton hook's
    /// column carries through under the name W1-6 fills.</summary>
    [Fact]
    public void AnAdmittedCase_FillsEveryWriterColumn()
    {
        var options = new CensusOptions
        {
            Decide = static (_, _) => new AdmissionResult(true, []),
            Skeleton = static (_, _) => new SkeletonColumn("differs", 3, ["Type::Method (1,1)-(1,9): a member reference differs"]),
        };
        JsonObject record = Census(Case("planted/admitted", Hello), options);
        Assert.False(record.ContainsKey("error"), record["error"]?.ToString());
        JsonObject tree = record["tree"]!.AsArray().Single()!.AsObject();
        Assert.True(tree["admitted_auto"]!.GetValue<bool>());
        Assert.True(tree["admitted_explicit"]!.GetValue<bool>());

        JsonObject writers = record["writers"]!.AsObject();
        Assert.Equal(["csharp", "cecil", "srm"], writers.Select(w => w.Key));
        foreach (var (writer, images) in writers)
        {
            JsonObject image = images!.AsArray().Single()!.AsObject();
            Assert.Equal("Success", image["status"]!.GetValue<string>());
            Assert.True(image["image"]!.GetValue<bool>(), writer);
            Assert.Equal(0, image["verify"]!["findings"]!.GetValue<int>());
            Assert.NotEqual(0, image["surface"]!.GetValue<int>());
            Assert.NotEqual(0, image["visible_points"]!.GetValue<int>());
            // The run is the program's own: DISPLAY writes "HELLO", then A's four digit positions zero-padded (the decimal device form of an unsigned 9(4) holding 5) and a line end;
            // STOP RUN of a main program is a normal termination, exit status 0.
            JsonObject run = image["run"]!.AsObject();
            Assert.Equal(0, run["exit"]!.GetValue<int>());
            Assert.Equal(10, run["stdout"]!.GetValue<int>());
        }

        JsonObject compare = record["compare"]!.AsArray().Single()!.AsObject();
        foreach (string writer in (string[])["cecil", "srm"])
        {
            JsonObject column = compare[writer]!.AsObject();
            Assert.Equal("equal", column["d4"]!["status"]!.GetValue<string>());
            foreach (string key in (string[])["d4", "d5_surface", "d5_visible_points", "d5_hidden_points"])
                Assert.Contains(column[key]!["status"]!.GetValue<string>(), (string[])["equal", "differs"]);
            Assert.Equal("equal", column["d5_surface"]!["status"]!.GetValue<string>());
            JsonObject skeleton = compare["skeleton"]![writer]!.AsObject();
            Assert.Equal("differs", skeleton["status"]!.GetValue<string>());
            Assert.Equal(3, skeleton["statements"]!.GetValue<int>());
        }
        Assert.Equal("equal", compare["twin"]!["status"]!.GetValue<string>());
    }

    /// <summary>Without a skeleton differential the column is stated, not absent: <c>not-measured</c>, so the promotion report can say what it did not see.</summary>
    [Fact]
    public void TheSkeletonColumn_IsNotMeasuredUntilADifferentialIsAttached()
    {
        JsonObject record = Census(Case("planted/skeleton", Hello), new CensusOptions { Run = false, Writers = ["csharp", "cecil"] });
        JsonObject compare = record["compare"]!.AsArray().Single()!.AsObject();
        Assert.Equal("not-measured", compare["skeleton"]!["cecil"]!["status"]!.GetValue<string>());
    }

    /// <summary>A writer that declines a program the reference compiled is a refusal (the writer's reason), never a difference: the promotion bar reads admitted programs only, and counts a
    /// refusal of one as a failure there.</summary>
    [Fact]
    public void AWriterRefusal_IsRecordedWithItsReason()
    {
        // A file-organization program is outside the CIL lowering's coverage until its family converts, so cecil declines it while csharp compiles it.
        string source = Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PLANTED.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "planted.dat" ORGANIZATION IS LINE SEQUENTIAL.
            DATA DIVISION.
            FILE SECTION.
            FD F.
            01 R PIC X(10).
            PROCEDURE DIVISION.
                OPEN OUTPUT F.
                CLOSE F.
                STOP RUN.

            """);
        JsonObject record = Census(Case("planted/refusal", () => source), new CensusOptions { Run = false, Writers = ["csharp", "cecil"] });
        JsonObject cecil = record["compare"]!.AsArray().Single()!["cecil"]!.AsObject();
        if (cecil["status"]?.GetValue<string>() == "refused")
            Assert.False(string.IsNullOrEmpty(cecil["reason"]!.GetValue<string>()));
        else
            Assert.Equal("equal", cecil["d4"]!["status"]!.GetValue<string>());
    }

    /// <summary>The nondeterminism control (section 4.5 item 8): a case whose compile differs from itself is listed with what moved, and a deterministic one is not.</summary>
    [Fact]
    public void TheControl_ListsACaseThatDiffersFromItself_AndNoOther()
    {
        int compiles = 0;
        // Each compile displays a literal no other compile did: the reference differs from the other writer, so the control runs, and then from itself.
        ArchOracle.OracleCase unstable = Case("planted/unstable", () => Hello().Replace("\"HELLO\"", $"\"N{Interlocked.Increment(ref compiles)}\"", StringComparison.Ordinal));
        JsonObject record = Census(unstable, new CensusOptions { Writers = ["csharp", "cecil"] });
        Assert.False(record.ContainsKey("error"), record["error"]?.ToString());
        JsonArray moved = Assert.IsType<JsonArray>(record["nondeterministic"]);
        Assert.NotEmpty(moved);
        Assert.Contains("standard output differs", moved.Select(m => m!.GetValue<string>()).First(), StringComparison.Ordinal);

        Assert.False(Census(Case("planted/stable", Hello), new CensusOptions { Writers = ["csharp", "cecil"] })["nondeterministic"]!.GetValue<bool>());
    }
}
