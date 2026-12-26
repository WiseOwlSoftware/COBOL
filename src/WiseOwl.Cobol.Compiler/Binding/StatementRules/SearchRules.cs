// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

using Core = CobolParserCore;

/// <summary>The syntax rules of the SEARCH statement (§2023:14.9.37.3) that both formats share: identifier-1 and the statement's end.
/// Format 2's own rules are <see cref="SearchAllFormat2Rules"/>.</summary>
internal sealed class SearchRules(EditionContext edition)
{
    /// <summary>⛔ THE ONE RESOLUTION AND SCREEN OF SEARCH's <c>identifier-1</c>, ISO §2023:14.9.37.3 SR1–SR3 — the
    /// three ALL-FORMATS rules, which are three predicates over the SAME thing: the reference as written.
    /// Both formats call it, because both print the same operand.
    /// <para>⛔ THE RESOLUTION IS HALF THE FIX AND IT IS THE HALF THAT WAS A WRONG ANSWER. Both binder arms read
    /// <c>dref.cobolWord()</c> — the BASE WORD — and then took <c>candidates.FirstOrDefault(i =&gt; i.IsTable)</c>,
    /// so with two groups each declaring a table <c>E</c>, <c>SEARCH E IN G2</c> searched whichever <c>E</c> was
    /// declared FIRST and quietly produced the wrong answer on legal, unambiguous COBOL; swapping the two
    /// declarations was the whole difference between right and wrong. §2023:8.4.2.2 makes qualification the thing that
    /// establishes uniqueness, and §2023:14.9.37.4 GR1 ("The SEARCH statement automatically varies the first or only
    /// index associated with identifier-1") fixes the expected answer: for a qualified reference, identifier-1 is
    /// the QUALIFIED table. <see cref="ReferenceResolver.ResolveTableOperand"/> is that one resolution.</para>
    /// <para>Staging: every verdict here is a COMPILE-TIME diagnostic (ISO §2023:4.2.2 ¶2), never a
    /// <c>BoundUnsupported</c> run-time loud, which would tell the user WiseOwl COBOL had not implemented
    /// a feature, on a program that still compiled and shipped, and say nothing at all on an unexecuted path.
    /// SR1, SR2's second sentence and SR3 report and let the
    /// bind CONTINUE, so one compile reports every violation it can see; only SR2's first sentence returns null,
    /// because without a table there is nothing left to bind.</para></summary>
    /// <param name="dref">identifier-1 as written.</param>
    /// <param name="verb">"SEARCH" or "SEARCH ALL", for the message.</param>
    /// <param name="refs">The resolver whose §2023:8.4.2.2 matcher settles the qualification.</param>
    /// <returns>The table identifier-1 names with the subscripts it wrote, or null after reporting when the statement cannot bind.</returns>
    public ReferenceResolver.TableOperand? ResolveSearchTable(Core.DataReferenceContext dref, string verb, ReferenceResolver refs)
    {
        using var atOperand = edition.At(dref);
        string written = WrittenSource.Of(dref);
        if (refs.ResolveTableOperand(dref) is not { } operand)
        {
            // A name identifying no item is already reported (COBOL1639 — §2023:8.4.2.1 "In order to use a
            // resource, a statement shall contain a reference that uniquely identifies that resource"). What is
            // left is a reference that identifies a resource with NO data description — a special register — and
            // the rule it violates is SR2's first sentence.
            if (!refs.WasDiagnosed(dref))
                Identifier1(verb, written, "identifier-1 is a special register, which has no data description "
                    + $"entry: {SearchOccursQuote} ({SearchIdentifier1Rule("SR2")})");
            return null;
        }
        var table = operand.Item;

        // SR2, first sentence — the OCCURS clause and its INDEXED phrase. Reported FIRST and alone: SR2's second
        // sentence and SR3 are both about "the level for which the SEARCH is applicable", which a non-table has
        // not got, so screening them against one would name a level that does not exist.
        if (!table.IsTable && edition.NoteCauseReportedAtEntry(table.OccurrencesUndecidedBy)) return null;
        if (!table.IsTable)
        {
            Identifier1(verb, written, $"'{table.DisplayName}' is not a table — {SearchOccursQuote} "
                + $"({SearchIdentifier1Rule("SR2")})");
            return null;
        }
        if (table.IndexNames.Count == 0)
        {
            Identifier1(verb, written, $"the OCCURS clause of '{table.DisplayName}' has no INDEXED phrase — {SearchOccursQuote} "
                + $"({SearchIdentifier1Rule("SR2")}). The search varies the first index associated with identifier-1 "
                + $"({SearchVariesIndexRule}), so a table with no index cannot be searched; add INDEXED BY to the OCCURS clause.");
            return null;
        }

        // SR1 — the reference modifier. Not a shape this backend has not got round to: identifier-1 names a
        // TABLE, and a character slice of one is not a table.
        if (operand.IsReferenceModified)
            Identifier1(verb, written, edition.Edition.Cite("\"identifier-1 must not be subscripted or reference modified\"",
                "\"Identifier-1 shall not be reference-modified\"",
                y2002: SearchNoSubscriptNoRefMod, y2014: SearchNoSubscriptNoRefMod)
                + $" ({SearchIdentifier1Rule("SR1")})");

        // SR2's second sentence — the ONLY written-form rule the subscript count can decide, and it is an UPPER
        // bound: a reference to a table item normally takes one subscript per OCCURS level (§2023:8.4.2.3), SR2
        // removes the SEARCHED level's, so more subscripts than identifier-1 has SUPERORDINATE tables means one
        // of them is at that level.
        //
        // ⛔ THERE IS NO LOWER BOUND, AND SR3 IS NOT ONE. "Identifier-1 may be contained within one or more other
        // tables, for which the subscripting is still required" reads like a demand on identifier-1's own written
        // form, and §2023:14.9.37.4 GR1 says in so many words that it is not: "The subscript that is used to determine
        // the occurrence of each superordinate table to search is specified by the user IN THE WHEN PHRASES.
        // Therefore, each appropriate subscript shall be set to the desired value before the SEARCH statement is
        // executed." The subscripting SR3 keeps required is required THERE — in the WHEN phrases, at run time —
        // not on identifier-1, so SR3 places no screen here at all; a lower bound enforced here REJECTS LEGAL
        // SOURCE. Measured, and this is how the mistake was caught: the CCVS suite writes the bare spelling
        // throughout — NC233A line 516 is `SEARCH ALL GRP2-ENTRY … WHEN SEC (IDX-1, IDX-2) = "(01,01)"` over
        // `02 GRP-ENTRY OCCURS 10 … 03 GRP2-ENTRY OCCURS 10`, the outer occurrence coming from IDX-1 in the WHEN
        // exactly as GR1 describes — and a lower bound failed six NIST programs (NC231A NC232A NC233A NC234A
        // NC237A NC238A) outright. Both spellings are legal: bare, and with the superordinate subscripts written
        // (which SR2 permits, banning only the searched level's). The second is a COBOL-2023 permission (§2002:14.8.34.2 SR1
        // and §2014:14.9.34.2 SR1 ban every subscript on identifier-1), gated on RECOGNITION by the parse arm of
        // VersionConformancePass (construct search-identifier-1-enclosing-subscript-2023), so this count
        // is the 2023 rule at every edition.
        // ⛔ THE ARITY WALK IS WRITTEN ONCE, IN DataItem (the drift test
        // SubscriptAdmissionDriftTests.TheSr3ArityWalk_IsWrittenExactlyOnce fails if a second copy appears).
        // SubscriptArity counts identifier-1 ITSELF plus every table ancestor, and the !IsTable arm above
        // has already returned, so the SUPERORDINATE count is exactly one less.
        int superordinate = table.SubscriptArity - 1;
        if (operand.SubscriptCount > superordinate)
        {
            Identifier1(verb, written, $"identifier-1 carries {operand.SubscriptCount} subscript"
                + $"{(operand.SubscriptCount == 1 ? "" : "s")} and '{table.DisplayName}' has "
                + (superordinate == 0 ? "no enclosing table"
                    : superordinate == 1 ? "1 enclosing table" : $"{superordinate} enclosing tables")
                + " — " + edition.Edition.Cite("\"identifier-1 must not be subscripted or reference modified\"",
                    "\"identifier-1 shall not be subscripted at the level for which the SEARCH is applicable\"",
                    y2002: SearchNoSubscriptNoRefMod, y2014: SearchNoSubscriptNoRefMod)
                + $" ({SearchIdentifier1Rule("SR2")}). The search supplies that occurrence itself by varying the table's first "
                + $"index ({SearchVariesIndexRule}); "
                + (IdentifierOneMayWriteEnclosingSubscripts
                    ? "an enclosing table's occurrence may be written here or left to the WHEN phrases, which is where GR1 puts it."
                    : "an enclosing table's occurrence is left to the WHEN phrases, which is where GR1 puts it "
                      + "(COBOL-2023 first lets identifier-1 write it)."));
            // ⛔ A DYNAMIC-CAPACITY TABLE'S SCAN BOUND IS ITS ENCLOSING OCCURRENCE'S CAPACITY: with the
            // subscripts of identifier-1 unreadable there is no bound to bind, so this one cannot "continue" past its
            // report the way the fixed and occurs-depending tables do.
            if (table.IsDynamicTable) return null;
        }
        return operand;
    }

