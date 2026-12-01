// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE §2023:13.18.60.4 GR1 EQUIVALENCE, over the WHOLE <see cref="Usage"/> enum (kb/Work PB495).
///
/// <para>GR1: <i>"If the USAGE clause is specified or implied at a group level, it applies only to each
/// elementary item in the group."</i> It does not say the group's clause INFLUENCES its leaves; it says the
/// clause APPLIES TO each of them. So for every usage the compiler admits and every picture a programmer can
/// write beside it, these two spellings describe THE SAME ITEM:</para>
/// <code>
///     01 G USAGE u.  05 A ⟨pic⟩.      ≡      01 G.  05 A ⟨pic⟩ USAGE u.
/// </code>
/// <para>— same verdict, same diagnostic code, same width. This test enumerates <see cref="Usage"/> and asserts
/// exactly that, so a usage added to the enum tomorrow is covered without anyone remembering to cover it.</para>
///
/// <para><b>Why an enumeration and not a list of cases.</b> Before PB495 the equivalence held for THREE usages.
/// The inheritance pass carried two hand-written sets — <c>ResolveIndexItems</c>' shed list and
/// <c>InheritUsageClauses</c>' <c>Binary or Packed or Comp5</c> — neither derived from anything, and every usage
/// in neither fell through SILENTLY: a picture-less leaf under a group-level BINARY-SHORT became a ZERO-LENGTH
/// item, a group-level FLOAT-SHORT emitted the group itself as a scalar <c>float</c>, and a PICTURE-bearing leaf
/// under a group-level BINARY-LONG kept its usage-display width with no diagnostic. Measured on 9e5aa66a: of the
/// 138 (usage × picture × arm) cells this file's matrix covers, 108 DIFFERED between the two arms.</para>
///
/// <para><b>⛔ WHAT THIS FILE CANNOT CATCH.</b> The one hand-written table left is
/// <see cref="UsageFamilies.IsPictureless"/>, and it drives BOTH arms — which is the point of writing the set
/// down once, and which also means a WRONG ENTRY IN IT IS INVISIBLE HERE: both spellings move together and the
/// equivalence still holds. Measured while this file was written — dropping BINARY-SHORT from the set left every
/// test below green while `05 A PIC 9(4) USAGE BINARY-SHORT.` became legal on both arms. The independent oracle
/// is the standard's own sentence, and it lives in <c>PicturelessUsageSetDriftTests</c> (Unit), which re-reads
/// §2023:13.16.3 SR8 out of <c>specs/ISO_COBOL_2023.md</c>. Neither file is sufficient alone.</para>
/// </summary>
public sealed class UsageInheritanceDriftTests
{
    /// <summary>The set against the REPRESENTATION MACHINERY — not against the standard (that is
    /// <c>PicturelessUsageSetDriftTests</c>, and this one cannot substitute for it: the SR8 screen is driven by
    /// the same predicate, so the first assertion below is circular by construction and is kept only to pin the
    /// screen's presence). The SECOND assertion is not circular and is the one that earns its keep: a usage the
    /// set calls picture-less must have a synthesized profile in <c>BindEntry</c>'s picture-less chain, or
    /// <c>05 A USAGE u.</c> binds an item with NO PicInfo — the zero-length cell whose MOVE receiver crashed the
    /// emitter (kb/Work PB495). The table and that chain are two different hand-written places, and this is what
    /// holds them together.
    ///
    /// <para>Some members are excluded because the compiler refuses the KEYWORD before any picture rule is
    /// reached, so neither spelling is evidence about SR8: FLOAT-BINARY-128 and FLOAT-DECIMAL-16/-34 are
    /// documented processor-dependent non-support (COBOL1564, Annex A.3 items 17/19), and the five pointer/object
    /// phrases (MESSAGE-TAG, a bound usage since kb/Work PB4740, among them) are
    /// refused by §2023:13.18.60.3 SR14 at level 05 whatever the picture — which they are on BOTH spellings since
    /// kb/Work PB819 made the elementary arm read the phrase, so no carve-out for a refused keyword remains in the
    /// GR1 equivalence above. They are named by PREDICATE — the 1564 test and the 1724 test — never by list, so a
    /// member that later lands is tested automatically.</para>
    ///
    /// <para>The second sentence's arm is asserted only in the picture-less direction (a picture-less item of a
    /// picture-less usage compiles). Its converse — a picture-REQUIRING usage with no picture — is kb/Work
    /// PB504's open mechanism (§2023:13.16.3 SR9's VALUE-implied picture is synthesized nowhere), so it is asserted
    /// as the CURRENT state with the note named, not as the rule.</para></summary>
    [Theory]
    [MemberData(nameof(UsageInheritanceEquivalence.AllUsages), MemberType = typeof(UsageInheritanceEquivalence))]
    public void Sr8Set_MatchesWhatTheCompilerActuallyDoes(Usage usage)
    {
        string word = UsageFamilies.UsageWord(usage);
        string tag = Regex.Replace(word, "[^A-Z0-9]", "");
        string withPicture = UsageInheritanceEquivalence.Verdict(UsageInheritanceEquivalence.Program($"S8P{tag}", $"01 G.\n    05 A PIC 9(4) USAGE {word}."));
        string without = UsageInheritanceEquivalence.Verdict(UsageInheritanceEquivalence.Program($"S8N{tag}", $"01 G.\n    05 A USAGE {word}."));

        // The keyword itself refused (documented non-support COBOL1564): neither spelling is SR8 evidence,
        // because no picture rule is ever reached.
        if (withPicture.Contains("COBOL1564")) return;
        // §2023:13.18.60.3 SR14 refuses the five pointer/object phrases at level 05 whatever the picture — the
        // placement rule fires first, so again neither spelling is SR8 evidence here.
        if (withPicture.Contains("COBOL1724") && without.Contains("COBOL1724")) return;

        if (UsageFamilies.IsPictureless(usage))
        {
            Assert.True(withPicture.StartsWith("COBOL"),
                $"USAGE {word} is in UsageFamilies.IsPictureless, so ISO §2023:13.16.3 SR8 forbids a PICTURE beside "
                + $"it — but `05 A PIC 9(4) USAGE {word}.` compiled: {withPicture}");
            Assert.True(without.StartsWith("OK"),
                $"USAGE {word} is picture-less, so `05 A USAGE {word}.` describes a complete item — got {without}");
        }
        else
        {
            Assert.True(withPicture.StartsWith("OK") || withPicture.Contains("COBOL0881"),
                $"USAGE {word} is NOT in UsageFamilies.IsPictureless, so ISO §2023:13.16.3 SR8 REQUIRES a PICTURE "
                + $"beside it — `05 A PIC 9(4) USAGE {word}.` must be accepted, or refused by a §2023:13.18.60.3 "
                + $"picture-category rule (COBOL0881), not by an SR8 prohibition: {withPicture}");
        }
    }

