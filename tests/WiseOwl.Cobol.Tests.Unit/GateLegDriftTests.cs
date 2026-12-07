// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// THE ARMS OF THIS CLASS are numbered as docs/rearchitecture/DESIGN-test-build-ci.md §3.14.4 numbers them, and each
// is ONE self-contained test method whose name starts with its arm:
//   (2) the orderer runs the named classes first, then longest first, and its output is a permutation of its input
//   (4) every test project under tests/ that the gate runs links tests/_shared/Gate/
//   (5) no discovered display name in a gated assembly contains the repository root
// Arms (3) and (6), and the ONE SHAPE sweep, check the pipeline's SCRIPTS, so they are the scripts' own (kb/Work PB4395):
// scripts/self_test_arms.py holds the arms gate.py's and test_population.py's self-tests declare, test_population.py's runs its caller, trx-writer
// and trx-reader audits over the real tree, and `gate.py --audit-shape` is the gate's ONE SHAPE audit.

using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared.Gate;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using Xunit.Abstractions;
using Xunit.Sdk;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE GATE'S TEST-ASSEMBLY HALF (kb/Work PB1708, PB4328, PB4329; DESIGN-test-build-ci.md §3.14.3–3.14.4): the test
/// orderer (tests/_shared/Gate/GateOrderer.cs <c>GateOrderer</c>) only orders, its output checked to be a permutation; CI's shard
/// variable, weights file and deal; this assembly names GateTestFramework; and no discovered case carries the repository
/// root. What the gate's SCRIPTS must hold (the population check's arms, the scrubbed <c>dotnet test</c> callers, the trx
/// writers and readers, the one shape) is their own self-tests' and audits' (kb/Work PB4395: a compiler test reading a
/// script made every change to it a compiler change).
/// </summary>
/// <remarks>
/// <para>
/// The arms are numbered as in section 3.14.4: (2) the orderer, (4) the links, (5) no repository root in a name. Arm
/// (4)'s and (5)'s per-assembly halves also run in the Conformance, RepoDrift and Characterization assemblies (their own
/// GateLegDriftTests), because each audits the assembly it runs in. Arm (4) over the tree (every test project links
/// tests/_shared/Gate/) reads every test project, so it is the RepoDrift assembly's (kb/Work PB5230).
/// </para>
/// </remarks>
public sealed class GateLegDriftTests
{
    // ── Arm (2): the orderers ─────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A case with a planted display name; only the orderers see it, and nothing serializes it.</summary>
    private sealed class PlantedCase : LongLivedMarshalByRefObject, ITestCase
    {
        /// <summary>xunit's serialization contract (xUnit3001); a planted case is never deserialized.</summary>
        public PlantedCase() => throw new NotSupportedException("a planted case is never deserialized");

        public PlantedCase(string displayName, ITestMethod testMethod)
        {
            DisplayName = displayName;
            TestMethod = testMethod;
        }

        public string DisplayName { get; }
        public string? SkipReason => null;
        public ISourceInformation? SourceInformation { get; set; }
        public ITestMethod TestMethod { get; }
        public object[]? TestMethodArguments => null;
        public Dictionary<string, List<string>> Traits { get; } = new();
        public string UniqueID { get; } = Guid.NewGuid().ToString("N");
        public void Deserialize(IXunitSerializationInfo info) => throw new NotSupportedException();
        public void Serialize(IXunitSerializationInfo info) => throw new NotSupportedException();
    }

    internal void PlantedMethod() { }

    private static ITestMethod MethodIn(ITestCollection collection) =>
        new TestMethod(new TestClass(collection, Reflector.Wrap(typeof(GateLegDriftTests))),
            Reflector.Wrap(typeof(GateLegDriftTests).GetMethod(nameof(PlantedMethod),
                BindingFlags.Instance | BindingFlags.NonPublic)!));

