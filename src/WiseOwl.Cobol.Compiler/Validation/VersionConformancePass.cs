// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Compiler.Validation.EditionGates;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// THE single post-bind edition-conformance pass
/// (<c>docs/rearchitecture/DESIGN-version-conformance-pipeline.md</c> §2.4). It runs over the bound run unit AFTER
/// bind and BEFORE emit and is the sole owner of edition gating, routing every version-gated construct through the
/// ONE <see cref="ConstructRegistry.Check"/> funnel so the binder is edition-AGNOSTIC.
/// </summary>
/// <remarks>
/// TWO-ARM by design (§1/§2.4 of the pipeline design):
/// <list type="bullet">
/// <item><b>Parse-tree arm</b> (<see cref="ConformanceWalk"/> and its <see cref="ConstructGate"/>s) — walks the raw tree and fires
/// every SYNTACTIC introduction/removal/phrase gate + the §2023:8.9 reserved-word funnel on the construct's RECOGNITION.</item>
/// <item><b>Bound-tree arm</b> (this class: <see cref="GateStatement"/>/<see cref="GateMove"/>/<see cref="GateData"/>) — the home of
/// only the genuinely-SEMANTIC gates whose identity is a RESOLVED bound fact, never mere
/// presence: MOVE figurative-category (source × each receiver's picture), the SET forms one grammar rule cannot
/// tell apart (object-reference vs pointer arithmetic vs dynamic-length SIZE, all spelled <c>SET x TO y</c>), and
/// the PicInfo USAGE/PICTURE-category gates over <c>DataForests.ConformanceForest()</c>. A parse-arm
/// home would over- or under-fire exactly these. No bound node carries a raw parse context — the
/// bound tree's invariant (the header of <c>BoundProgram.cs</c>) stands.
/// <para>⛔ THE TEST FOR THIS ARM IS "WHICH RESOLVED FACT?": <c>EditionGateArmDriftTests</c> requires every bound-arm
/// id to carry an adjudicated reason naming that fact. A gate keyed on a bound member assigned from a parse fact alone is silent on
/// every bail-out path that returns <c>BoundUnsupported</c>/<c>BoundNop</c> before the node exists.</para></item>
/// </list>
/// The two arms are disjoint: a <c>Check</c> for any one construct fires from EXACTLY one arm. The one principled exception is the
/// UDF-invocation gate (an intrinsic FUNCTION and a user-function call are
/// syntactically identical — only the repository-resolved name set separates them), which is BIND-TIME
/// (<c>StatementBinder.Udf.cs</c>), where it fires on recognition before operand binding.
/// </remarks>
internal sealed class VersionConformancePass
{
    private readonly EditionInfo _edition;
    private readonly IDiagnosticSink _sink;

    /// <summary>The procedure-region rules of the group (<see cref="ProcedureRangeRules"/>): the statement-placement rules
    /// of a SORT or MERGE procedure and of a USE BEFORE REPORTING procedure's PERFORM range, which read a whole-program procedure analysis
    /// rather than a construct's edition. Built once per group in <see cref="Run"/>, so the call-graph closure and each program's
    /// sort-merge procedures are computed once.</summary>
    private ProcedureRangeRules _procedureRanges = null!;

    private VersionConformancePass(EditionInfo edition, IDiagnosticSink sink)
    {
        _edition = edition;
        _sink = sink;
    }

