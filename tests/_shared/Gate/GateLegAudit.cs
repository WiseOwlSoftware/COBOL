// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
#nullable enable
using System.Reflection;
using Xunit;
using Xunit.Abstractions;
using Xunit.Sdk;

namespace WiseOwl.Cobol.Tests.Shared.Gate;

/// <summary>
/// The per-assembly audits of the gate's leg contract (DESIGN-test-build-ci.md section 3.14.4 arms
/// (4) and (5)). Each gated assembly's <c>GateLegDriftTests</c> runs them over ITSELF, so the check travels with the
/// assembly it audits and needs no other assembly built.
/// </summary>
internal static class GateLegAudit
{
    /// <summary>Arm (4): the assembly names <see cref="GateTestFramework"/> as its xunit framework, by its own
    /// assembly name. xunit resolves the attribute by that name and, on any miss, SILENTLY runs its default
    /// framework — every case, no leg filter — so a wrong name is a gate that never filters.</summary>
    public static void AssertNamesTheGateFramework(Assembly assembly)
    {
        var frameworks = assembly.GetCustomAttributesData()
            .Where(a => a.AttributeType == typeof(TestFrameworkAttribute))
            .Select(a => string.Join(", ", a.ConstructorArguments.Select(x => x.Value)))
            .ToList();
        string expected = $"{typeof(GateTestFramework).FullName}, {assembly.GetName().Name}";
        Assert.True(frameworks.Count == 1 && frameworks[0] == expected,
            $"{assembly.GetName().Name} must carry exactly one assembly-level Xunit.TestFramework attribute naming "
            + $"({expected}) "
            + $"(tests/Directory.Build.props writes it for every test project under tests/); it carries "
            + $"[{string.Join("; ", frameworks)}]. Without it the gate's leg filter never runs and both legs run "
            + "the whole assembly.");
        Assert.True(assembly.GetType(typeof(GateTestFramework).FullName!) is not null,
            $"{assembly.GetName().Name} does not compile tests/_shared/Gate/");
    }

    /// <summary>The assembly carries the weights file CI's shards are dealt by (tests/Directory.Build.props
    /// embeds tests/_shared/test-weights.json as <see cref="TestWeights.ResourceName"/>), it parses, and it names this
    /// assembly's classes. Without it a merge-group shard of this assembly refuses every case, and the merge group is
    /// red on a defect a local run, which sets no shard, never meets.</summary>
    public static void AssertEmbedsTheWeights(Assembly assembly)
    {
        Assert.True(assembly.GetManifestResourceNames().Contains(TestWeights.ResourceName, StringComparer.Ordinal),
            $"{assembly.GetName().Name} does not embed {TestWeights.ResourceName} (tests/Directory.Build.props embeds "
            + "tests/_shared/test-weights.json in every test project)");
        string key = TestWeights.AssemblyKey(assembly.GetName().Name!);
        Assert.True(TestWeights.Embedded().Tenths.Keys.Any(k => k.Assembly == key),
            $"the embedded weights name no class of {key}: regenerate them (python scripts/shard_weights.py generate)");
        Assert.True(assembly.GetManifestResourceNames().Contains(OneLegFamilies.ResourceName, StringComparer.Ordinal),
            $"{assembly.GetName().Name} does not embed {OneLegFamilies.ResourceName} (tests/Directory.Build.props embeds "
            + "tests/_shared/one-leg-families.json in every test project)");
        OneLegFamilies.Embedded();   // parses, or names the defect
    }

    /// <summary>The most heaps a test host's Server GC may be configured with. Server GC defaults to one heap per logical
    /// processor, and on a 32-processor host the GC threads of that many heaps spin between collections when the processors
    /// are contended: alone on a quiet box one Unit leg costs the same with any heap count, but two legs at once used 1,816 and
    /// 1,840 CPU seconds with the default and 1,457 and 1,471 with 8 heaps, four legs 1,931 against 1,353 at the mean, CPU
    /// every gate shares with the others on the box. An explicit heap count also turns DATAS (the runtime's dynamic adaptation
    /// of the heap count) off.</summary>
    public const int MaxGcHeapCount = 16;

