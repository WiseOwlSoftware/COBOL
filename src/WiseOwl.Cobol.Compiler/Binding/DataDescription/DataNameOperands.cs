// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The one capture of a data-name-n written in a clause of the DATA or ENVIRONMENT DIVISION: its qualifiers and subscripts kept, the shapes
/// the clause's own rule refuses (a subscript, a reference modifier, a special register) reported once, and, when the forest is complete, the
/// item it names (<see cref="ResolveClauseOperand"/>). The occurrence a subscripted operand names is <see cref="DataNameOccurrences"/>'.
/// </summary>
internal sealed class DataNameOperands(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>A FILE-CONTROL key reference: the base word plus its IN/OF qualifier words in written order
    /// (innermost first, ISO §2023:8.4.2.2). A raw <c>GetText()</c> would glue qualifiers into the lookup key
    /// (<c>IX-FD3-KEYINIX-FD3-RECKEY-AREA</c>) and the name could never resolve: the FILE STATUS / RENAMES
    /// capture pattern, applied to keys.
    /// <para>It keeps the qualification and drops everything else: a subscript or a reference modification
    /// written on the operand is discarded here. That is why it is not the entry point for a <i>data-name-n</i>
    /// operand: <see cref="ClauseDataName"/> is, and it refuses those spellings first, so the
    /// drop is unreachable for every clause whose rules make them illegal; dropping them
    /// would accept illegal source instead of rejecting it (a reference-modified RECORD
    /// KEY). A clause that expressly permits a ref-mod (§2023:13.18.16.3 SR4's CONTROL operand and its §2023:13.18.57.3
    /// SR10 / §2023:13.18.54.3 SR8 twins) must not use this helper alone either: it binds as if the operand were
    /// unmodified, which is a silent wrong answer. Those three go through
    /// <c>ReportControlOperands.ControlOperandRef</c>, which keeps the whole written reference.</para></summary>
    internal static WrittenDataName KeyReference(Core.DataReferenceContext dref)
    {
        string baseWord = dref.cobolWord()?.GetText() ?? dref.GetText();
        var quals = new List<string>();
        List<string>? qualsWritten = null;   // only where a qualifier is spelled otherwise than written
        foreach (var s in dref.dataReferenceSuffix())
            if (s.qualification()?.cobolWord() is { } q)
            {
                string spelled = q.GetText(), written = CobolWordRule.WrittenSpelling(q, spelled);
                if (!ReferenceEquals(written, spelled) && qualsWritten is null) qualsWritten = [.. quals];
                quals.Add(spelled);
                qualsWritten?.Add(written);
            }
        var last = dref.Stop ?? dref.Start;
        return new WrittenDataName(baseWord, quals)
        {
            NameAsWritten = dref.cobolWord() is { } word ? CobolWordRule.WrittenSpelling(word, baseWord) : null,
            QualifiersAsWritten = qualsWritten,
            Line = dref.Start.Line,
            Column = dref.Start.Column,
            Length = last.Line == dref.Start.Line ? last.Column - dref.Start.Column + last.Text.Length : dref.Start.Text.Length,
        };
    }

    /// <summary>The capture for an operand written where a general format prints <i>data-name-n</i>: the base
    /// word plus its IN/OF qualifiers (<see cref="KeyReference"/>), screened first by
    /// <see cref="ScreenDataNameShape"/> against the shapes a data-name-n operand does not take: a special register, a
    /// reference-modifier, and a subscript the clause's own rule refuses.
    /// <para>Not every clause operand goes through here: §2023:13.18.16.3 SR4's CONTROL operand and its §2023:13.18.57.3 SR10 / §2023:13.18.54.3 SR8 twins expressly
    /// permit a reference-modifier, so the data-name-n screen would reject source their own rules allow. Those
    /// three capture with <see cref="KeyReference"/> and apply their own operand rules.</para>
    /// </summary>
    /// <param name="dref">The operand as written.</param>
    /// <param name="clauseFace">The clause and its operand as a message names them (<c>FILE STATUS</c>).</param>
    /// <param name="subscriptRule">The clause's own rule about a subscript on this operand, in the edition in force
    /// (<see cref="OperandSubscriptRule(string, string, string, string)"/>; empty where the edition's text has none beyond the data-name-n rule
    /// the screen states itself): the operands differ in whether they may lie under an OCCURS at all, so no one sentence is
    /// true of all of them.</param>
    internal WrittenDataName ClauseDataName(Core.DataReferenceContext dref, string clauseFace, string subscriptRule)
    {
        if (!ScreenDataNameShape(dref, clauseFace, subscriptRule)) return RefuseClauseOperand(dref);
        return KeyReference(dref);
    }

    /// <summary>The capture of a data-name-n operand whose clause admits a subscript in some edition:
    /// <see cref="ClauseDataName"/>, except that where the operand's row admits a subscript at the edition in force
    /// (<paramref name="operand"/>, <see cref="SubscriptedClauseOperand"/>; data-name-n is a user-defined word "including
    /// qualification and subscripting if needed", §2023:5.2.4) a subscript written on the operand is kept, as the integer
    /// literals the clause needs (COBOL7354 when it is anything else), and not refused. The caller screens them against the
    /// item they select from once the operand resolves (<see cref="DataNameOccurrences.ScreenOperandOccurrence"/>). Where the row refuses, a
    /// subscript is refused exactly as <see cref="ClauseDataName"/> refuses it, and the subscripts come back empty.</summary>
    internal (WrittenDataName Name, IReadOnlyList<int> Subscripts) ClauseDataNameSubscripted(
        Core.DataReferenceContext dref, string clauseFace, SubscriptedClauseOperand operand, string subscriptRule)
    {
        if (!ScreenDataNameShape(dref, clauseFace, subscriptRule, operand))
            return (RefuseClauseOperand(dref), []);
        return (KeyReference(dref),
            operand.AdmitsAt(Edition.Edition) ? ReadOperandSuffixes(dref).Subscript.Values : []);
    }

    /// <summary>What one clause operand of this element carries after its base word, an integer constant-name read as the integer
    /// literal it stands for (<see cref="RefModBinder.ReadOperandSuffixes"/>).</summary>
    internal RefModSuffixes ReadOperandSuffixes(Core.DataReferenceContext dref) => RefModBinder.ReadOperandSuffixes(dref, _d.Constants.ConstantOf);

    private WrittenDataName RefuseClauseOperand(Core.DataReferenceContext dref)
    {
        // Refused. The operand is recorded as written, never reduced to a word the programmer did not use as a
        // data-name, a mis-report (`LINAGE IS LINAGE-COUNTER OF LPF LINES` named the
        // FILE), and registered so its post-build resolution stays silent: the refusal is the cause and the
        // "references no data item" verdict would be its consequence, not a second fault (cascade control, the
        // ReportUnidentified precedent). A written reference always contains a space or a parenthesis where a
        // data-name cannot, so the key can never collide with a real one.
        string written = WrittenSource.Of(dref);
        _d.Forests.State.Clauses.RecordRefusedClauseOperand(written);
        return new WrittenDataName(written);
    }

    /// <summary><see cref="OperandSubscriptRule(EditionInfo, string, string, string, string)"/> at this element's edition.</summary>
    internal string OperandSubscriptRule(string y1985, string y2002, string y2014, string y2023) =>
        OperandSubscriptRule(Edition.Edition, y1985, y2002, y2014, y2023);

    /// <summary>A clause operand's own subscript rule, in the edition in force: each edition's argument is the
    /// clause's own sentence on a subscript quoted with its rule, or empty where that edition's clause has none beyond the
    /// data-name-n operand rule the screen states itself. The operands differ in whether they may lie under an OCCURS at all: a
    /// file clause's may not (§2023:12.4.5.8.3 SR1), an OCCURS KEY data-name-2 does by definition and is only not written subscripted
    /// (§2023:13.18.38.3 SR2), so no one sentence is true of all of them. Each edition states its rule, never
    /// another edition's: the 2002 and 2014 sentences differ from the 2023 ones in words and in which clauses refuse at all.</summary>
    internal static string OperandSubscriptRule(EditionInfo edition, string y1985, string y2002, string y2014, string y2023) =>
        edition.Cite(y1985, y2023, y2002: y2002, y2014: y2014);

    /// <summary>The one data-name-n screen: the shapes a <i>data-name-n</i> operand may not be written in. Where a general
    /// format prints <c>data-name-n</c>, the reference is a user-defined word "including qualification and subscripting if
    /// needed" (ISO §2023:5.2.4), whose NOTE takes reference modification out of it. The grammar feeds
    /// these clauses the general <c>dataReference</c> nonterminal, which is shared with every procedure-division
    /// identifier position and therefore also admits the three shapes this screen refuses:
    /// <list type="bullet">
    /// <item>a special register, <c>LINAGE-COUNTER</c>, <c>LINE-COUNTER</c> or <c>PAGE-COUNTER</c>. These are
    /// §2023:8.4.3.1 Format 10 / Format 11 identifiers (qualified-linage-counter, qualified-report-counter), not
    /// qualified-data-names, and each carries its own placement rule besides: §2023:8.4.3.14.3 SR1,
    /// <i>"LINAGE-COUNTER may be referenced only in procedure division statements"</i>; §2023:8.4.3.15.3 SR1 restricts
    /// PAGE-COUNTER and LINE-COUNTER to a report-section SOURCE clause and the procedure division. A file
    /// description entry is neither.</item>
    /// <item>a subscript the clause's own rule refuses. The subscript is part of the data-name-n operand by default, and the
    /// editions from COBOL-2014 on restrict it clause by clause (§2014:E.2 item 25): LINAGE's operands "shall not be subject to
    /// any OCCURS clauses" (§2023:13.18.34.3 SR1), and so do the keys' (§2023:12.4.5.12.3 SR1 / §2023:12.4.5.6.3 SR1 /
    /// §2023:12.4.5.13.3 SR1). An operand whose clause admits the subscript names its row
    /// (<see cref="SubscriptedClauseOperand"/>).</item>
    /// <item>a reference-modifier. §2023:8.4.3.3.3's closing NOTE: <i>"Because the references to data items are
    /// restricted to identifiers, where data-name-n is used in a general format or syntax rule, then
    /// reference-modification is not permitted."</i></item>
    /// </list>
    /// <para>It is one screen for all of them because it is one obligation ("this operand is not a
    /// qualified-data-name"). A capture that keeps the first cobolWord and discards the rest would record the file name
    /// for <c>LINAGE IS LINAGE-COUNTER OF LPF LINES</c> as the data-name and fail at OPEN naming a word the programmer
    /// never wrote as a data item, and would silently drop the subscript of <c>LINAGE IS T-LINES (2) LINES</c> or of
    /// a key clause operand.</para>
    /// <para>The screen is asked of the element's binder (it reads the element's constant-names), and a
    /// procedure-division operand written where a general format prints <i>data-name-n</i> is refused by
    /// it too: the SORT (§2023:14.9.40.2, both formats) and MERGE (§2023:14.9.24.2) KEY phrases print
    /// <c>KEY { data-name-1 } …</c>, and §2023:8.4.3.3.3's NOTE and §2023:14.9.40.3 SR14b) (<i>"Key data names shall not
    /// be subscripted"</i>) are the same obligation this screen discharges for the file clauses. Those keys are screened before they reach the one
    /// reference resolver (Format 1) or <see cref="KeyReference"/> (Format 2), and both keep
    /// the base item and drop a reference-modifier: <c>SORT E ON ASCENDING KEY K(4:3)</c> would sort on all six
    /// characters of K.</para>
    /// <para><paramref name="subscriptRule"/> is the caller's own rule about a subscript, quoted after the general
    /// sentence: the operands differ in whether they may lie under an OCCURS at all (a file clause's may not; a
    /// table SORT key and a REDEFINES data-name-2 may, they are only not written subscripted), so no one fixed sentence
    /// would be true of every caller. Callers build it with <see cref="OperandSubscriptRule(string, string, string, string)"/>.</para>
    /// <para><paramref name="subscriptedOperand"/> is the operand's row of <see cref="SubscriptedClauseOperand"/> when its clause
    /// admits a subscript in some edition; null for an operand no edition's rule lets carry one.</para></summary>
    internal bool ScreenDataNameShape(Core.DataReferenceContext dref, string clauseFace,
        string subscriptRule, SubscriptedClauseOperand? subscriptedOperand = null)
    {
        var edition = Edition;
        using var _ = edition.At(dref);
        string? register =
            dref.LINAGE_COUNTER() is not null ? "LINAGE-COUNTER"
            : dref.LINE_COUNTER() is not null ? "LINE-COUNTER"
            : dref.PAGE_COUNTER() is not null ? "PAGE-COUNTER" : null;
        if (register is not null)
        {
            // Every arm of this screen names the rule of the edition it refuses at.
            edition.Error(register == "LINAGE-COUNTER"
                ? DiagnosticArms.ClauseOperandNotADataName.ClauseGeneralFormatPrintsUserDefined
                : register == "PAGE-COUNTER"
                    ? DiagnosticArms.ClauseOperandNotADataName.ClauseGeneralFormatPrintsUserDefinedWord
                    : DiagnosticArms.ClauseOperandNotADataName.ClauseGeneralFormatPrintsUserDefinedWordSpecial, clauseFace,
                WrittenSource.Of(dref), subscriptedOperand?.Term ?? "data-name-n", register, register == "LINAGE-COUNTER" ? "10" : "11",
                register == "LINAGE-COUNTER" ? "10" : "11");
            return false;   // one true sentence: the operand is not a data-name, so its suffixes say nothing more
        }
        // An object property (§2023:8.4.3.9) is an identifier of its own, not a data-name with qualifiers: its object is written
        // where KeyReference reads no name, so it is refused here and never dropped.
        string term = subscriptedOperand?.Term ?? "data-name-n";
        if (dref.dataReferenceSuffix().Any(static s => s.propertyObject() is not null))
        {
            edition.Error(DiagnosticArms.ClauseOperandNotADataName.ClauseGeneralFormatPrintsUserDefinedWordQualifiers, clauseFace,
                WrittenSource.Of(dref), term);
            return false;
        }
        // A subscript or a reference-modifier may be written on the base word OR on a qualifier (`qualification`
        // carries both suffix kinds too), and it is the same violation in either place: every name in
        // §2023:8.4.2.2.2 Format 1 (data-name-1 and each data-name-2) is a bare data-name.
        // The suffixes are READ by the one lexical reader, RefModBinder.ReadOperandSuffixes: it counts the
        // `subscriptPart` and `refModPart` suffixes of the base word AND of every qualifier (`C IN G (1:3)` hangs
        // the modifier off the qualification), so every clause screen counts a written reference the same way.
        var sfx = ReadOperandSuffixes(dref);
        bool subscripted = sfx.Subscripts > 0, refModified = sfx.RefMods > 0;
        // A data-name-n is a user-defined word "including qualification and subscripting if needed" (§2002:5.1.3,
        // §2023:5.2.4), and each clause's own rule decides whether it keeps the subscript in the edition in force:
        // the caller names its row (subscriptedOperand), the subscript is then screened for the form the clause needs,
        // and the item it selects after resolution (ScreenOperandOccurrence).
        if (subscripted && subscriptedOperand?.At(edition.Edition) is { Admits: true } admission)
        {
            // Where the clause's item is identified when a statement references it, any subscript form is admitted and bound
            // once the operand resolves (ResolveClauseOccurrence); elsewhere the occurrence is one integer literal per level.
            bool literalOnly = sfx.Subscript.NonLiteral && !subscriptedOperand.AdmitsAnySubscriptForm;
            if (literalOnly)
                edition.Error(DiagnosticArms.ClauseOperandSubscriptNotLiteral.SubscriptNotIntegerLiteralClauseMay, clauseFace,
                    WrittenSource.Of(dref), term, EditionInfo.Designated(admission.Rule), subscriptedOperand.LiteralReason);
            if (refModified) ReportReferenceModified(dref, clauseFace, edition, term);
            return !literalOnly && !refModified;
        }
        // The 1985 rule is the data-name definition itself, not the Identifier definition of §1985:III.2, which defines
        // the other term.
        // At COBOL-2002 a data-name-n includes subscription (§2002:5.1.3); what refuses it here is the caller's own rule.
        if (subscripted)
            edition.Error(DiagnosticArms.ClauseOperandNotADataName.WrittenSubscriptClauseGeneralFormatPrints, clauseFace,
                WrittenSource.Of(dref), subscriptRule.Length > 0 ? ", and " + subscriptRule : "");
        else if (refModified)
            ReportReferenceModified(dref, clauseFace, edition, term);
        return !subscripted && !refModified;
    }

    /// <summary>ISO §2023:8.4.3.3.3's NOTE as a screen of its own, for the one data-name-n operand that legitimately
    /// carries a subscript and so cannot take <see cref="ScreenDataNameShape"/> whole: SEARCH ALL Format 2's
    /// <c>data-name-1</c> / <c>data-name-2</c> (§2023:14.9.37.2), which §2023:14.9.37.3 SR8 requires to be "subscripted by the
    /// first index-name associated with identifier-1". The reference modifier is the same violation there as in a
    /// file clause or a SORT key ("where data-name-n is used in a general format or syntax rule, then
    /// reference-modification is not permitted"), so it is refused by the same sentence and the same code, and
    /// the NOTE is worded in one place. Reads the suffixes through the one lexical reader,
    /// <see cref="RefModBinder.SuffixParts"/>; true when the reference carries no reference modifier.</summary>
    internal static bool ScreenReferenceModifier(Core.DataReferenceContext dref, string clauseFace, EditionContext edition)
    {
        if (RefModBinder.SuffixParts(dref).RefMods.Count == 0) return true;
        using var _ = edition.At(dref);
        ReportReferenceModified(dref, clauseFace, edition);
        return false;
    }

    /// <summary>The NOTE's sentence: the one place §2023:8.4.3.3.3's "reference-modification is not permitted" is worded
    /// for a data-name-n operand (<see cref="ScreenDataNameShape"/> and <see cref="ScreenReferenceModifier"/>).
    /// The caller has already established that the reference is reference-modified and set the edition's position.</summary>
    private static void ReportReferenceModified(Core.DataReferenceContext dref, string clauseFace, EditionContext edition, string term = "data-name-n")
    {
        // The rule of the edition refused at: the texts say where reference modification IS allowed, an identifier, and the general
        // format prints <term>, which is none. The 2023 NOTE says it of data-name-n outright.
        string permitted = $"the general format prints {term}, and \"reference modification is allowed anywhere an identifier referencing a "
            + "data item of class alphanumeric, boolean, or national is permitted\" ";
        edition.Error(term == "data-name-n"
            ? DiagnosticArms.ClauseOperandNotADataName.ReferenceModifiedWhereDataNameN
            : DiagnosticArms.ClauseOperandNotADataName.ReferenceModified, clauseFace, WrittenSource.Of(dref), term, permitted);
    }

    /// <summary>ISO §2023:8.4.3.14.3 SR1: "LINAGE-COUNTER may be referenced only in procedure division statements", for
    /// every DATA DIVISION operand that is not a data-name-n clause position (those are
    /// <see cref="ScreenDataNameShape"/>'s, COBOL2024): a report-section SOURCE operand or expression, PRESENT WHEN
    /// condition, SUM addend, or VARYING FROM/BY expression. The report clauses bind through the
    /// procedure-phase expression binder, so they reach <c>CounterResolver.LinageFileOf</c> (the one producer of the
    /// LINAGE-COUNTER operand) which asks <c>ReferenceResolver.ReportSite</c> and reports here; a SUM addend written
    /// as a bare name is resolved at data bind (<c>ResolveSumAddend</c>) and reports here too.</summary>
    /// <param name="edition">Where the report goes.</param>
    /// <param name="at">The reference, where the report stands.</param>
    /// <param name="where">The clause, as the diagnostic names it (<c>RD 'R1': SOURCE</c>).</param>
    /// <param name="written">The reference as written.</param>
    internal static void ReportLinageCounterOutsideProcedure(EditionContext edition, Antlr4.Runtime.ParserRuleContext at, string where, string written)
    {
        using var cursor = edition.At(at);
        edition.Error(DiagnosticArms.LinageCounterOutsideProcedureDivision.LinageCounterSpecialRegisterGeneratedLinage, where, written);
    }

    /// <summary>Take <paramref name="item"/>, which the clause operand <paramref name="operand"/> names, as an item statements store into: the
    /// operand's reference is listed with the use <paramref name="stored"/> says. A CAPACITY register is refused: "Data-name-3 shall not be
    /// referenced as a receiving item, except as the operand of a variable-table format SET statement" (§2023:13.18.38.3 SR32). True
    /// having reported; false for every other item.</summary>
    internal bool StoredCapacityRegisterRefused(DataItem item, WrittenDataName operand, string face, StoredOperand stored)
    {
        Symbols.Entries.Group.Use(new SymbolPosition(operand.Line, operand.Column), stored.Use);
        if (item.CapacityOf is null) return false;
        Edition.Error(DiagnosticArms.CapacityRegisterReceiving.CapacityRegisterNotReceivingOperandExceptSet, face, item.DisplayName,
            stored.Why);
        return true;
    }

    /// <summary>The REDEFINES operand's shape, and the name that resolves. §2023:13.18.44.2 prints
    /// <c>REDEFINES data-name-2</c>, and its syntax rules narrow even the qualified-data-name that data-name-n
    /// normally is: SR6, <i>"Data-name-2 shall not be qualified."</i> (COBOL2915), and SR5's last sentence,
    /// <i>"the reference to data-name-2 in the REDEFINES clause shall not be subscripted"</i>, with §2023:8.4.3.3.3's
    /// NOTE forbidding a reference-modifier and §2023:8.4.3.1 making a special register no data-name at all (the one
    /// data-name-n screen, <see cref="ScreenDataNameShape"/>, COBOL2024).
    /// <para>The operand does not reach <see cref="Passes.ResolveRedefinesPass.Run"/> as the reference's glued text, which
    /// would make <c>REDEFINES A OF G</c> look up the one word <c>AOFG</c>: COBOL1654 citing the wrong rules when no such
    /// item existed, and a silent bind to an unrelated item <c>AOFG</c> when one did. The BASE data-name is what
    /// resolves, whatever else was written, so a refused shape reports its own rule and nothing cascades; a
    /// special register has no data-name, and the entry then redefines nothing.</para></summary>
    internal string? RedefinesDataName2(Core.DataReferenceContext dref, string? subject)
    {
        string face = $"'{subject ?? "FILLER"}' REDEFINES";
        ScreenDataNameShape(dref, face, Edition.Edition.Cite(
            // COBOL-85's own sentence.
            "\"the reference to data-name-2 in the REDEFINES clause may not be subscripted\" (§1985:VI.5.10.3 SR5)",
            "\"the reference to data-name-2 in the REDEFINES clause shall not be subscripted\" (ISO §2023:13.18.44.3 SR5)",
            y2002: "\"the reference to data-name-2 in the REDEFINES clause shall not be subscripted\" (ISO §2002:13.16.42.2 SR6)",
            y2014: "\"the reference to data-name-2 in the REDEFINES clause shall not be subscripted\" (ISO §2014:13.18.44.2 SR5)"));
        if (dref.dataReferenceSuffix().Any(s => s.qualification() is not null))
        {
            using var _ = Edition.At(dref);
            Edition.Error(DiagnosticArms.RedefinesDataName2Qualified.DataName2NotQualifiedNo, face, WrittenSource.Of(dref));
        }
        return dref.cobolWord()?.Name();
    }

    /// <summary>One operand of a FILE's data-name clause, resolved: FILE STATUS, RELATIVE KEY,
    /// RECORD … DEPENDING ON, and each LINAGE operand. Every one of these clauses prints <i>data-name-n</i>, so
    /// every one of them means a qualified-data-name resolved by ISO §2023:8.4.2.2, and the number of survivors is the
    /// answer: §2023:8.4.2.2.1 (<i>"uniqueness shall be established through qualification for each user-defined name
    /// explicitly referenced"</i>) and §2023:8.4.2.2.3 SR1 repeats it. Exactly one resolves; zero or several is a
    /// resolution failure reported here.
    /// <para>A first-match lookup by name would not do: it answers an ambiguous reference with the first declaration in
    /// source order (<c>LINAGE IS SZ LINES</c> with two SZs would build the whole page model on the first) and an
    /// undeclared one with silence.</para>
    /// <para>It reports under the same descriptor as the procedure division's own unidentified reference
    /// (COBOL1639): the rule broken is §2023:8.4.2.1/§2023:8.4.2.2, not a rule of the clause, and a user who mis-qualifies
    /// a name in a WRITE and in a LINAGE clause has broken one rule and should read one verdict.</para>
    /// <para>It is the one resolver of every FILE clause's data-name operand: the record keys' and their SOURCE
    /// operands' (<c>FileResolver.ResolveFiles</c>) and ASSIGN USING's (<c>FileResolver.ResolveAssignUsing</c>) call it and do not
    /// repeat this sequence by hand: a copy that omits the capture-refusal ask lets an operand refused at capture
    /// (<c>ASSIGN USING WS-NAME (1:4)</c>, COBOL2024) draw a second verdict from SR7's row (COBOL1810, "no such data item is
    /// described"), the double verdict this resolver forbids. Those clauses state the absence themselves, in their own rule's words
    /// (the key's §2023:12.4.5.12.3 SR2 row, ASSIGN USING's §2023:12.4.5.2 SR7), so they pass
    /// <paramref name="clauseRuleReportsAbsence"/> and read <paramref name="refused"/>.</para></summary>
    /// <param name="operand">The operand as its clause was captured.</param>
    /// <param name="clauseFace">The clause and its operand as a message names them (<c>FILE STATUS</c>).</param>
    /// <param name="at">Where a report of the operand stands.</param>
    /// <param name="refused">True when the null returned was reported: refused at capture, a report item the section rule refuses,
    /// an ambiguity, or (unless <paramref name="clauseRuleReportsAbsence"/>) a name no data item answers. False with an item, and
    /// false with a null the caller's clause rule is to report.</param>
    /// <param name="clauseRuleReportsAbsence">A name that no data item (and no COBOL-85 sum counter) answers is left to the caller's
    /// own clause rule, unreported here; otherwise it is reported here as the §2023:8.4.2.2 unidentified reference.</param>
    /// <param name="inReportSection">Whether the clause is one of the report section, whose operands §2023:13.15.3 SR7
    /// lists.</param>
    /// <param name="stored">For a clause whose operand an input-output statement stores into (FILE STATUS, RELATIVE KEY, RECORD …
    /// DEPENDING ON, CURSOR, CRT STATUS), how the statements use the item and the sentence that says so with its rule
    /// (<see cref="StoredCapacityRegisterRefused"/>). Null for a clause that only reads its operand, which a CAPACITY register may be
    /// (§2023:13.18.38.4 GR15).</param>
    internal DataItem? ResolveClauseOperand(WrittenDataName operand, string clauseFace, Editions.DiagnosticCursor at,
                                           out bool refused, bool clauseRuleReportsAbsence = false, bool inReportSection = false,
                                           StoredOperand? stored = null)
    {
        refused = false;
        var survivors = Symbols.IdentifyDataName(operand, Model.Scope.Program);
        if (survivors.Single is { } one)
        {
            using var _ = Edition.At(at);
            refused = stored is { } store && StoredCapacityRegisterRefused(one, operand, $"{clauseFace} '{operand.Written}'", store);
            return refused ? null : one;
        }
        var (name, quals) = operand;
        refused = true;
        if (_d.Forests.State.Clauses.RefusedClauseOperands.Contains(name)) return null;   // already refused at capture: one fault, one verdict
        using var __ = Edition.At(at);
        string written = operand.Written;
        // A name the REPORT SECTION declares is not undefined: §2023:13.8.6.2.3 bars every clause of a data
        // division section other than the report section from referring to a report item, and §2023:13.15.3 SR7 bars the report
        // section's own clauses from naming an entry's data-name in any way it does not list (an RD's
        // OCCURS … DEPENDING ON is not one of them). A report entry of a nearer source element is the referenced item
        // (ISO §2023:8.4.6.2.1 GR3a): the lookup leaves it no survivor to hide, so the survivors here are the
        // ambiguity or nothing.
        // At COBOL-85 that section rule is not the edition's: §1985:XIII.3.9.3 SR10d lets a sum counter be referenced wherever the
        // reference is written, so it is the clause's data-name, and the clause's own rules judge it.
        if (_d.ReportReferences.ReportItemOperandRefused(survivors, $"{clauseFace} '{written}'", operand, out var counter, inReportSection)) return null;
        if (counter is not null)
        {
            refused = false;
            return counter;
        }
        // Several survivors are §2023:8.4.2.2.3 SR1's ambiguity, whether or not one of them lies where the clause's own rule wants it
        // (a record key inside the file's records): the rule constrains the referenced item and never disambiguates,
        // and ReportItemOperandRefused leaves several data items to this verdict.
        if (survivors.Count > 1)
        {
            var hit = _d.Uniqueness.UniqueOrReportAmbiguous(survivors, clauseFace, written, out _);
            refused = hit is null;
            return hit;
        }
        if (clauseRuleReportsAbsence)
        {
            refused = false;
            return null;
        }
        // A name declared as something other than a data item is not undefined: the one query of what
        // it is, the same the procedure division's unidentified reference asks. A refused declaration was reported.
        var nonData = Symbols.Declared.OtherThanData(name, quals, Model.Scope.Program);
        if (nonData is { DeclarationRefused: true }) return null;
        if (nonData is { } declared)
            Edition.Error(DiagnosticArms.UndefinedReference.ClauseDataNameReferencesNoData, clauseFace, written,
                declared.DeclaredAs(written, operand.SpelledName, Edition.Edition), Edition.Edition.Quoted());
        else
            if (Symbols.DeclaresDataNameSpelled(operand, Model.Scope.Program))
                Edition.Error(DiagnosticArms.UndefinedReference.ClauseDataNameReferencesNoDataItem, clauseFace, written, operand.SpelledName,
                    quals.Count == 1 ? "" : "s");
            else
                Edition.Error(DiagnosticArms.UndefinedReference.ClauseDataNameReferencesNoDataItemNo, clauseFace, written, operand.SpelledName,
                    Edition.Edition.Quoted());
        return null;
    }
}
