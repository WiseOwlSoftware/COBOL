// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Analyzers;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ THE FAMILY TABLE PARTITIONS A SPLIT FILE COMPLETELY (kb/Work PB6958; <see cref="EmitFamilies"/>). It lives beside the hatch ratchet because it reads the ratchet's list of raw-text
/// members (<c>Architecture/UnconvertedCSharpSites.json</c>), which <see cref="UnconvertedCSharpRatchetDriftTests"/> holds equal to the code.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class EmitFamiliesSplitFileDriftTests
{
    /// <summary>⛔ A SPLIT FILE IS PARTITIONED COMPLETELY (kb/Work PB6958): in a file the table owns member by member, every member that writes raw text (the members the hatch ratchet
    /// lists, <c>Architecture/UnconvertedCSharpSites.json</c>, which that ratchet holds equal to the code) is named by exactly one family's row, or is a door
    /// (<see cref="EmitFamilies.Doors"/>) no family owns, never both and never neither. A raw-text member no row names would never be Converted, counted against a family or refused by
    /// WOCA0006, and could keep writing text after every family that touches its file converts. Ownership is the analyzer's (<see cref="ConvertedFamilyRawTextAnalyzer.Owns"/>).
    /// A door must stand in a split file and be named by no row.</summary>
    [Fact]
    public void EveryRawTextMemberOfASplitFile_IsOneFamilysOrADoor()
    {
        const string prefix = "WiseOwl.Cobol.Lowering/";
        var split = EmitFamilies.Sources.Where(s => s.Source.Member is not null).Select(s => s.Source.File).ToHashSet(StringComparer.Ordinal);
        using var json = JsonDocument.Parse(File.ReadAllText(TestRepo.Tests("WiseOwl.Cobol.Tests.RepoDrift", "Architecture", "UnconvertedCSharpSites.json")));
        var wrong = new List<string>();
        foreach (string site in json.RootElement.GetProperty("sites").EnumerateArray().Select(e => e.GetString()!))
        {
            int hash = site.IndexOf('#');
            string file = site[prefix.Length..hash], key = site[(hash + 1)..];
            if (!split.Contains(file)) continue;
            var owners = EmitFamilies.Sources.Where(s => s.Source.File == file && s.Source.Member is { } m && ConvertedFamilyRawTextAnalyzer.Owns(m, key)).Select(s => s.Family).Distinct().ToList();
            bool door = EmitFamilies.Doors.Any(d => d.File == file && ConvertedFamilyRawTextAnalyzer.Owns(d.Member!, key));
            if (owners.Count > 1) wrong.Add($"{file}#{key} is owned by {string.Join(", ", owners)}: name it in one row");
            else if (owners.Count == 0 && !door) wrong.Add($"{file}#{key} writes raw text, and no row of a file the table splits names it: name it in the row of its family, or list it as a door (EmitFamilies.Doors)");
            else if (owners.Count == 1 && door) wrong.Add($"{file}#{key} is a door and is also owned by {owners[0]}");
        }
        foreach (FamilySource door in EmitFamilies.Doors)
        {
            if (door.Member is null || !split.Contains(door.File)) wrong.Add($"the door {door.TableEntry} names no member of a file the table splits");
            else if (EmitFamilies.Sources.Any(s => s.Source.File == door.File && s.Source.Member == door.Member)) wrong.Add($"the door {door.TableEntry} is also a family's source");
        }
        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
    }
}