    /// <summary>Gate every version-gated construct in the bound <paramref name="group"/>, reporting to
    /// <paramref name="sink"/>. The manifest's NAMED TERMINAL pass (<c>CompilationGroupBinder.GroupTail</c>,
    /// Requires <c>StorageComputed</c>, Produces <c>EditionConformanceChecked</c>): it runs INSIDE
    /// <c>CompilationGroupBinder.Bind</c> after every other pass, so the Bind result already carries every edition
    /// diagnostic and the driver HALTs before emit if the sink then carries errors (no
    /// codegen on an errored tree; a <c>CheckOnly</c> verdict is complete without emit).</summary>
    public static void Run(GroupBindContext group, EditionInfo edition, IDiagnosticSink sink)
    {
        var pass = new VersionConformancePass(edition, sink);
        // The per-compilation-group EFFECTIVE reserved-word set (ISO §2023:7.3.10 D9 seam): the generated §2023:8.9 table
        // composed with the >>COBOL-WORDS overlay (RESERVE adds, UNDEFINE/SUBSTITUTE remove). Empty map ⇒ Default.
        var reservedWords = ReservedWordSet.Compose(group.Session.CobolWords);
        // >>COBOL-WORDS SR3/SR4 (§2023:7.3.10.3) are judged by CobolWordsCategoryPass beside the parse (CompilerDriver.Compile),
        // not here: the verdict needs no tree and must not be lost behind a parse error.
        // ── PARSE-tree arm: ONE walk of each text the group compiles, the text of an expansion of a skeleton read from the
        //    repository included. ──
        foreach (var text in group.Texts)
            new ConformanceWalk(edition, sink, reservedWords, group.Session.CobolWords, group.Session.Edition.ClientWritten,
                (text as CobolParserCore.CompilationUnitContext)?.DebuggingModeUnits ?? DebuggingModeUnits.None).VisitPositioned(text);
        // ⛔ A COPY STATEMENT'S TEXT-NAME AND LIBRARY-NAME REACH NO TREE (the preprocessor consumes the statement), so the walk above never
        // asks the reserved-word rule of them: the preprocessor's own record of them is asked here, once.
        // The EDITION's own table, never the group's composed one: "A COBOL-WORDS directive does not affect any Compiler directing
        // statements or Compiler directives" (§2023:7.3.10.4 GR6), and a COPY statement is one.
        CobolWordGate.CheckCopyNames(group.Session.Edition, ReservedWordSet.Default);
        // ── BOUND-tree arm: the genuinely-SEMANTIC gates (MOVE figurative-category; the file-org / USAGE /
        //    pointer-category conditioned STATEMENT gates) + the DATA-attribute gates (every
        //    source-declared DataItem's resolved USAGE / PICTURE category), which need a resolved bound fact. ──
        pass._procedureRanges = new ProcedureRangeRules(edition, sink, group.Units,
            group.Units.Select(u => u.Bound)
                .Concat(group.Classes.Concat(group.SkeletonClasses).SelectMany(c => new[] { c.Bound, c.FactoryBound }).OfType<BoundProgram>()));
        foreach (var unit in group.Units)
        {
            pass.WalkProgram(unit.Bound);
            pass.GateData(group.Session.Binders.Of(unit).Data);
        }
        foreach (var cls in group.Classes)
        {
            // A class body's OBJECT and FACTORY halves are two bound programs over one class; both carry statements
            // (each METHOD-ID is a pc slice of the ONE dispatch space, so walking Paragraphs covers every method).
            pass.WalkProgram(cls.Bound);
            pass.WalkProgram(cls.FactoryBound);
            pass.GateData(group.Session.Binders.ObjectOf(cls).Data);
            pass.GateData(group.Session.Binders.FactoryOf(cls).Data);
        }
        // ⛔ EVERY DATA FOREST THE GROUP BINDS IS GATED, not only the ones it emits code for. An
        // unexpanded parameterized class is a definition all the same (OO deep-dive D12 determination 6) — bound as
        // itself and never emitted, and its OBJECT and FACTORY data are asked their USAGE / PICTURE gates. An interface's method prototypes declare data too —
        // their formals and returning items, written or parameterized.
        foreach (var data in group.SkeletonClasses.SelectMany(c => new[] { group.Session.Binders.ObjectOf(c).Data, group.Session.Binders.FactoryOf(c).Data })
                     .Concat(group.InterfaceData.Values).Concat(group.SkeletonInterfaceData.Values))
            pass.GateData(data);
        // … and every bound statement: an unexpanded skeleton's method bodies bind as themselves.
        foreach (var skeleton in group.SkeletonClasses)
        {
            pass.WalkProgram(skeleton.Bound);
            pass.WalkProgram(skeleton.FactoryBound);
        }
    }