    /// <summary>THE ORDER (kb/Work PB4328): the collections whose classes the gate names first, then longest first by the
    /// weights (a collection weighs its classes' sum, an unnamed class the default), ties in xunit's order; the first
    /// classes come from the file <see cref="GateOrderer.FirstVariable"/> names, and none when it is unset.</summary>
    [Fact]
    public void Arm2_TheOrderer_RunsTheNamedClassesFirst_ThenLongestFirst_AndReturnsAPermutation()
    {
        var assembly = new TestAssembly(Reflector.Wrap(typeof(GateLegDriftTests).Assembly));
        var light = new TestCollection(assembly, null, "light");
        var heavy = new TestCollection(assembly, null, "heavy");
        var named = new TestCollection(assembly, null, "named");
        var unknown = new TestCollection(assembly, null, "unknown");
        ITestCase Case(ITestCollection collection, Type type) => new PlantedCase(type.Name,
            new TestMethod(new TestClass(collection, Reflector.Wrap(type)),
                Reflector.Wrap(typeof(GateLegDriftTests).GetMethod(nameof(PlantedMethod), BindingFlags.Instance | BindingFlags.NonPublic)!)));
        TestWeights weights = TestWeights.Parse(Encoding.UTF8.GetBytes(
            "{\"schema\": 1, \"default_seconds\": 5, \"assemblies\": {\"Unit\": {\""
            + typeof(string).FullName + "\": 10, \"" + typeof(int).FullName + "\": 90, \"" + typeof(long).FullName + "\": 1}}}"));
        var cases = new List<ITestCase>
        {
            Case(light, typeof(string)), Case(heavy, typeof(int)), Case(named, typeof(long)), Case(unknown, typeof(Guid)),
        };
        string file = Path.Combine(ScratchDirectory.Create("gate-first-"),"first-classes.txt");
        File.WriteAllText(file, typeof(long).FullName + "\n\n");
        try
        {
            GateOrderer orderer = GateOrderer.For("Unit", weights, n => n == GateOrderer.FirstVariable ? file : null);
            Assert.Equal(new[] { typeof(long).FullName }, orderer.First);
            var collections = new List<ITestCollection> { light, unknown, heavy, named };
            Assert.Equal(new ITestCollection[] { named, heavy, light, unknown },
                orderer.Collections(cases).OrderTestCollections(collections).ToList());
            GateOrderer unnamed = GateOrderer.For("Unit", weights, _ => null);
            Assert.Empty(unnamed.First);
            Assert.Equal(new ITestCollection[] { heavy, light, unknown, named },
                unnamed.Collections(cases).OrderTestCollections(collections).ToList());
            Assert.ThrowsAny<IOException>(() => GateOrderer.For("Unit", weights, _ => file + ".absent"));
        }
        finally
        {
            ScratchDirectory.Remove(Path.GetDirectoryName(file)!);
        }
    }

    /// <summary>xunit trusts an orderer's output: a dropped case would silently never run. The permutation check
    /// must THROW on every way an order can lose or invent a case (xunit then keeps its own complete order).</summary>
    [Fact]
    public void Arm2_APlantedNonPermutation_Throws()
    {
        object a = new(), b = new(), c = new();
        List<object> input = [a, b, c, a];
        var planted = new (string Arm, Func<IReadOnlyList<object>, IEnumerable<object>> Order)[]
        {
            ("drops one", xs => xs.Skip(1)),
            ("repeats one", xs => xs.Append(b)),
            ("swaps one for a stranger", xs => xs.Take(3).Append(new object())),
            ("collapses a repeat", xs => xs.Distinct().Append(c)),
            ("empty", _ => []),
        };
        foreach (var (arm, order) in planted)
        {
            var ex = Record.Exception(() => GateOrder.Permutation(input, order));
            Assert.True(ex is InvalidOperationException, $"the permutation check let '{arm}' through");
        }

        Assert.Equal(new[] { c, a, b, a }, GateOrder.Permutation(input, xs => [xs[2], xs[0], xs[1], xs[3]]));
    }

    // ── CI's weighted shards (kb/Work PB4329): the shard variable, the weights file and the deal ───────────────────

    [Fact]
    public void Shard_ReadsKOfN_AndRefusesEveryOtherSpelling()
    {
        GateShard? Read(string? value) => GateShard.Read(name => name == GateShard.Variable ? value : null);

        Assert.Null(Read(null));
        Assert.Null(Read(""));                      // an empty value is unset, as Windows cannot hold one
        Assert.Equal(new GateShard(3, 7), Read("3/7"));
        Assert.Equal(new GateShard(1, 1), Read("1/1"));
        Assert.Equal("5/5", Read("5/5")!.ToString());
        foreach (string bad in new[] { "0/7", "8/7", "3/0", "3", "3-7", " 3/7", "3/7 ", "03/7", "-1/7", "3/7/9", "k/N", "1000/1000" })
        {
            var ex = Assert.Throws<GateShardException>(() => Read(bad));
            Assert.Contains($"'{bad}'", ex.Message, StringComparison.Ordinal);
        }
    }

    /// <summary>The deal of the design (kb/Work PB4329): every class the file names, of every assembly, heaviest first to
    /// the lightest shard so far (ties to the lowest), then this assembly's unnamed classes at the default weight in
    /// ordinal order. Worked by hand: A 50 to shard 1, X 40 (another assembly) to 2, B 30 to 3, C 20 to 3 (load 30), D 10
    /// to 2 (load 40), then New1 to 1 (50, 50, 50: the lowest) and New2 to 2 (55, 50, 50).</summary>
    [Fact]
    public void Shard_Deal_IsLongestFirstOverEveryAssembly_ThenTheUnnamedAtTheDefault()
    {
        TestWeights weights = TestWeights.Parse(Encoding.UTF8.GetBytes(
            """{"schema": 1, "default_seconds": 5, "assemblies": {"Unit": {"A": 50, "B": 30, "C": 20, "D": 10}, "Conformance": {"X": 40}}}"""));
        Dictionary<string, int> dealt = weights.Deal(3, "Unit", ["D", "New2", "A", "C", "New1", "B", "A"], OneLegFamilies.None, "Linux");

        Assert.Equal(new Dictionary<string, int> { ["A"] = 1, ["B"] = 3, ["C"] = 3, ["D"] = 2, ["New1"] = 1, ["New2"] = 2 },
            dealt.Where(e => e.Key != "X").ToDictionary());
        Assert.False(dealt.ContainsKey("X"), "another assembly's class is dealt, but never named in this one's map");
        Assert.Equal(dealt, weights.Deal(3, "Unit", ["New1", "B", "New2", "C", "D", "A"], OneLegFamilies.None, "Linux"));   // the order of discovery is irrelevant
        Assert.Equal(1, weights.Deal(1, "Unit", ["A", "New1"], OneLegFamilies.None, "Linux").Values.Distinct().Single());
        Assert.Throws<ArgumentOutOfRangeException>(() => weights.Deal(0, "Unit", ["A"], OneLegFamilies.None, "Linux"));
    }

