// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The SEARCH / SEARCH ALL verb binder, producing a <c>BoundSearch</c>. The index cell is the one of the
/// table's own declaration (<c>DataItem.Indexes</c>); the bound of a dynamic-capacity table's scan comes from the
/// instance path <see cref="DynamicTablePath"/> builds, and every other table's bound is its declared count.</summary>
internal sealed class SearchBinder(BinderContext ctx, StatementBindContext host)
{
    private readonly SearchRules _rules = new(ctx.Edition);

    /// <summary>identifier-1, for both formats, resolved and screened in one place: Format 1
    /// and Format 2 print the same operand and are bound by the same three all-formats syntax rules.
    /// <para>The whole written reference is resolved by the ordinary §2023:8.4.2.2 resolution
    /// (<c>ReferenceResolver.ResolveTableOperand</c>), not reduced to its base word: qualifiers choose between tables of one name
    /// (<c>SEARCH E IN G2</c> with a table <c>E</c> in each of two groups), and subscripts and reference modifiers are seen, so
    /// that §2023:14.9.37.3 SR1-SR3 can be asked of them. The rules are <see cref="SearchRules"/>'.</para>
    /// <para>A dynamic-capacity table nested under other tables is bounded by one instance's CAPACITY. Its scan bound (§2023:8.5.1.9.1 current capacity) and its EnterSearch/ExitSearch bracket (§2023:14.9.39.4 GR31)
    /// are the <c>CobolDynTable</c> of one occurrence of the enclosing tables, and the statement names that occurrence
    /// in one of two places: identifier-1, which §2023:14.9.37.3 SR2 lets write the enclosing subscripts (read here, as the
    /// SORT table subject reads the same written subscripts), or (the spelling GR1 puts first and
    /// the standard's own suite writes) the WHEN phrases, whose first reference to the table names it
    /// (<see cref="DynamicTablePath"/>, after the phrases are bound).</para></summary>
    /// <param name="dref">identifier-1 as written.</param>
    /// <param name="verb">"SEARCH" or "SEARCH ALL".</param>
    /// <param name="bail">What to bind instead when this returns null: a <c>BoundRejected</c> after a reported syntax
    /// rule (the compile has already failed, ISO §2023:4.2.2 ¶2), or the deferral of an access path the one builder
    /// has not built.</param>
    /// <param name="written">The enclosing subscripts identifier-1 wrote for a table nested under other tables, outermost
    /// first; null when it wrote none (or the table is not nested).</param>
    /// <returns>The table identifier-1 names, or null.</returns>
    private DataItem? Identifier1(Core.DataReferenceContext dref, string verb, out BoundStatement bail,
        out IReadOnlyList<Position>? written)
    {
        bail = null!;   // assigned on each null return below: a refusal is put on the ledger only when it is one
        written = null;
        if (_rules.ResolveSearchTable(dref, verb, ctx.Refs) is not { } operand)   // fixed or dynamic
        {
            bail = BoundRejected.Reported(ctx.Edition);
            return null;
        }
        var table = operand.Item;
        if (table.SubscriptArity > 1 && operand.SubscriptCount == table.SubscriptArity - 1)
        {
            if (ctx.Refs.Subscripts.ReadTableSubjectSubscripts(dref, table, TableSubject.Search, out var subscripts) is { } answer)
            {
                bail = answer.Refusal(ctx.Edition);
                return null;
            }
            written = subscripts;
        }
        return table;
    }

    /// <summary>What the WHEN phrases say about the enclosing occurrence of a nested table: the occurrence their first reference to the table
    /// names, or null, and whether a WHEN condition has an error, in which case null does not mean that no phrase names one.</summary>
    private readonly record struct WhenOccurrence(EnclosingOccurrence? Named, bool ConditionInError);

