// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE DRIFT GUARD ON <see cref="FileControlKeyRules"/>'S TABLE (kb/Work PB699).
/// <para>The table is the compiler's whole statement of what the FILE CONTROL ENTRY's key clauses require
/// (ISO/IEC 1989:2023 §2023:12.4.5.1 · §2023:12.4.5.2 SR10 · §2023:12.4.5.6.3 · §2023:12.4.5.12.3 · §2023:12.4.5.13.3). CLAUDE.md rule 1
/// names the failure mode it is exposed to: a clause number is INHERITED rather than re-derived, and
/// <c>cite.py --check</c> on the number alone passes because the quoted sentence really is somewhere in the
/// standard. This guard re-derives EVERY row from <c>specs/ISO_COBOL_2023.md</c> on every run — the clause region, and
/// where the row names a printed ordinal, that ordinal's own sentence — so the row cannot carry a number the
/// standard does not agree with, and a transcription repair flows through instead of going stale.</para>
/// <para>It also closes the loop rule 5 asks for: adding the next key syntax rule must be adding a ROW, not
/// writing a new <c>if</c> somewhere else. <see cref="EveryScreenedRuleInTheInventory_IsARowInTheTable"/>
/// asserts the traceability inventory and the table name the same set of rules, so a rule screened here without a
/// row (or a row claimed there without an implementation) is red.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class FileControlKeyRuleDriftTests
{
    // ⛔ THE SPEC READER IS SHARED, NOT COPIED (kb/Work PB721). These three operations — normalize, take a
    // clause's own region, index its printed ordinals — are what EVERY rule-table drift guard in this repository
    // needs, and the second such table (RecordClauseRuleDriftTests) was the moment to extract rather than to
    // paste. The implementation is tests/_shared/SpecClauseText.cs; these forwarders keep the assertions below
    // reading as they did. The local names stay because they are this file's vocabulary, not a second mechanism.
    private static string Norm(string s) => SpecClauseText.Norm(s);

    private static string[] ClauseRegion(string[] lines, string clause) =>
        SpecClauseText.ClauseRegion(lines, clause);

    private static Dictionary<int, string> NumberedRules(string[] region) =>
        SpecClauseText.NumberedRules(region);

    private static string[] SpecLines() => SpecClauseText.Lines();

    // ── The guard itself ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>⛔ THE SCANNER IS PROVEN TO BE ABLE TO FAIL BEFORE ANY ROW IS TRUSTED (a green check that never
    /// looked at anything is not evidence). §2023:12.4.5.13.3 has exactly three printed syntax rules; the region is
    /// bounded by the NEXT heading, so a sentence from the neighbouring clause must NOT be found in it.</summary>
    [Fact]
    public void TheClauseScanner_FindsTheRulesAndRejectsAForeignSentence()
    {
        var lines = SpecLines();
        var rules = NumberedRules(ClauseRegion(lines, "12.4.5.13.3"));
        Assert.Equal(3, rules.Count);
        Assert.Contains("shall not be subject to any OCCURS clauses", rules[1]);

        // §2023:12.4.5.12.3 SR1's sentence names data-name-2 as well; §2023:12.4.5.13.3 SR1 does not. A region that
        // silently swallowed its neighbours would find it here.
        string foreign = Norm("Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses");
        Assert.DoesNotContain(ClauseRegion(lines, "12.4.5.13.3"), l => Norm(l).Contains(foreign));
        // …and it IS in the clause that really states it, so the check is not vacuous.
        Assert.Contains(ClauseRegion(lines, "12.4.5.12.3"), l => Norm(l).Contains(foreign));
    }

    /// <summary>Every row's RULE TEXT is inside the clause the row cites — the mechanical
    /// <c>cite.py --check</c> guarantee, applied to the table itself rather than to a comment about it.</summary>
    [Fact]
    public void EveryRow_QuotesTextThatIsInsideTheClauseItCites()
    {
        var lines = SpecLines();
        Assert.True(FileControlKeyRules.Rules.Length >= 16,
            $"only {FileControlKeyRules.Rules.Length} rows — the table lost rules; fix the table, do not lower the floor.");
        foreach (var rule in FileControlKeyRules.Rules)
        {
            string needle = Norm(rule.RuleText);
            Assert.True(ClauseRegion(lines, rule.Clause).Any(l => Norm(l).Contains(needle)),
                $"§{rule.Clause} does not contain \"{rule.RuleText}\" — the row's clause number is wrong or the text drifted.");
        }
    }

    /// <summary>⛔ THE REQUIRED MEMBERS OF EVERY GENERAL FORMAT ARE RE-DERIVED FROM THE FOUR PRINTED DIAGRAMS ON
    /// EVERY RUN (kb/Work PB4236). §2023:12.4.5.1's figure notes say no choice indicators appear and every stacked group
    /// is a plain brace or a plain bracket, so a clause whose line opens with NO bracket is a required member of the
    /// format. The old guard asserted one clause (Format 1's RECORD KEY) and so could not see that ASSIGN, printed
    /// unbracketed in all four, was screened by nothing. This one reads the diagrams: for each format, EVERY line
    /// that opens with a letter (the SELECT line aside) must be exactly one <see cref="FileControlKeyRules.RequiredClauses"/>
    /// row's face, and each row must open a line in exactly the formats it says it is printed in — so the next
    /// unbracketed clause a later edition prints turns this red until it is a row.
    /// <para>Asserted on the RAW transcription lines, because the general row check normalizes punctuation away and a
    /// diagram is nothing but punctuation. The contrast is in the same figures: FILE STATUS and ALTERNATE RECORD KEY
    /// are optional and open with a bracket, so a figure that had lost its brackets would fail here too.</para>
    /// <para>⚠ If this ever fails, RENDER THE PDF PAGE (<c>scripts/render-spec-page.py</c>) before changing the
    /// table — the OCR'd diagrams were systematically lossy toward falsely-restrictive syntax (CLAUDE.md rule 1).</para></summary>
    [Fact]
    public void EveryFormat_PrintsExactlyTheRequiredClausesOfTheTableUnbracketed()
    {
        var printed = PrintedFormats();
        Assert.Equal(4, printed.Count);
        var rows = FileControlKeyRules.RequiredClauses;
        Assert.Contains(rows, r => r.Face == "ASSIGN" && r.Printed == (FileFormats.Format1 | FileFormats.Format2 | FileFormats.Format3 | FileFormats.Format4));
        foreach (var (format, block) in printed)
        {
            // A line the diagram opens with no bracket, box-drawing character or brace: the clause starts in column
            // zero of its own line (Formats 2 to 4) or after the margin the outer Format 1 box leaves.
            var opening = block.Split('\n').Select(l => l.Trim()).Where(l => l.Length > 0 && char.IsLetter(l[0])).ToList();
            Assert.Single(opening, l => l.StartsWith("SELECT", StringComparison.Ordinal));
            foreach (var line in opening.Where(l => !l.StartsWith("SELECT", StringComparison.Ordinal)))
                Assert.True(rows.Count(r => line.StartsWith(r.Face, StringComparison.Ordinal)) == 1,
                    $"Format {(int)Math.Log2((int)format) + 1} opens a line \"{line}\" with no bracket, so it is a required member, "
                    + "and the RequiredClauses table has not exactly one row for it — add the row, or re-render the page.");
            foreach (var row in rows)
                Assert.True(row.Printed.HasFlag(format) == opening.Any(l => l.StartsWith(row.Face, StringComparison.Ordinal)),
                    $"'{row.Face}': the table says Format {(int)Math.Log2((int)format) + 1} "
                    + $"{(row.Printed.HasFlag(format) ? "prints" : "does not print")} it unbracketed, the printed diagram "
                    + $"{(opening.Any(l => l.StartsWith(row.Face, StringComparison.Ordinal)) ? "does" : "does not")}.");
        }
        // The contrast, in the same figures: an OPTIONAL clause is written inside a bracket.
        var format1 = ClauseRegion(SpecLines(), "12.4.5.1");
        Assert.Contains(format1, l => l.TrimStart().StartsWith("[ FILE <u>STATUS</u> IS", StringComparison.Ordinal));
        Assert.Contains(format1, l => l.Contains("<u>ALTERNATE</u> <u>RECORD</u> KEY IS", StringComparison.Ordinal)
                                      && l.TrimStart().StartsWith('│'));
    }

    /// <summary>Where a row names a printed ORDINAL (its inventory rule-id carries one), the text it quotes is
    /// that rule's own sentence — not merely somewhere in the clause. This is the half a clause-only check misses:
    /// "a real clause can answer a different question".</summary>
    [Fact]
    public void EveryRow_QuotesTheOrdinalItNames()
    {
        var lines = SpecLines();
        int checkedRows = 0;
        foreach (var rule in FileControlKeyRules.Rules)
        {
            var m = Regex.Match(rule.RuleId, @"^SR-(?<clause>[0-9.]+)-(?<n>\d+)$");
            Assert.True(m.Success, $"rule-id '{rule.RuleId}' is not the inventory's SR-<clause>-<n> shape.");
            Assert.Equal(rule.Clause, m.Groups["clause"].Value);
            var numbered = NumberedRules(ClauseRegion(lines, rule.Clause));
            int n = int.Parse(m.Groups["n"].Value);
            Assert.True(numbered.ContainsKey(n), $"§{rule.Clause} has no printed syntax rule {n}.");
            Assert.Contains(Norm(rule.RuleText), Norm(numbered[n]));
            checkedRows++;
        }
        Assert.True(checkedRows >= 15, $"only {checkedRows} rows carry an ordinal — the guard is measuring almost nothing.");
    }

    /// <summary>⛔ THE "READ THE WHOLE PRINTED RULE" CLAMP (kb/Work PB742 / PB743). Three of this table's rules
    /// state TWO obligations in one numbered sentence, and in each case the compiler once screened one arm and
    /// shipped the other: §2023:12.4.5.2 SR8 and SR9 each add "The associated file description entry shall not be a
    /// sort-merge file description entry" to their format sentence, and §2023:12.4.5.12.3 SR2 / §2023:12.4.5.6.3 SR2 each
    /// join a CATEGORY to a LOCATION with the word "within". This test re-derives the split FROM THE SPEC — it
    /// finds the sentence boundary in the printed rule itself — and asserts the table carries a row quoting each
    /// side. A rule that grows a third obligation makes it fail rather than silently shipping two thirds.
    /// <para>§2023:12.4.5.2 SR11 (kb/Work PB773) is the fourth member. SR13 prints the same two-sentence shape and is
    /// deliberately NOT in this list: its first sentence ("Format 4 shall be specified only for a sort-merge
    /// file") cannot be broken by any entry, because Format 4 is a SUBSET of Format 3 — an entry with only SELECT,
    /// ASSIGN and SEQUENTIAL is a legal Format 3 entry for an FD — so the one row SR13 has (the SD's entry shall
    /// be Format 4) quotes its second sentence alone. <see cref="EveryEntryClause_IsCarriedByExactlyTheFormatsThatPrintIt"/>
    /// pins the subset relation, which is what makes that statement checkable rather than asserted.</para></summary>
    [Theory]
    [InlineData("12.4.5.2", 8)]
    [InlineData("12.4.5.2", 9)]
    [InlineData("12.4.5.2", 11)]
    [InlineData("12.4.5.12.3", 2)]
    [InlineData("12.4.5.6.3", 2)]
    public void ARuleWithTwoObligations_HasARowForEachArm(string clause, int ordinal)
    {
        string printed = NumberedRules(ClauseRegion(SpecLines(), clause))[ordinal];
        // The two arms as the STANDARD prints them: SR8/SR9 use a sentence break, both SR2s the word "within".
        var arms = printed.Contains(". The associated file description entry", StringComparison.Ordinal)
            ? printed.Split(". The associated", 2, StringSplitOptions.None) is [var head, var tail]
                ? new[] { head, "The associated" + tail }
                : throw new InvalidOperationException("unreachable")
            : printed.Split(" within ", 2, StringSplitOptions.None) is [var cat, var loc]
                ? new[] { cat, "within " + loc }
                : throw new InvalidOperationException(
                    $"§{clause} rule {ordinal} no longer reads as two arms — re-derive the split before trusting the rows.");
        Assert.Equal(2, arms.Length);

        string id = $"SR-{clause}-{ordinal}";
        var rows = FileControlKeyRules.Rules.Where(r => r.RuleId == id).ToList();
        Assert.True(rows.Count >= 2, $"{id} states two obligations but only {rows.Count} row(s) quote it.");
        foreach (string arm in arms)
            Assert.True(rows.Any(r => Norm(arm).Contains(Norm(r.RuleText))),
                $"no row of {id} quotes the arm \"{arm.Trim()}\" — one obligation of the rule has no screen.");
    }

    /// <summary>A row screened on a SORT-MERGE file quotes the sentence that speaks about one, and cites the only
    /// clause that states it. §2023:12.4.5.2 SR8/SR9/SR11/SR13 are the whole of that set: no key clause's own rules
    /// mention a sort-merge file description entry, and a row that reached an SD without one would be a rule fired
    /// on a file it was never written about.</summary>
    [Fact]
    public void EverySortMergeRow_QuotesTheSortMergeSentenceOfSection12452()
    {
        var rows = FileControlKeyRules.Rules.Where(r => r.ScreenedOn.HasFlag(FileKinds.SortMerge)).ToList();
        Assert.NotEmpty(rows);
        foreach (var r in rows)
        {
            Assert.Equal("12.4.5.2", r.Clause);
            Assert.Contains("sort merge file description entry", Norm(r.RuleText));
            Assert.Equal(FileKeyRole.Entry, r.Role);
        }
        // …and the complement: no OTHER row is screened on a sort-merge entry, which is what makes the deleted
        // `if (file.IsSortMerge) return;` unnecessary rather than merely absent.
        Assert.All(FileControlKeyRules.Rules.Where(r => r.Role != FileKeyRole.Entry),
            r => Assert.False(r.ScreenedOn.HasFlag(FileKinds.SortMerge)));
    }

    /// <summary>What each <see cref="FileControlKeyRules.EntryClauses"/> row looks like IN A PRINTED DIAGRAM, with
    /// the diagram's markup stripped. This is the ORACLE the table is checked against, written independently of
    /// the table: a row that carries a clause in a format whose diagram does not print it — or omits one it does —
    /// is red, so the set of formats per clause cannot drift from §2023:12.4.5.1.</summary>
    private static readonly (string Face, Regex Printed)[] DiagramOracle =
    [
        ("ORGANIZATION IS INDEXED", new(@"\bINDEXED\b")),
        ("a RECORD KEY clause", new(@"(?<!ALTERNATE )RECORD KEY IS")),
        ("an ALTERNATE RECORD KEY clause", new(@"ALTERNATE RECORD KEY IS")),
        ("a COLLATING SEQUENCE clause", new(@"collating-sequence-clause")),
        ("ORGANIZATION IS RELATIVE", new(@"ORGANIZATION IS \] +RELATIVE")),
        ("a RELATIVE KEY clause", new(@"RELATIVE KEY IS")),
        ("ORGANIZATION IS LINE SEQUENTIAL", new(@"\bLINE\b")),
        ("a RECORD DELIMITER clause", new(@"RECORD DELIMITER IS")),
        // PADDING CHARACTER is no 2023 diagram's (2014 deleted it); its row is checked against the 1985 and 2002 diagrams below.
        (PaddingFace, new(@"PADDING CHARACTER IS")),
        // `[ ORGANIZATION IS ] … SEQUENTIAL` on ONE line: Format 4 prints it bare, Format 3 inside the LINE/RECORD brace.
        ("ORGANIZATION IS SEQUENTIAL", new(@"ORGANIZATION IS \][^\n]*SEQUENTIAL")),
        ("ACCESS MODE IS SEQUENTIAL", new(@"ACCESS MODE IS")),          // every format that prints ACCESS prints SEQUENTIAL
        ("ACCESS MODE IS RANDOM or DYNAMIC", new(@"\bRANDOM\b")),
        ("a FILE STATUS clause", new(@"FILE STATUS IS")),
        ("a LOCK MODE clause", new(@"LOCK MODE IS")),
        ("a LOCK MODE clause with WITH LOCK ON MULTIPLE RECORDS", new(@"\bMULTIPLE\b")),
        ("a RESERVE clause", new(@"RESERVE integer-1")),
        ("a SHARING clause", new(@"SHARING WITH")),
    ];

    /// <summary>The four general formats' diagrams as printed text, keyed by format number, markup stripped.</summary>
    private static Dictionary<FileFormats, string> PrintedFormats()
    {
        var region = ClauseRegion(SpecLines(), "12.4.5.1");
        var blocks = new Dictionary<FileFormats, string>();
        FileFormats? current = null;
        bool inPre = false;
        var text = new System.Text.StringBuilder();
        void Flush()
        {
            if (current is { } c) blocks[c] = Regex.Replace(text.ToString(), "</?u>", "");
            text.Clear();
        }
        foreach (var line in region)
        {
            var m = Regex.Match(line, @"^Format (?<n>[1-4]) \(");
            if (m.Success)
            {
                Flush();
                current = (FileFormats)(1 << (int.Parse(m.Groups["n"].Value) - 1));
                inPre = false;
            }
            else if (line.StartsWith("<pre", StringComparison.Ordinal)) inPre = true;
            else if (line.StartsWith("</pre>", StringComparison.Ordinal)) inPre = false;
            else if (inPre) text.Append(line).Append('\n');
        }
        Flush();
        return blocks;
    }

    /// <summary>⛔ THE FORMAT-MEMBERSHIP TABLE IS RE-DERIVED FROM THE FOUR PRINTED DIAGRAMS ON EVERY RUN (kb/Work
    /// PB773). <see cref="FileControlKeyRules.EntryClauses"/> says which §2023:12.4.5.1 formats print each clause
    /// that is not in all four, and SR8, SR9, SR11 and SR13 are decided by it; this test reads the diagrams and
    /// asserts, per clause and per format, that the table agrees. It also states the SUBSET relation the SR13
    /// design rests on — Format 4 prints nothing that Format 3 does not — and that SELECT/ASSIGN, the clauses in no
    /// row, really are in all four.</summary>
    [Fact]
    public void EveryEntryClause_IsCarriedByExactlyTheFormatsThatPrintIt()
    {
        var printed = PrintedFormats();
        Assert.Equal(4, printed.Count);
        Assert.All(printed.Values, b => Assert.Contains("SELECT", b));
        Assert.All(printed.Values, b => Assert.Contains("ASSIGN", b));   // the clause in every format is in no row

        var catalog = FileControlKeyRules.EntryClauses;
        Assert.Equal(DiagramOracle.Select(o => o.Face).Order(), catalog.Select(c => c.Face).Order());
        foreach (var (face, regex) in DiagramOracle.Where(o => o.Face != PaddingFace))
        {
            var row = catalog.Single(c => c.Face == face);
            foreach (var (format, block) in printed)
                Assert.True(row.Carried.HasFlag(format) == regex.IsMatch(block),
                    $"'{face}': the table says Format {(int)Math.Log2((int)format) + 1} "
                    + $"{(row.Carried.HasFlag(format) ? "prints" : "does not print")} it, the printed diagram "
                    + $"{(regex.IsMatch(block) ? "does" : "does not")} — fix the row, or re-render the page.");
        }
        // The subset fact: no clause is carried by Format 4 without Format 3.
        Assert.All(catalog.Where(c => c.Carried.HasFlag(FileFormats.Format4)),
            c => Assert.True(c.Carried.HasFlag(FileFormats.Format3), c.Face));
    }

    private const string PaddingFace = "a PADDING CHARACTER clause";

    /// <summary>⛔ THE PADDING CHARACTER ROW IS RE-DERIVED FROM THE 1985 AND 2002 DIAGRAMS (kb/Work PB5565), the two editions that
    /// print it: only the sequential entry carries it, in the 1985 "General Format for File Control Entry" (the SEQUENTIAL FILE
    /// block, not the RELATIVE, INDEXED or SORT OR MERGE block) and in §2002:12.3.4.1 Format 3 (not Formats 1, 2 or 4). The
    /// 2023 text prints it in none (the oracle above skips it), and the table's one row says Format 3 alone.</summary>
    [Fact]
    public void PaddingClause_IsCarriedBySequentialFormatAlone()
    {
        var row = FileControlKeyRules.EntryClauses.Single(c => c.Face == PaddingFace);
        Assert.Equal(FileFormats.Format3, row.Carried);
        Assert.DoesNotContain("PADDING", string.Join(' ', PrintedFormats().Values));

        var l85 = File.ReadAllLines(TestRepo.Specs("ANSI_COBOL_1985.md"));
        string[] labels = ["<u>SEQUENTIAL FILE</u>:", "<u>RELATIVE FILE</u>:", "<u>INDEXED FILE</u>:", "<u>SORT OR MERGE FILE</u>:",
            "<u>REPORT</u> <u>FILE</u>:"];
        var at = new int[labels.Length];
        int from = 0;
        for (int k = 0; k < labels.Length; k++)
        {
            at[k] = Array.FindIndex(l85, from, l => l.Contains(labels[k], StringComparison.Ordinal));
            Assert.True(at[k] >= from, $"the 1985 general format for the file control entry has no '{labels[k]}' block");
            from = at[k] + 1;
        }
        for (int k = 0; k < 4; k++)
        {
            bool prints = l85.Skip(at[k]).Take(at[k + 1] - at[k]).Any(l => l.Contains("CHARACTER IS", StringComparison.Ordinal));
            Assert.Equal(k == 0, prints);
        }

        var l02 = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2002.md"));
        int region = Array.FindIndex(l02, l => l.Trim() == "###### 12.3.4.1 General format");
        Assert.True(region >= 0);
        var edges = new int[5];
        for (int f = 0; f < 4; f++)
        {
            edges[f] = Array.FindIndex(l02, region, l => l.TrimStart().StartsWith($"Format {f + 1} (", StringComparison.Ordinal));
            Assert.True(edges[f] >= 0, $"2002 Format {f + 1}");
        }
        edges[4] = Array.FindIndex(l02, edges[3], l => l.StartsWith("######", StringComparison.Ordinal));
        Assert.True(edges[4] > edges[3]);
        for (int f = 0; f < 4; f++)
        {
            bool prints = l02.Skip(edges[f]).Take(edges[f + 1] - edges[f]).Any(l => l.Contains("CHARACTER IS", StringComparison.Ordinal));
            Assert.Equal(f == 2, prints);   // Format 3 is the sequential entry
        }
    }

    /// <summary>The message a row ships names the row's OWN citation. A row whose sentence and whose printed §
    /// disagree is exactly the defect this file exists for, and the message is what a user reads.</summary>
    [Fact]
    public void EveryRow_ShipsAMessageThatNamesItsOwnCitation()
    {
        var file = new FileModel { CobolName = "F", SelectName = "F", AssignTarget = "F" };
        // ⛔ THE OPERAND CARRIES A REAL ITEM. It used to be null, so every row that RENDERS the operand's
        // description — the category arms of both SR2s name what the key IS — was rendered down its absent-item
        // branch and the test proved nothing about the message a program actually reads (kb/Work PB743).
        var item = new DataItem { Level = 5, CobolName = "K", ClrName = "K" };
        foreach (var rule in FileControlKeyRules.Rules)
        {
            // An ALTERNATE RECORD KEY operand carries a SUPPRESS WHEN literal-1 too, so the §2023:12.4.5.6.3 SR7 rows
            // render the operand they actually describe (kb/Work PB1072).
            var op = new FileKeyOperand(rule.Role, "KEY", "K", item, default, EditionInfo.Of(2023),
                SuppressWhen: new SuppressWhenOperand("ALL 'AB'", SuppressWhenForm.AllLiteral,
                    WiseOwl.Cobol.Frontend.Common.LiteralClass.Alphanumeric, "AB", null));
            string message = rule.Message(file, op);
            Assert.Contains(rule.Citation, message);
            // …and as the second data-name-2 of a SOURCE phrase (kb/Work PB1099), the operand shape every rule stated
            // of "data-name-1 and data-name-2" now also renders.
            var source = new RecordKeySource
            {
                Name = "RK",
                Operands = [new KeySourceOperand { Operand = new WrittenDataName("K0"), Item = item },
                            new KeySourceOperand { Operand = new WrittenDataName("K"), Item = item }],
            };
            string sourced = rule.Message(file, op with { Source = source, SourceIndex = 1 });
            Assert.Contains(rule.Citation, sourced);
        }
    }

    /// <summary>⛔ THE INVARIANT THAT MAKES <see cref="FileControlKeyRule.ScreenedOn"/> LOAD-BEARING, and the one
    /// a scalar column could not state. A row is screened either on EXACTLY the kind whose §2023:12.4.5.1 format
    /// carries its clause — a rule stated INSIDE the format — or on a set DISJOINT from it, which is what
    /// §2023:12.4.5.2 SR8/SR9 are: rules about a clause written where its format does not apply. A PARTIAL overlap
    /// would be a rule the standard does not state, and only §2023:12.4.5.2 can hold the disjoint half, because it is
    /// the only clause whose syntax rules are about which format an entry may be written in.</summary>
    [Fact]
    public void EveryRow_IsScreenedEitherOnItsOwnFormatOrDisjointFromIt()
    {
        foreach (var rule in FileControlKeyRules.Rules)
        {
            if (rule.Role is FileKeyRole.Entry)
            {
                // An entry rule speaks either about an SD (the "shall not be a sort-merge file description
                // entry" sentence SR8, SR9 and SR11 close with, and SR13) or — SR11's FIRST sentence — about the
                // files its format is not for. Format 3's own kinds are the sequential ones, and the screened set
                // must stay clear of them: a row over a sequential file would be a rule about the format it allows.
                if (rule.ScreenedOn == FileKinds.SortMerge) continue;
                Assert.Equal("12.4.5.2", rule.Clause);
                Assert.NotEqual(FileKinds.None, rule.ScreenedOn);
                Assert.Equal(FileKinds.None, rule.ScreenedOn & (FileKinds.SortMerge | FileKinds.Sequential | FileKinds.LineSequential));
                continue;
            }
            var own = rule.Role is FileKeyRole.RelativeKey ? FileKinds.Relative : FileKinds.Indexed;
            if (rule.ScreenedOn == own) continue;
            Assert.Equal(FileKinds.None, rule.ScreenedOn & own);
            Assert.Equal("12.4.5.2", rule.Clause);
        }
    }

    /// <summary>⛔ THE 1985 ROWS ARE RE-DERIVED FROM <c>specs/ANSI_COBOL_1985.md</c> (kb/Work PB5445), as the 2023 rows are
    /// from the 2023 text: each row's quoted sentence is the NUMBERED syntax rule its id names, inside the "Syntax Rules"
    /// subsection its clause names (<c>2.7.3</c> of <c>IX.2.7.3</c>), and the message ships its own citation. The sentence is
    /// also absent from the 2023 text, so a 1985 row cannot be a 2023 rule leaked down an edition. (The 1985 subsection
    /// numbers repeat across chapters, so the check is that SOME such subsection holds the rule, and the sentence itself is
    /// what names the clause's subject.)</summary>
    [Fact]
    public void Every1985Row_QuotesItsOwnNumberedRuleOfTheClauseItCites()
    {
        var lines = File.ReadAllLines(TestRepo.Specs("ANSI_COBOL_1985.md"));
        static string Bare(string l) => l.Replace("║", "").Trim();
        string text2023 = Norm(string.Join(' ', SpecLines()));
        Assert.NotEmpty(FileControlKeyRules.Rules1985);
        foreach (var rule in FileControlKeyRules.Rules1985)
        {
            // A row on a GENERAL FORMAT (kb/Work PB4950: the 1985 entry of each organization prints the clauses it takes, and no numbered
            // rule says so): its quoted words are inside the clause's "General Format" subsection, not under a numbered rule.
            if (Regex.Match(rule.RuleId, @"^1985-FMT-(?<clause>[IVX]+\.[0-9.]+)-[A-Z-]+$") is { Success: true } fmt)
            {
                Assert.Equal(rule.Clause, fmt.Groups["clause"].Value);
                string heading = rule.Clause[(rule.Clause.IndexOf('.') + 1)..] + " General Format";
                bool inFormat = false;
                for (int i = 0; i < lines.Length && !inFormat; i++)
                {
                    if (Bare(lines[i]).TrimStart('#', ' ') != heading) continue;
                    var region = new List<string>();
                    for (int j = i + 1; j < lines.Length && !Bare(lines[j]).StartsWith('#'); j++) region.Add(lines[j]);
                    inFormat = Norm(Regex.Replace(string.Join(' ', region), "</?u>", "")).Contains(Norm(rule.RuleText));   // the figure underlines its key words
                }
                Assert.True(inFormat, $"§1985:{rule.Clause} has no general format containing \"{rule.RuleText}\".");
                var fmtFile = new FileModel { CobolName = "F", SelectName = "F", AssignTarget = "F" };
                var fmtItem = new DataItem { Level = 5, CobolName = "K", ClrName = "K" };
                Assert.Contains(rule.Citation, rule.Message(fmtFile, new FileKeyOperand(rule.Role, "KEY", "K", fmtItem, default, EditionInfo.Of(85))));
                continue;
            }
            var m = Regex.Match(rule.RuleId, @"^1985-SR-(?<clause>[IVX]+\.[0-9.]+)-(?<n>\d+)$");
            Assert.True(m.Success, $"rule-id '{rule.RuleId}' is not the 1985 inventory's 1985-SR-<clause>-<n> (or 1985-FMT-<clause>-<key>) shape.");
            Assert.Equal(rule.Clause, m.Groups["clause"].Value);
            // Every 1985 subclause title is a markdown heading (e.g. "###### 4.3.8.2.3 Syntax Rules"); the leading marks are trimmed to compare the title text.
            string subsection = rule.Clause[(rule.Clause.IndexOf('.') + 1)..] + " Syntax Rules";
            string numbered = $"({m.Groups["n"].Value}) ";
            bool found = false;
            for (int i = 0; i < lines.Length && !found; i++)
            {
                if (Bare(lines[i]).TrimStart('#', ' ') != subsection) continue;
                for (int j = i + 1; j < lines.Length && !Bare(lines[j]).StartsWith('#'); j++)
                    if (Bare(lines[j]).StartsWith(numbered, StringComparison.Ordinal) && Norm(lines[j]).Contains(Norm(rule.RuleText)))
                        found = true;
            }
            Assert.True(found, $"§1985:{rule.Clause} has no numbered syntax rule {m.Groups["n"].Value} containing \"{rule.RuleText}\".");
            Assert.DoesNotContain(Norm(rule.RuleText), text2023);
            var file = new FileModel { CobolName = "F", SelectName = "F", AssignTarget = "F" };
            var item = new DataItem { Level = 5, CobolName = "K", ClrName = "K" };
            Assert.Contains(rule.Citation, rule.Message(file, new FileKeyOperand(rule.Role, "KEY", "K", item, default, EditionInfo.Of(85))));
        }
    }

    /// <summary>⛔ THE 2002 ROWS ARE RE-DERIVED FROM <c>specs/ISO_COBOL_2002.md</c> (kb/Work PB5445, review R1-1): each row's
    /// quoted sentence is the NUMBERED syntax rule its id names, inside the "Syntax rules" subsection of the clause it cites, and
    /// the message ships both its own citation and the general rule (§2002:13.16.36.3 GR8) that makes a group holding an
    /// OCCURS DEPENDING ON table a variable-length data item.</summary>
    [Fact]
    public void Every2002Row_QuotesItsOwnNumberedRuleOfTheClauseItCites()
    {
        var lines = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2002.md"));
        Assert.NotEmpty(FileControlKeyRules.Rules2002);
        foreach (var rule in FileControlKeyRules.Rules2002)
        {
            var m = Regex.Match(rule.RuleId, @"^2002-SR-(?<clause>[0-9.]+)-(?<n>\d+)$");
            Assert.True(m.Success, $"rule-id '{rule.RuleId}' is not the 2002 inventory's 2002-SR-<clause>-<n> shape.");
            Assert.Equal(rule.Clause, m.Groups["clause"].Value);
            Assert.Equal($"§2002:{rule.Clause} SR{m.Groups["n"].Value}", rule.Citation);
            int at = Array.FindIndex(lines, l => l.Trim() == $"###### {rule.Clause} Syntax rules");
            Assert.True(at >= 0, $"§2002:{rule.Clause} has no Syntax rules subsection.");
            string numbered = m.Groups["n"].Value + "\\) ";
            bool found = false;
            for (int j = at + 1; j < lines.Length && !lines[j].StartsWith('#'); j++)
                if (lines[j].StartsWith(numbered, StringComparison.Ordinal) && Norm(lines[j]).Contains(Norm(rule.RuleText)))
                    found = true;
            Assert.True(found, $"§2002:{rule.Clause} has no numbered syntax rule {m.Groups["n"].Value} containing \"{rule.RuleText}\".");
            var file = new FileModel { CobolName = "F", SelectName = "F", AssignTarget = "F" };
            var item = new DataItem { Level = 5, CobolName = "K", ClrName = "K" };
            string message = rule.Message(file, new FileKeyOperand(rule.Role, "KEY", "K", item, default, EditionInfo.Of(2002)));
            Assert.Contains(rule.Citation, message);
            Assert.Contains("§2002:13.16.36.3 GR8", message);
        }
    }

    /// <summary>⛔ THE 2014 ROWS ARE RE-DERIVED FROM <c>specs/ISO_COBOL_2014.md</c> (kb/Work PB6072): each row quotes a numbered syntax
    /// rule inside the "Syntax rules" subsection of the clause it cites, replaces a 2023 row whose file kind, role, precondition and
    /// predicate it takes as its own, and ships its citation in the message. The 2014 text carries no "subject to any OCCURS
    /// clauses" ban in the key clauses (each says "shall not be subscripted"), which is why the rows are the table-element rule.</summary>
    [Fact]
    public void Every2014Row_QuotesItsOwnNumberedRuleOfTheClauseItCites_AndRestatesA2023Row()
    {
        var lines = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2014.md"));
        Assert.NotEmpty(FileControlKeyRules.Rules2014);
        foreach (var rule in FileControlKeyRules.Rules2014)
        {
            var m = Regex.Match(rule.RuleId, @"^2014-SR-(?<clause>[0-9.]+)-(?<n>\d+)$");
            Assert.True(m.Success, $"rule-id '{rule.RuleId}' is not the 2014 inventory's 2014-SR-<clause>-<n> shape.");
            Assert.Equal(rule.Clause, m.Groups["clause"].Value);
            Assert.Equal($"ISO §2014:{rule.Clause} SR{m.Groups["n"].Value}", rule.Citation);
            int at = Array.FindIndex(lines, l => l.Trim() == $"###### {rule.Clause} Syntax rules");
            Assert.True(at >= 0, $"§2014:{rule.Clause} has no Syntax rules subsection.");
            string numbered = m.Groups["n"].Value + "\\) ";
            bool found = false;
            for (int j = at + 1; j < lines.Length && !lines[j].StartsWith('#'); j++)
                if (lines[j].StartsWith(numbered, StringComparison.Ordinal) && Norm(lines[j]).Contains(Norm(rule.RuleText)))
                    found = true;
            Assert.True(found, $"§2014:{rule.Clause} has no numbered syntax rule {m.Groups["n"].Value} containing \"{rule.RuleText}\".");
            var from2023 = Assert.Single(FileControlKeyRules.Rules, r => r.RuleId == rule.Supersedes);
            Assert.Equal(from2023.ScreenedOn, rule.ScreenedOn);
            Assert.Equal(from2023.Role, rule.Role);
            Assert.Same(from2023.Violated, rule.Violated);
            var file = new FileModel { CobolName = "F", SelectName = "F", AssignTarget = "F" };
            var item = new DataItem { Level = 5, CobolName = "K", ClrName = "K" };
            Assert.Contains(rule.Citation, rule.Message(file, new FileKeyOperand(rule.Role, "KEY", "K", item, default, EditionInfo.Of(2014))));
        }
    }

    /// <summary>The 2023 rows the COBOL-2002 text does not print, each with the 2002 clause whose syntax rules lack it (kb/Work PB5602):
    /// the oracle <see cref="TheRowsAbsentAt2002_AreTheOccursBans_AndTheCobol2002ClauseCarriesNoSuchRule"/> reads the 2002 text with.</summary>
    private static readonly Dictionary<string, string> Absent2002 = new(StringComparer.Ordinal)
    {
        ["SR-12.4.5.12.3-1"] = "12.3.4.12.2",
        ["SR-12.4.5.6.3-1"] = "12.3.4.5.2",
        ["SR-12.4.5.13.3-1"] = "12.3.4.13.2",
    };

    /// <summary>⛔ THE 2023 OCCURS BANS COBOL-2002 DOES NOT HAVE (kb/Work PB5602): the 2023 rows that are neither in force at 2002 nor
    /// restated by a 2002 row are exactly <see cref="Absent2002"/>'s, and the 2002 syntax rules of the clause each names carry neither
    /// its sentence nor any "subject to any OCCURS" ban — the 2002 clause says only that the operand "may be qualified", and §2002:5.1.3
    /// makes a data-name-n operand one "including qualification and subscription if needed". If the 2002 text ever printed the ban, this
    /// fails and the row's window must hold 2002.</summary>
    [Fact]
    public void TheRowsAbsentAt2002_AreTheOccursBans_AndTheCobol2002ClauseCarriesNoSuchRule()
    {
        var lines = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2002.md"));
        var held = FileControlKeyRules.RulesFor(EditionInfo.Of(2002));
        var absent = FileControlKeyRules.Rules.Where(r => !held.Contains(r) && !held.Any(n => n.Replaces(r))).Select(r => r.RuleId);
        Assert.Equal(Absent2002.Keys.Order(StringComparer.Ordinal), absent.Distinct().Order(StringComparer.Ordinal));
        foreach (var (ruleId, clause2002) in Absent2002)
        {
            var row = Assert.Single(FileControlKeyRules.Rules, r => r.RuleId == ruleId);
            Assert.Contains("subject to any OCCURS clauses", row.RuleText);
            int at = Array.FindIndex(lines, l => l.Trim() == $"###### {clause2002} Syntax rules");
            Assert.True(at >= 0, $"§2002:{clause2002} has no Syntax rules subsection.");
            var rules = new List<string>();
            for (int j = at + 1; j < lines.Length && !lines[j].StartsWith('#'); j++) rules.Add(lines[j]);
            string text = Norm(string.Join(' ', rules));
            Assert.DoesNotContain("subject to any OCCURS", text, StringComparison.Ordinal);
            Assert.DoesNotContain(Norm(row.RuleText), text, StringComparison.Ordinal);
            Assert.Contains("may be qualified", text, StringComparison.Ordinal);
        }
    }

    /// <summary>⛔ THE WINDOWS AND THE RESTATEMENTS AGREE AT EVERY EDITION (kb/Work PB6474). <see cref="FileControlKeyRules.RulesFor"/> is a
    /// filter by <see cref="FileControlKeyRule.Window"/> less the rows a held row replaces, so two hand-set facts meet in it and this
    /// holds them to each other: (1) a lower edition's own rows are in force at that edition alone, and at 2023 the rows in force are the
    /// 2023 table exactly; (2) no row in force is one a row in force restates, so a program is never told one obligation twice; and
    /// (3) a 2023 row out of force at an edition is answered there: restated by a held row under its diagnostic, or one of the rows the
    /// 2002 text does not print (<see cref="Absent2002"/>), or, below 2002, a sort-merge row the 1985 SELECT-and-ASSIGN-only rule
    /// answers; and (4) where that 1985 rule is in force, no other row screens a sort-merge entry. A window set one edition too high
    /// fails (3); a restatement whose window misses its edition fails (1); one whose 2023 row stays in force beside it fails (2); a
    /// 2002+ sort-merge row windowed down to 1985 fails (4).</summary>
    [Fact]
    public void AtEveryEdition_TheRowsInForceAreWindowedAndEachAbsentRuleIsAnswered()
    {
        var lower = new (int Year, IEnumerable<FileControlKeyRule> Rows)[]
        {
            (85, FileControlKeyRules.Rules1985), (2002, FileControlKeyRules.Rules2002), (2014, FileControlKeyRules.Rules2014),
        };
        foreach (int year in EditionInfo.All.ToArray())
        {
            var held = FileControlKeyRules.RulesFor(EditionInfo.Of(year));
            foreach (var (own, rows) in lower)
                Assert.All(rows, r => Assert.Equal(own == year, held.Contains(r)));
            Assert.DoesNotContain(held, r => held.Any(n => n.Replaces(r)));
            // (4) where the entry of a sort-merge file may write nothing after ASSIGN, that one rule is all a sort-merge entry hears.
            if (held.Any(n => n.Role == FileKeyRole.ClauseBeyondAssign))
                Assert.DoesNotContain(held, r => r.Role != FileKeyRole.ClauseBeyondAssign && r.ScreenedOn.HasFlag(FileKinds.SortMerge));
            foreach (var r in FileControlKeyRules.Rules.Where(r => !held.Contains(r)))
                Assert.True(held.Any(n => n.Replaces(r))
                        || (year == 2002 && Absent2002.ContainsKey(r.RuleId))
                        || (year == 85 && r.ScreenedOn == FileKinds.SortMerge
                            && held.Any(n => n.Role == FileKeyRole.ClauseBeyondAssign && n.ScreenedOn == FileKinds.SortMerge)),
                    $"{r.RuleId} ({r.RuleText}) is out of force at {year} and no row of that edition restates it.");
        }
        Assert.Equal(FileControlKeyRules.Rules.ToArray(), FileControlKeyRules.RulesFor(EditionInfo.Of(2023)).ToArray());
    }

    /// <summary>⛔ PROVE THE SET ARITHMETIC CAN FAIL before the rows are trusted: <see cref="FileKinds"/>'s
    /// members shall be the one-hot bits <c>FileControlKeyRules.KindOf</c> computes from a
    /// <see cref="FileOrganization"/>, or a row's set would silently miss the kind it names. Every organization
    /// is checked, and the complement sets the SR8/SR9 rows use are checked to EXCLUDE their own format — the
    /// half a "does it contain the right ones" assertion would pass without.</summary>
    [Fact]
    public void TheKindSet_IsOneHotOverEveryOrganizationAndTheComplementsExcludeTheirOwn()
    {
        foreach (FileOrganization org in Enum.GetValues<FileOrganization>())
        {
            var kind = (FileKinds)(1 << (int)org);
            Assert.True(Enum.IsDefined(kind), $"FileKinds has no member for ORGANIZATION {org}.");
            Assert.True(FileKinds.AnyOrganization.HasFlag(kind));
            Assert.False(FileKinds.SortMerge.HasFlag(kind));
        }
        Assert.False((FileKinds.AnyOrganization & ~FileKinds.Indexed).HasFlag(FileKinds.Indexed));
        Assert.True((FileKinds.AnyOrganization & ~FileKinds.Indexed).HasFlag(FileKinds.Sequential));
        Assert.True((FileKinds.AnyOrganization & ~FileKinds.Indexed).HasFlag(FileKinds.LineSequential));
        Assert.False((FileKinds.AnyOrganization & ~FileKinds.Relative).HasFlag(FileKinds.Relative));
        Assert.True((FileKinds.AnyOrganization & ~FileKinds.Relative).HasFlag(FileKinds.Indexed));
    }

}
