// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Text;
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ AN EDITION GATE KEYED ON A BOUND NODE'S SHAPE IS SILENTLY UN-GATED ON EVERY PATH THAT BAILS OUT BEFORE THE
/// NODE IS BUILT. <c>VersionConformancePass</c> is TWO arms — a parse-tree arm that fires on the
/// construct's RECOGNITION and a bound-tree arm that fires on a RESOLVED fact — and the arm a gate lives in is
/// the whole question: a recognition gate cannot be dropped by any binder, while a bound-arm gate is dropped by
/// every <c>BoundUnsupported</c> / <c>BoundNop</c> return that precedes its node. Five gates were on the wrong
/// arm, and the compiler measured this way at <c>--std 85</c> before the correction:
/// <list type="bullet">
/// <item><c>START NOSUCHF FIRST</c> → COBOL1639 alone. No edition named.</item>
/// <item><c>START SDF FIRST</c> (an SD) → COBOL1692 alone.</item>
/// <item><c>START IXF KEY = NOSUCHK WITH LENGTH 3</c> → COBOL1639 alone.</item>
/// <item><c>READ NOSUCHF PREVIOUS ADVANCING ON LOCK</c> → COBOL1639 alone; TWO 2002 phrases dropped.</item>
/// <item><c>INVOKE NOSUCHO "M1"</c> → COBOL0823 alone.</item>
/// </list>
/// Each of those five keyed on a bound member (<c>Mode</c>, <c>Length</c>, <c>Kind</c>, <c>AdvancingOnLock</c>,
/// the node type) that the binder assigns from a PARSE fact and nothing else — so the bound-tree home bought no
/// precision and cost the diagnostic. A per-edition compiler that accepts at COBOL-85 a construct it rejects at
/// COBOL-85 one undeclared name away is not four compilers; it is one with a hole.
/// <para>The test takes every gated construct's own <c>constructs/</c> program, breaks every PROCEDURE-DIVISION
/// reference to a declared name so the bind must bail, and requires the edition diagnostic to survive. The exempt
/// rows are the ones adjudicated onto the bound arm (<c>BoundArmResolvedFact</c>), whose gate legitimately depends
/// on a fact the broken program does not supply.</para>
/// </summary>
public sealed class EditionGateArmDriftTests
{
    // ── The adjudicated bound-arm set ─────────────────────────────────────────────────────────────────────────
    // Every construct id the BOUND arm Checks, with the resolved fact that keeps it there. An id here is a claim
    // that no parse rule identifies the construct — adding one is an adjudication, not a formality, and the
    // theory below excludes the row, since a broken program cannot supply the resolved fact its gate reads.
    // No entry exists for Invoke2002, ReadPrevious2002, RecordLockPhrase2002, StartFirstLast2002 or
    // StartWithLength2002: none of them has an answer to fill in.
    private static readonly Dictionary<string, string> BoundArmResolvedFact = new(StringComparer.Ordinal)
    {
        ["SetObjectReference2002"] =
            "the Format-5 RE-ROUTE: `SET a TO b` reaches SetObjectReferenceBinder as an object-reference SET only when both "
            + "operands RESOLVE to PicCategory.ObjectReference — setToStatement is the one shape every SET … TO "
            + "format shares, NULL sender included (kb/Work PB4231), so no parse rule names Format 5 (ISO §2023:14.9.39 Format 5)",
        ["SetFunctionPointer2014"] =
            "the Format-8 RE-ROUTE, the SetObjectReference2002 shape over the other carrier: `SET fp1 TO fp2` "
            + "and `SET fp TO NULL` parse as setToStatement, the shape every SET … TO format shares, and only the "
            + "operands' RESOLVED PicCategory.FunctionPointer selects §2023:14.9.39.2 Format 8 — the printed format "
            + "is `SET { identifier-12 } … TO identifier-13` and has no keyword a parse rule could recognize",
        ["SetProgramPointer2002"] =
            "the Format-9 RE-ROUTE, and the one the Format-8 entry above is modelled on: `SET pp1 TO pp2` "
            + "and `SET pp TO NULL` parse as setToStatement, the shape every SET … TO format shares, and only the "
            + "operands' RESOLVED PicCategory.ProgramPointer selects §2023:14.9.39.2 Format 9 — the printed format "
            + "is `SET { identifier-7 } … TO identifier-8` and has no keyword a parse rule could recognize. "
            + "The two SENDER spellings that DO carry keywords (the ISO §2023:8.4.3.13 ADDRESS OF PROGRAM rule and "
            + "the Micro Focus / IBM TO ENTRY extension) bind to the same node and take the SAME id from this "
            + "one arm rather than a second, parse-arm gate — the Format-8 precedent exactly (kb/Work PB549)",
        ["MergeInSortMergeProcRemoved2023"] =
            "§2023:14.9.24.3 SR1 (kb/Work PB5951's lead sweep; listing step pb5947's review lead R1-2): a MERGE is the removed "
            + "construct only \"in an output procedure of another MERGE statement\" or an input or output procedure of a file SORT, "
            + "which the MERGE's own tokens never say: only the RESOLVED procedure ranges of every SORT and MERGE of the program "
            + "(ProcedureRangeRules.GateSortMergeProcedures' prohibited ranges over the bound paragraphs) place its paragraph inside one. The report "
            + "had been made by hand beside the registry; it now takes the registry's verdict and flag, which made the gate visible",
        ["CallUsingGroupAnyLevel2002"] =
            "ISO/IEC 1989:2002 Annex F.2 item 10 (kb/Work PB4305): a CALL USING operand is the 85 restriction's subject "
            + "only when the item it RESOLVES to is a group whose level-number is not 01 or 77 — `CALL \"P\" USING H` "
            + "prints the same tokens for an elementary item, a level-01 record and a level-05 group",
        ["InitializeVariableOccurrence2002"] =
            "§1985:VI.6.17.3 SR4 (kb/Work PB5088): the restriction is about the DESCRIPTION of the item identifier-1 RESOLVES "
            + "to and of its subordinates (an OCCURS DEPENDING ON among them), which `INITIALIZE G` does not spell — the same "
            + "tokens name a fixed group, so only the resolved BoundInitialize.Written place carries the fact",
        ["PointerArithmetic2002"] =
            "SET x UP/DOWN BY n is ONE printed shape for TWO constructs — the version-invariant index form "
            + "(§2023:14.9.39 Format 2, index-arithmetic) and the 2002 pointer form (Format 10). Only the operand's resolved USAGE "
            + "separates them, so recognition would gate every SET of an index",
        ["SetDynLengthSize2023"] =
            "the bare `SET item TO n` re-routes to BoundSetSize only when the target resolves to a DYNAMIC LENGTH "
            + "item (§2023:14.9.39 Format 16); the explicit SIZE OF spelling and the re-routed one share one node and "
            + "must share one gate",
        // The USAGE / PICTURE-category family (Step 14g.1): one gate per RESOLVED DataItem, keyed on
        // (OwnUsage, Pic.Category, Pic.Usage). A parse-arm home cannot work for any of them — a group header
        // sheds its PICTURE, TYPE / SAME AS / TYPEDEF copy a usage in from another entry entirely, and the
        // recovered category of an unimplemented skeleton erases the written keyword.
        ["NationalData2002"] = UsageFact("PIC N / USAGE NATIONAL"),
        ["BooleanData2002"] = UsageFact("PIC 1 / USAGE BIT"),
        ["UsagePointer2002"] = UsageFact("USAGE POINTER"),
        ["UsageProgramPointer2002"] = UsageFact("USAGE PROGRAM-POINTER"),
        ["UsageFunctionPointer2014"] = UsageFact("USAGE FUNCTION-POINTER"),
        ["UsageObjectReference2002"] = UsageFact("USAGE OBJECT REFERENCE"),
        ["UsageMessageTag2023"] = UsageFact("USAGE MESSAGE-TAG"),
        ["UsageBinaryCharFamily2002"] = UsageFact("USAGE BINARY-CHAR/-SHORT/-LONG/-DOUBLE"),
        ["UsageFloatShort2002"] = UsageFact("USAGE FLOAT-SHORT"),
        ["UsageFloatLong2002"] = UsageFact("USAGE FLOAT-LONG"),
        ["UsageFloatExtended2002"] = UsageFact("USAGE FLOAT-EXTENDED"),
        ["UsageFloatBinary322014"] = UsageFact("USAGE FLOAT-BINARY-32"),
        ["UsageFloatBinary642014"] = UsageFact("USAGE FLOAT-BINARY-64"),
        // (The MOVE figurative-constant category rows, ISO §2023:14.9.25.3 SR5, are NOT here: they are
        // read by FigurativeAssociation.GateSr5, ONE body for the written MOVE, INITIALIZE REPLACING and a BY CONTENT
        // argument, none of which this pass alone reaches.)
        ["PicExternalFloat2002"] =
            "PicInfo.IsFloatEdited — the external-floating-point PICTURE is identified by the ANALYSED character "
            + "string (the E and its exponent), not by any token the parse tree distinguishes from an ordinary "
            + "picture-string (Step 14g.5)",
        ["NationalEdited2002"] =
            "PicInfo's { Category: National, EditMask: not null } — the twin of PicExternalFloat2002 above, "
            + "and out of the same PicInfo.ConstructId member: national-edited is a shape of the ANALYSED "
            + "picture string (ISO §2023:13.18.40.4 GR10 — at least one symbol 'N' AND at least one instance of "
            + "character-1 or of B / 0 / '/'), which no token of the parse tree distinguishes from a plain "
            + "PIC N; and USAGE NATIONAL reaches the same category through TYPE / SAME AS / TYPEDEF as "
            + "readily as through its own written clause (kb/Work PB492 — until it, this gate rode "
            + "PicInfo.SkeletonGate because the analyzer RECOVERED the category to Alphanumeric and no "
            + "category key could see it)",
        ["ReportSourceExpression2002"] =
            "the BOUND category of a function-identifier or method invocation written as the whole SOURCE operand "
            + "(IntrinsicResultType.OperandCategory over FieldReferenceSource.Value, GateReportSourceFunctions; kb/Work "
            + "PB5240): such an operand is identifier-1, and it is the 2002 function operand only when its result is "
            + "numeric (§1985:IV.4.3.8.3.3 SR4) — MAX takes its arguments' category and a user function its RETURNING "
            + "item's, which no parse token says",
    };