    /// <summary>The access path of a dynamic-capacity table's instance, for the scan bound and the EC-FLOW-SEARCH
    /// bracket (ISO §2023:8.5.1.9.1, §2023:14.9.39.4 GR31): null for every other table, whose bound is a number
    /// the declaration holds. The enclosing occurrences are identifier-1's own subscripts when it wrote them, else the
    /// ones the WHEN phrases wrote (§2023:14.9.37.4 GR1: "The subscript that is used to determine the occurrence of each
    /// superordinate table to search is specified by the user in the WHEN phrases"); a table in no other table needs
    /// none. A nested table no phrase subscripts has no occurrence to bound the scan, which is reported
    /// (<see cref="SearchRules.SearchNestedDynamicWithoutOccurrence"/>) rather than guessed.</summary>
    private bool DynamicTablePath(Core.DataReferenceContext dref, string verb, DataItem table,
        IReadOnlyList<Position>? written, WhenOccurrence whens, out AccessPath? path,
        out IReadOnlyList<BoundStatement> prelude, out BoundStatement bail)
    {
        bail = null!;
        path = null;
        prelude = [];
        if (!table.IsDynamicTable) return true;
        var fromWhens = whens.Named;
        IReadOnlyList<Position>? enclosing = written ?? fromWhens?.Subscripts ?? (table.SubscriptArity == 1 ? [] : null);
        if (enclosing is null)
        {
            // A WHEN operand in error may be the reference that was to name the occurrence.
            if (!whens.ConditionInError) _rules.SearchNestedDynamicWithoutOccurrence(verb, dref, table);
            bail = BoundRejected.Reported(ctx.Edition);
            return false;
        }
        // A WHEN-named occurrence whose subscripts bear a function or an object property reads a temp the WHEN condition
        // stores only when it is evaluated, and the scan bound is read before that: the subscripts' own evaluation runs
        // first, in the order a per-evaluation window drains it - the property GETs, then the pre-ops.
        if (written is null && fromWhens is not null)
            prelude = host.Window.OperandSteps([.. host.PropertyAccess.OoReplayPropertyGets(fromWhens.PropertyOps), .. fromWhens.PreOps]);
        path = PlaceBuilder.BuildTablePath(table, enclosing);
        if (path is null)
        {
            bail = new BoundUnsupported($"{verb} of the dynamic-capacity table '{table.DisplayName}': "
                + DeferredShapes.Describe(DeferredShape.UnbuiltAccessPath));
            return false;
        }
        return true;
    }

    /// <summary>identifier-1 as the statement wrote it: the whole table (<c>PlaceBuilder.WholeTable</c>), the operand SEARCH explicitly
    /// references (X3.23-1985 USE FOR DEBUGGING general rule 5), under the enclosing occurrence the statement names,
    /// identifier-1's own subscripts, else the WHEN phrases' (§2023:14.9.37.4 GR1). A nested table whose statement names no enclosing
    /// occurrence is referenced in every occurrence of the tables around it. Null with <paramref name="bail"/> set when the place
    /// builder has no element access for the table.</summary>
    private TableAllPlace? WrittenTable(string verb, DataItem table, IReadOnlyList<Position>? written, EnclosingOccurrence? fromWhens,
        Antlr4.Runtime.IToken head, out BoundStatement bail)
    {
        bail = null!;
        if (ctx.Refs.WholeTable(table, written ?? fromWhens?.Subscripts ?? [], head) is { } whole) return whole;
        bail = new BoundUnsupported($"{verb} of the table '{table.DisplayName}': " + DeferredShapes.Describe(DeferredShape.UnbuiltAccessPath));
        return null;
    }

    /// <summary>The enclosing-occurrence subscripts the statement borrows from its WHEN phrases (<see cref="BoundSearch.WhenSubscripts"/>):
    /// the WHEN phrases' when identifier-1 wrote none, else none.</summary>
    private static IReadOnlyList<Position> Borrowed(IReadOnlyList<Position>? written, EnclosingOccurrence? fromWhens) =>
        written is null ? fromWhens?.Subscripts ?? [] : [];

