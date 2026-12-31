// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;                // ConditionalStatements, Table12StatementNames
using WiseOwl.Cobol.Compiler.Binding.Procedure;      // ProcedureNameShape: the one reader of a procedure-name node
using WiseOwl.Cobol.Editions;               // IDiagnosticSink / EditionDiagnostic / DiagnosticSeverity
using WiseOwl.Cobol.Editions.Diagnostics;   // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore; ConditionalPhrases, ConditionalPhraseAssociation

namespace WiseOwl.Cobol.Compiler.Validation;

using Core = CobolParserCore;

/// <summary>
/// The procedure division's general-format screens that the superset grammar leaves to a named refusal, one
/// parse-tree pass, run pre-bind beside <see cref="IntegerOperandPass"/> for the same reason: each is a pure syntax
/// rule over the raw tree, at every edition (the rules are the same in 1985, 2002, 2014 and 2023), and the grammar
/// admits the superset so the refusal can name the rule instead of answering a bare COBOL0001.
///
/// <list type="number">
/// <item><b>An imperative-statement operand holds only imperative statements</b> (§2023:14.5.1). Every
/// conditional phrase of every statement spells its operand <c>statementBlock</c> (= <c>statement+</c>), so an IF with
/// no END-IF written as a READ's AT END operand, a SEARCH WHEN operand or an EVALUATE WHEN operand would compile. §2023:14.5.1:
/// "An imperative statement specifies an unconditional action to be taken by the runtime element or is a conditional
/// statement that is delimited by its explicit scope terminator", and "Any statement with a conditional phrase that is
/// not terminated by its explicit scope terminator is a conditional statement." The one operand that is not an
/// imperative-statement is IF's statement-1 / statement-2 (§2023:14.9.19.3 SR1: "either one or more imperative statements or
/// a conditional statement optionally preceded by one or more imperative statements"), so a <c>statementBlock</c> is
/// screened unless its parent is the IF statement, a new phrase rule is screened automatically, which a list of
/// phrase rules could never be. The classification is <see cref="ConditionalStatements.IsConditional"/>.</item>
/// <item><b>Format 1 (with sections) and Format 2 (without sections) are distinct</b> (§2023:14.2.1, §2023:14.4.1).
/// The grammar parses <c>(declarativePart | sentence)* (paragraphDefinition+ … | sectionDefinition …)?</c> with a trailing <c>(sectionDefinition | declarativePart)*</c>, the union of the two
/// formats (every paragraph after a section header is that section's, §2023:14.4.2, so a paragraph outside every section is
/// one written before the first section header). Format 1 prints
/// nothing between the procedure division header (or END DECLARATIVES) and the first section header, prints one
/// bracketed DECLARATIVES portion, and §2023:14.4.1 adds "If one paragraph is in a section, all paragraphs shall be in
/// sections", so once a division has a section (a DECLARATIVES portion is made of sections), a sentence or a paragraph
/// outside every section is refused. §2023:14.3 groups the declarative sections "at the beginning of the procedure
/// division", so a DECLARATIVES portion after a sentence, a paragraph or a section is refused by that rule.</item>
/// </list>
/// </summary>
internal sealed class ProcedureFormatPass(IDiagnosticSink sink, EditionInfo edition) : IRuleWalkParticipant
{
    private IDiagnosticSink Sink { get; } = sink;

    /// <summary>The screen of every procedure division in the group's raw parse tree, for the fused pre-bind walk.</summary>
    internal static ProcedureFormatPass For(EditionContext edition) => new(edition, edition.Edition);

    public void Register(FusedRuleWalk.RuleSetBuilder rules)
    {
        // No statement and no procedure division header lives in these divisions; a nested program's or a method's
        // procedure division is a sibling of them, never inside one.
        rules.On<Core.IdentificationDivisionContext>(_ => false);
        rules.On<Core.EnvironmentDivisionContext>(_ => false);
        rules.On<Core.DataDivisionContext>(_ => false);
        rules.On<Core.StatementBlockContext>(OnStatementBlock);
        rules.On<Core.ProcedureDivisionContext>(OnProcedureDivision);
    }

