// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The generated reserved-word table (<c>Validation/ReservedWords.Table.cs</c>) held to the standards' own lists: its
/// 85 flag is ANSI X3.23-1985's reserved-word list, a 2002 word that Annex F.1 does not name as added is reserved at 85,
/// and the table keeps the per-edition invariants the annexes state. Content-filter rule: this test never prints word
/// lists — mismatches report counts and at most a few offending words.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ReservedWordsDriftTests
{
    [Fact]
    public void Table_SanityInvariants()
    {
        // The structural facts the generator guarantees — a regression here means the script or its inputs broke.
        var entries = ReservedWords.Entries;
        Assert.InRange(entries.Length, 420, 560);        // union of the four per-edition source lists
        Assert.Equal(entries.Length, entries.Select(e => e.Word).Distinct(StringComparer.Ordinal).Count());
        var high = entries.Where(e => e.Confidence == "high").ToList();
        // Annex E.2 item 25: the 16 words 2023 added, user-defined at 2014 (E.1 compares 2023 with the PREVIOUS
        // standard only, so the item says nothing about 2002).
        Assert.Equal(16, high.Count(e => !e.R2014 && e.R2023));
        // The 1985 RE-reservations among the 16 — the communication trio incl. the END- scope terminator
        // (mechanically derived, DEVLOG 585; the recall-based classification knew only two of them), still reserved
        // at 2002 by the ISO 2002 §2002:8.9 list like the rest of that facility's vocabulary (obsolete there).
        Assert.Equal(3, high.Count(e => e.R85 && e.R2002 && !e.R2014 && e.R2023));
        Assert.True(high.Count(e => e.R85 && !e.R2023) >= 20, "the removed-post-85 group should be substantial");
        Assert.True(high.Count(e => !e.R85 && !e.R2002 && e.R2014 && e.R2023) >= 5,
            "the 2014 additions (IEEE family among them) should be present");
        Assert.All(entries, e => Assert.True(e.Word == e.Word.ToUpperInvariant(), $"not uppercase: {e.Word}"));
        Assert.All(entries, e => Assert.True(e.Confidence is "high" or "medium", $"bad confidence: {e.Word}"));
    }

    /// <summary>⛔ THE 85 FLAG IS THE 1985 TEXT'S OWN LIST: the words the table reserves at 85 are exactly the
    /// cells of ANSI X3.23-1985 Section IV paragraph 8 (<c>specs/ANSI_COBOL_1985.md</c>, as amended in place), read here
    /// independently of the generator, and no row names GnuCOBOL's 85 list as its source (that list is the generator's net,
    /// which must equal the text, never the flag's source). The 2023 flag is read from §2023:8.9 the same way.</summary>
    [Fact]
    public void The85Flag_IsTheReservedWordListOfThe1985Text()
    {
        var text = new HashSet<string>(StringComparer.Ordinal);
        bool inList = false;
        foreach (string line in File.ReadLines(Path.Combine(TestRepo.Root, "specs", "ANSI_COBOL_1985.md")))
        {
            if (!inList) { inList = line.StartsWith("## 8. <u>COBOL RESERVED WORDS</u>", StringComparison.Ordinal); continue; }
            if (line.StartsWith("# <u>SECTION V:", StringComparison.Ordinal)) break;
            if (!line.StartsWith('|')) continue;
            foreach (string cell in line.Split('|'))
                if (System.Text.RegularExpressions.Regex.IsMatch(cell.Trim(), "^[A-Z][A-Z0-9-]*$")) text.Add(cell.Trim());
        }
        Assert.InRange(text.Count, 320, 380);   // the scan found the list
        var at85 = ReservedWords.Entries.Where(e => e.R85).Select(e => e.Word).ToHashSet(StringComparer.Ordinal);
        var onlyText = text.Except(at85).Order(StringComparer.Ordinal).ToList();
        var onlyTable = at85.Except(text).Order(StringComparer.Ordinal).ToList();
        Assert.True(onlyText.Count == 0 && onlyTable.Count == 0,
            $"the 85 flag and §1985:IV.8 differ: {onlyText.Count} only in the text (first: {onlyText.FirstOrDefault()}), {onlyTable.Count} only in "
            + $"the table (first: {onlyTable.FirstOrDefault()}); fix scripts/gen-reserved-words.ps1 and regenerate");
        using var canonical = System.Text.Json.JsonDocument.Parse(File.ReadAllText(TestRepo.VersionMatrix("reserved-words.json")));
        var gnuSourced = canonical.RootElement.GetProperty("words").EnumerateArray()
            .Where(e => e.GetProperty("provenance").GetString()!.Contains("GnuCOBOL 85", StringComparison.Ordinal))
            .Select(e => e.GetProperty("word").GetString()).ToList();
        Assert.True(gnuSourced.Count == 0, $"{gnuSourced.Count} row(s) name GnuCOBOL's 85 list as the 85 flag's source (first: {gnuSourced.FirstOrDefault()})");
    }

    /// <summary>The 2023 flag is the 2023 text's own list: the words the table reserves at 2023 are exactly the items of
    /// ISO §2023:8.9 (<c>specs/ISO_COBOL_2023.md</c>), read here independently of the generator. With
    /// <c>ReservedWordMigrationGateDriftTests</c> (each flag decides the admission of its word) this holds every listed
    /// word refused as a user-defined word at 2023, and no other word reserved by the table.</summary>
    [Fact]
    public void The2023Flag_IsTheReservedWordListOfThe2023Text()
    {
        var text = new HashSet<string>(StringComparer.Ordinal);
        bool inList = false;
        foreach (string line in File.ReadLines(TestRepo.Specs("ISO_COBOL_2023.md")))
        {
            if (!inList) { inList = line.StartsWith("### 8.9 Reserved words", StringComparison.Ordinal); continue; }
            if (line.StartsWith("### 8.10 ", StringComparison.Ordinal)) break;
            var item = System.Text.RegularExpressions.Regex.Match(line, "^- ([A-Z][A-Z0-9-]*)$");
            if (item.Success) text.Add(item.Groups[1].Value);
        }
        Assert.Equal(410, text.Count);   // the scan found the whole list (the 15 special-character words are no COBOL words)
        var at2023 = ReservedWords.Entries.Where(e => e.R2023).Select(e => e.Word).ToHashSet(StringComparer.Ordinal);
        var onlyText = text.Except(at2023).Order(StringComparer.Ordinal).ToList();
        var onlyTable = at2023.Except(text).Order(StringComparer.Ordinal).ToList();
        Assert.True(onlyText.Count == 0 && onlyTable.Count == 0,
            $"the 2023 flag and §2023:8.9 differ: {onlyText.Count} only in the text (first: {onlyText.FirstOrDefault()}), {onlyTable.Count} "
            + $"only in the table (first: {onlyTable.FirstOrDefault()}); fix scripts/gen-reserved-words.ps1 and regenerate");
        Assert.All(ReservedWords.Entries.Where(e => e.R2023), e => Assert.Equal("high", e.Confidence));   // a lower row never refuses
    }

    /// <summary>The 2002 and 2014 flags are those texts' own lists: the words the table reserves at each edition are
    /// exactly the cells of §2002:8.9 (<c>specs/ISO_COBOL_2002.md</c>) and of §2014:8.9 (<c>specs/ISO_COBOL_2014.md</c>).</summary>
    [Theory]
    [InlineData("ISO_COBOL_2002.md", 2002)]
    [InlineData("ISO_COBOL_2014.md", 2014)]
    public void TheFlagOfAnOlderIsoEdition_IsTheReservedWordListOfItsText(string spec, int edition)
    {
        var text = TableWords(TestRepo.Specs(spec), "#### 8.9 Reserved words", "#### 8.10 ");
        Assert.InRange(text.Count, 390, 410);   // the scan found the whole list
        var table = ReservedWords.Entries.Where(e => edition == 2002 ? e.R2002 : e.R2014).Select(e => e.Word).ToHashSet(StringComparer.Ordinal);
        var onlyText = text.Except(table).Order(StringComparer.Ordinal).ToList();
        var onlyTable = table.Except(text).Order(StringComparer.Ordinal).ToList();
        Assert.True(onlyText.Count == 0 && onlyTable.Count == 0,
            $"the {edition} flag and §{edition}:8.9 differ: {onlyText.Count} only in the text (first: {onlyText.FirstOrDefault()}), {onlyTable.Count} "
            + $"only in the table (first: {onlyTable.FirstOrDefault()}); fix scripts/gen-reserved-words.ps1 and regenerate");
    }

    /// <summary>The COBOL words of a transcription's word table: each cell, or line of its own, that is one word, from the
    /// line that starts with <paramref name="from"/> to the next that starts with <paramref name="to"/>.</summary>
    private static HashSet<string> TableWords(string path, string from, string to)
    {
        var words = new HashSet<string>(StringComparer.Ordinal);
        foreach (string line in File.ReadLines(path).SkipWhile(l => !l.StartsWith(from, StringComparison.Ordinal)).Skip(1)
                     .TakeWhile(l => !l.StartsWith(to, StringComparison.Ordinal)))
            foreach (string cell in line.Split('|'))
                if (System.Text.RegularExpressions.Regex.IsMatch(cell.Trim(), "^[A-Z][A-Z0-9-]*$")) words.Add(cell.Trim());
        return words;
    }

    /// <summary>⛔ THE 85 FLAG IS ALSO HELD TO THE 2002 TEXT. The 2002
    /// standard's Annex F.1 item 6 ("The following reserved words have been added") names every reserved word 2002 added
    /// to the previous standard's, so a word of the 2002 §2002:8.9 list that the item does not name was already reserved at
    /// 1985. ORDER sat outside that on a "CCVS proof" that misread ST127A (the SORT keyword, not a data-name), and
    /// COBOL-85 accepted <c>01 ORDER PIC 9.</c>. One direction only: the item also names LAST, which the 85 source holds.
    /// The generator asserts the same of its input; this test holds the committed table to the text.</summary>
    [Fact]
    public void Every2002Word_TheAnnexF1ItemDoesNotNameAsAdded_IsReservedAt85()
    {
        var words = TableWords(TestRepo.Specs("ISO_COBOL_2002.md"), "#### 8.9 Reserved words", "#### 8.10 ");
        var added = TableWords(TestRepo.Specs("ISO_COBOL_2002.md"), "6\\) Reserved words. The following reserved words have been added", "   Justification:");
        Assert.InRange(added.Count, 80, 90);                 // the item's 84 alphanumeric words: the scan is not blind
        var table = ReservedWords.Entries.ToDictionary(e => e.Word, StringComparer.Ordinal);
        var notAt85 = words.Where(w => !added.Contains(w) && !(table.TryGetValue(w, out var t) && t.R85))
            .Order(StringComparer.Ordinal).ToList();
        Assert.True(notAt85.Count == 0,
            $"{notAt85.Count} 2002 §2002:8.9 word(s) the Annex F.1 item does not name as added are not reserved at 85 (first: {notAt85.FirstOrDefault()}) — "
            + "they were reserved at 1985; fix scripts/gen-reserved-words.ps1 and regenerate");
        Assert.True(table["ORDER"].R85, "ORDER is reserved at COBOL-85: SORT's WITH DUPLICATES IN ORDER prints it and F.1 does not add it");
    }
}
