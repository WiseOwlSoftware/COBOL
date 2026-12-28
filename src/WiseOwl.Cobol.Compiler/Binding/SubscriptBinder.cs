// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;


namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The enclosing occurrence a SEARCH's WHEN phrase names: the subscripts of the tables enclosing the
/// searched table, outermost first, and the pre-ops that must run before those positions can be read (see
/// <see cref="EnclosingOccurrenceReading"/>), and the object-property references among them whose GETs those
/// positions read.</summary>
internal sealed record EnclosingOccurrence(IReadOnlyList<Position> Subscripts, IReadOnlyList<Bound.BoundStatement> PreOps,
    IReadOnlyList<OoPendingPropertyOp> PropertyOps);

/// <summary>Which statement's <b>table</b> operand a subscript list is read for (<see cref="SubscriptBinder.ReadSubscripts"/>):
/// the operand names a table, not one occurrence of it, so its own level takes no subscript and what is written
/// is the enclosing tables' occurrences. <see cref="Sort"/>: a Format-2 SORT's data-name-2 (§2023:14.9.40.3 SR13).
/// <see cref="Search"/>: SEARCH's identifier-1 (§2023:14.9.37.3 SR2), read for a table nested under other tables: a
/// dynamic-capacity table's scan bound is one instance's current capacity, and the whole table the statement references is
/// that occurrence's.</summary>
internal enum TableSubject { None, Sort, Search }


/// <summary>One index-name written as a subscript and the declaration it resolved to: §2023:8.4.2.3.3 SR4's
/// collector entry (<see cref="SubscriptBinder.ScreenIndexNameAssociation"/>).</summary>
internal readonly record struct IndexUse(IToken Token, IndexDeclaration Decl);