    private void WalkProgram(BoundProgram? prog)
    {
        if (prog is null) return;
        foreach (var para in prog.Paragraphs)
            foreach (var stmt in para.Statements)
                WalkStatement(stmt);
        // The SORT / MERGE / COMMIT / ROLLBACK placement syntax rules are COBOL-2023's (ProcedureRangeRules.GateSortMergeProcedures); the
        // two range rules are COBOL-85's, replaced from COBOL-2002 by the run-time EC-SORT-MERGE-RELEASE / -RETURN and EC-FLOW-REPORT.
        _procedureRanges.GateSortMergeProcedures(prog, placementRulesApply: _edition.SortMergePlacementIsRestricted);
        if (_edition.ProcedureRangesAreCheckedAtCompileTime)
        {
            _procedureRanges.GateReleaseReturnRange(prog);
            _procedureRanges.GateBeforeReportingPerformRange(prog);
        }
        else
            _procedureRanges.GateReleaseOfMergeFile(prog);
    }

    /// <summary>⛔ EVERY BOUND-ARM GATE REPORTS AT ITS STATEMENT: the walk positions the sink's cursor at
    /// the statement's own <see cref="BoundStatement.At"/> — stamped by <c>StatementBinder.BindStatement</c> — so the
    /// edition gates of <see cref="GateStatement"/> (SET, MOVE, INITIALIZE) print <c>file(line,col)</c> like the
    /// parse-arm gates do, and a NEW gate over a bound statement cannot forget it. A nested statement positions itself and
    /// restores this one on exit; a node the binder synthesised inside a statement (an unset <c>At</c>: a wrapper, a member of an
    /// implicit series) reports at the statement enclosing it.
    /// <para>⛔ A STEP THE PROGRAM DID NOT WRITE IS NOT GATED AS A STATEMENT: the evaluation of an operand
    /// (<see cref="BoundStatement.OperandEvaluation"/>) and the body of an implicit property accessor, which stands in no statement at all.
    /// Each may be lowered to a SET or a CALL, and its gate would report a statement the source does not have; the construct that made it
    /// (the address-identifier, the PROPERTY clause) has its own gate.</para></summary>
    private void WalkStatement(BoundStatement s)
    {
        if (s.OperandEvaluation) return;
        using var _ = _sink.At(s.At);
        if (_sink.Cursor.IsSet) GateStatement(s);
        Recurse(s);
    }

    private void Check(string constructId, string where)
        => ConstructRegistry.Check(_edition, _sink, constructId, where);

