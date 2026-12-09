// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY TYPE OF USER-DEFINED WORD IS DECLARED THROUGH THE ONE FUNNEL (kb/Work PB1083; ISO §2023:8.3.2.2).
/// <para>§2023:8.3.2.1 SR5 and §2023:12.3.8.3 SR12/SR13 forbid a user-defined word of ANY type from spelling an
/// intrinsic-function-name the REPOSITORY paragraph identifies. The screen was called from six hand-picked declaration
/// funnels, so an alphabet-name, a class-name, a symbolic-character, a program-name or a function-prototype-name
/// spelling one compiled clean. Every declaration now announces its word through <c>UserWordDeclarations.DeclareUserWord</c> with
/// its <see cref="UserWordKind"/>, and this test keeps that total: the enum carries exactly the types §2023:8.3.2.2 lists
/// (parsed from <c>specs/ISO_COBOL_2023.md</c>, never copied by hand), and every type is declared at some call site or
/// carried below as a type this compiler never declares in a bound source element, with the reason.</para>
/// <para>The same funnel asks §2023:8.3.2.2's other two rules about a word AS DECLARED (kb/Work PB990, PB1403): one TYPE per
/// word within a source element, except as the standard's three exceptions say, and a letter in every word but a
/// section-name, paragraph-name or level-number. Both rule tables are DATA (<c>UserWordKinds</c>) rebuilt below from the
/// standard's own text, so an edit to either, or to the standard's wording, cannot drift silently.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class UserWordDeclarationDriftTests
{
    /// <summary>The §2023:8.3.2.2 types no binder declares, and why. A type here shall NOT also be declared (the list
    /// would then be stale), and each reason names the rule or the mechanism that makes the exemption true.</summary>
    private static readonly Dictionary<UserWordKind, string> NotDeclaredInASourceElement = new()
    {
        [UserWordKind.CompilationVariableName] = "§2023:8.3.2.1: compilation-variable-names form intersecting sets with "
            + "intrinsic-function-names, and §2023:8.3.2.2 exception 1 — they live in the text-manipulation stage",
        [UserWordKind.LevelNumber] = "a level-number is digits, never an intrinsic-function-name, and declares nothing",
        [UserWordKind.DirectiveName] = "the PUSH/POP directive-name names a compiler directive — a reference processed "
            + "in the text-manipulation stage, not a declaration",
    };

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
        Enum.GetValues<UserWordKind>().Single(k => k.Spelling() == spelling);

    /// <summary>⛔ THE ONE-TYPE-PER-WORD CENSUS IS THE STANDARD'S, NOT OURS (kb/Work PB990): which types may share a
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
                    $"§2023:8.3.2.2 says a {a.Spelling()} and a {b.Spelling()} {(expected ? "MAY" : "may NOT")} share a word; "
                    + $"UserWordKinds.MayBeOneWord says the opposite");
            }
    }

    /// <summary>⛔ THE COBOL-85 RELATION IS THE 1985 TEXT'S (kb/Work PB5972): §1985:IV.4.2.2.1.1 lists the disjoint sets of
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
            $"§1985:IV.4.2.2.1.1 puts {string.Join(", ", oneSet.Select(k => k.Spelling()))} in one set; UserWordKinds.OneDisjointSet85 "
            + $"holds {string.Join(", ", UserWordKinds.OneDisjointSet85.Select(k => k.Spelling()))}");

        var cobol85 = Editions.EditionInfo.Of(85);
        foreach (var a in Enum.GetValues<UserWordKind>())
            foreach (var b in Enum.GetValues<UserWordKind>())
            {
                bool expected = a == b || a == UserWordKind.LevelNumber || b == UserWordKind.LevelNumber
                    || (oneSet.Contains(a) && oneSet.Contains(b));
                Assert.True(expected == UserWordKinds.MayBeOneWord(a, b, cobol85),
                    $"§1985:IV.4.2.2.1.1 says a {a.Spelling()} and a {b.Spelling()} {(expected ? "MAY" : "may NOT")} share a word; "
                    + $"UserWordKinds.MayBeOneWord says the opposite at --std 85");
            }
    }

    /// <summary>⛔ THE LETTERLESS TYPES ARE THE STANDARD'S (kb/Work PB1403): §2023:8.3.2.2 — "<i>With the exception of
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
            UserWordKinds.MayBeLetterless.Select(k => k.Spelling()).Order());
    }

    /// <summary>A DECLARATION is recorded in the census at the ONE declaration funnel and nowhere else: a second caller
    /// would be a second place the rule is asked, and a declaring construct that reached only the second would escape
    /// the first. (A REFERENCE is recorded by the reference funnel, the next test.)</summary>
    [Fact]
    public void TheCensus_IsAskedOnlyByTheOneDeclarationFunnel()
    {
        var callers = new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}"))
            .Select(f => (File: f, Text: File.ReadAllText(f)))
            .Where(s => Regex.IsMatch(s.Text, @"(?<!void )CheckOneTypePerWord\("))
            .Select(s => Path.GetFileName(s.File)).ToList();
        Assert.Equal(["UserWordDeclarations.cs"], callers);
        string binder = File.ReadAllText(Path.Combine(TestRepo.Src("WiseOwl.Cobol.Compiler"), "Binding", "UserWordDeclarations.cs"));
        int declare = binder.IndexOf("internal bool DeclareUserWord(", StringComparison.Ordinal);
        Assert.True(declare >= 0);
        string head = binder[declare..(declare + 260)];
        Assert.Contains("CheckOneTypePerWord(word, kind);", head);
        Assert.Contains("CheckLetter(word, kind);", head);   // §2023:8.3.2.2's letter rule, kb/Work PB1403 — the same funnel
    }

    /// <summary>§2023:8.3.2.2 says "used": a census is RECORDED from exactly two funnels, the declaration funnel
    /// (<c>UserWordDeclarations.CheckOneTypePerWord</c>) and the reference funnel (<c>SourceElementScopes.RecordReferenceUse</c>, a
    /// method's reference to an object-class-name, interface-name or parameter-name its class declares, kb/Work PB3132),
    /// and the reference funnel is reached from two resolvers only: the one class-name resolver,
    /// <c>ObjectClassNames.Lookup</c> (the symbol table's compilation-group tier, listing step 6b), and the one recorder of a reference to a name a CONFIGURATION SECTION declares,
    /// <c>UserWordDeclarations.RecordConfigurationNameUse</c> (kb/Work PB3153), which only <c>SymbolTable.Identify</c> calls, for a
    /// configuration-section name it identifies with <c>report: true</c> (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step
    /// 6b, slice 4"). A third recorder, or a resolution that bypassed them, would let a contained program or a method use a word
    /// as two types unseen.</summary>
    [Fact]
    public void TheCensus_IsRecordedOnlyByTheDeclarationAndReferenceFunnels()
    {
        var sources = CompilerSources();
        Assert.Equal(["SourceElementScopes.cs", "UserWordDeclarations.cs"],
            sources.Where(s => Regex.IsMatch(s.Text, @"(?:WordCensus|Words)\.Record\(")).Select(s => s.Name).Order());
        Assert.Equal(["ObjectClassNames.cs", "UserWordDeclarations.cs"],
            sources.Where(s => Regex.IsMatch(s.Text, @"\.RecordReferenceUse\(")).Select(s => s.Name).Order());
        Assert.Equal(["SymbolTable.cs"],
            sources.Where(s => Regex.IsMatch(s.Text, @"\.RecordConfigurationNameUse\(")).Select(s => s.Name).Order());
    }

    /// <summary>⛔ EVERY TYPE §2023:8.4.6.1 SAYS A CONFIGURATION SECTION DECLARES HAS A TABLE WHOSE RESOLUTIONS ARE USES
    /// (kb/Work PB3153). §2023:8.4.6.1 lists the types that, "<i>when they are declared within a configuration section, may be
    /// referenced only by statements and entries either in that source element that contains a configuration section or
    /// in any source element contained within that source element</i>": a contained program and a method resolve names
    /// no declaration of their own announced, so each type's token in <c>NameClasses</c> is read as a configuration-section word and
    /// names the type a reference uses the word as (the mnemonic-names' token answers <c>UserWordKind.MnemonicName</c>; kb/Work
    /// PB6274), <c>SymbolTable.Identify</c> records every reference it resolves with such a token, and the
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

    /// <summary>⛔ AN INHERITED CONFIGURATION-SECTION NAME YIELDS TO THE ELEMENT'S OWN ITEM THROUGH ONE TEST (kb/Work
    /// PB3153 review round 2). Where a format admits both an inherited SPECIAL-NAMES name and an operand, §2023:8.4.6.1 makes
    /// the referring element's own item of that spelling the referent, and that item may be a data item OR a
    /// constant-name (§2023:13.10.3 SR2 admits one wherever a literal of its category is). A bare <c>Refs.Probe(…)</c> sees
    /// only the data item, so STANDARD-COMPARE's argument-4, WRITE ADVANCING's integer-1 and an EVALUATE object
    /// claimed an own constant-name as the inherited ordering-name, mnemonic-name or class-name and refused legal source
    /// COBOL2692. So no expression pairs a configuration-section-name lookup with a raw probe: it asks
    /// <c>ReferenceResolver.DescribesOwnItem</c>, and the next two-reading position gets both halves.
    /// <para>The name classes are read off the symbol table's own list of configuration-section classes, never listed by hand: a
    /// hand-written list once named a <c>Symbolics</c> table that does not exist and missed <c>SwitchConditions</c>
    /// (kb/Work PB3153 review w1085d R1-1).</para></summary>
    [Fact]
    public void AConfigurationNameLookup_AsksTheOneOwnItemTest_NeverARawProbe()
    {
        var sources = CompilerSources();
        string classes = string.Join("|", ConfigurationNameClasses(sources));
        var raw = sources.SelectMany(s => Regex.Matches(s.Text,
                @"(?:IsClassConditionWord|IsAlphabetName|NamesSymbolic|Mnemonics\.TryPeek|Mnemonics\.TryUse|DeclaresConfigurationName"
                + $@"|Identify\([^;{{}}]*?NameClasses\.(?:{classes})\b)\([^;{{}}]*?Refs\.Probe\(")
            .Select(m => $"{s.Name}:{LineOf(s.Text, m.Index)}")).ToList();
        Assert.True(raw.Count == 0, "a configuration-section-name lookup is paired with a raw Refs.Probe, which misses an "
            + "own constant-name (" + string.Join(", ", raw) + "): ask ReferenceResolver.DescribesOwnItem (§2023:8.4.6.1, kb/Work PB3153)");
        string resolver = sources.Single(s => s.Name == "ReferenceResolver.cs").Text;
        Assert.Matches(@"public bool DescribesOwnItem\(Core\.DataReferenceContext dref\) =>\s+"
            + @"_data.Constants.ConstantOf\(dref\) is not null \|\| Probe\(dref\) is not null;", resolver);
    }

    /// <summary>⛔ A PROCEDURE-DIVISION MEMBER THAT TAKES A DATA REFERENCE AS AN INHERITABLE CONFIGURATION-SECTION NAME
    /// ASKS THE OWN-ITEM TEST (kb/Work PB3153 review w1085d R1-1). A word the grammar parsed as a data reference is a
    /// position whose format also admits an operand, so §2023:8.4.6.1 makes the referring element's own item of that spelling
    /// the referent. The raw-probe guard above cannot see a member that asks NO own-item test at all: the bare-operand
    /// switch-status arm (<c>SetAlterBinder.SwitchCondOf</c>) resolved <c>IF SWON</c> through
    /// <c>SwitchConditions.TryUse</c> over a contained program's own <c>01 SWON PIC 1</c> and refused legal source
    /// COBOL2692. So every member under <c>Binding/Procedure</c> that resolves a configuration-section name
    /// (<c>SymbolTable.Identify</c> of a configuration-section class with <c>report: true</c>, or the mnemonic registry's
    /// <c>TryUse</c>) and handles a data reference
    /// (a <c>DataReferenceContext</c>, <c>dataReference()</c> or <c>SoleOperand.DataRef</c>) asks
    /// <c>DescribesOwnItem</c>. A member whose word arrives as a dedicated name token (ACCEPT FROM, the class
    /// condition's class-name, SET Format 3) handles no data reference, so the rule does not reach it.</summary>
    [Fact]
    public void AProcedureDataReferenceTakenAsAConfigurationName_AsksTheOwnItemTest()
    {
        var sources = CompilerSources(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Procedure"));
        string classes = string.Join("|", ConfigurationNameClasses(CompilerSources()));
        var lookup = new Regex($@"\bMnemonics\.TryUse\(|Identify\([^;]*?NameClasses\.(?:{classes}), report: true");
        var member = new Regex(@"^    (?:public|private|internal|protected)\b", RegexOptions.Multiline);
        var dataReference = new Regex(@"DataReferenceContext\b|\.dataReference\(\)|\bSoleOperand\.DataRef\(");
        int lookups = 0;
        var missing = new List<string>();
        foreach (var (name, text) in sources)
        {
            var starts = member.Matches(text).Select(m => m.Index).Append(text.Length).ToArray();
            for (int i = 0; i + 1 < starts.Length; i++)
            {
                string body = text[starts[i]..starts[i + 1]];
                if (!lookup.IsMatch(body)) continue;
                lookups++;
                if (dataReference.IsMatch(body) && !body.Contains("Refs.DescribesOwnItem(", StringComparison.Ordinal))
                    missing.Add($"{name}:{LineOf(text, starts[i])}");
            }
        }
        Assert.True(lookups >= 5, $"found only {lookups} configuration-name resolutions under Binding/Procedure — re-derive this guard");
        Assert.True(missing.Count == 0, "a member resolves a data reference as an inherited configuration-section name "
            + "without asking ReferenceResolver.DescribesOwnItem (" + string.Join(", ", missing) + "): the element's own "
            + "item of that spelling is the referent (§2023:8.4.6.1, kb/Work PB3153)");
    }

    /// <summary>The configuration-section name classes the symbol table resolves, read off their tokens (the <c>NameClasses</c>
    /// fields read as <c>NameReading.ConfigurationWord</c>, kb/Work PB6274): each token's field name, which the callers write.</summary>
    private static string[] ConfigurationNameClasses(List<(string Name, string Text)> sources)
    {
        string tokens = sources.Single(s => s.Name == "NameClasses.cs").Text;
        var names = Regex.Matches(tokens, @"NameClassOf<[^;]+?> (\w+) = new\(NameClass\.\w+,\s*NameReading\.ConfigurationWord")
            .Select(m => m.Groups[1].Value).Distinct().Order(StringComparer.Ordinal).ToArray();
        Assert.Contains("SwitchCondition", names);   // the scan found the list at all
        return names;
    }

    private static int LineOf(string text, int index) => text[..index].Count(c => c == '\n') + 1;

    private static List<(string Name, string Text)> CompilerSources() =>
        [.. CompilerSources(TestRepo.Src("WiseOwl.Cobol.Compiler")), .. CompilerSources(TestRepo.Src("WiseOwl.Cobol.Lowering"))];

    private static List<(string Name, string Text)> CompilerSources(string root) =>
        [.. Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories)
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}"))
            .Select(f => (Name: Path.GetFileName(f), Text: File.ReadAllText(f)))];

    /// <summary>⛔ A PARAGRAPH-NAME-OMITTED PARAGRAPH IS NAMED NOWHERE (ISO §2023:14.4.3; kb/Work PB990): the procedure table
    /// registered a declarative section's leading sentences, and its empty-section no-op pc, as a paragraph named like
    /// the SECTION — a paragraph the source never wrote, which §2023:8.3.2.2's one-type-per-word census found declared
    /// as both and which made a legal reference to the section ambiguous. They go through the anonymous-paragraph
    /// entry points, so no call of <c>AddParagraph</c> passes a section's name.</summary>
    [Fact]
    public void NoSectionNameIsRegisteredAsAParagraph()
    {
        string builder = File.ReadAllText(Path.Combine(TestRepo.Src("WiseOwl.Cobol.Compiler"), "Binding", "Procedure",
            "ProcedureTableBuilder.cs"));
        Assert.DoesNotMatch(new Regex(@"\bAddParagraph\(\s*name\b"), builder);
    }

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
            Enum.GetValues<UserWordKind>().Select(k => k.Spelling()).Order(StringComparer.Ordinal));
    }

    /// <summary>Every type is declared somewhere (a <c>UserWordKind.X</c> argument in the compiler — the enum's only
    /// consumer is <c>UserWordDeclarations.DeclareUserWord</c>) or exempt with its reason, never both.</summary>
    [Fact]
    public void EveryType_IsDeclared_OrExemptWithItsReason()
    {
        string enumFile = Path.GetFullPath(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "UserWordKind.cs"));
        var used = new HashSet<string>(StringComparer.Ordinal);
        foreach (var cs in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories)))
        {
            if (Path.GetFullPath(cs) == enumFile || cs.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")) continue;
            foreach (Match m in Regex.Matches(File.ReadAllText(cs), @"\bUserWordKind\.(\w+)"))
                used.Add(m.Groups[1].Value);
        }
        Assert.Contains(nameof(UserWordKind.DataName), used);   // the scan found the declarations at all
        foreach (var kind in Enum.GetValues<UserWordKind>())
        {
            bool declared = used.Contains(kind.ToString());
            bool exempt = NotDeclaredInASourceElement.ContainsKey(kind);
            Assert.True(declared ^ exempt, declared
                ? $"{kind.Spelling()} is declared through UserWordDeclarations.DeclareUserWord AND listed exempt — drop the exemption"
                : $"no declaration of a {kind.Spelling()} reaches UserWordDeclarations.DeclareUserWord — §2023:8.3.2.1 SR5 / §2023:12.3.8.3 "
                  + "SR12-SR13 do not reach it; call the funnel where the word is declared, or exempt it with the rule "
                  + "that makes the exemption true");
        }
    }
}