    private static string UsageFact(string spelling) =>
        $"the RESOLVED DataItem's (OwnUsage, Pic.Category, Pic.Usage) — {spelling} reaches an item through TYPE / "
        + "SAME AS / TYPEDEF as readily as through its own written clause, and a group header sheds its PICTURE, "
        + "so the written keyword is not where the construct lives";

    /// <summary>An introduction gate whose construct sits in the PROCEDURE DIVISION, paired with the highest
    /// edition that must still reject it, for every catalogue row whose program can be broken at all. Rows whose
    /// gate is adjudicated bound-arm are EXCLUDED rather than asserted-and-skipped: their gate legitimately
    /// depends on a resolved fact the broken program does not supply, and a theory row that asserts nothing
    /// is a green that measured nothing.</summary>
    public static IEnumerable<object[]> BreakableGatedRows()
    {
        foreach (var c in VersionMatrixCatalogue.Active)
        {
            if (c.IntroducedIn <= 85 || (c.ExpectDiagnosticBelow is null && c.ExpectDiagnostic is null)) continue;
            if (IsAdjudicatedBoundArm(c.Id)) continue;
            if (BreakOperands(c.Source) is null) continue;
            int below = EditionHarness.Editions.Where(v => v < c.IntroducedIn).Max();
            yield return [c.Id, below];
        }
    }

