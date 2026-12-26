// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering;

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
/// <c>DispatchResultProtocolDriftTests</c> pins that. The values' meanings are
/// documented once, on <see cref="DispatchResult"/>.</para>
/// </summary>
internal sealed partial class EcEmitter(EmitContext ctx, EcState ecState, DispatchState dispatch, IStatementSink statements, PlaceTable places)
{
    /// <summary>⛔ THE RAISE-SITE SELECTION (kb/Work PB6902): the call of the unit's selector (<see cref="Selector"/>) over the unit's own class <paramref name="self"/>, or an
    /// object-oriented method's own local function (<see cref="DispatchState.UseMachineryCall"/>): every raise site, the program shell's <c>INonfatalSelector.NonfatalDispatch</c>
    /// and a method's nonfatal selector read it, so none can disagree.</summary>
    public EmitExpr EcDispatchNode(EmitBuilder b, ModuleType self, EmitExpr ecName, EmitExpr file) =>
        Selector is { } selector
            ? dispatch.UseMachineryCall(b, self, selector, [SelectorText, SelectorText], SelectorResult, ecName, file)
            : b.Constant(SelectorResult, DispatchResult.NoHandler);

    /// <summary>The selector method the unit's raise sites call (<c>__EcPerform</c> under a Format-3 PERFORM, else <c>__EcDispatch</c> under Format-3 declaratives), or null
    /// when it has neither and the answer is the no-declarative constant: the one choice <see cref="EcDispatchNode"/> states.</summary>
    private string? Selector => ctx.Element.UnitHasF3Perform ? "__EcPerform" : ctx.Element.UnitHasF3 ? "__EcDispatch" : null;

    private static readonly PrimitiveType SelectorText = new(Primitive.String);
    private static readonly PrimitiveType SelectorResult = new(Primitive.Int32);

    /// <summary>Does <see cref="EcDispatchNode"/> call a real selector for this unit (rather than the
    /// no-declarative constant)? Asked by the two emissions that must AGREE with it and with each other: the
    /// <c>INonfatalSelector.NonfatalDispatch</c> override (ProgramEmitter — the runtime raise path's entry into the
    /// selection) and the RESUME landing the same path needs (<see cref="EmitGatesOrInner"/>). If one were
    /// emitted without the other a <c>RaiseResumeSignal</c> would have no landing site, so the condition is
    /// spelled ONCE here rather than at both (kb/Work PB367b).</summary>
    public bool UnitHasDispatchFunnel => ctx.Element.UnitHasF3 || ctx.Element.UnitHasF3Perform;

    /// <summary>The declarative scope a format 1 SORT registers with itself (<c>CobolSort.RegisterFormat1Sort</c>) for
    /// §2023:14.9.40.4 GR17: the emitted <c>__useActive</c> exactly when this scope's <c>__RunUse</c> asks
    /// <c>CobolSort.AfterUseProcedure</c> — the EC-model form over at least one DECLARATIVE id
    /// (<c>DispatchEmitter.EmitRunUseBody</c>) — else null. Without an EC-model declarative no USE procedure of THIS
    /// scope can return having completed not normally (RESUME and the fatal-in-scope mark are EC-model facts, and EXIT
    /// PROGRAM, GOBACK and STOP unwind through the SORT statement's <c>finally</c>, which ends it), so the SORT has no
    /// own action to land — but it still registers, because another element's USE procedure can terminate it.</summary>
    public string? SortUseScope => ecState.Active && ctx.Element.DeclCount > 0 ? "__useActive" : null;

    // ── The BoundEcChecked wrapper (the statement EC context + the EC-ARGUMENT-FUNCTION ambient gate) ────────

    /// <summary>The conditions a STATEMENT GUARD is emitted for, in the order of Table 13: the rows of the ONE catalog that a runtime raise site raises
    /// while the statement runs. A guard sets <c>ExceptionState.SetChecking</c> for each enabled condition whose raise site asks the run time
    /// (<see cref="EcInfo.Gate"/>) and sets nothing for one its operands throw because the compiler told them to (<see cref="EcInfo.ThrownByOperand"/>). A fatal condition's guard also catches what is thrown,
    /// for the USE F3 dispatch (<see cref="EmitArgOrPlain"/>); a nonfatal one's needs no catch, for the raise site itself runs the selection
    /// (<see cref="EmitGatesOrInner"/>).</summary>
    internal static readonly ImmutableArray<EcInfo> Gates = [.. ExceptionCatalog.Level3Rows.Where(row => row.Gate is not null || row.ThrownByOperand)];

