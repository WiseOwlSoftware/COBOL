// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE MEMBER REFERENCES OF THE ORACLE POPULATION'S ASSEMBLIES, HELD AGAINST THE GENERATED CATALOGUE (kb/Work PB6850, drift
/// test D3). A compiled COBOL program names the runtime and the base library through MemberRefs; the CIL back ends import
/// every such reference from <c>RuntimeMembers</c> (the runtime's <c>[GeneratedCodeCallable]</c> members and
/// <c>Lowering/Tree/base-library.members.txt</c>), so a member a generated assembly calls that the catalogue lacks is a lowering
/// that could not be written. <see cref="Missing"/> compiles the cases (each compile observed through
/// <see cref="ArchOracle.AssemblySink"/>), reads each assembly's MemberRefs with <see cref="CanonicalSignatures"/> and answers
/// the ones the catalogue does not hold, keyed in the reference's form (<c>CatalogSignature.Normalize</c>); the generator names the canonical text a pasted key must take.
/// </summary>
internal static class MemberReferenceCensus
{
    /// <summary>The normalized keys of every catalogue member (<see cref="CanonicalSignatures.Normalize"/>).</summary>
    public static ImmutableHashSet<string> Catalogued() =>
        [.. RuntimeMembers.AllMembers.Select(m => CanonicalSignatures.Normalize(m.Signature))];

    /// <summary>The normalized key of each member reference of the assemblies <paramref name="dlls"/> one compilation wrote that is
    /// the catalogue's to hold: a reference into one of those same assemblies (a program's call into the expansion assembly its
    /// REPOSITORY's EXPANDS wrote, DESIGN-external-repository §10.5) names the user's own code, not the runtime or the base library,
    /// and is left out. A reference whose parent is not a named type is keyed <c>(parent: kind) name</c>, which no catalogue entry equals.</summary>
    public static IReadOnlyList<string> KeysOf(IReadOnlyList<string> dlls)
    {
        var own = new HashSet<string>(StringComparer.Ordinal);
        foreach (string dll in dlls)
        {
            using var pe = new PEReader(ImmutableArray.Create(File.ReadAllBytes(dll)));
            MetadataReader md = pe.GetMetadataReader();
            own.Add(md.GetString(md.GetAssemblyDefinition().Name));
        }
        var keys = new List<string>();
        foreach (string dll in dlls)
        {
            using var pe = new PEReader(ImmutableArray.Create(File.ReadAllBytes(dll)));
            MetadataReader md = pe.GetMetadataReader();
            foreach (MemberReferenceHandle handle in md.MemberReferences)
            {
                string? key;
                try { key = CanonicalSignatures.MemberRef(md, handle); }
                catch (InvalidOperationException why) { key = $"(a shape the catalogue states no entry for: {why.Message}) {ParentName(md, md.GetMemberReference(handle))}::{md.GetString(md.GetMemberReference(handle).Name)}"; }
                if (key is null) keys.Add($"(parent: {md.GetMemberReference(handle).Parent.Kind}) {md.GetString(md.GetMemberReference(handle).Name)}");
                else if (DeclaringAssembly(key) is not { } assembly || !own.Contains(assembly)) keys.Add(CanonicalSignatures.Normalize(key));
            }
        }
        return keys;
    }

    /// <summary>The assembly a member key's declaring type is in: the bracketed name that opens the type
    /// (<c>instance [Asm]Ns.Type::M()void</c>, <c>field [Asm]Ns.Type::F:int32</c>).</summary>
    private static string? DeclaringAssembly(string key)
    {
        int open = key.IndexOf(" [", StringComparison.Ordinal), close = open < 0 ? -1 : key.IndexOf(']', open);
        return close < 0 ? null : key[(open + 2)..close];
    }

    private static string ParentName(MetadataReader md, MemberReference reference) =>
        reference.Parent.Kind == HandleKind.TypeReference
            ? md.GetString(md.GetTypeReference((TypeReferenceHandle)reference.Parent).Namespace) + "." + md.GetString(md.GetTypeReference((TypeReferenceHandle)reference.Parent).Name)
            : reference.Parent.Kind.ToString();

    /// <summary>
    /// ⛔ D3'S WHOLE-POPULATION CENSUS, FAILING LOUDLY (kb/Work PB6850; the oracle's <c>memberrefs</c> verb, run every night by
    /// <c>.github/workflows/nightly.yml</c>'s <c>member-census</c> job): writes to <paramref name="outFile"/> every member reference of
    /// the assemblies <paramref name="cases"/> compile that <paramref name="catalogued"/> lacks, one a line (the paste-ready key, a
    /// TAB, the first case that has it; an empty file is a complete catalogue), and returns 0 only when there is none and at least
    /// one assembly was read; else 5, so the job that runs it is red.
    /// </summary>
    public static int Run(IReadOnlyList<ArchOracle.OracleCase> cases, int jobs, ImmutableHashSet<string> catalogued, string outFile, TextWriter stdout)
    {
        var missing = Missing(cases, jobs, catalogued, out int compiled);
        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(outFile))!);
        File.WriteAllText(outFile, missing.Count == 0 ? "" : string.Join("\n", missing.Select(m => $"{m.Key}\t{m.Value}")) + "\n");
        stdout.WriteLine($"{missing.Count} member references of {compiled} assemblies are not in the catalogue; written to {outFile}");
        if (compiled == 0)
        {
            stdout.WriteLine($"error: none of the {cases.Count} cases wrote an assembly, so the census read nothing");
            return 5;
        }
        if (missing.Count == 0) return 0;
        stdout.WriteLine("error: a runtime member: mark it [GeneratedCodeCallable] in the runtime. A base-library member: add the line to "
            + "src/WiseOwl.Cobol.Lowering/Tree/base-library.members.txt (the base-library manifest)");
        foreach ((string key, string first) in missing) stdout.WriteLine($"missing: {key}    (first in {first})");
        return 5;
    }

    /// <summary>The member references of the assemblies <paramref name="cases"/> compile that <paramref name="catalogued"/> lacks, each
    /// with the first case (in id order) whose assembly holds it.</summary>
    public static SortedDictionary<string, string> Missing(IReadOnlyList<ArchOracle.OracleCase> cases, int jobs, ImmutableHashSet<string> catalogued, out int compiled)
    {
        var found = new ConcurrentDictionary<string, string>(StringComparer.Ordinal);
        int count = 0;
        Parallel.ForEach(cases, new ParallelOptions { MaxDegreeOfParallelism = jobs }, c =>
        {
            ArchOracle.AssemblySink.Value = dlls =>
            {
                Interlocked.Add(ref count, dlls.Count);
                foreach (string key in KeysOf(dlls))
                    if (!catalogued.Contains(key)) found.AddOrUpdate(key, c.Id, (_, first) => string.CompareOrdinal(c.Id, first) < 0 ? c.Id : first);
            };
            try { c.Observe(); }
            finally { ArchOracle.AssemblySink.Value = null; }
        });
        compiled = count;
        return new SortedDictionary<string, string>(found, StringComparer.Ordinal);
    }
}