    /// <summary>The headline REPRESENTATION half, end to end and in one program: a PICTURE-less elementary item
    /// under a group that wrote a picture-less usage gets THAT USAGE'S width — the width §2023:13.18.60.4 GR12/GR13
    /// and the implementor's Annex A.1 determination fix — where before PB495 it got a ZERO-LENGTH cell and a
    /// MOVE into it crashed the compiler (NullReferenceException in <c>MoveEmitter.ConvertSource</c>).</summary>
    [Fact]
    public void PicturelessLeafUnderAGroupUsage_TakesTheUsagesWidth()
    {
        const string src = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB495WIDTHS.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 GC USAGE BINARY-CHAR.
                05 AC.
            01 GS USAGE BINARY-SHORT.
                05 AS-I.
            01 GL USAGE BINARY-LONG.
                05 AL.
            01 GD USAGE BINARY-DOUBLE.
                05 AD.
            01 GF USAGE FLOAT-SHORT.
                05 AF.
            01 GG USAGE FLOAT-LONG.
                05 AG.
            01 GI USAGE INDEX.
                05 AI.
            PROCEDURE DIVISION.
                MOVE 12 TO AS-I.
                DISPLAY "C=" FUNCTION BYTE-LENGTH(AC)
                        " S=" FUNCTION BYTE-LENGTH(AS-I)
                        " L=" FUNCTION BYTE-LENGTH(AL)
                        " D=" FUNCTION BYTE-LENGTH(AD)
                        " F=" FUNCTION BYTE-LENGTH(AF)
                        " G=" FUNCTION BYTE-LENGTH(AG)
                        " I=" FUNCTION BYTE-LENGTH(AI)
                        " GRP=" FUNCTION BYTE-LENGTH(GS).
                STOP RUN.
            """;
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun(src);
        Assert.True(ok, detail);
        // 1/2/4/8 for binary-char/-short/-long/-double (§2023:13.18.60.4 GR12's minimum ranges over the
        // implementor's two's-complement widths, Annex A.1); 4/8 for float-short/float-long (GR13 + A.1);
        // 8 for the index item (§2023:13.18.60.4 GR10, implementor-defined — the R40 pin). The GROUP is the width
        // of its one leaf, never zero and never a scalar of the usage's own type.
        Assert.Equal("C=1 S=2 L=4 D=8 F=4 G=8 I=8 GRP=2", stdout);
    }

    /// <summary>§2023:13.18.60.3 SR2 — a subordinate entry may write a USAGE clause beside its group's, but "the same
    /// usage shall be specified in both entries". The rule had NO site at all before PB495: the nearer clause
    /// simply won and the outer one was discarded silently, changing the item's representation and the group's
    /// width from what either written clause asked for.</summary>
    [Fact]
    public void Sr2_ContradictingUsages_AreDiagnosed_AndTheAgreeingSpellingCompiles()
    {
        const string bad = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB495SR2BAD.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 G USAGE COMPUTATIONAL.
                05 A PIC 9(4).
                05 B PIC 9(4) USAGE DISPLAY.
            PROCEDURE DIVISION.
                DISPLAY "X".
                STOP RUN.
            """;
        var (ok, _, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun(bad);
        Assert.False(ok, "a USAGE DISPLAY leaf inside a USAGE COMPUTATIONAL group violates ISO §2023:13.18.60.3 SR2");
        Assert.Contains("COBOL1927", detail);
        Assert.Contains("§2023:13.18.60.3 SR2", detail);

        // SR6 makes COMP the abbreviation for COMPUTATIONAL, and this implementation identifies BINARY with
        // both (§2023:13.18.60.4 GR4/GR6 are each implementor-defined) — so "the same usage" is satisfied and all
        // three leaves are the 2-byte binary item, group width 6.
        const string ok3 = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB495SR2OK.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 G USAGE COMPUTATIONAL.
                05 A PIC 9(4).
                05 B PIC 9(4) USAGE COMP.
                05 C PIC 9(4) USAGE BINARY.
            PROCEDURE DIVISION.
                DISPLAY "A=" FUNCTION BYTE-LENGTH(A) " B=" FUNCTION BYTE-LENGTH(B)
                        " C=" FUNCTION BYTE-LENGTH(C) " G=" FUNCTION BYTE-LENGTH(G).
                STOP RUN.
            """;
        var (ok2, stdout, detail2) = new WiseOwlCobolCompiler(2023).CompileAndRun(ok3);
        Assert.True(ok2, detail2);
        Assert.Equal("A=2 B=2 C=2 G=6", stdout);
    }

    /// <summary>⛔ A DECLARATION'S DEFECT IS REPORTED ONCE, WHERE IT IS WRITTEN (kb/Work PB3682). A TYPE or SAME AS copy
    /// reproduces a description "as though … coded in place" (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1), so a defect INSIDE the
    /// copy is the declaration's. The usage walk applies the clause to every copy but screens only what is the copy's own or
    /// its placement's, so a TYPEDEF referenced twice reports its contradiction once and names the declaration — not once per
    /// reference naming the subject — and a defect that comes from OUTSIDE the copy (a group the subject is subordinate to)
    /// is still the subject's to report.</summary>
    [Fact]
    public void ATypedefDefect_IsReportedOnce_AtTheDeclaration()
    {
        const string twice = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB3682ONCE.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 TG TYPEDEF USAGE BINARY.
                05 S USAGE PACKED-DECIMAL PIC 9.
            01 V1 TYPE TG.
            01 V2 TYPE TG.
            PROCEDURE DIVISION.
                STOP RUN.
            """;
        var (ok, _, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun(twice);
        Assert.False(ok);
        var reports = detail.Split('\n').Where(l => l.Contains("COBOL1927")).ToList();
        Assert.Single(reports);
        Assert.Contains("group item 'TG'", reports[0]);

        // The same declaration beside an UNREFERENCED copy source is reported by the source alone: SAME AS copies a storage
        // entry, which the roots' own walk screens.
        const string sameAs = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB3682SAME.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X USAGE BINARY.
                05 S USAGE PACKED-DECIMAL PIC 9.
            01 Y SAME AS X.
            PROCEDURE DIVISION.
                STOP RUN.
            """;
        var (ok2, _, detail2) = new WiseOwlCobolCompiler(2023).CompileAndRun(sameAs);
        Assert.False(ok2);
        Assert.Single(detail2.Split('\n'), l => l.Contains("COBOL1927"));
    }

    /// <summary>⛔ A DESCRIPTION COPIED BEFORE THE USAGE WALK STILL HAS ITS SUBORDINATES (kb/Work PB3682). Entry bind answers
    /// a picture-less usage with a PICTURE profile on the entry, before its subordinates are parsed, and
    /// <c>UsageInheritancePass</c> sheds it from a group header (§2023:13.18.60.4 GR1, "and not to the group itself"). TYPE and
    /// SAME AS copy first, so a copy that asked <c>DataItem.IsGroup</c> ("no PICTURE") of `01 G USAGE BINARY-LONG. 05 A.
    /// 05 B.` saw an ELEMENTARY item, cloned no subordinates, and gave the subject one member's width: a SAME AS subject was
    /// a quarter of its source's size, and a TYPEDEF with the same shape was refused outright (COBOL2191 beside COBOL0881).
    /// The subject is the source's size, its members are addressable, and a GLOBAL declaration copied by a contained program
    /// — after the container's own bind completed it — keeps them too.</summary>
    [Fact]
    public void APicturelessGroupUsage_IsCopiedWithItsSubordinates()
    {
        const string src = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB3682COPY.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X USAGE BINARY-LONG.
                05 XA.
                05 XB.
            01 V SAME AS X.
            01 TG TYPEDEF GLOBAL USAGE BINARY-LONG.
                05 TA.
                05 TB.
            01 W TYPE TG.
            PROCEDURE DIVISION.
                MOVE 5 TO XA OF V.
                MOVE 6 TO XB OF V.
                MOVE 3 TO TA OF W.
                MOVE 4 TO TB OF W.
                DISPLAY FUNCTION BYTE-LENGTH(X) " " FUNCTION BYTE-LENGTH(V) " " FUNCTION BYTE-LENGTH(W)
                        " " FUNCTION BYTE-LENGTH(XA OF X) " " XA OF V " " XB OF V " " TA OF W " " TB OF W.
                CALL "PB3682INNER".
                STOP RUN.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB3682INNER.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 Z TYPE TG.
            PROCEDURE DIVISION.
                MOVE 7 TO TA OF Z.
                MOVE 8 TO TB OF Z.
                DISPLAY FUNCTION BYTE-LENGTH(Z) " " TA OF Z " " TB OF Z.
                GOBACK.
            END PROGRAM PB3682INNER.
            END PROGRAM PB3682COPY.
            """;
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun(src);
        Assert.True(ok, detail);
        string[] lines = stdout.Split('\n').Select(l => l.Trim()).ToArray();
        string[] outer = lines[0].Split(' ', StringSplitOptions.RemoveEmptyEntries);
        // One width for the source, its SAME AS copy and its TYPE subject (two members of one member's width each) ...
        Assert.Equal(outer[0], outer[1]);
        Assert.Equal(outer[0], outer[2]);
        Assert.Equal(2 * int.Parse(outer[3]), int.Parse(outer[0]));
        // ... and each member holds its own value (+0000000005 is the DISPLAY of a binary item).
        Assert.Equal([5, 6, 3, 4], outer[4..8].Select(int.Parse).ToArray());
        string[] inner = lines[1].Split(' ', StringSplitOptions.RemoveEmptyEntries);
        Assert.Equal(outer[0], inner[0]);
        Assert.Equal([7, 8], inner[1..3].Select(int.Parse).ToArray());
    }

    /// <summary>The structural pin under <see cref="APicturelessGroupUsage_IsCopiedWithItsSubordinates"/>: the three
    /// description copies run BEFORE the usage walk, so they ask the ENTRY a question that holds then
    /// (<c>DataItem.HasSubordinates</c>), never the COMPLETED form (<c>IsGroup</c>, "no PICTURE") — and an
    /// <c>IsElementary</c> test is the completed form too (a picture-less leaf under a group's usage has no PICTURE
    /// yet: `01 G USAGE BINARY-LONG. 05 E. 01 S SAME AS E.` was refused as "not elementary", ISO §2023:13.18.49.3 SR7), so the
    /// only one left is the STRONG screen, which asks both (a written profile is the question there).</summary>
    [Theory]
    [InlineData("ExpandTemplate")]
    [InlineData("ExpandType")]
    [InlineData("ExpandSameAsEntry")]
    public void TheDescriptionCopies_AskTheEntry_NotTheCompletedForm(string method)
    {
        // The three copies are the TYPE and SAME AS composition's (TypeExpansion, kb/Work PB6468).
        string text = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "TypeExpansion.cs"));
        var start = Regex.Match(text, $@"^    (?:private|internal) (?:bool|void) {method}\(", RegexOptions.Multiline);
        Assert.True(start.Success, $"{method} not found — the pin measured nothing");
        var end = Regex.Match(text[start.Index..], @"^    \}\s*$", RegexOptions.Multiline);
        string body = text.Substring(start.Index, end.Index + end.Length);
        Assert.DoesNotContain(".IsGroup", body);
        foreach (string line in body.Split('\n').Where(l => l.Contains(".IsElementary") && !l.TrimStart().StartsWith("//")
                     && !l.TrimStart().StartsWith("///")))
        {
            Assert.Contains("HasSubordinates", line);
            Assert.Contains("TypedefStrong", line);
        }
    }