    /// <summary>⛔ A DYNAMIC-CAPACITY TABLE UNDER OTHER TABLES, SEARCHED WITH NO OCCURRENCE TO BOUND THE SCAN.
    /// The bound of a fixed table is its OCCURS integer and an occurs-depending table's is its data-name-1
    /// (outside the table, §2023:13.18.38.3 SR20): one value for every occurrence of the enclosing tables, which is why
    /// §2023:14.9.37.4 GR1 can leave those occurrences to the WHEN phrases. A dynamic-capacity table's bound is its CURRENT
    /// CAPACITY (§2023:8.5.1.9.1), and each occurrence of an enclosing table holds a capacity of its own, so the bound exists
    /// only for the occurrence the statement names — in identifier-1 (SR2 permits the enclosing subscripts there) or,
    /// as GR1 says, "in the WHEN phrases". Reported when neither names one: no WHEN condition references an element of
    /// the table, so the search can neither bound itself nor test anything about the table it varies.</summary>
    public void SearchNestedDynamicWithoutOccurrence(string verb, Core.DataReferenceContext dref, DataItem table)
    {
        using var atOperand = edition.At(dref);
        Identifier1(verb, WrittenSource.Of(dref), $"'{table.DisplayName}' is a dynamic-capacity table inside "
            + $"{table.SubscriptArity - 1} enclosing table{(table.SubscriptArity == 2 ? "" : "s")}, so the search is "
            + $"bounded by the current capacity of ONE occurrence's table ({edition.Edition.CiteFrom2014("§2014:8.5.1.6.3", "§2023:8.5.1.9.1")}: \"The number of occurrences "
            + "allocated at a particular time is referred to as the current capacity of the table\"), and neither "
            + "identifier-1 nor any WHEN phrase subscripts it: \"The subscript that is used to determine the "
            + "occurrence of each superordinate table to search is specified by the user in the WHEN phrases\" "
            + $"({edition.Edition.CiteRule("§2014:14.9.34.3 GR1", "§2023:14.9.37.4 GR1", y2002: "§2002:14.8.34.3 GR1", y2014: "§2014:14.9.34.3 GR1")}). "
            + (IdentifierOneMayWriteEnclosingSubscripts ? "Write the enclosing subscripts on identifier-1, or reference" : "Reference")
            + $" an element of '{table.DisplayName}' in a WHEN phrase"
            + (IdentifierOneMayWriteEnclosingSubscripts ? "." : " (COBOL-2023 first lets identifier-1 write the enclosing subscripts)."));
    }