    // ── The bound-tree arm — statement-level edition gates ──────────────────────────────────────────────────
    // The constructs whose IDENTITY is a RESOLVED fact: the bound-node type or an attribute the bind resolved.
    private void GateStatement(BoundStatement s)
    {
        switch (s)
        {
            case BoundSetObjectRef:
                Check(Constructs.SetObjectReference2002, "the SET … TO object-reference statement (Format 5)"); break;
            case BoundSetPointerUpDown:
                Check(Constructs.PointerArithmetic2002, $"SET pointer UP/DOWN BY ({_edition.CiteRuleFrom2002("§2002:14.8.35 Format 9", "§2023:14.9.39 Format 10", y2014: "§2014:14.9.35 Format 10")})"); break;
            // SET Format 8 (function-pointer-assignment, §2023:14.9.39.2) — a 2014 introduction.
            // BOUND arm for the SetObjectReference2002 reason: the PLAIN form has no grammar rule of its own.
            // `SET fp1 TO fp2` and `SET fp TO NULL` parse as setToStatement, the shape every SET … TO format shares,
            // and only the operands' RESOLVED PicCategory.FunctionPointer re-routes either one here — so a
            // recognition gate would have to gate every SET of an index. The ADDRESS OF FUNCTION sender has an identifier format
            // of its own, which its binder gates (AddressIdentifierBinder.RefusedByEdition).
            case BoundSetFunctionPointer:
                Check(Constructs.SetFunctionPointer2014, "the SET … TO function-pointer statement (Format 8)"); break;
            // SET Format 9 (program-pointer-assignment, §2023:14.9.39.2) — a 2002 introduction, the
            // Format-8 arm's twin and gated for the same reason: the PLAIN form has no grammar rule of its own
            // (`SET pp1 TO pp2` and `SET pp TO NULL` parse as setToStatement, the shape every SET … TO format shares)
            // and only the operands' resolved PicCategory.ProgramPointer re-routes either one here.
            // BoundSetEntry joins the arm because it IS the bound form of the sender phrase — both the ISO
            // §2023:8.4.3.13 ADDRESS OF PROGRAM rule and the Micro Focus / IBM TO ENTRY extension bind to it, and
            // the receiving operand is category program-pointer in both (§2023:14.9.39.3 SR21).
            case BoundSetProgramPointer or BoundSetEntry:
                Check(Constructs.SetProgramPointer2002, "the SET … TO program-pointer statement (Format 9)"); break;
            // ISO/IEC 1989:2002 Annex F.2 item 10: "CALL arguments may be elementary or groups with any level number.
            // Formerly, they had to be elementary or have a level number of 1 or 77" (call-using-group-any-level-2002).
            // Bound arm: a USING operand's level and group-ness are facts of the item it resolves to.
            case BoundCallProgram call:
                // The operand's kind and level are those of the item its REFERENCE denotes (Place.DenotesGroupItem,
                // Place.DenotedItem), not of the item underneath: a reference-modified operand is elementary and a
                // level-66 THROUGH alias is a group at level 66 (§1985:X.5.2.3 SR3).
                foreach (var arg in call.Args)
                    if (arg.Place is { DenotesGroupItem: true, DenotedItem: { Level: not (1 or 77) } item })
                        Check(Constructs.CallUsingGroupAnyLevel2002,
                            $"the CALL USING argument '{item.DisplayName}', a group item at level {item.Level:00}");
                break;
            case BoundSetSize:
                // SET [SIZE OF] dynamic-length-item TO n (§2023:14.9.39 Format 16) — a 2023 introduction. Semantic (the
                // target must be dynamic-length), so it stays a bound-tree gate — one arm covers the explicit SIZE
                // OF form and the bare re-routed form (both bind to BoundSetSize).
                Check(Constructs.SetDynLengthSize2023, "the SET [SIZE OF] … TO length statement (dynamic-length item, Format 16)"); break;

            case BoundMove mv:
                GateMove(mv); break;
            // INITIALIZE REPLACING's hypothetical MOVE (§2023:14.9.20.3 SR4 → §2023:14.9.25.3 SR5).
            case BoundInitialize ini:
                GateInitialize(ini); break;
        }
    }