    /// <summary>The procedure division's two body formats, in the edition in force: §2023:14.2.1 prints
    /// the with-sections and the without-sections formats; §1985:IV.6.4.1.4.2 prints the same two as Format 1 and Format 2.</summary>
    private string Formats => edition.Cite("§1985:IV.6.4.1.4.2", "§2023:14.2.1", y2002: "§2002:14.1.1", y2014: "§2014:14.2.1");

    // ── §2023:14.5.1: an imperative-statement operand ───────────────────────────────────────────────────────────

    private bool OnStatementBlock(Core.StatementBlockContext ctx)
    {
        if (ctx.Parent is not Core.IfStatementContext)
            foreach (var s in ctx.statement())
                if (ConditionalStatements.IsConditional(s))
                    ReportConditionalOperand(ctx, s);
        return true;
    }

    private void ReportConditionalOperand(Core.StatementBlockContext block, Core.StatementContext s)
    {
        string name = Table12StatementNames.NameOf(s);
        string owner = OwningStatementName(block);
        string phrase = PhraseWords(block);
        // The inline PERFORM's imperative-statement-1 stands in no phrase: its words are the statement's own verb.
        bool inAPhrase = phrase != owner;
        // §2023:14.5.3.3 decides whose phrase a [NOT] phrase is, and the reader who wrote `… ON SIZE ERROR ADD … NOT ON SIZE
        // ERROR …` meant it for the outer statement: when the inner statement's phrase is one the outer statement's
        // format also prints, the message says which statement the rule gave it to.
        string association = InnerPhraseTheOwnerPrints(block, s) is { } inner
            ? $" The {inner} phrase is this {name} statement's, not the {owner} statement's — "
              + edition.CiteRule(
                  "§1985:IV.6.4.3: \"any optional conditional phrase encountered is considered to be the next phrase of the nearest "
                  + "preceding unterminated statement with which that phrase is permitted to be associated\".",
                  AssociationRule("§2023:14.5.3.3"), AssociationRule("§2002:14.4.2.2"), AssociationRule("§2014:14.5.2.2"))
            : "";
        using var _ = Sink.At(s);
        Sink.Report(new EditionDiagnostic(DiagnosticCatalog.ConditionalStatementAsImperative.Code,
            DiagnosticSeverity.Error, DiagnosticCatalog.ConditionalStatementAsImperative.Id,
            $"{(inAPhrase ? $"{owner} {phrase}" : owner)}: this {name} statement is written without its explicit scope terminator END-{name}, "
            + $"so it is a conditional statement, and {(inAPhrase ? "the operand of this phrase" : $"what {owner} holds here")} is an imperative-statement — "
            + edition.CiteRule(
                $"§1985:IV.6.4.2.1.1 {ConditionalStatementRule1985(name)}: a {name} statement is one of the conditional statements; an "
                + "imperative statement \"specifies an unconditional action to be taken by the object program or is a conditional "
                + "statement that is delimited by its explicit scope terminator\" (§1985:IV.6.4.2.3.1)",
                ConditionalOperandRule("§2023:14.5.1"), ConditionalOperandRule("§2002:14.4"), ConditionalOperandRule("§2014:14.5"))
            + $".{association} Write END-{name} to close it.",
            name, DiagnosticCatalog.ConditionalStatementAsImperative.IsoSection).Under(RelaxedRules.ConditionalAsImperative, edition));
    }

    /// <summary>Whose phrase a conditional phrase is, quoted from <paramref name="clause"/>: §2023:14.5.3.3, §2014:14.5.2.2 or
    /// §2002:14.4.2.2, which print the sentence alike.</summary>
    private static string AssociationRule(string clause) =>
        $"{clause}: \"Any phrase encountered is the next phrase of the most-recently preceding unterminated statement with "
        + "which that phrase may be syntactically associated\".";

    /// <summary>The operand rule as the 2002 and later editions state it, quoted from <paramref name="clause"/>: §2023:14.5.1,
    /// §2014:14.5 or §2002:14.4, which print the sentences alike.</summary>
    private static string ConditionalOperandRule(string clause) =>
        $"{clause}: \"Any statement with a conditional phrase that is not terminated by its explicit scope terminator "
        + "is a conditional statement\"; an imperative statement \"is a conditional statement that is delimited by its "
        + "explicit scope terminator\"";