    /// <summary>The OCCURS DEPENDING ON object that ends the search (<see cref="BoundSearch.DependItem"/>), screened as the implicit
    /// reference it is: a table whose object lies in a LINKAGE record the header does not admit is refused
    /// (<see cref="NameResolution.ScreenImplicitLinkageObjects"/>).</summary>
    private BoundSearch ScreenedDepending(Core.DataReferenceContext dref, BoundSearch search)
    {
        if (search.DependItem is { } depending) ctx.Refs.Names.ScreenImplicitLinkageObjects(dref, [depending]);
        return search;
    }

    /// <summary>The statement's reference to identifier-1 (<see cref="BoundSearch.Reference"/>): the first occurrence of the table in the
    /// enclosing occurrence identifier-1's subscripts name, whose location makes the tests every reference to the table makes. The scan
    /// reads the search index and the bound alone, so without it an enclosing subscript out of range (§2023:8.4.2.3.4 GR2), a based
    /// item whose address is NULL (§2023:13.18.5.4 GR3) and an omitted formal parameter pass unseen. Null for a dynamic-capacity table,
    /// whose instance (<see cref="DynamicTablePath"/>) the statement locates. Subscripts written in a WHEN phrase alone are that phrase's
    /// ("evaluated each time the conditions in that WHEN phrase are evaluated", §2023:14.9.37.4 GR1) and are not tested here: the table
    /// is then located in the first occurrence of each enclosing table.</summary>
    private Place? ReferenceOf(DataItem table, IReadOnlyList<Position>? written)
    {
        if (table.IsDynamicTable) return null;
        var enclosing = table.SubscriptLevels().SkipLast(1).ToList();
        if (written is null && enclosing.Any(static level => level.IsDynamicTable)) return null;
        Position first = new PositionConstant(1);
        return ctx.Refs.Places.ResolveItemAt(table, [.. written ?? [.. enclosing.Select(_ => first)], first]);
    }

    /// <summary>The SEARCH statement preceded by the pre-ops that fix the enclosing occurrence of a dynamic-capacity
    /// table (<see cref="DynamicTablePath"/>); the search itself when there are none.</summary>
    private static BoundStatement Preceded(IReadOnlyList<BoundStatement> prelude, BoundSearch search) =>
        prelude.Count == 0 ? search : new BoundSequence([new BoundSequence(prelude, RepeatsPhraseOperands: true), search]);

