// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>The rules of a reference to a procedure: the name denotes one procedure (§2023:8.4.2.2), and a PERFORM range or a branch
/// respects the boundary of the declaratives portion.</summary>
internal sealed class ProcedureReferenceRules(DataBinder data)
{
    /// <summary>⛔ THE ONE <c>procedure-name</c> OPERAND RULE, reported for every statement
    /// whose general format prints that operand: PERFORM, GO TO (both formats), ALTER, RESUME AT and the
    /// SORT/MERGE INPUT/OUTPUT PROCEDURE phrases. The resolution itself is
    /// <see cref="Procedure.ProcedureTableBuilder.ResolveProcedureOperand"/> — §2023:8.4.2.2's in-section →
    /// global → section-name order, ONE implementation — and this is where its failure becomes a DIAGNOSTIC
    /// instead of a bound node.
    /// <para>⛔ THE STAGE WAS THE DEFECT. Eight sites each turned "this name resolves to nothing" into a
    /// <c>BoundUnsupported</c>, which the emitter renders as <c>NotImplemented.Run(...)</c>: a misspelled
    /// <c>PERFORM</c> COMPILED, shipped an assembly, and aborted the run unit with an unhandled .NET exception
    /// telling the user that WiseOwl COBOL had not implemented a feature — the diagnosis sent to the wrong party,
    /// at the wrong time, and on an unexecuted path never sent at all. ISO §2023:4.2.2 ¶2 puts violations of "the
    /// general formats and the explicit syntax rules" in the compile-time mechanism.</para>
    /// <para>The diagnostic is the EXISTING <see cref="DiagnosticCatalog.UndefinedReference"/> (COBOL1639)
    /// and no new code — "this source element defines no such name" is ONE rule (ISO §2023:8.4.2.1), and the
    /// procedure-name space is reported from the same place that already reports it for data-names and
    /// file-names. SORT uses this one message rather than a private copy.</para>
    /// <para>The scope half is quoted because it is the half a reader disbelieves: §2023:8.4.6.1 lists paragraph-name
    /// and section-name among the words that "may be referenced only by statements in the source element in
    /// which the user-defined word is declared", which is why a CONTAINED program's paragraph, and a sibling
    /// METHOD's, are correctly not found — a method definition begins with an identification division
    /// (§2023:11.7.1), so it is a contained source unit (§2023:3.165) and thus its own source element (§2023:3.164).
    /// ⛔ NOT §2023:11.7 ALONE, which is where the deleted <c>OoScopeHint</c> pointed: that clause is the
    /// METHOD-ID paragraph, and the only scoping rule it states (§2023:11.7.4 GR5) is about words defined in the
    /// method's DATA DIVISION — a real clause answering a different question.</para></summary>
    /// <param name="refText">The procedure-name as written, for the message.</param>
    /// <param name="head">Its head word (the qualifier stripped), for the data-name discrimination.</param>
    /// <param name="verb">The statement or phrase, e.g. "PERFORM" or "SORT INPUT PROCEDURE".</param>
    /// <param name="rule">The caller's own syntax rule quoted with its citation, or "" where the statement
    /// states none of its own (GO TO and ALTER rest on §2023:8.4.2.1 alone).</param>
    /// <param name="methodLocal">True inside a method body — resolution is confined there (ISO §2023:11.7).</param>
    /// <returns>Always false: the operand is refused, HAVING REPORTED.</returns>
    public bool RejectProcedureName(string refText, string head, string verb, string rule, bool methodLocal)
    {
        bool isDataName = data.Symbols.DeclaresDataName(head, data.ActiveScope);
        data.Edition.Error(DiagnosticCatalog.UndefinedReference,
            $"{verb} '{refText}' names no procedure: no paragraph or section in this source element carries "
            + $"that name, so the reference identifies no resource ({EditionInfo.Designated(data.Edition.Edition.QuotedDash())}; "
            + data.Edition.Edition.Cite("§1985:IV.4.3.8.1 SRL2.6 — a paragraph-name or section-name \"may not be referenced from any other program\"",
                "§2023:8.4.6.1 — a paragraph-name or section-name \"may be referenced only by statements in the source element in which the user-defined word is declared\"",
                "§2002:8.4.5 — a paragraph-name or section-name \"may be referenced only by statements in the source element in which the user-defined word is declared\"",
                "§2014:8.4.5 — a paragraph-name or section-name \"may be referenced only by statements in the source element in which the user-defined word is declared\"")
            + ")"
            + (isDataName
                ? $"; '{head}' is declared as a DATA ITEM, and a procedure-name is a different class of "
                  + "user-defined word (" + data.Edition.Edition.CiteFrom2002("§2002:8.3.1.1.1", "§2023:8.3.2.2", y2014: "§2014:8.3.1.1.1") + ")"
                : "")
            + (methodLocal
                ? "; resolution inside a method is METHOD-LOCAL — a method definition begins with an "
                  + $"identification division ({data.Edition.Edition.CiteRuleFrom2002("§2002:11.6", "§2023:11.7.1", y2014: "§2014:11.7")}) so it is a "
                  + $"contained source unit ({data.Edition.Edition.CiteFrom2002("§2002:10.2", "§2023:3.165", y2014: "§2014:10.3")}) and therefore its own "
                  + $"source element ({data.Edition.Edition.CiteFrom2002("§2002:10.4", "§2023:3.164", y2014: "§2014:10.5")}: \"source unit excluding "
                  + "any contained source units\"), which is what the scope rule above is measured against — so the paragraphs of "
                  + "sibling methods and of the driver program are not visible here"
                : "")
            + (rule.Length > 0 ? $". {rule}" : ""));
        return false;
    }

