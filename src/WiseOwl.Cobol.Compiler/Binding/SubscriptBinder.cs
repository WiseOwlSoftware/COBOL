// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Validation;
using WiseOwl.Cobol.Runtime;


namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The enclosing occurrence a SEARCH's WHEN phrase names: the subscripts of the tables enclosing the
/// searched table, outermost first, and the pre-ops that must run before those positions can be read (see
/// <see cref="CaptureEnclosingSubscripts"/>), and the object-property references among them whose GETs those
/// positions read.</summary>
internal sealed record EnclosingOccurrence(IReadOnlyList<Position> Subscripts, IReadOnlyList<Bound.BoundStatement> PreOps,
    IReadOnlyList<OoPendingPropertyOp> PropertyOps);

/// <summary>Which statement's <b>table</b> operand a subscript list is read for (<see cref="ReadSubscripts"/>) —
/// the operand names a table, not one occurrence of it, so its own level takes no subscript and what is written
/// is the ENCLOSING tables' occurrences. <see cref="Sort"/>: a Format-2 SORT's data-name-2 (§2023:14.9.40.3 SR13).
/// <see cref="Search"/>: SEARCH's identifier-1 (§2023:14.9.37.3 SR2), read for a table nested under other tables: a
/// dynamic-capacity table's scan bound is one instance's current capacity, and the whole table the statement references is
/// that occurrence's.</summary>
internal enum TableSubject { None, Sort, Search }


/// <summary>One index-name written as a subscript and the declaration it resolved to — §2023:8.4.2.3.3 SR4's
/// collector entry (<see cref="ScreenIndexNameAssociation"/>).</summary>
internal readonly record struct IndexUse(IToken Token, IndexDeclaration Decl);

/// <summary>
/// ⛔ <b>SUBSCRIPTS: THE WRITTEN POSITIONS OF A TABLE ELEMENT REFERENCE, BOUND TO TYPED POSITIONS</b> (ISO §2023:8.4.2.3,
/// DESIGN-architecture-review §8.3 (4)). "Subscripts are used when reference is made to an individual element
/// within a table of like elements" (§2023:8.4.2.3.1). This type reads a written <c>subscriptPart</c> into one
/// <see cref="Position"/> per subscript (a subscript is an arithmetic expression, an index-name with an optional relative
/// integer, or ALL — §2023:8.4.2.3.2), screens the rules a subscript list is held to (SR2 and SR3's count, SR4's index-name
/// association, SR5's "each table element reference shall be subscripted", SR6's ALL) and the subscript's own shape
/// (<see cref="ScreenIndexNameSubscriptShape"/>), and binds each position through the ONE position binder a reference
/// modifier's bounds share (<see cref="PositionBinder"/>: §2023:8.4.3.3.3 SR4 gives both the
/// arithmetic-expression operand form). The written list itself is read by <see cref="WrittenListReader"/>.
/// </summary>
internal sealed class SubscriptBinder(ReferenceResolver refs, DataBinder data)
{
    /// <summary>⛔ THE WRITTEN SUBSCRIPT LIST OF <paramref name="dref"/> AGAINST <paramref name="item"/>, read ONCE for
    /// both commit entries (<see cref="Resolve"/> and <see cref="ResolveForItem"/> share it, one copy of the screens):
    /// §2023:8.4.2.3.2's empty-parentheses screen, the segment renderer, §2023:8.4.2.3.3 SR4's index-name
    /// association and the SR2/SR3/SR5 arity screen. Null when the list is acceptable (<paramref name="indexExprs"/>
    /// then holds the rendered subscripts); otherwise the non-place answer.</summary>
    /// <param name="subject">Which statement's TABLE operand the reference is (<see cref="TableSubject"/>), or
    /// <see cref="TableSubject.None"/> for an ordinary table-element reference. A Format-2 table SORT's subject
    /// sorts the table's OWN level, which takes no subscript, so the reference writes the subscripts
    /// of the ENCLOSING tables only — <see cref="ScreenTableSubjectArity"/> — and §2023:8.4.2.3.3 SR6's rightmost ALL,
    /// "equivalent to omitting the rightmost or only subscript in this context", is admitted and dropped. SEARCH's
    /// identifier-1 is the same shape (§2023:14.9.37.3 SR2: not subscripted at the searched level) but its statement
    /// owns the arity screen (<c>StatementValidation.ResolveSearchTable</c>, where SR3's reading lets the
    /// superordinate subscripts be left to the WHEN phrases) and SR6's ALL is SORT's alone.</param>
    internal RefResolution? ReadSubscripts(Core.DataReferenceContext dref, DataItem item,
        Core.SubscriptPartContext? subCtx, out List<Position> indexExprs, TableSubject subject = TableSubject.None)
    {
        indexExprs = [];
        if (subCtx is null)
            return (subject is TableSubject.Sort ? ScreenTableSubjectArity(dref, item, 0)   // §2023:8.4.2.3.3 SR5 — none written
                    : subject is TableSubject.None && ScreenSubscriptArity(dref, item, 0))
                ? RefResolution.Refused(WrittenSource.Of(dref)) : null;
        if (ScreenEmptyParentheses(dref, subCtx))   // §2023:8.4.2.3.2 / §2023:8.4.3.3.2
            return RefResolution.Refused(WrittenSource.Of(dref));
        if (!refs.Probing && ScreenAllOfConditionName(dref, item, subCtx))   // §2023:8.4.2.3.3 SR7
            return RefResolution.Refused(WrittenSource.Of(dref));
        List<IndexUse> ixNames = [];
        int preOpMark = data.Procedure.PendingPreOps.Mark();   // the subscripts' own pre-ops (D18 temp stores, activations) start here
        int propertyMark = data.Procedure.PropertyOps.Mark();   // ... and their object-property references (the other pending list)
        var e = InterpretSubscripts(subCtx, ixNames, subject is TableSubject.Sort, out bool rightmostAllWritten);
        if (e is null) return refs.SegmentFailure(WrittenSource.Of(dref));   // a segment the materializer refused or deferred
        ScreenIndexNameAssociation(item, ixNames);   // §2023:8.4.2.3.3 SR4
        if (!refs.Probing) ScreenCobol85SubscriptDataNames(subCtx);   // §1985:IV.4.3.8.2.3 SR5
        if (subject switch
            {
                TableSubject.Sort => ScreenTableSubjectArity(dref, item, e.Count),
                TableSubject.Search => false,
                _ => ScreenSubscriptArity(dref, item, e.Count),   // §2023:8.4.2.3.3 SR2/SR3
            })
            return RefResolution.Refused(WrittenSource.Of(dref));
        if (subject is TableSubject.Sort && !rightmostAllWritten && ScreenTableSubjectRightmostAll(dref, item))
            return RefResolution.Refused(WrittenSource.Of(dref));
        indexExprs = e;
        if (!refs.Probing) _enclosingCapture?.Offer(item, e, data.Procedure.PendingPreOps.Since(preOpMark), data.Procedure.PropertyOps.Since(propertyMark));
        return null;
    }