    /// <summary>Whether the edition under compile lets identifier-1 of SEARCH carry its enclosing tables' subscripts
    /// (ISO §2023:14.9.37.3 SR2, a COBOL-2023 permission). The ONE reading is the construct row the parse arm of
    /// VersionConformancePass gates on, so the advice in the SR2 and dynamic-capacity-table messages can never name an edge the gate does not.</summary>
    private bool IdentifierOneMayWriteEnclosingSubscripts =>
        ConstructRegistry.IsAvailable(edition.Edition, Constructs.SearchIdentifier1EnclosingSubscript2023);

    /// <summary>The citation of SEARCH's identifier-1 rule in the edition in force (kb/Work PB4950): COBOL-85 states all of it, the
    /// OCCURS clause with an INDEXED BY phrase and the absence of a subscript and a reference modifier, in one syntax rule
    /// (§1985:VI.6.22.3 SR1); COBOL-2002 and later split it over SR1 to SR3.</summary>
    private string SearchIdentifier1Rule(string sr2023) =>
        edition.Edition.CiteRule("§1985:VI.6.22.3 SR1", "§2023:14.9.37.3 " + sr2023,
            y2002: "§2002:14.8.34.2 SR1", y2014: "§2014:14.9.34.2 SR1");

    /// <summary>The words of the OCCURS-with-INDEXED requirement of identifier-1, in the edition's own text.</summary>
    private string SearchOccursQuote => edition.Edition.Cite(
        "\"its description must contain an OCCURS clause including an INDEXED BY phrase\"",
        "\"the data description of identifier-1 shall contain an OCCURS clause with an INDEXED phrase\"",
        y2002: SearchOccursQuote2002, y2014: SearchOccursQuote2002);

