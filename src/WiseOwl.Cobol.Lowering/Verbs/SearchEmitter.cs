// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ SEARCH AND SEARCH ALL AS EMIT-TREE NODES (kb/Work PB7251; DESIGN-emit-tree.md section 4). The statement is a label loop built of <see cref="Label"/> and <see cref="Goto"/> nodes,
/// the search index a <see cref="PlaceTree.IndexCellPlace"/> store and load, the table bound a <see cref="PlaceTree.CountRead"/> or a dynamic table's <c>Capacity</c>, and the
/// OCCURS DYNAMIC bracket a <see cref="Try"/> whose <c>finally</c> is the <c>ExitSearch</c> call. What the statement nests (the WHEN and AT END statements, the exception
/// condition's raise, the VARYING item's step) is written by its own emitter and closed as nodes (<see cref="StatementNodes"/>). A unit with no emit tree (an object-oriented
/// method) names its index and table through <see cref="SearchDoors"/>.
/// </summary>
internal sealed class SearchEmitter(EmitContext ctx, ConditionRenderer cond, SetEmitter set, ReceiverBracketEmitter brackets, IStatementSink statements, DebugTriggerEmitter debug, EcEmitter ec,
    DispatchState dispatch)
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>The search index and the table's bound, as the statement's expressions: the nodes of the unit's <see cref="PlaceTree"/>, or the unit's text where it has none.</summary>
    private readonly record struct Frame(EmitBuilder B, int Id, Func<EmitExpr> Index, Func<EmitExpr, EmitStmt> SetIndex, Func<EmitExpr> Bound);

    /// <summary>SEARCH (ISO §2023:14.9.37.4) — ONE frame, TWO lowerings, because the standard writes the scan twice.
    /// Format 1 is the serial search of GR3/GR4; Format 2 (SEARCH ALL) is the implementor-chosen search of GR9,
    /// whose index is bounded where Format 1's is not (see <see cref="SerialScan"/> / <see cref="AllScan"/>).
    /// Emitted as a LABEL loop — not a C# while — so a GO TO inside a WHEN/AT END body
    /// (`__pc = k; goto transfer`) leaves the DISPATCHER case, not a search loop (GR1 a)/b)1.: "If the execution of a
    /// procedure branching or conditional statement results in an explicit transfer of control, control is
    /// transferred in accordance with the rules for that statement"); a body that runs to completion jumps past
    /// the search.</summary>
    public void EmitSearch(BoundSearch s)
    {
        var b = dispatch.Builder;
        using var family = b.Family(EmitFamily.Search);
        int id = ctx.Names.NextSearch();
        // An OCCURS DYNAMIC table brackets the scan with EnterSearch/ExitSearch so a SET Format 14 on that same
        // table WHILE searching raises EC-FLOW-SEARCH (ISO §2023:14.9.39.4 GR31; data-model D9). A try/finally is required
        // because the WHEN/AT-END arms `goto __searchEnd` OUT of the scan — ExitSearch must run on every exit path.
        // The table is read ONCE into a local: a nested table's path is subscripted by the enclosing indices
        // identifier-1 writes, and a WHEN or AT END body that moves one of them must neither send
        // ExitSearch to another occurrence's table than EnterSearch marked nor move the scan bound under the scan.
        if (s.DynTable is not { } table)
        {
            StatementNodes.Put(ctx, Scan(s, Of(b, s, id, null)));
            return;
        }
        if (ctx.Tree is { } tree)
        {
            var value = tree.Places.PathValue(table, AccessDir.Sending);
            var local = b.NewLocal($"__searchTbl{id}", value.Type);
            var type = (GenericInstance)value.Type;
            EmitExpr Held() => b.Load(b.LocalAt(local));
            var scan = Scan(s, Of(b, s, id, () => b.Call(PlaceTree.Instance(RuntimeRefs.CobolDynTable_1.get_Capacity, type), Held())));
            StatementNodes.Put(ctx,
            [
                b.LocalDecl(local, value),
                b.Do(b.Call(PlaceTree.Instance(RuntimeRefs.CobolDynTable_1.EnterSearch, type), Held())),
                b.Try(b.Block(scan), [], b.Block(b.Do(b.Call(PlaceTree.Instance(RuntimeRefs.CobolDynTable_1.ExitSearch, type), Held())))),
            ]);
            return;
        }
        var (enter, capacity, exit) = SearchDoors.DynamicTable(ctx, b, table, id);
        StatementNodes.Put(ctx, [.. enter, b.Try(b.Block(Scan(s, Of(b, s, id, capacity))), [], b.Block(exit))]);
    }

    /// <summary>The statement's frame. The bound is the table's MAXIMUM occurrence count — or an occurs-depending table's CURRENT count, or (D9) a dynamic table's current
    /// <c>Capacity</c> (§2023:13.18.38.4 GR7/§2023:8.5.1.9.1), which <paramref name="capacity"/> is when the table is dynamic.</summary>
    private Frame Of(EmitBuilder b, BoundSearch s, int id, Func<EmitExpr>? capacity)
    {
        if (ctx.Tree is { } tree)
        {
            var cell = tree.Places.IndexCellPlace(s.IndexField);
            Func<EmitExpr> bound = capacity ?? (s.DependItem is { } dp ? () => AsLong(b, tree.Places.CountRead(dp)) : () => b.Constant(Long, s.Count));
            return new Frame(b, id, () => b.Load(cell), value => b.Do(b.Store(cell, value)), bound);
        }
        return new Frame(b, id, () => SearchDoors.Cell(b, s.IndexField), value => SearchDoors.Assign(ctx, b, s.IndexField, value),
            capacity ?? (s.DependItem is { } depend ? () => SearchDoors.Count(b, depend) : () => b.Constant(Long, s.Count)));
    }

    /// <summary>The count of an OCCURS DEPENDING ON item is read as the runtime's <see cref="Occurrence"/>, which the comparison with the <c>long</c> index takes through its implicit conversion.</summary>
    private static EmitExpr AsLong(EmitBuilder b, EmitExpr count) =>
        EmitTypeText.Same(count.Type, RuntimeRefs.Types.Occurrence) ? b.Convert(count, Long, ConversionKind.UserDefined, false, RuntimeRefs.Occurrence.op_Implicit_Occurrence_Returns_Int64) : count;

    /// <summary>The SEARCH statement's shared frame (ISO §2023:14.9.37.4): the EC-raise plumbing, the per-format scan, and the ONE AT-END emission every unsuccessful exit
    /// funnels into (GR1 b) — an ALL FORMATS rule, which is why it is shared).
    /// <para>⛔ THE SCAN ITSELF IS NOT SHARED, AND MUST NOT BE RE-MERGED. The standard writes the
    /// search twice — GR4 for Format 1 and GR9 for Format 2 — and the two texts DISAGREE about where the search
    /// index may be left: GR4 forms the new value first and repeats "unless the new value for the search index
    /// corresponds to a table element outside the permissible range of occurrence values", so an unsuccessful
    /// serial search ends with the index one past the table, while GR9 says of the Format-2 index "At no time is
    /// it set to a value that exceeds the value that corresponds to the last element of the table or is less than
    /// the value that corresponds to the first element of the table". One advance-then-test loop serving both gave
    /// SEARCH ALL the overshoot only Format 1 is licensed for, and the AT END phrase — part of this statement's own
    /// execution (GR1 b) 1.) — could then read outside the table through the search index.</para></summary>
    private ImmutableArray<EmitStmt> Scan(BoundSearch s, Frame f)
    {
        var b = f.B;
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        var atEnd = dispatch.LabelNamed($"__searchAtEnd{f.Id}");
        var end = dispatch.LabelNamed($"__searchEnd{f.Id}");
        var probe = dispatch.LabelNamed($"__search{f.Id}");
        // CA36 (ISO §2023:14.9.37.4 GR1b.2): when the AT END phrase is ABSENT and EC-RANGE checking is ON, a raised
        // EC-RANGE-SEARCH-INDEX/-NO-MATCH must transfer to an applicable exception-processing statement (a USE
        // AFTER EXCEPTION CONDITION declarative / Format-3 PERFORM WHEN) and, if control returns, to the end of the
        // SEARCH. Track which range EC was raised so the shared AT-END funnel can DISPATCH it. Emitted ONLY in that niche.
        bool dispatchEc = s.AtEnd is null && (s.CheckSearchIndex || s.CheckSearchNoMatch);
        Local? ecVar = dispatchEc ? b.NewLocal($"__searchEc{f.Id}", Text) : null;
        if (ecVar is not null) list.Add(b.LocalDecl(ecVar, b.Default(Text)));
        // ⛔ ONE EMISSION OF "THE SEARCH OPERATION IS UNSUCCESSFUL" — the test, the exception condition set under
        // its OWN checking gate, and the transfer to the AT-END funnel (GR1 b), an ALL FORMATS rule) travel
        // together. Each format's rule reaches it twice, with a different condition and a different EC, and
        // writing the three steps out per site is how one of them comes to be forgotten at a fifth.
        EmitStmt Unsuccessful(EmitExpr when, string ecName, bool checking)
        {
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            if (checking)
            {
                body.AddRange(StatementNodes.Written(ctx, b, () => ec.EmitConditionSet(ecName, "the search operation is unsuccessful (§2023:14.9.37.4 GR1 b))")));
                if (ecVar is not null) body.Add(b.Do(b.Store(b.LocalAt(ecVar), b.Constant(Text, ecName))));
            }
            body.Add(b.Goto(atEnd));
            return b.If(when, b.Block(body.DrainToImmutable()));
        }
        EmitExpr Above() => b.Binary(BinaryOp.Greater, f.Index(), f.Bound());
        EmitExpr Outside() => b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Less, f.Index(), b.Constant(Long, 1L)), Above());
        if (s.IsAll) AllScan(s, f, list, probe, Unsuccessful);
        else SerialScan(s, f, list, probe, Above, Outside, Unsuccessful);
        // the shared AT-END emission — every unsuccessful exit reaches it (emitted ONCE), then the search-end label.
        list.Add(b.Label(atEnd));
        // GR1b2: AT END absent + checking on → dispatch the raised range EC to an applicable USE declarative / F3
        // WHEN; >=0 = RESUME AT a procedure (the dispatcher transfer idiom — a `break` would be
        // captured by an inline PERFORM around the SEARCH); -1/-2/-3 (declarative ran / RESUME
        // NEXT / no handler) fall through to the end of the SEARCH (nonfatal — §2023:14.6.13.1.4 #3/#4).
        if (ecVar is not null)
        {
            var selection = StatementNodes.Written(ctx, b, () => ec.EmitSelection(ecVar.Name, terminate: null));   // EC-RANGE-SEARCH-INDEX / -NO-MATCH: both nonfatal (Table 13)
            list.Add(b.If(b.IsNull(b.Load(b.LocalAt(ecVar)), negated: true), b.Block(selection)));
        }
        bool terminated = false;
        if (s.AtEnd is { } at) list.AddRange(StatementNodes.List(ctx, b, statements, at, out terminated).Statements);
        if (!terminated) list.Add(b.Goto(end));
        list.Add(b.Label(end));
        return list.ToImmutable();
    }

    /// <summary>FORMAT 1 — the serial search, ISO §2023:14.9.37.4 GR4, with the GR3 index/VARYING augmentation.
    /// <list type="number">
    /// <item>The INITIAL setting decides admission: "If, at the start of the execution, the search index contains
    /// a value that corresponds to an occurrence number that is negative, zero, or greater than the highest
    /// permissible occurrence number for identifier-1, the search operation is unsuccessful, the
    /// EC-RANGE-SEARCH-INDEX exception condition is set to exist". The <c>&gt; bound</c> half is emitted at every
    /// edition; the <c>&lt; 1</c> half only when <see cref="BoundSearch.IndexBelowTableIsUnsuccessful"/> holds (from
    /// COBOL-2002, <c>DialectBehavior.SearchIndexBelowTableUnsuccessful</c>, VCR row 7.56): §1985:VI.6.22.4 GR2 tests the
    /// upper bound alone, so at <c>--std 85</c> the WHEN conditions are evaluated with the index below the table;
    /// the lower bound is then judged by the advance test below. Only the EC <c>Set</c> is checking-gated.</item>
    /// <item>None of the conditions satisfied → "the search index is incremented by one occurrence number", and
    /// with it (GR3 b)/c)) the VARYING operand: an index data item "incremented by the same amount as, and at the
    /// same time as, the search index", an integer data item "incremented by the value one at the same time".
    /// GR3 c) 1. — VARYING an index OF THIS TABLE — makes that index the search index itself, so it is the
    /// <c>IndexField</c> here and no separate augment exists.</item>
    /// <item>ADVANCE-THEN-TEST is the rule's own order and is licensed HERE ONLY: "The process is then repeated
    /// using the new index setting unless the new value for the search index corresponds to a table element
    /// outside the permissible range of occurrence values, in which case the search operation is unsuccessful,
    /// the EC-RANGE-SEARCH-NO-MATCH exception condition is set to exist". The new value is formed before it is
    /// judged, so an unsuccessful serial search leaves the index (and the in-step item) one past the table — a
    /// state GR4 contemplates in as many words. "Outside the permissible range" is either bound: §1985:VI.6.22.4 GR2b
    /// words the advance the same, so at <c>--std 85</c> an index that started below 0 is still below occurrence 1 after
    /// the increment and the search is unsuccessful; GR10's figure, which loops back to the "greater than" test only, "is
    /// not intended to dictate implementation" (kb/Work PB5302). From 2002 the start test leaves no index below 1 to
    /// increment, so the lower half is emitted only at 85. ⛔ Format 2 forbids exactly this; see
    /// <see cref="AllScan"/>.</item></list></summary>
    private void SerialScan(BoundSearch s, Frame f, ImmutableArray<EmitStmt>.Builder list, LabelRef probe, Func<EmitExpr> upper, Func<EmitExpr> outside,
        Func<EmitExpr, string, bool, EmitStmt> unsuccessful)
    {
        var b = f.B;
        // "Outside the permissible range of occurrence values" is either bound. GR4 (2002 on) judges the START value by it; §1985:VI.6.22.4
        // GR2 a) tests the upper bound alone, so at COBOL-85 an index below the table (left there by a PERFORM, §1985:VI.6.23.4 GR2)
        // starts the scan and the lower bound is judged only after an increment (GR2 b), kb/Work PB5302).
        list.Add(unsuccessful(s.IndexBelowTableIsUnsuccessful ? outside() : upper(), "EC-RANGE-SEARCH-INDEX", s.CheckSearchIndex));
        list.Add(b.Label(probe));
        list.AddRange(Whens(s, f));
        list.Add(f.SetIndex(b.Binary(BinaryOp.Add, f.Index(), b.Constant(Long, 1L))));
        // §2023:14.9.37.4 GR3b: identifier-2 is incremented with the search index, so an object-property identifier-2 is SET with each
        // increment, before the next WHEN evaluation can read it.
        if (s.AlsoVaried is { } also)
            list.AddRange(StatementNodes.Written(ctx, b, () => brackets.Receive(also, () => set.AugmentSetTarget(also, down: false, new NumX(b.Constant(new PrimitiveType(Primitive.Int32), 1), 0), "SEARCH VARYING"))));
        // The new value is judged against BOTH bounds (§2023:14.9.37.4 GR4; §1985:VI.6.22.4 GR2b words it the same). From 2002 the
        // start test admitted only an index at or above 1, so after an increment the lower half cannot hold and is not emitted; at
        // COBOL-85 an index that started below 0 is still below 1 after the increment and ends the search (kb/Work PB5302).
        list.Add(unsuccessful(s.IndexBelowTableIsUnsuccessful ? upper() : outside(), "EC-RANGE-SEARCH-NO-MATCH", s.CheckSearchNoMatch));
        list.Add(b.Goto(probe));
    }

    /// <summary>FORMAT 2 (<c>SEARCH ALL</c>) — ISO §2023:14.9.37.4 GR9, the search whose index the standard BOUNDS.
    /// <list type="number">
    /// <item>"The initial setting of the search index is ignored" — the scan's first probe is occurrence 1
    /// whatever the program left there, so a SET before the statement cannot change the outcome.</item>
    /// <item>"Its setting is varied during the search operation in a manner specified by the implementor" — the
    /// TECHNIQUE is latitude (GR9 opens "A non serial type of search operation may take place", a permission, not
    /// a requirement), and this implementation probes the occurrences in order.</item>
    /// <item>⛔ THE RANGE BOUND IS NOT LATITUDE. "At no time is it set to a value that exceeds the value that
    /// corresponds to the last element of the table or is less than the value that corresponds to the first
    /// element of the table" — unconditional, and binding on the unsuccessful exit too, since GR1 b) 1. makes the
    /// AT END phrase part of this statement's execution and a subscript written there reads through the search
    /// index. So the bound is tested BEFORE the advance: the index moves only onto an occurrence that exists.</item>
    /// <item>An EMPTY table (an occurs-depending or DYNAMIC current count of 0) has no permissible setting at all,
    /// so no probe is made: the search is unsuccessful at once with the index at 1, and GR9's bound — worded over
    /// a first and a last element — has no occurrence to name.</item></list>
    /// Format 2 has no VARYING phrase (§2023:14.9.37.2 Format 2), so <c>AlsoVaried</c> is null by construction and
    /// nothing is varied in step; Format 2 also cannot raise EC-RANGE-SEARCH-INDEX, because GR9 leaves it no
    /// initial setting to reject.</summary>
    private void AllScan(BoundSearch s, Frame f, ImmutableArray<EmitStmt>.Builder list, LabelRef probe, Func<EmitExpr, string, bool, EmitStmt> unsuccessful)
    {
        var b = f.B;
        list.Add(f.SetIndex(b.Constant(Long, 1L)));
        list.Add(unsuccessful(b.Binary(BinaryOp.Greater, f.Index(), f.Bound()), "EC-RANGE-SEARCH-NO-MATCH", s.CheckSearchNoMatch));
        list.Add(b.Label(probe));
        list.AddRange(Whens(s, f));
        list.Add(unsuccessful(b.Binary(BinaryOp.GreaterOrEqual, f.Index(), f.Bound()), "EC-RANGE-SEARCH-NO-MATCH", s.CheckSearchNoMatch));
        list.Add(f.SetIndex(b.Binary(BinaryOp.Add, f.Index(), b.Constant(Long, 1L))));
        list.Add(b.Goto(probe));
    }

    /// <summary>The WHEN arms of one probe — the ALL FORMATS half of the statement, so ONE emission serves both
    /// lowerings. ISO §2023:14.9.37.4 GR1: the SEARCH statement "tests conditions specified in WHEN phrases … to
    /// determine whether a table element satisfies these conditions", and "Any subscripting specified in a WHEN
    /// phrase is evaluated each time the conditions in that WHEN phrase are evaluated" — hence the conditions are
    /// built INSIDE the loop, once per probe. First true wins and the search is successful (GR1 a): the index
    /// "remains set at the occurrence number that caused a WHEN condition to be satisfied", which is exactly the
    /// value the loop holds, and a body that runs to completion jumps to the end of the SEARCH statement.</summary>
    private ImmutableArray<EmitStmt> Whens(BoundSearch s, Frame f)
    {
        var b = f.B;
        var end = dispatch.LabelNamed($"__searchEnd{f.Id}");
        // The conditions are evaluated at each probe; the phrase flag is set the first time one is (DebugTriggerPlanner.PlanPhrases).
        var phrases = debug.TakePhraseFlags();
        var arms = ImmutableArray.CreateBuilder<EmitStmt>();
        for (int k = 0; k < s.Whens.Count; k++)
        {
            var when = s.Whens[k];
            var test = ControlFlowDoors.Condition(b, phrases.Mark(k, cond.Render(when.Condition)));
            var then = StatementNodes.List(ctx, b, statements, when.Statements, out bool terminated);
            arms.Add(b.If(test, terminated ? then : b.Block([.. then.Statements, b.Goto(end)])));
        }
        return arms.ToImmutable();
    }
}
