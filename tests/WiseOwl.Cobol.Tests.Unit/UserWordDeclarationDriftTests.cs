// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE USER-DEFINED WORD TYPES AND THEIR RULES ARE THE STANDARD'S (ISO §2023:8.3.2.2).
/// <para>§2023:8.3.2.1 SR5 and §2023:12.3.8.3 SR12/SR13 forbid a user-defined word of ANY type from spelling an
/// intrinsic-function-name the REPOSITORY paragraph identifies. A screen called from hand-picked declaration
/// funnels would let an alphabet-name, a class-name, a symbolic-character, a program-name or a function-prototype-name
/// spelling one compile clean. Every declaration announces its word through <c>UserWordDeclarations.DeclareUserWord</c> with
/// its <see cref="UserWordKind"/>, and the enum carries exactly the types §2023:8.3.2.2 lists (parsed from
/// <c>specs/ISO_COBOL_2023.md</c>, never copied by hand).</para>
/// <para>The same funnel asks §2023:8.3.2.2's other two rules about a word AS DECLARED: one TYPE per
/// word within a source element, except as the standard's three exceptions say, and a letter in every word but a
/// section-name, paragraph-name or level-number. Both rule tables are DATA (<c>UserWordKinds</c>) rebuilt below from the
/// standard's own text, so an edit to either, or to the standard's wording, cannot drift silently.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class UserWordDeclarationDriftTests
{
    private static string[] SpecListedTypes()
    {
        string spec = File.ReadAllText(Path.Combine(TestRepo.Root, "specs", "ISO_COBOL_2023.md"));
        int start = spec.IndexOf("The types of user-defined words are:", StringComparison.Ordinal);
        Assert.True(start >= 0, "§2023:8.3.2.2's list header moved in specs/ISO_COBOL_2023.md — re-derive this guard");
        int end = spec.IndexOf("Within a source element, a given user-defined word", start, StringComparison.Ordinal);
        Assert.True(end > start, "§2023:8.3.2.2's list end moved in specs/ISO_COBOL_2023.md — re-derive this guard");
        return [.. Regex.Matches(spec[start..end], @"^— ([a-z-]+)\s*$", RegexOptions.Multiline).Select(m => m.Groups[1].Value)];
    }

    /// <summary>§2023:8.3.2.2's text after the type list, up to the sentence that ends the exceptions.</summary>
    private static string ExceptionsText()
    {
        string spec = File.ReadAllText(Path.Combine(TestRepo.Root, "specs", "ISO_COBOL_2023.md"));
        int start = spec.IndexOf("Within a source element, a given user-defined word", StringComparison.Ordinal);
        Assert.True(start >= 0, "§2023:8.3.2.2's exceptions moved in specs/ISO_COBOL_2023.md — re-derive this guard");
        int end = spec.IndexOf("Further rules for uniqueness", start, StringComparison.Ordinal);
        Assert.True(end > start, "§2023:8.3.2.2's exceptions end moved in specs/ISO_COBOL_2023.md — re-derive this guard");
        return spec[start..end];
    }

    private static UserWordKind KindOfSpelling(string spelling) =>
        Enum.GetValues<UserWordKind>().Single(k => k.Spelling(Editions.EditionInfo.Latest) == spelling);

    /// <summary>⛔ THE ONE-TYPE-PER-WORD CENSUS IS THE STANDARD'S, NOT OURS: which types may share a
    /// word is written ONCE (<see cref="UserWordKinds.MayBeOneWord"/>) and this test rebuilds the whole 31 x 31 relation
    /// from §2023:8.3.2.2's own exceptions, parsed from <c>specs/ISO_COBOL_2023.md</c>, and fails on the first pair the two
    /// disagree about — so an edit to the sets, or to the standard's text, cannot drift silently.</summary>
    [Fact]
    public void TheSharingRelation_IsRebuiltFromTheStandardsExceptions()
    {
        string text = ExceptionsText();
        Assert.Contains("1\\) a compilation-variable-name may be the same as any other type of user-defined word", text);
        var levelNumberMatch = Regex.Match(text, @"2\\\) a level-number may be the same as a ([a-z-]+) or a ([a-z-]+)");
        Assert.True(levelNumberMatch.Success, "exception 2 moved — re-derive this guard");
        var withLevelNumber = new HashSet<UserWordKind>
            { KindOfSpelling(levelNumberMatch.Groups[1].Value), KindOfSpelling(levelNumberMatch.Groups[2].Value) };
        int three = text.IndexOf("3\\) the same name may be used as any of the following", StringComparison.Ordinal);
        Assert.True(three >= 0, "exception 3 moved — re-derive this guard");
        var oneName = Regex.Matches(text[three..], @"^— ([a-z-]+)\s*$", RegexOptions.Multiline)
            .Select(m => KindOfSpelling(m.Groups[1].Value)).ToHashSet();
        Assert.True(oneName.Count >= 5, $"parsed only {oneName.Count} types from exception 3 — re-derive this guard");

        foreach (var a in Enum.GetValues<UserWordKind>())
            foreach (var b in Enum.GetValues<UserWordKind>())
            {
                bool expected = a == b
                    || a == UserWordKind.CompilationVariableName || b == UserWordKind.CompilationVariableName
                    || (a == UserWordKind.LevelNumber && withLevelNumber.Contains(b))
                    || (b == UserWordKind.LevelNumber && withLevelNumber.Contains(a))
                    || (oneName.Contains(a) && oneName.Contains(b));
                Assert.True(expected == UserWordKinds.MayBeOneWord(a, b, Editions.EditionInfo.Latest),
                    $"§2023:8.3.2.2 says a {a.Spelling(Editions.EditionInfo.Latest)} and a {b.Spelling(Editions.EditionInfo.Latest)} {(expected ? "MAY" : "may NOT")} share a word; "
                    + $"UserWordKinds.MayBeOneWord says the opposite");
            }
    }

    /// <summary>⛔ THE COBOL-85 RELATION IS THE 1985 TEXT'S: §1985:IV.4.2.2.1.1 lists the disjoint sets of
    /// user-defined words, one type per set but the fourth, "condition-names, data-names, and record-names", and puts
    /// segment-numbers and level-numbers in no set. The multi-type set is parsed from <c>specs/ANSI_COBOL_1985.md</c> and the
    /// whole relation rebuilt at <c>--std 85</c>; before this the 2023 exceptions were asked at every edition, and a level-88
    /// spelled like a data item of another record was refused COBOL2692.</summary>
    [Fact]
    public void TheSharingRelation85_IsRebuiltFromThe1985DisjointSets()
    {
        string spec = File.ReadAllText(Path.Combine(TestRepo.Root, "specs", "ANSI_COBOL_1985.md"));
        int start = spec.IndexOf("the user-defined words are grouped into the following disjoint sets:", StringComparison.Ordinal);
        Assert.True(start >= 0, "§1985:IV.4.2.2.1.1's disjoint-set list moved in specs/ANSI_COBOL_1985.md — re-derive this guard");
        int end = spec.IndexOf("can belong to one and only one of these disjoint sets", start, StringComparison.Ordinal);
        Assert.True(end > start, "§1985:IV.4.2.2.1.1's disjoint-set list end moved — re-derive this guard");
        var sets = Regex.Matches(spec[start..end], @"^\d+\. (.+?)\s*$", RegexOptions.Multiline).Select(m => m.Groups[1].Value).ToList();
        Assert.Equal(15, sets.Count);
        var shared = Assert.Single(sets, set => set.Contains(','));
        var oneSet = Regex.Matches(shared, @"([a-z-]+-name)s").Select(m => KindOfSpelling(m.Groups[1].Value)).ToHashSet();
        Assert.True(oneSet.SetEquals(UserWordKinds.OneDisjointSet85),
            $"§1985:IV.4.2.2.1.1 puts {string.Join(", ", oneSet.Select(k => k.Spelling(Editions.EditionInfo.Latest)))} in one set; UserWordKinds.OneDisjointSet85 "
            + $"holds {string.Join(", ", UserWordKinds.OneDisjointSet85.Select(k => k.Spelling(Editions.EditionInfo.Latest)))}");

        var cobol85 = Editions.EditionInfo.Of(85);
        foreach (var a in Enum.GetValues<UserWordKind>())
            foreach (var b in Enum.GetValues<UserWordKind>())
            {
                bool expected = a == b || a == UserWordKind.LevelNumber || b == UserWordKind.LevelNumber
                    || (oneSet.Contains(a) && oneSet.Contains(b));
                Assert.True(expected == UserWordKinds.MayBeOneWord(a, b, cobol85),
                    $"§1985:IV.4.2.2.1.1 says a {a.Spelling(Editions.EditionInfo.Latest)} and a {b.Spelling(Editions.EditionInfo.Latest)} {(expected ? "MAY" : "may NOT")} share a word; "
                    + $"UserWordKinds.MayBeOneWord says the opposite at --std 85");
            }
    }

    /// <summary>⛔ THE LETTERLESS TYPES ARE THE STANDARD'S: §2023:8.3.2.2 — "<i>With the exception of
    /// section-names, paragraph-names, and level-numbers, each user-defined word shall contain at least one basic
    /// letter or extended letter</i>". <see cref="UserWordKinds.MayBeLetterless"/> is rebuilt from that sentence.</summary>
    [Fact]
    public void TheLetterlessTypes_AreTheStandardsExceptionList()
    {
        string spec = File.ReadAllText(Path.Combine(TestRepo.Root, "specs", "ISO_COBOL_2023.md"));
        var m = Regex.Match(spec, @"With the exception of ([a-z-]+), ([a-z-]+), and ([a-z-]+), each user-defined word shall contain at least one basic letter");
        Assert.True(m.Success, "§2023:8.3.2.2's letter rule moved in specs/ISO_COBOL_2023.md — re-derive this guard");
        Assert.Equal(
            new[] { m.Groups[1].Value, m.Groups[2].Value, m.Groups[3].Value }.Select(s => s.TrimEnd('s')).Order(),
            UserWordKinds.MayBeLetterless.Select(k => k.Spelling(Editions.EditionInfo.Latest)).Order());
    }

    /// <summary>⛔ EVERY TYPE §2023:8.4.6.1 SAYS A CONFIGURATION SECTION DECLARES HAS A TABLE WHOSE RESOLUTIONS ARE USES.
    /// §2023:8.4.6.1 lists the types that, "<i>when they are declared within a configuration section, may be
    /// referenced only by statements and entries either in that source element that contains a configuration section or
    /// in any source element contained within that source element</i>": a contained program and a method resolve names
    /// no declaration of their own announced, so each type's token in <c>NameClasses</c> is read as a configuration-section word and
    /// names the type a reference uses the word as (the mnemonic-names' token answers <c>UserWordKind.MnemonicName</c>),
    /// <c>SymbolTable.Identify</c> records every reference it resolves with such a token, and the
    /// referring element's §2023:8.3.2.2 census sees the use. The list is parsed from <c>specs/ISO_COBOL_2023.md</c>; a type it
    /// gains, or a table that stops recording, is red here.</summary>
    [Fact]
    public void EveryConfigurationSectionNameType_ResolvesThroughARecordingTable()
    {
        string spec = File.ReadAllText(Path.Combine(TestRepo.Root, "specs", "ISO_COBOL_2023.md"));
        int start = spec.IndexOf("when they are declared within a configuration section, may be referenced only by",
            StringComparison.Ordinal);
        Assert.True(start >= 0, "§2023:8.4.6.1's configuration-section list moved in specs/ISO_COBOL_2023.md — re-derive this guard");
        int end = spec.IndexOf("Specific conventions for declarations and references", start, StringComparison.Ordinal);
        Assert.True(end > start, "§2023:8.4.6.1's list end moved in specs/ISO_COBOL_2023.md — re-derive this guard");
        var listed = Regex.Matches(spec[start..end], @"^— ([a-z-]+)", RegexOptions.Multiline)
            .Select(m => KindOfSpelling(m.Groups[1].Value)).Distinct().Order().ToArray();
        Assert.Equal(8, listed.Length);

        var sources = CompilerSources();
        string tokens = sources.Single(s => s.Name == "NameClasses.cs").Text;
        var tabled = Regex.Matches(tokens, @"NameReading\.ConfigurationWord,[^;]*?, UserWordKind\.(\w+)\);")
            .Select(m => Enum.Parse<UserWordKind>(m.Groups[1].Value)).ToArray();
        Assert.Contains(UserWordKind.MnemonicName, tabled);
        string identify = sources.Single(s => s.Name == "SymbolTable.cs").Text;
        Assert.Contains("if (wanted.Use is { } use && report) _data.Words.RecordConfigurationNameUse(written, key.Word, use);", identify);
        Assert.Equal(listed, tabled.Distinct().Order().ToArray());
    }

    private static List<(string Name, string Text)> CompilerSources() =>
        [.. CompilerSources(TestRepo.Src("WiseOwl.Cobol.Model")), .. CompilerSources(TestRepo.Src("WiseOwl.Cobol.Compiler")), .. CompilerSources(TestRepo.Src("WiseOwl.Cobol.Lowering"))];

    private static List<(string Name, string Text)> CompilerSources(string root) =>
        [.. Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories)
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}"))
            .Select(f => (Name: Path.GetFileName(f), Text: File.ReadAllText(f)))];

    /// <summary>The types an earlier edition's list names and 2023's cannot, each with the edition that names it and the
    /// reason 2023 does not.</summary>
    private static readonly Dictionary<string, string> EarlierEditionTypes = new(StringComparer.Ordinal)
    {
        ["cd-name"] = "the communication facility's (ISO/IEC 1989:2002 8.3.1.1.1), deleted at 2014 (kb/Work PB4677)",
        ["text-name"] = "the COPY statement's text-name-1, a user-defined word of a disjoint set of its own at COBOL-85 "
            + "(§1985:IV.4.2.2.1.1), a system-name from 2002 (§2002:F.2 item 135; kb/Work PB5482)",
        ["library-name"] = "the COPY statement's library-name-1, a user-defined word of a disjoint set of its own at COBOL-85 "
            + "(§1985:IV.4.2.2.1.1), a system-name from 2002 (§2002:F.2 item 135; kb/Work PB5482)",
    };

    /// <summary>The enum is §2023:8.3.2.2's list: one member per listed type, no member the list does not name, save the
    /// <see cref="EarlierEditionTypes"/>.</summary>
    [Fact]
    public void TheEnum_IsTheStandardsList()
    {
        var listed = SpecListedTypes();
        Assert.True(listed.Length >= 30, $"parsed only {listed.Length} types from §2023:8.3.2.2 — re-derive this guard");
        Assert.Equal(listed.Concat(EarlierEditionTypes.Keys).Order(StringComparer.Ordinal),
            Enum.GetValues<UserWordKind>().Select(k => k.Spelling(Editions.EditionInfo.Latest)).Order(StringComparer.Ordinal));
    }
}
