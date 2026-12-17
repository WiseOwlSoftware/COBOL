// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>SEARCH and SEARCH ALL, still text (the SEARCH family's): see <see cref="EmitSearch"/>.</summary>
internal sealed class SearchEmitter(EmitContext ctx, ConditionRenderer cond, SetEmitter set, ReceiverBracketEmitter brackets, IStatementSink statements, DebugTriggerEmitter debug, EcEmitter ec)
{
    /// <summary>SEARCH (ISO §2023:14.9.37.4) — ONE frame, TWO lowerings, because the standard writes the scan twice.
    /// Format 1 is the serial search of GR3/GR4; Format 2 (SEARCH ALL) is the implementor-chosen search of GR9,
    /// whose index is bounded where Format 1's is not (see <see cref="EmitSerialScan"/> / <see cref="EmitAllScan"/>).
    /// Emitted as a LABEL loop — not a C# while — so a GO TO inside a WHEN/AT END body
    /// (`__pc = k; break;`) breaks the DISPATCHER case, not a search loop (GR1 a)/b)1.: "If the execution of a
    /// procedure branching or conditional statement results in an explicit transfer of control, control is
    /// transferred in accordance with the rules for that statement"); a body that runs to completion jumps past
    /// the search.</summary>
    public void EmitSearch(BoundSearch s)
    {
        var w = ctx.Writer;
        int id = ctx.Names.NextSearch();
        // An OCCURS DYNAMIC table brackets the scan with EnterSearch/ExitSearch so a SET Format 14 on that same
        // table WHILE searching raises EC-FLOW-SEARCH (ISO §2023:14.9.39.4 GR31; data-model D9). A try/finally is required
        // because the WHEN/AT-END arms `goto __searchEnd` OUT of the scan — ExitSearch must run on every exit path.
        // The table is read ONCE into a local: a nested table's path is subscripted by the enclosing indices
        // identifier-1 writes, and a WHEN or AT END body that moves one of them must neither send
        // ExitSearch to another occurrence's table than EnterSearch marked nor move the scan bound under the scan.
        if (s.DynTable is { } table)
        {
            string dyn = $"__searchTbl{id}";
            w.Line($"var {dyn} = {PlaceRenderer.RenderPath(table, AccessDir.Sending)};");
            w.Line($"{dyn}.EnterSearch();");
            using (w.Block("try")) EmitSearchScan(s, id, dyn);
            w.Line($"finally {{ {dyn}.ExitSearch(); }}");
        }
        else EmitSearchScan(s, id, null);
    }

