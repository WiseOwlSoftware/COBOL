// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ A GENERATED CATALOGUE NAME NEVER MOVES (kb/Work PB6850 R1-2). A lowering names a runtime or base-library member by its
/// <c>RuntimeMembers.&lt;Container&gt;.&lt;Name&gt;</c> property, so a generator change, or a new overload, that gave an existing
/// name to another member would bind the wrong member and still compile. <c>runtime-member-names.txt</c> pins every entry,
/// one line each: the property (<c>Container.Name</c>, <c>Types.Name</c> for a type), a TAB, its canonical signature text.
/// A name that now states another signature, or a signature that now has another name, is a rename and fails here first; an
/// added or removed entry fails with the lines to add to or remove from the file (the file is the catalogue's name
/// register, never regenerated wholesale: a rename is never pasted in as an add and a remove).
/// </summary>
public sealed class RuntimeMemberNamesDriftTests
{
    private static readonly string PinFile = TestRepo.Tests("WiseOwl.Cobol.Tests.Unit", "Backend", "Cil", "runtime-member-names.txt");

    /// <summary>Every property of the generated catalogue and the signature it states, in ordinal order.</summary>
    internal static SortedDictionary<string, string> Entries()
    {
        var entries = new SortedDictionary<string, string>(StringComparer.Ordinal);
        foreach (Type container in typeof(RuntimeMembers).GetNestedTypes(BindingFlags.Public))
        {
            foreach (PropertyInfo property in container.GetProperties(BindingFlags.Public | BindingFlags.Static))
            {
                string? signature = property.GetValue(null) switch
                {
                    MemberEntry m => m.Signature,
                    TypeEntry t => t.Signature,
                    _ => null,
                };
                if (signature is not null) entries.Add(container.Name + "." + property.Name, signature);
            }
        }
        return entries;
    }

    private static SortedDictionary<string, string> Pinned()
    {
        var pinned = new SortedDictionary<string, string>(StringComparer.Ordinal);
        foreach (string line in File.ReadAllLines(PinFile).Where(l => l.Length > 0))
        {
            string[] parts = line.Split('\t');
            Assert.True(parts.Length == 2, $"{PinFile}: '{line}' is not NAME<TAB>SIGNATURE");
            pinned.Add(parts[0], parts[1]);
        }
        return pinned;
    }

    [Fact]
    public void EveryPinnedName_StillNamesItsSignature()
    {
        SortedDictionary<string, string> actual = Entries(), pinned = Pinned();
        Assert.True(actual.Count > 1000, $"the catalogue reflected {actual.Count} entries; the reflection found too few");

        var nameOf = actual.GroupBy(e => e.Value, StringComparer.Ordinal).ToDictionary(g => g.Key, g => g.Select(e => e.Key).ToList(), StringComparer.Ordinal);
        var renamed = new List<string>();
        foreach ((string name, string signature) in pinned)
        {
            if (actual.TryGetValue(name, out string? now) && now != signature)
                renamed.Add($"{name} named {signature}; it now names {now}");
            else if (!actual.ContainsKey(name) && nameOf.TryGetValue(signature, out List<string>? names))
                renamed.Add($"{signature} was {name}; it is now {string.Join(", ", names)}");
        }
        Assert.True(renamed.Count == 0, $"{renamed.Count} generated catalogue name(s) moved; the generator must never rename an entry (RuntimeMembersGenerator.Names):\n"
            + string.Join("\n", renamed));

        string[] added = [.. actual.Where(e => !pinned.ContainsKey(e.Key)).Select(e => $"{e.Key}\t{e.Value}")];
        string[] removed = [.. pinned.Where(e => !actual.ContainsKey(e.Key)).Select(e => $"{e.Key}\t{e.Value}")];
        Assert.True(added.Length == 0 && removed.Length == 0,
            $"{Path.GetRelativePath(TestRepo.Root, PinFile)} disagrees with the catalogue: add {added.Length} line(s), remove {removed.Length} (keep the file sorted, ordinal):\n"
            + string.Concat(added.Select(l => "+ " + l + "\n")) + string.Concat(removed.Select(l => "- " + l + "\n")));
    }
}