    /// <summary>The test host that runs <paramref name="assembly"/> is configured for SERVER garbage collection with a bounded
    /// heap count: <c>tests/Directory.Build.props</c> sets <c>ServerGarbageCollection</c>, which writes
    /// <c>System.GC.Server: true</c> into the assembly's runtimeconfig.json, and <c>System.GC.HeapCount</c>, at most
    /// <see cref="MaxGcHeapCount"/>; the host loads both as AppContext properties. Under the default workstation GC, 32 threads
    /// compiling COBOL spent 69 % of a probe's wall in GC pauses and stopped scaling past about 8 threads.
    /// The CONFIGURED values are asserted, not <see cref="System.Runtime.GCSettings.IsServerGC"/>: the runtime runs
    /// workstation GC on a one-core machine whatever the configuration says, and that is not a regression.</summary>
    public static void AssertTestHostConfiguredForServerGc(Assembly assembly)
    {
        object? configured = AppContext.GetData("System.GC.Server");
        Assert.True(configured is true || (configured is string s && bool.TryParse(s, out bool b) && b),
            $"the test host running {assembly.GetName().Name} is not configured for Server GC (System.GC.Server is "
            + $"{configured ?? "absent"} in its runtimeconfig.json). tests/Directory.Build.props sets "
            + "<ServerGarbageCollection>true</ServerGarbageCollection> for every test project; a project that sets it "
            + "false, or a props change that drops it, puts every compiling thread of the gate's legs behind one "
            + "workstation-GC heap again (kb/Work PB2526).");
        object? heaps = AppContext.GetData("System.GC.HeapCount");
        bool bounded = heaps is not null && int.TryParse(Convert.ToString(heaps, System.Globalization.CultureInfo.InvariantCulture), out int count)
            && count is >= 1 and <= MaxGcHeapCount;
        Assert.True(bounded,
            $"the test host running {assembly.GetName().Name} does not bound its Server GC heaps (System.GC.HeapCount is "
            + $"{heaps ?? "absent"} in its runtimeconfig.json; it must be 1 to {MaxGcHeapCount}). tests/Directory.Build.props sets it for every "
            + "test project: without it one heap per logical processor is made and their GC threads spin on a shared host (kb/Work PB6988).");
    }

    /// <summary>The AppContext switch under which the lowering checks every emit tree it builds (<c>EmitTreeChecker.TestHostSwitch</c>; the Unit assembly's
    /// <c>EmitTreeCheckerTests</c> holds the two spellings equal).</summary>
    public const string CheckEmitTreeSwitch = "WiseOwl.Cobol.Lowering.CheckEmitTree";

    /// <summary>The test host that runs <paramref name="assembly"/> checks the emit tree of every compile in throwing mode (kb/Work PB6848; the Cecil parity plan's D7):
    /// <c>tests/Directory.Build.props</c> writes <see cref="CheckEmitTreeSwitch"/> into the assembly's runtimeconfig.json, and <c>Lowerer.Lower</c> reads it.</summary>
    public static void AssertTestHostChecksTheEmitTree(Assembly assembly)
    {
        Assert.True(AppContext.TryGetSwitch(CheckEmitTreeSwitch, out bool on) && on,
            $"the test host running {assembly.GetName().Name} does not set {CheckEmitTreeSwitch} (tests/Directory.Build.props sets it for every test project): "
            + "its compiles would print an emit tree no check has seen (kb/Work PB6848).");
    }

    /// <summary>This run's repository root AS TEXT, the form arm (5) matches a case name against: no file is read through
    /// it (the BUILD TARGETS audit judges this file's root references so, scripts/build_targets.json).</summary>
    public static string HostRoot => TestRepo.Root;

    /// <summary>Arm (5): no discovered case of <paramref name="assembly"/> carries the repository root in its
    /// display name or in a string argument. A worktree path in a name makes the name differ between the worktree
    /// a case was recorded in and the one a gate runs in, so no record of it could ever key on its name (evidence
    /// <c>b8</c>: 404 Unit rows). Substituting a placeholder is not a fix — xunit truncates a long argument with
    /// <c>···</c> at a fixed length, so the cut moves with the root's length — the test passes a
    /// repository-relative path instead.</summary>
    public static void AssertNoCaseCarriesTheRoot(Assembly assembly)
    {
        var cases = Discover(assembly);
        Assert.True(cases.Count > 0, $"discovery found no case in {assembly.GetName().Name}: the audit saw nothing");
        var offenders = RootCarrying(cases.Select(c => (c.DisplayName, (object[]?)c.TestMethodArguments)), HostRoot);
        Assert.True(offenders.Count == 0,
            $"{offenders.Count} discovered case(s) of {assembly.GetName().Name} carry the repository root "
            + $"'{HostRoot}'; pass a repository-relative path instead. First: "
            + string.Join(" | ", offenders.Take(3)));
    }