    /// <summary>⛔ THE OTHER HALF OF §2023:8.4.2.1's "UNIQUELY identifies that resource": the
    /// reference names MORE than one procedure. <see cref="RejectProcedureName"/> above answers "no such name";
    /// this answers "which one?", and the two are separate diagnostics because a user sent to look for a
    /// missing paragraph will not find the second one they wrote.
    /// <para>Which rule broke decides which code and which repair the message can honestly offer.
    /// §2023:8.4.2.2.1 SR1 — "No other name has the identical spelling" — false with no rule-2-through-6 excuse
    /// means §2023:8.4.2.2.3 SR1's "sequence of qualifiers that precludes any ambiguity of reference" was owed and
    /// not written, which the user CAN supply (§2023:8.4.2.2.2 format 4, <c>paragraph-name IN section-name</c>) —
    /// unless the duplicated word is the section-name itself, which takes no qualifier at all. §2023:8.4.2.2.3 SR7 —
    /// "If explicitly referenced, a paragraph-name shall not be duplicated within a section" — admits no
    /// qualifier by construction, so the only repair is a rename, and telling the user to qualify would be
    /// telling them to write something the standard has no format for.</para>
    /// <para>Reported at the REFERENCE, never at the declaration: both rules are conditioned on the name being
    /// "explicitly referenced", so a program that declares a duplicate and never mentions it is conforming and
    /// shall compile (§2023:4.2.2 — an implementation "shall accept the syntax … for all standard language elements
    /// required by" the standard).</para></summary>
    /// <param name="ambiguity">The rule that failed, the spelling, and every declaration carrying it.</param>
    /// <param name="verb">The statement or phrase, e.g. "PERFORM" or "SORT INPUT PROCEDURE".</param>
    /// <returns>Always false: the operand is refused, HAVING REPORTED.</returns>
    public bool RejectAmbiguousProcedureName(Procedure.ProcedureAmbiguity ambiguity, string verb)
    {
        string candidates = string.Join("; ", ambiguity.Candidates);
        if (ambiguity.Rule == Procedure.ProcedureAmbiguityRule.InSectionDuplicate)
        {
            data.Edition.Error(DiagnosticCatalog.ParagraphNameDuplicatedInSection,
                $"{verb} '{ambiguity.Name}': that paragraph-name is declared {ambiguity.Candidates.Count} times "
                + $"within section '{ambiguity.Section}' ({candidates}), "
                + data.Edition.Edition.Cite(
                    "and it is explicitly referenced here (§1985:IV.4.3.8.1 SRL2.6 — \"If explicitly referenced, a "
                    + "paragraph-name must not be duplicated within a section\"). No qualifier can separate the "
                    + "two: the qualification format of a paragraph-name gives it only its section-name as a qualifier "
                    + "(§1985:IV.4.3.8.1), and both declarations carry the same one — rename one of the paragraphs.",
                    "and it is explicitly referenced here (ISO §2023:8.4.2.2.3 SR7 — \"If explicitly referenced, a "
                    + "paragraph-name shall not be duplicated within a section\"). No qualifier can separate the "
                    + "two: §2023:8.4.2.2.2 format 4 gives a paragraph-name only its section-name as a qualifier, and "
                    + "both declarations carry the same one — rename one of the paragraphs.",
                    y2002: "and it is explicitly referenced here (ISO §2002:8.4.1.1.2 SR5 — \"If explicitly referenced, a "
                    + "paragraph-name shall not be duplicated within a section\"). No qualifier can separate the "
                    + "two: §2002:8.4.1.1.1 format 4 gives a paragraph-name only its section-name as a qualifier, and "
                    + "both declarations carry the same one — rename one of the paragraphs.",
                    y2014: "and it is explicitly referenced here (ISO §2014:8.4.1.1.2 SR7 — \"If explicitly referenced, a "
                    + "paragraph-name shall not be duplicated within a section\"). No qualifier can separate the "
                    + "two: §2014:8.4.1.1.1 format 4 gives a paragraph-name only its section-name as a qualifier, and "
                    + "both declarations carry the same one — rename one of the paragraphs."));
            return false;
        }
        if (ambiguity.Rule == Procedure.ProcedureAmbiguityRule.QualifiedParagraph)
        {
            data.Edition.Error(DiagnosticCatalog.AmbiguousProcedureName,
                $"{verb} '{ambiguity.Name} OF {ambiguity.Section}': the paragraph reference is not unique — "
                + $"{ambiguity.Candidates.Count} paragraphs named '{ambiguity.Name}' lie in sections named '{ambiguity.Section}' "
                + $"({candidates}) — so it identifies no one paragraph ({data.Edition.Edition.Quoted()}). "
                + data.Edition.Edition.Cite(
                    "§1985:IV.4.3.8.1 SRL2.1 requires that \"uniqueness must be established through a sequence of qualifiers which "
                    + "precludes any ambiguity of reference\", and the qualifier written does not separate these paragraphs: the only "
                    + "qualifier a paragraph-name takes is its section-name (§1985:IV.4.3.8.1 format 2), and every candidate carries it. "
                    + "Rename one of the paragraphs or one of the sections.",
                    "" + data.Edition.Edition.CiteFrom2002("§2002:8.4.1.1.2 SR1", "§2023:8.4.2.2.3 SR1", y2014: "§2014:8.4.1.1.2 SR1") + " requires that \"uniqueness shall be established through a sequence of qualifiers that "
                    + "precludes any ambiguity of reference\", and the qualifier written does not separate these paragraphs: "
                    + "§2023:8.4.2.2.2 format 4 gives a paragraph-name only its section-name as a qualifier, and every candidate carries "
                    + "it. Rename one of the paragraphs or one of the sections.",
                    y2002: "§2002:8.4.1.1.2 SR1 requires that \"uniqueness shall be established through a sequence of qualifiers that "
                    + "precludes any ambiguity of reference\", and the qualifier written does not separate these paragraphs: "
                    + "§2002:8.4.1.1.1 format 4 gives a paragraph-name only its section-name as a qualifier, and every candidate carries "
                    + "it. Rename one of the paragraphs or one of the sections.",
                    y2014: "§2014:8.4.1.1.2 SR1 requires that \"uniqueness shall be established through a sequence of qualifiers that "
                    + "precludes any ambiguity of reference\", and the qualifier written does not separate these paragraphs: "
                    + "§2014:8.4.1.1.1 format 4 gives a paragraph-name only its section-name as a qualifier, and every candidate carries "
                    + "it. Rename one of the paragraphs or one of the sections."));
            return false;
        }
        data.Edition.Error(DiagnosticCatalog.AmbiguousProcedureName,
            $"{verb} '{ambiguity.Name}': the reference is not unique — this source element declares that name "
            + $"{ambiguity.Candidates.Count} times ({candidates}) — so it identifies no one procedure ({data.Edition.Edition.Quoted()}). "
            + data.Edition.Edition.Cite(
                "§1985:IV.4.3.8.1 SRL2.1 requires that \"uniqueness must be established through a sequence of qualifiers which "
                + "precludes any ambiguity of reference\" for each nonunique user-defined name that is explicitly referenced, and "
                + "SRL2.6 excuses only a paragraph-name referred to from within the same section, which this reference is not. "
                + "Write the qualifier — paragraph-name IN section-name, §1985:IV.4.3.8.1 format 2 — or rename one of the "
                + "declarations; a duplicated SECTION-name takes no qualifier at all and can only be renamed.",
                SameUniquenessRules("§2023:8.4.2.2.1", "§2023:8.4.2.2.2"),
                y2002: SameUniquenessRules2002,
                y2014: SameUniquenessRules("§2014:8.4.1.1", "§2014:8.4.1.1.1")));
        return false;
    }