    /// <summary>⛔ §2023:14.6.13.1.3 GR2 — "If the executed statement is a MERGE or SORT statement, then the rules for
    /// those statements apply" — precedes the declarative-then-terminate of 5) and the run-unit termination of 7).
    /// True for a SORT or MERGE statement's guard, whose catch then disposes of every condition the runtime marked
    /// <c>RaisedBySortMerge</c> by the verb: the applicable declarative runs, the statement is terminated and
    /// execution continues after it — the reading <c>__IoCheckEc(…, __verbRule: true)</c> applies to the implicit
    /// transfers' I-O statuses (docs/CONFORMANCE.md §3 D-SMA). The mark, not the exception-name,
    /// decides, because the rule keys on the statement that EXECUTED: <c>CobolSort</c> sets it on whatever its
    /// statement entries raise (an EC-SORT-MERGE-* condition, an EC-LOCALE-* one from a locale-collated key), while a
    /// condition from a statement of an input or output procedure — or the same EC-SORT-MERGE names raised by a
    /// RELEASE or RETURN — arrives unmarked and keeps 5)/7).
    /// <para>⛔ ONLY FROM 2023 (VCR row 7.133, <see cref="DialectBehavior.SortMergeStatementDisposesItsFatalConditions"/>):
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

    // ── The EC-SIZE family over the checked-arithmetic shape (§2023:14.7.5 ↔ Table 13) ───────────────────────────

    /// <summary>Is <paramref name="ec"/> enabled for the statement being emitted? The general form of
    /// <see cref="EnabledSizeNames"/> — an emitter needs it whenever a rule's SHAPE (not merely a raise) depends
    /// on checking being on, so that the checking-off output stays byte-identical. §2023:14.7.6's CORRESPONDING
    /// deferral region is the first such caller.</summary>
    public bool Enabled(string ec) =>
        ecState.Info?.Enabled.Any(p => string.Equals(p.Ec, ec, StringComparison.Ordinal)) ?? false;

    /// <summary>The EC-SIZE-* names the current statement has enabled (empty list when none / no wrapper).</summary>
    public List<string> EnabledSizeNames() =>
        ecState.Info?.Enabled.Where(p => p.Ec.StartsWith("EC-SIZE-", StringComparison.Ordinal)).Select(p => p.Ec).ToList()
        ?? [];

    // ── The EC-OVERFLOW family (STRING/UNSTRING, §2023:14.9.43.4 GR8b / §2023:14.9.48.4 GR16b) ─────────────────────────────

    /// <summary>Is <paramref name="ecName"/> enabled at the statement currently being emitted (§2023:7.3.25.4 GR6, as
    /// folded at bind time into the <see cref="BoundEcChecked"/> wrapper)? The ONE question every
    /// CHECKING-GATED emission asks before writing a raise site, so "emit nothing when checking is off" is one
    /// predicate rather than a repeated null-and-Any test.</summary>
    public bool EnabledHere(string ecName) =>
        ecState.Info is { } info && info.Enabled.Any(p => p.Ec == ecName);

    // ── The EC-I-O bridge (the per-statement hook variant; §2023:9.1.13.1) ────────────────────────────────────────

