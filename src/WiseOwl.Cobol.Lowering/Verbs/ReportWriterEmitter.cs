// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>
/// The report writer statements (ISO/IEC 1989:2023 §2023:14.9.16 GENERATE, §2023:14.9.21 INITIATE, §2023:14.9.45 SUPPRESS, §2023:14.9.46 TERMINATE) and the
/// §2023:14.9.49.4 GR4 USE BEFORE REPORTING selectors they hand the engine, as emit-tree nodes of the family <see cref="EmitFamily.ReportWriter"/>. The REPORT SECTION
/// itself — the engines, their construction, the presence probes and the compose methods the engine runs — is <see cref="ReportSectionEmitter"/>'s.
/// </summary>
internal sealed class ReportWriterEmitter(EmitContext ctx, DispatchState dispatch, EcState ecState, EcEmitter ec)
{
    // ── The §2023:14.9.49.4 GR4 Format-2 selector ─────────────────────────────────────────────────

    /// <summary>The per-report selector member a unit emits, named by the report's compilation-unique
    /// <see cref="ReportModel.Uid"/> so a contained program and its containers agree on it.</summary>
    private static string SelectorName(ReportModel r) => $"__BeforeReporting_{r.Uid}";

    /// <summary>The cached delegate over <see cref="SelectorName"/> handed to the engine (one allocation per
    /// program instance, not per GENERATE).</summary>
    private static string SelectorField(ReportModel r) => $"__brSel_{r.Uid}";

    /// <summary>Does a qualifying USE BEFORE REPORTING declarative for a group of <paramref name="r"/> exist in
    /// <paramref name="unit"/> (any, when <paramref name="globalOnly"/> is false; only a GLOBAL one otherwise) or,
    /// as a GLOBAL one, in a container between it and the program that declares the report? §2023:14.9.49.4 GR4: a) the
    /// source element containing the statement, then b) "a qualifying declarative with the GLOBAL attribute in the
    /// next inclusive directly containing source element", repeated outward. The walk stops at the declaring
    /// program: no program outside it can name the report's groups (§2023:13.18.27.4 GR2).</summary>
    public static bool ChainSelects(BoundUnit? unit, ReportModel r, bool globalOnly)
    {
        for (; unit is not null && unit.Data.Reports.Visible.Contains(r); unit = unit.Parent, globalOnly = true)
        {
            if (unit.Bound.Declaratives is { } ds
                && ds.Any(d => d.ReportGroup is { } g && r.Groups.Contains(g) && (!globalOnly || d.Global)))
                return true;
            if (unit.Data.Reports.Depth(r) == 0) break;   // the declaring program — GR4 b)'s walk ends here
        }
        return false;
    }

