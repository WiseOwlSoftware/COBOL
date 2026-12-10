// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

/// <summary>
/// The EC exception-condition slice of the Roslyn backend (ISO/IEC 1989:2023 §2023:14.6.13;
/// CONDITIONS_EXCEPTIONS_DESIGN D9–D12 as-built): renders the per-statement guards a
/// <see cref="BoundEcChecked"/> wrapper carries, the RAISE/RESUME statements, and the GENERATED dispatch
/// machinery — <c>__EcDispatch</c> (the §2023:14.9.49.4 GR3c–g Format-3 selector over the program's USE AFTER
/// EXCEPTION CONDITION declaratives) and <c>__IoCheckEc</c> (the §2023:9.1.13.1 status→EC bridge). EVERY artifact here
/// is gated: a compilation group with no enabling TURN, no F3, no RAISE/RESUME/RAISING and no EXCEPTION-*
/// function emits byte-identical source to a pre-EC build (the zero-scaffolding invariant, SSOT §18.16).
/// <para><b>The dispatch result protocol</b> (shared by <c>__RunUse</c>/<c>__EcDispatch</c>/<c>__IoCheckEc</c>) is the
/// runtime's <see cref="DispatchResult"/>: every value is rendered by NAME (<c>DispatchResult.Normal</c>,
/// <c>ResumeNext</c>, <c>NoHandler</c>, <c>HandledNonfatal</c>, <c>NotNormal</c>) and every question a consumer asks
/// by PREDICATE (<c>IsTransfer</c>, <c>SuppressesFatal</c>, <c>TerminatesSortMerge</c>), never by a bare literal —
/// <c>DispatchResultProtocolDriftTests</c> pins that (kb/Work PB1122 Task A, PB1761). The values' meanings are
/// documented once, on <see cref="DispatchResult"/>.</para>
/// </summary>
internal sealed class EcEmitter(EmitContext ctx, EcState ecState, DispatchState dispatch, IStatementSink statements)
{
    /// <summary>The per-statement raise-site dispatch expression. When this unit has an exception-checking
    /// (Format-3) PERFORM (§2023:14.9.28), every raise site routes through <c>__EcPerform</c> — which consults the
    /// ambient F3-frame stack FIRST (GR17: a matching WHEN preempts the USE declaratives) and falls to
    /// <c>__EcDispatch</c> only on no-match. Otherwise the historical funnel: <c>__EcDispatch</c> when the unit has
    /// F3 declaratives, else the no-declarative constant. A non-F3-PERFORM unit emits byte-identical text.</summary>
    public string EcDispatchExpr(string ecNameExpr, string fileExpr) =>
        Selector is { } selector ? $"{selector}({ecNameExpr}, {fileExpr})" : $"{RuntimeApi.Access.DispatchResultNoHandler}";

    /// <summary>⛔ THE NODE TWIN OF <see cref="EcDispatchExpr"/> (kb/Work PB6902): the same selection, over the unit's own class <paramref name="self"/>, for a member the
    /// program shell declares as a node (<c>INonfatalSelector.NonfatalDispatch</c>). The two read the one choice (<see cref="Selector"/>), so they cannot disagree.</summary>
    public EmitExpr EcDispatchNode(EmitBuilder b, ModuleType self, EmitExpr ecName, EmitExpr file) =>
        Selector is { } selector
            ? b.Call(new MethodRef(self, selector, [SelectorText, SelectorText], SelectorResult, false, 0), b.Load(b.ThisAt(self)), ecName, file)
            : b.Constant(SelectorResult, DispatchResult.NoHandler);

    /// <summary>The selector method the unit's raise sites call (<c>__EcPerform</c> under a Format-3 PERFORM, else <c>__EcDispatch</c> under Format-3 declaratives), or null
    /// when it has neither and the answer is the no-declarative constant: the one choice <see cref="EcDispatchExpr"/> and <see cref="EcDispatchNode"/> state.</summary>
    private string? Selector => ctx.Element.UnitHasF3Perform ? "__EcPerform" : ctx.Element.UnitHasF3 ? "__EcDispatch" : null;

    private static readonly PrimitiveType SelectorText = new(Primitive.String);
    private static readonly PrimitiveType SelectorResult = new(Primitive.Int32);

    /// <summary>Does <see cref="EcDispatchExpr"/> render a real selector for this unit (rather than the
    /// no-declarative constant)? Asked by the two emissions that must AGREE with it and with each other: the
    /// <c>INonfatalSelector.NonfatalDispatch</c> override (ProgramEmitter — the runtime raise path's entry into the
    /// selection) and the RESUME landing the same path needs (<see cref="EmitGatesOrInner"/>). If one were
    /// emitted without the other a <c>RaiseResumeSignal</c> would have no landing site, so the condition is
    /// spelled ONCE here rather than at both (kb/Work PB367b).</summary>
    public bool UnitHasDispatchFunnel => ctx.Element.UnitHasF3 || ctx.Element.UnitHasF3Perform;

    /// <summary>The declarative scope a format 1 SORT registers with itself (<c>CobolSort.RegisterFormat1Sort</c>) for
    /// §2023:14.9.40.4 GR17 (kb/Work PB1177): the emitted <c>__useActive</c> exactly when this scope's <c>__RunUse</c> asks
    /// <c>CobolSort.AfterUseProcedure</c> — the EC-model form over at least one DECLARATIVE id
    /// (<c>DispatchEmitter.EmitRunUseBody</c>) — else null. Without an EC-model declarative no USE procedure of THIS
    /// scope can return having completed not normally (RESUME and the fatal-in-scope mark are EC-model facts, and EXIT
    /// PROGRAM, GOBACK and STOP unwind through the SORT statement's <c>finally</c>, which ends it), so the SORT has no
    /// own action to land — but it still registers, because another element's USE procedure can terminate it.</summary>
    public string? SortUseScope => ecState.Active && ctx.Element.DeclCount > 0 ? "__useActive" : null;

    /// <summary>The <c>__EcObjDispatch</c> invocation (or the no-declarative constant when this unit has no
    /// Format-4 declaratives) — the §2023:14.9.49.4 GR14 exception-OBJECT selector (the EC-OO wave).</summary>
    public string ObjDispatchExpr(string objExpr) =>
        ctx.Element.UnitHasF4 ? $"__EcObjDispatch({objExpr})" : $"{RuntimeApi.Access.DispatchResultNoHandler}";

    // ── The raise-site selection: ONE place for "select, land the RESUME, apply the fatal default" ────────────