    // ── MOVE figurative-constant category gates (ISO §2023:14.9.25.3 SR5) ─────────────────────────────────────────
    // Genuinely SEMANTIC: which of the three edition rows applies depends on the source figurative × each
    // receiver's RESOLVED picture. The binder keeps only the SR1 class-index error (0809, version-invariant) and the
    // StoreAsImage marking.
    // ⛔ SPACE IS NOT AN EDITION ROW. The move of SPACE to a numeric or numeric-edited item was
    // prohibited before 2023 as well ("The figurative constant SPACE shall not be moved to a numeric or numeric-edited
    // item", §2002:14.8.24.2 SR5 and §2014:14.9.24.2 SR5; §1985:VI.6.19.4 GR3a refuses it too, VCR row 7.41),
    // so it is a flat refusal at every edition, MoveValidity.FigurativeRefusal's SR5 arm, asked by the
    // binder's MOVE chain (MoveTable16.Validity → COBOL0819). Sr5FigurativeText therefore does not list it.
    // ⛔ IT READS m.Source — THE WRITTEN SENDING OPERAND — NEVER m.Stores[i].Sender. SR5 is a SYNTAX rule over a
    // closed list of figurative constants SPELLED IN THE SOURCE ("SPACE, QUOTE, HIGH-VALUE, LOW-VALUE, ALL
    // "literal", or ALL symbolic-character"); §2023:14.9.25.4 GR2/GR3 substitute the figurative SPACE / ZERO for a
    // zero-length literal as a VALUE, and a zero-length literal is not on SR5's list. Gating the substituted
    // sender would make `MOVE "" TO PIC 9(3)` — permitted at every edition — a COBOL0902 rejection, i.e. a
    // wrong answer traded for a false one.
    private void GateMove(BoundMove m)
    {
        if (FigurativeAssociation.Sr5FigurativeText(m.Source) is not { } figText) return;   // not on SR5's list — SR5 does not reach it
        foreach (var t in m.Targets)
        {
            // Exemptions (§2023:14.9.25.3 SR5): a ref-mod receiver (unique elementary alphanumeric), then the receiver
            // exemptions FigurativeAssociation.Sr5ReceiverOf holds for every asker of the rows — a group receiver (a
            // conversion-free character copy), a non-numeric receiver, class index (SR1-errored in the binder).
            if (t is RefModPlace || FigurativeAssociation.Sr5ReceiverOf(t.Item) is not { } receiver) continue;
            // The IMPLICIT move of a FROM / INTO phrase reaches this gate too (it is a
            // BOUND child of the I-O node, so the StatementChildren walk finds it), and the edition report has
            // to name the statement the programmer wrote: `RELEASE R FROM QUOTE` is the removal §2023:14.9.32.4 GR4
            // makes it, not a MOVE anywhere in their source.
            string where = m.ImplicitOf is { } phrase
                ? $"MOVE {figText} TO {t.Item.DisplayName}, {phrase.Where(_edition, t.Item.DisplayName)}"
                : $"MOVE {figText} TO {t.Item.DisplayName}";
            // The rows are FigurativeAssociation.GateSr5's — ONE body for every asker of the MOVE rules.
            FigurativeAssociation.GateSr5(_edition, _sink, m.Source, receiver.Category, receiver.Integer, where);
        }
    }

    /// <summary>
    /// ISO §2023:14.9.20.3 SR4 — "For each of the other categories specified in the REPLACING phrase, a MOVE statement
    /// with identifier-2 or literal-1 as the sending item and an item of the specified category as the receiving
    /// operand shall be valid" — for the one MOVE rule SR4 reaches that is EDITION-dependent: §2023:14.9.25.3 SR5.
    /// <c>INITIALIZE G REPLACING NUMERIC DATA BY HIGH-VALUE</c> is valid exactly when
    /// <c>MOVE HIGH-VALUE TO &lt;a numeric item&gt;</c> is, so it takes the same three rows at the same edition. (SPACE takes no row:
    /// its prohibition holds at every edition, and the binder's MOVE chain refuses it.)
    /// <para>⛔ ASKED OF THE PHRASE, PER CATEGORY, NOT PER RECEIVER: SR4's receiving operand is "an item of the
    /// specified category", so the pair is valid or invalid before any receiver is walked (the INITIALIZE binder
    /// asks the edition-blind rules the same way). The implicit moves themselves are marked
    /// <see cref="ImplicitMovePhrase.ValidityAskedByStatement"/> and are not re-gated.</para>
    /// <para>⚠ DETERMINATION — the digit-only-ALL exception ("an ALL "literal" figurative constant (containing only
    /// digits) … to an integer numeric item") is applied to the NUMERIC category as if its item were an integer:
    /// the category names integer and non-integer items alike, and the reading that never rejects a program
    /// whose actual receivers are all integers is chosen over one that would. NUMERIC-EDITED is never an integer
    /// numeric item, so it takes the removal row.</para>
    /// </summary>
    private void GateInitialize(BoundInitialize ini)
    {
        GateCobol85VariableOccurrence(ini);
        foreach (var item in ini.Replacing)
        {
            if (FigurativeAssociation.Sr5FigurativeText(item.Sender) is not { } figText) continue;
            foreach (var cat in (ReadOnlySpan<InitializeCategory>)[InitializeCategory.Numeric, InitializeCategory.NumericEdited])
                if (item.Categories.Contains(cat))
                    FigurativeAssociation.GateSr5(_edition, _sink, item.Sender,
                        cat is InitializeCategory.Numeric ? PicCategory.Numeric : PicCategory.NumericEdited,
                        integerReceiver: cat is InitializeCategory.Numeric,
                        $"INITIALIZE REPLACING {InitializeCategories.Spelling(cat)} DATA BY {figText} (the MOVE "
                        + $"{_edition.CiteRuleFrom2002("§2002:14.8.19.2 SR3", "§2023:14.9.20.3 SR4", y2014: "§2014:14.9.19.2 SR3")} requires to be valid)");
        }
    }