    /// <summary>A partitioned family is dealt BY COUNT (kb/Work PB6613): its partitions are equal shares of one body of
    /// work whose wall in a shard follows how many of them the shard runs at once, so every shard holds the floor or the
    /// ceiling of the family over the count, whatever their weights. Worked by hand over 2 shards: F_P0 (100) to 1; F_P1,
    /// F_P2 and F_P3 (10 each) may each go only to a shard holding the fewest of the family, so F_P1 to 2, F_P2 to 2 (the
    /// lighter of two shards holding one each: 100 against 10), F_P3 to 1; then Solo (5) to the lighter shard 2. Longest
    /// first alone would have put the three light partitions together on shard 2. A class that only resembles a
    /// partition (F_P, F_Px, F_Q1) is dealt by weight alone, and a partition the file does not name is dealt by count
    /// too.</summary>
    [Fact]
    public void Shard_Deal_SpreadsEveryPartitionedFamilyByCount_WhateverItsWeights()
    {
        TestWeights weights = TestWeights.Parse(Encoding.UTF8.GetBytes(
            """{"schema": 1, "default_seconds": 1, "assemblies": {"Unit": {"F_P0": 100, "F_P1": 10, "F_P2": 10, "F_P3": 10, "Solo": 5}}}"""));
        Assert.Equal(new Dictionary<string, int> { ["F_P0"] = 1, ["F_P1"] = 2, ["F_P2"] = 2, ["F_P3"] = 1, ["Solo"] = 2 },
            weights.Deal(2, "Unit", ["F_P0", "F_P1", "F_P2", "F_P3", "Solo"], OneLegFamilies.None, "Linux"));

        // An unnamed fifth partition joins its family's count: shards 1 and 2 hold two each, so F_P4 goes to the lighter.
        Dictionary<string, int> grown = weights.Deal(2, "Unit", ["F_P0", "F_P1", "F_P2", "F_P3", "F_P4", "Solo"], OneLegFamilies.None, "Linux");
        Assert.Equal(2, grown["F_P4"]);
        foreach (int count in new[] { 1, 2, 3, 4, 5 })
        {
            Dictionary<string, int> dealt = weights.Deal(count, "Unit", ["F_P0", "F_P1", "F_P2", "F_P3", "F_P4"], OneLegFamilies.None, "Linux");
            int[] held = [.. Enumerable.Range(1, count).Select(k => dealt.Count(e => e.Key.StartsWith("F_P", StringComparison.Ordinal) && e.Value == k))];
            Assert.True(held.Max() - held.Min() <= 1, $"{count} shards hold {string.Join(", ", held)} of five partitions");
        }

        Assert.Equal("Ns.F_P", TestWeights.PartitionStem("Ns.F_P12"));
        Assert.Equal("F_P", TestWeights.PartitionStem("F_P0"));
        Assert.All(new[] { "F_P", "F_Px", "F_Q1", "FP1", "P1", "_P", "F_P1x", "" }, c => Assert.Null(TestWeights.PartitionStem(c)));
    }

    /// <summary>Every case runs in exactly one shard: the union of every shard's cases is the input, each once, in its
    /// discovery order, whatever the weights know (a class the file never heard of included).</summary>
    [Fact]
    public void Shard_CasesOf_PartitionsTheCasesByClass_EveryCaseInExactlyOneShard()
    {
        var assembly = new TestAssembly(Reflector.Wrap(typeof(GateLegDriftTests).Assembly));
        var collection = new TestCollection(assembly, null, "planted");
        ITestCase Case(Type type, string name) => new PlantedCase(name,
            new TestMethod(new TestClass(collection, Reflector.Wrap(type)),
                Reflector.Wrap(typeof(GateLegDriftTests).GetMethod(nameof(PlantedMethod), BindingFlags.Instance | BindingFlags.NonPublic)!)));
        var cases = new List<ITestCase>
        {
            Case(typeof(string), "S.One"), Case(typeof(int), "I.One"), Case(typeof(string), "S.Two"),
            Case(typeof(Uri), "U.One"), Case(typeof(Guid), "G.One"), Case(typeof(int), "I.Two"),
        };
        TestWeights weights = TestWeights.Parse(Encoding.UTF8.GetBytes(
            """{"schema": 1, "default_seconds": 1, "assemblies": {"Unit": {"System.String": 9, "System.Int32": 8, "System.Uri": 2}}}"""));

        foreach (int count in new[] { 1, 2, 3, 7 })
        {
            var shards = Enumerable.Range(1, count).Select(k => new GateShard(k, count).CasesOf(cases, "Unit", weights, OneLegFamilies.None, "Linux")).ToList();
            var all = shards.SelectMany(s => s).ToList();
            Assert.True(all.Count == cases.Count && cases.All(c => all.Count(o => ReferenceEquals(o, c)) == 1),
                $"{count} shards: not every case exactly once");
            Assert.All(shards, s => Assert.Equal(cases.Where(s.Contains), s));                          // discovery order kept
            Assert.All(shards, s => Assert.True(s.Select(GateShard.ClassOf).Distinct().All(cls =>
                s.Count(c => GateShard.ClassOf(c) == cls) == cases.Count(c => GateShard.ClassOf(c) == cls)),
                "a class is split across shards"));
        }
    }