    /// <summary>The classifier a pass that precedes the usage walk asks about an ANCESTOR (the SAME AS expansion's
    /// §2023:13.18.49.4 GR3 / GR5 transfer reads the groups data-name-1 is subordinate to) answers from the entry's own form
    /// (<c>DataItem.IsGroupEntry</c>): the group header still holds the profile entry bind synthesized for its usage, so
    /// the completed form (<c>IsGroup</c>) read it as no group at all and the clause never crossed (kb/Work PB3682).</summary>
    [Fact]
    public void TheGroupKindClassifier_AsksTheEntryForm_NotTheCompletedForm()
    {
        string text = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Model", "ItemCategory.cs"));
        var start = Regex.Match(text, @"^    public static GroupKinds GroupKindsOf\(", RegexOptions.Multiline);
        Assert.True(start.Success, "GroupKindsOf not found — the pin measured nothing");
        var end = Regex.Match(text[start.Index..], @"^    \}\s*$", RegexOptions.Multiline);
        string body = text.Substring(start.Index, end.Index + end.Length);
        Assert.Contains("IsGroupEntry", body);
        Assert.DoesNotContain(body.Split('\n').Where(l => !l.TrimStart().StartsWith("//")),
            l => Regex.IsMatch(l, @"\.IsGroup\b"));
    }
}