    /// <summary>The predicate of arm (5), separate so a drift test can plant offenders and watch it fire.
    /// <paramref name="root"/> is an ABSOLUTE root of either OS's shape — <c>E:\COBOL</c> or <c>/home/runner/COBOL</c>
    /// — and is matched as TEXT, never through the host's path rules: <c>Path.GetFullPath</c> treats a Windows root
    /// as RELATIVE on Linux and prefixes the working directory, so the audit would match nothing there. Its forms are the root as written, with every <c>\</c> as <c>/</c>, and with every
    /// <c>\</c> doubled, as xunit escapes it in a string argument; a POSIX root's three forms coincide.</summary>
    public static List<string> RootCarrying(IEnumerable<(string DisplayName, object[]? Arguments)> cases,
        string root)
    {
        string trimmed = root.TrimEnd('/', '\\');
        if (trimmed.Length == 0)
        {
            // An empty form is contained in every name: the audit would report every case, not the offenders.
            throw new ArgumentException($"'{root}' is not a repository root", nameof(root));
        }

        string[] forms =
        [
            trimmed,
            trimmed.Replace('\\', '/'),
            trimmed.Replace("\\", @"\\", StringComparison.Ordinal),
        ];
        var offenders = new List<string>();
        foreach (var (display, args) in cases)
        {
            bool inName = forms.Any(f => display.Contains(f, StringComparison.OrdinalIgnoreCase));
            bool inArgument = args is not null && args.OfType<string>()
                .Any(a => forms.Any(f => a.Contains(f, StringComparison.OrdinalIgnoreCase)));
            if (inName || inArgument)
            {
                offenders.Add(display);
            }
        }

        return offenders;
    }

    /// <summary>xunit's own discovery of <paramref name="assembly"/>, theories pre-enumerated as the test runner
    /// does, so the names are the ones <c>dotnet test --list-tests</c> prints.</summary>
    private static List<ITestCase> Discover(Assembly assembly)
    {
        var sink = new DiscoverySink();
        using var discoverer = new XunitTestFrameworkDiscoverer(Reflector.Wrap(assembly),
            new NoSourceInformation(), sink);
        discoverer.Find(includeSourceInformation: false, sink, new DiscoveryOptions());
        sink.Finished.Wait();
        return sink.Cases;
    }

    /// <summary>Discovery runs with <c>includeSourceInformation: false</c>, so this is never asked.</summary>
    private sealed class NoSourceInformation : LongLivedMarshalByRefObject, ISourceInformationProvider
    {
        public ISourceInformation GetSourceInformation(ITestCase testCase) =>
            throw new NotSupportedException("the audit's discovery asks for no source information");

        public void Dispose()
        {
        }
    }

    private sealed class DiscoverySink : LongLivedMarshalByRefObject, IMessageSink
    {
        private readonly object _gate = new();
        public List<ITestCase> Cases { get; } = [];
        public ManualResetEventSlim Finished { get; } = new();

        public bool OnMessage(IMessageSinkMessage message)
        {
            switch (message)
            {
                case ITestCaseDiscoveryMessage found:
                    lock (_gate)
                    {
                        Cases.Add(found.TestCase);
                    }

                    break;
                case IDiscoveryCompleteMessage:
                    Finished.Set();
                    break;
            }

            return true;
        }
    }

    /// <summary>The runner's defaults, stated: theories pre-enumerated, names by class and method.</summary>
    private sealed class DiscoveryOptions : ITestFrameworkDiscoveryOptions
    {
        private readonly Dictionary<string, object?> _values = new(StringComparer.Ordinal)
        {
            ["xunit.discovery.PreEnumerateTheories"] = true,
            ["xunit.discovery.MethodDisplay"] = nameof(TestMethodDisplay.ClassAndMethod),
        };

        public TValue GetValue<TValue>(string name) =>
            _values.TryGetValue(name, out object? v) && v is TValue t ? t : default!;

        public void SetValue<TValue>(string name, TValue value) => _values[name] = value;
    }
}