    /// <summary>The all-formats phrases both formats print identically (<c>[ AT END imperative-statement-1 ]</c>
    /// and the WHEN arms' <c>{ imperative-statement-2 | NEXT SENTENCE }</c> under an optional END-SEARCH) bound
    /// in one place so the two formats cannot disagree. §2023:14.9.37.3 SR4 is asked here
    /// for both formats. The AT END phrase is exactly the printed one: the NOT AT END phrase neither format
    /// prints is refused by the grammar, not by a helper here.
    /// A NEXT SENTENCE arm binds through the statement funnel, which admits it only as the whole arm
    /// (<see cref="StatementBinder.IsNextSentenceArm"/>).</summary>
    /// <param name="table">identifier-1's table; when it is a dynamic-capacity table nested under other tables the
    /// WHEN conditions are bound for the occurrence they name (<see cref="EnclosingOccurrenceReading"/>).</param>
    /// <param name="refused">The WHEN operands the Format 2 rules refused (<see cref="SearchAllFormat2Rules.Check"/>), empty in Format 1.</param>
    private (List<BoundStatement>? AtEnd, List<BoundSearchWhen> Whens, WhenOccurrence WhenEnclosing) Phrases(
        string verb, DataItem table, Core.ConditionalPhrasesContext phrases, ITerminalNode? endSearch,
        IReadOnlyList<(Core.ConditionContext Cond, Core.StatementBlockContext Arm)> whens,
        IReadOnlySet<Antlr4.Runtime.ParserRuleContext> refused)
    {
        _rules.CheckSearchEndSearchNextSentence(verb, endSearch, whens.Select(w => w.Arm));
        var (atEnd, _) = PhraseBlocks.Bind(phrases, ConditionalPhraseFamily.AtEnd, b => host.Statements.BindBlocks([b]));
        // A WHEN condition re-evaluates on every scan pass, §2023:14.9.37.4 GR1, "Any subscripting specified in a
        // WHEN phrase is evaluated each time the conditions in that WHEN phrase are evaluated", over GR4's "The
        // process is then repeated using the new index setting" (Format 1) and per probe of GR9's
        // implementor-specified technique (Format 2), so a user-function reference inside it activates per
        // evaluation: the per-evaluation wrapper (§2023:8.4.3.2.4 GR1/GR6a; §2023:8.8.4.13 GR2).
        // A nested table's enclosing occurrence is named by the WHEN phrases (GR1): a dynamic-capacity table's scan is bounded by that
        // occurrence's capacity, and every nested table's whole-table operand (WrittenTable) is that occurrence's.
        bool nested = table.SubscriptArity > 1;
        EnclosingOccurrence? whenEnclosing = null;
        bool inError = refused.Count > 0;
        var bound = whens.Select(w =>
            {
                var udfMark = host.Window.Mark;
                BoundCondition condition;
                var occurrence = new EnclosingOccurrenceReading(table);
                int errors = ctx.Edition.ErrorCount;
                using (ctx.Resolving(nested ? ctx.Refs.Naming(occurrence) : ctx.Refs)) 
                    condition = host.Cond.BindCondition(w.Cond, new AbbrevCarry { RefusedOperands = refused });
                inError |= ctx.Edition.ErrorCount != errors;
                whenEnclosing ??= occurrence.Named;   // the first WHEN phrase that references the table names the occurrence
                var cond = host.Window.AttachPerEvaluation(condition, udfMark);
                return new BoundSearchWhen(cond, host.Statements.BindBlocks([w.Arm]));
            })
            .ToList();
        return (atEnd, bound, new(whenEnclosing, inError));
    }