/// <summary>
/// The §2023:13.18.60.4 GR1 equivalence, SHARED by the classes that run it (kb/Work PB4325): the usages and the pictures the
/// clause is written beside, the compile verdict reduced to what GR1 makes comparable, and the one comparison
/// (<see cref="AssertGr1Equivalence"/>). Held once so that the equivalence over the usages and over the usage phrases,
/// which are separate classes so that they run in parallel, cannot drift apart.
/// </summary>
internal static class UsageInheritanceEquivalence
{
    /// <summary>Every <see cref="Usage"/> member, spelled as a programmer would write it.</summary>
    public static TheoryData<Usage> AllUsages()
    {
        var d = new TheoryData<Usage>();
        foreach (Usage u in Enum.GetValues<Usage>()) d.Add(u);
        return d;
    }

    /// <summary>The pictures the §2023:13.18.60.3 screens discriminate between: none, numeric, SIGNED numeric,
    /// alphanumeric, national, boolean, numeric-edited. One representative per category the rules name.
    /// <para>The signed representative is not decoration: §2023:13.18.40.3 SR31 ("The symbol 'S' shall not be
    /// specified in character-string-1 when the NO SIGN phrase of the USAGE Clause is specified for the subject
    /// of the entry") is written over exactly that distinction, and with only an UNSIGNED numeric cell the
    /// matrix could not see it on either arm (kb/Work PB570).</para></summary>
    internal static readonly string[] Pictures =
        ["", "PIC 9(4)", "PIC S9(4)", "PIC X(3)", "PIC N(2)", "PIC 1(3)", "PIC ZZ9"];