    // ── One-leg families (kb/Work PB6591, PB6592): the family is dealt to no shard of the other leg ──────────────

    private const string FamilyStem = "Fam.Drift_P";

    private static readonly OneLegFamilies LinuxFamily = OneLegFamilies.Parse(Encoding.UTF8.GetBytes(
        """{"schema": 1, "families": [{"assembly": "Unit", "stem": "Fam.Drift_P", "leg": "Linux"}]}"""));

    private static readonly TestWeights FamilyWeights = TestWeights.Parse(Encoding.UTF8.GetBytes(
        """
        {"schema": 1, "default_seconds": 5, "assemblies": {"Unit": {"Fam.Drift_P0": 90, "Fam.Drift_P1": 80, "Fam.Drift_P2": 70,
        "A": 50, "B": 40, "C": 30, "D": 20}, "Conformance": {"Fam.Drift_P0": 60}}}
        """));

    /// <summary>The dealer leaves the family off the other leg, and its weight out of that leg's deal. Worked by hand over
    /// 2 shards on Windows (the family's 90, 80 and 70 do not exist): Conformance's own Fam.Drift_P0 (60, another assembly,
    /// no part of the family) to 1, A 50 to 2, B 40 to 2 (50 against 60), C 30 to 1 (90, 90), D 20 to 1 (the tie to the
    /// lowest; 110, 90); then the unnamed Fam.Drift_P and Fam.Drift_Px (they only begin with the stem) at the default 5, in
    /// ordinal order, both to the lighter shard 2. On Linux the family is dealt, longest first: P0 (90) to 1.</summary>
    [Fact]
    public void OneLeg_Deal_LeavesTheFamilyOffTheOtherLeg_AndItsWeightOutOfThatLegsDeal()
    {
        string[] present = ["Fam.Drift_P0", "Fam.Drift_P1", "Fam.Drift_P2", "A", "B", "C", "D", "Fam.Drift_Px", "Fam.Drift_P"];
        Dictionary<string, int> windows = FamilyWeights.Deal(2, "Unit", present, LinuxFamily, "Windows");
        Assert.All(new[] { "Fam.Drift_P0", "Fam.Drift_P1", "Fam.Drift_P2" }, c => Assert.False(windows.ContainsKey(c), c));
        Assert.Equal(new Dictionary<string, int>
            { ["A"] = 2, ["B"] = 2, ["C"] = 1, ["D"] = 1, ["Fam.Drift_P"] = 2, ["Fam.Drift_Px"] = 2 }, windows);
        Dictionary<string, int> linux = FamilyWeights.Deal(2, "Unit", present, LinuxFamily, "Linux");
        Assert.Equal(present.Order(StringComparer.Ordinal), linux.Keys.Order(StringComparer.Ordinal));
        Assert.Equal(1, linux["Fam.Drift_P0"]);
    }

    // Partition classes of a planted family: their full names are one stem and an index.
    private sealed class OneLegPlanted_P0;
    private sealed class OneLegPlanted_P1;
    private sealed class OneLegPlanted_P12;