/// <summary>
/// <b>Subscripts: the written positions of a TABLE element reference, bound to typed positions</b> (ISO §2023:8.4.2.3).
/// "Subscripts are used when reference is made to an individual element
/// within a table of like elements" (§2023:8.4.2.3.1). This type reads a written <c>subscriptPart</c> into one
/// <see cref="Position"/> per subscript (a subscript is an arithmetic expression, an index-name with an optional relative
/// integer, or ALL, §2023:8.4.2.3.2), screens the rules a subscript list is held to (SR2 and SR3's count, SR4's index-name
/// association, SR5's "each table element reference shall be subscripted", SR6's ALL) and the subscript's own shape
/// (<see cref="RefusesIndexNameSubscriptShape"/>), and binds each position through the one position binder a reference
/// modifier's bounds share (<see cref="PositionBinder"/>: §2023:8.4.3.3.3 SR4 gives both the
/// arithmetic-expression operand form). The written list itself is read by <see cref="WrittenListReader"/>.
/// </summary>
internal sealed class SubscriptBinder(ReferenceResolver refs, DataBinder data)
{
    /// <summary>The written subscript list of <paramref name="reference"/> against <paramref name="item"/>, the one reading
    /// every resolution of a table element shares (among them <see cref="ReferenceResolver.Resolve"/> and
    /// <see cref="ReferenceResolver.ResolveForItem"/>), so there is one copy of the screens:
    /// §2023:8.4.2.3.2's empty-parentheses screen, the position binding, §2023:8.4.2.3.3 SR4's index-name
    /// association and the SR2/SR3/SR5 arity screen. Null when the list is acceptable (<paramref name="indexExprs"/>
    /// then holds the bound subscripts); otherwise the non-place answer.</summary>
    /// <param name="reference">The reference as written, whose subscript list may be absent.</param>
    /// <param name="item">The data item the reference names.</param>
    /// <param name="indexExprs">The positions, outermost level first; empty unless null is returned.</param>
    /// <param name="subject">Which statement's TABLE operand the reference is (<see cref="TableSubject"/>), or
    /// <see cref="TableSubject.None"/> for an ordinary table-element reference. A Format-2 table SORT's subject
    /// sorts the table's own level, which takes no subscript, so the reference writes the subscripts
    /// of the enclosing tables only (<see cref="ScreenTableSubjectArity"/>) and §2023:8.4.2.3.3 SR6's rightmost ALL,
    /// "equivalent to omitting the rightmost or only subscript in this context", is admitted and dropped. SEARCH's
    /// identifier-1 is the same shape (§2023:14.9.37.3 SR2: not subscripted at the searched level) but its statement
    /// owns the arity screen (<c>SearchRules.ResolveSearchTable</c>, where SR3's reading lets the
    /// superordinate subscripts be left to the WHEN phrases) and SR6's ALL is SORT's alone.</param>
    internal RefResolution? ReadSubscripts(WrittenReference reference, DataItem item,
        out List<Position> indexExprs, TableSubject subject = TableSubject.None)
    {
        indexExprs = [];
        if (reference.SubscriptGroup is not { } subCtx)
            return (subject is TableSubject.Sort ? ScreenTableSubjectArity(reference, item, 0)   // §2023:8.4.2.3.3 SR5: none written
                    : subject is TableSubject.None && ScreenSubscriptArity(reference, item, 0))
                ? RefResolution.Refused(reference.Text) : null;
        if (ScreenEmptyParentheses(reference, subCtx))   // §2023:8.4.2.3.2 / §2023:8.4.3.3.2
            return RefResolution.Refused(reference.Text);
        // §2023:8.4.2.3.3 SR2 before the list is read: an item that is no table element takes no subscript, so what its subscripts say is not
        // judged. SR4 in particular speaks of "the hierarchy of the table being referenced", and here no table is.
        if (subject is TableSubject.None && item.SubscriptArity == 0
            && ScreenSubscriptArity(reference, item, subCtx.subscriptList()!.subscriptItem().Length))
            return RefResolution.Refused(reference.Text);
        if (!refs.Probing && ScreenAllOfConditionName(reference, item, subCtx))   // §2023:8.4.2.3.3 SR7
            return RefResolution.Refused(reference.Text);
        List<IndexUse> ixNames = [];
        int preOpMark = data.Procedure.PendingPreOps.Mark();   // the subscripts' own pre-ops (temporary stores, function activations) start here
        int propertyMark = data.Procedure.PropertyOps.Mark();   // ... and their object-property references (the other pending list)
        var e = InterpretSubscripts(subCtx, ixNames, subject is TableSubject.Sort, out bool rightmostAllWritten, out bool deferred);
        if (e is null) return refs.SegmentFailure(reference.Text, deferred);   // a segment the materializer refused or deferred
        ScreenIndexNameAssociation(item, ixNames);   // §2023:8.4.2.3.3 SR4
        if (!refs.Probing) ScreenCobol85SubscriptDataNames(subCtx);   // §1985:IV.4.3.8.2.3 SR5
        if (subject switch
            {
                TableSubject.Sort => ScreenTableSubjectArity(reference, item, e.Count),
                TableSubject.Search => false,
                _ => ScreenSubscriptArity(reference, item, e.Count),   // §2023:8.4.2.3.3 SR2/SR3
            })
            return RefResolution.Refused(reference.Text);
        if (subject is TableSubject.Sort && !rightmostAllWritten && ScreenTableSubjectRightmostAll(reference, item))
            return RefResolution.Refused(reference.Text);
        indexExprs = e;
        if (!refs.Probing) refs.SearchedTable?.Offer(item, e, data.Procedure.PendingPreOps.Since(preOpMark), data.Procedure.PropertyOps.Since(propertyMark));
        return null;
    }

    /// <summary>§1985:IV.4.3.8.2.3 SR5's description half: "Data-name-2 may be qualified and must be a
    /// numeric elementary item representing an integer." The parse arm (<c>ExpressionConstructGate.CheckSubscriptPart</c>)
    /// asks the shape of a 1985 subscript; whether the data-name of <c>data-name-2 [{+|-} integer-2]</c> is an integer is a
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

    /// <summary>§2023:8.4.2.3.3 SR3 / SR5 e) / SR6 for the subject of a Format-2 table SORT: the
    /// written subscripts against the table's enclosing levels. SR5 e) lets "the subject of a SORT statement that
    /// references a table" omit its subscripting, and SR6 spells the omission "ALL … as the rightmost or only
    /// subscript of a table in the table format of a SORT statement. This is equivalent to omitting the rightmost
    /// or only subscript in this context": what is omitted is the table's own level (the one the statement sorts),
    /// so the reference still writes one subscript for each enclosing table (SR3, "the number of subscripts shall
    /// equal the number of OCCURS clauses", less the one SR5 e) lets go). So <c>SORT E(2)</c> is the legal spelling for a
    /// table <c>E</c> inside <c>ROW OCCURS 2</c>, and an unsubscripted <c>SORT E</c> is not. Returns <see langword="true"/> when the
    /// reference is rejected.</summary>
    private bool ScreenTableSubjectArity(WrittenReference reference, DataItem table, int written)
    {
        int enclosing = table.SubscriptArity - 1;
        if (written == enclosing) return false;
        if (refs.Probing) return true;   // a probe never diagnoses
        if (!refs.ReportOnce(reference) || CountIsUndecided(table)) return true;
        string subject = table.DisplayName;
        data.Edition.Error(DiagnosticArms.SubscriptCountMismatch.TableSitsInsideEnclosingOccursClause, reference.Text, subject, enclosing,
            enclosing == 1 ? "" : "s", enclosing == 1 ? "" : "s", written);
        return true;
    }