    /// <summary>The words of §2023:14.9.49.3 SR3, which §2002:14.8.45.2 SR3 and §2014:14.9.45.2 SR3 print alike.</summary>
    private const string DeclarativeNoReference =
        "Within a declarative procedure, there shall be no reference to any nondeclarative procedures except in a RESUME statement";

    /// <summary>The PERFORM range's declaratives rule: <paramref name="clause"/> is the rule's designator in the edition
    /// (§2023:14.9.28.3 SR11, §2014:14.9.27.2 SR9, §2002:14.8.27.2 SR9, which word it alike).</summary>
    private static string PerformRangeDeclarativesRule(string clause) =>
        "\"When procedure-name-1 and procedure-name-2 are both specified and either is the name of a procedure in the "
        + "declaratives portion of the procedure division, both shall be procedure-names in the same declarative section\" "
        + $"({EditionInfo.Designated(clause)})";

    /// <summary>The PERFORM range's sequence rule: <paramref name="clause"/> is its designator in the edition
    /// (§2023:14.9.28.4 GR4, §2014:14.9.27.3 GR2, §2002:14.8.27.3 GR2, which word it alike).</summary>
    private static string PerformRangeSequenceRule(string clause) =>
        $"{clause} — \"all statements beginning with the first statement of procedure-name-1 and ending with the last "
        + "statement of procedure-name-2\"";