    /// <summary>⛔ §1985:IV.4.3.8.2.3 SR5's DESCRIPTION HALF: "Data-name-2 may be qualified and must be a
    /// numeric elementary item representing an integer." The parse arm (<c>VersionConformancePass.ParseArm.VisitSubscriptPart</c>)
    /// asks the SHAPE of a 1985 subscript; whether the data-name of <c>data-name-2 [{+|-} integer-2]</c> is an integer is a
    /// question of its description, so it is asked here, where the item is known. A numeric item with a digit position
    /// right of the decimal point (<c>PIC 9V9</c>) is no 1985 integer (§1985:III.2, Integer (2)), and the subscript it
    /// writes is an arithmetic expression, the 2002 form (ISO/IEC 1989:2002 Annex F.2 item 133): the same construct row,
    /// <c>subscript-arithmetic-expression-2002</c>, answers both halves. A non-numeric item is §2023:8.8.1.1's refusal
    /// (COBOL0844, <c>PositionBinder.ScreenPositionOperandClass</c>) at every edition, so only the scale is asked.</summary>
    private void ScreenCobol85SubscriptDataNames(Core.SubscriptPartContext subCtx)
    {
        if (ConstructRegistry.IsAvailable(data.Edition.Edition, Constructs.SubscriptArithmeticExpression2002)
            || subCtx.subscriptList() is not { } list) return;
        foreach (var written in list.subscriptItem())
        {
            if (!Cobol85OperandForms.IsSubscript(written)   // the shape half's, reported by the edition gate
                || Cobol85OperandForms.SubscriptDataName(written) is not { } name
                || refs.ProbeDeclaration(name) is not { Pic.Scale: > 0 }) continue;
            using var _ = data.Edition.At(name);
            ConstructRegistry.Check(data.Edition.Edition, data.Edition.Sink, Constructs.SubscriptArithmeticExpression2002,
                $"the subscript {WrittenSource.Of(written)}, whose data-name {WrittenSource.Of(name)} is not an integer");
        }
    }

    /// <summary>⛔ THE ENCLOSING OCCURRENCE A SEARCH'S WHEN PHRASES NAME (ISO §2023:14.9.37.4 GR1: "The
    /// subscript that is used to determine the occurrence of each superordinate table to search is specified by the user
    /// in the WHEN phrases"). Runs <paramref name="bindWhile"/> — the binding of one WHEN condition — and returns the
    /// subscripts of the enclosing tables that its FIRST committed reference to <paramref name="table"/> (or to an item
    /// within it) wrote, outermost first, or null when it references none. The positions are taken from the one
    /// committing subscript reading (<see cref="ReadSubscripts"/>), never read a second time: a subscript that
    /// activates a function would activate twice, and a probe (<c>Probing</c>) offers nothing for the same reason.
    /// <para>A dynamic-capacity table's scan bound is one occurrence's current capacity (§2023:8.5.1.9.1), where a fixed or
    /// occurs-depending table has one bound for every occurrence of the enclosing tables; and the whole table SEARCH references
    /// is that occurrence's for every nested table. When a condition references the table at two occurrences,
    /// the first reference in source order names it.
    /// Save/restored like <c>Probing</c>: a nested resolution can re-enter.</para>
    /// <para>⛔ A SUBSCRIPT THAT BEARS A FUNCTION CARRIES ITS PRE-OPS WITH IT. Such a subscript is lowered to a D18
    /// temp whose store (and the activation feeding it) the WHEN condition's per-evaluation wrapper runs INSIDE the
    /// condition, but the scan bound is read BEFORE the first condition evaluation — so the positions alone name a
    /// temp nobody has stored yet (a NullReferenceException on the first probe; on a repeated statement the previous
    /// execution's value, silently the wrong occurrence). The occurrence's pre-ops are therefore captured too
    /// (<see cref="EnclosingOccurrence.PreOps"/>) and the SEARCH runs them once ahead of the scan to determine the
    /// occurrence it bounds (§2023:14.9.37.4 GR1); the WHEN condition still evaluates its own copy each time it is tried.
    /// An OBJECT-PROPERTY subscript is the same shape on the OTHER pending list (<c>ProcedureBindState.PropertyOps</c>,
    /// which the per-evaluation wrapper drains alongside the pre-ops), so its pending GET is captured as well
    /// (<see cref="EnclosingOccurrence.PropertyOps"/>).</para></summary>
    internal EnclosingOccurrence? CaptureEnclosingSubscripts(DataItem table, Action bindWhile)
    {
        var saved = _enclosingCapture;
        var mine = _enclosingCapture = new EnclosingSubscriptCapture(table);
        try { bindWhile(); }
        finally { _enclosingCapture = saved; }
        return mine.Enclosing;
    }

    private EnclosingSubscriptCapture? _enclosingCapture;

    private sealed class EnclosingSubscriptCapture(DataItem table)
    {
        public EnclosingOccurrence? Enclosing { get; private set; }

        /// <summary>A committed subscript reading of <paramref name="item"/>: the first one that is <c>table</c> or lies
        /// within it, fully subscripted (a reference the arity screen refused never reaches here), keeps the leading
        /// positions that belong to the tables ENCLOSING <c>table</c>.</summary>
        public void Offer(DataItem item, IReadOnlyList<Position> indexExprs, ReadOnlySpan<Bound.BoundStatement> preOps,
            ReadOnlySpan<OoPendingPropertyOp> propertyOps)
        {
            if (Enclosing is not null) return;
            for (DataItem? n = item; n is not null; n = n.Parent)
            {
                if (!ReferenceEquals(n, table)) continue;
                Enclosing = new([.. indexExprs.Take(table.SubscriptArity - 1)], [.. preOps], [.. propertyOps]);
                return;
            }
        }
    }

