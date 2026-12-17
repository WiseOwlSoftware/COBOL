// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>
/// THE OUTPUT DIRECTORY'S EXPANSION FILES (ISO §2023:10.5; DESIGN-external-repository §10.5): what the search space publishes under an
/// expansion's externalized name, what the file an expansion's own assembly would be written to holds, and which assemblies reference
/// a stale one, over the locations of the search (<see cref="RepositoryIndexCache"/>). <c>ExpansionPlacementPass</c> is its reader.
/// </summary>
internal sealed class ExpansionFileInspector(RepositoryIndexCache cache)
{
    private readonly RepositoryIndexCache _cache = cache;

    /// <summary>An expansion some assembly of the search space publishes (DESIGN-external-repository §10.5): its record (the class facts and
    /// the <see cref="ExpansionIdentity"/> with its key) and the assembly that holds it, with the namespace its types live in.</summary>
    internal sealed record PublishedExpansion(RepositoryRecord Record, ImportedFrom From)
    {
        /// <summary>The expansion's identity (kind <see cref="RepositoryUnitKind.Expansion"/> records always have one).</summary>
        public ExpansionIdentity Identity => Record.Expansion!;
    }

    /// <summary>EVERY expansion of the search space published under the externalized name <paramref name="externalizedName"/>, in search
    /// order, one build in two places once (§2023:8.6): the fresh copy, the stale copies and a same-name expansion of another definition or
    /// other actuals alike, because telling them apart is the caller's (the key, then the identities). An entry that cannot be read is
    /// skipped quietly: what an expansion whose assembly is unreadable would have said, the expansion made here replaces (§2023:10.5).</summary>
    internal IReadOnlyList<PublishedExpansion> ExpansionsNamed(string externalizedName)
    {
        _cache.Consult();
        var found = new List<PublishedExpansion>();
        foreach (var location in _cache.Locations)
            foreach (var entry in location.FindAll(RepositoryUnitKind.Expansion, externalizedName, _cache.Output))
                if (!found.Exists(e => e.From.Mvid == entry.Mvid) && _cache.Answer(entry, report: false) is { Record.Expansion: not null } hit
                    && ModuleNamespace.OfRegistrar(hit.Registrar) is { } module)
                    found.Add(new PublishedExpansion(hit.Record, new ImportedFrom(entry.Path, entry.Mvid, module.ClrName, entry.AssemblyName)));
        return found;
    }

    /// <summary>What a file an expansion's own assembly would be written to holds (§2023:10.5).</summary>
    internal enum TargetFile
    {
        /// <summary>Nothing: the file does not exist.</summary>
        Absent,
        /// <summary>An expansion of that name this compiler can read (stale or fresh): the compilation that finds it fresh imports it, and
        /// one that finds it stale replaces it under REPO-9.</summary>
        Expansion,
        /// <summary>An assembly of this family of another repository schema, runtime major or call ABI: replaced under REPO-12.</summary>
        Skewed,
        /// <summary>Anything else — another unit, or no WiseOwl COBOL module at all: not ours to overwrite.</summary>
        Foreign,
    }

    /// <summary>The directory the compilation's output lives in, where an expansion's own assembly is written (§2023:10.5); null for a
    /// bind with no output (an in-process bind, <see cref="RepositorySearchSpace.None"/>), which writes no assembly and so has no file
    /// for an expansion's own: every expansion it makes is in the group.</summary>
    internal string? OutputDirectory => _cache.Output is { } output ? Path.GetDirectoryName(output) : null;

    /// <summary>What <paramref name="path"/>, the file an expansion externalized <paramref name="externalizedName"/> would be written to, holds,
    /// with the reason in words for <see cref="TargetFile.Skewed"/> and <see cref="TargetFile.Foreign"/>.</summary>
    internal (TargetFile State, string? Why) StateOfExpansionFile(string path, string externalizedName)
    {
        _cache.Space.Inputs.RecordRepositoryRead();
        if (!_cache.Space.Inputs.FileExists(path)) return (TargetFile.Absent, null);
        var find = RepositoryLocator.FindInFile(path, RepositoryUnitKind.Expansion, externalizedName);
        if (find.Entry is { } entry)
            return RepositoryCompatibility.Skew(entry.SchemaVersion, entry.RuntimeVersion, entry.CallAbi) is { } skew ? (TargetFile.Skewed, skew) : (TargetFile.Expansion, null);
        return find.Failure is RepositoryReadFailure.OtherSchemaVersion ? (TargetFile.Skewed, find.Reason)
            : (TargetFile.Foreign, find.Reason is { } reason ? $"is no expansion of that name ({reason})" : "is no expansion of that name");
    }

    /// <summary>The assemblies of the search space that REFERENCE the assembly named <paramref name="assemblyName"/>, read from each
    /// file's <c>AssemblyRef</c> table (nothing is loaded): the groups compiled against it (§2023:10.5's stale-expansion scan), each once.</summary>
    internal IReadOnlyList<string> ReferencersOf(string assemblyName)
    {
        _cache.Consult();
        return [.. _cache.Locations.SelectMany(l => l.ReferencersOf(assemblyName, _cache.Output)).Distinct(StringComparer.OrdinalIgnoreCase)];   // not a COBOL word: a file path
    }
}