    /// <summary>§2002:14.8.36.2 SR13: "If data-name-2 is subject to more than one level of OCCURS clauses, subscripts shall
    /// be specified for all levels with the exception that the rightmost subscript shall be the word ALL": at COBOL-2002 a
    /// table SORT subject of a nested table writes ALL as its rightmost subscript, where the later editions let the
    /// subject omit its own level's subscript (§2023:8.4.2.3.3 SR5e). Returns <see langword="true"/> when the
    /// reference is rejected.</summary>
    private bool ScreenTableSubjectRightmostAll(WrittenReference reference, DataItem table)
    {
        if (!data.Edition.Edition.TableSortSubjectWritesRightmostAll || table.SubscriptArity < 2) return false;
        if (refs.Probing) return true;   // a probe never diagnoses
        if (!refs.ReportOnce(reference)) return true;
        data.Edition.Error(DiagnosticArms.TableSortSubjectRightmostAll.TableSubjectLevelsOccursClausesAt, reference.Text,
            table.DisplayName, table.SubscriptArity);
        return true;
    }

    /// <summary>The subscripts a table operand (<paramref name="subject"/>: a Format-2 table SORT's data-name-2 or a
    /// SEARCH's identifier-1) writes for its enclosing tables, one bound position per level, outermost
    /// first (empty for a table that lies in no other table), or the refusal. ISO §2023:14.9.40.3 SR13: "Subscripting
    /// shall be specified in accordance with 8.4.2.3"; the rule that shape takes for a SORT subject is
    /// <see cref="ScreenTableSubjectArity"/>; a SEARCH's count is screened by its own statement rule.</summary>
    internal RefResolution? ReadTableSubjectSubscripts(WrittenReference reference, DataItem table,
        TableSubject subject, out List<Position> outerIndexExprs) =>
        ReadSubscripts(reference, table, out outerIndexExprs, subject);

    /// <summary>The test for an empty written parenthesis group, no subscript list inside it. One
    /// definition for every reader that must refuse <c>X()</c> on a data reference.</summary>
    internal static bool IsEmptyGroup(Core.SubscriptPartContext group) => group.subscriptList() is null;

    /// <summary>A data reference followed by empty parentheses (<c>WS-X()</c> or <c>WS-X( )</c>) is neither
    /// form a parenthesis after a data-name can take: §2023:8.4.2.3.2 writes a subscript list as
    /// <c>( subscript … )</c>, at least one subscript, and §2023:8.4.3.3.2 a reference modifier as
    /// <c>( leftmost-position : [ length ] )</c>, a required leftmost position. Returns <see langword="true"/> when
    /// the reference is rejected, so the caller returns null.
    /// <para>The grammar admits the empty group because the same parenthesis carries a keyword-omitted
    /// function-identifier's argument list, where §2023:8.4.3.2.2 brackets the arguments inside the parentheses and
    /// <c>F()</c> is the zero-argument spelling; only the resolved symbol tells a function from a data item, and
    /// a name that reached this resolver resolved to a data item. It is asked of the written group, before the
    /// subscript interpreter.</para></summary>
    private bool ScreenEmptyParentheses(WrittenReference reference, Core.SubscriptPartContext group)
    {
        if (!IsEmptyGroup(group)) return false;
        // A probe never diagnoses; one report per written reference (ReportOnce).
        if (refs.Probing) return true;
        if (!refs.ReportOnce(reference)) return true;
        data.Edition.Error(DiagnosticArms.EmptyParenthesesOnDataReference.ParenthesesNothingInsideThemFollowDataReference, reference.Text);
        return true;
    }

    /// <summary>Whether a refused entry leaves open how many subscripts a reference to <paramref name="item"/> has
    /// (<see cref="DataItem.OccurrencesUndecidedBy"/>). The report at that entry then answers for the reference, whatever it writes.</summary>
    private bool CountIsUndecided(DataItem item) => data.Edition.NoteCauseReportedAtEntry(item.OccurrencesUndecidedBy);