    /// <summary>Bind a serial SEARCH (ISO §2023:14.9.37 Format 1). identifier-1 is resolved and screened by
    /// <see cref="Identifier1"/>; the scan uses the table's first index (§2023:14.9.37.4 GR3a), unless VARYING names
    /// another index of the same table, which then is the search index (GR3 c) 1.: "If index-name-1 is specified
    /// in the INDEXED BY phrase in the OCCURS clause associated with identifier-1, the index referenced by
    /// index-name-1 is the search index"); VARYING a different table's index (GR3 c) 2.) or a data item (GR3 b)
    /// increments that item in step with the search index.</summary>
    public BoundStatement BindSearch(Core.SearchStatementContext s)
    {
        using var atTable = ctx.Edition.At(s.dataReference());
        if (Identifier1(s.dataReference(), "SEARCH", out var bail, out var written) is not { } table) return bail;

        string searchIx = table.Indexes[0].Cell;   // the table's own first declaration
        BoundSetTarget? also = null;
        SetIndexTarget? varyingIndex = null;
        bool varyingRefused = false;   // the WHEN phrases are bound all the same, so each reports its own fault
        if (s.receivingIdentifier() is { } varying)   // the VARYING phrase
        {
            // identifier-2 is incremented: a receiving operand, so a format that is never one (SELF, NULL, an
            // address-identifier, a view) is refused by its own rule at the chokepoint.
            if (varying.dataReference() is not { } v)
            {
                _ = host.Receiving.ResolveReceiving(varying);
                return BoundRejected.Reported(ctx.Edition);
            }
            using var atVarying = ctx.Edition.At(v);
            if (host.Operand.IndexTargetOf(v) is { } vix)
            {
                if (table.Indexes.Any(d => d.Cell == vix.IndexField)) (searchIx, varyingIndex) = (vix.IndexField, vix);   // same table (GR3 c) 1.)
                else also = vix;                                                                                      // other table (GR3 c) 2.)
            }
            else if (host.Receiving.ResolveReceiving(v) is { } p)                                       // data item (GR3 b)
            {
                // §2023:14.9.37.3 SR5, both sentences: identifier-2 is a class-closed position ("a
                // data item whose usage is index or a data item that is an integer") screened by the one
                // operand-class screen; and it "shall not be subscripted by the first or only index-name" of
                // identifier-1, whose occurrence would otherwise move with every step of the scan. Both are reported; the bind
                // stops at a refusal (§2023:4.2.2, the compile has failed).
                string text = WrittenSource.Of(v);
                bool admitted = OperandClassScreen.Screen(ctx.Edition, OperandPositions.SearchVaryingIdentifier, p, text);
                if (table.Indexes.Count > 0 && ctx.Refs.Subscripts.SubscriptNamesIndex(v, table.Indexes[0]))
                {
                    ctx.Edition.Error(DiagnosticArms.SearchVaryingOperand.SearchVaryingIdentifier2SubscriptedFirst, text,
                        table.IndexNames[0], table.DisplayName);
                    admitted = false;
                }
                varyingRefused = !admitted;
                ctx.Data.Procedure.ClaimInterleavedReceiver(p);   // SET with each increment, before the next WHEN reads it
                // §2023:14.6.4 GR7 (§1985:IV.4.3.8): identifier-2 is identified once, as the first operation of the statement. §2023:14.9.37.4 GR1 evaluates again
                // only the subscripting "specified in a WHEN phrase", so no WHEN is tested before identifier-2's subscript is, and each step increments the one item.
                var identification = new OperandIdentification(ctx.Data);
                also = new SetPlaceTarget(identification.Identify(p));
                identification.Queue();
            }
            else varyingRefused = true;   // the receiving chokepoint reported it, not a deferral
        }

        var (atEnd, whens, whenEnclosing) = Phrases("SEARCH", table, s.conditionalPhrases(), s.END_SEARCH(),
            [.. s.searchWhenClause().Select(wc => (wc.condition(), wc.statementBlock()))], FrozenSet<Antlr4.Runtime.ParserRuleContext>.Empty);
        if (varyingRefused) return BoundRejected.Reported(ctx.Edition);
        if (!DynamicTablePath(s.dataReference(), "SEARCH", table, written, whenEnclosing, out var dynTable, out var prelude, out bail))
            return bail;
        if (WrittenTable("SEARCH", table, written, whenEnclosing.Named, s.dataReference().Start, out bail) is not { } whole) return bail;
        return Preceded(prelude, ScreenedDepending(s.dataReference(), new BoundSearch(searchIx, whole, also, atEnd, whens, Borrowed(written, whenEnclosing.Named), ReferenceOf(table, written),
            DynTable: dynTable,   // EC-FLOW-SEARCH bracket (§2023:14.9.39.4 GR31)
            // §2023:14.9.37.4 GR4: an out-of-range initial index (SEARCH-INDEX) / a scan advancing off the end (NO-MATCH)
            // sets the nonfatal range EC when checking is enabled at the statement's line.
            CheckSearchIndex: ctx.EcState.Turn.Enabled("EC-RANGE-SEARCH-INDEX", null, s.Start.Line),
            CheckSearchNoMatch: ctx.EcState.Turn.Enabled("EC-RANGE-SEARCH-NO-MATCH", null, s.Start.Line),
            // §2023:14.9.37.4 GR4 vs §1985:VI.6.22.4 GR2: the lower bound of the start test is a 2002 rule.
            IndexBelowTableIsUnsuccessful: DialectBehaviors.IsActive(DialectBehavior.SearchIndexBelowTableUnsuccessful, ctx.Edition.Edition.Year),
            VaryingIndex: varyingIndex)));
    }

