// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>⛔ THE ONE READER OF A <c>procedureName</c> PARSE NODE'S WORDS. The grammar's
/// <c>procedureName</c> is <c>word ((OF | IN) word)?</c> and is shared by the two header slots
/// (<c>paragraphName</c>, <c>sectionName</c>) and every reference (PERFORM, GO TO, ALTER, RESUME AT, the SORT / MERGE
/// procedures). A consumer that asked the node for <c>GetText()</c> read the children GLUED —
/// <c>P1 OF S1</c> as <c>P1OFS1</c> — so a qualified header declared a procedure no source element wrote and a
/// <c>PERFORM P1OFS1</c> ran it. The head word and the qualifier are read here, from the children, and nowhere
/// else; <see cref="ProcedureTableBuilder.HeaderName"/> refuses a qualified header (ISO §2023:14.2.1: the formats write
/// <c>section-name-1 SECTION.</c> and <c>paragraph-name-1.</c>, §2023:14.4.1: only a procedure-name REFERENCE
/// "consists of a paragraph-name (that may be qualified)").</summary>
internal static class ProcedureNameShape
{
    /// <summary>The procedure-name's own word — the paragraph-name or section-name, never the qualifier.</summary>
    public static string Head(Core.ProcedureNameContext pn) => pn.GetChild(0).GetText();

    /// <summary>Whether the node is written <c>word (OF | IN) word</c>.</summary>
    public static bool IsQualified(Core.ProcedureNameContext pn) => pn.ChildCount >= 3;

    /// <summary>The <c>IN / OF section-name</c> qualifier's word, or null for an unqualified name.</summary>
    public static string? Qualifier(Core.ProcedureNameContext pn) => IsQualified(pn) ? pn.GetChild(2).GetText() : null;

    /// <summary>The qualifier as written, <c> OF S1</c> (leading space), or "" — for a message quoting the name.</summary>
    public static string QualifierAsWritten(Core.ProcedureNameContext pn) =>
        IsQualified(pn) ? " " + pn.GetChild(1).GetText() + " " + WordAsWritten(pn.GetChild(2)) : "";

    /// <summary>One word child of a name node AS THE PROGRAMMER WROTE IT (<c>CobolWordRule.WrittenSpelling</c>): a message quotes the
    /// word the program holds, never the lexer's edition spelling of it (kb/Work PB6176).</summary>
    public static string WordAsWritten(Antlr4.Runtime.Tree.IParseTree word) => word switch
    {
        Antlr4.Runtime.ParserRuleContext rule => CobolWordRule.WrittenSpelling(rule, rule.GetText()),
        Antlr4.Runtime.Tree.ITerminalNode token => CobolWordRule.WrittenSpelling(token.Symbol, token.GetText()),
        _ => word.GetText(),
    };

    /// <summary>The whole name as the program wrote it, <c>P1 OF S1</c> — the form every message quotes. The words are
    /// joined by one space; <c>GetText()</c> of the node would glue them (<c>P1OFS1</c>).</summary>
    public static string AsWritten(Core.ProcedureNameContext pn) => WordAsWritten(pn.GetChild(0)) + QualifierAsWritten(pn);
}