    /// <summary>The members, for every report <paramref name="unit"/> can see whose GR4 chain has a qualifying
    /// declarative, of the selector the engine asks just before producing each group (§2023:14.9.49.4 GR8): the unit's
    /// own declarative for the group — any, when the statement is this unit's (GR4 a)); only a GLOBAL one when
    /// the walk arrived from a contained program (GR4 b)) — run in THIS instance (the declaring program's data,
    /// §2023:8.4.6.2), else the next container outward. Records the reports whose statements pass it in
    /// <see cref="DispatchState.BeforeReportingSelectors"/>. Nodes of the program class (<see cref="EmitContext.Tree"/>).</summary>
    public ImmutableArray<EmitMember> EmitBeforeReportingSelectors(BoundUnit unit)
    {
        dispatch.BeforeReportingSelectors.Clear();
        var tree = ctx.Tree ?? throw new InvalidOperationException("ReportWriterEmitter: a program's USE BEFORE REPORTING selectors are members of its program class, which has a tree");
        var b = tree.Builder;
        var self = tree.Self;
        using var family = b.Family(EmitFamily.ReportWriter);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        var decls = unit.Bound.Declaratives ?? [];
        foreach (var r in unit.Data.Reports.Visible)
        {
            if (!ChainSelects(unit, r, globalOnly: false)) continue;
            dispatch.BeforeReportingSelectors.Add(r);
            EmitStmt tail;
            if (unit.Data.Reports.Depth(r) > 0 && ChainSelects(unit.Parent, r, globalOnly: true))
            {
                // GR4 b): the next directly containing source element's selector, through this class's container field
                var outer = new ModuleType(ProgramClassEmitter.QualifiedClassName(unit.Parent!));
                var container = b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, MemberNames.OuterField, outer, false)));
                tail = b.Commented(b.Return(b.Call(SelectorMethod(outer, r), container, b.Load(b.ParamAt(0, "__gi", SelectorInt)), b.Constant(SelectorBool, true))),
                    "GR4 b) — the next directly containing source element");
            }
            else tail = b.Commented(b.Return(b.Constant(SelectorResult, DispatchResult.NoHandler)), "no qualifying declarative — the group is produced with none (GR4 b) exhausted)");
            members.Add(b.Stamp(new FieldDecl(SelectorField(r), SelectorDelegate, Nullability.Nullable, false, false, Visibility.Private, [])) with
            {
                BlankLinesBefore = 1,
                Comments = [b.Stamp(new Comment($"RD {r.Name}: the cached selector (ISO §2023:14.9.49.4 GR4)", CommentPlacement.EndOfLine))],
            });
            var body = SelectorBody(b, decls, r, i => RunUse(b, self, decls, i), tail);
            members.Add(b.Stamp(new MethodDecl(SelectorName(r), SelectorParameters(b), SelectorResult, Nullability.Oblivious, false, Visibility.Public, body, [])) with
            {
                Comments = [b.Stamp(new Comment($"RD {r.Name} — ISO §2023:14.9.49.4 GR4 / GR8", CommentPlacement.OwnLine))],
            });
        }
        return members.ToImmutable();
    }

    /// <summary>The METHOD's half of §2023:14.9.49.4 GR4: a method is a source element of its own
    /// (§2023:14.2.2 SR10 admits USE declaratives in a method definition; design SSOT §9.10), so its GENERATE and
    /// TERMINATE statements select over ITS declaratives — GR4 a) — and, being contained in no source element with a
    /// procedure division (§2023:14.2.2 SR12/SR13), GR4 b)'s outward walk has nowhere to go. The selectors are LOCAL
    /// FUNCTIONS of the method (they call its local <c>__RunUse</c> and capture its data), over the reports its
    /// class half owns: the same nodes as a program's, each slot and function named in the method's <see cref="DispatchState.MethodUse"/>, returned as the
    /// statements of its body in order (kb/Work PB6907). The caller restores <see cref="DispatchState.BeforeReportingSelectors"/> after the body.</summary>
    public ImmutableArray<EmitStmt> EmitMethodBeforeReportingSelectors(IReadOnlyList<BoundDeclarative> decls)
    {
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        dispatch.BeforeReportingSelectors.Clear();
        var tree = ctx.RequiredTree("ReportWriterEmitter: a method's USE BEFORE REPORTING selectors");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.ReportWriter);
        foreach (var r in ctx.Data.Reports.Visible)
        {
            if (!decls.Any(d => d.ReportGroup is { } g && r.Groups.Contains(g))) continue;
            dispatch.BeforeReportingSelectors.Add(r);
            var functions = dispatch.MethodUse ?? throw new InvalidOperationException("internal: a method's USE BEFORE REPORTING selectors are built outside the scope that names its local functions");
            var slot = b.NewLocal(SelectorField(r), SelectorDelegate);
            functions.DeclareSlot(slot);
            statements.Add(b.Commented(b.LocalDecl(slot, b.Constant(SelectorDelegate, null)), $"RD {r.Name}: the cached selector (ISO §2023:14.9.49.4 GR4)"));
            var tail = b.Commented(b.Return(b.Constant(SelectorResult, DispatchResult.NoHandler)), "a method has no containing source element (GR4 b) exhausted)");
            var body = SelectorBody(b, decls, r, i => RunUse(b, tree.Self, decls, i), tail);
            statements.Add(b.Commented(b.LocalFunctionDecl(functions.Declare(SelectorName(r), SelectorResult), SelectorParameters(b), body),
                $"RD {r.Name} — ISO §2023:14.9.49.4 GR4 / GR8", CommentPlacement.OwnLine));
        }
        return statements.ToImmutable();
    }

    /// <summary>A selector case: run declarative <paramref name="i"/> and answer what <c>__RunUse</c> returns — the
    /// <see cref="DispatchResult"/> action of its RESUME, if one was executed (§2002:14.8.31.3 GR2, GR3), which the engine
    /// turns into the abandonment of the GENERATE or TERMINATE (<c>ReportGroupPresentation.RunBeforeReporting</c>). In a
    /// compilation that uses no part of the EC model <c>__RunUse</c> returns nothing, and no RESUME exists to answer
    /// (a RESUME statement is itself such a use, <c>EcFeatures.HasResume</c>), so the case answers
    /// <see cref="DispatchResult.Normal"/>.</summary>
    private ImmutableArray<EmitStmt> RunUse(EmitBuilder b, ModuleType self, IReadOnlyList<BoundDeclarative> decls, int i)
    {
        var call = dispatch.RunUseNode(b, self, i, decls[i].Range, ecState.Active);
        return ecState.Active ? [b.Return(call)] : [b.Do(call), b.Return(b.Constant(SelectorResult, DispatchResult.Normal))];
    }

    /// <summary>The ONE selector body (programs: a member; methods: a local function): the switch over the groups of
    /// <paramref name="r"/> that <paramref name="decls"/> name, each case running its declarative through <paramref name="runUse"/> — any
    /// declarative for a statement of this element, only a GLOBAL one for a walk from a contained program (<c>__globalOnly</c>, GR4 b)) — then
    /// <paramref name="tail"/>.</summary>
    private static Block SelectorBody(EmitBuilder b, IReadOnlyList<BoundDeclarative> decls, ReportModel r, Func<int, ImmutableArray<EmitStmt>> runUse, EmitStmt tail)
    {
        var sections = ImmutableArray.CreateBuilder<SwitchSection>();
        var seen = new HashSet<int>();
        for (int i = 0; i < decls.Count; i++)
            if (decls[i].ReportGroup is { } g && r.Groups.IndexOf(g) is var gi and >= 0 && seen.Add(gi))
            {
                var run = runUse(i);
                sections.Add(b.Section([gi], decls[i].Global
                    ? b.Block([b.Commented(run[0], $"USE GLOBAL BEFORE REPORTING {g.Name}", CommentPlacement.OwnLine), .. run[1..]])
                    : b.Block(b.Commented(b.If(b.Unary(UnaryOp.Not, b.Load(b.ParamAt(1, "__globalOnly", SelectorBool))), b.Block(run)),
                        $"USE BEFORE REPORTING {g.Name} (GR4 a) only)", CommentPlacement.OwnLine))));
            }
        return sections.Count == 0
            ? b.Block(tail)
            : b.Block(b.Switch(b.Load(b.ParamAt(0, "__gi", SelectorInt)), sections.ToImmutable()), tail);
    }

    /// <summary>The selector <see cref="SelectorName"/> of <paramref name="r"/> declared by the program class <paramref name="type"/>.</summary>
    private static MethodRef SelectorMethod(ModuleType type, ReportModel r) => new(type, SelectorName(r), [SelectorInt, SelectorBool], SelectorResult, false, 0);

    /// <summary>A selector's parameters: the group's ordinal in its report and whether the walk arrived from a contained program.</summary>
    private static ImmutableArray<ParameterDecl> SelectorParameters(EmitBuilder b) =>
        [b.Stamp(new ParameterDecl("__gi", SelectorInt, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__globalOnly", SelectorBool, Nullability.Oblivious, null))];

    private static readonly PrimitiveType SelectorInt = new(Primitive.Int32);
    private static readonly PrimitiveType SelectorBool = new(Primitive.Boolean);

    /// <summary>What a selector answers: a <see cref="DispatchResult"/> value — <see cref="DispatchResult.NoHandler"/> when no
    /// declarative qualified, else the action of the one that ran.</summary>
    private static readonly PrimitiveType SelectorResult = new(Primitive.Int32);

    /// <summary>The engine's selector delegate, <c>Func&lt;int, int&gt;</c> (<see cref="SelectorField"/>).</summary>
    private static readonly EmitType SelectorDelegate = new GenericInstance(RuntimeRefs.Types.Func_2, [SelectorInt, SelectorResult]);

    /// <summary>The engine argument a GENERATE / TERMINATE passes: this unit's cached selector for
    /// <paramref name="r"/> (<c>__brSel_r ??= __gi => __BeforeReporting_r(__gi, false)</c>), or the null delegate when no declarative in its GR4 chain names a group of the report.</summary>
    private EmitExpr SelectorArgument(EmitBuilder b, ReportModel r)
    {
        if (!dispatch.BeforeReportingSelectors.Contains(r)) return b.Constant(SelectorDelegate, null);
        var self = ctx.RequiredTree("ReportWriterEmitter: a GENERATE or TERMINATE").Self;
        // the slot and selector of the program class, or an OO method's own local and local function (EmitMethodBeforeReportingSelectors)
        var method = dispatch.MethodUse;
        EmitPlace Slot() => method is not null ? b.LocalAt(method.Slot(SelectorField(r))) : b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, SelectorField(r), SelectorDelegate, false));
        var gi = b.Stamp(new ParameterDecl("__gi", SelectorInt, Nullability.Oblivious, null));
        EmitExpr Gi() => b.Load(b.ParamAt(0, "__gi", SelectorInt));
        var select = method is not null ? (EmitExpr)b.CallLocal(method.Declared(SelectorName(r)), Gi(), b.Constant(SelectorBool, false))
            : b.Call(SelectorMethod(self, r), b.Load(b.ThisAt(self)), Gi(), b.Constant(SelectorBool, false));
        return b.Coalesce(b.Load(Slot()), b.Store(Slot(), b.Lambda(null, [gi], b.Block(b.Return(select)), SelectorDelegate, isStatic: false)));
    }

    /// <summary>The engine of <paramref name="r"/> as THIS unit reaches it — its own field, or the declaring
    /// container's through the <c>__outer</c> chain for an inherited GLOBAL report (§2023:13.18.27.4 GR2).</summary>
    private EmitExpr Engine(ReportModel r) =>
        ctx.RequiredTree("ReportWriterEmitter: a report's engine").Places.ReportEngine(r.CsIndex, ctx.Data.Reports.Depth(r));

    /// <summary>The builder of the statement's nodes: the unit's tree's (an object-oriented method's is its class half's).</summary>
    private EmitBuilder Builder => ctx.Tree?.Builder ?? throw new InvalidOperationException("a report writer statement is emitted where no builder is open");

    // ── Verb emission (ISO §2023:14.9.21 / §2023:14.9.16 / §2023:14.9.46) ───────────────────────────────────────────────────

    /// <summary>INITIATE: one engine call per report, in written order (§2023:14.9.21.4 GR5).</summary>
    public ImmutableArray<EmitStmt> EmitInitiate(BoundInitiate s)
    {
        var b = Builder;
        using var family = b.Family(EmitFamily.ReportWriter);
        return [.. s.Reports.Select(r => (EmitStmt)b.Do(b.Call(RuntimeRefs.CobolReport.Initiate, Engine(r))))];
    }

    /// <summary>GENERATE: detail reporting names the detail group and prints it; summary reporting (the report-name form,
    /// §2023:14.9.16.4 GR2) prints no detail, and names only the detail it subtotals for and processes unprinted
    /// (<see cref="BoundGenerate.SummaryDetail"/>).</summary>
    public ImmutableArray<EmitStmt> EmitGenerate(BoundGenerate s)
    {
        var b = Builder;
        using var family = b.Family(EmitFamily.ReportWriter);
        if (s.Detail is { } det && det.Name is null)
        {
            // A GENERATE-able detail always has a data-name (§2023:13.16.3 SR7) — unreachable unless the binder let
            // an unnamed group through; loud, never a silent wrong-group generate (§1.4).
            return [LoudStmt(b, $"GENERATE of an unnamed detail group of report {s.Report.Name}")];
        }
        var selector = SelectorArgument(b, s.Report);
        var name = s.Detail is { } d ? b.Constant(SelectorText, d.Name!) : b.Constant(SelectorText, s.SummaryDetail is { } sd ? sd.Name! : null);
        var call = s.Detail is not null ? RuntimeRefs.CobolReport.Generate : RuntimeRefs.CobolReport.GenerateSummary;
        return EmitPresenting(() => [b.Do(b.Call(call, Engine(s.Report), name, selector))]);
    }

    /// <summary>TERMINATE: one engine call per report, in written order (§2023:14.9.46.4 GR4).</summary>
    public ImmutableArray<EmitStmt> EmitTerminate(BoundTerminate s)
    {
        var b = Builder;
        using var family = b.Family(EmitFamily.ReportWriter);
        return EmitPresenting(() => [.. s.Reports.Select(r => (EmitStmt)b.Do(b.Call(RuntimeRefs.CobolReport.Terminate, Engine(r), SelectorArgument(b, r))))]);
    }

    private static readonly PrimitiveType SelectorText = new(Primitive.String);

    /// <summary>The engine call(s) of a PRESENTING statement — a GENERATE or TERMINATE, the two statements that print report
    /// lines — inside the checking scope that carries the statement's EC-SIZE enablement to the compose and presence
    /// methods those calls run (<c>ReportSectionEmitter.UnderPresentingChecking</c> and <c>ReportSectionEmitter.FieldImage</c>): one run-time flag for each size condition the line enables
    /// (<see cref="EcState.SizeCheckRows"/>), which the compose reads back as the <see cref="SizeChecks"/> it passes to every
    /// checked operator (<c>ExceptionState.SizeChecksEnabled</c>) and, for EC-SIZE-TRUNCATION, as the raising final
    /// transfer's selector. The compile-time question is <see cref="EcState.EnabledChecks"/>, asked once here. The scope is
    /// the ONE save/set/restore every statement guard opens (<see cref="EcEmitter.GateScope"/>), so a USE BEFORE
    /// REPORTING procedure the engine runs between two groups starts from its own baseline and the flags stand again for
    /// the next compose. A statement whose line enables none of them emits the bare call.</summary>
    private ImmutableArray<EmitStmt> EmitPresenting(Func<ImmutableArray<EmitStmt>> calls)
    {
        var enabled = ecState.EnabledChecks;
        return enabled == SizeChecks.None ? calls() : ec.GateScope([.. EcState.SizeCheckRows.Where(row => (enabled & row.Bit) != 0).Select(row => row.Flag)], calls);
    }

    /// <summary>SUPPRESS PRINTING (§2023:14.9.45): name the group of the enclosing USE BEFORE REPORTING procedure
    /// (resolved at bind, <see cref="BoundSuppress.Group"/>) to its report's engine, which inhibits the CURRENT
    /// instance of that group only when the statement executes during that group's own hook (GR1/GR2)
    /// — printing, page advance, NEXT GROUP and LINE-COUNTER changes, but NOT the end-of-group sum reset.
    /// The argument is the group's ordinal in its report description: the <c>ReportGroup.Index</c> that
    /// <c>ReportSectionEmitter.EmitReportConstruction</c>'s AddGroup order assigns and the §2023:14.9.49.4 GR3 selector switches on.</summary>
    public ImmutableArray<EmitStmt> EmitSuppress(BoundSuppress s)
    {
        var b = Builder;
        using var family = b.Family(EmitFamily.ReportWriter);
        return [b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.SuppressPrinting, Engine(s.Report), b.Constant(SelectorInt, s.Report.Groups.IndexOf(s.Group)))),
            $"§2023:14.9.45.4 GR1 — {s.Group.Name ?? "(unnamed group)"}")];
    }
}