    /// <summary>§2023:8.4.2.3.3 SR2 and SR3: the written subscript list against the item's dimensions, asked once
    /// per source reference and therefore on both sides of every statement. Returns
    /// <see langword="true"/> when the reference is rejected, so the caller returns null.
    /// <para><b>SR2</b>, "If a subscript is specified, the data description entry describing qualified-data-name-1
    /// or the conditional variable associated with qualified-condition-name-1 shall contain an OCCURS clause or
    /// shall be subordinate to a data description entry that contains an OCCURS clause", is
    /// <see cref="DataItem.IsTableElement"/>. <b>SR3</b> ("the number of subscripts shall equal the number of
    /// OCCURS clauses in the description of the table element being referenced") is
    /// <see cref="DataItem.SubscriptArity"/>.</para>
    /// <para>Both are decidable at compile time and are decided here: §2023:4.2.2 requires a compile-time mechanism, and the
    /// verdict is the same whichever side of a statement the reference stands on.</para>
    /// <para><b>SR5</b>, "Each table element reference shall be subscripted except when such reference appears"
    /// as a SEARCH subject, in a REDEFINES clause, in an OCCURS KEY IS phrase, in a SORT statement's KEY phrase or
    /// table subject, in a screen description entry's FROM/TO/USING phrase, or as a SUM clause addend. None of
    /// those seven contexts reaches this screen, which is why an omitted list is screened here too:
    /// the SEARCH subject resolves through <see cref="ReferenceResolver.ResolveTableOperand"/>, the SORT table subject and keys
    /// through the SORT binder's own data-description walk, and REDEFINES / OCCURS KEY / SUM through the data
    /// binder. The callers of this screen are <see cref="ReadSubscripts"/>, the constant entry's <c>LENGTH OF
    /// data-name-2</c> (<c>ConstantLengthOperand.BindConstantLength</c>) and the table(ALL) intrinsic argument.
    /// An omitted list is not left to <see cref="PlaceBuilder.PlaceForItem(DataItem, IReadOnlyList{Position})"/>, which builds no place and reports nothing.</para></summary>
    internal bool ScreenSubscriptArity(WrittenReference reference, DataItem item, int written)
    {
        // The SR5 boundary is a property of the entry points: the seven contexts that may omit a table element's
        // subscripts resolve through their own entries (see the summary), so every reference that reaches this screen is
        // outside them and SR5 applies with no exception.
        int arity = item.SubscriptArity;
        if (written == arity) return false;
        // A probe never diagnoses; one report per written reference (ReportOnce).
        if (refs.Probing) return true;
        if (!refs.ReportOnce(reference) || CountIsUndecided(item)) return true;
        string text = reference.Text;
        string subject = item.DisplayName;
        if (written == 0)
            data.Edition.Error(DiagnosticArms.TableElementNotSubscripted.TableElementDescriptionContainsSubordinateOccurs, text, subject,
                arity, arity == 1 ? "" : "s", arity == 1 ? "" : "s");
        else if (arity == 0)
            data.Edition.Error(DiagnosticArms.SubscriptOnNonTableItem.SubscriptWrittenWhoseDataDescriptionEntry, text, subject);
        else
            data.Edition.Error(DiagnosticArms.SubscriptCountMismatch.SubscriptWrittenDescriptionContainsOccursClause, text, written,
                written == 1 ? "" : "s", subject, arity, arity == 1 ? "" : "s");
        return true;
    }

    /// <summary>The written subscripts as an identity: the words of <paramref name="reference"/>'s subscript group, upper-cased (§2002:8.1.2)
    /// and separated by one space, a comma dropped as the separator it is (§2002:8.3.2 SR2); empty when none is written. Where a rule
    /// asks whether two references name the same element and a subscript is evaluated at run time, two references written with the same
    /// subscripts in the same words name the same element (the CONTROL footing's operand, §2002:13.16.55.2 SR10; the START key,
    /// §2002:14.8.37.2 SR5).</summary>
    internal static string WrittenIdentity(WrittenReference reference)
    {
        if (reference.SubscriptGroup is not { } group) return "";
        var words = ParseTreeWalk.Descendants(group).OfType<Antlr4.Runtime.Tree.ITerminalNode>()
            .Select(t => t.GetText()).Where(t => t != ",").ToList();
        if (words is ["(", .., ")"]) words = words[1..^1];
        return string.Join(" ", words.Select(w => w.ToUpperInvariant()));
    }