    /// <summary>The words of SR1 of §2002:14.8.34.2 and of §2014:14.9.34.2 that ban a subscript and a reference modifier on identifier-1.</summary>
    private const string SearchNoSubscriptNoRefMod = "\"Identifier-1 shall not be subscripted or reference modified\"";

    /// <summary>SR1 of §2002:14.8.34.2 and of §2014:14.9.34.2, which holds the OCCURS-with-INDEXED requirement beside the bans on a
    /// subscript and a reference modifier.</summary>
    private const string SearchOccursQuote2002 = "\"its data description entry shall contain an OCCURS clause including an INDEXED phrase\"";

    /// <summary>The rule that a SEARCH varies the first index of identifier-1's table, in the edition's own text.</summary>
    private string SearchVariesIndexRule => edition.Edition.Cite("§1985:VI.6.22.4 GR2", "§2023:14.9.37.4 GR1",
        y2002: "§2002:14.8.34.3 GR1", y2014: "§2014:14.9.34.3 GR1");

    /// <summary>The identifier-1 sink (ISO §2023:14.9.37.3 SR1–SR3) — one code for one operand position, the same way
    /// COBOL1964–1966 group SR7–SR13 by the operand each is about.</summary>
    private bool Identifier1(string verb, string written, string message)
    {
        edition.Error(DiagnosticCatalog.SearchIdentifier1Operand, $"{verb} {written}: {message}");
        return false;
    }

    /// <summary>ISO §2023:14.9.37.3 SR4, an ALL-FORMATS rule — "If the END-SEARCH phrase is specified, the NEXT SENTENCE
    /// phrase shall not be specified". Both formats call it with their WHEN arms, so the two cannot
    /// disagree. "The NEXT SENTENCE phrase" is the WHEN phrase's own brace alternative — an arm that IS NEXT
    /// SENTENCE (<see cref="StatementBinder.IsNextSentenceArm"/>, the ONE reading of that alternative); a NEXT
    /// SENTENCE inside an IF nested in a WHEN arm is the IF's phrase, not this statement's. Reported and the bind
    /// continues (§2023:4.2.2 ¶2 — the compile has failed, and one compile reports every violation it can see).</summary>
    /// <param name="verb">"SEARCH" or "SEARCH ALL", for the message.</param>
    /// <param name="endSearch">The END-SEARCH phrase, or null.</param>
    /// <param name="whenArms">The WHEN phrases' bodies, in source order.</param>
    public bool CheckSearchEndSearchNextSentence(string verb, ITerminalNode? endSearch,
                                                 IEnumerable<Core.StatementBlockContext> whenArms)
    {
        if (endSearch is null || !whenArms.Any(StatementBinder.IsNextSentenceArm)) return true;
        edition.Error(DiagnosticCatalog.SearchEndSearchNextSentence,
            $"{verb}: the END-SEARCH phrase is specified and a WHEN phrase's body is NEXT SENTENCE — \"If the "
            + edition.Edition.Cite("END-SEARCH phrase is specified, the NEXT SENTENCE phrase must not be specified\" (§1985:VI.6.22.3 SR5",
                "END-SEARCH phrase is specified, the NEXT SENTENCE phrase shall not be specified\" (ISO §2023:14.9.37.3 SR4",
                "END-SEARCH phrase is specified, the NEXT SENTENCE phrase shall not be specified\" (ISO §2002:14.8.34.2 SR2",
                "END-SEARCH phrase is specified, the NEXT SENTENCE phrase shall not be specified\" (ISO §2014:14.9.34.2 SR2")
            + "). Write CONTINUE in that WHEN phrase, or remove END-SEARCH and end the sentence with a period.");
        return false;
    }
}
