// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

using Core = CobolParserCore;

/// <summary>The rules about a sort-merge file (an SD entry): RELEASE and RETURN name one, and no other input-output statement names
/// one or an item of its record (§2023:13.4.6.3).</summary>
internal sealed class SortMergeRules(EditionContext edition, SymbolTable symbols)
{
    /// <summary>ISO §2023:14.9.32.3 SR1's SECOND half — "…in a SORT-MERGE file description entry". The first half
    /// ("shall be the name of a logical record", and its no-reference-modification corollary) is
    /// <see cref="FileOperandResolution.ResolveRecordName"/>'s, shared with WRITE and REWRITE; this is the part RELEASE alone has,
    /// and it is asked only of a reference that already IS a logical record — so <paramref name="file"/> is
    /// never null; the "this name is not a record of any file description entry" arm lives in the
    /// one place that can also say WHICH record the operand was subordinate to. The check is made at compile
    /// time, so a path the flow skips still reports it.</summary>
    public bool CheckReleaseRecord(FileModel file, string refText)
    {
        if (file.IsSortMerge) return true;
        edition.Error(DiagnosticCatalog.StatementOperandRule,
            $"RELEASE '{refText}' — record-name-1 shall be the name of a logical record in a sort-merge (SD) "
            + $"file description entry ({edition.Edition.CiteRuleByChain("§2023:14.9.32.3 SR1", y2002: "§2002:14.8.30.2 SR1", y2014: "§2014:14.9.30.2 SR1")}); '{refText}' is a record of '{file.DisplayName}', "
            + "which is described by an FD");
        return false;
    }

    /// <summary>ISO §2023:14.9.34.3 SR1 — "File-name-1 shall be described by a sort-merge file description entry in
    /// the data division." The RETURN twin of <see cref="CheckReleaseRecord"/>. The
    /// "not declared at all" case is NOT this rule and never reaches here: it is
    /// <see cref="FileOperandResolution.ResolveFile"/>'s §2023:8.4.2.1 verdict, and conflating the two told a user whose file simply had
    /// an FD that the name was undefined.</summary>
    public bool CheckReturnFile(FileModel file)
    {
        if (file.IsSortMerge) return true;
        edition.Error(DiagnosticCatalog.StatementOperandRule,
            $"RETURN '{file.DisplayName}' — file-name-1 shall be described by a sort-merge (SD) file description "
            + $"entry in the data division ({edition.Edition.CiteRuleByChain("§2023:14.9.34.3 SR1", y2002: "§2002:14.8.32.2 SR2", y2014: "§2014:14.9.32.2 SR1")}); this file is described by an FD");
        return false;
    }

    /// <summary>§2023:13.4.6.3 SR3/SR4 — a sort-merge (SD) file-name may be referenced ONLY by SORT / MERGE /
    /// RELEASE / RETURN (and a SORT/MERGE USING/GIVING). Every other input-output statement rejects at BIND
    /// time, so no statement (CLOSE / DELETE / DELETE FILE included) runs against an UNREGISTERED connector, where the
    /// fail-open registry would report the SUCCESSFUL '00'. <paramref name="verbRule"/> is the verb's OWN restatement of the rule
    /// where its clause carries one (UNLOCK: §2023:14.9.47.3 SR1, "File-name-1 shall not refer to a sort file or a
    /// merge file."), named beside §2023:13.4.6.3 so the message cites both. Returns the message (for the caller's
    /// BoundUnsupported placeholder), or null for a non-SD file.</summary>
    public string? ScreenSortMergeFile(FileModel file, string verb, string? verbRule = null)
    {
        if (!file.IsSortMerge) return null;
        string msg = $"{verb} may not name the sort-merge file '{file.DisplayName}' — an SD file-name may "
            + "appear only in SORT/MERGE/RELEASE/RETURN ("
            + edition.Edition.CiteRule("§1985:XI.3.2.3 SR3", "§2023:13.4.6.3 SR3/SR4", y2002: "§2002:13.3.5.2 SR3/SR4", y2014: "§2014:13.4.5.2 SR3/SR4")
            + (verbRule is null ? ")" : $"; {verbRule})");
        edition.Error(DiagnosticCatalog.SortMergeFileInIoStatement, msg);
        return msg;
    }