    /// <summary>The uniqueness-by-qualification sentences of §2023:8.4.2.2.1 (§2014:8.4.1.1 words them alike) as the 2014 and
    /// 2023 editions read them (kb/Work PB4950): <paramref name="clause"/> is the clause of the qualification rules and
    /// <paramref name="format4"/> the qualified-procedure-name format.</summary>
    private static string SameUniquenessRules(string clause, string format4) =>
        clause + " requires that \"uniqueness shall be established through qualification for each "
        + "user-defined name explicitly referenced, except as specified in rules 2 through 6\": rule 1 "
        + "(\"No other name has the identical spelling\") is false here, and rule 6 (\"The name is a "
        + "paragraph-name and the section containing the reference also contains the named paragraph\") "
        + "does not apply to this reference. Write the qualifier — paragraph-name IN section-name, "
        + format4 + " format 4 — or rename one of the declarations; a duplicated SECTION-name takes no "
        + "qualifier at all and can only be renamed.";

    /// <summary>The same sentences as §2002:8.4.1.1 and §2002:8.4.1.1.2 SR5 read them: the 2002 text has no rule that excuses a
    /// reference by the section it lies in; its SR5 says a paragraph-name "need not be qualified when referred to from within the
    /// same section".</summary>
    private const string SameUniquenessRules2002 =
        "§2002:8.4.1.1 requires that every user-defined name explicitly referenced \"shall be uniquely referenced\", "
        + "either because \"No other name has the identical spelling\" (rule 1), which is false here, or through "
        + "qualifiers (rule 6), and §2002:8.4.1.1.2 SR5 excuses only a paragraph-name referred to from within the same "
        + "section (\"A paragraph-name need not be qualified when referred to from within the same section\"), which this "
        + "reference is not. Write the qualifier — paragraph-name IN section-name, §2002:8.4.1.1.1 format 4 — or "
        + "rename one of the declarations; a duplicated SECTION-name takes no qualifier at all and can only be renamed.";