    /// <summary>⛔ THE GATE MUST SURVIVE THE BIND. Every gated construct's own catalogue program, with every
    /// PROCEDURE-DIVISION reference to a declared name broken so the binder cannot resolve it, still names its
    /// edition at the edition below its introduction — because that is the difference between four per-edition
    /// compilers and one compiler with a hole. The exempt rows are the bound-arm ones whose gate depends on a
    /// resolved fact the broken program genuinely does not supply.</summary>
    [Theory]
    [MemberData(nameof(BreakableGatedRows))]
    public void GatedConstruct_NamesItsEdition_EvenWhenItsOperandsDoNotResolve(string constructId, int edition)
    {
        var c = VersionMatrixCatalogue.ById[constructId];
        string mutant = BreakOperands(c.Source)!;

        var (ok, diagnostics) = EditionHarness.Compile(mutant, edition, format: c.SourceFormat);
        Assert.False(ok, $"[{constructId}] every name it references is undefined and it compiled at COBOL-{edition}");

        string code = VersionMatrixCatalogue.ExpectedRejection(c, edition)!;
        Assert.True(diagnostics.Any(d => d.Contains(code, StringComparison.Ordinal)),
            $"[{constructId}] is a COBOL-{c.IntroducedIn} introduction and its own catalogue program named "
            + $"{code} at COBOL-{edition} — but with its operands broken so the bind bails, the edition went "
            + $"unnamed. That is a per-edition hole, not a diagnostic-quality nicety: the SAME construct is "
            + $"gated one resolvable name away (kb/Work PB353).\n{string.Join("\n", diagnostics)}"
            + $"\n--- source ---\n{mutant}");
    }