    /// <summary>⛔ THE ONE §2023:13.4.6.3 SR4 SCREEN, ASKED OF EVERY INPUT-OUTPUT STATEMENT'S OWN OPERANDS —
    /// <i>"A record description entry associated with file-name-1 shall not be specified in an
    /// input-output statement other than following the word FROM or the word INTO."</i> The input-output statements
    /// are the edition's own set (<see cref="InputOutputStatementForms"/>): from 2002 the eight statements
    /// §2023:9.1.13.1 names as those whose execution sets the I-O status — CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK
    /// and WRITE — and the statement binder calls this for every statement from its ONE funnel, so a new operand position in
    /// any of them is screened by construction.
    /// <para>It is asked at every operand position, not only the WRITE / REWRITE record-name slot (<see cref="ScreenSortMergeFile"/> on
    /// the record's file); an SD record anywhere else — <c>WRITE IN-REC AFTER ADVANCING SRT-N LINES</c>, a
    /// <c>START … KEY</c>, a RETRY count, a subscript — would compile clean and read a sort record area outside any
    /// sort. The walk covers the statement's whole parse subtree, nested subscripts included, and skips exactly:
    /// the FROM and INTO phrases (SR4's exception), the nested imperative statements (each is a statement of its
    /// own and is screened as one, if it is an input-output statement), and the record-name / file-name operand
    /// itself (whose SD case is SR3's, <see cref="ScreenSortMergeFile"/> — one rule reported once). A record
    /// description entry is the 01 and every entry subordinate to it, so the test is on the reference's record.
    /// </para>
    /// <para>⛔ THE RULE STARTS IN COBOL-2002: §1985:XI.3.2.3 SR3 forbids only that "no input-output
    /// statements may be executed for this sort or merge file" (<see cref="ScreenSortMergeFile"/>); it has no rule on
    /// naming an SD record's items as an operand of ANOTHER file's statement (<c>WRITE OF-REC AFTER ADVANCING SW-N
    /// LINES</c> needs only an integer item, §1985:VII.4.7.3 SR4). So below 2002 this screen asks nothing, and from
    /// 2002 the message cites the edition's own rule (<see cref="SortMergeRecordRuleCite"/>).</para></summary>
    public void ScreenSortMergeRecordReferences(Core.StatementContext s, ReferenceResolver refs)
    {
        if (!edition.Edition.SortMergeRecordIsBarredFromInputOutput) return;
        if (InputOutputStatementForms.Of(s, edition.Edition) is not { } statement) return;
        string verb = statement.Start.Text.ToUpperInvariant();
        Walk(statement);

        void Walk(IParseTree node)
        {
            for (int i = 0; i < node.ChildCount; i++)
                switch (node.GetChild(i))
                {
                    case Core.StatementBlockContext or Core.RecordFromPhraseContext or Core.ReadIntoContext:
                        continue;   // SR4's FROM / INTO exception, and the nested statements screened on their own
                    case Core.DataReferenceContext dref:
                        if (dref.Parent is not (Core.RecordNameContext or Core.OpenFileSpecContext))
                            Screen(dref);
                        Walk(dref);   // a subscript of the operand is specified in the statement too
                        continue;
                    case var child:
                        Walk(child);
                        continue;
                }
        }

        void Screen(Core.DataReferenceContext dref)
        {
            if (refs.NamedItem(dref) is not { } named) return;   // an unresolved name is the resolver's to report
            DataItem root = named.Root;
            if (symbols.Files.FileWhoseRecordIs(root) is not { IsSortMerge: true } sd) return;
            using var _ = edition.At(dref);
            edition.Error(DiagnosticCatalog.SortMergeRecordInIoStatement,
                $"{verb} '{WrittenSource.Of(dref)}' — "
                + (ReferenceEquals(root, named) ? "" : $"'{named.DisplayName}' belongs to ")
                + $"'{root.DisplayName}', a record description entry of the sort-merge file '{sd.DisplayName}', and {SortMergeRecordRuleCite}: \"A record description entry associated "
                + "with file-name-1 shall not be specified in an input-output statement other than following the word "
                + "FROM or the word INTO.\" Move the value to a working-storage item first, or name it in the FROM / "
                + "INTO phrase.");
        }
    }

    /// <summary>The citation of the SR4 text in force at the edition being compiled: the rule is SR4 of §2002:13.3.5.2,
    /// of §2014:13.4.5.2 and of §2023:13.4.6.3, in the same words (each --checked); §1985 has none
    /// (<see cref="ScreenSortMergeRecordReferences"/> asks nothing below 2002).</summary>
    private string SortMergeRecordRuleCite
    {
        get
        {
            const string y2002 = "ISO §2002:13.3.5.2 SR4";
            return edition.Edition.Cite(y2002, "ISO §2023:13.4.6.3 SR4", y2002, "ISO §2014:13.4.5.2 SR4");
        }
    }
}