    /// <summary>⛔ ISO §2023:14.9.28.3 SR11 — the DECLARATIVES constraint on a <c>procedure-name-1 THRU
    /// procedure-name-2</c> range: "When procedure-name-1 and procedure-name-2 are both
    /// specified and either is the name of a procedure in the declaratives portion of the procedure division,
    /// both shall be procedure-names in the same declarative section."
    /// <para>⛔ ONE PREDICATE, BOTH HALVES. The rule has two failing shapes and a smallest-diff fix sees only
    /// the loud one: a range with ONE end in the declaratives (which the positional dispatcher runs off the end
    /// of the declarative section and into whatever physically follows — including the PERFORM itself, so the
    /// run unit dies of a stack overflow with no diagnostic), and a range whose two ends are in DIFFERENT
    /// declarative sections (which runs quietly and wrongly, since the two sections carry different USE
    /// dispatch). Both are "the two ends are not procedures of the same declarative section", so both are this
    /// one test — asked of the SECTION each end resolved from, never of pc arithmetic.</para>
    /// <para>The test is section IDENTITY, not name equality: <see cref="Procedure.SectionInfo"/> is the
    /// collected object, one per declarative section, so two sections that share a spelling (which
    /// §2023:8.4.2.2.1 would already have made an ambiguous reference) cannot pass by accident.</para>
    /// <para>⛔ CHECKED WHERE BOTH ENDS ARE STILL RESOLUTIONS. After <see cref="PcRange.Through"/> composes the
    /// range there is only a pc pair, and which section each end came from is gone — which is why the rule was
    /// implemented nowhere and why <see cref="Procedure.ResolvedProcedure"/> carries the section.</para>
    /// <para>Every edition: the rule is COBOL-85's PERFORM declaratives constraint carried unchanged through
    /// 2002/2014/2023, so there is no introduction gate and the diagnostic fires at every <c>--std</c>.</para></summary>
    /// <param name="first">The resolved procedure-name-1.</param>
    /// <param name="thru">The resolved procedure-name-2.</param>
    /// <param name="name1">Procedure-name-1 as written, for the message.</param>
    /// <param name="name2">Procedure-name-2 as written, for the message.</param>
    /// <param name="verb">The statement naming the range, for the message (PERFORM).</param>
    /// <returns>True when the range conforms; false HAVING REPORTED.</returns>
    public bool CheckDeclarativesRange(
        ResolvedProcedure first, ResolvedProcedure thru, string name1, string name2, string verb)
    {
        // Neither end is in the declaratives portion — SR11's antecedent ("either is the name of a procedure in
        // the declaratives portion") is false and the rule says nothing about the range.
        if (!first.IsDeclarative && !thru.IsDeclarative) return true;
        // Either end is: then BOTH shall be procedure-names in the SAME declarative section. One object.
        if (ReferenceEquals(first.Section, thru.Section)) return true;

        data.Edition.Error(DiagnosticCatalog.PerformRangeDeclaratives,
            $"{verb} '{name1}' THRU '{name2}': {Portion(first, name1)} and {Portion(thru, name2)}, so the range "
            + "straddles a boundary the standard does not admit — "
            + data.Edition.Edition.Cite(
                "\"Where procedure-name-1 and procedure-name-2 are both specified and either is the name of a procedure in "
                + "the declaratives portion of the Procedure Division, both must be procedure-names in the same declarative "
                + "section\" (§1985:VI.6.21.3 SR11)",
                PerformRangeDeclarativesRule("§2023:14.9.28.3 SR11"),
                y2002: PerformRangeDeclarativesRule("§2002:14.8.27.2 SR9"),
                y2014: PerformRangeDeclarativesRule("§2014:14.9.27.2 SR9"))
            + ". The range is a SEQUENCE of procedures ("
            + data.Edition.Edition.Cite(
                "§1985:VI.6.21.4 GR7 — control is transferred to \"the first statement of the specified set of statements\"",
                PerformRangeSequenceRule("§2023:14.9.28.4 GR4"),
                y2002: PerformRangeSequenceRule("§2002:14.8.27.3 GR2"),
                y2014: PerformRangeSequenceRule("§2014:14.9.27.3 GR2"))
            + "), and the procedures between the two ends here belong to a different USE "
            + "procedure, or to none. Perform the declarative range and the nondeclarative range separately, "
            + "or name two procedures of the one declarative section.");
        return false;
    }