    /// <summary>⛔ THE OPTIONAL PHRASES §2023:13.18.60.2 PRINTS INSIDE A USAGE ALTERNATIVE — read off the rendered
    /// general format, keyed by the usage word they ride on. A phrase is PART OF the USAGE clause, not a clause
    /// of its own, so §2023:13.18.60.4 GR1 applies it to each elementary item in the group exactly as it applies the
    /// word: the equivalence below is asserted over `word + phrase`, not just over `word`.
    /// <para><b>Why the table exists.</b> kb/Work PB570: `WITH NO SIGN` was read from the ENTRY'S OWN
    /// <c>usageClause</c> and adjudicated against the entry's own PICTURE, which a group header has not got, so
    /// the group spelling lost BOTH §2023:13.18.40.3 SR31 and §2023:13.18.60.4 GR11's width — silently, at every nesting
    /// depth — while the enum-driven matrix (UsageInheritanceUsageDriftTests, below) stayed green because it only ever wrote the bare word.</para>
    /// <para>⛔ EXCLUDED BY PREDICATE, not by omission: a phrase that carries an OPERAND (<c>POINTER TO
    /// type-name-1</c>, <c>FUNCTION-POINTER TO function-prototype-name-1</c>, <c>PROGRAM-POINTER TO
    /// program-prototype-name-1</c>, and OBJECT REFERENCE's interface-name / <c>FACTORY OF</c> / <c>ONLY</c>)
    /// needs a declared name, so the two arms would not be the same PROGRAM and the comparison would not be
    /// about GR1. Those belong to their own subsystem's tests. Every keyword-only phrase in the figure is
    /// here.</para></summary>
    internal static readonly (string Word, string Phrase)[] UsageClausePhrases =
    [
        ("BINARY-CHAR", "SIGNED"), ("BINARY-CHAR", "UNSIGNED"),
        ("BINARY-SHORT", "SIGNED"), ("BINARY-SHORT", "UNSIGNED"),
        ("BINARY-LONG", "SIGNED"), ("BINARY-LONG", "UNSIGNED"),
        ("BINARY-DOUBLE", "SIGNED"), ("BINARY-DOUBLE", "UNSIGNED"),
        ("PACKED-DECIMAL", "WITH NO SIGN"),
        ("FLOAT-BINARY-32", "HIGH-ORDER-LEFT"), ("FLOAT-BINARY-32", "HIGH-ORDER-RIGHT"),
        ("FLOAT-BINARY-64", "HIGH-ORDER-LEFT"), ("FLOAT-BINARY-64", "HIGH-ORDER-RIGHT"),
        ("FLOAT-BINARY-128", "HIGH-ORDER-LEFT"), ("FLOAT-BINARY-128", "HIGH-ORDER-RIGHT"),
        ("FLOAT-DECIMAL-16", "BINARY-ENCODING"), ("FLOAT-DECIMAL-16", "DECIMAL-ENCODING"),
        ("FLOAT-DECIMAL-16", "HIGH-ORDER-LEFT"), ("FLOAT-DECIMAL-16", "HIGH-ORDER-RIGHT"),
        ("FLOAT-DECIMAL-34", "BINARY-ENCODING"), ("FLOAT-DECIMAL-34", "DECIMAL-ENCODING"),
        ("FLOAT-DECIMAL-34", "HIGH-ORDER-LEFT"), ("FLOAT-DECIMAL-34", "HIGH-ORDER-RIGHT"),
    ];