    /// <summary>The SEARCH statement's shared frame (ISO §2023:14.9.37.4): the scan BOUND, the EC-raise plumbing, the
    /// per-format scan, and the ONE AT-END emission every unsuccessful exit funnels into (GR1 b) — an ALL FORMATS
    /// rule, which is why it is shared).
    /// <para>⛔ THE SCAN ITSELF IS NOT SHARED, AND MUST NOT BE RE-MERGED. The standard writes the
    /// search twice — GR4 for Format 1 and GR9 for Format 2 — and the two texts DISAGREE about where the search
    /// index may be left: GR4 forms the new value first and repeats "unless the new value for the search index
    /// corresponds to a table element outside the permissible range of occurrence values", so an unsuccessful
    /// serial search ends with the index one past the table, while GR9 says of the Format-2 index "At no time is
    /// it set to a value that exceeds the value that corresponds to the last element of the table or is less than
    /// the value that corresponds to the first element of the table". One advance-then-test loop serving both gave
    /// SEARCH ALL the overshoot only Format 1 is licensed for, and the AT END phrase — part of this statement's own
    /// execution (GR1 b) 1.) — could then read outside the table through the search index.</para>
    /// <para>The bound is the table's MAXIMUM occurrence count — or an occurs-depending table's CURRENT count, or
    /// (D9) a dynamic table's current <c>Capacity</c> (§2023:13.18.38.4 GR7/§2023:8.5.1.9.1). Extracted so a dynamic table can
    /// wrap it in an EnterSearch/ExitSearch try/finally.</para></summary>
    private void EmitSearchScan(BoundSearch s, int id, string? dynTable)
    {
        var w = ctx.Writer;
        string bound = dynTable is not null ? $"{dynTable}.Capacity"
            : s.DependItem is { } dp ? PlaceRenderer.CountRead(dp)
            : $"{s.Count}L";
        // CA36 (ISO §2023:14.9.37.4 GR1b.2): when the AT END phrase is ABSENT and EC-RANGE checking is ON, a raised
        // EC-RANGE-SEARCH-INDEX/-NO-MATCH must transfer to an applicable exception-processing statement (a USE
        // AFTER EXCEPTION CONDITION declarative / Format-3 PERFORM WHEN) and, if control returns, to the end of the
        // SEARCH. Track which range EC was raised so the shared AT-END funnel can DISPATCH it (mirror
        // EcEmitter.EmitOverflow's no-phrase dispatch). Emitted ONLY in that niche, so every other SEARCH is
        // byte-identical.
        bool dispatchEc = s.AtEnd is null && (s.CheckSearchIndex || s.CheckSearchNoMatch);
        string ecVar = $"__searchEc{id}";
        if (dispatchEc) w.Line($"string {ecVar} = null;");
        // ⛔ ONE EMISSION OF "THE SEARCH OPERATION IS UNSUCCESSFUL" — the test, the exception condition set under
        // its OWN checking gate, and the transfer to the AT-END funnel (GR1 b), an ALL FORMATS rule) travel
        // together. Each format's rule reaches it twice, with a different condition and a different EC, and
        // writing the three steps out per site is how one of them comes to be forgotten at a fifth.
        void Unsuccessful(string when, string ecName, bool checking)
        {
            using (w.Block($"if ({when})"))
            {
                if (checking)
                {
                    ec.EmitConditionSet(ecName, "the search operation is unsuccessful (§2023:14.9.37.4 GR1 b))");
                    if (dispatchEc) w.Line($"{ecVar} = \"{ecName}\";");
                }
                w.Line($"goto __searchAtEnd{id};");
            }
        }
        if (s.IsAll) EmitAllScan(s, id, bound, Unsuccessful);
        else EmitSerialScan(s, id, bound, Unsuccessful);
        // the shared AT-END emission — every unsuccessful exit reaches it (emitted ONCE), then the search-end label.
        w.Line($"__searchAtEnd{id}: ;");
        // GR1b2: AT END absent + checking on → dispatch the raised range EC to an applicable USE declarative / F3
        // WHEN; >=0 = RESUME AT a procedure (the dispatcher transfer idiom — a `break` would be
        // captured by an inline PERFORM around the SEARCH); -1/-2/-3 (declarative ran / RESUME
        // NEXT / no handler) fall through to the end of the SEARCH (nonfatal — §2023:14.6.13.1.4 #3/#4).
        if (dispatchEc)
            using (w.Block($"if ({ecVar} != null)"))
                ec.EmitSelection(ecVar, terminate: null);   // EC-RANGE-SEARCH-INDEX / -NO-MATCH: both nonfatal (Table 13)
        bool terminated = s.AtEnd is { } at && statements.EmitStatementList(at);
        if (!terminated) w.Line($"goto __searchEnd{id};");
        w.Line($"__searchEnd{id}: ;");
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
    /// <see cref="EmitAllScan"/>.</item></list></summary>
    private void EmitSerialScan(BoundSearch s, int id, string bound, Action<string, string, bool> unsuccessful)
    {
        var w = ctx.Writer;
        // "Outside the permissible range of occurrence values" is either bound. GR4 (2002 on) judges the START value by it; §1985:VI.6.22.4
        // GR2 a) tests the upper bound alone, so at COBOL-85 an index below the table (left there by a PERFORM, §1985:VI.6.23.4 GR2)
        // starts the scan and the lower bound is judged only after an increment (GR2 b), kb/Work PB5302).
        string upper = $"{s.IndexField} > {bound}";
        string outside = $"{s.IndexField} < 1 || {upper}";
        unsuccessful(s.IndexBelowTableIsUnsuccessful ? outside : upper, "EC-RANGE-SEARCH-INDEX", s.CheckSearchIndex);
        w.Line($"__search{id}:");
        EmitSearchWhens(s, id);
        w.Line($"{s.IndexField} += 1;");
        // §2023:14.9.37.4 GR3b: identifier-2 is incremented with the search index, so an object-property identifier-2 is SET with each
        // increment, before the next WHEN evaluation can read it.
        if (s.AlsoVaried is { } also) brackets.Receive(also, () => set.AugmentSetTarget(also, down: false, new NumX("1", 0), "SEARCH VARYING"));
        // The new value is judged against BOTH bounds (§2023:14.9.37.4 GR4; §1985:VI.6.22.4 GR2b words it the same). From 2002 the
        // start test admitted only an index at or above 1, so after an increment the lower half cannot hold and is not emitted; at
        // COBOL-85 an index that started below 0 is still below 1 after the increment and ends the search (kb/Work PB5302).
        unsuccessful(s.IndexBelowTableIsUnsuccessful ? upper : outside, "EC-RANGE-SEARCH-NO-MATCH", s.CheckSearchNoMatch);
        w.Line($"goto __search{id};");
    }

    /// <summary>FORMAT 2 (<c>SEARCH ALL</c>) — ISO §2023:14.9.37.4 GR9, the search whose index the standard BOUNDS.
    /// <list type="number">
    /// <item>"The initial setting of the search index is ignored" — the scan's first probe is occurrence 1
    /// whatever the program left there, so a SET before the statement cannot change the outcome.</item>
    /// <item>"Its setting is varied during the search operation in a manner specified by the implementor" — the
    /// TECHNIQUE is latitude (GR9 opens "A non serial type of search operation may take place", a permission, not
    /// a requirement), and this implementation probes the occurrences in order. The technique rests on no syntax
    /// rule and on no ordering guarantee: an unsequenced table is GR6's case, and a scan that finds a present
    /// element lands inside GR6 a) 1. (kb/Work <c>SearchBinder.BindSearchAll</c>).</item>
    /// <item>⛔ THE RANGE BOUND IS NOT LATITUDE. "At no time is it set to a value that exceeds the value that
    /// corresponds to the last element of the table or is less than the value that corresponds to the first
    /// element of the table" — unconditional, and binding on the unsuccessful exit too, since GR1 b) 1. makes the
    /// AT END phrase part of this statement's execution and a subscript written there reads through the search
    /// index. So the bound is tested BEFORE the advance: the index moves only onto an occurrence that exists.
    /// GR9's later "the final setting of the search index is undefined" forbids a PROGRAM to rely on which
    /// in-range occurrence is left — it does not license leaving the table. (An
    /// advance-then-test loop shared with Format 1 would park a five-occurrence table's index at 6, and
    /// <c>K(KX)</c> under AT END would then read storage outside the table.)</item>
    /// <item>An EMPTY table (an occurs-depending or DYNAMIC current count of 0) has no permissible setting at all,
    /// so no probe is made: the search is unsuccessful at once with the index at 1, and GR9's bound — worded over
    /// a first and a last element — has no occurrence to name.</item></list>
    /// Format 2 has no VARYING phrase (§2023:14.9.37.2 Format 2), so <c>AlsoVaried</c> is null by construction and
    /// nothing is varied in step; Format 2 also cannot raise EC-RANGE-SEARCH-INDEX, because GR9 leaves it no
    /// initial setting to reject.</summary>
    private void EmitAllScan(BoundSearch s, int id, string bound, Action<string, string, bool> unsuccessful)
    {
        var w = ctx.Writer;
        w.Line($"{s.IndexField} = 1;");
        unsuccessful($"{s.IndexField} > {bound}", "EC-RANGE-SEARCH-NO-MATCH", s.CheckSearchNoMatch);
        w.Line($"__search{id}:");
        EmitSearchWhens(s, id);
        unsuccessful($"{s.IndexField} >= {bound}", "EC-RANGE-SEARCH-NO-MATCH", s.CheckSearchNoMatch);
        w.Line($"{s.IndexField} += 1;");
        w.Line($"goto __search{id};");
    }

    /// <summary>The WHEN arms of one probe — the ALL FORMATS half of the statement, so ONE emission serves both
    /// lowerings. ISO §2023:14.9.37.4 GR1: the SEARCH statement "tests conditions specified in WHEN phrases … to
    /// determine whether a table element satisfies these conditions", and "Any subscripting specified in a WHEN
    /// phrase is evaluated each time the conditions in that WHEN phrase are evaluated" — hence the conditions are
    /// rendered INSIDE the loop, once per probe. First true wins and the search is successful (GR1 a): the index
    /// "remains set at the occurrence number that caused a WHEN condition to be satisfied", which is exactly the
    /// value the loop holds, and a body that runs to completion jumps to the end of the SEARCH statement.</summary>
    private void EmitSearchWhens(BoundSearch s, int id)
    {
        var w = ctx.Writer;
        // The conditions are evaluated at each probe; the phrase flag is set the first time one is (DebugTriggerPlanner.PlanPhrases).
        var phrases = debug.TakePhraseFlags();
        for (int k = 0; k < s.Whens.Count; k++)
        {
            var when = s.Whens[k];
            using (w.Block($"if ({DebugDoors.MarkText(phrases, k, cond.Render(when.Condition))})"))
            {
                if (!statements.EmitStatementList(when.Statements)) w.Line($"goto __searchEnd{id};");
            }
        }
    }

}