    /// <summary>⛔ ISO §2023:14.9.49.3 SR3 and SR4 — the DECLARATIVES BOUNDARY on a procedure-name reference.
    /// A two-arm rule whose arms point in OPPOSITE directions, and each arm exempts a different verb:
    /// <list type="bullet">
    /// <item><b>SR3, OUT of a declarative</b> — "Within a declarative procedure, there shall be no reference to any
    /// nondeclarative procedures except in a RESUME statement." The reference is written inside a declarative
    /// section and names a procedure outside the declaratives portion.</item>
    /// <item><b>SR4, INTO a declarative section</b> — "Procedure-names within a declarative section may be
    /// referenced in a different declarative section or in a nondeclarative procedure only with a PERFORM
    /// statement." The reference names a procedure of a declarative section and is written anywhere outside THAT
    /// section.</item>
    /// </list>
    /// <para>Both are asked of SECTION IDENTITY (the collected <see cref="Procedure.SectionInfo"/> the reference is
    /// written in and the one the resolution carries), never of pc arithmetic.</para>
    /// <para>⚠ DETERMINATION (docs/CONFORMANCE.md §3, "Declaratives reference boundary"): the standard asks of a
    /// syntax-rule violation only §2023:4.2.2's warning mechanism, so the SEVERITY is ours to choose, and the owner's
    /// precedence (ISO, then GnuCOBOL) settles it: an SR4 violation is an ERROR — a GO TO, ALTER or SORT/MERGE
    /// procedure phrase that enters a USE procedure from outside has no activating USE to return to (§2023:14.9.49.4
    /// GR7), and GnuCOBOL refuses it ("invalid reference … in DECLARATIVES") — while an SR3 violation is a
    /// WARNING, as GnuCOBOL's is: a PERFORM of a nondeclarative paragraph from a USE procedure is executable as
    /// written and is common in production source, which IBM Enterprise COBOL and Micro Focus accept outright.</para>
    /// <para>Every edition: both rules are COBOL-85's USE syntax rules carried unchanged into 2023.</para></summary>
    /// <param name="target">The resolved procedure.</param>
    /// <param name="referencingSection">The section containing the reference (null outside every section).</param>
    /// <param name="name">The procedure-name as written, for the message.</param>
    /// <param name="verb">The statement or phrase, for the message.</param>
    /// <param name="kind">Which statement writes the reference — PERFORM and RESUME are the two exemptions.</param>
    /// <returns>False HAVING REPORTED the SR4 error; true otherwise (including after the SR3 warning).</returns>
    public bool CheckDeclarativesBoundary(
        ResolvedProcedure target, SectionInfo? referencingSection, string name, string verb,
        ProcedureReferenceKind kind)
    {
        bool fromDeclarative = referencingSection is { IsDeclarative: true };
        // §1985:XV.3.2.3 SR3 — a procedure of a debugging section, referenced from outside the SET of debugging sections, by
        // ANY statement: the rule has no PERFORM exception. Only a compiled debugging section has procedures.
        if (target.Section is { IsDebugging: true } debugging && referencingSection is not { IsDebugging: true })
        {
            data.Edition.Error(DiagnosticCatalog.DebuggingProcedureReferenced,
                $"{verb} '{name}': '{name}' is a procedure of the debugging section '{debugging.Name}', and this statement is "
                + "outside the set of debugging sections; §1985:XV.3.2.3 SR3: \"Statements appearing outside of the set of "
                + "debugging sections must not reference procedure-names defined within the set of debugging sections.\"");
            return false;
        }
        // SR4 — a procedure of a declarative section, referenced from outside THAT section by anything but PERFORM.
        if (target.IsDeclarative && !ReferenceEquals(target.Section, referencingSection)
            && kind != ProcedureReferenceKind.Perform)
        {
            data.Edition.Error(DiagnosticCatalog.DeclarativeReferencedFromOutside,
                $"{verb} '{name}': '{name}' is a procedure of declarative section '{target.Section!.Name}', and this "
                + "statement is " + (fromDeclarative
                    ? $"in a different declarative section, '{referencingSection!.Name}'"
                    : "in the nondeclarative portion of the procedure division")
                + " — \"" + data.Edition.Edition.Cite(target.Section!.IsBeforeReporting
                        ? "Procedure-names associated with a USE BEFORE REPORTING statement" : "Procedure-names associated with a USE statement",
                    "Procedure-names within a declarative section", y2002: "Procedure-names within a declarative section",
                    y2014: "Procedure-names within a declarative section")
                + " may be referenced in a different declarative section or in a nondeclarative procedure only with a PERFORM "
                + "statement\" ("
                + EditionInfo.Designated((target.Section.IsBeforeReporting
                    ? new EditionCite("§2023:14.9.49.3 SR4", "§1985:XIII.4.9.4 GR3", Iso2002: "§2002:14.8.45.2 SR4", Iso2014: "§2014:14.9.45.2 SR4")
                    : new EditionCite("§2023:14.9.49.3 SR4", "§1985:VII.4.6.4 GR3", "§1985:VIII.4.8.4 GR3", "§1985:IX.4.8.4 GR3",
                        "§2002:14.8.45.2 SR4", "§2014:14.9.45.2 SR4")).AtEveryOrganization(data.Edition.Edition.Year))
                + "). A USE "
                + "procedure is entered by its USE dispatch or performed; PERFORM it, or move the shared code out of "
                + "the declaratives.");
            return false;
        }
        // SR3 — a nondeclarative procedure, referenced from inside a declarative procedure by anything but RESUME.
        // A debugging section has a rule of its own, §1985:XV.3.2.3 SR2.
        if (fromDeclarative && !target.IsDeclarative && kind != ProcedureReferenceKind.Resume)
            data.Edition.Warning(DiagnosticCatalog.DeclarativeReferencesNondeclarative,
                $"{verb} '{name}': '{name}' is in the nondeclarative portion of the procedure division, and this "
                + $"statement is in declarative section '{referencingSection!.Name}' — "
                + (referencingSection.IsDebugging ? DebuggingNoReference : NoReferenceRule(data.Edition.Edition, referencingSection)));
        return true;
    }