    /// <summary>Bind <c>SEARCH ALL</c> (ISO §2023:14.9.37 Format 2, the ordered-table search form). The initial index
    /// setting is ignored and this implementation scans from occurrence 1; both are inside the latitude
    /// §2023:14.9.37.4 GR9 grants ("A non serial type of search operation MAY take place. The initial setting of the
    /// search index is ignored. Its setting is varied during the search operation in a manner specified by the
    /// implementor") so a serial probe is one permitted technique, not a concession.
    /// <para>The latitude is the technique, not the range. The same rule's next sentence ("At no time is it
    /// set to a value that exceeds the value that corresponds to the last element of the table or is less than
    /// the value that corresponds to the first element of the table") is a hard bound on whatever technique is
    /// chosen, and it is why <c>SearchEmitter.AllScan</c> is a separate lowering from the Format-1
    /// serial scan rather than the same loop under a flag.</para>
    /// <para>The conformance argument for the technique does not rest on syntax rule 7. SR7 requires only that the OCCURS clause carry a KEY phrase: a requirement on the data
    /// description entry, saying nothing about how the data is ordered at run time. The proposition a search
    /// technique would need is §2023:14.9.37.4 GR5a) ("The contents of each key data item referenced in the WHEN
    /// phrase shall be sequenced in the table according to the ASCENDING or DESCENDING phrase"), and that is a
    /// condition the PROGRAM shall satisfy, never a guarantee the compiler may rely on: GR6 exists precisely to
    /// define behaviour when it is false, and GR6 a) 2. ends "It is undefined which of these alternatives
    /// occurs". A serial scan over unsequenced data therefore lands inside GR6 a)'s first alternative, which is
    /// an outcome the standard explicitly allows. The technique needs no syntax rule at all.</para>
    /// <para>SR7-SR13 are screened by <see cref="SearchAllFormat2Rules"/> (the one Format-2 operand model,
    /// COBOL1964-1966); bound onto the same <see cref="BoundSearch"/> node with <c>IsAll</c>, which selects the
    /// Format-2 lowering.</para></summary>
    public BoundStatement BindSearchAll(Core.SearchAllStatementContext s)
    {
        using var atTable = ctx.Edition.At(s.dataReference());
        if (Identifier1(s.dataReference(), "SEARCH ALL", out var bail, out var written) is not { } table) return bail;

        // The Format-2 operand rules (ISO §2023:14.9.37.3 SR7-SR13). Screened before the WHEN phrases
        // bind, so a violation is reported against the source's own operands rather than after whatever the
        // general condition binder made of them; the bind proceeds either way (§2023:4.2.2 ¶2, the indication is at
        // compile time, and one compile reports every violation it can see).
        // An operand refused here is reported once: the bind passes it over.
        var refused = new SearchAllFormat2Rules(ctx.Data, ctx.Refs, ctx.Phrases, host.Cond).Check(s, table);

        // Format 2 prints exactly one when phrase (its ellipsis is on the AND bracket), and the
        // grammar spells that, so there is one arm.
        var wc = s.searchAllWhenClause();
        var (atEnd, whens, whenEnclosing) = Phrases("SEARCH ALL", table, s.conditionalPhrases(), s.END_SEARCH(),
            [(wc.condition(), wc.statementBlock())], refused);
        if (!DynamicTablePath(s.dataReference(), "SEARCH ALL", table, written, whenEnclosing, out var dynTable, out var prelude, out bail))
            return bail;
        if (WrittenTable("SEARCH ALL", table, written, whenEnclosing.Named, s.dataReference().Start, out bail) is not { } whole) return bail;
        return Preceded(prelude, ScreenedDepending(s.dataReference(), new BoundSearch(table.Indexes[0].Cell, whole,
            AlsoVaried: null, atEnd, whens, Borrowed(written, whenEnclosing.Named), ReferenceOf(table, written), IsAll: true,
            DynTable: dynTable,   // EC-FLOW-SEARCH bracket (§2023:14.9.39.4 GR31)
            // SEARCH ALL forces the index to 1 (GR9 ignores the initial setting) so SEARCH-INDEX can never arise;
            // only an unsuccessful scan (incl. an empty table) sets EC-RANGE-SEARCH-NO-MATCH.
            CheckSearchIndex: false,
            CheckSearchNoMatch: ctx.EcState.Turn.Enabled("EC-RANGE-SEARCH-NO-MATCH", null, s.Start.Line))));
    }
}