    /// <summary>The rule of §1985:IV.6.4.2.1.1 that lists the statement <paramref name="name"/> among the conditional statements (its
    /// eight numbered rules group them: 1 EVALUATE, IF, SEARCH, RETURN; 2 READ; 3 WRITE; 4 DELETE, REWRITE, START; 5 the arithmetic
    /// statements; 6 RECEIVE; 7 STRING, UNSTRING; 8 CALL). A statement the list does not hold (one of the later editions') names the
    /// clause alone.</summary>
    private static string ConditionalStatementRule1985(string name) => name switch
    {
        "EVALUATE" or "IF" or "SEARCH" or "RETURN" => "GR1",
        "READ" => "GR2",
        "WRITE" => "GR3",
        "DELETE" or "REWRITE" or "START" => "GR4",
        "ADD" or "COMPUTE" or "DIVIDE" or "MULTIPLY" or "SUBTRACT" => "GR5",
        "RECEIVE" => "GR6",
        "STRING" or "UNSTRING" => "GR7",
        "CALL" => "GR8",
        _ => "",
    };

    /// <summary>The words of the inner statement's first conditional phrase that the owning statement's general formats
    /// also print (so §2023:14.5.3.3, not the writer's layout, decided it is the inner statement's), or null.</summary>
    private static string? InnerPhraseTheOwnerPrints(Core.StatementBlockContext block, Core.StatementContext inner)
    {
        if (block.Parent is not Core.ConditionalPhraseContext { Parent: Core.ConditionalPhrasesContext { Parent: ParserRuleContext ownerRule } }
            || OwnPhrases(inner) is not { } innerPhrases)
            return null;
        return ConditionalPhrases.KindsOf(innerPhrases)
            .Where(k => ConditionalPhraseAssociation.Prints(ownerRule.RuleIndex, k))
            .Select(k => k.Words).FirstOrDefault();
    }

    /// <summary>The statement's own <c>conditionalPhrases</c> (below the <c>statement</c> node, in its verb's rule), never
    /// one of a statement nested in its operands.</summary>
    private static Core.ConditionalPhrasesContext? OwnPhrases(IParseTree node)
    {
        for (int i = 0; i < node.ChildCount; i++)
            switch (node.GetChild(i))
            {
                case Core.ConditionalPhrasesContext phrases: return phrases;
                case Core.StatementBlockContext or ITerminalNode: break;
                case var child when OwnPhrases(child) is { } found: return found;
            }
        return null;
    }

    /// <summary>The Table 12 name of the statement whose phrase holds <paramref name="block"/>.</summary>
    private static string OwningStatementName(Core.StatementBlockContext block)
    {
        for (RuleContext? p = block.Parent; p is not null; p = p.Parent)
            if (p is Core.StatementContext st) return Table12StatementNames.NameOf(st);
        return "the statement";
    }

    /// <summary>The phrase's keywords as written: the terminal tokens immediately before the operand in its rule
    /// (<c>NOT ON SIZE ERROR</c>, <c>AT END</c>, <c>WHEN OTHER</c>), else the rule's first token (an EVALUATE or
    /// SEARCH WHEN operand follows a condition, an inline PERFORM's follows its head).</summary>
    private static string PhraseWords(Core.StatementBlockContext block)
    {
        var parent = (ParserRuleContext)block.Parent;
        var words = new List<string>();
        if (parent is Core.ConditionalPhraseContext phrase)
        {
            // A Table 12 [NOT] phrase: its NOT and its head's keywords, as written (the head is a rule of its own).
            if (phrase.NOT() is { } not) words.Add(not.GetText());
            var head = phrase.conditionalPhraseHead();
            for (int i = 0; i < head.ChildCount; i++) words.Add(head.GetChild(i).GetText());
            return string.Join(' ', words).ToUpperInvariant();
        }
        int at = parent.children.IndexOf(block);
        for (int i = at - 1; i >= 0 && parent.GetChild(i) is ITerminalNode t; i--) words.Insert(0, t.GetText());
        return (words.Count == 0 ? parent.Start.Text : string.Join(' ', words)).ToUpperInvariant();
    }

    // ── §2023:14.2.1 / §2023:14.4.1: Format 1 versus Format 2 ────────────────────────────────────────────────────────

