// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
#nullable enable
using System.Text.Json;

namespace WiseOwl.Cobol.Tests.Shared.Gate;

/// <summary>THE ONE-LEG FAMILIES (<c>tests/_shared/one-leg-families.json</c>; kb/Work PB6591, PB6592): the test families
/// CI's merge group runs on ONE OS leg, and on no shard of the other. Each is named once, by assembly key, the stem of its
/// partition classes (<c>…BothRunnersVerdictDriftTests_P</c>, so <c>_P0</c> to <c>_P31</c> and any partition added later are
/// covered with no edit) and the leg that runs it. <see cref="TestWeights.Deal"/> reads it to deal the family to no shard of
/// the other leg and to leave its weight out of that leg's deal; <c>scripts/one_leg_families.py</c> reads the same file for
/// the population check (<c>scripts/test_population.py check</c>) and the weights (<c>scripts/shard_weights.py</c>).
/// tests/Directory.Build.props embeds it in every test assembly as <see cref="ResourceName"/>.</summary>
internal sealed class OneLegFamilies
{
    /// <summary>The schema this reader understands (<c>one_leg_families.py</c> <c>SCHEMA</c>).</summary>
    public const int Schema = 1;

    public const string ResourceName = "WiseOwl.Cobol.Tests.Shared.Gate.one-leg-families.json";

    /// <summary>The legs a family may name: the OS names of CI's <c>runner.os</c> and of the shard artifacts.</summary>
    public static readonly IReadOnlyList<string> Legs = ["Linux", "Windows"];

    private static readonly Lazy<OneLegFamilies> EmbeddedFile = new(() =>
    {
        using Stream stream = typeof(OneLegFamilies).Assembly.GetManifestResourceStream(ResourceName)
                              ?? throw new InvalidDataException(
                                  $"the one-leg families file is not embedded in this assembly as {ResourceName}");
        using var bytes = new MemoryStream();
        stream.CopyTo(bytes);
        return Parse(bytes.ToArray());
    });

    private OneLegFamilies(IReadOnlyList<Family> families) => Families = families;

    /// <summary>The families the file names, in file order.</summary>
    public IReadOnlyList<Family> Families { get; }

    /// <summary>A file naming no family, for a caller that deals nothing off-leg (the unit tests of the deal).</summary>
    public static OneLegFamilies None { get; } = new([]);

    /// <summary>The one-leg families embedded in this test assembly.</summary>
    public static OneLegFamilies Embedded() => EmbeddedFile.Value;

    /// <summary>The leg this host is: <c>Linux</c> or <c>Windows</c>, from the operating system and never from a variable a
    /// step could forget to set; any other host is refused (a shard run there would deal against no leg).</summary>
    public static string HostLeg() =>
        OperatingSystem.IsLinux() ? "Linux"
        : OperatingSystem.IsWindows() ? "Windows"
        : throw new PlatformNotSupportedException("CI's shards run on a Linux or a Windows leg; this host is neither");

    /// <summary>A test class is one of <paramref name="stem"/>'s partitions: the stem, then the digits of its index, and
    /// nothing more (a class that merely begins with the stem is not one).</summary>
    public static bool IsPartitionOf(string className, string stem) =>
        className.Length > stem.Length
        && className.StartsWith(stem, StringComparison.Ordinal)
        && className.AsSpan(stem.Length).IndexOfAnyExceptInRange('0', '9') < 0;

    /// <summary>Is <paramref name="className"/> of <paramref name="assemblyKey"/> a class of a family that runs on a leg
    /// other than <paramref name="leg"/>? Such a class is dealt to no shard of <paramref name="leg"/>.</summary>
    public bool IsOffLeg(string assemblyKey, string className, string leg) =>
        Families.Any(f => f.Leg != leg && f.Assembly == assemblyKey && IsPartitionOf(className, f.Stem));

    /// <summary>Read a declaration's bytes; <see cref="InvalidDataException"/> names the defect. A malformed declaration is
    /// refused, never read as "no family": a family silently unexempted would run on both legs.</summary>
    public static OneLegFamilies Parse(ReadOnlySpan<byte> bytes)
    {
        JsonDocument doc;
        try
        {
            doc = JsonDocument.Parse(bytes.ToArray());
        }
        catch (JsonException ex)
        {
            throw new InvalidDataException($"the one-leg families file is not JSON ({ex.Message})");
        }

        using (doc)
        {
            JsonElement root = doc.RootElement;
            if (root.ValueKind != JsonValueKind.Object
                || !root.TryGetProperty("schema", out JsonElement schema) || !schema.TryGetInt32(out int s) || s != Schema)
            {
                throw new InvalidDataException($"the one-leg families file is not schema {Schema}");
            }

            if (!root.TryGetProperty("families", out JsonElement list) || list.ValueKind != JsonValueKind.Array)
            {
                throw new InvalidDataException("the one-leg families file carries no families array");
            }

            var families = new List<Family>();
            foreach (JsonElement entry in list.EnumerateArray())
            {
                if (entry.ValueKind != JsonValueKind.Object)
                {
                    throw new InvalidDataException("a one-leg family is not an object");
                }

                string assembly = TextOf(entry, "assembly");
                string stem = TextOf(entry, "stem");
                string leg = TextOf(entry, "leg");
                if (!Legs.Contains(leg))
                {
                    throw new InvalidDataException(
                        $"the one-leg family '{stem}' names the leg '{leg}', not one of {string.Join(" or ", Legs)}");
                }

                if (families.Any(f => f.Assembly == assembly && f.Stem == stem))
                {
                    throw new InvalidDataException($"the one-leg family '{stem}' of {assembly} is declared twice");
                }

                families.Add(new Family(assembly, stem, leg));
            }

            return new OneLegFamilies(families);
        }
    }

    private static string TextOf(JsonElement entry, string name) =>
        entry.TryGetProperty(name, out JsonElement value) && value.ValueKind == JsonValueKind.String
        && !string.IsNullOrWhiteSpace(value.GetString())
            ? value.GetString()!
            : throw new InvalidDataException($"a one-leg family has no '{name}' text");

    /// <summary>One declared family: the assembly key, the stem of its partition classes and the one leg that runs it.</summary>
    public sealed record Family(string Assembly, string Stem, string Leg);
}