    private const string DebuggingNoReference =
        "\"Except in the USE FOR DEBUGGING statement itself, there must be no reference to any non-declarative procedure within "
        + "the debugging section\" (§1985:XV.3.2.3 SR2)";

    /// <summary>The edition's rule that a declarative procedure references no nondeclarative procedure, quoted and cited: COBOL-85
    /// states it for a USE BEFORE REPORTING section in the Report Writer module.</summary>
    private static string NoReferenceRule(EditionInfo edition, SectionInfo section) =>
        "\"" + edition.Cite("Within a declarative procedure, there must be no reference to any nondeclarative procedures",
            DeclarativeNoReference, y2002: DeclarativeNoReference, y2014: DeclarativeNoReference)
        + "\" ("
        + EditionInfo.Designated((section.IsBeforeReporting
            ? new EditionCite("§2023:14.9.49.3 SR3", "§1985:XIII.4.9.4 GR2", Iso2002: "§2002:14.8.45.2 SR3", Iso2014: "§2014:14.9.45.2 SR3")
            : new EditionCite("§2023:14.9.49.3 SR3", "§1985:VII.4.6.4 GR2", "§1985:VIII.4.8.4 GR2", "§1985:IX.4.8.4 GR2",
                "§2002:14.8.45.2 SR3", "§2014:14.9.45.2 SR3")).AtEveryOrganization(edition.Year))
        + ")";

    /// <summary>One end of a procedure range, described the way SR11 divides them: the declarative section it
    /// belongs to, or the nondeclarative portion (ISO §2023:14.3).</summary>
    private static string Portion(ResolvedProcedure end, string name) =>
        end.Section is { IsDeclarative: true } s
            ? $"'{name}' is a procedure of declarative section '{s.Name}'"
            : $"'{name}' is in the nondeclarative portion of the procedure division";
}