    /// <summary>Whether a catalogue row's gate is adjudicated onto the BOUND arm — the construct is identified by a
    /// RESOLVED fact, so a broken program stops carrying it. Read from <see cref="BoundArmResolvedFact"/> through the
    /// kebab→Pascal spelling <c>scripts/gen-constructs.ps1</c> uses.</summary>
    private static bool IsAdjudicatedBoundArm(string constructId) =>
        BoundArmResolvedFact.ContainsKey(string.Concat(constructId.Split('-')
            .Select(s => s.Length == 0 ? s : char.ToUpperInvariant(s[0]) + s[1..])));

    // ── The mutation ──────────────────────────────────────────────────────────────────────────────────────────

    private const string BreakSuffix = "Z9";
    private static readonly Regex SelectName =
        new(@"\bSELECT\s+(?:OPTIONAL\s+)?([A-Za-z][A-Za-z0-9-]*)", RegexOptions.IgnoreCase);
    private static readonly Regex LevelName =
        new(@"(?m)^\s*(?:0?[1-9]|[1-4][0-9]|66|77|88)\s+([A-Za-z][A-Za-z0-9-]*)");

    /// <summary>Rename every PROCEDURE-DIVISION reference to a name the ENVIRONMENT/DATA divisions declare, so
    /// the binder must bail on it, leaving the declarations and every keyword untouched — the parse tree keeps
    /// its exact SHAPE, which is the point: a recognition gate reads the shape and a bound-arm gate reads what
    /// the shape resolves to. Returns null when the program has no procedure division or no such reference (a
    /// data-division construct, an OO class), which is a SKIP and not a pass.</summary>
    internal static string? BreakOperands(string source)
    {
        int pd = source.IndexOf("PROCEDURE DIVISION", StringComparison.OrdinalIgnoreCase);
        if (pd < 0) return null;
        string head = source[..pd], body = source[pd..];

        var names = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        foreach (Match m in SelectName.Matches(head)) names.Add(m.Groups[1].Value);
        foreach (Match m in LevelName.Matches(head))
        {
            string n = m.Groups[1].Value;
            if (!n.Equals("FILLER", StringComparison.OrdinalIgnoreCase)) names.Add(n);
        }
        // §2023:8.3.2.1 caps a COBOL word; a rename that would breach the cap would draw a WORD-LENGTH error instead
        // of the undefined-name one this mutation is for, so those names are left alone.
        names.RemoveWhere(n => n.Length + BreakSuffix.Length > 31);
        if (names.Count == 0) return null;

        var pattern = new Regex(@"(?<![A-Za-z0-9-])(" + string.Join("|", names.Select(Regex.Escape))
            + @")(?![A-Za-z0-9-])", RegexOptions.IgnoreCase);

        bool changed = false;
        var sb = new StringBuilder(head);
        foreach (string line in body.Split('\n'))
        {
            string trimmed = line.TrimStart();
            // Comment lines carry no references; a fixed-form indicator '*' or the free-form '*>' both start one.
            if (trimmed.StartsWith("*", StringComparison.Ordinal))
            {
                sb.Append(line).Append('\n');
                continue;
            }
            // Rewrite only OUTSIDE literals — a name inside a quoted literal is character data, and renaming it
            // would change what the program PRINTS rather than what it references.
            var outLine = new StringBuilder();
            int i = 0;
            while (i < line.Length)
            {
                char q = line[i];
                if (q is '"' or '\'')
                {
                    int close = line.IndexOf(q, i + 1);
                    if (close < 0) { outLine.Append(line[i..]); i = line.Length; break; }
                    outLine.Append(line[i..(close + 1)]);
                    i = close + 1;
                    continue;
                }
                int next = line.IndexOfAny(['"', '\''], i);
                string chunk = next < 0 ? line[i..] : line[i..next];
                string rewritten = pattern.Replace(chunk, m => m.Groups[1].Value + BreakSuffix);
                if (rewritten != chunk) changed = true;
                outLine.Append(rewritten);
                i = next < 0 ? line.Length : next;
            }
            sb.Append(outLine).Append('\n');
        }

        // The trailing '\n' Split/Append round-trip adds one newline for a source that did not end in one.
        string result = sb.ToString();
        if (!source.EndsWith('\n') && result.EndsWith('\n')) result = result[..^1];
        return changed ? result : null;
    }
}