    /// <summary>Emit the processing of an exception condition an emitted raise site has just set to exist: the
    /// §2023:14.9.49 / §2023:14.9.28 selection (<see cref="EcDispatchExpr"/>), the RESUME landing, and — for a FATAL
    /// condition — the default ISO §2023:14.6.13.1.3 GR5 and 7) prescribe: "If execution of the declarative completes
    /// normally the execution of the run unit is terminated abnormally", and with no handler at all "If checking
    /// for the exception condition is enabled, execution of the run unit is terminated abnormally as specified in
    /// 14.6.12". Only RESUME (NOTE 2 — <c>ResumeNext</c>, or a <c>IsTransfer</c> result the landing already took) lets
    /// execution continue; a nonfatal condition continues in every case (§2023:14.6.13.1.4 3)/4)).
    /// <para>⛔ THIS IS THE ONE PLACE THE FATAL DEFAULT IS DECIDED (kb/Work PB1549). Every emitted raise site used
    /// to spell <c>dispatch + ResumeTransfer</c> itself and was separately responsible for remembering the
    /// <c>if (r != -2) throw</c> after it; the SET … ADDRESS OF PROGRAM / FUNCTION raise sites (fatal
    /// EC-PROGRAM-NOT-FOUND, EC-FUNCTION-NOT-FOUND, EC-FUNCTION-PTR-INVALID) forgot, and a failed SET with checking
    /// on and no declarative CONTINUED the run unit while the CALL arm of the same condition terminated it.
    /// <c>EcRaiseSelectionDriftTests</c> pins that no emitter outside this class renders the selector.</para>
    /// </summary>
    /// <param name="ecNameExpr">The C# expression naming the raised level-3 exception-name.</param>
    /// <returns>The name of the C# <c>int</c> local holding the selection's <c>DispatchResult</c>, for a site whose NOT phrase must
    /// ask whether a handler ran (<c>DispatchResult.RanAHandler</c>; §2023:14.6.13.1.4 GR3).</returns>
    /// <param name="terminate">The C# statement that terminates the run unit (normally <see cref="FatalTermination"/>),
    /// or <c>null</c> for a NONFATAL condition. Prefer <see cref="EmitConditionRaise"/>, which takes the fatality
    /// from Table 13 instead of from the caller, whenever the name is known at compile time.</param>
    /// <param name="fatalWhen">An extra C# condition ANDed onto the fatal default, for a site whose name — and so its
    /// fatality — is chosen at run time (the GOBACK … RAISING pickup's propagated fatal flag).</param>
    public string EmitSelection(string ecNameExpr, string? terminate, string? fatalWhen = null)
    {
        var w = ctx.Writer;
        string r = $"__r{ctx.Names.NextEc()}";
        w.Line($"int {r} = {EcDispatchExpr(ecNameExpr, "\"\"")};");
        // The ONE landing — it unwinds by itself inside an operand-evaluation step (kb/Work PB892, PB1432).
        w.Line(dispatch.ResumeTransfer(r));
        if (terminate is null)
            return r;   // nonfatal: declarative completed / RESUME NEXT / no handler all continue (§2023:14.6.13.1.4 3)/4))
        string when = fatalWhen is null ? "" : $" && {fatalWhen}";
        // §2023:14.6.13.1.3 GR6 sits between 5) (a declarative ran: Normal terminates below) and 7): with NO handler (NoHandler) and
        // the element under >>PROPAGATE ON, the condition propagates as if GOBACK RAISING LAST EXCEPTION.
        if (PropagationReturn(ecNameExpr) is { } propagate)
            w.Line($"if ({r} == {RuntimeApi.Access.DispatchResultNoHandler}{when}) {propagate}   // no handler: automatic propagation (§2023:14.6.13.1.3 GR6; §2023:7.3.21.4 GR2)");
        w.Line($"if ({r} != {RuntimeApi.Access.DispatchResultResumeNext}{when}) {terminate}"
            + "   // fatal, not resumed → abnormal run-unit termination (§2023:14.6.13.1.3 GR5/7))");
        return r;
    }

    /// <summary>⛔ THE ONE RENDERING OF AUTOMATIC PROPAGATION of an unhandled fatal condition (ISO §2023:14.6.13.1.3 GR6); the
    /// §2023:7.3.21.4 GR2 effect of <c>&gt;&gt;PROPAGATE ON</c>; kb/Work PB1119): stage the condition as the LAST exception for
    /// the activator (<c>ExceptionState.StageAutomaticPropagation</c>, which excludes EC-FLOW-GLOBAL-EXIT and
    /// EC-FLOW-GLOBAL-GOBACK) and return as a GOBACK does — <c>ProgramReturn</c> from a called program or function,
    /// <c>MethodReturn</c> from a method. Null when the element being emitted is not under PROPAGATE ON (GR4's
    /// default), so an element without the directive emits byte-identical text. Its two callers are the fatal
    /// defaults: <see cref="EmitSelection"/> and the generated <c>__IoCheckEc</c> (the EC-I-O arm, which §2023:14.6.13.1.3
    /// 3) sends on to the same rules).</summary>
    private string? PropagationReturn(string ecNameExpr) => ctx.Element.Propagation switch
    {
        null => null,
        { InMethod: true } => $"if ({RuntimeApi.Access.ExceptionStateStageAutomaticPropagation}({ecNameExpr})) throw new MethodReturn();",
        _ => $"if (__asCalled && {RuntimeApi.Access.ExceptionStateStageAutomaticPropagation}({ecNameExpr})) throw new ProgramReturn();",
    };

    /// <summary>§2023:14.6.13.1.5's EXIT/GOBACK item 3 — the ACTIVATOR's automatic propagation of an exception OBJECT that
    /// no declarative took (kb/Work PB1119): "if a PROPAGATE ON directive is in effect for the activating runtime
    /// element, the exception is propagated as if a GOBACK statement with the RAISING LAST EXCEPTION phrase were
    /// specified in this activating runtime element", or with EXCEPTION EC-OO-EXCEPTION when the object is of no
    /// class or interface this element's PROCEDURE DIVISION header RAISING phrase specifies. Null when the element is
    /// not under PROPAGATE ON; then item 4 (the caller's EC-OO-EXCEPTION conversion) applies.</summary>
    public string? ObjectPropagationReturn(string objExpr)
    {
        if (ctx.Element.Propagation is not { } p) return null;
        // "as if a GOBACK statement with the RAISING LAST EXCEPTION phrase" — whose object status stages the object when
        // it is applicable and "EXCEPTION EC-OO-EXCEPTION, instead of LAST EXCEPTION" when no applicable class or
        // interface is specified in the header (the one SetPropagatingLast, item 1's test too).
        string applicable = ObjectApplicableTest(objExpr);
        return p.InMethod
            ? $"{{ {RuntimeApi.Access.ExceptionStateSetPropagatingLast}({applicable}); throw new MethodReturn(); }}"
            : $"if (__asCalled) {{ {RuntimeApi.Access.ExceptionStateSetPropagatingLast}({applicable}); throw new ProgramReturn(); }}";
    }

    /// <summary>⛔ §2023:14.6.13.1.5 EXIT/GOBACK item 1's test, rendered ONCE for items 1 and 3: is <paramref name="objExpr"/>
    /// "a) an object whose class is specified or whose class is a subclass of a class specified in the RAISING phrase of
    /// the procedure division header … or b) an object that implements an interface specified in" it. <c>false</c> when
    /// the element's header names no class or interface (<see cref="ElementEmissionScope.PdRaisingObjectCsTypes"/>), because then no
    /// object is applicable (kb/Work PB1121).</summary>
    public string ObjectApplicableTest(string objExpr) =>
        ctx.Element.PdRaisingObjectCsTypes.Count == 0
            ? "false" : $"{objExpr} is {string.Join(" or ", ctx.Element.PdRaisingObjectCsTypes)}";

    /// <summary>The standard terminate statement of <see cref="EmitSelection"/>: a <c>CobolFatalException</c>
    /// pre-marked <c>Dispatched</c> (one dispatch per raise — kb/Work PB75 — so an enclosing statement's guard lets
    /// it pass to the §2023:14.6.12 run-unit boundary instead of selecting a second time).</summary>
    public static string FatalTermination(string ecNameExpr, string reasonExpr) =>
        $"throw new CobolFatalException({ecNameExpr}, {reasonExpr}) {{ Dispatched = true }};";

    /// <summary>Set the compile-time-named level-3 condition <paramref name="ecName"/> to exist (§2023:14.6.13.1.1),
    /// with its fatality taken from Table 13 (<see cref="ExceptionCatalog"/>) — never from the caller. The status
    /// half of <see cref="EmitConditionRaise"/>, alone for a site whose own conditional phrase takes the condition
    /// (§2023:14.6.13.1.3 GR1 / §2023:14.6.13.1.4 GR1).</summary>
    public void EmitConditionSet(string ecName, string why)
    {
        var info = CataloguedLevel3(ecName);
        ctx.Writer.Line($"{RuntimeApi.Access.ExceptionStateSet}({CsLiteral(info.Name)}, {(info.IsFatal ? "true" : "false")});   // {why}");
    }

    /// <summary>Raise a compile-time-named level-3 condition at an emitted raise site whose checking is enabled:
    /// <see cref="EmitConditionSet"/> then <see cref="EmitSelection"/>, the fatal default applied exactly when
    /// Table 13 says the condition is fatal. The form every constant-name raise site uses, so "is this condition
    /// fatal?" is answered by the catalog rather than remembered per emitter.
    /// <para><paramref name="detailExpr"/> is a C# string expression naming what the condition was about, evaluated only
    /// on the fatal path and put in front of the standard termination reason (kb/Work PB2847: the SET … TO ENTRY and
    /// ADDRESS OF FUNCTION miss tells the user which name was not located and why, as the CALL arm's message does).</para></summary>
    public void EmitConditionRaise(string ecName, string why, string? detailExpr = null)
    {
        var info = CataloguedLevel3(ecName);
        EmitConditionSet(ecName, why);
        string name = CsLiteral(info.Name);
        string standard = $"{info.Name} was set to exist and not resumed (ISO 14.6.13.1.3 5)/7))";
        EmitSelection(name, info.IsFatal
            ? FatalTermination(name, detailExpr is null ? CsLiteral(standard) : $"{detailExpr} + {CsLiteral(" — " + standard)}")
            : null);
    }

    private static EcInfo CataloguedLevel3(string ecName) =>
        ExceptionCatalog.TryGet(ecName, out var info) && info.Level == 3
            ? info
            : throw new InvalidOperationException(
                $"'{ecName}' is not a catalogued level-3 exception-name (§2023:14.6.13.1.6 Table 13) — an emitter bug");

    /// <summary>Emit the statement an OPERAND-EVALUATION step was specified in (kb/Work PB892, PB1432) — the landing
    /// <see cref="DispatchState.ResumeTransfer"/> unwinds to from inside such a step. ISO §2023:14.9.33.4 GR2a.2 makes
    /// that statement the applicable one for a condition a function reference or an inline invocation propagates,
    /// GR2 a) 1. for one a §2023:15.4 subscript temporary store raises, and GR2 a) 3. makes it the LOWEST such
    /// statement, which is why every statement that drained a step carries its own
    /// landing: the nearest one catches. RESUME AT procedure-name transfers (GR3); RESUME AT NEXT STATEMENT falls
    /// out after the statement (GR2).
    /// <para>Only a unit whose selection machinery can return a RESUME emits the landing — the same
    /// zero-scaffolding reasoning as the nonfatal-gate landing in <see cref="EmitGatesOrInner"/>: with no
    /// <c>__EcDispatch</c>/<c>__EcPerform</c> and no <c>__EcObjDispatch</c> every pickup answers "no qualifying
    /// declarative" and nothing is ever thrown.</para></summary>
    public bool EmitActivationSite(BoundActivationSite site)
    {
        if (!ecState.Active || !(UnitHasDispatchFunnel || ctx.Element.UnitHasF4))
            return statements.EmitStatement(site.Inner);
        var w = ctx.Writer;
        int id = ctx.Names.NextEc();
        using (w.Block("try"))
            statements.EmitStatement(site.Inner);
        // A `goto` out of a catch CLAUSE is legal C#, so the landing uses the dispatcher-transfer idiom (PB405).
        w.Line($"catch (RaiseResumeSignal __as{id}) {{ {dispatch.ResumeTransfer($"__as{id}.TargetPc", "")} }}"
            + "   // RESUME after a condition an operand activation propagated: the statement it was specified in "
            + "(§2023:14.9.33.4 GR2 a) 2./3.; GR3)");
        return false;   // conservative: a RESUME may continue after a statement that otherwise transfers
    }

    /// <summary>RAISE identifier-1 (ISO §2023:14.9.29.4 GR2; §2023:14.6.13.1.5): set EXCEPTION-OBJECT, run the F4
    /// declarative if one matches (GR14 — GR3: F4 REPLACES the F1/F3 tiers for object raises), and in EVERY
    /// no-match/complete case continue with the next statement — a RAISE of an object is NEVER fatal by
    /// itself.</summary>
    public bool EmitRaiseObject(BoundRaiseObject ro)
    {
        var w = ctx.Writer;
        int id = ctx.Names.NextEc();
        w.Line($"{RuntimeApi.Access.ExceptionStateSetObject}({RuntimeApi.AsExceptionObject(PlaceRenderer.Read(ro.Source))});   // §2023:14.6.13.1.5 (1)/(2) — EXCEPTION-OBJECT + the status sentinel");
        w.Line($"int __r{id} = {ObjDispatchExpr($"{RuntimeApi.Access.ExceptionStateExceptionObject}")};");
        w.Line(dispatch.ResumeTransfer($"__r{id}"));
        w.Line($"// Normal/ResumeNext/NoHandler: declarative completed / RESUME NEXT / no match — continue after RAISE (§2023:14.9.29.4 GR2)");
        return false;   // the continue-after-RAISE path IS the normal exit (GR2 — never fatal by itself)
    }

    // The former EcStmtLoc/EcStmtLocExpr per-site (stmt, loc) baking is DELETED (kb/Work R14): the pair now
    // travels on the runtime's AMBIENT statement context, entered once per checked statement by
    // <see cref="EmitChecked"/> with exactly the WITH-LOCATION names (per-condition, R06's rule), and every
    // raise site — emitted OR runtime-internal — reaches it through the 2-argument ExceptionState.Set. One
    // rule, one place; the sites an emitter could never thread (SEARCH's range Sets, CONTINUE AFTER,
    // CobolString/CobolDynString/CobolTiming) answered 63 spaces under WITH LOCATION for exactly as long as
    // the two mechanisms coexisted.

    // ── The BoundEcChecked wrapper (the statement EC context + the EC-ARGUMENT-FUNCTION ambient gate) ────────

    /// <summary>The NONFATAL ambient per-statement EC gates — each rides a run-unit-scoped
    /// <c>ExceptionState.XxxChecking</c> flag its runtime raise site consults, set inside the statement's checking scope (no
    /// catch, no throw — nonfatal ⇒ the raise only records the last exception status). Fixed order for
    /// byte-stability of the generated wrapper (a statement enabling one emits exactly the pre-generalization
    /// output). The fatal twins (EC-ARGUMENT-FUNCTION) stay in <see cref="EmitArgOrPlain"/> — they need a catch.</summary>
    internal static readonly (string Ec, string Flag)[] NonfatalAmbientGates =
    [
        ("EC-DATA-CONVERSION", "DataConversionChecking"),   // §2023:15.19.4 RV1/r3 — CONVERT / DISPLAY-OF / NATIONAL-OF
        ("EC-BOUND-OVERFLOW", "BoundOverflowChecking"),     // §2023:8.5.1.9.6 GR1 — OCCURS DYNAMIC implicit growth
        ("EC-BOUND-SET", "BoundSetChecking"),               // §2023:14.9.39.4 GR30 — OCCURS DYNAMIC explicit SET (kb/Work PB460)
        // These two USED TO CARRY THEIR OWN, SECOND enablement mechanism — the ThruMember carrier was emitted
        // only under checking, and SetSize took a `checkStorage` argument — which put their raises outside the
        // engine's (flag, name) pair and therefore outside the §2023:14.6.13.1.4 #3 selection it runs (kb/Work PB367b).
        ("EC-RANGE-INVALID", "RangeInvalidChecking"),       // §2023:14.7.8 GR2 — an inverted alphanumeric/national THRU range
        ("EC-STORAGE-NOT-AVAIL", "StorageNotAvailChecking"),// §2023:14.9.39 F16 GR37/GR38 — a dynamic-length resize
        // The Report Writer's NONFATAL raise sites (kb/Work PB1247 / PB1130 / PB1188), all raised while a GENERATE or
        // TERMINATE produces the report. Each resumes where §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 put it — "at the next
        // report item, line, or report group, whichever follows in logical order": ReportGroupPresentation.PresentLine abandons
        // an overlapping LINE and, past the page limit, the rest of the GROUP; CobolReport.Place abandons an
        // overlapping ITEM; a page-width violation is truncated and printed as §2023:13.18.14.4 GR5 states outright.
        // EC-REPORT-NOT-TERMINATED is the CANCEL statement's, raised by ProgramTable.Cancel after the implicit CLOSE of a file with an
        // active report (§2023:14.9.5.4 GR9; §2023:14.9.6.4 GR5; kb/Work PB5685) — an explicit CLOSE decides it at compile time.
        ("EC-REPORT-NOT-TERMINATED", "ReportNotTerminatedChecking"),
        ("EC-REPORT-LINE-OVERLAP", "ReportLineOverlapChecking"),// §2023:13.18.35.4 GR3 — overlapping report lines (GENERATE / TERMINATE)
        ("EC-REPORT-PAGE-LIMIT", "ReportPageLimitChecking"),    // §2023:13.18.35.4 GR2 — a report group split between two pages
        ("EC-REPORT-COLUMN-OVERLAP", "ReportColumnOverlapChecking"),// §2023:13.18.14.4 GR4 — two printable items in one column
        ("EC-REPORT-PAGE-WIDTH", "ReportPageWidthChecking"),    // §2023:13.18.14.4 GR5 — a printable item past the page width
    ];

    /// <summary>Open the EC region of a NESTED SOURCE statement list — an IF branch, an inline-PERFORM body, an
    /// ON SIZE ERROR / AT END / INVALID KEY phrase, a SEARCH or EVALUATE arm, imperative-statement-1 or the
    /// FINALLY phrase of an exception-checking PERFORM. <see cref="EcState.Info"/> is the region of the ONE
    /// statement being emitted (§2023:7.3.25.4 GR6 keys enablement on the statement's own source LINE), and every
    /// member of such a list is a statement of its own that went through <c>StatementBinder.BindStatement</c>
    /// and therefore carries its own <see cref="BoundEcChecked"/> — or carries none, because nothing is enabled
    /// at ITS line. Leaving the enclosing statement's region ambient made "none" read as the enclosing region.
    /// <para>⛔ kb/Work PB441 measured what that cost: §2023:14.9.28.4 GR14 puts imperative-statement-5 inside the
    /// implicit <c>PUSH ALL</c> + <c>TURN OFF ALL</c> window, the binder's GR14 floor duly bound the FINALLY
    /// body with EC-ALL off — and the ADD inside it still emitted the EC-SIZE guard, because that guard is
    /// decided at EMIT time from this ambient region and imp-5 is emitted INLINE inside the PERFORM's own. The
    /// window was realized by two mechanisms (the bind-time floor and the run-time
    /// <c>ExceptionState.PushAllCheckingOff</c>) and a COMPILED-IN gate was inside neither. The boundary is
    /// here, at the ONE funnel every nested source statement list is emitted through, so every emit-time-gated
    /// family — EC-SIZE today, the next one automatically — sees the region of the statement it guards.</para>
    /// <para>A desugar's <c>BoundSequence</c> / <c>BoundImplicitSeries</c> steps are NOT such a list: they are
    /// parts of ONE source statement, emitted through <c>EmitStatement</c> directly, and they must keep the
    /// region their statement's wrapper opened.</para></summary>
    /// <para>⛔ The same boundary holds for the RUN-TIME flags (kb/Work PB891): the list opens a
    /// <see cref="EnterCheckingBaseline"/> scope, so a nested statement that enables nothing does not inherit the
    /// enclosing statement's standing flags (§2023:7.3.25.4 GR5 — a TURN inside a statement "applies to any succeeding
    /// statement … whether or not that succeeding statement is within the scope of the statement in which the
    /// TURN directive is specified").</para></summary>
    public EcRegionScope EnterNestedStatements() => new(ecState, EnterCheckingBaseline());

    /// <summary>The save/clear/restore of <see cref="EcState.Info"/> that <see cref="EnterNestedStatements"/>
    /// hands out, plus the run-time checking baseline it opened — a struct so the boundary costs no allocation on
    /// the statement path.</summary>
    internal readonly struct EcRegionScope : IDisposable
    {
        private readonly EcState _state;
        private readonly EcStatementInfo? _saved;
        private readonly CheckingScope _checking;
        internal EcRegionScope(EcState state, CheckingScope checking)
        {
            _checking = checking;
            _state = state; _saved = state.Info; state.Info = null;
        }
        public void Dispose() { _state.Info = _saved; _checking.Dispose(); }
    }

    // ── The ambient checking flags: ONE save/restore discipline (kb/Work PB891 / PB841) ─────────────────────
    //
    // Enablement belongs to the SOURCE TEXT of the executing statement (§2023:7.3.25.4 GR6), and the run-time
    // `ExceptionState.<Flag>` bits are how a raise site deep in the runtime learns it. So every change to them is a
    // SCOPE with a saved value, never a set/reset pair: a statement guard SAVES, sets its own flags, and RESTORES
    // (OpenGateFlags); and wherever control reaches OTHER source statements while a guard's flags stand, those
    // statements start from ALL-OFF (EnterCheckingBaseline) — a nested statement list, a procedure range run by a
    // PERFORM / SORT / MERGE (StatementEmitter.EmitProcedureRange), a USE procedure or F3 handler (__RunUse), a
    // method body (OoEmitter), and a CALL / function activation (the runtime's ProgramTable.CallProgram). The
    // emitter tracks statically whether any guard's flags are standing (EcState.FlagsStanding), so a statement list
    // that no flag guard encloses — every paragraph, every EC-free program — emits nothing at all.

    /// <summary>Open the flag scope of ONE statement guard: save the ambient checking state, set the flags this
    /// statement's own line enables, and (on dispose) emit the <c>finally</c> that restores the saved state. The
    /// caller emits the <c>try</c> block and any <c>catch</c> clauses between the two. An empty flag list is a no-op
    /// scope (the null-flag gates — EC-PROGRAM-NOT-FOUND, the EC-SIZE family — set nothing). kb/Work PB891: the former
    /// <c>finally { &lt;Flag&gt; = false; }</c> assumed the flag had been off; a guarded statement executed while an
    /// ENCLOSING statement's guard stood cleared that statement's enable, and a later raise site of the enclosing
    /// statement read "not enabled" (§2023:14.6.13.1.1: "if checking for an exception condition is not enabled, the
    /// exception condition will not be raised" — the converse holds for an enabled one).</summary>
    internal CheckingScope OpenGateFlags(IReadOnlyList<string> flags)
    {
        if (flags.Count == 0) return default;
        var w = ctx.Writer;
        string local = $"__ck{ctx.Names.NextEc()}";
        w.Line($"var {local} = {RuntimeApi.Access.ExceptionStateSaveChecking}();   // this statement's checking scope (§2023:7.3.25.4 GR6)");
        foreach (var f in flags) w.Line($"ExceptionState.{f} = true;");
        bool saved = ecState.FlagsStanding;
        ecState.FlagsStanding = true;
        return new CheckingScope(w, ecState, local, saved, block: false);
    }

    /// <summary>Open a checking scope at the BASELINE (every flag off) around code that runs OTHER source
    /// statements — but only when a statement guard's flags are statically standing here; otherwise the run-time
    /// state already IS the baseline and nothing is emitted. The scope emits its own <c>try { … } finally</c>.
    /// §2023:7.3.25.4 GR5/GR6 make each statement's enablement its own; §2023:14.9.28.4 GR14's implicit PUSH ALL + TURN OFF
    /// ALL around imp-2..imp-5 is one instance of this scope, not a separate mechanism.</summary>
    internal CheckingScope EnterCheckingBaseline()
    {
        if (!ecState.FlagsStanding) return default;
        var w = ctx.Writer;
        string local = $"__ck{ctx.Names.NextEc()}";
        w.Line($"var {local} = {RuntimeApi.Access.ExceptionStatePushAllCheckingOff}();   // other source statements: checking baseline (§2023:7.3.25.4 GR5/GR6)");
        w.Line("try");
        w.Line("{");
        w.Indent();
        ecState.FlagsStanding = false;
        return new CheckingScope(w, ecState, local, saved: true, block: true);
    }

    /// <summary>The emitted-text scope <see cref="OpenGateFlags"/> / <see cref="EnterCheckingBaseline"/> hand out;
    /// <c>default</c> is the no-op scope. Disposing it closes the block (baseline form) and emits the ONE restore.</summary>
    internal readonly struct CheckingScope : IDisposable
    {
        private readonly CodeWriter? _w;
        private readonly EcState? _state;
        private readonly string? _local;
        private readonly bool _savedStanding, _block;
        internal CheckingScope(CodeWriter w, EcState state, string local, bool saved, bool block)
        { _w = w; _state = state; _local = local; _savedStanding = saved; _block = block; }
        public void Dispose()
        {
            if (_w is null) return;
            if (_block) _w.CloseBrace();
            _w.Line($"finally {{ {RuntimeApi.Access.ExceptionStateRestoreChecking}({_local}); }}");
            _state!.FlagsStanding = _savedStanding;
        }
    }

    public bool EmitChecked(BoundEcChecked ec)
    {
        var prev = ecState.Info;
        ecState.Info = ec.Info;
        bool terminated;
        // The AMBIENT statement context (kb/Work R14): when any condition enabled at this statement carries
        // WITH LOCATION, the (Table-12 statement name, §2023:15.30.3 RV2 location) pair enters the runtime's ambient
        // slot together with the names it covers — §2023:15.32.3 RV1 is PER-CONDITION (R06), so a raise of an
        // uncovered name still answers spaces. Every raise site then reaches the pair through the 2-argument
        // ExceptionState.Set — SEARCH's range Sets, CONTINUE AFTER, the nonfatal gates, the runtime string /
        // storage sites — with no per-site threading. Save/restore (not set/clear), so a CALL inside the
        // statement restores this statement's context when the callee returns.
        // ⛔ FILE-SCOPED entries are EXCLUDED: WITH LOCATION on `EC-I-O-… FILE F1` is per-(name, FILE), which a
        // name set cannot express — a same-name raise on another file would wrongly stamp the pair. The I-O
        // path keeps its per-file __locMask channel through __IoCheckEc (R06), and its SetIo passes the pair
        // POSITIONALLY, which always wins over the ambient fallback.
        var locNames = ec.Info.Enabled.Where(e => e.WithLocation && e.File is null)
            .Select(e => e.Ec).Distinct().ToList();
        if (locNames.Count > 0)
        {
            var w = ctx.Writer;
            int id = ctx.Names.NextEc();
            string arr = string.Join(", ", locNames.Select(CsLiteral));
            w.Line($"var __ecs{id} = {RuntimeApi.Access.ExceptionStateEnterStatement}({CsLiteral(ec.Info.StatementName)}, "
                + $"{CsLiteral(ec.Info.Location)}, new[] {{ {arr} }});");
            // The context is part of the run-time checking state (CheckingFlags.Statement), so while it stands the
            // checking state is not the baseline: other source text reached from inside this statement (a PERFORMed
            // range, a nested statement list) opens one, whether or not a gate flag is set (kb/Work PB2745).
            bool standing = ecState.FlagsStanding;
            ecState.FlagsStanding = true;
            using (w.Block("try"))
                terminated = EmitGatesOrInner(ec);
            ecState.FlagsStanding = standing;
            w.Line($"finally {{ {RuntimeApi.Access.ExceptionStateExitStatement}(__ecs{id}); }}");
        }
        else
            terminated = EmitGatesOrInner(ec);
        ecState.Info = prev;
        return terminated;
    }

    /// <summary>The nonfatal ambient gates enabled at this statement ride a save/set/restore scope around whichever
    /// inner dispatch (the fatal-gated or the plain) the statement needs — plus the RESUME landing for the
    /// selection those gates' raise sites now run.
    /// <para>A nonfatal condition raised INSIDE the runtime selects its declarative there (§2023:14.6.13.1.4 #3,
    /// through <c>INonfatalSelector.NonfatalDispatch</c>), because the raise has no statement-level node an emitter
    /// could hang a dispatch on. A declarative that completes normally returns to the raise point and the
    /// statement finishes; a RESUME does not — §2023:14.9.33.4 GR2/GR3 transfer control OUT of the interrupted
    /// statement, and the runtime expresses that as a <c>ResumeSignal</c> it cannot itself land. This catch is
    /// that landing, and it is emitted with the gates because those gates are exactly the statements whose
    /// runtime raise sites are armed (kb/Work PB367b).</para></summary>
    private bool EmitGatesOrInner(BoundEcChecked ec)
    {
        var gates = NonfatalAmbientGates.Where(g => ec.Info.Enabled.Any(p => p.Ec == g.Ec)).ToList();
        if (gates.Count > 0)
        {
            var w = ctx.Writer;
            int id = ctx.Names.NextEc();
            using (OpenGateFlags([.. gates.Select(g => g.Flag)]))   // save / set / RESTORE — never reset (PB891)
            {
                using (w.Block("try"))
                    EmitArgOrPlain(ec);
                // Only a unit with F3 selection machinery can produce a RESUME here at all — with none,
                // NonfatalDispatch answers "no qualifying declarative" and nothing is thrown, so the catch would be
                // dead text in every such program (the zero-scaffolding invariant applies to what CAN happen).
                if (UnitHasDispatchFunnel)
                    // A `goto` out of a catch CLAUSE is legal C# (only a finally BLOCK may not be left that way), so
                    // the resume landing uses the same dispatcher-transfer idiom as every other raise site (PB405).
                    w.Line($"catch (RaiseResumeSignal __nr{id}) {{ {dispatch.ResumeTransfer($"__nr{id}.TargetPc", "")} }}"
                        + "   // RESUME out of a runtime-site nonfatal raise: AT procedure-name transfers (§2023:14.9.33.4 GR3), "
                        + "AT NEXT STATEMENT abandons the interrupted statement (GR2)");
            }
            return false;   // conservative: the inner dispatch may itself resume past a transfer
        }
        return EmitArgOrPlain(ec);
    }

    /// <summary>The FATAL ambient per-statement EC gates — each rides an <c>ExceptionState.XxxChecking</c> flag its
    /// runtime raise site consults; a raise throws <see cref="Runtime.Exceptions.CobolFatalException"/> which the
    /// statement guard catches for USE F3 dispatch (RESUME) else re-throws to terminate. Fixed order for
    /// byte-stability. (Nonfatal twins live in <see cref="EmitGatesOrInner"/>'s save/set/restore scope — they need no
    /// catch.) <c>ExceptionRaiseHelperDriftTests</c> reads BOTH tables: the flag named here for an exception-name
    /// is asserted to be the flag the runtime helper that raises that name actually reads (kb/Work PB676).</summary>
    internal static readonly (string Ec, string? Flag)[] FatalAmbientGates =
    [
        ("EC-ARGUMENT-FUNCTION", "ArgumentFunctionChecking"),   // §2023:15.3 — intrinsic argument/domain error
        ("EC-BOUND-REF-MOD", "BoundRefModChecking"),            // §2023:8.4.3.3.4 — ref-mod out of range / zero-length
        ("EC-DATA-NOT-FINITE", "FloatNotFiniteChecking"),       // §2023:14.6.13.2 GR3 — NaN/±Inf float sending operand
        ("EC-DATA-OVERFLOW", "FloatOverflowChecking"),          // §2023:14.9.25.4 GR6d.4a — MOVE overflows a float receiver / a floating-point edited one (D21/PB66)
        ("EC-DATA-INCOMPATIBLE", "DataIncompatibleChecking"),   // §2023:14.6.13.2 GR2 — a fixed-point numeric sending item whose content fails its numeric class condition (PB230); rule 4 — a de-editing MOVE from impossible edited content (D21/PB66)
        ("EC-RANGE-PERFORM-VARYING", "PerformVaryingChecking"), // §2023:14.9.28.4 GR3 — index-name varied from a non-positive item
        ("EC-DATA-PTR-NULL", "DataPtrNullChecking"),            // §2023:13.18.5.4 GR3 / §2023:14.9.39 F10 GR18 — NULL data-address
        ("EC-BOUND-PTR", "BoundPtrChecking"),                   // §2023:13.18.5.4 GR4 — address neither NULL nor valid
        ("EC-SIZE-ADDRESS", "SizeAddressChecking"),             // §2023:14.9.39.4 GR19 — a SET UP/DOWN BY amount that does not evaluate to an integer
        ("EC-RANGE-PTR", "RangePtrChecking"),                   // §2023:14.9.39.4 GR20 — the NEW ADDRESS outside the implementor data-pointer range (DOC-A.1-216; kb/Work PB465)
        ("EC-BOUND-SUBSCRIPT", "BoundSubscriptChecking"),       // §2023:8.4.2.3.4 GR2 — subscript outside 1..highest
        ("EC-BOUND-ODO", "BoundOdoChecking"),                   // §2023:13.18.38.4 GR7 — DEPENDING value outside int-1..int-2
        ("EC-RANGE-INSPECT-SIZE", "RangeInspectSizeChecking"),  // §2023:14.9.22.4 GR14/GR15/GR22 — an INSPECT operand pair of unequal size (kb/Work PB1126)
        ("EC-RANGE-INDEX", "RangeIndexChecking"),               // §2023:13.18.38.4 GR2 / §2023:14.9.39.4 GR2a.1 b + GR4 a) — an index driven outside the implementor range (kb/Work PB459)
        // The *-ARG-OMITTED trio — one rule per activated-element kind, raised at the formal's guarded reference
        // by OmittedFormal (kb/Work PB971); the binder queries exactly the current element's name.
        ("EC-PROGRAM-ARG-OMITTED", "ProgramArgOmittedChecking"),// §2023:14.9.4.4 GR12 — reference in a called program to an omitted formal (kb/Work PB133 wave C)
        ("EC-FUNCTION-ARG-OMITTED", "FunctionArgOmittedChecking"),// §2023:8.4.3.2.4 GR8 — the same reference in an activated function
        ("EC-OO-ARG-OMITTED", "OoArgOmittedChecking"),          // §2023:14.9.23.4 GR10 — the same reference in an invoked method
        ("EC-OO-RESOURCE", "OoResourceChecking"),               // §2023:16.2.1.2 GR2 — BASE's New could not create the object (kb/Work PB1524)
        ("EC-OO-CONFORMANCE", "OoConformanceChecking"),         // §2023:8.4.3.5.4 GR2–GR6 — an object-view's run-time conformance check (kb/Work PB1425)
        // ⛔ EC-PROGRAM-NOT-FOUND OF A program-address-identifier OPERAND (kb/Work PB1453): the raise site is
        // ProgramRegistry.EntryOfOperand, an unconditional fatal throw whose only switch is the carrying statement's
        // compile-time TURN state (PtrEmitter.ProgramAddressText renders `checkNotFound: true` exactly when this name
        // is enabled at the statement), so there is no ambient flag — the row gives the statement its try/catch and
        // the condition its way to a declarative. SET … TO ENTRY and a CALL argument raise it through their own
        // shapes (EmitSetEntry's in-statement selection; CobolCallException), which this catch never sees.
        ("EC-PROGRAM-NOT-FOUND", null),                         // §2023:8.4.3.13.4 GR4 — a program-address-identifier operand's locate miss
        // FLAGGED, as every condition whose raise site runs inside the guard (kb/Work PB6353): §2023:14.9.23.4 GR5 ("If identifier-1
        // is null, the EC-OO-NULL exception condition is set to exist and execution of the INVOKE statement is terminated") and
        // GR7b (the method is not found, or its activation's resources are not available) raise only when checking is enabled
        // at the INVOKE (§2023:14.6.13.1.1). The receiver guard (CobolObject.RequireNonNull), the universal dispatch's root
        // (CobolObject.__CobolInvoke) and the method's resource check (ActivationStack.RequireForMethod, at the head of the
        // method body, before the method's checking baseline opens) read the flag; unchecked, each terminates the run unit
        // with no condition raised, since a typed-native INVOKE has no receiver or method to proceed with.
        ("EC-OO-NULL", "OoNullChecking"),                       // §2023:14.9.23.4 GR5 — INVOKE on a null receiver
        ("EC-OO-METHOD", "OoMethodChecking"),                   // §2023:14.9.23.4 GR7b — method could not be located
        // FLAGGED too: §2023:14.9.23.4 GR7c raises only when checking is enabled in BOTH
        // elements, and this flag is how the ACTIVATOR's half reaches the callee's __CobolInvoke, which runs
        // synchronously inside the guard. The method's half is a compile-time literal (OoEmitter.OoUnivStop).
        ("EC-OO-UNIVERSAL", "OoUniversalChecking"),             // §2023:14.9.23.4 GR7c — universal-INVOKE conformance
        // The EC-EXTERNAL trio (kb/Work PB1138): FLAGGED for the same reason as EC-OO-UNIVERSAL — the flag IS
        // §2023:14.8.4.1's ACTIVATING-element half, read by every activation boundary before the activated element's
        // checking scope opens (ProgramTable.CallProgram for a CALL or function activation; the method prologue's
        // ExternalStore.DescribeAtMethodActivation for an INVOKE, §2023:14.9.23.4 GR7d). The catch arm takes the
        // method arm's CobolFatalException; a CALL's failure is a CobolCallException its own partition handles.
        ("EC-EXTERNAL-FORMAT-CONFLICT", "ExternalFormatConflictChecking"),   // §2023:14.8.4.3
        ("EC-EXTERNAL-DATA-MISMATCH", "ExternalDataMismatchChecking"),       // §2023:14.8.4.2
        ("EC-EXTERNAL-FILE-MISMATCH", "ExternalFileMismatchChecking"),       // §2023:14.8.4.4
        // kb/Work PB3338: FLAGGED for the same reason — Table 13's EC-FLOW-APPLY-COMMIT is the "Invocation of a runtime
        // element with an APPLY COMMIT clause in effect by a runtime element for which commit and rollback is not
        // permitted", the ACTIVATING element's condition (§2023:12.4.6.3.4 GR3/GR4). The CALL's guard sets the flag, the
        // activation boundary latches it before the callee's checking scope opens (ProgramTable.CallProgram), and the
        // clause's activation raises under the latch (TransactionControl.Activate).
        ("EC-FLOW-APPLY-COMMIT", "FlowApplyCommitChecking"),
        ("EC-FLOW-SEARCH", "FlowSearchChecking"),               // §2023:14.9.39.4 GR31 — capacity SET during a SEARCH
        ("EC-FLOW-USE", "FlowUseChecking"),                     // §2023:14.9.49.4 GR2 — a USE procedure re-entered while active (kb/Work PB368)
        // §2023:14.9.18.4 GR6 — a GOBACK executed within the RANGE of one of THIS program's GLOBAL declaratives
        // (kb/Work PB409). Before this row the name was a catalog entry with no raise site and no gate, so
        // `>>TURN EC-FLOW-GLOBAL-GOBACK CHECKING ON` was accepted and wired nothing — a green compile that read
        // as support.
        ("EC-FLOW-GLOBAL-GOBACK", "FlowGlobalGobackChecking"),  // §2023:14.9.18.4 GR6 — GOBACK in a global declarative's range
        // §2002:14.8.13.3 GR2 / §2014:14.9.13.3 GR2 — an EXIT PROGRAM, EXIT FUNCTION or EXIT METHOD executed within the range
        // of a global declarative of the same element. A row at EVERY edition is harmless: from 2023 no statement declares the
        // name (§2023 states no rule that sets it, DialectBehavior.FlowGlobalExitIsNeverSet), so no gate ever reads it.
        ("EC-FLOW-GLOBAL-EXIT", "FlowGlobalExitChecking"),
        // The sort-merge flow conditions (kb/Work PB349). Before these rows the three names were catalog entries
        // with no gate, no flag and no raise site, so `>>TURN EC-FLOW-RELEASE CHECKING ON` compiled clean and
        // wired nothing. Each rides a flag CobolSort's statement entry consults against the store's phase.
        ("EC-FLOW-RELEASE", "FlowReleaseChecking"),             // §2023:14.9.32.4 GR1 — RELEASE outside its SORT's input procedure
        // kb/Work PB3338 — the commit-and-rollback flow conditions, each read by TransactionControl at the statement's
        // entry. (EC-FLOW-APPLY-COMMIT's row is with the activation-boundary rows above.)
        ("EC-FLOW-COMMIT", "FlowCommitChecking"),               // §2023:14.9.7.4 GR2 — COMMIT under a recursive element or a SORT/MERGE
        ("EC-FLOW-ROLLBACK", "FlowRollbackChecking"),           // §2023:14.9.36.4 GR2 — ROLLBACK under a recursive element or a SORT/MERGE
        ("EC-FLOW-RETURN", "FlowReturnChecking"),               // §2023:14.9.34.4 GR1 — RETURN outside its SORT/MERGE's output procedure
        ("EC-SORT-MERGE-RETURN", "SortMergeReturnChecking"),    // §2023:14.9.34.4 GR3 — RETURN after the at end condition in the same output procedure
        // The sort-merge STATEMENT conditions (kb/Work PB1036). Before these rows the four names were catalog
        // entries with no flag and no raise site, so `>>TURN EC-SORT-MERGE CHECKING ON` wired nothing and a SORT
        // … GIVING an open file ran on with its declarative silent. Each rides a flag CobolSort consults at the
        // point its rule names; when the SORT/MERGE itself raised it, VerbDisposes hands the disposition to the verb.
        ("EC-SORT-MERGE-ACTIVE", "SortMergeActiveChecking"),    // §2023:14.9.40.4 GR10/GR13, §2023:14.9.24.4 GR8 — a SORT/MERGE/RELEASE/RETURN a running procedure may not execute
        ("EC-SORT-MERGE-FILE-OPEN", "SortMergeFileOpenChecking"),// §2023:14.9.40.4 GR9, §2023:14.9.24.4 GR7/GR12 — a USING/GIVING file already open
        ("EC-SORT-MERGE-RELEASE", "SortMergeReleaseChecking"),  // §2023:13.18.43.4 GR14/GR19, §2023:14.9.40.4 GR12b, §2023:14.9.24.4 GR7b — record size outside the SD's range
        ("EC-SORT-MERGE-SEQUENCE", "SortMergeSequenceChecking"),// §2023:14.9.24.4 GR6 — a MERGE USING file out of KEY order
        // The Report Writer's four statement-precondition conditions (kb/Work PB326). Each rides a flag its
        // runtime raise site in CobolReport consults; each is Table 13 Fatal, and each leaves the verb
        // unexecuted whether or not the raise happens (the standard states every lenient outcome outright).
        ("EC-FLOW-REPORT", "FlowReportChecking"),               // §2023:14.9.49.4 GR10 — RWCS verb inside a BEFORE REPORTING range
        ("EC-REPORT-ACTIVE", "ReportActiveChecking"),           // §2023:14.9.21.4 GR2  — INITIATE of an active report
        ("EC-REPORT-INACTIVE", "ReportInactiveChecking"),       // §2023:14.9.16.4 GR7 / §2023:14.9.46.4 GR1 — GENERATE/TERMINATE of an inactive report
        ("EC-REPORT-FILE-MODE", "ReportFileModeChecking"),      // §2023:14.9.21.4 GR3  — INITIATE with the connector not open OUTPUT/EXTEND
        // kb/Work PB1130 — a sum counter's size error (§2023:13.18.54.4 GR3, at the GENERATE that adds) and the presentation
        // of a counter whose size error indicator is set (GR4, at the GENERATE / TERMINATE that prints it). Unlike its
        // four neighbours the lenient outcome is not "the verb does nothing": the counter keeps the ADD-with-SIZE-ERROR
        // result and the printable item is spaces, whether or not the raise happens.
        ("EC-REPORT-SUM-SIZE", "ReportSumSizeChecking"),        // §2023:13.18.54.4 GR3 / GR4 — overflow of a sum counter
        // kb/Work PB1305 — a VARYING FROM/BY expression that evaluates to a noninteger value, raised by the compose of
        // the line that carries the counter (the GENERATE / TERMINATE that prints it). The lenient outcome is GR5's
        // undefined print-line content: the counter takes the value's integer part.
        ("EC-REPORT-VARYING", "ReportVaryingChecking"),         // §2023:13.18.64.4 GR5 — VARYING clause expression noninteger
        ("EC-BOUND-TABLE-LIMIT", "BoundTableLimitChecking"),    // §2023:14.9.39.4 GR30 — growth past the implementor max
        ("EC-ORDER-NOT-SUPPORTED", "OrderNotSupportedChecking"),// §2023:15.85.4 RV2 — STANDARD-COMPARE's ordering table / level unavailable
        ("EC-LOCALE-MISSING", "LocaleMissingChecking"),        // §2023:14.9.39.4 GR24 / §2023:8.2.1 — a locale not available (SET LOCALE; a named IS LOCALE sequence at use)
        ("EC-LOCALE-INVALID-PTR", "LocaleInvalidPtrChecking"), // §2023:14.9.39.4 GR21 — SET LOCALE through a pointer that holds no saved locale
        ("EC-LOCALE-INCOMPATIBLE", "LocaleIncompatibleChecking"),// §2023:8.8.4.2.11 / L6 — a locale comparison over an ill-formed operand
        ("EC-LOCALE-INVALID", "LocaleInvalidChecking"),        // §2023:8.2.1 — a locale operation over incomplete locale content (no culture data)
        ("EC-LOCALE-SIZE", "LocaleSizeChecking"),              // §2023:13.18.40.5 GR14 b — locale editing truncated a non-zero, non-suppressed character (PB64 T6)
        // ⛔ THE EC-SIZE FAMILY FOR NON-ARITHMETIC STATEMENTS (kb/Work PB75). §2023:14.7.5: the size error condition "may
        // occur as a result of … the evaluation of an arithmetic expression" — a condition, a function argument, a
        // subscript, an INVOKE argument — and without a SIZE ERROR phrase the level-3 EC-SIZE-* "is set to exist,
        // and processing proceeds as specified in 14.6.13.1.3". The raise sites are unconditional throws of
        // CobolSizeError (a CobolFatalException), so FLAG = null exactly as for EC-PROGRAM-NOT-FOUND; the entry gives such a
        // statement its try/catch so the condition reaches a USE declarative / PERFORM WHEN (#4/#5) or terminates
        // (#7). ARITHMETIC statements are EXCLUDED below (IArithmeticStatement): EmitArith owns their §2023:14.7.5 shape
        // (phrase, EC-SIZE handling, fatal default) and a second guard would dispatch the same condition twice.
        ("EC-SIZE-OVERFLOW", null),                             // §2023:14.7.5 cases 5/7 — an intermediate past its range
        ("EC-SIZE-UNDERFLOW", null),                            // §2023:14.7.5 cases 5/7 — a nonzero intermediate nearer to zero than its range (kb/Work PB4092: the row was missing, so the condition the checked binary64 operators raise reached no declarative)
        ("EC-SIZE-ZERO-DIVIDE", null),                          // §2023:14.7.5 case 2 — a zero divisor
        ("EC-SIZE-EXPONENTIATION", null),                       // §2023:14.7.5 case 1 — the exponentiation rules violated
        // The EC-SIZE family's one RUN-TIME reader is the report compose a GENERATE or TERMINATE runs, compiled outside
        // every statement: those two statements alone carry it there (ExceptionState.SizeOverflowChecking,
        // SizeUnderflowChecking and SizeTruncationChecking, one per name — EcState.SizeCheckRows), through this same
        // OpenGateFlags scope (ReportWriterEmitter.EmitPresenting, kb/Work PB4031, PB4092) — every other render and store
        // selects its kernel at compile time. These rows stay null-flagged.
        ("EC-SIZE-TRUNCATION", null),                           // §2023:14.7.4.3 GR7 / §2023:11.9.11.2 GR3d — a PROHIBITED-inexact intermediate
    ];

    /// <summary>The FLAGGED gates whose flag is an ACTIVATING-ELEMENT HALF, not a raise-site switch: "enabled in both the
    /// activating and activated" (§2023:14.8.4.1 for the EC-EXTERNAL trio, §2023:14.9.23.4 GR7c for EC-OO-UNIVERSAL), so the
    /// flag is read by an ACTIVATION BOUNDARY — <c>ExceptionEngine.ExternalActivatingMask</c> at the CALL boundary and
    /// a method prologue, a generated <c>__CobolInvoke</c> — and never by an <c>ExceptionEngine …Error</c> helper.
    /// Derived from <see cref="Binding.Model.ExternalConditions.Names"/> so a fourth checkable EC-EXTERNAL name
    /// joins by construction; <c>ExceptionRaiseHelperDriftTests</c> exempts exactly these from the helper census and
    /// asserts the EC-EXTERNAL flags' boundary reader instead (kb/Work PB1138).</summary>
    internal static readonly IReadOnlySet<string> ActivatingHalfGates =
        new HashSet<string>([.. Binding.Model.ExternalConditions.Names, "EC-OO-UNIVERSAL"], StringComparer.Ordinal);

    /// <summary>The inner EC dispatch of a checked statement: the fatal ambient gates enabled at it (with USE F3
    /// dispatch on the raise) or, when none is enabled, a plain statement emission. Wrapped by
    /// <see cref="EmitGatesOrInner"/> with the nonfatal gates when needed.</summary>
    private bool EmitArgOrPlain(BoundEcChecked ec)
    {
        // The fatal ambient gates enabled at this statement: intrinsic calls / ref-mod render inline inside
        // arbitrary expressions, so the guard wraps the STATEMENT and the runtime error sites consult the flag(s).
        // An ARITHMETIC statement owns its EC-SIZE family (EmitArith — kb/Work PB75), so those gates skip it.
        bool arithmetic = ec.Inner is IArithmeticStatement;
        var gates = FatalAmbientGates
            .Where(g => ec.Info.Enabled.Any(p => p.Ec == g.Ec)
                        && !(arithmetic && g.Ec.StartsWith("EC-SIZE-", StringComparison.Ordinal)))
            .ToList();
        if (gates.Count == 0)
            return statements.EmitStatement(ec.Inner);

        var w = ctx.Writer;
        int id = ctx.Names.NextEc();
        // One gate ⇒ the raised name is the literal (byte-identical to the pre-generalization output); two or more
        // ⇒ the actual __af.EcName drives the status/dispatch.
        string ecExpr = gates.Count == 1 ? CsLiteral(gates[0].Ec) : $"__af{id}.EcName";
        string nameTest = string.Join(" || ", gates.Select(g => $"__af{id}.EcName == {CsLiteral(g.Ec)}"));
        // save / set / RESTORE — never reset (kb/Work PB891); the null-flag gates set nothing, so they open no scope.
        using (OpenGateFlags([.. gates.Where(g => g.Flag is not null).Select(g => g.Flag!)]))
        {
            using (w.Block("try"))
                statements.EmitStatement(ec.Inner);
            // `!Dispatched`: a condition an INNER statement's guard already processed passes through to the boundary
            // (§2023:14.6.13.1.3 #7) — one dispatch per raise, not one per nesting level (kb/Work PB75).
            using (w.Block($"catch (CobolFatalException __af{id}) when (!__af{id}.Dispatched && ({nameTest}))"))
            {
                // §2023:14.6.13.1.1: "If checking for an exception condition is enabled and an exception status indicator
                // is set … the last exception status is set to indicate that exception condition." The guard only
                // exists where checking IS enabled, so the status is set here unconditionally. The §2023:15.32.3 RV2 /
                // §2023:15.30.3 RV2 operands come from the AMBIENT statement context (kb/Work R14 — EmitChecked entered
                // it with exactly the WITH-LOCATION names, so an uncovered name answers r1's spaces): one channel
                // for every raise site, in place of the per-site (stmt, loc) literals this call used to bake.
                w.Line($"{RuntimeApi.Access.ExceptionStateSet}({ecExpr}, true);");
                // Terminate by RETHROWING the caught condition (its runtime subtype and message intact), marked
                // dispatched so the enclosing guards let it pass. §2023:14.6.13.1.3 GR2: a condition the SORT/MERGE
                // statement raised itself is the verb's to dispose of — the statement is terminated and execution
                // continues after it (VerbDisposes; kb/Work PB1036), so on that guard the fatal default applies only
                // to an unmarked condition.
                EmitSelection(ecExpr, $"{{ __af{id}.Dispatched = true; throw; }}",
                    fatalWhen: VerbDisposes(ec.Inner, ctx.Data.DialectLevel) ? $"!__af{id}.RaisedBySortMerge" : null);
            }
        }
        return false;   // conservative: the catch can resume past an inner transfer
    }

    /// <summary>⛔ §2023:14.6.13.1.3 GR2 — "If the executed statement is a MERGE or SORT statement, then the rules for
    /// those statements apply" — precedes the declarative-then-terminate of 5) and the run-unit termination of 7).
    /// True for a SORT or MERGE statement's guard, whose catch then disposes of every condition the runtime marked
    /// <c>RaisedBySortMerge</c> by the verb: the applicable declarative runs, the statement is terminated and
    /// execution continues after it — the reading <c>__IoCheckEc(…, __verbRule: true)</c> applies to the implicit
    /// transfers' I-O statuses (docs/CONFORMANCE.md §3 D-SMA; kb/Work PB993). The mark, not the exception-name,
    /// decides, because the rule keys on the statement that EXECUTED: <c>CobolSort</c> sets it on whatever its
    /// statement entries raise (an EC-SORT-MERGE-* condition, an EC-LOCALE-* one from a locale-collated key), while a
    /// condition from a statement of an input or output procedure — or the same EC-SORT-MERGE names raised by a
    /// RELEASE or RETURN — arrives unmarked and keeps 5)/7).
    /// <para>⛔ ONLY FROM 2023 (kb/Work PB5612; VCR row 7.133, <see cref="DialectBehavior.SortMergeStatementDisposesItsFatalConditions"/>):
    /// §2014:14.6.12.1.2 and §2002:14.5.12.1.2 have no such item — a fatal exception condition runs the applicable declarative
    /// and "If execution of the declarative completes normally the execution of the run unit is terminated abnormally", so at
    /// <c>--std 2002</c> and <c>2014</c> the SORT/MERGE guard keeps the general fatal disposition like every other statement's.
    /// <see cref="SortEmitter"/>'s implicit-transfer hooks ask this one predicate too
    /// (<see cref="SortMergeDisposesFatalConditions"/>).</para></summary>
    internal static bool VerbDisposes(BoundStatement inner, int dialectLevel) =>
        inner is BoundSort or BoundMerge && SortMergeDisposesFatalConditions(dialectLevel);

    /// <summary>Does the edition compiled for hand a SORT/MERGE's own fatal conditions (its raises and the fatal status of
    /// an implicit transfer) to the verb's rules — §2023:14.6.13.1.3 GR2 — rather than to the general fatal procedure?</summary>
    internal static bool SortMergeDisposesFatalConditions(int dialectLevel) =>
        DialectBehaviors.IsActive(DialectBehavior.SortMergeStatementDisposesItsFatalConditions, dialectLevel);

    // ── RAISE (§2023:14.9.29) ─────────────────────────────────────────────────────────────────────────────────────

    public bool EmitRaise(BoundRaise r)
    {
        var w = ctx.Writer;
        if (!r.Enabled)
        {
            if (!r.Fatal)
            {
                // §2023:14.6.13.1.1: a condition a statement's general rules say exists "is raised only if checking for
                // that exception condition is enabled" — RAISE's §2023:14.9.29.4 GR1 included (kb/Work PB867). A raise
                // is ONE event (status set + EXCEPTION-OBJECT nulled), so neither happens here, and with checking
                // off "execution continues as if the exception did not occur" (§2023:14.6.13.1.4).
                w.Line($"// RAISE {r.EcName}: checking not enabled — nonfatal, continues as if not raised (ISO §2023:14.6.13.1.4)");
                return false;
            }
            // A FATAL exception-name raised with checking off is the §2023:14.6.13.1.3 GR8 implementor choice — this
            // implementation terminates loudly (the §1.4 doctrine; recorded in the deep-dive). Nothing is raised
            // (§2023:14.6.13.1.1), so the stop is the runtime's one unchecked abort, which names no condition an enclosing
            // or activating statement guard could select (kb/Work PB6298 review R1-1).
            w.Line($"throw {RuntimeApi.Access.ExceptionStateRaiseNotEnabled}({CsLiteral(r.EcName)});   // checking not enabled: no condition is raised (ISO §2023:14.6.13.1.1)");
            return true;
        }
        string stmt = r.WithLocation ? "\"RAISE\"" : "null";
        string loc = r.WithLocation ? CsLiteral(r.Location) : "null";
        string name = CsLiteral(r.EcName);
        w.Line($"{RuntimeApi.Access.ExceptionStateSet}({name}, {(r.Fatal ? "true" : "false")}, {stmt}, {loc});   // §2023:14.9.29.4 GR1 — raise + EXCEPTION-OBJECT null");
        // Nonfatal: handled-or-not, execution continues after the RAISE (§2023:14.6.13.1.4 #3/#4).
        EmitSelection(name, r.Fatal
            ? FatalTermination(name, "\"raised by RAISE and not resumed (ISO 14.6.13.1.3 #5/#7)\"")
            : null);
        return false;
    }

    /// <summary>Emit RESUME (ISO §2023:14.9.33.4). Returns true when the statement UNCONDITIONALLY unwinds (the
    /// caller then treats it as a transfer out of the paragraph case), false when GR1 can make it a CONTINUE.
    /// <para>⛔ GR1 IS A RUN-TIME QUESTION, ASKED HERE AND ANSWERED BY THE SAME ARRAY GOBACK USES (kb/Work PB1160):
    /// "If the RESUME statement is executed within the scope of execution of a global declarative, it is the
    /// equivalent of the execution of a CONTINUE statement." A declarative may PERFORM a LOCAL declarative or any
    /// other procedure (§2023:14.9.49.3 SR4), so a RESUME that SR2 let through statically can still be executed while a
    /// GLOBAL declarative is active — and it must then fall through. The "scope of execution of a global
    /// declarative" is exactly §2023:14.9.18.4 GR6's "within the range of a declarative procedure whose USE statement
    /// contains the GLOBAL phrase", so the ONE test is <see cref="ElementEmissionScope.InGlobalDeclarativeRangeTest"/> (the
    /// per-program-instance <c>__useActive[global ids]</c>); a unit declaring no GLOBAL declarative emits the
    /// unconditional unwind, byte-identical to before. The RESUME was EXECUTED even when it continues, so the
    /// declaratives of THIS program that are open have not completed normally (§2023:14.6.13.1.2 1: "a RESUME … that is
    /// specified in this … program is executed") — the no-op arm marks their activation records, and the declarative
    /// falls off its end as <see cref="DispatchResult.NotNormal"/> (kb/Work PB1122 Task B).</para></summary>
    public bool EmitResume(BoundResume r)
    {
        string signal = r.TargetPc == DispatchResult.ResumeNext
            ? $"throw new ResumeSignal({RuntimeApi.Access.DispatchResultResumeNext});"
            : $"throw new ResumeSignal({r.TargetPc});";
        string why = r.TargetPc == DispatchResult.ResumeNext
            ? "RESUME AT NEXT STATEMENT (§2023:14.9.33.4 GR2)"
            : "RESUME AT procedure-name ≡ GO TO (§2023:14.9.33.4 GR3)";
        // The statements that enclose this RESUME in its declarative are abandoned by the unwind, and the after-statement debugging
        // sections they owe run first, on the arm that unwinds (X3.23-1985 USE FOR DEBUGGING general rules 5 d and 6 c, kb/Work PB4857).
        string owed = dispatch.OwedBeforeTransferText();
        if (ctx.Element.InGlobalDeclarativeRangeTest is not { } inGlobalRange)
        {
            ctx.Writer.Line($"{owed}{signal}   // {why}");
            return true;
        }
        ctx.Writer.Line($"if (!({inGlobalRange})) {{ {owed}{signal} }}   // {why}");
        ctx.Writer.Line($"else {RuntimeApi.Access.ExceptionStateMarkDeclarativesNotNormal}(__useActive);   "
            + "// GR1: within a global declarative's scope of execution RESUME ≡ CONTINUE — executed, so not normal completion (§2023:14.6.13.1.2 1))");
        return false;
    }

    // ── The EC-SIZE family over the checked-arithmetic shape (§2023:14.7.5 ↔ Table 13) ───────────────────────────

    /// <summary>Is <paramref name="ec"/> enabled for the statement being emitted? The general form of
    /// <see cref="EnabledSizeNames"/> — an emitter needs it whenever a rule's SHAPE (not merely a raise) depends
    /// on checking being on, so that the checking-off output stays byte-identical. §2023:14.7.6's CORRESPONDING
    /// deferral region is the first such caller (kb/Work PB230).</summary>
    public bool Enabled(string ec) =>
        ecState.Info?.Enabled.Any(p => string.Equals(p.Ec, ec, StringComparison.Ordinal)) ?? false;

    /// <summary>The EC-SIZE-* names the current statement has enabled (empty list when none / no wrapper).</summary>
    public List<string> EnabledSizeNames() =>
        ecState.Info?.Enabled.Where(p => p.Ec.StartsWith("EC-SIZE-", StringComparison.Ordinal)).Select(p => p.Ec).ToList()
        ?? [];

    /// <summary>Emit the post-store EC-SIZE handling: when the latched size-error name is one of the ENABLED
    /// names, set the last exception status and — unless the statement's own ON SIZE ERROR phrase takes
    /// precedence (§2023:14.6.13.1.3 #1 / §2023:14.6.13.1.4 #1) — run the §2023:14.9.49 F3 selection and the fatal default
    /// (every EC-SIZE-* is fatal, Table 13).</summary>
    public void EmitSizeHandling(string flag, string ecnVar, List<string> enabled, bool hasPhrase)
    {
        var w = ctx.Writer;
        string nameTest = string.Join(" || ", enabled.Select(n => $"{ecnVar} == {CsLiteral(n)}"));
        using (w.Block($"if ({flag} && ({nameTest}))"))
        {
            // The §2023:15.32.3 RV2 pair rides the ambient statement context (kb/Work R14; EmitChecked entered it).
            w.Line($"{RuntimeApi.Access.ExceptionStateSet}({ecnVar}, true);   // §2023:14.6.13.1.1 — the last exception status");
            if (!hasPhrase)
                // The message decoration reads the statement name back from the status Set just recorded —
                // the ONE channel — rather than a second baked literal.
                EmitSelection(ecnVar, FatalTermination(ecnVar,
                    "\"size error and not resumed (ISO 14.7.5; 14.6.13.1.3 #5/#7)\" "
                    + $"+ ({RuntimeApi.Access.ExceptionStateLastStatement} is {{ }} __szs ? \" in \" + __szs.TrimEnd() : \"\")"));
            // With an ON SIZE ERROR phrase the phrase handles it (§2023:14.6.13.1.3 #1) — state is set, phrase runs below.
        }
    }

    // ── The EC-OVERFLOW family (STRING/UNSTRING, §2023:14.9.43.4 GR8b / §2023:14.9.48.4 GR16b) ─────────────────────────────

    /// <summary>Is <paramref name="ecName"/> enabled at the statement currently being emitted (§2023:7.3.25.4 GR6, as
    /// folded at bind time into the <see cref="BoundEcChecked"/> wrapper)? The ONE question every
    /// CHECKING-GATED emission asks before writing a raise site, so "emit nothing when checking is off" is one
    /// predicate rather than a repeated null-and-Any test.</summary>
    public bool EnabledHere(string ecName) =>
        ecState.Info is { } info && info.Enabled.Any(p => p.Ec == ecName);

    /// <summary>Emit the EC-OVERFLOW-STRING/-UNSTRING raise after the kernel latched <paramref name="ovfFlag"/>:
    /// set the last exception status; without an ON OVERFLOW phrase run the F3 selection (nonfatal — execution
    /// continues either way, §2023:14.6.13.1.4 #3/#4).</summary>
    public void EmitOverflow(string ovfFlag, string ecName, bool hasPhrase)
    {
        if (!EnabledHere(ecName)) return;
        using (ctx.Writer.Block($"if ({ovfFlag})"))
        {
            // The §2023:15.32.3 RV2 pair rides the ambient statement context (kb/Work R14). With an ON OVERFLOW phrase
            // the phrase takes the condition (§2023:14.6.13.1.4 GR1), so only the status is set.
            const string why = "§2023:14.9.43.4 GR8b / §2023:14.9.48.4 GR16b — the overflow condition";
            if (hasPhrase) EmitConditionSet(ecName, why);
            else EmitConditionRaise(ecName, why);
        }
    }

    // ── The EC-I-O bridge (the per-statement hook variant; §2023:9.1.13.1) ────────────────────────────────────────

    /// <summary>The enabled EC-I-O (name → mask bit) pairs of the current statement for <paramref name="file"/>,
    /// or 0 when none (the caller then emits the plain F1 hook). A null <paramref name="file"/> asks for the pairs
    /// declared with no file — enabled only by a directive that names no file (<c>TurnState.Fold</c>) — the checking of
    /// a file this element does not describe (<c>SequentialIoEmitter.EmitForeignFileIoCheck</c>).</summary>
    public int IoMaskFor(FileModel? file)
    {
        if (ecState.Info is null) return 0;
        int mask = 0;
        foreach (var (ec, f, _) in ecState.Info.Enabled)
            if (ReferenceEquals(f, file))
                mask |= ExceptionCatalog.IoBit(ec);
        return mask;
    }

    /// <summary>The WITH-LOCATION subset of <see cref="IoMaskFor"/> — same bit positions, so the generated
    /// <c>__IoCheckEc</c> answers §2023:15.32.3 RV1 PER EC-I-O name: the status→EC mapping picks the raised name at
    /// runtime, and one file's <c>EC-I-O-AT-END … WITH LOCATION</c> must not make its <c>EC-I-O-INVALID-KEY</c>
    /// raise record location information (kb/Work R06).</summary>
    public int IoLocMaskFor(FileModel? file)
    {
        if (ecState.Info is null) return 0;
        int mask = 0;
        foreach (var (ec, f, withLoc) in ecState.Info.Enabled)
            if (withLoc && ReferenceEquals(f, file))
                mask |= ExceptionCatalog.IoBit(ec);
        return mask;
    }

    // ── The generated machinery (__EcDispatch / __IoCheckEc) ─────────────────────────────────────────────────

    /// <summary>Generate <c>__EcDispatch</c> — the Format-3 declarative selector (ISO §2023:14.9.49.4 GR3c–g): the
    /// USE statements are analyzed in SOURCE order within each tier — file+level-3, file+level-2, level-3,
    /// level-2, level-1 (EC-ALL) — and the FIRST match runs (GR3: "no other declaratives are executed"). Level-2
    /// matching uses the catalog's longest-family-prefix predicate (so the open EC-USER-* names select
    /// correctly). The GR3g outward-GLOBAL continuation is realized only on the I-O path (the existing F1
    /// <c>__RunGlobalUse</c> walk) — recorded in the deep-dive. A program class's member is returned as a node; an OO method's local function is written as text
    /// and null returned.</summary>
    public MethodDecl? EmitDispatchSelector(IReadOnlyList<BoundDeclarative> decls, CodeWriter w, bool asLocal)
    {
        // A program class's member is a node (kb/Work PB6908); an OO method's local function is the same nodes written behind its text header, each selected
        // declarative's __RunUse call (a local function, kb/Work PB6907) a run of its text.
        var self = asLocal ? null : ctx.Tree?.Self;
        var b = self is null ? new EmitBuilder() : ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var str = new PrimitiveType(Primitive.String);
        var @int = new PrimitiveType(Primitive.Int32);
        var keys = self ?? (ctx.UnitType is { } unitType ? new ModuleType(unitType) : null);
        var body = new List<EmitStmt>();
        // The tiers in GR3's order, source order within each; the tier is the bound entry's and the test is the one
        // renderer's that the PERFORM Format-3 WHEN matcher shares (§2023:14.9.28.4 GR17; kb/Work PB2723).
        foreach (var tier in Enum.GetValues<ExceptionSelectionTier>())
        {
            bool any = false;
            for (int i = 0; i < decls.Count; i++)
                foreach (var entry in decls[i].EcEntries ?? [])
                    if (entry.Tier == tier)
                    {
                        EmitStmt run;
                        if (self is null)
                        {
                            var text = w.OpenStatements();
                            w.Line($"return {dispatch.RunUseCall(i, decls[i].Range)};");
                            run = text.Close();
                        }
                        else run = b.Return(dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true));
                        EmitStmt test = b.If(ExceptionSelectionEmitter.Test(b, entry, () => b.Load(b.ParamAt(0, "__ec", str)), () => b.Load(b.ParamAt(1, "__f", str)), keys), b.Block(run));
                        body.Add(any ? test : b.Commented(test, ExceptionSelectionEmitter.Banner(tier)[3..], CommentPlacement.OwnLine));
                        any = true;
                    }
        }
        body.Add(b.Commented(b.Return(b.Constant(@int, DispatchResult.NoHandler)), "no qualifying declarative (GR3g tail)"));
        var block = b.Block([.. body]);
        if (self is not null)
            return b.Stamp(new MethodDecl("__EcDispatch", [b.Stamp(new ParameterDecl("__ec", str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__f", str, Nullability.Oblivious, null))],
                @int, Nullability.Oblivious, false, Visibility.Private, block, []));
        w.Line($"{MemberMod(asLocal)}int __EcDispatch(string __ec, string __f)");
        w.Node(block);
        w.Line();
        return null;
    }

    /// <summary>Generate <c>__EcObjDispatch</c> — the Format-4 exception-OBJECT selector (ISO §2023:14.9.49.4
    /// GR14): a source-order scan ("A declarative is selected for execution by analyzing the USE statements in
    /// a source element in the order in which they are specified"), first match wins.
    /// <para>⛔ GR14 IS A TWO-PASS RULE, and the emitted code is two passes: a) scans the source element's USE
    /// statements in written order for an <i>object-class-name-1</i> entry matching the raised object's class
    /// or a subclass; only if none qualifies does "all of the USE statements in the source element are analyzed
    /// again" and b) scan for an <i>interface-name-1</i> entry the object's IMPLEMENTS clause references. A
    /// single interleaved pass would let an EARLIER interface entry beat a LATER class entry, which GR14 orders
    /// the other way round (kb/Work PB365 — before it, pass b) did not exist at all and the interface
    /// alternative was rejected at bind).</para>
    /// <para>Each pass renders its alternative's OWN CENSUS of emitted C# types as one <c>is</c> or-pattern:
    /// ONE COBOL name is not ONE C# type. GR14 a) selects when the exception object "is a factory object or
    /// instance object of object-class-name-1 or of a subclass of object-class-name-1" — ONE clause naming BOTH
    /// object kinds, and a COBOL class is emitted as TWO DISJOINT C# hierarchies (the instance class and its
    /// sibling <c>__FACTORY_…</c> singleton, each rooted at its base's corresponding half) — so its census is
    /// <see cref="OoClassSymbol.FactoryOrInstanceClrNames"/>; testing only the instance name selected NO
    /// declarative for any factory exception object, silently (kb/Work PB366). GR14 b)'s "described with an
    /// IMPLEMENTS clause that references interface-name-1" is §2023:11.8.4 GR2 (instance objects) / §2023:11.4.4 GR2
    /// (factory objects) as a CLOSURE — the direct IMPLEMENTS, plus anything an implemented interface inherits,
    /// plus anything an inherited class implements — and the emitter renders each emitted HALF of a class with
    /// exactly that closure as its C# interface list, so the one emitted C# interface
    /// (<see cref="OoInterfaceSymbol.ImplementedClrNames"/>) realizes all three legs for both halves.</para>
    /// <para>"Or of a subclass" rides C#'s <c>is</c> in EACH hierarchy, since both mirror INHERITS. GR15
    /// (EXCEPTION-OBJECT references the object on declarative entry) already holds — the raise site set the
    /// register before dispatching. A null object matches nothing (spec-literal: no class describes it) → -3,
    /// the caller's §2023:14.6.13.1.5 conversion.</para></summary>
    public MethodDecl? EmitObjDispatchSelector(IReadOnlyList<BoundDeclarative> decls, CodeWriter w, bool asLocal)
    {
        // A program class's member is a node (kb/Work PB6909); an OO method's local function and an OO class's member are the same nodes written behind their text header,
        // each selected declarative's __RunUse call a run of its text, as __EcDispatch's (kb/Work PB6908).
        var self = asLocal ? null : ctx.Tree?.Self;
        var b = self is null ? new EmitBuilder() : ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var obj = new PrimitiveType(Primitive.Object);
        var @int = new PrimitiveType(Primitive.Int32);
        EmitStmt Run(int i)
        {
            if (self is not null) return b.Return(dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true));
            var text = w.OpenStatements();
            w.Line($"return {dispatch.RunUseCall(i, decls[i].Range)};");
            return text.Close();
        }
        var body = new List<EmitStmt>();
        EmitObjDispatchPass(decls, eo => (eo as BoundEoClass)?.Symbol.FactoryOrInstanceClasses,
            "GR14 a) — object-class-name-1 entries, in the order the USE statements are specified", b, obj, Run, body);
        EmitObjDispatchPass(decls, eo => (eo as BoundEoInterface)?.Symbol.ImplementedClrNames.Select(n => new ClassRef(n)).ToList(),
            "GR14 b) — \"all of the USE statements in the source element are analyzed again\": the interface-name-1 entries", b, obj, Run, body);
        body.Add(b.Commented(b.Return(b.Constant(@int, DispatchResult.NoHandler)), "no qualifying declarative (GR14 b) tail → 14.6.13.1.5)"));
        var block = b.Block([.. body]);
        if (self is not null)
            return b.Stamp(new MethodDecl("__EcObjDispatch", [b.Stamp(new ParameterDecl("__obj", obj, Nullability.Nullable, null))],
                @int, Nullability.Oblivious, false, Visibility.Private, block, []));
        w.Line($"{MemberMod(asLocal)}int __EcObjDispatch(object? __obj)");
        w.Node(block);
        w.Line();
        return null;
    }

    /// <summary>One GR14 pass over the declaratives in source order. <paramref name="census"/> IS the pass:
    /// it returns the emitted C# types the entry's operand selects when the entry belongs to THIS pass, and
    /// null when it belongs to the other one — the same null-means-skip shape the F3 <c>Tier</c> scans use, so
    /// the pass structure and the per-alternative census stay one decision each. A pass with no entries emits
    /// NOTHING — not even its banner — so a unit whose Format-4 declaratives are all class entries carries no
    /// interface-pass scaffolding at all (MEASURED: its whole selector is the GR14 a) banner, one <c>is</c>
    /// test and the tail). Each entry's test is one type pattern per census class, joined by <c>or</c> (rule B13), each typed by
    /// <see cref="CarrierTypes.OfClass"/>: the object classes and interfaces the module declares as text (<see cref="EmitModule.OoTypes"/>), and the standard
    /// class BASE's halves, which are the runtime's types (kb/Work PB6909 review R1-1). <paramref name="run"/> returns declarative <c>i</c>'s selection, the
    /// <c>return __RunUse(…);</c> of the selector's placement.</summary>
    private static void EmitObjDispatchPass(IReadOnlyList<BoundDeclarative> decls, Func<BoundEoOperand, IReadOnlyList<ClassRef>?> census, string banner,
        EmitBuilder b, EmitType obj, Func<int, EmitStmt> run, List<EmitStmt> body)
    {
        bool any = false;
        for (int i = 0; i < decls.Count; i++)
        {
            if (decls[i].Eo is not { } eo || census(eo) is not { } classes) continue;
            EmitPattern pattern = classes.Select(c => (EmitPattern)b.TypePattern(CarrierTypes.OfClass(c))).Aggregate(b.OrPattern);
            EmitStmt test = b.If(b.IsPattern(b.Load(b.ParamAt(0, "__obj", obj)), pattern), b.Block(run(i)));
            body.Add(any ? test : b.Commented(test, banner, CommentPlacement.OwnLine));
            any = true;
        }
    }

    /// <summary>Generate <c>__IoCheckEc</c> — the EC-aware after-verb hook a statement with enabled EC-I-O
    /// checking calls INSTEAD of <c>__IoCheck</c>: the same F1 behavior (phrase short-circuits §2023:9.1.13.1; GR3a/b
    /// file/mode selection; the GR4b outward-GLOBAL walk) plus the §2023:9.1.13.1 status→EC raise (the per-statement
    /// <c>__mask</c> gates by name — checking is per-(name, file) at COMPILE time), the F3 GR3c–g selection
    /// behind the F1 tiers, and the fatal-status default (status 3x/4x/7x/9x + enabled checking → abnormal
    /// termination unless a RESUME redirected — §2023:9.1.13.1 / §2023:14.9.49.4 GR12c; checking off keeps today's
    /// continue-on-error behavior, scout hazard H6), which a SORT/MERGE implicit transfer suppresses with
    /// <c>__verbRule</c> (§2023:14.6.13.1.3 GR2 — kb/Work PB993). Returns the resume action, -1 when a procedure completed
    /// normally, or -3 when none applied. A program class's member is returned as a node; an OO unit's is written as text and null returned.</summary>
    public MethodDecl? EmitIoCheckEc(IReadOnlyList<BoundDeclarative> decls, CodeWriter w, bool asLocal)
    {
        // A program class's member is a node (kb/Work PB6908). An OO method's local function and an OO class's member stand in no program class and are written as
        // text behind their header (kb/Work PB6907), the same body built by a builder of their own; there the calls of the selection members (__RunUse, __EcDispatch,
        // __EcPerform: local functions of the method, or members of an OO class no node declares) are runs of their text.
        var self = asLocal ? null : ctx.Tree?.Self;
        var b = self is null ? new EmitBuilder() : ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var str = new PrimitiveType(Primitive.String);
        var flag = new PrimitiveType(Primitive.Boolean);
        var @int = new PrimitiveType(Primitive.Int32);
        EmitExpr Param(int index, string name, EmitType type) => b.Load(b.ParamAt(index, name, type));
        EmitExpr File() => Param(0, "__f", str);
        EmitExpr K(int value) => b.Constant(@int, value);
        EmitStmt Text(string line)
        {
            var run = w.OpenStatements();
            w.Line(line);
            return run.Close();
        }
        var stLocal = b.NewLocal("__st", str);
        var ecLocal = b.NewLocal("__ec", str);
        var enLocal = b.NewLocal("__en", flag);
        var wlLocal = b.NewLocal("__wl", flag);
        var selLocal = b.NewLocal("__sel", @int);
        EmitExpr St() => b.Load(b.LocalAt(stLocal));
        EmitExpr Ec() => b.Load(b.LocalAt(ecLocal));
        EmitExpr En() => b.Load(b.LocalAt(enLocal));
        EmitExpr Sel() => b.Load(b.LocalAt(selLocal));
        EmitExpr Fatal() => IoStatusClass.Fatal(b, St());
        EmitExpr NotVerbRule() => b.Unary(UnaryOp.Not, Param(8, "__verbRule", flag));
        EmitStmt ReturnNormal() => b.Return(K(DispatchResult.Normal));
        EmitExpr NoHandlerYet() => b.Binary(BinaryOp.Equal, Sel(), K(DispatchResult.NoHandler));
        MethodRef Own(string name, ImmutableArray<EmitType> parameters) => new(self!, name, parameters, @int, false, 0);
        // the condition's checking bit of a mask (__mask, __locMask) is set: __ec is not null && (mask & ExceptionCatalog.IoBit(__ec)) != 0
        EmitExpr Enabled(int maskIndex, string mask) => b.Logical(LogicalOp.AndAlso, b.IsNull(Ec(), negated: true),
            b.Binary(BinaryOp.NotEqual, b.Binary(BinaryOp.And, Param(maskIndex, mask, @int), b.Call(RuntimeRefs.ExceptionCatalog.IoBit, null, Ec())), K(0)));
        EmitExpr Location(int index, string name) => b.Conditional(b.Load(b.LocalAt(wlLocal)), Param(index, name, str), b.Constant(str, null));
        var body = new List<EmitStmt>
        {
            b.LocalDecl(stLocal, b.Call(RuntimeRefs.CobolFile.Status, null, File())),
            // ⛔ THE RAISED NAME COMES FROM THE RUNTIME, NOT FROM THE STATUS ALONE (kb/Work PB526). §2023:9.1.13.1's
            // status→EC correspondence is the DEFAULT and covers every EC-I-O condition reached through a status;
            // §2023:13.18.34.4 GR6b 2 NAMES EC-I-O-LINAGE, for which no status value exists, so the connector
            // carries the name and CobolFile.IoConditionName is the one place the two are combined.
            b.Commented(b.LocalDecl(ecLocal, b.Call(RuntimeRefs.CobolFile.IoConditionName, null, File())), "§2023:9.1.13.1 correspondence, or the rule-named condition"),
            b.LocalDecl(enLocal, Enabled(4, "__mask")),
            // §2023:15.32.3 RV1 / §2023:15.30.3 RV1 are PER-CONDITION: the location operands record only when the RAISED
            // name's own TURN carried WITH LOCATION (__locMask shares __mask's bit positions — kb/Work R06).
            b.LocalDecl(wlLocal, Enabled(5, "__locMask")),
            b.If(En(), b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.SetIo, null, Ec(), Fatal(), File(), St(), Location(6, "__stmt"), Location(7, "__loc"))))),
        };
        // A successful completion: '00' raises nothing; '0x' (x≠0) is EC-I-O-WARNING — F3 may select it
        // (no F1: those fire on unsuccessful execution only, §2023:14.9.49.4 GR6). Nonfatal — never terminates.
        // With an exception-checking PERFORM active, a matching WHEN preempts (and ignores) the USE (GR17).
        // §2023:14.9.51.4 GR27 — an end-of-page condition rides a SUCCESSFUL WRITE, and the statement's own
        // END-OF-PAGE phrase takes it: b) transfers to the phrase, and c)/d) (the exception-checking
        // PERFORM's WHEN, the USE declarative) apply only "If the END-OF-PAGE phrase is not specified".
        // The condition is still SET above (a)), so EXCEPTION-STATUS names it inside the phrase. __atEnd
        // carries the statement's own condition phrase — AT END on a READ, END-OF-PAGE on a WRITE; no
        // statement has both (kb/Work PB854).
        var warning = b.NewLocal("__w", @int);
        bool f3Dispatch = decls.Any(d => d.EcEntries is not null);
        EmitStmt SelectWarning() =>
            ctx.Element.UnitHasF3Perform
                ? self is null ? Text("int __w = __EcPerform(__ec!, __f);   // GR17 — a matching WHEN preempts USE; warning is nonfatal")
                    : b.Commented(b.LocalDecl(warning, b.Call(Own("__EcPerform", [str, str]), b.Load(b.ThisAt(self)), Ec(), File())), "GR17 — a matching WHEN preempts USE; warning is nonfatal")
                : !f3Dispatch ? b.LocalDecl(warning, K(DispatchResult.NoHandler))
                : self is null ? Text("int __w = __EcDispatch(__ec!, __f);")
                : b.LocalDecl(warning, b.Call(Own("__EcDispatch", [str, str]), b.Load(b.ThisAt(self)), Ec(), File()));
        body.Add(b.If(b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Length, St()), K(0)), IoStatusClass.Successful(b, St())), b.Block(
            b.If(b.Unary(UnaryOp.Not, En()), b.Block(ReturnNormal())),
            b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(1, "__atEnd", flag), b.Call(RuntimeRefs.ExceptionCatalog.IsEndOfPage, null, Ec())), b.Block(ReturnNormal())),
                "GR27 b) — the END-OF-PAGE phrase takes it"),
            SelectWarning(),
            b.Commented(b.Return(b.Call(RuntimeRefs.DispatchResult.ForHandledWarning, null, b.Load(b.LocalAt(warning)))), "handled → §2023:14.6.13.1.4 2)/3): no NOT phrase"))));
        // The statement's ON EXCEPTION phrase is its own handler for EVERY unsuccessful family (§2023:14.9.10.4
        // GR20c — DELETE FILE): the level-3 EC is ALREADY set above (GR20b — the old emitter skipped this
        // whole hook, leaving EXCEPTION-STATUS stale inside imperative-statement-3, kb/Work PB141), and
        // only the declarative dispatch and the fatal default are suppressed, exactly like the AT END /
        // INVALID KEY suppressions below.
        body.Add(b.If(Param(3, "__onExc", flag), b.Block(ReturnNormal())));
        body.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(1, "__atEnd", flag), IoStatusClass.AtEnd(b, St())), b.Block(ReturnNormal())),
            "the statement's AT END phrase covers the family (§2023:9.1.13.1)"));
        body.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(2, "__invKey", flag), IoStatusClass.InvalidKey(b, St())), b.Block(ReturnNormal())),
            "the statement's INVALID KEY phrase covers its family (§2023:9.1.13.1)"));
        body.Add(b.LocalDecl(selLocal, K(DispatchResult.NoHandler)));
        // The F1 file/open-mode + F3 USE declarative tiers (§2023:14.9.49.4 GR3a–g/GR4b) — byte-identical to a pre-F3
        // build. With an exception-checking PERFORM active they run ONLY when no WHEN matched (GR17: a matching
        // WHEN ignores the USE); the frame is consulted FIRST, above these tiers.
        // The F1 file-name and open-mode tiers come from the ONE UseTierEmitter that __IoCheck and
        // __RunGlobalUse also use, so the EC-model arm cannot drift from the plain one. `__sel == -3` is
        // this arm's OWN precondition (nothing selected yet), never an edition condition: both tiers are
        // edition-invariant, and the determination is written on UseTierEmitter (kb/Work PB344).
        List<EmitStmt> UseTiers()
        {
            var tiers = new List<EmitStmt>(UseTierEmitter.EmitScopeTiers(b, decls, File, self ?? (ctx.UnitType is { } t ? new ModuleType(t) : null),
                i => self is null ? [Text($"__sel = {dispatch.RunUseCall(i, decls[i].Range)}; break;")]
                    : [b.Do(b.Store(b.LocalAt(selLocal), dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true)))],
                NoHandlerYet));
            if (f3Dispatch)
            {
                // F3 tiers behind F1 (GR3c–g), inside the trace's selection scope (PB6883)
                // an OO class's __EcDispatch is a member of a class with no type declaration, so its call stays text (plan r2 package 6-1, which declares the OO class; kb/Work PB6908 decision 6)
                EmitStmt select = self is null ? Text("__sel = __EcDispatch(__ec!, __f);")
                    : b.Do(b.Store(b.LocalAt(selLocal), b.Call(Own("__EcDispatch", [str, str]), b.Load(b.ThisAt(self)), Ec(), File())));
                tiers.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, NoHandlerYet(), En()), UseTierEmitter.SelectionScope(b, File(), [select])),
                    "F3 tiers behind F1 (GR3c–g), inside the trace's selection scope (PB6883)"));
            }
            if (ctx.Element.OuterGlobalUse)
            {
                if (self is null || ctx.Element.OuterClass is not { } container)
                    throw new InvalidOperationException("internal: the outward USE GLOBAL walk is a contained program's, and this unit is no program class contained in another");
                var outer = new ModuleType(container);
                var walk = b.Call(new MethodRef(outer, "__RunGlobalUse", [str], flag, false, 0), b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, "__outer", outer, false))), File());
                tiers.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, NoHandlerYet(), walk), b.Block(b.Do(b.Store(b.LocalAt(selLocal), K(DispatchResult.Normal))))),
                    "outward GLOBAL walk (GR4b)"));
            }
            return tiers;
        }
        if (ctx.Element.UnitHasF3Perform)
        {
            // GR17 — a matching WHEN preempts the USE declaratives; a condition whose checking is not enabled is not raised (§2023:14.6.13.1.1), so no WHEN sees it
            body.Add(b.Do(b.Store(b.LocalAt(selLocal), b.Conditional(En(), b.Call(RuntimeRefs.ExceptionState.RunTopFrame, null, Ec(), File()), K(DispatchResult.NoHandler)))));
            body.Add(b.Commented(b.If(NoHandlerYet(), b.Block([.. UseTiers()])), "no WHEN matched → the USE tiers"));
        }
        else body.AddRange(UseTiers());
        body.Add(b.Commented(b.If(b.Call(RuntimeRefs.DispatchResult.SuppressesFatal, null, Sel()), b.Block(b.Return(Sel()))), "RESUME redirected/suppressed (§2023:14.9.33)"));
        // §2023:14.6.13.1.3 GR3 sends a fatal EC-I-O condition on to "the following rules", so 6)'s automatic propagation
        // applies here exactly as at EmitSelection: no procedure qualified (NoHandler) under >>PROPAGATE ON (kb/Work PB1119).
        if (ctx.Element.Propagation is { } propagation)
        {
            var unhandled = b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, NoHandlerYet(), En()), NotVerbRule()), Fatal());
            EmitExpr staged = b.Call(RuntimeRefs.ExceptionState.StageAutomaticPropagation, null, Ec());
            EmitStmt propagate = propagation.InMethod
                ? b.If(staged, b.Block(b.Throw(b.New(RuntimeRefs.MethodReturn.New))))
                : self is null ? Text($"if (__asCalled && {RuntimeApi.Access.ExceptionStateStageAutomaticPropagation}(__ec!)) throw new ProgramReturn();")
                : b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, DispatchState.AsCalledField, flag, false))), staged),
                    b.Block(b.Throw(b.New(RuntimeRefs.ProgramReturn.New))));
            body.Add(b.Commented(b.If(unhandled, b.Block(propagate)), "automatic propagation (§2023:14.6.13.1.3 GR6)"));
        }
        // ⛔ §2023:14.6.13.1.3 GR2 PRECEDES 5) and 7): "If the executed statement is a MERGE or SORT statement, then
        // the rules for those statements apply." A SORT/MERGE implicit transfer passes __verbRule, and the fatal
        // disposition is then the verb's own (SortEmitter.EmitTransferDisposition — terminate the statement,
        // bypass the file, or continue), never the run-unit termination below (kb/Work PB993).
        var stmt = Param(6, "__stmt", str);
        var detail = b.Concat(b.Constant(str, "I-O status "), St(), b.Constant(str, " on "), File(),
            b.Conditional(b.IsNull(stmt), b.Constant(str, ""), b.Concat(b.Constant(str, " ("), Param(6, "__stmt", str), b.Constant(str, ")"))));
        var fatal = b.ObjectInit(b.New(RuntimeRefs.CobolFatalException.New, Ec(), detail), b.PropertyInit(RuntimeRefs.CobolFatalException.Dispatched, b.Constant(flag, true)));
        body.Add(b.If(b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, En(), NotVerbRule()), Fatal()),
            b.Block(b.Commented(b.Throw(fatal), "§2023:9.1.13.1 fatal classes; §2023:14.6.13.1.3 #5/#7 (dispatched above)"))));
        // Normal = a qualifying procedure ran and completed normally; NoHandler = none qualified (HookNoProcedure). The two
        // are the same to every explicit I-O statement (both fall through) but not to the SORT/MERGE implicit
        // transfers, whose rules turn on "an applicable USE procedure that completes normally" (§2023:14.9.24.4
        // GR7 a), GR12 a)/b)) — kb/Work PB993.
        body.Add(b.Return(Sel()));
        var block = b.Block([.. body]);
        ImmutableArray<ParameterDecl> parameters =
        [
            Declared("__f", str), Declared("__atEnd", flag), Declared("__invKey", flag), Declared("__onExc", flag), Declared("__mask", @int), Declared("__locMask", @int),
            Declared("__stmt", str, Nullability.Nullable), Declared("__loc", str, Nullability.Nullable), Declared("__verbRule", flag, defaultValue: b.Constant(flag, false)),
        ];
        ParameterDecl Declared(string name, EmitType type, Nullability nullability = Nullability.Oblivious, Constant? defaultValue = null) =>
            b.Stamp(new ParameterDecl(name, type, nullability, defaultValue));
        if (self is not null)
            return b.Stamp(new MethodDecl("__IoCheckEc", parameters, @int, Nullability.Oblivious, false, Visibility.Private, block, []));
        w.Line($"{MemberMod(asLocal)}int __IoCheckEc(string __f, bool __atEnd, bool __invKey, bool __onExc, int __mask, int __locMask, string? __stmt, string? __loc, bool __verbRule = false)");
        w.Node(block);
        w.Line();
        return null;
    }

    /// <summary>Generate the exception-checking (Format-3) PERFORM interceptor plumbing (ISO §2023:14.9.28.4 GR17-20) —
    /// emitted ONLY for a unit that contains an F3 PERFORM (<see cref="ElementEmissionScope.UnitHasF3Perform"/>), so a non-F3
    /// unit's source is byte-identical. <c>__EcPerform</c> consults the ambient F3-frame stack first (GR17: a
    /// matching WHEN preempts — and ignores — the USE declaratives) and falls to <c>__EcDispatch</c> (or the
    /// no-declarative <c>NoHandler</c>) only when no frame handled the condition. <c>__RunF3</c> composes a WHEN handler
    /// (imp-2/imp-3) with WHEN COMMON (imp-4, GR19): COMMON runs ONLY after the handler COMPLETES (falls off →
    /// <c>Normal</c>); a RESUME NEXT STATEMENT (<c>ResumeNext</c>) is a transfer out of the handler and short-circuits COMMON
    /// (design SSOT §9.6 Q3). Both handler bodies are bounded pc-ranges run by the reused <c>__RunUse</c>.</summary>
    public void EmitPerformInterceptor(CodeWriter w, bool asLocal)
    {
        EmitEcPerformMember(w, asLocal);
        EmitRunF3(w, asLocal);
    }

    /// <summary>The declaration modifier of a generated selection member: a class MEMBER for a program (and the
    /// class-level funnels of a COBOL class), a LOCAL FUNCTION inside an OO method whose own declaratives or
    /// Format-3 PERFORM give it method-scoped selection (kb/Work PB1010; design SSOT §9.10) — a local function
    /// of the same name shadows the class member, so every raise site in the method's body reaches the method's
    /// OWN selection (§2023:14.9.49.4 GR3/GR4 a)) with no second spelling of the call.</summary>
    internal static string MemberMod(bool asLocal) => asLocal ? "" : "private ";

    /// <summary>Emit the class-member <c>__EcPerform</c> raise-site funnel (ISO §2023:14.9.28.4 GR17: a matching WHEN
    /// preempts the USE declaratives). ALWAYS a class member — it reaches a handler only through
    /// <see cref="ExceptionEngine.RunTopFrame"/> → the frame's Matcher (never <c>__RunF3</c> directly), so it is
    /// class-callable even when the F3 PERFORM (and hence <c>__RunF3</c>/<c>__RunUse</c>) is METHOD-LOCAL (an OO
    /// method's F3 PERFORM, design SSOT §9.10). Emitted once per program (the interceptor) and once per class that
    /// has any method-F3 (<see cref="OoEmitter"/>, gated on <c>bound.Ec.HasF3Perform</c>).</summary>
    public void EmitEcPerformMember(CodeWriter w, bool asLocal = false)
    {
        using (w.Block($"{MemberMod(asLocal)}int __EcPerform(string __ec, string __f)"))
        {
            if (ctx.Element.UnitHasF3)
            {
                w.Line($"int __a = {RuntimeApi.Access.ExceptionStateRunTopFrame}(__ec, __f.Length == 0 ? null : __f);");
                w.Line($"return __a != {RuntimeApi.Access.DispatchResultNoHandler} ? __a : __EcDispatch(__ec, __f);   // GR17/18 win over USE; else the USE tiers");
            }
            else
                w.Line($"return {RuntimeApi.Access.ExceptionStateRunTopFrame}(__ec, __f.Length == 0 ? null : __f);   // GR17/18; no USE Format 3: NoHandler is the answer");
        }
        w.Line();
    }

    /// <summary>Emit <c>__RunF3</c> (the WHEN handler + WHEN COMMON composer, ISO §2023:14.9.28.4 GR19). SCOPE-PARAMETERIZED:
    /// a class MEMBER for a program's F3 PERFORM, a method-LOCAL function for an OO method's F3 PERFORM (design SSOT
    /// §9.10 — it calls <c>__RunUse</c>, which calls the method-local <c>__MDispatch</c>). Its sole caller is the frame
    /// Matcher, emitted inline where the F3 PERFORM statement is (so a method-local <c>__RunF3</c> is in scope).
    /// ONE return path for imp-2 AND imp-3: GR17 and GR19 hand control to GR20, and so does GR18 (its second sentence,
    /// whose cross-reference to the RAISE clause is the standard's misprint for GR20, which names "General rules 17, 18, and 19";
    /// docs/CONFORMANCE.md §3, kb/Work PB438) - the composer returns <c>Normal</c> and the raise site's guard continues
    /// after the raiser (nonfatal) or terminates (fatal), whichever handler ran.</summary>
    public static void EmitRunF3(CodeWriter w, bool asLocal)
    {
        using (w.Block($"{MemberMod(asLocal)}int __RunF3(int __u, int __pc, int __cu, int __cpc)"))
        {
            // §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL is assumed at the end of
            // imperative-statement-1" — so imp-2/3/4 run with NO exception checking enabled (§2023:14.6.13.1.1: "if
            // checking for an exception that occurs is not enabled, no exception condition is raised"). It has to
            // be done at runtime, and not only by binding the handler bodies under a disabled TurnState: the ambient
            // gates are set by the guard around the RAISING statement, and this composer is called from inside that
            // guard. It is done by __RunUse, which opens the all-off checking scope for EVERY procedure it runs
            // (kb/Work PB891) — a second push here would be a second realization of the same window.
            w.Line("int __a = __RunUse(__u, __pc, __pc);   // imp-2 / imp-3 (a single-pc synthetic handler range)");
            w.Line($"if (__a == {RuntimeApi.Access.DispatchResultNormal} && __cpc >= 0) __a = __RunUse(__cu, __cpc, __cpc);   // WHEN COMMON (imp-4, GR19); ResumeNext short-circuits");
            w.Line("return __a;");
        }
        w.Line();
    }
}