    /// <summary>The reference's subscript list as written: one token segment per subscript position, outermost
    /// first, read by the one <see cref="WrittenListReader.SegmentsOf"/> with the same declaration-informed '(' rule
    /// <see cref="InterpretSubscripts"/> uses, or <see langword="null"/> when the reference carries
    /// no subscript group at all.
    /// <para>The bound positions cannot answer the question this exists for. ISO §2023:14.9.37.3 SR8 and SR9 are rules
    /// about the source text of a SEARCH ALL subscript ("shall be subscripted by the first index-name associated
    /// with identifier-1 … The index-name subscript shall not be followed by a '+' or a '–'"), so they are asked of the
    /// written tokens.</para></summary>
    internal List<PositionSegment>? SubscriptSegments(WrittenReference reference) =>
        SubscriptSegmentsOf(reference.SubscriptGroup);

    /// <summary>True when any subscript of <paramref name="reference"/>, as written, names the index-name
    /// <paramref name="index"/>, the one reader for the two SEARCH rules that prohibit it: §2023:14.9.37.3 SR5's second
    /// sentence over the Format-1 VARYING identifier-2 ("shall not be subscripted by the first or only index-name
    /// specified in the INDEXED phrase … for identifier-1") and SR10's over a Format-2 WHEN operand.
    /// Asked of the source text for the reason <see cref="SubscriptSegments"/> gives. Index-names are user-defined words,
    /// compared case-insensitively (§2023:8.1.3.2 GR3a).
    /// <para>Matching is by declaration, not spelling: with two tables each <c>INDEXED BY IX</c>, a
    /// subscript <c>IX OF OTHER</c> names the other table's index and is legal here, so each written occurrence of
    /// the spelling is resolved (with the OF/IN qualifiers that follow it) and compared by identity.</para></summary>
    internal bool SubscriptNamesIndex(WrittenReference reference, IndexDeclaration index)
    {
        if (SubscriptSegments(reference) is not { } segs) return false;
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

    /// <summary>The <see cref="SubscriptSegments"/> split over an already-read subscript group (the caller has
    /// the <see cref="WrittenReference"/> in hand and need not walk the suffix tail a second time).</summary>
    [return: System.Diagnostics.CodeAnalysis.NotNullIfNotNull(nameof(group))]
    internal List<PositionSegment>? SubscriptSegmentsOf(Core.SubscriptPartContext? group) =>
        group is null ? null : WrittenListReader.SegmentsOf(group, ReadList(group.subscriptList));

    /// <summary><see cref="WrittenListReader.ReadByDeclarations"/> of a list of this unit: every '(' in it given to its owner, or the first
    /// one that has none.</summary>
    private readonly HashSet<Antlr4.Runtime.ParserRuleContext> _listsRead = new(ReferenceEqualityComparer.Instance);

    internal Core.SubscriptPartContext? ReadList(Func<Antlr4.Runtime.ParserRuleContext?> list) =>
        WrittenListReader.ReadByDeclarations(list, CannotBeSubscripted, _listsRead, data.Edition.Edition, data.CobolWords);

    /// <summary>The one declaration-informed <c>'('</c> predicate, the
    /// segmenter's question "does this name own the <c>'('</c> that follows it, or does that paren open a new
    /// subscript?", answered by §2023:8.4.2.3.3 SR2: a name that may carry a subscript owns its paren; a name that may
    /// not cannot, so the paren can only begin a parenthesized-expression subscript.
    /// <para>It is a named member, not a lambda at each call site, so that both callers,
    /// <see cref="SubscriptSegments"/> (the §2023:14.9.37.3 SR8/SR9 source-text reader) and
    /// <see cref="InterpretSubscripts"/> (the binding path), share the same declaration-informed '(' rule.</para>
    /// <para>Answers true only for a name that resolves to a data item on which no subscript may be written.
    /// An unresolved name answers false, it may be a function reference (<c>FUNCTION INTEGER (X)</c>), whose
    /// argument list must not be split from it, and so does a table element, which owns its paren.</para>
    /// <para>The question is asked of the whole qualified name. §2023:8.4.2.3.2 hangs the subscript list
    /// off <c>qualified-data-name-1</c>, so in <c>X (E OF T (1))</c> the paren belongs to <c>E OF T</c>; asking the
    /// last word alone would ask about <c>T</c>, a group that carries no OCCURS, and split <c>(1)</c> off as a second
    /// subscript of X.</para>
    /// <para>A function-pointer owns its paren too: with the word FUNCTION omitted (§2023:8.4.3.2.3 SR2) its name begins a
    /// function-identifier whose "parentheses shall be specified" (SR5), so the list is that function's arguments.</para></summary>
    internal bool CannotBeSubscripted(WrittenQualifiedName written) =>
        refs.Names.DataItemNamed(written) is { IsTableElement: false } item
        && !(item.Pic?.Category is PicCategory.FunctionPointer && written.Qualifiers.Count == 0);

    // ── Intrinsic-argument entries (ISO §2023:15.3; consumed by IntrinsicBinder) ─────────────────────────────────
    // The table(ALL) argument resolves its name and binds its non-ALL subscripts itself (it builds an enumeration,
    // not one place): this entry exposes the same subscript reading (BindSubscript) so argument references see
    // identical view/qualification/subscript semantics as every verb operand.

    /// <summary>Bind one written subscript to its typed <see cref="Position"/> (<see cref="BindSubscript"/>), or null
    /// when it cannot be bound (caller fails loud).
    /// <para><paramref name="indexNames"/> is required: a caller that binds a subscript
    /// owes §2023:8.4.2.3.3 SR4's association screen (<see cref="ScreenIndexNameAssociation"/>) for the index-names it
    /// wrote, and the collector is how the screen sees them.</para></summary>
    internal Position? BindIndexSegment(PositionSegment segment, List<IndexUse> indexNames) =>
        BindSubscript(segment, indexNames, out _);

    /// <summary>One subscript, screened then bound. The subscript's shape is screened once, before either route of the
    /// position binder: the direct walk and the materialization route both admit an index-name as any operand of the
    /// expression, so the one question "is the index-name the whole subscript, or the left operand of one + or - and an
    /// integer" is asked here, of the written position; then the position is bound by <see cref="PositionBinder.BindPosition"/>.
    /// A position that is no arithmetic expression has no such shape and goes straight to the position binder.</summary>
    private Position? BindSubscript(PositionSegment segment, List<IndexUse>? indexNames, out bool deferred)
    {
        // An index-name refused as an operand of an arithmetic expression is no index-name-1, so SR4 does not judge it. --permissive accepts it
        // and computes its occurrence number, and there SR4 still holds.
        if (segment.Operand?.arithmeticExpression() is { } expr && RefusesIndexNameSubscriptShape(expr) && !data.Edition.Permissive) indexNames = null;
        return refs.Positions.BindPosition(segment, SegmentPosition.Subscript, out deferred, indexNames);
    }

    /// <summary>True when one subscript segment is the bare word <c>ALL</c> (§2023:8.4.2.3.3 SR6): the one test, asked by
    /// the reference reader and the table(ALL) intrinsic argument alike.</summary>
    internal static bool IsAllSegment(PositionSegment segment) => segment.Operand is null && segment.Tokens is [{ Type: Core.ALL }];

    /// <summary>§2023:8.4.2.3.3 SR7, "ALL shall not be specified if qualified-condition-name-1 is specified": the subscript all of a
    /// condition-name is refused wherever the reference stands, so this rule is its report and not the list of the places SR6 admits
    /// ALL in (<see cref="PositionBinder"/>), which would send the reader to a function argument. <paramref name="item"/> is the conditional
    /// variable whose subscripts the condition-name takes (SR2). True: reported.</summary>
    private bool ScreenAllOfConditionName(WrittenReference reference, DataItem item, Core.SubscriptPartContext group)
    {
        if (WrittenQualifiedName.Of(reference) is not { } written || CobolNames.Same(written.Name, item.CobolName ?? "")
            || !item.Level88Entries.Any(c => CobolNames.Same(c.Name, written.Name)) || !SubscriptSegmentsOf(group).Any(IsAllSegment)) return false;
        data.Edition.Error(DiagnosticArms.NotASubscript.SubscriptAllWrittenConditionNameWrite, reference.Text, written.Name);
        return true;
    }

    /// <summary>Bind each subscript of the written list to its typed <see cref="Position"/>, outermost first; a
    /// segment that cannot be bound yields null (the caller fails loud).</summary>
    /// <param name="ctx">The parenthesized list as written.</param>
    /// <param name="indexNames">§2023:8.4.2.3.3 SR4's collector, the index-names used as subscripts, for
    /// <see cref="ScreenIndexNameAssociation"/> at the caller, which knows the table being referenced.</param>
    /// <param name="admitRightmostAll">True only for a Format-2 SORT table subject (§2023:8.4.2.3.3 SR6): a rightmost
    /// <c>ALL</c> is "equivalent to omitting the rightmost or only subscript", so the segment is dropped from the
    /// result rather than bound (<see cref="ReadSubscripts"/>).</param>
    /// <param name="rightmostAllWritten">Whether a rightmost ALL was written and dropped.</param>
    /// <param name="deferred">Whether a null answer is a deferral, not a refusal: a subscript's own operand is a deferred
    /// shape.</param>
    private List<Position>? InterpretSubscripts(
        Core.SubscriptPartContext ctx, List<IndexUse>? indexNames, bool admitRightmostAll, out bool rightmostAllWritten,
        out bool deferred)
    {
        deferred = false;
        rightmostAllWritten = false;
        var positions = new List<Position>();
        // Declaration-informed '(' splitting, through the one predicate (CannotBeSubscripted). A predicate answering only
        // §2023:8.4.2.3.3 SR2's first half would split off the '(' of a name subordinate
        // to an OCCURS (legally subscripted, and a legal arithmetic-expression-1 subscript under §2023:8.4.2.3.2 +
        // §2023:8.8.1.1 + §2023:8.4.3.1.2 Format 2) as an extra subscript.
        var segments = SubscriptSegmentsOf(ctx);
        if (admitRightmostAll && segments.Count > 0 && IsAllSegment(segments[^1]))
        {
            segments.RemoveAt(segments.Count - 1);
            rightmostAllWritten = true;
        }
        foreach (var seg in segments)
        {
            if (BindSubscript(seg, indexNames, out deferred) is not { } p) return null;
            positions.Add(p);
        }
        return positions;
    }


    /// <summary>§2023:8.4.2.3.2 writes a subscript as exactly <c>ALL | arithmetic-expression-1 | index-name-1 [{+|-} integer-1]</c>
    /// (the same three alternatives in §2002 and §2014, whose rules are §2002:8.4.1.2.3 and §2014:8.4.1.2.3's). An
    /// index-name is admitted as the whole subscript or as the left operand of one <c>+</c> or <c>-</c> and integer-1, an integer
    /// literal or the constant-name of one (§2023:13.10.3 SR2; <see cref="ScreenIntegerAfterIndexName"/>); it is no operand of arithmetic-expression-1 (§2023:8.8.1.1 names identifiers of numeric data items, numeric
    /// literals and ZERO), so <c>T (IX * 2)</c>, <c>T (J + IX)</c>, <c>T (IX + J)</c>, <c>T (IX + 1 + 1)</c>, <c>T (- IX)</c>
    /// and <c>T ((IX))</c> are refused (<see cref="IndexNameInArithmeticSubscriptError"/>). The 1985 edition's shape gate
    /// (<c>ExpressionConstructGate.CheckSubscriptPart</c>) already refuses every one of them, so this asks only where the 2002 subscript is.
    /// The screen runs on the written position, ahead of the direct walk and the materialization route, so both reach one verdict.
    /// Names inside a function argument or a nested subscript belong to that reference's own position. Returns whether an index-name stands
    /// where the format has none.</summary>
    private bool RefusesIndexNameSubscriptShape(Core.ArithmeticExpressionContext expr)
    {
        if (refs.Probing) return false;   // a probe never diagnoses
        bool arithmeticSubscript = ConstructRegistry.IsAvailable(data.Edition.Edition, Constructs.SubscriptArithmeticExpression2002);
        if (IndexNameSubscriptForm(expr) is { } form)
        {
            if (arithmeticSubscript && form.Integer is { } integer && FirstIndexNameOperand(form.Name) is not null) ScreenIntegerAfterIndexName(expr, integer);
            return false;
        }
        if (FirstIndexNameOperand(expr) is not { } dref) return false;
        if (arithmeticSubscript && refs.ReportOnce(dref))
        {
            using var _ = data.Edition.At(dref);
            IndexNameInArithmeticSubscriptError(WrittenSource.Of(dref), WrittenSource.Of(expr));
        }
        return true;
    }

    /// <summary>The name and the integer-1 of <c>name</c> and <c>name {+|-} integer-1</c>, the two shapes whose name may be an
    /// index-name (§2023:8.4.2.3.2's third alternative; whether it is one is not asked), or null for any other shape. Integer-1 is an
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
        return Cobol85OperandForms.SolePrimary(terms[1])?.dataReference() is { ChildCount: 1 } dref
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
            data.Edition.Error(DiagnosticArms.IntegerOperandSigned.UnsignedNoRuleFormatPermitsSign, where, integer.Subject);
        else
            data.Edition.Error(DiagnosticArms.IntegerOperandZero.NonzeroNoRuleFormatPermitsZero, where, integer.Subject);
    }