    /// <summary>Every keyword-only USAGE-clause phrase of <see cref="UsageClausePhrases"/>, as a theory row.</summary>
    public static TheoryData<string, string> AllUsagePhrases()
    {
        var d = new TheoryData<string, string>();
        foreach ((string word, string phrase) in UsageClausePhrases) d.Add(word, phrase);
        return d;
    }

    /// <summary>The compile verdict, reduced to what GR1 makes comparable: the diagnostic CODES (order-
    /// insensitive, de-duplicated) and — for a clean compile — the item's width as the program itself reports it.
    /// Positions and message text legitimately differ (each names its own entry); the VERDICT may not.</summary>
    internal static string Verdict(string source)
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun(source);
        string text = ok ? stdout : detail;
        var codes = Regex.Matches(text, @"COBOL\d{4}").Select(m => m.Value).Distinct().Order().ToList();
        if (!ok && codes.Count == 0) codes.Add("FAIL-WITHOUT-A-CODE:" + text.Split('\n')[0].Trim());
        return codes.Count > 0 ? string.Join(",", codes) : "OK " + stdout.Trim();
    }

    internal static string Program(string id, string ws) =>
        $"""
         IDENTIFICATION DIVISION.
         PROGRAM-ID. {id}.
         DATA DIVISION.
         WORKING-STORAGE SECTION.
         {ws}
         PROCEDURE DIVISION.
             DISPLAY "LEN=" FUNCTION BYTE-LENGTH(A).
             STOP RUN.
         """;

    /// <summary>One usage-clause spelling, compared written-on-the-leaf against written-on-the-group over every
    /// picture in <see cref="Pictures"/>. The ONE comparison both theories run — the §2023:13.18.60.4 GR1 equivalence
    /// is a single rule, and a second copy of the walk would be a second place for it to be wrong.</summary>
    internal static void AssertGr1Equivalence(string word, string phrase)
    {
        string clause = phrase.Length == 0 ? word : word + " " + phrase;
        string tag = Regex.Replace(clause, "[^A-Z0-9]", "");
        foreach (string pic in Pictures)
        {
            // Unique PROGRAM-IDs per cell — .NET serves a stale same-named assembly otherwise.
            string cell = tag + Regex.Replace(pic, "[^A-Z0-9]", "");
            string direct = Program($"UD{cell}", $"01 G.\n    05 A {pic} USAGE {clause}.");
            string inherited = Program($"UI{cell}", $"01 G USAGE {clause}.\n    05 A {pic}.");
            string dv = Verdict(direct), iv = Verdict(inherited);
            string label = $"{clause} / {(pic.Length == 0 ? "(no picture)" : pic)}";

            Assert.Equal($"{label} → {dv}", $"{label} → {iv}");

            // ⛔ THE THIRD SPELLING (kb/Work PB3682): the same group written in a TYPE DECLARATION, which is "as though
            // … coded in place" (§2023:13.18.57.4 GR1). A subject typed by it is the same item (same verdict, same width), and
            // the declaration answers for itself whether or not anything references it — the usage walk used to run over
            // the storage roots only, so every refusal above was silent for an unreferenced declaration.
            string typed = Program($"UT{cell}", $"01 TG TYPEDEF USAGE {clause}.\n    05 A {pic}.\n01 V TYPE TG.");
            Assert.Equal($"{label} → {dv}", $"{label} → {Verdict(typed)}");
            string declared = ProgramNoReference($"UX{cell}", $"01 TG TYPEDEF USAGE {clause}.\n    05 A {pic}.");
            Assert.Equal($"{label} → {Outcome(dv)}", $"{label} → {Outcome(Verdict(declared))}");
        }
    }

    /// <summary>The verdict a program with NO reference to the item can share with one that has it: the refusal's codes,
    /// or just "OK" (the width is only printed by the program that names the item).</summary>
    internal static string Outcome(string verdict) => verdict.StartsWith("OK") ? "OK" : verdict;

    internal static string ProgramNoReference(string id, string ws) =>
        $"""
         IDENTIFICATION DIVISION.
         PROGRAM-ID. {id}.
         DATA DIVISION.
         WORKING-STORAGE SECTION.
         {ws}
         PROCEDURE DIVISION.
             DISPLAY "X".
             STOP RUN.
         """;
}