    /// <summary>§1985:VI.6.17.3 SR4: "The description of the data item referenced by identifier-1 or any
    /// items subordinate to identifier-1 may not contain the DEPENDING phrase of the OCCURS clause." The ISO/IEC 1989:2002
    /// syntax rules (14.8.19.2) drop it, so INITIALIZE of a variable-occurrence item is the 2002 form: row
    /// <c>initialize-variable-occurrence-2002</c>, asked once per implicit INITIALIZE (one per identifier-1, §2023:14.9.20.4
    /// GR3) of the item identifier-1 RESOLVED to (<see cref="BoundInitialize.Written"/>). The subject is identifier-1's own
    /// description and its subordinates' (so <c>INITIALIZE E (1)</c> of an ODO element E is asked too); a DEPENDING
    /// phrase on a group that CONTAINS identifier-1 is outside the rule's words and is not asked.</summary>
    private void GateCobol85VariableOccurrence(BoundInitialize ini)
    {
        if (ini.Written is not { } written || ConstructRegistry.IsAvailable(_edition, Constructs.InitializeVariableOccurrence2002)) return;
        foreach (var d in RecordTree.SelfAndDescendantsOf(written.Item))
        {
            if (d.OccursSpec?.DependingOperand is null) continue;
            Check(Constructs.InitializeVariableOccurrence2002,
                $"INITIALIZE of '{written.Item.DisplayName}': '{d.DisplayName}' is described with OCCURS … DEPENDING ON {d.OccursSpec.DependingOperand?.Name}");
            return;
        }
    }

    // ── The complete nested-statement traversal ────────────────────────────────────────────
    // Descends EVERY container via the generated BoundStatementTree.StatementChildren — the ONE drift-proof source
    // of the statement-tree shape — so a gate nested inside IF/EVALUATE/PERFORM/SEARCH/an ON-phrase escapes nothing,
    // and a NEW container node is covered automatically. Leaves yield no children.
    private void Recurse(BoundStatement s)
    {
        foreach (var child in s.StatementChildren())
            WalkStatement(child);
    }

    // ── The DATA-attribute (USAGE / PICTURE-category) edition gates ────────────────────────────────
    // Genuinely SEMANTIC — identity is a RESOLVED DataItem attribute (its USAGE / PICTURE category), never parse
    // presence, so a bound-arm walk is the correct home. Fires ONCE per SOURCE declaration: DataBinder's
    // ConformanceForest excludes the post-bind TYPE-clones + compiler temps (which the source does not write). An item a SAME AS clause copied is gated only for a construct its source does not have (DataItem.FaultIsOfCopySource).
    private void GateData(DataBinder data)
    {
        foreach (var item in data.Forests.ConformanceForest())
            GateDataItem(item, $"data item '{item.DisplayName}'");
        // Report printable items are SYNTHETIC DataItems in the RD model (off the forest) — their national/boolean
        // PICTURE gates are asked here with the report where-string.
        foreach (var report in data.State.Reports.Declared)
        {
            foreach (var grp in report.Groups)
                foreach (var line in grp.Lines)
                    foreach (var field in line.Fields)
                        GateDataItem(field.PrintItem,
                            $"RD '{report.DisplayName}' printable item '{field.PrintItem.DisplayName}'");
            // SUM counters (§2023:13.18.54) analyze their PICTURE for the counter scale (GR1) in a DISTINCT Analyze call off
            // both the forest AND the printable-item walk (ReportSectionBinder.cs:BindSumClause), so an external-float /
            // national-edited SUM-counter picture carries its 0900 here on ReportSumModel.SkeletonGate. Fires once per SUM ENTRY (ReportSumFamily —
            // the PICTURE is the entry's, whatever its occurrences) — so a NON-printable SUM gets its
            // one 0900, and a PRINTABLE SUM (also a print item, gated above) gets both.
            foreach (var family in report.SumFamilies)
                if (family.SkeletonGate is { } sumSkeletonId)
                {
                    using var _ = _sink.At(family.Register);   // the SUM entry's own position (Register.DeclaredAt)
                    Check(sumSkeletonId, family.SkeletonWhere);
                }
            GateReportSourceFunctions(report);
        }
    }

