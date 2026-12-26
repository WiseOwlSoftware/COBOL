// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>
/// Builds the <see cref="BoundProgram"/> of a unit from its parsed procedure division: it collects the procedure-names, runs the procedure
/// phase of the data division's clause operands, and binds the one pc space statement by statement through
/// <see cref="StatementBinder.BindStatement"/> (DESIGN §2). The backend renders the bound tree; it never walks the parse tree again.
/// </summary>
internal sealed class ProcedureDivisionBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The procedure phase of the data division's clause operands. The ONE guard in front of <see cref="ReportWriterBinder.BindReportGroupClauses"/>: bind the report-section
    /// clause expressions of the reports THIS unit declares, when it declares any. A program unit and a class's method
    /// roster both ask it, so no unit kind can forget the procedure phase of its own reports or of its DEFAULT and DESTINATION clauses.</summary>
    private void BindDeclaredDataClauses()
    {
        // The clause operands' run-time subscripts, read again over the settled storage before anything reads them.
        host.ClauseOccurrences.BindClauseOccurrences();
        if (ctx.Data.State.Reports.Declared.Count > 0) host.Rw.BindReportGroupClauses();
        // The operands and transfers of the screen records (ScreenTransferBinder); there are none unless the screen module is under construction.
        if (ctx.Data.State.Screens.Declared.Count > 0) new ScreenSection.ScreenTransferBinder(ctx, host).BindScreenRecords();
        // The DEFAULT and DESTINATION clauses' syntax rules: their operands are data references this phase resolves, asked
        // once per entry beside the report clauses, whether or not a VALIDATE statement reaches the entry.
        host.ValidationScreen.ScreenClauses();
    }

    /// <summary>Bind a program unit's PROCEDURE DIVISION into a <see cref="BoundProgram"/>.</summary>
    public BoundProgram Bind(Core.ProgramUnitContext program)
    {
        // Report-section PRESENT WHEN conditions + VARYING expressions (§2023:13.18.41/§2023:13.18.64) bind through the
        // procedure-phase binders (they resolve ordinary data references) — before statement binding, and even
        // for a PD-less unit (the report emission does not require a PROCEDURE DIVISION).
        // ⛔ AFTER the procedure-names are collected when there is a PROCEDURE DIVISION: a clause operand that names a
        // paragraph or section as a counter's qualifier is explained as a procedure-name only once the names exist.
        if (program.procedureDivision() is not { } pd)
        {
            BindDeclaredDataClauses();
            return new BoundProgram([]);
        }
        var raising = host.Raising.EcCollectPdRaising(pd);   // the PD-header RAISING list (§2023:14.2.1) — consumed by the GOBACK/EXIT SR2 check
        var table = ctx.Table;
        table.CollectParagraphs(pd);
        BindDeclaredDataClauses();

        var (bound, handlerBase) = BindPcSpace(enterMethod: null);   // a program unit has no method overlay
        return new BoundProgram(bound, table.EntryPc, table.Declaratives, ctx.EcState.BuildFeatures(),
            DebugSubjects: table.DebugSubjects.Count > 0 ? table.DebugSubjects : null,
            DebugTargets: table.DebugTargets.Count > 0 ? table.DebugTargets : null,
            DebugContentsWidth: table.DebugContentsWidth,
            DebugSubRegisters: table.DebugSubRegisters,
            F3HandlerBasePc: table.F3Handlers.Count > 0 ? handlerBase : null,
            F3HandlerOwners: table.F3Handlers.Count > 0 ? table.F3HandlerOwners : null,
            Raising: raising,
            Segments: table.SegmentsPerPc(bound.Count));
    }

    // ⛔ `OoScopeHint` IS GONE. It appended "names resolve METHOD-LOCALLY (§2023:11.7)" to the four
    //    unknown-procedure BoundUnsupported guards — a hint on a RUN-TIME abort that told the user WiseOwl COBOL had
    //    not implemented a feature. The hint survives where it belongs: on the compile-time diagnostic, composed
    //    once by ProcedureReferenceRules.RejectProcedureName from the ONE resolution's own method-scope fact, so no
    //    site can carry the hint without the report or the report without the hint.

    /// <summary>
    /// Bind a CLASS body: every method's paragraphs flatten into the class's ONE pc space (source order), each
    /// method holding its contiguous exit-bounded range — the emit-into-a-type spine's binding half. A method's
    /// DECLARATIVES (§2023:14.2.2 SR10 admits Format 1 in a method definition) are collected first,
    /// at the head of its range exactly as a program's are (§2023:14.2.3 GR1 — execution begins with the first
    /// nondeclarative procedure), so the method's slice is [DeclStartPc..EndPc] and its entry is EntryPc.
    /// </summary>
    public BoundProgram BindMethodRoster(OoClassSymbol cls, IReadOnlyList<OoMethodSymbol> roster)
    {
        // The report section of an object or factory binds its PRESENT WHEN / VARYING / SOURCE / SUM operands exactly
        // as a program unit's does, once, before any method body — a report operand is a written reference bound in the
        // PROCEDURE phase, and a class's methods are where that phase runs for it.
        BindDeclaredDataClauses();
        var used = new HashSet<string>(StringComparer.Ordinal);
        var methods = new List<BoundMethod>(roster.Count);
        var table = ctx.Table;
        // scope → owning method, so the appended Format-3 handler pc-ranges (keyed by their binding-time
        // OoMethodScope) map back to each method's OoMethodBinding for the per-method slice (design SSOT §9.10).
        var scopeToMethod = new Dictionary<OoMethodScope, OoMethodSymbol>();

        foreach (var m in roster)
        {
            if (m.PropertySubject is not null)
            {
                // A PROPERTY-clause-SYNTHESIZED accessor: no COBOL body exists — the emitter renders the
                // direct field read/write (D-P1; observably identical to the §2023:13.18.42.4 GR1/GR2 implicit
                // MOVE methods). It still occupies a roster slot (override/implements machinery applies).
                m.Binding!.EntryPc = table.Paragraphs.Count;
                m.Binding!.DeclStartPc = m.Binding!.EntryPc;
                m.Binding!.EndPc = table.Paragraphs.Count - 1;   // empty body by construction
                methods.Add(new BoundMethod(m.Name, m.ClrName, m.Binding!.EntryPc, m.Binding!.EndPc, []));
                continue;
            }
            // The method's DATA (LINKAGE → params-as-locals, LOCAL-STORAGE → locals, method-WS → statics) was
            // bound by OoDataBinder.BindMethodData before any body binds; here we link its name scope so the
            // per-pc switch below activates §2023:11.7.4 GR5 shadowing while this method's statements bind.
            var scope = new OoMethodScope { Data = m.DataScope, MethodName = m.Name, Formals = m.Binding!.Formals, Temporaries = m.Binding!.Temporaries };
            scopeToMethod[scope] = m;         // §9.10 — handler pc-ranges map back to this method via its scope
            ctx.CurrentMethodScope = scope;   // the COLLECTION cursor (AddParagraph registers method-locally)
            // …and its procedure-names are words of the METHOD's source element, declared in its own §2023:8.3.2.2 census,
            // released at the end of this iteration.
            using var declaring = ctx.Data.Oo.EnterMethodDeclarations(m);
            m.Binding!.DeclStartPc = table.Paragraphs.Count;
            m.Binding!.EntryPc = table.Paragraphs.Count;
            IReadOnlyList<BoundDeclarative> declaratives = [];
            if (ctx.Data.Oo.BodyOf(m) is { } pd)   // the body OoDataBinder.BindMethodData was handed
            {
                // The method's declaratives portion (§2023:14.2.1 Format 1; §2023:14.2.2 SR10): the declarative sections take
                // the pcs BELOW the method's entry, reached only through its USE selection or an explicit PERFORM
                // (§2023:14.9.49.3 SR4) — the program layout, one method at a time.
                declaratives = table.CollectMethodDeclaratives(pd, used);
                m.Binding!.EntryPc = table.Paragraphs.Count;
                // The program's walk, at the method's ENTRY pc set just above: unnamed lead sentences (§2023:14.4.3), then
                // paragraphs and sections, each a method-local name and a section a method-local pc range (with
                // per-method scopes the range cannot truncate or leak — trap #5).
                table.CollectNondeclaratives(pd, used);
            }
            m.Binding!.EndPc = table.Paragraphs.Count - 1;
            methods.Add(new BoundMethod(m.Name, m.ClrName, m.Binding!.EntryPc, m.Binding!.EndPc, declaratives));
        }
        ctx.CurrentMethodScope = null;

        // The program's per-pc pass (BindPcSpace) over the class's ONE pc space, with the method overlay: what a
        // method is as a source element enters while ITS pcs bind.
        OoMethodSymbol? raisingLoadedFor = null;
        var (bound, handlerBase) = BindPcSpace(enterMethod: mScope =>
        {
            if (!scopeToMethod.TryGetValue(mScope, out var mSym)) return null;
            // A method IS a source element (§2023:14.9.18.3 SR2/SR4, §2023:14.9.14.3 SR3/SR5 — "the procedure division
            // header of the source element containing this … statement"): ITS OWN header RAISING phrase is
            // the per-element state while ITS statements bind. ⛔ It is loaded HERE, in the per-pc pass where
            // statements bind — loading it in the roster-registration loop above, which binds no
            // statement, would check every method's GOBACK/EXIT RAISING against the LAST method's header
            // (measured: a class whose last method raised CS815 refused the first method's
            // `GOBACK RAISING` of a FACTORY OF CE815 its own header listed).
            if (!ReferenceEquals(raisingLoadedFor, mSym))
            {
                host.Raising.EcLoadPdRaising(mSym.Raising);
                raisingLoadedFor = mSym;
            }
            // §2023:11.9.4 GR1: a method's own OPTIONS model governs ITS body only — swapped in
            // for this pc's sentences (the binder reads ctx.Options per statement; statements bind in the per-pc
            // pass, not in the roster registration loop above) and restored after.
            return mSym.MethodOptions is { } mOpt ? ctx.Data.Procedure.Options.Push(mOpt) : null;
        });
        StampMethodHandlerSlices(handlerBase, table.F3HandlerMethods, scopeToMethod, roster);
        return new BoundProgram(bound, 0, null, ctx.EcState.BuildFeatures(), methods,
            F3HandlerBasePc: table.F3Handlers.Count > 0 ? handlerBase : null,
            F3HandlerOwners: table.F3Handlers.Count > 0 ? table.F3HandlerOwners : null);
    }

    /// <summary>⛔ THE ONE BIND OF A PC SPACE: the per-pc pass over <see cref="BinderContext.Table"/>'s collected
    /// paragraphs, which a program unit (<see cref="Bind"/>) and a class's method roster (<see cref="BindMethodRoster"/>) both ask,
    /// so a per-pc or per-pc-space rule is written once and no unit kind can skip it (a rule written per kind needs two copies). Per pc: the section, method scope, §2023:11.7.4 GR5 data shadowing and cursor enter as ONE scoped bind
    /// position (<see cref="BinderContext.EnterMethodScope"/>: in-section resolution and statement-location anchoring); the owning method's
    /// own per-element state enters through <paramref name="enterMethod"/> (null for a program unit, which has no method); every
    /// sentence binds; and the paragraph keeps its LAST executable statement's source line, the X3.23-1985 DEBUG-LINE of a FALL
    /// THROUGH trigger (VCR 7.17; read only when the debug facility is active, 0 for an empty paragraph). Then the
    /// exception-checking (Format-3) PERFORM handler pc-ranges are appended above the whole space (§2023:14.9.28.4 GR17;
    /// design SSOT §9.10), so <c>bound[HandlerBase + k]</c> is the k-th handler, the pc AddF3Handler stored on its
    /// BoundExceptionMatch; and §2023:14.9.28.3 SR8's out-of-line "under", the 1985 segmentation range rules
    /// and the control data items a USE BEFORE REPORTING procedure's PERFORMs change (COBOL9760) are asked once the whole space, handler
    /// paragraphs included, is bound, because a range anywhere in it may reach any
    /// paragraph.</summary>
    private (List<BoundParagraph> Bound, int HandlerBase) BindPcSpace(
        Func<OoMethodScope, Scoped<OptionsModel>.RestoreScope?>? enterMethod)
    {
        var table = ctx.Table;
        var bound = new List<BoundParagraph>(table.Paragraphs.Count);
        for (int i = 0; i < table.Paragraphs.Count; i++)
        {
            using var _ = ctx.EnterMethodScope(table.ParaSections[i], table.ParaMethods[i], i);
            using var methodState = table.ParaMethods[i] is { } method ? enterMethod?.Invoke(method) : null;
            var sentences = new List<IReadOnlyList<BoundStatement>>();
            foreach (var sentence in table.Paragraphs[i].Sentences) host.Intrinsic.ReadListsByDefinition(sentence);
            foreach (var sentence in table.Paragraphs[i].Sentences)
                sentences.Add(sentence.statement().Select(host.Statements.BindStatement).ToList());
            int lastLine = table.Paragraphs[i].Sentences
                .SelectMany(s => s.statement()).LastOrDefault() is { } last ? ctx.SourceLine(last) : 0;
            bound.Add(new BoundParagraph(table.Paragraphs[i].Cobol, sentences, lastLine, EndsSection: table.ParaSections[i]?.EndParagraphPc == i));
        }
        int handlerBase = bound.Count;
        bound.AddRange(table.F3Handlers);
        ctx.DecideBoundRangeRules(bound);
        host.Rw.WarnOfPerformedControlDataStores(bound);
        return (bound, handlerBase);
    }

    /// <summary>Stamp each method's contiguous Format-3 handler sub-range onto its <see cref="OoMethodBinding"/>
    /// (design SSOT §9.10). The class handler pc-space partitions into per-method runs in method order — a method's
    /// handlers are all appended while its paragraphs bind (the pc-order second bind loop). Asserts that invariant
    /// LOUDLY (a future reorder that breaks contiguity must fail here, never emit a mis-sliced dispatch).</summary>
    private static void StampMethodHandlerSlices(int handlerBase, IReadOnlyList<OoMethodScope?> handlerMethods,
        Dictionary<OoMethodScope, OoMethodSymbol> scopeToMethod, IReadOnlyList<OoMethodSymbol> roster)
    {
        if (handlerMethods.Count == 0) return;
        int k = 0;
        while (k < handlerMethods.Count)
        {
            var sc = handlerMethods[k];
            int start = k;
            while (k < handlerMethods.Count && ReferenceEquals(handlerMethods[k], sc)) k++;
            if (sc is null || !scopeToMethod.TryGetValue(sc, out var m)) continue;   // a program-unit handler (no method)
            if (m.Binding!.HandlerCount != 0)
                throw new InvalidOperationException(
                    $"Format-3 handler contiguity invariant violated: method '{m.DisplayName}' has a non-contiguous handler run "
                    + "(design SSOT §9.10 assumes per-method handler pc-ranges are appended consecutively)");
            m.Binding!.HandlerStartPc = handlerBase + start;
            m.Binding!.HandlerCount = k - start;
        }
    }
}