    /// <summary>The EC-I-O checking of the current statement for <paramref name="file"/>, as masks of <c>ExceptionCatalog.IoBit</c> bits;
    /// <see cref="IoChecks.None"/> when there is none (the caller then emits the plain F1 hook). A null <paramref name="file"/> asks for the pairs
    /// declared with no file — enabled only by a directive that names no file (<c>TurnState.Fold</c>) — the checking of
    /// a file this element does not describe (<c>SequentialIoEmitter.EmitForeignFileIoCheck</c>).</summary>
    public IoChecks IoChecksFor(FileModel? file)
    {
        if (ecState.Info is not { } info) return IoChecks.None;
        int mask = 0, locMask = 0;
        foreach (var (ec, f, withLoc) in info.Enabled)
        {
            if (!ReferenceEquals(f, file)) continue;
            mask |= ExceptionCatalog.IoBit(ec);
            if (withLoc) locMask |= ExceptionCatalog.IoBit(ec);
        }
        // the names each open mode enables, and the modes that enable the same names together
        var perMode = Enum.GetValues<FileOpenMode>().Select(mode => 1 << (int)mode).Select(bit =>
        {
            int names = 0, located = 0;
            foreach (var (ec, f, modes) in info.EnabledInModes)
            {
                if (!ReferenceEquals(f, file) || (modes.Modes & bit) == 0) continue;
                names |= ExceptionCatalog.IoBit(ec);
                if ((modes.WithLocation & bit) != 0) located |= ExceptionCatalog.IoBit(ec);
            }
            return new ModeChecks(bit, names, located);
        });
        return new IoChecks(mask, locMask, [.. perMode.Where(m => m.Mask != 0).GroupBy(m => (m.Mask, m.LocMask))
            .Select(g => new ModeChecks(g.Aggregate(0, (modes, m) => modes | m.Modes), g.Key.Mask, g.Key.LocMask))]);
    }

    // ── The generated machinery (__EcDispatch / __IoCheckEc) ─────────────────────────────────────────────────