    /// <summary>The SOURCE operand that is a function-identifier or method invocation written as identifier-1,
    /// gated by its BOUND category: a numeric or integer function is the 2002 function operand ISO/IEC 1989:2002 Annex F.2
    /// item 115 names ("SOURCE allows arithmetic expressions and functions") — at 85 "A function-identifier which
    /// references an integer or numeric function may be used only in an arithmetic expression" (§1985:IV.4.3.8.3.3 SR4),
    /// and the 85 SOURCE operand is identifier-1 alone — while an alphanumeric one is the 85 identifier-1 SR3 admits. The
    /// parse arm (<c>ReportWriterConstructGate.CheckReportSourceClause</c>) leaves this operand to here because its category is not a fact of the
    /// parse tree (MAX takes its arguments' category, a user function its RETURNING item's). Each operand once: a printable
    /// entry's field and the occurrences of its entry share the source.</summary>
    private void GateReportSourceFunctions(ReportModel report)
    {
        var asked = new HashSet<ReportFieldSource>(ReferenceEqualityComparer.Instance);
        var sources = report.Groups.SelectMany(g => g.Lines).SelectMany(l => l.Fields).SelectMany(f => f.Sources)
            .Concat(report.ItemOccurrences.Select(o => o.Source).OfType<ReportFieldSource>());
        foreach (var source in sources)
            if (source is FieldReferenceSource { IsDataReference: false, Value: { } value } rs && asked.Add(rs)
                && OperandClass.OperandCategory(value) is PicCategory.Numeric)
            {
                using var _ = _sink.At(rs.At);
                Check(Constructs.ReportSourceExpression2002, "an arithmetic expression or function as a SOURCE operand (report group description)");
            }
    }

    /// <summary>Gate one resolved DataItem's USAGE / PICTURE-category edition attribute. ⛔ At most ONE gate
    /// fires, and where both answer the PICTURE SHAPE wins because it is the FINER identity: a national-edited
    /// picture is construct <c>national-edited-2002</c> (§2023:8.5.2.11, its own registry row), and its item is ALSO
    /// class and category national (§2023:8.5.2.1 Table 2), so the usage arm would otherwise report a second,
    /// redundant COBOL0900 naming <c>national-data-2002</c> on the same entry.</summary>
    private void GateDataItem(DataItem item, string where)
    {
        using var _ = _sink.At(item);   // the entry's own position, captured when it was bound
        string? id = DataDescriptionGates.Of(item.Pic, item.OwnUsage);
        if (id is { } gate && !GatedAtItsGroup(item, gate) && !item.FaultIsOfCopySource(d => DataDescriptionGates.Of(d.Pic, d.OwnUsage) == gate))
            Check(gate, where);
    }

    /// <summary>Does <paramref name="item"/> take the usage <paramref name="gate"/> refuses from a group (§2023:13.18.60.4 GR1), writing neither that usage nor a
    /// national or boolean PICTURE itself? The group's entry wrote the clause and has the one report (kb/Work PB8596).</summary>
    private static bool GatedAtItsGroup(DataItem item, string gate)
    {
        if (item.Pic is { Clause: not null, Category: PicCategory.National or PicCategory.Boolean } || DataDescriptionGates.Of(null, item.OwnUsage) == gate) return false;
        for (var group = item.Parent; group is not null; group = group.Parent)
            if (DataDescriptionGates.Of(null, group.OwnUsage) == gate) return true;
        return false;
    }
}