/// <summary>The §2023:13.18.60.4 GR1 equivalence over every <see cref="Usage"/> member (kb/Work PB495); its own class so
/// that it runs beside the phrase equivalence and the other witnesses (kb/Work PB4325).</summary>
public sealed class UsageInheritanceUsageDriftTests
{
    [Theory]
    [MemberData(nameof(UsageInheritanceEquivalence.AllUsages), MemberType = typeof(UsageInheritanceEquivalence))]
    public void InheritedUsage_IsTheSameItemAsAWrittenOne(Usage usage) =>
        UsageInheritanceEquivalence.AssertGr1Equivalence(UsageFamilies.UsageWord(usage), "");
}

/// <summary>The §2023:13.18.60.4 GR1 equivalence over the USAGE clause's optional phrases (kb/Work PB570); its own class so
/// that it runs beside the usage equivalence and the other witnesses (kb/Work PB4325).</summary>
public sealed class UsageInheritancePhraseDriftTests
{
    /// <summary>The SAME equivalence over the USAGE clause's optional PHRASES (<see cref="UsageInheritanceEquivalence.UsageClausePhrases"/>).
    /// A phrase is part of the clause §2023:13.18.60.4 GR1 applies, so `01 G USAGE u p. 05 A ⟨pic⟩.` describes the
    /// same item as `01 G. 05 A ⟨pic⟩ USAGE u p.` — including the SR31 rejection when the picture carries 'S'
    /// and the phrase is WITH NO SIGN. Before kb/Work PB570 the second spelling was the only one adjudicated at
    /// all: the first lost both its syntax rule and its width, in silence.</summary>
    [Theory]
    [MemberData(nameof(UsageInheritanceEquivalence.AllUsagePhrases), MemberType = typeof(UsageInheritanceEquivalence))]
    public void InheritedUsagePhrase_IsTheSameItemAsAWrittenOne(string word, string phrase) =>
        UsageInheritanceEquivalence.AssertGr1Equivalence(word, phrase);
}