    /// <summary>The first <c>dataReference</c> operand of <paramref name="node"/> whose spelling is an index-name, found without
    /// descending into a function call, a subscript list or a reference modifier (their positions are their own), or null.
    /// The question is the symbol table's, diagnostic-free: which table an index-name belongs to is
    /// <see cref="ScreenIndexNameAssociation"/>'s, and the reference is resolved, and reported, by the walk or the materialization route.</summary>
    private Core.DataReferenceContext? FirstIndexNameOperand(IParseTree node)
    {
        switch (node)
        {
            case Core.DataReferenceContext dref:
                if (!WrittenListReader.IsNameToken(dref.Start)) return null;
                WrittenReference reference = dref;
                return reference.SubscriptGroup is null && !reference.IsReferenceModified && reference.PropertyObject is null
                    && data.Symbols.IdentifyIndexName(reference.Name, report: false) is not null
                    ? dref : null;
            case Core.FunctionCallContext or ITerminalNode:
                return null;
        }
        for (int i = 0; i < node.ChildCount; i++)
            if (FirstIndexNameOperand(node.GetChild(i)) is { } found) return found;
        return null;
    }


    /// <summary>§2023:8.4.2.3.3 SR4, the one consumer of the index→TABLE association on the reference side:
    /// "Index-name-1 shall correspond to a data description entry in the hierarchy of the table being referenced
    /// that contains an INDEXED BY phrase specifying that index-name."
    /// <para>§2023:14.9.39.4 GR1 builds the association ("Index-names are associated
    /// with a given table by being specified in the INDEXED BY phrase of the OCCURS clause for that table") and
    /// <c>DataItem.IndexNames</c> holds it; this screen reads it outside SEARCH, so
    /// <c>MOVE 77 TO E2(IX1)</c>, with IX1 the index of an unrelated table, is refused rather than written through that
    /// other table's occurrence number with no diagnostic at any stage.</para>
    /// <para>The rule is applied exactly as written: the index-name must appear in some entry of the referenced
    /// item's own hierarchy, SR4 says "in the hierarchy of the table being referenced", not "on the OCCURS level
    /// this subscript position selects", so a multi-dimensional reference that names its own table's indexes out
    /// of dimension order is not refused here. Reading the extra restriction in would reject source the standard
    /// admits.</para>
    /// <para>A REDEFINES / RENAMES view resolves to its own entry, and an index-name declared on the redefining
    /// entry is found through that entry's own hierarchy, no special case.</para></summary>
    internal void ScreenIndexNameAssociation(DataItem item, List<IndexUse> indexNames)
    {
        if (indexNames.Count == 0 || refs.Probing || item.OccurrencesUndecidedBy is not null) return;   // a probe never diagnoses
        foreach (var (t, decl) in indexNames)
        {
            if (DeclaredInHierarchy(item, decl)) continue;
            data.Edition.Error(DiagnosticArms.IndexNameNotInTable.SubscriptedIndexNameNotIndexedPhrase, item.DisplayName, t.Text);
        }
    }

    /// <summary>True when the resolved declaration <paramref name="decl"/> belongs to an entry of
    /// <paramref name="item"/>'s own hierarchy: the item itself or any containing entry (§2023:8.4.2.3.3 SR4's
    /// "hierarchy of the table being referenced"). By declaration identity, not spelling: with
    /// two tables each <c>INDEXED BY IX</c>, <c>EB(IX OF EA)</c> names the index of the other table, and a
    /// spelling test would pass it because EB's hierarchy also declares an IX.</summary>
    private static bool DeclaredInHierarchy(DataItem item, IndexDeclaration decl)
    {
        for (DataItem? e = item; e is not null; e = e.Parent)
            if (ReferenceEquals(e, decl.Table)) return true;
        return false;
    }


    /// <summary>§2023:8.4.2.3.2 / §2023:8.8.1.1 at an index-name inside a compound subscript, with the same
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
            data.Edition.Warning(DiagnosticArms.IndexNameContext.AcceptedUnderPermissiveComputingOccurrenceNumber, what);
        else
            data.Edition.Error(DiagnosticArms.IndexNameContext.WriteIndexNameAloneIntegerSet, what, name);
    }
}