    /// <summary>Every case of a leg runs in exactly one shard of it, the family's on Linux and on no Windows shard, whatever
    /// the shard count: the cases the dealer drops are exactly the family's, and every shard keeps discovery order.</summary>
    [Fact]
    public void OneLeg_CasesOf_PartitionTheOtherClassesOnBothLegs_AndTheFamilyOnItsLegOnly()
    {
        var assembly = new TestAssembly(Reflector.Wrap(typeof(GateLegDriftTests).Assembly));
        var collection = new TestCollection(assembly, null, "planted");
        ITestCase Case(Type type, string name) => new PlantedCase(name,
            new TestMethod(new TestClass(collection, Reflector.Wrap(type)),
                Reflector.Wrap(typeof(GateLegDriftTests).GetMethod(nameof(PlantedMethod), BindingFlags.Instance | BindingFlags.NonPublic)!)));
        string stem = typeof(OneLegPlanted_P0).FullName![..^1];
        OneLegFamilies family = OneLegFamilies.Parse(Encoding.UTF8.GetBytes(
            "{\"schema\": 1, \"families\": [{\"assembly\": \"Unit\", \"stem\": \"" + stem + "\", \"leg\": \"Linux\"}]}"));
        var cases = new List<ITestCase>
        {
            Case(typeof(OneLegPlanted_P0), "F0.a"), Case(typeof(OneLegPlanted_P1), "F1.a"), Case(typeof(OneLegPlanted_P12), "F12.a"),
            Case(typeof(string), "S.One"), Case(typeof(int), "I.One"), Case(typeof(Uri), "U.One"), Case(typeof(string), "S.Two"),
        };
        TestWeights weights = TestWeights.Parse(Encoding.UTF8.GetBytes(
            "{\"schema\": 1, \"default_seconds\": 1, \"assemblies\": {\"Unit\": {\"" + typeof(OneLegPlanted_P0).FullName
            + "\": 300, \"System.String\": 9, \"System.Int32\": 8}}}"));
        var familyCases = cases.Where(c => OneLegFamilies.IsPartitionOf(GateShard.ClassOf(c), stem)).ToList();
        Assert.Equal(3, familyCases.Count);

        foreach (int count in new[] { 1, 2, 5 })
        {
            foreach (string leg in new[] { "Linux", "Windows" })
            {
                var shards = Enumerable.Range(1, count)
                    .Select(k => new GateShard(k, count).CasesOf(cases, "Unit", weights, family, leg)).ToList();
                var all = shards.SelectMany(s => s).ToList();
                var expected = leg == "Linux" ? cases : cases.Except(familyCases).ToList();
                Assert.True(all.Count == expected.Count && expected.All(c => all.Count(o => ReferenceEquals(o, c)) == 1),
                    $"{leg}, {count} shards: not exactly the expected cases, each once");
                Assert.All(shards, s => Assert.Equal(cases.Where(s.Contains), s));
            }
        }
    }

    /// <summary>The declaration's stem matches a partition (the stem and its index digits) and nothing else.</summary>
    [Fact]
    public void OneLeg_StemMatching_IsThePartitionIndexAndNothingMore()
    {
        Assert.True(OneLegFamilies.IsPartitionOf("N.Fam_P0", "N.Fam_P"));
        Assert.True(OneLegFamilies.IsPartitionOf("N.Fam_P31", "N.Fam_P"));
        Assert.True(OneLegFamilies.IsPartitionOf("N.Fam_P99", "N.Fam_P"));          // a partition added later, no edit
        Assert.False(OneLegFamilies.IsPartitionOf("N.Fam_P", "N.Fam_P"));           // the bare stem
        Assert.False(OneLegFamilies.IsPartitionOf("N.Fam_P1Extra", "N.Fam_P"));
        Assert.False(OneLegFamilies.IsPartitionOf("M.N.Fam_P1", "N.Fam_P"));
        Assert.False(OneLegFamilies.IsPartitionOf("N.Fam_Px1", "N.Fam_P"));
        Assert.True(LinuxFamily.IsOffLeg("Unit", FamilyStem + "7", "Windows"));
        Assert.False(LinuxFamily.IsOffLeg("Unit", FamilyStem + "7", "Linux"));
        Assert.False(LinuxFamily.IsOffLeg("Conformance", FamilyStem + "7", "Windows"));   // another assembly's class
        Assert.False(OneLegFamilies.None.IsOffLeg("Unit", FamilyStem + "7", "Windows"));
    }

    /// <summary>A malformed declaration is refused with its defect named, never read as "no family": a family silently
    /// unexempted would run on both legs.</summary>
    [Fact]
    public void OneLeg_TheDeclarationReader_RefusesEveryMalformedFile()
    {
        foreach (var (arm, text, says) in new[]
                 {
                     ("not JSON", "not json", "not JSON"),
                     ("schema 2", """{"schema": 2, "families": []}""", "not schema 1"),
                     ("no families", """{"schema": 1}""", "no families array"),
                     ("a family not an object", """{"schema": 1, "families": [1]}""", "not an object"),
                     ("no stem", """{"schema": 1, "families": [{"assembly": "A", "leg": "Linux"}]}""", "'stem'"),
                     ("an empty assembly", """{"schema": 1, "families": [{"assembly": " ", "stem": "S", "leg": "Linux"}]}""", "'assembly'"),
                     ("an unknown leg", """{"schema": 1, "families": [{"assembly": "A", "stem": "S", "leg": "macOS"}]}""", "'macOS'"),
                     ("a duplicate", """{"schema": 1, "families": [{"assembly": "A", "stem": "S", "leg": "Linux"}, {"assembly": "A", "stem": "S", "leg": "Windows"}]}""",
                         "declared twice"),
                 })
        {
            var ex = Record.Exception(() => OneLegFamilies.Parse(Encoding.UTF8.GetBytes(text)));
            Assert.True(ex is InvalidDataException && ex.Message.Contains(says, StringComparison.Ordinal),
                $"{arm}: {ex?.GetType().Name}: {ex?.Message}");
        }

        Assert.Empty(OneLegFamilies.Parse("""{"schema": 1, "families": []}"""u8).Families);
    }

