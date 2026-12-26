// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// THE REPORT SECTION (ISO/IEC 1989:2023 §2023:13.14–§2023:13.18; REPORT_WRITER_DESIGN §4), as emit-tree nodes of the family
/// <see cref="EmitFamily.ReportScreenCommunicationSections"/>: per report an engine instance field (<c>__RPT_n</c>, a <c>CobolReport</c>), constructed in
/// <c>__Activate</c> (or an OO class half's constructor) after the file registration (<see cref="EmitReportConstruction"/>): the engine with its §2023:13.18.39.4 geometry, each group
/// with its compose table, and the CODE clause. The clauses are types of their own: a line's compose method is <see cref="ReportLineEmitter"/>'s, a group's presence probe
/// <see cref="ReportPresenceEmitter"/>'s, CONTROL <see cref="ReportControlEmitter"/>'s and SUM <see cref="ReportSumEmitter"/>'s. The statements that drive the engine (GENERATE, INITIATE,
/// TERMINATE, SUPPRESS) and their USE BEFORE REPORTING selectors are <see cref="ReportWriterEmitter"/>'s.
/// </summary>
internal sealed class ReportSectionEmitter(EmitContext ctx, EcState ecState, BoundaryImages images, ReportClauseEmitter clauses, ReportPresenceEmitter presence, ReportLineEmitter lines,
    ReportControlEmitter controls, ReportSumEmitter sums) : ReportEmitter(ctx)
{
    private const string CodeWithoutValue = "no function was activated, so the evaluation gives no value: the one in force stays (§2023:13.18.12.4 GR3)";

    /// <summary>The per-report class members, in declaration order: the engine field, the NumProfile statics of the SUM counters' and PAGE-COUNTER's registers
    /// (synthetic items live outside the storage forest, so <c>RecordStructEmitter.ProfiledItems</c> never sees them), then per group its presence probe and per line the
    /// profiles of its numeric printable items and its compose method. Members of the unit's class (<see cref="EmitContext.Tree"/>): a program class or an OO class half.</summary>
    public ImmutableArray<EmitMember> EmitReportMembers()
    {
        var reports = Ctx.Data.Reports.Declared;
        if (reports.Count == 0) return [];
        var b = B;
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        Comment Note(string text) => b.Stamp(new Comment(text, CommentPlacement.EndOfLine));
        FieldDecl Profile(string name, PicInfo pic) => b.Stamp(new FieldDecl(name, RuntimeRefs.Types.NumProfile, Nullability.Oblivious, IsStatic: true, IsReadOnly: true,
            Visibility.Private, [], NumProfileTree.Of(pic, Ctx.SignEncoding)));
        foreach (var r in reports)
            members.Add(b.Stamp(new FieldDecl(MemberNames.ReportEngineField(r.CsIndex), RuntimeRefs.Types.CobolReport, Nullability.Oblivious, false, false, Visibility.Private, [],
                b.Constant(RuntimeRefs.Types.CobolReport, null))) with
            {
                BlankLinesBefore = members.Count == 0 ? 1 : 0,
                Comments = [Note($"RD {r.Name} (ISO §2023:13.14) — constructed in __Activate")],
            });
        // The NumProfile of each SUM counter's implicitly-defined register (ISO §2023:13.18.54.4 GR1 — "a conceptual
        // data item that behaves as a data item of the category numeric"). Like a printable item, the register
        // lives OUTSIDE the storage forest, so RecordStructEmitter.ProfiledItems never sees it — and unlike a printable
        // item it is a RECEIVER too (GR12), so the store needs its profile emitted here.
        // ONE profile per SUM ENTRY: a repeating entry's occurrences share the one register.
        foreach (var r in reports)
            foreach (var family in r.SumFamilies)
                if (family.Register.Pic is { } rpic)
                    members.Add(Profile(family.Register.ProfileName, rpic) with
                    {
                        Comments = [Note($"{r.Name} sum counter {family.BaseId}{(family.Count > 1 ? $"..{family.BaseId + family.Count - 1}" : "")}"
                            + $"{(family.Name is null ? "" : $" '{family.Name}'")} (ISO §2023:13.18.54.4 GR1)")],
                    });
        // The NumProfile of each report's PAGE-COUNTER register (ISO §2023:8.4.3.15.4 GR1 — a temporary unsigned
        // integer data item maintained per report). Same reason as the sum counter above: the register lives
        // outside the storage forest and §2023:8.4.3.15.3 SR1 makes it a RECEIVER, so its store needs a profile.
        foreach (var r in reports)
            if (r.PageCounterRegister.Pic is { } ppic)
                members.Add(Profile(r.PageCounterRegister.ProfileName, ppic) with { Comments = [Note($"{r.Name} PAGE-COUNTER (ISO §2023:8.4.3.15.4 GR1)")] });
        foreach (var r in reports)
            foreach (var (group, gi) in r.Groups.Select((g, i) => (g, i)))
            {
                if (presence.PresenceProbe(r, group, gi) is { } probe) members.Add(probe);
                foreach (var (line, li) in group.Lines.Select((l, i) => (l, i)))
                {
                    // Profiles first (declaration order is irrelevant for statics, but keep them adjacent).
                    foreach (var f in line.Fields)
                        if (f.PrintItem.Pic is { Category: PicCategory.Numeric, IsFloat: false } pic)
                            members.Add(Profile(f.PrintItem.ProfileName, pic));
                    members.Add(lines.Compose(r, group, gi, line, li));
                }
            }
        return members.ToImmutable();
    }

    /// <summary>The state of each report <paramref name="data"/> declares, as fields of the unit's static storage (<see cref="StaticStorage"/>).</summary>
    public static IEnumerable<EmitMember> StaticStateFields(EmitBuilder b, DataBindResult data)
    {
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        foreach (var r in data.Reports.Declared)
            yield return b.Stamp(new FieldDecl(MemberNames.ReportStateField(r.CsIndex), RuntimeRefs.Types.ReportState, Nullability.Oblivious, false, false,
                Visibility.Internal, [], InitialState(b))) with
            {
                Comments = [b.Stamp(new Comment($"the state of report {r.Name}: a static item (ISO §2023:8.6.4)", CommentPlacement.EndOfLine))],
            };
    }

    /// <summary>The statements of the static storage's <c>__Reset</c> for the reports <paramref name="data"/> declares. Static data placed in the initial state has its
    /// file connectors in no open mode (§2023:14.6.2.3.2), so no report of them is active: each report's state field receives the value its declaration carries.</summary>
    public static ImmutableArray<EmitStmt> StateResets(EmitBuilder b, DataBindResult data, ModuleType unit)
    {
        if (data.Reports.Declared.Count == 0) return [];
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        return [.. data.Reports.Declared.Select(r => b.Commented(b.Do(b.Store(StaticStorage.Own(b, unit, MemberNames.ReportStateField(r.CsIndex), RuntimeRefs.Types.ReportState), InitialState(b))),
            $"report {r.Name} is not active (§2023:14.6.2.3.2)"))];
    }

    /// <summary>The state of a report no statement has been executed for.</summary>
    private static EmitExpr InitialState(EmitBuilder b) => b.New(RuntimeRefs.ReportState.New);

    /// <summary>The per-instance report-engine construction (inside <c>__Activate</c>'s once-per-instance block, right after the file registration, or an OO class
    /// half's constructor — hazard: the report FD must be registered BEFORE the engine's first write, REPORT_WRITER_DESIGN §4): the engine with its
    /// §2023:13.18.39.4 geometry, each group with its compose table, the CODE clause (§2023:13.18.12), the CONTROL get/set delegates (§2023:13.18.16) and the
    /// SUM counters (§2023:13.18.54). The engine is per instance because its delegates read that activation's data. What the report keeps from one statement to the next lives as
    /// long as its file connector (§2023:8.6.4): in the unit's static storage where it has one (<see cref="StaticStateFields"/>), so a report initiated in one
    /// activation is active in the next, else with the instance.</summary>
    public ImmutableArray<EmitStmt> EmitReportConstruction()
    {
        var reports = Ctx.Data.Reports.Declared;
        if (reports.Count == 0) return [];
        var b = B;
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        var groups = new ReportGroupLocals(b);
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var r in reports)
        {
            if (r.File is null) continue;   // diagnosed at bind (§2023:13.18.46) — compile already failed
            statements.Add(b.Do(b.Store(Tree.Places.ReportEnginePlace(r.CsIndex, 0), b.ObjectInit(
                b.New(RuntimeRefs.CobolReport.New,
                    Ctx.Data.UnitStaticWs ? b.Load(StaticStorage.Member(b, Tree.Self, MemberNames.ReportStateField(r.CsIndex), RuntimeRefs.Types.ReportState)) : InitialState(b),
                    b.Constant(Str, r.Name), UseTierEmitter.FileKey(b, r.File, Tree.Self), I(r.LineWidth), I(r.EnginePageWidth), b.Constant(Bool, r.Paged),
                    I(r.PageLimit), I(r.Heading), I(r.FirstDetail), I(r.LastControlHeading), I(r.LastDetail), I(r.Footing)),
                b.PropertyInit(RuntimeRefs.CobolReport.Edition, I(Ctx.Data.DialectLevel))))));
            if (r.Code is { } code) statements.Add(Code(r, code));
            foreach (var (group, gi) in r.Groups.Select((g, i) => (g, i)))
                statements.AddRange(Group(r, group, gi, groups));
            var identification = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (var ctl in r.Controls) statements.Add(controls.Control(r, ctl, identification));
            if (identification.Count > 0)
                statements.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.SetControlIdentification, Engine(r),
                    b.Lambda(null, [], b.Block(identification.ToImmutable()), RuntimeRefs.Types.Action, isStatic: false))),
                    "the control data items each GENERATE and TERMINATE identifies as its first act (§2002:13.16.15.3 GR3, GR4a; §2002:14.8.42.3 GR3)"));
            statements.AddRange(sums.Sums(r, groups));
        }
        statements.AddRange(sums.CrossEngineAdditions(reports, groups));
        // ⛔ NO USE BEFORE REPORTING HOOK IS INSTALLED HERE. The declarative run before a group is
        // produced is selected per STATEMENT (§2023:14.9.49.4 GR4 — "FORMATS 1 AND 2"), so it travels with the GENERATE /
        // TERMINATE call as the selector ReportWriterEmitter.EmitBeforeReportingSelectors writes; an engine-wide hook installed by the
        // declaring program would run the declaring program's NON-global declaratives for a contained program's
        // GENERATE of a GLOBAL report, and could never run the contained program's own.
        return statements.ToImmutable();
    }

    /// <summary>The instance method <paramref name="name"/> of the unit's class as a delegate of <paramref name="delegateType"/> over <c>this</c>.</summary>
    private EmitExpr OwnMethod(string name, ImmutableArray<EmitType> parameters, EmitType returns, EmitType delegateType)
    {
        var self = Tree.Self;
        return B.MethodGroup(new MethodRef(self, name, parameters, returns, false, 0), delegateType, B.Load(B.ThisAt(self)));
    }

    /// <summary>The CODE clause (§2023:13.18.12): the characters every logical record of this report begins with (GR1). A
    /// literal is a constant; an identifier is READ by the engine at each body group (GR3 — the value is used
    /// until the next evaluation), through the one boundary image read the CONTROL operands use.</summary>
    private EmitStmt Code(ReportModel r, ReportCodeModel code)
    {
        var b = B;
        if (code.Literal is { } literal)
            return b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.SetCode, Engine(r), clauses.Getter([], b.Constant(Str, literal), isStatic: true))), "CODE literal-1 (§2023:13.18.12.4 GR1)");
        if (code.Value is { } codePlace)   // a function-bearing subscript's store runs at each read
        {
            int evaluated = ecState.ArgumentEvaluations;
            var read = new List<EmitStmt>(clauses.Steps(code.Steps));
            read.Add(b.Return(images.BoundaryImage(codePlace)));
            read = clauses.WithoutValue(evaluated, read, CodeWithoutValue, b.Return(b.Call(RuntimeRefs.CobolReport.CodeInForce, Engine(r), I(code.Length))));
            return b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.SetCode, Engine(r), b.Lambda(null, [], b.Block([.. read]), ReportClauseEmitter.ReadImage, isStatic: false))), "CODE identifier-1 (§2023:13.18.12.4 GR3)");
        }
        return EmitText.LoudStmt(b, $"report {r.Name}: CODE identifier '{code.Written}' does not resolve to a place this backend can read (ISO §2023:13.18.12.4 GR3)");
    }

    /// <summary>One report group's construction: <c>var __rg = new ReportGroup(kind, name, level, lines)</c>, its presence probe, its OR PAGE and NEXT GROUP, and its
    /// registration with the engine. A conditioned line carries its slot in the group's presence snapshot, which the engine takes once per presentation, BEFORE any
    /// LINE processing (§2023:13.18.41.4 GR2); an unconditional line takes the three-argument construction. A line that seeds or steps from a §2023:13.18.38.4
    /// GR12c/GR12d step anchor adds the anchor pair, which then forces the slot argument to be written out even when it is −1. A first line whose LINE clause
    /// carries the NEXT PAGE phrase (§2023:13.18.35.2 Format 1) adds it.</summary>
    private IEnumerable<EmitStmt> Group(ReportModel r, ReportGroupModel group, int gi, ReportGroupLocals groups)
    {
        var b = B;
        var plan = presence.PlanOf(r, group);
        var lineCtor = RuntimeRefs.ReportGroupLine.New;
        EmitExpr Line(ReportLineModel l, int li)
        {
            EmitExpr Omitted(int position) => b.Omitted(lineCtor, position);
            bool anchored = l.Anchor > 0;
            EmitExpr slot = plan.Lines.TryGetValue(l, out int ls) ? I(ls) : anchored ? I(-1) : Omitted(3);
            return b.New(lineCtor, b.Constant(RuntimeRefs.Types.ReportLineKind, (int)l.Kind.ToRuntime()), I(l.Value),
                OwnMethod($"__RPT_C_{r.CsIndex}_{gi}_{li}", [], Str, ReportClauseEmitter.ReadImage), slot,
                anchored ? I(l.Anchor) : Omitted(4), anchored ? I(l.RelativeBase) : Omitted(5),
                l.NextPage ? b.Constant(Bool, true) : Omitted(6));
        }
        var lines = group.Lines.Count == 0
            ? (EmitExpr)b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.ReportGroupLine]), null)
            : b.ArrayInit(RuntimeRefs.Types.ReportGroupLine, [.. group.Lines.Select(Line)]);
        var rg = b.NewLocal($"__rg{r.CsIndex}_{gi}", RuntimeRefs.Types.ReportGroup);
        groups.Add(r, gi, rg);
        yield return b.LocalDecl(rg, b.New(RuntimeRefs.ReportGroup.New, b.Constant(RuntimeRefs.Types.ReportGroupKind, (int)group.Kind.ToRuntime()),
            b.Constant(Str, group.Name ?? ""), I(group.ControlLevel), lines));
        if (plan.Tests.Count > 0)
            yield return b.Do(b.Call(RuntimeRefs.ReportGroup.SetPresence, Read(rg), I(plan.Tests.Count),
                OwnMethod($"__RPT_P_{r.CsIndex}_{gi}", [ReportPresenceEmitter.Flags], new PrimitiveType(Primitive.Void), new GenericInstance(RuntimeRefs.Types.Action_1, [ReportPresenceEmitter.Flags]))));
        // The entries a GROUP INDICATE clause gates (§2023:13.18.28.4 GR1): the engine adds its condition to their slots.
        if (plan.Indicated.ToList() is { Count: > 0 } indicated)
            yield return b.Do(b.Call(RuntimeRefs.ReportGroup.SetGroupIndicated, Read(rg), b.ArrayInit(Int, [.. indicated.Select(I)])));
        // The OR PAGE phrase of a control heading (§2023:13.18.57.2) — the engine reprints the
        // heading after each page advance (§2023:13.18.57.4 GR6c).
        if (group.OrPage)
            yield return b.Do(b.Call(RuntimeRefs.ReportGroup.set_OrPage, Read(rg), b.Constant(Bool, true)));
        // The NEXT GROUP clause (§2023:13.18.37) — the bound runtime record; the engine applies it after the group's last line (GR2).
        if (group.NextGroup is { } ng)
            yield return b.Do(b.Call(RuntimeRefs.ReportGroup.set_NextGroup, Read(rg), b.New(RuntimeRefs.ReportNextGroup.New,
                b.Constant(RuntimeRefs.Types.ReportNextGroupKind, (int)ng.Kind), I(ng.Value), b.Constant(Bool, ng.Reset))));
        yield return b.Do(b.Call(RuntimeRefs.CobolReport.AddGroup, Engine(r), Read(rg)));
    }
}