    private bool OnProcedureDivision(Core.ProcedureDivisionContext ctx)
    {
        var declaratives = ctx.declarativePart();
        // §2023:14.3: "Declarative sections shall be grouped at the beginning of the procedure division". A portion written
        // after a sentence, a paragraph or a section is out of place (the ordering rule); one among the
        // leading portions is a second one.
        var leading = new List<Core.DeclarativePartContext>();
        foreach (var portion in declaratives)
        {
            if (!FollowsANondeclarativeUnit(ctx, portion)) { leading.Add(portion); continue; }
            ReportFormat(portion,
                "a DECLARATIVES portion that follows a nondeclarative section, paragraph or sentence — "
                + edition.Cite("§1985:IV.6.4.1.1: \"Declarative sections must be grouped at the beginning of the Procedure Division\"",
                    "§2023:14.3: \"Declarative sections shall be grouped at the beginning of the procedure division\"",
                    y2002: "§2002:14.2: \"Declarative sections shall be grouped at the beginning of the procedure division\"",
                    y2014: "§2014:14.3: \"Declarative sections shall be grouped at the beginning of the procedure division\"")
                + $", so {Formats} Format 1 prints the DECLARATIVES … END DECLARATIVES portion immediately after the procedure division header");
        }
        if (leading.Count > 1)
            ReportFormat(leading[1],
                $"a second DECLARATIVES portion — {Formats} Format 1 prints ONE bracketed DECLARATIVES … END DECLARATIVES "
                + "portion, immediately after the procedure division header");

        bool hasSectionDefinitions = ctx.sectionDefinition().Length > 0;
        if (hasSectionDefinitions || declaratives.Length > 0)
        {
            string why = hasSectionDefinitions
                ? $"the procedure division has sections, so it is {Formats} Format 1 (with-sections)"
                : $"the procedure division has DECLARATIVES, which only {Formats} Format 1 (with-sections) admits";
            var sentences = ctx.sentence();
            if (sentences.Length > 0)
                ReportFormat(sentences[0],
                    $"a sentence outside every section — {why}, which prints nothing between the procedure division "
                    + "header (or END DECLARATIVES) and the first section header", RelaxedRules.ParagraphOutsideSection);
            var paragraphs = ctx.paragraphDefinition();
            if (paragraphs.Length > 0)
                ReportFormat(paragraphs[0],
                    $"paragraph {ProcedureNameShape.Head(paragraphs[0].paragraphName().procedureName()).ToUpperInvariant()} is not in a section"
                    + (paragraphs.Length > 1 ? $" (nor are {paragraphs.Length - 1} more paragraphs after it)" : "")
                    + $" — {why}, and "
                    + edition.Cite("§1985:IV.6.4.1.2: \"If one paragraph is in a section, all paragraphs must be in sections\"",
                        "§2023:14.4.1: \"If one paragraph is in a section, all paragraphs shall be in sections\"",
                        y2002: "§2002:14.3: \"If one paragraph is in a section, all paragraphs shall be in sections\"",
                        y2014: "§2014:14.4: \"If one paragraph is in a section, all paragraphs shall be in sections\""), RelaxedRules.ParagraphOutsideSection);
        }
        return true;
    }

    /// <summary>Does <paramref name="portion"/> stand after a sentence, a paragraph or a section of <paramref name="ctx"/>
    /// (a nondeclarative unit)? The declarative parts the grammar reads first are the division's leading portions.</summary>
    private static bool FollowsANondeclarativeUnit(Core.ProcedureDivisionContext ctx, Core.DeclarativePartContext portion)
    {
        int at = ctx.children.IndexOf(portion);
        for (int i = 0; i < at; i++)
            if (ctx.GetChild(i) is Core.SentenceContext or Core.ParagraphDefinitionContext or Core.SectionDefinitionContext)
                return true;
        return false;
    }

    private void ReportFormat(ParserRuleContext at, string detail, RelaxedRule? relaxed = null)
    {
        using var _ = Sink.At(at);
        Sink.Report(new EditionDiagnostic(DiagnosticCatalog.ProcedureDivisionFormatMixed.Code, DiagnosticSeverity.Error,
            DiagnosticCatalog.ProcedureDivisionFormatMixed.Id,
            $"PROCEDURE DIVISION: {detail}.", "PROCEDURE DIVISION",
            DiagnosticCatalog.ProcedureDivisionFormatMixed.IsoSection).Under(relaxed, edition));
    }
}