    /// <summary>⛔ §2023:8.4.2.3.3 SR3 / SR5 e) / SR6 FOR THE SUBJECT OF A FORMAT-2 TABLE SORT — the
    /// written subscripts against the table's ENCLOSING levels. SR5 e) lets "the subject of a SORT statement that
    /// references a table" omit its subscripting, and SR6 spells the omission "ALL … as the rightmost or only
    /// subscript of a table in the table format of a SORT statement. This is equivalent to omitting the rightmost
    /// or only subscript in this context": what is omitted is the TABLE'S OWN level (the one the statement sorts),
    /// so the reference still writes one subscript for each enclosing table (SR3 — "the number of subscripts shall
    /// equal the number of OCCURS clauses", less the one SR5 e) lets go). Returns <see langword="true"/> when the
    /// reference is rejected. Before this screen the subscripts of the subject were never read at all, so
    /// <c>SORT E(2)</c> over a table inside <c>ROW OCCURS 2</c> bound to a deferral and an unsubscripted
    /// <c>SORT E</c> drew the same one: the legal and the illegal spelling were indistinguishable.</summary>
    private bool ScreenTableSubjectArity(Core.DataReferenceContext dref, DataItem table, int written)
    {
        int enclosing = table.SubscriptArity - 1;
        if (written == enclosing) return false;
        if (refs.Probing) return true;   // R30 purity: a probe never diagnoses
        if (!refs.ReportOnce(dref) || CountIsUndecided(table)) return true;
        string subject = table.DisplayName;
        data.Edition.Error(DiagnosticCatalog.SubscriptCountMismatch,
            $"'{WrittenSource.Of(dref)}': the table '{subject}' sits inside {enclosing} enclosing OCCURS "
            + $"clause{(enclosing == 1 ? "" : "s")}, so the SORT subject writes {enclosing} subscript"
            + $"{(enclosing == 1 ? "" : "s")}, outermost first, and none for '{subject}' itself — the level the "
            + $"statement sorts; ALL may stand as the rightmost one; {written} written "
            + $"({data.Edition.Edition.CiteRuleFrom2002("§2002:8.4.1.2.2 SR3, SR5 d), SR6", "§2023:8.4.2.3.3 SR3, SR5 e), SR6", y2014: "§2014:8.4.1.2.2 SR3, SR5 e), SR6")}; "
            + $"{data.Edition.Edition.CiteFrom2002("§2002:14.8.36.2 SR13", "§2023:14.9.40.3 SR13", y2014: "§2014:14.9.36.2 SR13")}).");
        return true;
    }

    /// <summary>⛔ §2002:14.8.36.2 SR13 — "If data-name-2 is subject to more than one level of OCCURS clauses, subscripts shall
    /// be specified for all levels with the exception that the rightmost subscript shall be the word ALL": at COBOL-2002 a
    /// table SORT subject of a nested table writes ALL as its rightmost subscript, where the later editions let the
    /// subject omit its own level's subscript (§2023:8.4.2.3.3 SR5e). Returns <see langword="true"/> when the
    /// reference is rejected.</summary>
    private bool ScreenTableSubjectRightmostAll(Core.DataReferenceContext dref, DataItem table)
    {
        if (!data.Edition.Edition.TableSortSubjectWritesRightmostAll || table.SubscriptArity < 2) return false;
        if (refs.Probing) return true;   // R30 purity: a probe never diagnoses
        if (!refs.ReportOnce(dref)) return true;
        data.Edition.Error(DiagnosticCatalog.TableSortSubjectRightmostAll,
            $"'{WrittenSource.Of(dref)}': the table '{table.DisplayName}' is subject to {table.SubscriptArity} "
            + "levels of OCCURS clauses, and at COBOL-2002 the SORT subject writes a subscript for every level with the word ALL "
            + "as the rightmost (ISO §2002:14.8.36.2 SR13); write ALL where the sorted level's subscript goes.");
        return true;
    }

    /// <summary>The subscripts a table operand (<paramref name="subject"/>: a Format-2 table SORT's data-name-2 or a
    /// SEARCH's identifier-1) writes for its ENCLOSING tables, one rendered index expression per level, outermost
    /// first (empty for a table that lies in no other table) — or the refusal. ISO §2023:14.9.40.3 SR13: "Subscripting
    /// shall be specified in accordance with 8.4.2.3"; the rule that shape takes for a SORT subject is
    /// <see cref="ScreenTableSubjectArity"/>; a SEARCH's count is screened by its own statement rule.</summary>
    internal RefResolution? ReadTableSubjectSubscripts(Core.DataReferenceContext dref, DataItem table,
        TableSubject subject, out List<Position> outerIndexExprs) =>
        ReadSubscripts(dref, table, SubscriptGroupOf(dref), out outerIndexExprs, subject);

    /// <summary>THE test for an empty written parenthesis group — no subscript list inside it. One
    /// definition for every reader that must refuse <c>X()</c> on a data reference.</summary>
    internal static bool IsEmptyGroup(Core.SubscriptPartContext group) => group.subscriptList() is null;

    /// <summary>The COBOL2309 message body (the quoted reference is the caller's).</summary>
    internal static string EmptyParenthesesMessage(EditionInfo edition) => "parentheses with nothing inside them follow a data reference. A "
        + edition.Cite(
            "subscript list writes at least one subscript (§1985:IV.4.3.8.2.2) and a reference modifier a leftmost character "
            + "position (§1985:IV.4.3.8.4.2); a function-identifier writes its parentheses only around at least one argument "
            + "(§1985:IV.4.3.8.3.2).",
            "subscript list writes at least one subscript (ISO §2023:8.4.2.3.2 — \"( subscript … )\") and a reference "
            + "modifier a leftmost position (ISO §2023:8.4.3.3.2); empty parentheses belong only to a function-identifier "
            + "with no arguments (ISO §2023:8.4.3.2.2).",
            y2002: "subscript list writes at least one subscript (ISO §2002:8.4.1.2.1 — \"( subscript … )\") and a reference "
            + "modifier a leftmost position (ISO §2002:8.4.2.3.1); empty parentheses belong only to a function-identifier "
            + "with no arguments (ISO §2002:8.4.2.2.1).",
            y2014: "subscript list writes at least one subscript (ISO §2014:8.4.1.2.1 — \"( subscript … )\") and a reference "
            + "modifier a leftmost position (ISO §2014:8.4.2.3.1); empty parentheses belong only to a function-identifier "
            + "with no arguments (ISO §2014:8.4.2.2.1).")
        + " Remove the parentheses, or write the subscript.";

    /// <summary>⛔ A DATA REFERENCE FOLLOWED BY EMPTY PARENTHESES — <c>WS-X()</c> or <c>WS-X( )</c> — is neither
    /// form a parenthesis after a data-name can take: §2023:8.4.2.3.2 writes a subscript list as
    /// <c>( subscript … )</c>, at least one subscript, and §2023:8.4.3.3.2 a reference modifier as
    /// <c>( leftmost-position : [ length ] )</c>, a required leftmost position. Returns <see langword="true"/> when
    /// the reference is rejected, so the caller returns null.
    /// <para>The GRAMMAR admits the empty group because the same parenthesis carries a keyword-omitted
    /// function-identifier's argument list, where §2023:8.4.3.2.2 brackets the arguments inside the parentheses and
    /// <c>F()</c> is the zero-argument spelling — only the resolved symbol tells a function from a data item, and
    /// a name that reached THIS resolver resolved to a data item. Unscreened, <c>DISPLAY WS-X( )</c> compiled CLEAN
    /// and aborted at RUN time on NotImplementedCobolFeatureException while the receiving side drew COBOL0899's
    /// "not yet implemented". It is asked of the written GROUP, before the subscript interpreter.</para></summary>
    private bool ScreenEmptyParentheses(Core.DataReferenceContext dref, Core.SubscriptPartContext group)
    {
        if (!IsEmptyGroup(group)) return false;
        // R30 purity: a probe never diagnoses; one report per written reference (ReportOnce).
        if (refs.Probing) return true;
        if (!refs.ReportOnce(dref)) return true;
        data.Edition.Error(DiagnosticCatalog.EmptyParenthesesOnDataReference,
            $"'{WrittenSource.Of(dref)}': " + EmptyParenthesesMessage(data.Edition.Edition));
        return true;
    }

    /// <summary>Whether a refused entry leaves open how many subscripts a reference to <paramref name="item"/> has
    /// (<see cref="DataItem.OccurrencesUndecidedBy"/>). The report at that entry then answers for the reference, whatever it writes.</summary>
    private bool CountIsUndecided(DataItem item) => data.Edition.NoteCauseReportedAtEntry(item.OccurrencesUndecidedBy);

    /// <summary>⛔ §2023:8.4.2.3.3 SR2 AND SR3 — THE WRITTEN SUBSCRIPT LIST AGAINST THE ITEM'S DIMENSIONS, asked ONCE
    /// per source reference and therefore on BOTH sides of every statement. Returns
    /// <see langword="true"/> when the reference is rejected, so the caller returns null.
    /// <para><b>SR2</b> — "If a subscript is specified, the data description entry describing qualified-data-name-1
    /// or the conditional variable associated with qualified-condition-name-1 shall contain an OCCURS clause or
    /// shall be subordinate to a data description entry that contains an OCCURS clause" — is
    /// <see cref="DataItem.IsTableElement"/>. <b>SR3</b> — "the number of subscripts shall equal the number of
    /// OCCURS clauses in the description of the table element being referenced" — is
    /// <see cref="DataItem.SubscriptArity"/>.</para>
    /// <para>⛔ BOTH ARE DECIDABLE HERE AND DECIDED HERE. A bare null from the resolver on an arity
    /// mismatch would show the programmer a result that depends on WHICH SIDE OF THE STATEMENT the reference stands on:
    /// <c>MOVE 1 TO PLAIN (1)</c> would draw the receiving chokepoint's catch-all, COBOL0899 "a reference shape
    /// WiseOwl COBOL does not yet implement as a receiver" — a promise, about source no edition of the standard will
    /// ever admit — while <c>DISPLAY PLAIN (1)</c> would COMPILE CLEAN and abort at run time on
    /// <c>NotImplementedCobolFeatureException</c>, where §2023:4.2.2 requires a compile-time mechanism.</para>
    /// <para><b>SR5</b> — "Each table element reference shall be subscripted except when such reference appears"
    /// as a SEARCH subject, in a REDEFINES clause, in an OCCURS KEY IS phrase, in a SORT statement's KEY phrase or
    /// table subject, in a screen description entry's FROM/TO/USING phrase, or as a SUM clause addend. ⛔ NONE OF
    /// THOSE SEVEN CONTEXTS REACHES THIS SCREEN, which is why an OMITTED list is screened here too:
    /// the SEARCH subject resolves through <see cref="ResolveTableOperand"/>, the SORT table subject and keys
    /// through the SORT binder's own data-description walk, and REDEFINES / OCCURS KEY / SUM through the data
    /// binder — never through <see cref="Resolve"/> or <see cref="ResolveForItem"/>, the procedure-division callers
    /// of this screen. (The third caller is the data division's constant entry, <c>CONSTANT AS LENGTH OF
    /// data-name-2</c> — ConstantLengthOperand.BindConstantLength — which is not an SR5 context either.)
    /// The omitted case is not left to <see cref="PlaceForItem"/>, whose null NOBODY reports:
    /// <c>MOVE E TO B</c> over a table element would compile clean and abort the run unit at the MOVE.</para></summary>
    internal bool ScreenSubscriptArity(Core.DataReferenceContext dref, DataItem item, int written)
    {
        // ⛔ THE SR5 BOUNDARY IS A PROPERTY OF THE ENTRY POINTS, and it is written down where they are: the seven
        // contexts that may omit a table element's subscripts resolve through their own entries (see the summary),
        // so every reference that reaches THIS screen is outside them and SR5 applies with no exception.
        int arity = item.SubscriptArity;
        if (written == arity) return false;
        // R30 purity: a probe never diagnoses; one report per written reference (ReportOnce).
        if (refs.Probing) return true;
        if (!refs.ReportOnce(dref) || CountIsUndecided(item)) return true;
        string text = WrittenSource.Of(dref);
        string subject = item.DisplayName;
        if (written == 0)
            data.Edition.Error(DiagnosticCatalog.TableElementNotSubscripted,
                $"'{text}': '{subject}' is a table element — its description contains, or is subordinate to, "
                + $"{arity} OCCURS clause{(arity == 1 ? "" : "s")} — and "
                + data.Edition.Edition.CiteRule(
                    "§1985:IV.4.3.8.2.3 SR4 requires that \"Each table element reference must be subscripted\" outside four contexts "
                    + "(a USE FOR DEBUGGING statement, a SEARCH subject, a REDEFINES clause, an OCCURS KEY IS phrase)",
                    "§2023:8.4.2.3.3 SR5 requires \"Each table element reference shall be subscripted\" outside seven contexts "
                    + "(a SEARCH subject, a REDEFINES clause, an OCCURS KEY IS phrase, a SORT key or table subject, a screen "
                    + "FROM/TO/USING phrase, a SUM addend)",
                    y2002: "§2002:8.4.1.2.2 SR5 requires \"Each table element reference shall be subscripted\" outside seven contexts "
                    + "(a SEARCH subject, a REDEFINES clause, an OCCURS KEY IS phrase, a SORT key or table subject, a screen "
                    + "FROM/TO/USING phrase, a SUM addend)",
                    y2014: "§2014:8.4.1.2.2 SR5 requires \"Each table element reference shall be subscripted\" outside seven contexts "
                    + "(a SEARCH subject, a REDEFINES clause, an OCCURS KEY IS phrase, a SORT key or table subject, a screen "
                    + "FROM/TO/USING phrase, a SUM addend)")
                + $", none of which this is. Write {arity} subscript{(arity == 1 ? "" : "s")}, "
                + "outermost first.");
        else if (arity == 0)
            data.Edition.Error(DiagnosticCatalog.SubscriptOnNonTableItem,
                $"'{text}': a subscript is written on '{subject}', whose data description entry neither "
                + "contains an OCCURS clause nor is subordinate to one, so no subscript may be written on it "
                + $"({data.Edition.Edition.CiteRuleByChain("§2023:8.4.2.3.3 SR2",
                    y2002: "§2002:8.4.1.2.2 SR2",
                    y2014: "§2014:8.4.1.2.2 SR2")}). For a character span write the reference-modification colon form "
                + $"instead — '{subject} (1:n)' ({data.Edition.Edition.Cite("§1985:IV.4.3.8.4", "§2023:8.4.3.3",
                    y2002: "§2002:8.4.2.3",
                    y2014: "§2014:8.4.2.3")}).");
        else
            data.Edition.Error(DiagnosticCatalog.SubscriptCountMismatch,
                $"'{text}': {written} subscript{(written == 1 ? "" : "s")} written, but the description of "
                + $"'{subject}' contains {arity} OCCURS clause{(arity == 1 ? "" : "s")}; "
                + data.Edition.Edition.CiteRuleByChain("§2023:8.4.2.3.3 SR3", y2002: "§2002:8.4.1.2.2 SR3", y2014: "§2014:8.4.1.2.2 SR3")
                + " requires one subscript per OCCURS clause, written in the order of successively less inclusive "
                + "dimensions of the table.");
        return true;
    }

    /// <summary>The FIRST subscript group of <paramref name="dref"/> — the <c>subscriptPart</c> that carries the
    /// reference's subscript list, taken from the base word's own suffix or from a qualification's suffix tail (<c>K OF E (IX)</c> hangs it off the qualification). Shared by
    /// <see cref="ResolveForItem"/>, which renders it into index expressions, and by
    /// <see cref="SubscriptSegments"/>, which keeps it as written.</summary>
    internal static Core.SubscriptPartContext? SubscriptGroupOf(Core.DataReferenceContext dref) =>
        ReferenceResolver.ReadWritten(dref).SubscriptGroup;

    /// <summary>⛔ THE WRITTEN SUBSCRIPTS AS AN IDENTITY: the words of <paramref name="dref"/>'s subscript group, upper-cased (§2002:8.1.2)
    /// and separated by one space, a comma dropped as the separator it is (§2002:8.1.3.4); empty when none is written. Where a rule
    /// asks whether two references name the same element and a subscript is evaluated at run time, two references written with the same
    /// subscripts in the same words name the same element (the CONTROL footing's operand, §2002:13.16.55.2 SR10; the START key,
    /// §2002:14.8.37.2 SR5).</summary>
    internal static string WrittenIdentity(Core.DataReferenceContext dref)
    {
        if (SubscriptGroupOf(dref) is not { } group) return "";
        var words = ParseTreeWalk.Descendants(group).OfType<Antlr4.Runtime.Tree.ITerminalNode>()
            .Select(t => t.GetText()).Where(t => t != ",").ToList();
        if (words is ["(", .., ")"]) words = words[1..^1];
        return string.Join(" ", words.Select(w => w.ToUpperInvariant()));
    }

    /// <summary>The reference's subscript list AS WRITTEN — one token segment per subscript position, outermost
    /// first, read by the ONE <see cref="WrittenListReader.SegmentsOf"/> with the same declaration-informed '(' rule
    /// <see cref="InterpretSubscripts"/> uses, or <see langword="null"/> when the reference carries
    /// no subscript group at all.
    /// <para>⛔ The RENDERED form cannot answer the question this exists for. ISO §2023:14.9.37.3 SR8 and SR9 are rules
    /// about the SOURCE TEXT of a SEARCH ALL subscript — "shall be subscripted by the first index-name associated
    /// with identifier-1 … The index-name subscript shall not be followed by a '+' or a '–'" — and the C# index
    /// expression <see cref="InterpretSubscripts"/> produces has already erased both facts: an index-name and an
    /// integer data item of the same value render identically, and <c>IX + 1</c> folds into the arithmetic.</para></summary>
    internal List<PositionSegment>? SubscriptSegments(Core.DataReferenceContext dref) =>
        SubscriptSegmentsOf(ReferenceResolver.ReadWritten(dref).SubscriptGroup);

    /// <summary>True when any subscript of <paramref name="dref"/>, AS WRITTEN, names the index-name
    /// <paramref name="index"/> — the ONE reader for the two SEARCH rules that prohibit it: §2023:14.9.37.3 SR5's second
    /// sentence over the Format-1 VARYING identifier-2 ("shall not be subscripted by the first or only index-name
    /// specified in the INDEXED phrase … for identifier-1") and SR10's over a Format-2 WHEN operand.
    /// Asked of the source text for the reason <see cref="SubscriptSegments"/> gives: the rendered subscript has
    /// already erased which name was written. Index-names are user-defined words, compared case-insensitively
    /// (§2023:8.1.3.2 GR3a).</summary>
    /// <para>⛔ BY DECLARATION, NOT SPELLING: with two tables each <c>INDEXED BY IX</c>, a
    /// subscript <c>IX OF OTHER</c> names the other table's index and is legal here, so each written occurrence of
    /// the spelling is resolved — with the OF/IN qualifiers that follow it — and compared by identity.</para>
    internal bool SubscriptNamesIndex(Core.DataReferenceContext dref, IndexDeclaration index)
    {
        if (SubscriptSegments(dref) is not { } segs) return false;
        foreach (var seg in segs.Select(s => s.Tokens))
            for (int i = 0; i < seg.Count; i++)
            {
                var t = seg[i];
                if (!WrittenListReader.IsNameToken(t) || !IndexNames.SpellsIndexName(t, index)) continue;
                if (refs.Names.ResolveIndexName(WrittenQualifiedName.Of(seg, i, WrittenListReader.IsNameToken, out _), t) is { Outcome: IndexRefOutcome.Resolved } ix
                    && ReferenceEquals(ix.Decl, index)) return true;
            }
        return false;
    }

    /// <summary>The <see cref="SubscriptSegments"/> split over an ALREADY-READ subscript group (the caller has
    /// the <see cref="WrittenReference"/> in hand and need not walk the suffix tail a second time).</summary>
    [return: System.Diagnostics.CodeAnalysis.NotNullIfNotNull(nameof(group))]
    internal List<PositionSegment>? SubscriptSegmentsOf(Core.SubscriptPartContext? group) =>
        group is null ? null : WrittenListReader.SegmentsOf(group, ReadList(group.subscriptList));

    /// <summary><see cref="WrittenListReader.ReadByDeclarations"/> of a list of this unit: every '(' in it given to its owner, or the first
    /// one that has none.</summary>
    internal Core.SubscriptPartContext? ReadList(Func<Antlr4.Runtime.ParserRuleContext?> list) =>
        WrittenListReader.ReadByDeclarations(list, CannotBeSubscripted, data.Edition.Edition, data.CobolWords);

    /// <summary>⛔ THE ONE DECLARATION-INFORMED <c>'('</c> PREDICATE — the
    /// segmenter's question "does this name own the <c>'('</c> that follows it, or does that paren open a new
    /// subscript?", answered by §2023:8.4.2.3.3 SR2: a name that may carry a subscript owns its paren; a name that may
    /// not cannot, so the paren can only begin a parenthesized-expression subscript.
    /// <para>⛔ IT IS A NAMED MEMBER, NOT A LAMBDA AT EACH CALL SITE, AND THAT IS THE POINT. Both callers —
    /// <see cref="SubscriptSegments"/> (the §2023:14.9.37.3 SR8/SR9 source-text reader) and
    /// <see cref="InterpretSubscripts"/> (the rendering path) — share it, so the "same declaration-informed '(' rule"
    /// is structural: two copies of a lambda could drift apart in silence. One rule, one place.</para>
    /// <para>Answers true ONLY for a name that RESOLVES to a data item on which no subscript may be written.
    /// An UNRESOLVED name answers false — it may be a function reference (<c>FUNCTION INTEGER (X)</c>), whose
    /// argument list must not be split from it — and so does a table element, which owns its paren.</para>
    /// <para>⛔ ASKED OF THE WHOLE QUALIFIED NAME. §2023:8.4.2.3.2 hangs the subscript list
    /// off <c>qualified-data-name-1</c>, so in <c>X (E OF T (1))</c> the paren belongs to <c>E OF T</c>; asking the
    /// LAST word alone would ask about <c>T</c> — a group that carries no OCCURS — split <c>(1)</c> off as a second
    /// subscript of X, and refuse the legal reference COBOL2270 ("E OF T … shall be subscripted").</para>
    /// <para>⛔ A FUNCTION-POINTER OWNS ITS PAREN TOO: with the word FUNCTION omitted (§2023:8.4.3.2.3 SR2) its name begins a
    /// function-identifier whose "parentheses shall be specified" (SR5), so the list is that function's arguments.</para></summary>
    internal bool CannotBeSubscripted(WrittenQualifiedName written) =>
        refs.Names.DataItemNamed(written) is { IsTableElement: false } item
        && !(item.Pic?.Category is PicCategory.FunctionPointer && written.Qualifiers.Count == 0);

    // ── Intrinsic-argument entries (ISO §2023:15.3; consumed by IntrinsicBinder) ─────────────────────────────────
    // The table(ALL) argument resolves its name and renders its non-ALL subscripts itself (it builds an enumeration,
    // not one place) — this entry exposes the SAME subscript reading (BindSubscript) so argument references see
    // identical view/qualification/subscript semantics as every verb operand (singular-pattern rule).

    /// <summary>Bind one written subscript to its typed <see cref="Position"/> (<see cref="BindSubscript"/>), or null
    /// when it cannot be bound (caller fails loud).
    /// <para>⛔ <paramref name="indexNames"/> IS NOT OPTIONAL: a caller that renders a subscript
    /// owes §2023:8.4.2.3.3 SR4's association screen (<see cref="ScreenIndexNameAssociation"/>) for the index-names it
    /// wrote, and the collector is how the screen sees them. The only caller outside the resolver, the table(ALL)
    /// intrinsic argument, passed none, so `FUNCTION SUM(E2(IXA, ALL))` with IXA declared on another table compiled
    /// clean while `E2(IXA, 1)` was refused — the second arm of one subscript reading.</para></summary>
    internal Position? BindIndexSegment(PositionSegment segment, List<IndexUse> indexNames) =>
        BindSubscript(segment, indexNames);

    /// <summary>⛔ ONE SUBSCRIPT, SCREENED THEN BOUND. The subscript's SHAPE is screened once, before either route of the
    /// position binder: the direct walk and the D18 route both admit an index-name as any operand of the
    /// expression, so the one question "is the index-name the whole subscript, or the left operand of one + or - and an
    /// integer" is asked here, of the written position; then the position is bound by <see cref="PositionBinder.BindPosition"/>.
    /// A position that is no arithmetic expression has no such shape and goes straight to the position binder.</summary>
    private Position? BindSubscript(PositionSegment segment, List<IndexUse>? indexNames)
    {
        if (segment.Operand?.arithmeticExpression() is { } expr) ScreenIndexNameSubscriptShape(expr);
        return refs.Positions.BindPosition(segment, SegmentPosition.Subscript, indexNames);
    }

    /// <summary>True when one subscript segment is the bare word <c>ALL</c> (§2023:8.4.2.3.3 SR6) — the ONE test, asked by
    /// the reference reader and the table(ALL) intrinsic argument alike.</summary>
    internal static bool IsAllSegment(PositionSegment segment) => segment.Tokens is [{ Type: Core.ALL }];

    /// <summary>§2023:8.4.2.3.3 SR7, "ALL shall not be specified if qualified-condition-name-1 is specified": the subscript ALL of a
    /// condition-name is refused wherever the reference stands, so this rule is its report and not the list of the places SR6 admits
    /// ALL in (<see cref="PositionBinder"/>), which would send the reader to a function argument. <paramref name="item"/> is the conditional
    /// variable whose subscripts the condition-name takes (SR2). True: reported.</summary>
    private bool ScreenAllOfConditionName(Core.DataReferenceContext dref, DataItem item, Core.SubscriptPartContext group)
    {
        if (WrittenQualifiedName.Of(dref) is not { } written || CobolNames.Same(written.Name, item.CobolName ?? "")
            || !item.Level88Entries.Any(c => CobolNames.Same(c.Name, written.Name)) || !SubscriptSegmentsOf(group).Any(IsAllSegment)) return false;
        data.Edition.Error(DiagnosticCatalog.NotASubscript, $"'{WrittenSource.Of(dref)}': the subscript ALL is written for the condition-name "
            + $"{written.Name}: " + data.Edition.Edition.CiteRule(
                "§1985:IV.4.3.8.2.3 SR7 — the subscript ALL \"may not be used when condition-name-1 is specified\"",
                "§2023:8.4.2.3.3 SR7 — \"ALL shall not be specified if qualified-condition-name-1 is specified\"",
                y2002: "§2002:8.4.1.2.2 SR7 — \"ALL shall not be specified if qualified-condition-name-1 is specified\"",
                y2014: "§2014:8.4.1.2.2 SR7 — \"ALL shall not be specified if qualified-condition-name-1 is specified\"")
            + ". Write the occurrence you mean.");
        return true;
    }

    /// <param name="indexNames">§2023:8.4.2.3.3 SR4's collector — the index-names used as subscripts, for
    /// <see cref="ScreenIndexNameAssociation"/> at the caller, which knows the table being referenced.</param>
    /// <param name="admitRightmostAll">True only for a Format-2 SORT table subject (§2023:8.4.2.3.3 SR6): a rightmost
    /// <c>ALL</c> is "equivalent to omitting the rightmost or only subscript", so the segment is dropped from the
    /// result rather than bound (<see cref="ReadSubscripts"/>).</param>
    /// <summary>Bind each subscript of the written list to its typed <see cref="Position"/>, outermost first; a
    /// segment that cannot be bound yields null (→ the caller fails loud).</summary>
    private List<Position>? InterpretSubscripts(
        Core.SubscriptPartContext ctx, List<IndexUse>? indexNames, bool admitRightmostAll, out bool rightmostAllWritten)
    {
        rightmostAllWritten = false;
        var positions = new List<Position>();
        // Declaration-informed '(' splitting, through the ONE predicate: a predicate answering only
        // §2023:8.4.2.3.3 SR2's FIRST half would split off the '(' of a name SUBORDINATE
        // to an OCCURS — legally subscripted, and a legal arithmetic-expression-1 subscript under §2023:8.4.2.3.2 +
        // §2023:8.8.1.1 + §2023:8.4.3.1.2 Format 2 — as an EXTRA subscript.
        var segments = SubscriptSegmentsOf(ctx);
        if (admitRightmostAll && segments.Count > 0 && IsAllSegment(segments[^1]))
        {
            segments.RemoveAt(segments.Count - 1);
            rightmostAllWritten = true;
        }
        foreach (var seg in segments)
        {
            if (BindSubscript(seg, indexNames) is not { } p) return null;
            positions.Add(p);
        }
        return positions;
    }


    /// <summary>⛔ §2023:8.4.2.3.2 WRITES A SUBSCRIPT AS EXACTLY <c>ALL | arithmetic-expression-1 | index-name-1 [{+|-} integer-1]</c>
    /// (the same three alternatives in §2002 and §2014, whose rules are §2002:8.4.1.2.3 and §2014:8.4.1.2.3's). An
    /// index-name is admitted as the WHOLE subscript or as the left operand of ONE <c>+</c> or <c>-</c> and integer-1, an integer
    /// literal or the constant-name of one (§2023:13.10.3 SR2; <see cref="ScreenIntegerAfterIndexName"/>); it is no operand of arithmetic-expression-1 (§2023:8.8.1.1 names identifiers of numeric data items, numeric
    /// literals and ZERO), so <c>T (IX * 2)</c>, <c>T (J + IX)</c>, <c>T (IX + J)</c>, <c>T (IX + 1 + 1)</c>, <c>T (- IX)</c>
    /// and <c>T ((IX))</c> are the R29 shape (<see cref="IndexNameInArithmeticSubscriptError"/>). The 1985 edition's shape gate
    /// (<c>VisitSubscriptPart</c>) already refuses every one of them, so this asks only where the 2002 subscript is.
    /// The screen runs on the WRITTEN position, ahead of the direct walk and the D18 route, so both reach one verdict.
    /// Names inside a function argument or a nested subscript belong to that reference's own position.</summary>
    private void ScreenIndexNameSubscriptShape(Core.ArithmeticExpressionContext expr)
    {
        if (refs.Probing || !ConstructRegistry.IsAvailable(data.Edition.Edition, Constructs.SubscriptArithmeticExpression2002)) return;
        if (IndexNameSubscriptForm(expr) is { } form)
        {
            if (form.Integer is { } integer && FirstIndexNameOperand(form.Name) is not null) ScreenIntegerAfterIndexName(expr, integer);
            return;
        }
        if (FirstIndexNameOperand(expr) is not { } dref || !refs.ReportOnce(dref)) return;
        using var _ = data.Edition.At(dref);
        IndexNameInArithmeticSubscriptError(WrittenSource.Of(dref), WrittenSource.Of(expr));
    }

    /// <summary>The name and the integer-1 of <c>name</c> and <c>name {+|-} integer-1</c> — the two shapes whose name may be an
    /// index-name (§2023:8.4.2.3.2's third alternative; whether it IS one is not asked) — or null for any other shape. Integer-1 is an
    /// integer literal or an integer constant-name, which stands for one (§2023:13.10.3 SR2, §2023:13.10.4 GR1): its value as
    /// written there, and the operand as the subscript writes it.</summary>
    private (IParseTree Name, (string Value, string Subject)? Integer)? IndexNameSubscriptForm(Core.ArithmeticExpressionContext expr)
    {
        var terms = expr.additiveExpression().multiplicativeExpression();
        if (terms.Length > 2 || Cobol85OperandForms.SolePrimary(terms[0])?.dataReference() is null) return null;
        if (terms.Length == 1) return (terms[0], null);
        if (WrittenListReader.LeafTokens(terms[1]) is [{ Type: Core.INTEGERLIT, Text: var literal }])
            return (terms[0], (literal, $"the integer operand {literal}"));
        // A counter register names no word, so it is no constant-name: N + PAGE-COUNTER is arithmetic-expression-1 (§2023:8.4.3.15.4 GR1).
        return Cobol85OperandForms.SolePrimary(terms[1])?.dataReference() is { } dref && dref.dataReferenceSuffix().Length == 0
                && dref.cobolWord() is { } word && data.Symbols.Identify(word, NameClasses.Constant, report: false)?.Symbol
                    is { Category: PicCategory.Numeric, IntegerText: { } value } constant
            ? (terms[0], (constant.IsSigned ? constant.Text : value, $"the constant-name '{constant.Name}', which stands for {constant.Text},"))
            : null;
    }

    /// <summary>Integer-1 of the index-name form "shall be unsigned and nonzero unless otherwise specified in the associated rules"
    /// (§2023:5.5 1), §2014:5.5 1), §2002:5.4 1)), and no rule of the subscript specifies otherwise, so <c>T (IX + 0)</c> is refused where
    /// <c>T (N + 0)</c> over a data item is arithmetic-expression-1 and is not.</summary>
    private void ScreenIntegerAfterIndexName(Core.ArithmeticExpressionContext expr, (string Value, string Subject) integer)
    {
        bool signed = integer.Value is ['+' or '-', ..];
        if ((!signed && !integer.Value.AsSpan().Trim('0').IsEmpty) || !refs.ReportOnce(expr)) return;
        using var _ = data.Edition.At(expr);
        string where = $"the subscript '{WrittenSource.Of(expr)}'";
        if (signed)
            data.Edition.Error(DiagnosticCatalog.IntegerOperandSigned, IntegerOperandRules.SignMessage(where, integer.Subject, data.Edition.DialectLevel));
        else
            data.Edition.Error(DiagnosticCatalog.IntegerOperandZero, IntegerOperandRules.ZeroMessage(where, integer.Subject, data.Edition.DialectLevel));
    }

    /// <summary>The first <c>dataReference</c> operand of <paramref name="node"/> whose spelling is an index-name, found without
    /// descending into a function call, a subscript list or a reference modifier (their positions are their own), or null.
    /// The question is the symbol table's, diagnostic-free: which table an index-name belongs to is
    /// <see cref="ScreenIndexNameAssociation"/>'s, and the reference is resolved, and reported, by the walk or the D18 route.</summary>
    private Core.DataReferenceContext? FirstIndexNameOperand(IParseTree node)
    {
        switch (node)
        {
            case Core.DataReferenceContext dref:
                if (!WrittenListReader.IsNameToken(dref.Start)) return null;
                var written = ReferenceResolver.ReadWritten(dref);
                return written.SubscriptGroup is null && !written.IsReferenceModified && written.PropertyObject is null
                    && data.Symbols.IdentifyIndexName(WrittenQualifiedName.OfRead(dref, written.Qualifiers), report: false) is not null
                    ? dref : null;
            case Core.FunctionCallContext or ITerminalNode:
                return null;
        }
        for (int i = 0; i < node.ChildCount; i++)
            if (FirstIndexNameOperand(node.GetChild(i)) is { } found) return found;
        return null;
    }


    /// <summary>⛔ §2023:8.4.2.3.3 SR4 — THE ONE CONSUMER OF THE INDEX→TABLE ASSOCIATION on the reference side:
    /// "Index-name-1 shall correspond to a data description entry in the hierarchy of the table being referenced
    /// that contains an INDEXED BY phrase specifying that index-name."
    /// <para>§2023:14.9.39.4 GR1 builds the association ("Index-names are associated
    /// with a given table by being specified in the INDEXED BY phrase of the OCCURS clause for that table") and
    /// <c>DataItem.IndexNames</c> holds it; this screen reads it outside SEARCH, so
    /// <c>MOVE 77 TO E2(IX1)</c>, with IX1 the index of an unrelated table, is refused rather than written through that
    /// other table's occurrence number with no diagnostic at any stage.</para>
    /// <para>The rule is applied EXACTLY as written: the index-name must appear in SOME entry of the referenced
    /// item's own hierarchy — SR4 says "in the hierarchy of the table being referenced", not "on the OCCURS level
    /// this subscript position selects", so a multi-dimensional reference that names its own table's indexes out
    /// of dimension order is NOT refused here. Reading the extra restriction in would reject source the standard
    /// admits.</para>
    /// <para>A REDEFINES / RENAMES view resolves to its own entry, and an index-name declared on the redefining
    /// entry is found through that entry's own hierarchy — no special case.</para></summary>
    internal void ScreenIndexNameAssociation(DataItem item, List<IndexUse> indexNames)
    {
        if (indexNames.Count == 0 || refs.Probing || item.OccurrencesUndecidedBy is not null) return;   // R30 purity: a probe never diagnoses
        foreach (var (t, decl) in indexNames)
        {
            if (DeclaredInHierarchy(item, decl)) continue;
            data.Edition.Error(DiagnosticCatalog.IndexNameNotInTable,
                $"'{item.DisplayName}' subscripted by the index-name '{t.Text}', which is not in the INDEXED BY "
                + $"phrase of any OCCURS clause in this item's hierarchy ({data.Edition.Edition.CiteRule("§1985:IV.4.3.8.2.3 SR3", "§2023:8.4.2.3.3 SR4",
                    y2002: "§2002:8.4.1.2.2 SR4",
                    y2014: "§2014:8.4.1.2.2 SR4")})");
        }
    }

    /// <summary>True when the RESOLVED declaration <paramref name="decl"/> belongs to an entry of
    /// <paramref name="item"/>'s own hierarchy — the item itself or any containing entry (§2023:8.4.2.3.3 SR4's
    /// "hierarchy of the table being referenced"). ⛔ BY DECLARATION IDENTITY, NOT SPELLING: with
    /// two tables each <c>INDEXED BY IX</c>, <c>EB(IX OF EA)</c> names the index of the OTHER table, and a
    /// spelling test would pass it because EB's hierarchy also declares an IX.</summary>
    private static bool DeclaredInHierarchy(DataItem item, IndexDeclaration decl)
    {
        for (DataItem? e = item; e is not null; e = e.Parent)
            if (ReferenceEquals(e, decl.Table)) return true;
        return false;
    }


    /// <summary>§2023:8.4.2.3.2 / §2023:8.8.1.1 AT AN INDEX-NAME INSIDE A COMPOUND SUBSCRIPT — the R29
    /// disposition <c>ArithmeticOperandScreen.IndexNameExpr</c> gives the same operand in a COMPUTE: strict refuses with
    /// COBOL1637; <c>--permissive</c> warns and computes the occurrence number (the GnuCOBOL coercion).</summary>
    private void IndexNameInArithmeticSubscriptError(string name, string subscript)
    {
        var ed = data.Edition.Edition;
        string what = $"the index-name '{name}' is an operand of the subscript '{subscript}', but a subscript is ALL, an arithmetic "
            + $"expression, or an index-name optionally followed by + or - and an integer ({ed.CiteRule("§1985:IV.4.3.8.2.2", "§2023:8.4.2.3.2",
                y2002: "§2002:8.4.1.2.1",
                y2014: "§2014:8.4.1.2.1")}), "
            + $"and an index-name is no operand of an arithmetic expression ({EditionInfo.Designated(ed.NotArithmetic())}; "
            + $"{ed.AdmitsIndexNameOnly()} as a subscript, in PERFORM/SEARCH VARYING, in SET, or in a relation condition)";
        if (data.Edition.Permissive)
            data.Edition.Warning(DiagnosticCatalog.IndexNameContext, $"{what}; accepted under --permissive, computing the occurrence number");
        else
            data.Edition.Error(DiagnosticCatalog.IndexNameContext,
                $"{what}. Write the index-name alone, or {name} + or - an integer, or SET a data item to the index first (SET data-item TO {name})");
    }

}