    /// <summary>Generate <c>__EcDispatch</c> — the Format-3 declarative selector (ISO §2023:14.9.49.4 GR3c–g): the
    /// USE statements are analyzed in SOURCE order within each tier — file+level-3, file+level-2, level-3,
    /// level-2, level-1 (EC-ALL) — and the FIRST match runs (GR3: "no other declaratives are executed"). Level-2
    /// matching uses the catalog's longest-family-prefix predicate (so the open EC-USER-* names select
    /// correctly). The GR3g outward-GLOBAL continuation is realized only on the I-O path (the existing F1
    /// <c>__RunGlobalUse</c> walk) — recorded in the deep-dive. The declaration is a program class's member (kb/Work PB6908) or an OO method's
    /// local function (kb/Work PB6907, <see cref="DispatchEmitter.EmitMethodUseMachinery"/>).</summary>
    public MethodDecl EmitDispatchSelector(IReadOnlyList<BoundDeclarative> decls)
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        var str = new PrimitiveType(Primitive.String);
        var @int = new PrimitiveType(Primitive.Int32);
        var body = new List<EmitStmt>();
        // The tiers in GR3's order, source order within each; the tier is the bound entry's and the test is the one
        // renderer's that the PERFORM Format-3 WHEN matcher shares (§2023:14.9.28.4 GR17).
        foreach (var tier in Enum.GetValues<ExceptionSelectionTier>())
        {
            bool any = false;
            for (int i = 0; i < decls.Count; i++)
                foreach (var entry in decls[i].EcEntries ?? [])
                    if (entry.Tier == tier)
                    {
                        EmitStmt run = b.Return(dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true));
                        EmitStmt test = b.If(ExceptionSelectionEmitter.Test(b, entry, () => b.Load(b.ParamAt(0, "__ec", str)), () => b.Load(b.ParamAt(1, "__f", str)), self), b.Block(run));
                        body.Add(any ? test : b.Commented(test, ExceptionSelectionEmitter.Banner(tier)[3..], CommentPlacement.OwnLine));
                        any = true;
                    }
        }
        body.Add(b.Commented(b.Return(b.Constant(@int, DispatchResult.NoHandler)), "no qualifying declarative (GR3g tail)"));
        return Declared(b, "__EcDispatch", [b.Stamp(new ParameterDecl("__ec", str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__f", str, Nullability.Oblivious, null))],
            @int, b.Block([.. body]));
    }

    /// <summary>Generate <c>__EcObjDispatch</c> — the Format-4 exception-OBJECT selector (ISO §2023:14.9.49.4
    /// GR14): a source-order scan ("A declarative is selected for execution by analyzing the USE statements in
    /// a source element in the order in which they are specified"), first match wins.
    /// <para>⛔ GR14 IS A TWO-PASS RULE, and the emitted code is two passes: a) scans the source element's USE
    /// statements in written order for an <i>object-class-name-1</i> entry matching the raised object's class
    /// or a subclass; only if none qualifies does "all of the USE statements in the source element are analyzed
    /// again" and b) scan for an <i>interface-name-1</i> entry the object's IMPLEMENTS clause references. A
    /// single interleaved pass would let an EARLIER interface entry beat a LATER class entry, which GR14 orders
    /// the other way round.</para>
    /// <para>Each pass renders its alternative's OWN CENSUS of emitted C# types as one <c>is</c> or-pattern:
    /// ONE COBOL name is not ONE C# type. GR14 a) selects when the exception object "is a factory object or
    /// instance object of object-class-name-1 or of a subclass of object-class-name-1" — ONE clause naming BOTH
    /// object kinds, and a COBOL class is emitted as TWO DISJOINT C# hierarchies (the instance class and its
    /// sibling <c>__FACTORY_…</c> singleton, each rooted at its base's corresponding half) — so its census is
    /// <see cref="OoClassSymbol.FactoryOrInstanceClrNames"/>; testing only the instance name selected NO
    /// declarative for any factory exception object, silently. GR14 b)'s "described with an
    /// IMPLEMENTS clause that references interface-name-1" is §2023:11.8.4 GR2 (instance objects) / §2023:11.4.4 GR2
    /// (factory objects) as a CLOSURE — the direct IMPLEMENTS, plus anything an implemented interface inherits,
    /// plus anything an inherited class implements — and the emitter renders each emitted HALF of a class with
    /// exactly that closure as its C# interface list, so the one emitted C# interface
    /// (<see cref="OoInterfaceSymbol.ImplementedClrNames"/>) realizes all three legs for both halves.</para>
    /// <para>"Or of a subclass" rides C#'s <c>is</c> in EACH hierarchy, since both mirror INHERITS. GR15
    /// (EXCEPTION-OBJECT references the object on declarative entry) already holds — the raise site set the
    /// register before dispatching. A null object matches nothing (spec-literal: no class describes it) → -3,
    /// the caller's §2023:14.6.13.1.5 conversion.</para>
    /// <para>The declaration is a program class's member (kb/Work PB6909) or an OO method's local function.</para></summary>
    public MethodDecl EmitObjDispatchSelector(IReadOnlyList<BoundDeclarative> decls)
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        var obj = new PrimitiveType(Primitive.Object);
        var @int = new PrimitiveType(Primitive.Int32);
        EmitStmt Run(int i) => b.Return(dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true));
        var body = new List<EmitStmt>();
        EmitObjDispatchPass(decls, eo => (eo as BoundEoClass)?.Symbol.FactoryOrInstanceClasses,
            "GR14 a) — object-class-name-1 entries, in the order the USE statements are specified", b, obj, Run, body);
        EmitObjDispatchPass(decls, eo => (eo as BoundEoInterface)?.Symbol.ImplementedClrNames.Select(n => new ClassRef(n)).ToList(),
            "GR14 b) — \"all of the USE statements in the source element are analyzed again\": the interface-name-1 entries", b, obj, Run, body);
        body.Add(b.Commented(b.Return(b.Constant(@int, DispatchResult.NoHandler)), "no qualifying declarative (GR14 b) tail → 14.6.13.1.5)"));
        return Declared(b, "__EcObjDispatch", [b.Stamp(new ParameterDecl("__obj", obj, Nullability.Nullable, null))], @int, b.Block([.. body]));
    }

    /// <summary>One GR14 pass over the declaratives in source order. <paramref name="census"/> IS the pass:
    /// it returns the emitted C# types the entry's operand selects when the entry belongs to THIS pass, and
    /// null when it belongs to the other one — the same null-means-skip shape the F3 <c>Tier</c> scans use, so
    /// the pass structure and the per-alternative census stay one decision each. A pass with no entries emits
    /// NOTHING — not even its banner — so a unit whose Format-4 declaratives are all class entries carries no
    /// interface-pass scaffolding at all (MEASURED: its whole selector is the GR14 a) banner, one <c>is</c>
    /// test and the tail). Each entry's test is one type pattern per census class, joined by <c>or</c> (rule B13), each typed by
    /// <see cref="CarrierTypes.OfClass"/>: the object classes and interfaces of the compilation (the module's TypeDecls, or a type it only names, <see cref="EmitModule.OoTypes"/>), and the standard
    /// class BASE's halves, which are the runtime's types. <paramref name="run"/> returns declarative <c>i</c>'s selection, the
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
    /// <c>__verbRule</c> (§2023:14.6.13.1.3 GR2). Returns the resume action, -1 when a procedure completed
    /// normally, or -3 when none applied. The declaration is a program class's or class half's member (kb/Work PB6908), or an OO method's local function
    /// (<paramref name="inMethod"/>, kb/Work PB6907). The selection members it calls are the method's local functions where the method declares them
    /// (<see cref="DispatchState.UseMachineryCall"/>).</summary>
    public MethodDecl EmitIoCheckEc(IReadOnlyList<BoundDeclarative> decls, bool inMethod)
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        var str = new PrimitiveType(Primitive.String);
        var flag = new PrimitiveType(Primitive.Boolean);
        var @int = new PrimitiveType(Primitive.Int32);
        EmitExpr Param(int index, string name, EmitType type) => b.Load(b.ParamAt(index, name, type));
        EmitExpr File() => Param(0, "__f", str);
        EmitExpr K(int value) => b.Constant(@int, value);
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
        EmitExpr Selection(string name) => dispatch.UseMachineryCall(b, self, name, [str, str], @int, Ec(), File());
        // the condition's checking bit of a mask (__mask, __locMask) is set: __ec is not null && (mask & ExceptionCatalog.IoBit(__ec)) != 0
        EmitExpr Enabled(int maskIndex, string mask) => b.Logical(LogicalOp.AndAlso, b.IsNull(Ec(), negated: true),
            b.Binary(BinaryOp.NotEqual, b.Binary(BinaryOp.And, Param(maskIndex, mask, @int), b.Call(RuntimeRefs.ExceptionCatalog.IoBit, null, Ec())), K(0)));
        EmitExpr Location(int index, string name) => b.Conditional(b.Load(b.LocalAt(wlLocal)), Param(index, name, str), b.Constant(str, null));
        var body = new List<EmitStmt>
        {
            b.LocalDecl(stLocal, b.Call(RuntimeRefs.CobolFile.Status, null, File())),
            // ⛔ THE RAISED NAME COMES FROM THE RUNTIME, NOT FROM THE STATUS ALONE. §2023:9.1.13.1's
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
        // ⛔ A DELETE FILE THAT WRITES AN ON EXCEPTION PHRASE SELECTS NO OTHER PROCEDURE, WHATEVER ITS STATUS. §2023:9.1.13.1: "If the
        // statement is a DELETE FILE statement with the ON EXCEPTION phrase specified, then the only exception processing statements to
        // be executed are those specified within the ON EXCEPTION phrase." The rule speaks of every value that raises an EC-I-O condition,
        // the successful '05' (EC-I-O-WARNING) included, so it stands above both the successful and the unsuccessful arm: no WHEN and no
        // USE declarative is selected, and a '05' goes on to NOT ON EXCEPTION (§2023:14.9.10.4 GR21 b). The level-3 EC is ALREADY set
        // above (GR20 b), so EXCEPTION-STATUS is current inside either phrase.
        body.Add(b.If(Param(3, "__onExc", flag), b.Block(ReturnNormal())));
        // A successful completion: '00' raises nothing; '0x' (x≠0) is EC-I-O-WARNING — F3 may select it
        // (no F1: those fire on unsuccessful execution only, §2023:14.9.49.4 GR6). Nonfatal — never terminates.
        // With an exception-checking PERFORM active, a matching WHEN preempts (and ignores) the USE (GR17).
        // §2023:14.9.51.4 GR27 — an end-of-page condition rides a SUCCESSFUL WRITE, and the statement's own
        // END-OF-PAGE phrase takes it: b) transfers to the phrase, and c)/d) (the exception-checking
        // PERFORM's WHEN, the USE declarative) apply only "If the END-OF-PAGE phrase is not specified".
        // The condition is still SET above (a)), so EXCEPTION-STATUS names it inside the phrase. __atEnd
        // carries the statement's own condition phrase — AT END on a READ, END-OF-PAGE on a WRITE; no
        // statement has both.
        var warning = b.NewLocal("__w", @int);
        bool f3Dispatch = decls.Any(d => d.EcEntries is not null);
        EmitStmt SelectWarning() =>
            ctx.Element.UnitHasF3Perform
                ? b.Commented(b.LocalDecl(warning, Selection("__EcPerform")), "GR17 — a matching WHEN preempts USE; warning is nonfatal")
                : !f3Dispatch ? b.LocalDecl(warning, K(DispatchResult.NoHandler))
                : b.LocalDecl(warning, Selection("__EcDispatch"));
        body.Add(b.If(b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Length, St()), K(0)), IoStatusClass.Successful(b, St())), b.Block(
            b.If(b.Unary(UnaryOp.Not, En()), b.Block(ReturnNormal())),
            b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(1, "__atEnd", flag), b.Call(RuntimeRefs.ExceptionCatalog.IsEndOfPage, null, Ec())), b.Block(ReturnNormal())),
                "GR27 b) — the END-OF-PAGE phrase takes it"),
            SelectWarning(),
            b.Commented(b.Return(b.Call(RuntimeRefs.ExceptionState.HandledWarning, null, b.Load(b.LocalAt(warning)))), "handled → §2023:14.6.13.1.4 GR2/GR3: no NOT phrase"))));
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
        // edition-invariant, and the determination is written on UseTierEmitter.
        List<EmitStmt> UseTiers()
        {
            var tiers = new List<EmitStmt>(UseTierEmitter.EmitScopeTiers(b, decls, File, self,
                i => [b.Do(b.Store(b.LocalAt(selLocal), dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true)))],
                NoHandlerYet));
            if (f3Dispatch)
            {
                // F3 tiers behind F1 (GR3c–g), inside the trace's selection scope
                EmitStmt select = b.Do(b.Store(b.LocalAt(selLocal), Selection("__EcDispatch")));
                tiers.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, NoHandlerYet(), En()), UseTierEmitter.SelectionScope(b, File(), [select])),
                    "F3 tiers behind F1 (GR3c–g), inside the trace's selection scope (PB6883)"));
            }
            if (ctx.Element.OuterGlobalUse)
            {
                if (inMethod || ctx.Element.OuterClass is not { } container)
                    throw new InvalidOperationException("internal: the outward USE GLOBAL walk is a contained program's, and this unit is no program class contained in another");
                var outer = new ModuleType(container);
                var walk = b.Call(new MethodRef(outer, "__RunGlobalUse", [str], flag, false, 0), b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, MemberNames.OuterField, outer, false))), File());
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
        // applies here exactly as at EmitSelection: no procedure qualified (NoHandler) under >>PROPAGATE ON.
        if (ctx.Element.Propagation is { } propagation)
        {
            var unhandled = b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, NoHandlerYet(), En()), NotVerbRule()), Fatal());
            EmitExpr staged = b.Call(RuntimeRefs.ExceptionState.StageAutomaticPropagation, null, Ec());
            EmitStmt propagate = propagation.InMethod
                ? b.If(staged, b.Block(b.Throw(b.New(RuntimeRefs.MethodReturn.New))))
                : b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, DispatchState.AsCalledField, flag, false))), staged),
                    b.Block(b.Throw(b.New(RuntimeRefs.ProgramReturn.New))));
            body.Add(b.Commented(b.If(unhandled, b.Block(propagate)), "automatic propagation (§2023:14.6.13.1.3 GR6)"));
        }
        // ⛔ §2023:14.6.13.1.3 GR2 PRECEDES 5) and 7): "If the executed statement is a MERGE or SORT statement, then
        // the rules for those statements apply." A SORT/MERGE implicit transfer passes __verbRule, and the fatal
        // disposition is then the verb's own (SortEmitter.EmitTransferDisposition — terminate the statement,
        // bypass the file, or continue), never the run-unit termination below.
        var stmt = Param(6, "__stmt", str);
        var detail = b.Concat(b.Constant(str, "I-O status "), St(), b.Constant(str, " on "), File(),
            b.Conditional(b.IsNull(stmt), b.Constant(str, ""), b.Concat(b.Constant(str, " ("), Param(6, "__stmt", str), b.Constant(str, ")"))));
        var fatal = b.ObjectInit(b.New(RuntimeRefs.CobolFatalException.New, Ec(), detail), b.PropertyInit(RuntimeRefs.CobolFatalException.Dispatched, b.Constant(flag, true)));
        body.Add(b.If(b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, En(), NotVerbRule()), Fatal()),
            b.Block(b.Commented(b.Throw(fatal), "§2023:9.1.13.1 fatal classes; §2023:14.6.13.1.3 GR5/#7 (dispatched above)"))));
        // Normal = a qualifying procedure ran and completed normally; NoHandler = none qualified (HookNoProcedure). The two
        // are the same to every explicit I-O statement (both fall through) but not to the SORT/MERGE implicit
        // transfers, whose rules turn on "an applicable USE procedure that completes normally" (§2023:14.9.24.4
        // GR7 a), GR12 a)/b)).
        body.Add(b.Return(Sel()));
        var block = b.Block([.. body]);
        ImmutableArray<ParameterDecl> parameters =
        [
            Parameter("__f", str), Parameter("__atEnd", flag), Parameter("__invKey", flag), Parameter("__onExc", flag), Parameter("__mask", @int), Parameter("__locMask", @int),
            Parameter("__stmt", str, Nullability.Nullable), Parameter("__loc", str, Nullability.Nullable), Parameter("__verbRule", flag, defaultValue: b.Constant(flag, false)),
        ];
        ParameterDecl Parameter(string name, EmitType type, Nullability nullability = Nullability.Oblivious, Constant? defaultValue = null) =>
            b.Stamp(new ParameterDecl(name, type, nullability, defaultValue));
        return Declared(b, "__IoCheckEc", parameters, @int, block);
    }

    /// <summary>Generate <c>__EcPerform</c>, the raise-site funnel of the exception-checking (Format-3) PERFORM (ISO §2023:14.9.28.4 GR17: a matching WHEN preempts the USE declaratives),
    /// emitted ONLY for a unit that contains an F3 PERFORM (<see cref="ElementEmissionScope.UnitHasF3Perform"/>). It consults the ambient F3-frame stack first (GR17: a matching WHEN
    /// preempts, and ignores, the USE declaratives) and falls to <c>__EcDispatch</c> (or the no-declarative <c>NoHandler</c>) only when no frame handled the condition. ALWAYS a class
    /// member: it reaches a handler only through <see cref="ExceptionEngine.RunTopFrame"/> → the frame's Matcher (never <c>__RunF3</c> directly), so it is class-callable even when the F3
    /// PERFORM (and hence <c>__RunF3</c>/<c>__RunUse</c>) is METHOD-LOCAL (an OO method's F3 PERFORM, design SSOT §9.10). Emitted once per program (the interceptor) and once per class that has
    /// any method-F3 (<see cref="OoEmitter"/>, gated on <c>bound.Ec.HasF3Perform</c>). The declaration is a program class's or class half's member, or an OO method's local
    /// function.</summary>
    public MethodDecl EmitEcPerformMember()
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        EmitExpr Ec() => b.Load(b.ParamAt(0, "__ec", SelectorText));
        EmitExpr File() => b.Load(b.ParamAt(1, "__f", SelectorText));
        // __f.Length == 0 ? null : __f
        EmitExpr TopFrame() => b.Call(RuntimeRefs.ExceptionState.RunTopFrame, null, Ec(),
            b.Conditional(b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Length, File()), b.Constant(SelectorResult, 0)), b.Constant(SelectorText, null), File()));
        Block block;
        if (ctx.Element.UnitHasF3)
        {
            var found = b.NewLocal("__a", SelectorResult);
            EmitExpr Found() => b.Load(b.LocalAt(found));
            // the selector the USE tiers run: this program's own __EcDispatch, or the method's local function
            EmitExpr Dispatch() => dispatch.UseMachineryCall(b, self, "__EcDispatch", [SelectorText, SelectorText], SelectorResult, Ec(), File());
            block = b.Block(b.LocalDecl(found, TopFrame()),
                b.Commented(b.Return(b.Conditional(b.Binary(BinaryOp.NotEqual, Found(), b.Constant(SelectorResult, DispatchResult.NoHandler)), Found(), Dispatch())),
                    "GR17/18 win over USE; else the USE tiers"));
        }
        else
            block = b.Block(b.Commented(b.Return(TopFrame()), "GR17/18; no USE Format 3: NoHandler is the answer"));
        return Declared(b, "__EcPerform", [b.Stamp(new ParameterDecl("__ec", SelectorText, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__f", SelectorText, Nullability.Oblivious, null))],
            SelectorResult, block);
    }

    /// <summary>Generate <c>__RunF3</c> (the WHEN handler + WHEN COMMON composer, ISO §2023:14.9.28.4 GR19). SCOPE-PARAMETERIZED: a class MEMBER for a program's F3 PERFORM, a method-LOCAL
    /// function for an OO method's F3 PERFORM (design SSOT §9.10 — it calls <c>__RunUse</c>, which calls the method-local <c>__MDispatch</c>). Its sole caller is the frame Matcher, emitted inline
    /// where the F3 PERFORM statement is (so a method-local <c>__RunF3</c> is in scope). ONE return path for imp-2 AND imp-3: GR17 and GR19 hand control to GR20, and so does GR18 (its second
    /// sentence, whose cross-reference to the RAISE clause is the standard's misprint for GR20, which names "General rules 17, 18, and 19"; docs/CONFORMANCE.md §3) - the composer returns
    /// <c>Normal</c> and the raise site's guard continues after the raiser (nonfatal) or terminates (fatal), whichever handler ran. The declaration is a program class's member or an OO
    /// method's local function.</summary>
    public MethodDecl EmitRunF3()
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        var @int = SelectorResult;
        string[] names = ["__u", "__pc", "__cu", "__cpc"];
        EmitExpr P(int index) => b.Load(b.ParamAt(index, names[index], @int));
        // __RunUse(unit, pc, pc): a single-pc synthetic handler range, through this program's __RunUse or the method's local function
        EmitExpr RunUse(int unit, int pc) => dispatch.UseMachineryCall(b, self, "__RunUse", [@int, @int, @int], @int, P(unit), P(pc), P(pc));
        // §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL is assumed at the end of imperative-statement-1" — so imp-2/3/4 run with NO exception checking enabled
        // (§2023:14.6.13.1.1: "if checking for an exception that occurs is not enabled, no exception condition is raised"). It has to be done at runtime, and not only by binding the handler
        // bodies under a disabled TurnState: the ambient gates are set by the guard around the RAISING statement, and this composer is called from inside that guard. It is done by __RunUse,
        // which opens the all-off checking scope for EVERY procedure it runs: a second push here would be a second realization of the same window.
        var action = b.NewLocal("__a", @int);
        EmitExpr Action() => b.Load(b.LocalAt(action));
        var block = b.Block(
            b.Commented(b.LocalDecl(action, RunUse(0, 1)), "imp-2 / imp-3 (a single-pc synthetic handler range)"),
            b.Commented(b.If(b.Logical(LogicalOp.AndAlso, b.Binary(BinaryOp.Equal, Action(), b.Constant(@int, DispatchResult.Normal)), b.Binary(BinaryOp.GreaterOrEqual, P(3), b.Constant(@int, 0))),
                b.Block(b.Do(b.Store(b.LocalAt(action), RunUse(2, 3))))), "WHEN COMMON (imp-4, GR19); ResumeNext short-circuits"),
            b.Return(Action()));
        return Declared(b, "__RunF3", [.. names.Select(n => b.Stamp(new ParameterDecl(n, @int, Nullability.Oblivious, null)))], @int, block);
    }

    /// <summary>The builder and class of the USE machinery: the unit's tree's (an OO method's local functions are built by its class half's builder and are instance functions of it).</summary>
    private (EmitBuilder Builder, ModuleType Self) Machinery()
    {
        var tree = ctx.RequiredTree("EcEmitter: the USE machinery");
        return (tree.Builder, tree.Self);
    }

    /// <summary>A member of the USE machinery as a private method of the unit's class. An OO method declares it as a local function of its body instead
    /// (<see cref="DispatchEmitter.EmitMethodUseMachinery"/>), from this declaration.</summary>
    private static MethodDecl Declared(EmitBuilder b, string name, ImmutableArray<ParameterDecl> parameters, EmitType returns, Block body) =>
        b.Stamp(new MethodDecl(name, parameters, returns, Nullability.Oblivious, false, Visibility.Private, body, []));
}