    /// <summary>The committed declaration names the runner-drift family on Linux, and every family it names matches a class
    /// the committed weights know in its assembly: a renamed class or a stale stem would leave the family on both legs
    /// (the population check also refuses a stem that matches no listed class).</summary>
    [Fact]
    public void OneLeg_TheCommittedDeclaration_NamesAnExistingFamily()
    {
        OneLegFamilies committed = OneLegFamilies.Embedded();
        Assert.Contains(committed.Families, f => f.Assembly == "Conformance" && f.Leg == "Linux"
            && f.Stem == "WiseOwl.Cobol.Tests.Conformance.BothRunnersVerdictDriftTests_P");
        foreach (var family in committed.Families)
        {
            Assert.True(TestWeights.Embedded().Tenths.Keys.Any(k => k.Assembly == family.Assembly
                    && OneLegFamilies.IsPartitionOf(k.Class, family.Stem)),
                $"the one-leg family '{family.Stem}' matches no class the weights know in {family.Assembly}");
        }

        Assert.Contains(OneLegFamilies.HostLeg(), OneLegFamilies.Legs);
    }

    // ── The retry hook (kb/Work PB5099): a re-gate of a measured tree runs only the cases the file names ───────────

    /// <summary>The retry file is unset or empty (no narrowing), read whole-line and exact (a name keeps its spaces and
    /// every character), skipping only empty lines; a missing file or one naming no case is refused, never read as "run
    /// everything". The cases it keeps are those whose display name it names, in their order; a name no case has
    /// selects nothing (the gate's population check, not the host, names it NEVER RAN).</summary>
    [Fact]
    public void Only_RunsExactlyTheNamedCases_AndRefusesAFileThatNamesNone()
    {
        Assert.Null(GateOnly.Read(_ => null));
        Assert.Null(GateOnly.Read(_ => ""));
        string dir = ScratchDirectory.Create("gate-only-");
        try
        {
            string file = Path.Combine(dir, "only.txt");
            File.WriteAllText(file, "N.Class.Method(a: \"x \")\n\nN.Class.Plain\nN.Class.Method(a: \"y\")\n");
            GateOnly only = GateOnly.Read(n => n == GateOnly.Variable ? file : null)!;
            Assert.Equal(3, only.Names.Count);
            var assembly = new TestAssembly(Reflector.Wrap(typeof(GateLegDriftTests).Assembly));
            var collection = new TestCollection(assembly, null, "planted");
            ITestCase Case(string name) => new PlantedCase(name, MethodIn(collection));
            var cases = new List<ITestCase>
            {
                Case("N.Class.Plain"), Case("N.Class.Method(a: \"x\")"), Case("N.Class.Method(a: \"x \")"),
                Case("N.Class.Other"), Case("N.Class.Method(a: \"y\")"),
            };
            Assert.Equal(new[] { "N.Class.Plain", "N.Class.Method(a: \"x \")", "N.Class.Method(a: \"y\")" },
                only.CasesOf(cases).Select(c => c.DisplayName));
            File.WriteAllText(file, "\n\n");
            var none = Assert.Throws<GateOnlyException>(() => GateOnly.Read(_ => file));
            Assert.Contains("names no case", none.Message, StringComparison.Ordinal);
            Assert.ThrowsAny<IOException>(() => GateOnly.Read(_ => file + ".absent"));
        }
        finally
        {
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>A retry written from the LISTING names a long theory row by its listed form, cut short and ended with
    /// <see cref="GateOnly.Truncation"/>, where the host's case keeps its whole display name (kb/Work PB4333: run
    /// 000004-20261116T085419Z listed a 474-character row in 447, and the eight such rows it named never ran). The listed
    /// form names every case its stem begins; a row whose own argument is cut short (<c>"ab"···)</c>) is named exactly,
    /// and a stem names no case it does not begin.</summary>
    [Fact]
    public void Only_ALongRowNamedByItsListedForm_Runs()
    {
        string dir = ScratchDirectory.Create("gate-only-listed-");
        try
        {
            string file = Path.Combine(dir, "only.txt");
            File.WriteAllText(file, "N.C.Long(a: \"x\", b: \"y\", " + GateOnly.Truncation + "\nN.C.Short(a: \"ab\"" + GateOnly.Truncation + ")\n");
            GateOnly only = GateOnly.Read(n => n == GateOnly.Variable ? file : null)!;
            var assembly = new TestAssembly(Reflector.Wrap(typeof(GateLegDriftTests).Assembly));
            var collection = new TestCollection(assembly, null, "planted");
            ITestCase Case(string name) => new PlantedCase(name, MethodIn(collection));
            var cases = new List<ITestCase>
            {
                Case("N.C.Long(a: \"x\", b: \"y\", c: \"z\")"), Case("N.C.Long(a: \"x\", b: \"q\", c: \"z\")"),
                Case("N.C.Short(a: \"ab\"" + GateOnly.Truncation + ")"), Case("N.C.Short(a: \"abc\")"),
            };
            Assert.Equal(new[] { "N.C.Long(a: \"x\", b: \"y\", c: \"z\")", "N.C.Short(a: \"ab\"" + GateOnly.Truncation + ")" },
                only.CasesOf(cases).Select(c => c.DisplayName));
        }
        finally
        {
            ScratchDirectory.Remove(dir);
        }
    }

    [Fact]
    public void Shard_TheWeightsReader_RefusesEveryMalformedFile()
    {
        foreach (var (arm, text, says) in new[]
                 {
                     ("not JSON", "not json", "not JSON"),
                     ("schema 2", """{"schema": 2, "default_seconds": 1, "assemblies": {}}""", "not schema 1"),
                     ("no default", """{"schema": 1, "assemblies": {}}""", "default_seconds"),
                     ("a zero default", """{"schema": 1, "default_seconds": 0, "assemblies": {}}""", "default_seconds"),
                     ("no assemblies", """{"schema": 1, "default_seconds": 1}""", "no assemblies"),
                     ("an assembly not an object", """{"schema": 1, "default_seconds": 1, "assemblies": {"Unit": []}}""", "'Unit'"),
                     ("a weight not a number", """{"schema": 1, "default_seconds": 1, "assemblies": {"Unit": {"A": "9"}}}""", "Unit/A"),
                     ("a negative weight", """{"schema": 1, "default_seconds": 1, "assemblies": {"Unit": {"A": -1}}}""", "negative"),
                 })
        {
            var ex = Record.Exception(() => TestWeights.Parse(Encoding.UTF8.GetBytes(text)));
            Assert.True(ex is InvalidDataException && ex.Message.Contains(says, StringComparison.Ordinal),
                $"{arm}: {ex?.GetType().Name}: {ex?.Message}");
        }
    }

    /// <summary>The committed weights (tests/_shared/test-weights.json, embedded) deal the merge group's matrix evenly:
    /// the heaviest of the workflow's 8 Windows and 16 Linux shards carries at most 1.10 times the mean (PIPELINE-REVIEW
    /// section 4.2's "1.05 to 1.10x" over the weights), each leg dealt without the one-leg families declared for the
    /// other (kb/Work PB6592). A regenerated file that deals worse is a design question, not a stale weight.</summary>
    [Fact]
    public void Shard_TheCommittedWeights_DealTheMatrixEvenly()
    {
        TestWeights weights = TestWeights.Embedded();
        Assert.True(weights.Tenths.Count > 500, $"the weights name {weights.Tenths.Count} classes: the file did not load");
        // Which assemblies the weights must name is the targets file's to say (scripts/build_targets.json); RepoDrift's
        // GateLegDriftTests holds the two equal (kb/Work PB5230 review R1-4). This arm deals whatever the file names.
        string[] assemblies = [.. weights.Tenths.Keys.Select(k => k.Assembly).Distinct().Order(StringComparer.Ordinal)];
        Assert.Contains(typeof(GateLegDriftTests).Assembly.GetName().Name!["WiseOwl.Cobol.Tests.".Length..], assemblies);
        OneLegFamilies families = OneLegFamilies.Embedded();
        foreach (var (leg, count) in new[] { ("Windows", 8), ("Linux", 16) })
        {
            var load = new long[count];
            foreach (string assembly in assemblies)
            {
                var named = weights.Tenths.Where(e => e.Key.Assembly == assembly).ToList();
                Dictionary<string, int> dealt = weights.Deal(count, assembly, named.Select(e => e.Key.Class), families, leg);
                foreach (var e in named.Where(e => !families.IsOffLeg(assembly, e.Key.Class, leg)))
                {
                    load[dealt[e.Key.Class] - 1] += e.Value;
                }
            }

            double spread = load.Max() / load.Average();
            Assert.True(spread <= 1.10, $"{leg} {count} shards: the heaviest carries {spread:F3}x the mean ({string.Join(", ", load)} tenths)");
        }
    }

    /// <summary>The committed weights deal every partitioned family of the merge group's matrix by count (kb/Work PB6613):
    /// on each leg every shard holds the floor or the ceiling of each family's dealt partitions over the shard count, so
    /// the Linux leg's 16 shards hold exactly two of the 32 <c>BothRunnersVerdictDriftTests</c> partitions each (DESIGN
    /// section 1.4's sizing rests on it), whatever the weights measured in a deal that put two or three in a shard.</summary>
    [Fact]
    public void Shard_TheCommittedWeights_DealEveryPartitionedFamilyByCount()
    {
        TestWeights weights = TestWeights.Embedded();
        OneLegFamilies families = OneLegFamilies.Embedded();
        string[] assemblies = [.. weights.Tenths.Keys.Select(k => k.Assembly).Distinct().Order(StringComparer.Ordinal)];
        const string RunnerDrift = "WiseOwl.Cobol.Tests.Conformance.BothRunnersVerdictDriftTests_P";
        foreach (var (leg, count) in new[] { ("Windows", 8), ("Linux", 16) })
        {
            var stems = 0;
            foreach (string assembly in assemblies)
            {
                string[] named = [.. weights.Tenths.Keys.Where(k => k.Assembly == assembly).Select(k => k.Class)];
                Dictionary<string, int> dealt = weights.Deal(count, assembly, named, families, leg);
                foreach (var family in dealt.Where(e => TestWeights.PartitionStem(e.Key) is not null)
                             .GroupBy(e => TestWeights.PartitionStem(e.Key)!, StringComparer.Ordinal))
                {
                    stems++;
                    int[] held = [.. Enumerable.Range(1, count).Select(k => family.Count(e => e.Value == k))];
                    Assert.True(held.Max() - held.Min() <= 1,
                        $"{leg} {count} shards hold {string.Join(", ", held)} of {family.Key}'s {family.Count()} partitions");
                    if (family.Key == RunnerDrift)
                    {
                        Assert.True(leg == "Linux" && held.All(h => h == 2), $"{leg}: {family.Key} held {string.Join(", ", held)}");
                    }
                }
            }

            Assert.True(stems > 0, $"{leg}: the committed weights name no partitioned family: the deal-by-count arm asserted nothing");
        }
    }

    // ── Arm (4), this assembly's half: it names the gate's framework ─────────────────────────────────────────────

    [Fact]
    public void Arm4_ThisAssembly_NamesTheGateFramework() =>
        GateLegAudit.AssertNamesTheGateFramework(typeof(GateLegDriftTests).Assembly);

    // ── Arm (5): no discovered case carries the repository root ──────────────────────────────────────────────────

    [Fact]
    public void Arm5_NoDiscoveredCase_CarriesTheRepositoryRoot() =>
        GateLegAudit.AssertNoCaseCarriesTheRoot(typeof(GateLegDriftTests).Assembly);

    /// <summary>This assembly's test host is configured for Server GC (kb/Work PB2526); the Conformance and
    /// Characterization assemblies' own GateLegDriftTests assert the same of theirs.</summary>
    [Fact]
    public void ThisTestHost_IsConfiguredForServerGc() =>
        GateLegAudit.AssertTestHostConfiguredForServerGc(typeof(GateLegDriftTests).Assembly);

    /// <summary>This assembly's test host checks the emit tree of every compile (kb/Work PB6848).</summary>
    [Fact]
    public void ThisTestHost_ChecksTheEmitTree() =>
        GateLegAudit.AssertTestHostChecksTheEmitTree(typeof(GateLegDriftTests).Assembly);

    /// <summary>This assembly embeds the weights CI's shards are dealt by (kb/Work PB4329).</summary>
    [Fact]
    public void ThisAssembly_EmbedsTheShardWeights() =>
        GateLegAudit.AssertEmbedsTheWeights(typeof(GateLegDriftTests).Assembly);

    /// <summary>The audit's witness, on EVERY host for EVERY root shape (kb/Work PB1719): a Windows root and a POSIX
    /// root, both matched as text on either OS, and <c>host</c>, this run's own <see cref="TestRepo.Root"/> — the
    /// form that is real where the test runs. It first planted only a Windows root, so on Linux it proved nothing
    /// and went red in CI (run 36533008383) while every Windows gate was green. The host root is resolved inside
    /// the test: as an argument it would put the root in this case's own name, which arm (5) forbids.</summary>
    [Theory]
    [InlineData("windows")]
    [InlineData("posix")]
    [InlineData("host")]
    public void Arm5_TheRootAudit_FiresOnPlantedOffenders(string shape)
    {
        string root = shape switch
        {
            "windows" => @"E:\COBOL-wt\battery87",
            "posix" => "/home/runner/work/COBOL/COBOL",
            "host" => GateLegAudit.HostRoot,
            _ => throw new ArgumentOutOfRangeException(nameof(shape), shape, "no such root shape"),
        };
        char sep = root.Contains('\\') ? '\\' : '/';
        string path = string.Join(sep, root, "src", "Parsing", "X.cs");
        static string Escaped(string s) => s.Replace("\\", @"\\", StringComparison.Ordinal); // as xunit shows it
        string escapedName = $"N.C.M(path: \"{Escaped(path)}\")";
        string slashName = $"N.C.M(path: \"{path.Replace('\\', '/')}\")";
        string truncatedName = $"N.C.T(path: \"{Escaped(root)[..3]}···\")";   // the root survives only in the argument
        const string cleanName = "N.C.Clean(rel: \"Parsing/X.cs\")";
        var planted = new (string, object[]?)[]
        {
            (escapedName, null),
            (slashName, null),
            (truncatedName, [path]),
            (cleanName, ["Parsing/X.cs"]),
        };

        var offenders = GateLegAudit.RootCarrying(planted, root);

        Assert.Equal(new[] { escapedName, slashName, truncatedName }, offenders);
        Assert.Throws<ArgumentException>(() => GateLegAudit.RootCarrying(planted, sep.ToString()));
    }
}
