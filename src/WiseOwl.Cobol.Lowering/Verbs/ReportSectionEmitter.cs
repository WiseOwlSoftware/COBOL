// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// THE REPORT SECTION (ISO/IEC 1989:2023 §2023:13.14–§2023:13.18; REPORT_WRITER_DESIGN §4), as emit-tree nodes of the family
/// <see cref="EmitFamily.ReportScreenCommunicationSections"/>: per report an engine instance field (<c>__RPT_n</c>, a <c>CobolReport</c>), constructed in
/// <c>__Activate</c> (or an OO class half's constructor) after the file registration (<see cref="EmitReportConstruction"/>, this type's construction half); per report
/// group with a conditioned entry one presence probe the engine runs once per presentation; per report LINE one compose method the engine invokes at presentation
/// time. Every printable item renders through the ONE MOVE conversion (<c>ElementaryMoveConverter.Convert</c>), which IS §2023:13.18.53.4 GR1's "SOURCE specifies
/// the sending operand of an implicit MOVE statement to the printable item" (PIC-governed alignment and editing), and every VALUE operand through the ONE VALUE recipe
/// (§2023:13.18.63). The statements that drive the engine (GENERATE, INITIATE, TERMINATE, SUPPRESS) and their USE BEFORE REPORTING selectors are
/// <see cref="ReportWriterEmitter"/>'s.
/// </summary>
internal sealed partial class ReportSectionEmitter(
    EmitContext ctx, NumericRenderer num, PlaceTable places, ElementaryMoveConverter converter, ConditionRenderer cond, EcState ecState, CallEmitter calls)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Dbl = new(Primitive.Double);
    private static readonly ArrayType Flags = new(Bool);
    private static readonly EmitType Apply = new GenericInstance(RuntimeRefs.Types.Func_2, [Wide, Wide]);
    private static readonly EmitType ReadImage = new GenericInstance(RuntimeRefs.Types.Func_1, [Str]);
    private static readonly EmitType WriteImage = new GenericInstance(RuntimeRefs.Types.Action_1, [Str]);
    private static readonly EmitType ImagesEqual = new GenericInstance(RuntimeRefs.Types.Func_3, [Str, Str, Bool]);
    private static readonly ArrayType Names = new(Str);

    private const string ItemWithoutValue = "no function was activated, so the item has no value: the next report item (§2023:14.9.16.4 GR8)";
    private const string EntryWithoutValue = "no function was activated, so the condition has no value: the entry is absent (§2023:14.9.16.4 GR8)";
    private const string AddendWithoutValue = "no function was activated, so the addend has no value and adds nothing (§2023:14.9.16.4 GR8, §2023:13.18.54.4 GR9)";
    private const string CounterWithoutValue = "no function was activated, so the counter has no value, nor has what names it (§2023:14.9.16.4 GR8)";
    private const string CodeWithoutValue = "no function was activated, so the evaluation gives no value: the one in force stays (§2023:13.18.12.4 GR3)";

    /// <summary>The DATA DIVISION emitter of THIS unit, built once on first use — the report lane reaches it for exactly one thing:
    /// <see cref="DataEmitter.ValueOf"/>, the ONE §2023:13.18.63 VALUE recipe a format-4 operand is initialized by. Lazy and cached because a compose method asks once per
    /// printable item per repetition, and a DataEmitter builds a PhysicalModel and its slicer/codec collaborators.</summary>
    private DataEmitter? _data;
    private DataEmitter Data => _data ??= new DataEmitter(ctx);

    private TreeEmission Tree => ctx.RequiredTree("the REPORT SECTION");

    private EmitBuilder B => Tree.Builder;

    private NumNodes K => new(B);

    /// <summary>The engine of <paramref name="r"/> in the program that declares it (depth 0): the compose methods, probes and construction stand there.</summary>
    private EmitExpr Engine(ReportModel r) => Tree.Places.ReportEngine(r.CsIndex, 0);

    /// <summary>The per-report class members, in declaration order: the engine field, the NumProfile statics of the SUM counters' and PAGE-COUNTER's registers
    /// (synthetic items live outside the storage forest, so <c>RecordStructEmitter.ProfiledItems</c> never sees them), then per group its presence probe and per line the
    /// profiles of its numeric printable items and its compose method. Members of the unit's class (<see cref="EmitContext.Tree"/>): a program class or an OO class half.</summary>
    public ImmutableArray<EmitMember> EmitReportMembers()
    {
        var reports = ctx.Data.Reports.Declared;
        if (reports.Count == 0) return [];
        var b = B;
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        Comment Note(string text) => b.Stamp(new Comment(text, CommentPlacement.EndOfLine));
        FieldDecl Profile(string name, PicInfo pic) => b.Stamp(new FieldDecl(name, RuntimeRefs.Types.NumProfile, Nullability.Oblivious, IsStatic: true, IsReadOnly: true,
            Visibility.Private, [], NumProfileTree.Of(pic, ctx.SignEncoding)));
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
                if (PresenceProbe(r, group, gi) is { } probe) members.Add(probe);
                foreach (var (line, li) in group.Lines.Select((l, i) => (l, i)))
                {
                    // Profiles first (declaration order is irrelevant for statics, but keep them adjacent).
                    foreach (var f in line.Fields)
                        if (f.PrintItem.Pic is { Category: PicCategory.Numeric, IsFloat: false } pic)
                            members.Add(Profile(f.PrintItem.ProfileName, pic));
                    members.Add(Compose(r, group, gi, line, li));
                }
            }
        return members.ToImmutable();
    }

    /// <summary>⛔ ONE PRESENCE SNAPSHOT PER GROUP PRESENTATION — the slots of one report group's
    /// conditioned entries, in a fixed order: each conditioned LINE (its PRESENT WHEN chain AND its enclosing
    /// OCCURS … DEPENDING counts, <see cref="Conditioned"/>), each conditioned printable item (its field-local
    /// chain AND its repetition guards), each conditioned SUM entry the group prints (its FULL chain). ISO
    /// §2023:13.18.41.4 GR2 evaluates every condition-1 of the group "before the processing of any LINE clauses for the
    /// report group" and §2023:13.18.38.4 GR13 evaluates data-name-1 "just before the processing for the first LINE
    /// clause", so the engine runs the probe ONCE, before the page-fit test, and the placement, the compose and the
    /// sum reset all read its answers. The compose never evaluates an item's chain itself — after the page advance
    /// the group's own fit test causes — and the engine never re-runs a SUM entry's chain at the end of the group.
    /// An entry subject to a GROUP INDICATE clause (<see cref="IReportPresence.IndicatedBy"/>) has a slot too, and the slot is
    /// marked (<see cref="Indicated"/>): the probe answers the entry's other conditions, and the engine adds the §2023:13.18.28.4 GR1 condition,
    /// which is its own state and which this group's page advance re-arms.</summary>
    private sealed class PresencePlan
    {
        /// <summary>One slot: the entry whose presence it answers, at occurrence <paramref name="Rep"/> of its placements.</summary>
        public readonly record struct Test(IReportPresence Entry, int Rep);

        public List<Test> Tests { get; } = [];

        /// <summary>The slots of the entries a GROUP INDICATE clause gates.</summary>
        public IEnumerable<int> Indicated => Enumerable.Range(0, Tests.Count).Where(k => Tests[k].Entry.IndicatedBy is not null);

        /// <summary>Append a slot, returning its number.</summary>
        public int Add(IReportPresence entry, int rep = 0)
        {
            Tests.Add(new Test(entry, rep));
            return Tests.Count - 1;
        }

        public Dictionary<ReportLineModel, int> Lines { get; } = new(ReferenceEqualityComparer.Instance);
        public Dictionary<ReportFieldModel, int> Fields { get; } = new(ReferenceEqualityComparer.Instance);
        public Dictionary<ReportSumModel, int> Sums { get; } = new(ReferenceEqualityComparer.Instance);

        /// <summary>The slot of each conditioned SOURCE / VALUE entry occurrence of the group — what §2023:13.18.54.4 GR11
        /// asks of a rolled total's data-name-1 ("declared to be absent as a result of a PRESENT WHEN clause or an
        /// OCCURS clause with the DEPENDING phrase"). A SUM entry's occurrence reads its counter's slot (<see cref="Sums"/>).</summary>
        public Dictionary<ReportItemOccurrence, int> Items { get; } = new(ReferenceEqualityComparer.Instance);

        /// <summary>The slot of a conditioned entry, −1 for an unconditional one.</summary>
        public static int SlotOf<T>(Dictionary<T, int> slots, T entry) where T : notnull =>
            slots.TryGetValue(entry, out int k) ? k : -1;
    }

    private readonly Dictionary<ReportGroupModel, PresencePlan> _plans = new(ReferenceEqualityComparer.Instance);

    /// <summary>The group's <see cref="PresencePlan"/>, built once and shared by the probe, the compose methods
    /// and the construction, so the three agree on every slot number.</summary>
    private PresencePlan PlanOf(ReportModel r, ReportGroupModel group)
    {
        if (_plans.TryGetValue(group, out var plan)) return plan;
        plan = new PresencePlan();
        foreach (var l in group.Lines)
        {
            if (Conditioned(l)) plan.Lines[l] = plan.Add(l);
            foreach (var f in l.Fields)
                if (Conditioned(f))
                {
                    // A chain naming a counter of the field's OWN entry reads a different occurrence at each placement of
                    // a multiple COLUMN clause (GR3), so each placement has its own slot, consecutive from Fields[f].
                    for (int rep = 0; rep < PresenceSlotCount(f); rep++)
                    {
                        int slot = plan.Add(f, rep);
                        if (rep == 0) plan.Fields[f] = slot;
                    }
                }
        }
        // A SUM counter's presence is BOTH halves of §2023:13.18.54.4 GR10 — its PRESENT WHEN chain and its occurrence's
        // OCCURS … DEPENDING tests: an absent occurrence's counter is neither printed nor reset.
        foreach (var s in r.Sums)
            if (ReferenceEquals(s.PrintedIn, group) && Conditioned(s)) plan.Sums[s] = plan.Add(s);
        // A SOURCE / VALUE entry's occurrence is absent exactly when its full chain or its OCCURS … DEPENDING count says
        // so (§2023:13.18.54.4 GR11) — the SUM entry's twin above, and read in the same snapshot, by the rolled addition.
        foreach (var o in r.ItemOccurrences)
            if (o.Sum is null && ReferenceEquals(o.Family.Group, group) && Conditioned(o))
                plan.Items[o] = plan.Add(o, o.Family.Columns > 1 ? o.Coordinates[^1] : 0);
        _plans[group] = plan;
        return plan;
    }

    /// <summary>The per-group presence probe the engine runs once per presentation (see <see cref="PresencePlan"/>):
    /// <c>void __RPT_P_r_g(bool[] __p)</c>, one store per slot; null for a group with no conditioned entry.
    /// <para>⛔ EACH PRESENT WHEN CLAUSE'S CONDITION IS EVALUATED ONCE. "Condition-1 of each PRESENT WHEN clause is evaluated before the processing of any LINE clauses for
    /// the report group" (§2023:13.18.41.4 GR2): one evaluation of each clause, whose answer every chain it is composed into reads, because a condition may activate a
    /// function or a method and a second activation is a second effect. A clause that names a VARYING counter has one evaluation per occurrence of the counters it names
    /// (§2023:13.18.38.4 GR11). A slot is then the entry's presence as ONE boolean: every condition of its chain true (GR2b: an absent ancestor absents every subordinate),
    /// and each enclosing repetition's OCCURS … DEPENDING test (<see cref="RepetitionTest"/>), the two suppressors of §2023:13.18.63.4 GR22 that are conditions.</para></summary>
    /// <remarks>An entry whose condition has no value is absent (<see cref="WithoutValue"/>): what follows the entry in logical order is what the GENERATE goes on with, and the conditions of
    /// the other entries are evaluated.</remarks>
    private MethodDecl? PresenceProbe(ReportModel r, ReportGroupModel group, int gi)
    {
        var plan = PlanOf(r, group);
        if (plan.Tests.Count == 0) return null;
        var b = B;
        EmitStmt Slot(int k, EmitExpr value) => b.Do(b.Store(b.ElementAt(b.Load(b.ParamAt(0, "__p", Flags)), b.Constant(Int, k)), value));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var evaluated = new Dictionary<BoundCondition, Dictionary<string, Local>>(ReferenceEqualityComparer.Instance);
        int answers = 0;
        for (int k = 0; k < plan.Tests.Count; k++)
        {
            var (entry, rep) = plan.Tests[k];
            var tests = new List<EmitExpr>();
            for (int i = 0; i < entry.PresentWhen.Count; i++)
            {
                var condition = entry.PresentWhen[i];
                var named = entry.CountersNamedBy(i).ToList();
                string occurrence = string.Join(",", named.Select(u => $"{u.Counter.Uid}@{u.Ordinal + (u.PerPlacement ? rep : 0)}"));
                if (!evaluated.TryGetValue(condition, out var answered)) evaluated[condition] = answered = new(StringComparer.Ordinal);
                if (!answered.TryGetValue(occurrence, out var answer))
                {
                    answered[occurrence] = answer = b.NewLocal($"__present_{answers++}", Bool);
                    int before = ecState.ArgumentEvaluations;
                    if (named.Count == 0)
                    {
                        var test = PresentTest(condition);
                        bool canBeLeft = ecState.ArgumentEvaluations > before;
                        body.Add(b.LocalDecl(answer, canBeLeft ? b.Constant(Bool, false) : test));
                        if (canBeLeft) body.AddRange(WithoutValue(before, [b.Do(b.Store(b.LocalAt(answer), test))], EntryWithoutValue));
                    }
                    else
                    {
                        // The clause names a VARYING counter: evaluate it with the counters at the occurrence the entry stands in, the same compose-locals a placement
                        // declares (VaryingCounters, §2023:13.18.64.3 SR2), in a block of its own.
                        body.Add(b.LocalDecl(answer, b.Constant(Bool, false)));
                        var valued = new CounterValues();
                        var at = VaryingCounters(r, entry.PresentCounters, rep, valued);
                        before = ecState.ArgumentEvaluations;
                        at.AddRange(WhereValued(valued.Of(named.Select(u => u.Counter)),
                            WithoutValue(before, [b.Do(b.Store(b.LocalAt(answer), PresentTest(condition)))], EntryWithoutValue)));
                        body.Add(b.Commented(b.Block([.. at]), $"VARYING counters at occurrence {rep + 1} (§2023:13.18.64.3 SR2)", CommentPlacement.OwnLine));
                    }
                }
                tests.Add(b.Load(b.LocalAt(answer)));
            }
            tests.AddRange(entry.RepetitionGuards.Select(RepetitionTest));
            body.Add(Slot(k, tests.Count == 0 ? b.Constant(Bool, true) : b.Chain(LogicalOp.AndAlso, [.. tests])));
        }
        return b.Stamp(new MethodDecl($"__RPT_P_{r.CsIndex}_{gi}", [b.Stamp(new ParameterDecl("__p", Flags, Nullability.Oblivious, null))],
            new PrimitiveType(Primitive.Void), Nullability.Oblivious, false, Visibility.Private, b.Block(body.ToImmutable()), [])) with
        {
            Comments = [b.Stamp(new Comment($"{r.Name} {group.Kind} presence (ISO §2023:13.18.41.4 GR2 / §2023:13.18.38.4 GR13)", CommentPlacement.OwnLine))],
        };
    }

    /// <summary>How many presence slots a printable item takes: one per placement when its PRESENT WHEN chain names a counter
    /// its own entry repeats through a multiple COLUMN clause (<see cref="ReportVaryingUse.PerPlacement"/>), else one.</summary>
    private static int PresenceSlotCount(ReportFieldModel f) =>
        f.PresentCounters.Any(u => u.PerPlacement) ? f.Columns.Count : 1;

    /// <summary>The locals of one compose method: the line buffer, the §2023:13.18.14.4 GR7 horizontal counter when some operand is relative, and the
    /// §2023:13.18.38.4 GR12 step anchors of the line's repeating entries.</summary>
    private sealed record ComposeLocals(Local Line, Local? HorizontalCounter, IReadOnlyDictionary<int, Local> Anchors)
    {
        public Local Hc => HorizontalCounter ?? throw new InvalidOperationException("a report line with no relative COLUMN operand has no horizontal counter (§2023:13.18.14.4 GR7)");
    }

    /// <summary>One report line's compose method: a space-filled buffer of the report's line width, each
    /// printable item placed at its COLUMN (§2023:13.18.14) with the value the §2023:13.18.53.4 GR1/GR3 implicit MOVE
    /// produces — evaluated when the ENGINE invokes the method, i.e. at presentation time, after LINE-COUNTER
    /// was set to this line's number (§2023:13.18.35.4 GR6). A field-local PRESENT WHEN chain guards its placements
    /// (§2023:13.18.41.4 GR2b — an absent item places nothing and never advances the horizontal counter, GR3f);
    /// a multiple COLUMN entry places once per operand (§2023:13.18.14.4 GR12) with its VARYING counters stepped
    /// per repetition (§2023:13.18.64.4 GR3); a relative (PLUS) operand places against the line's horizontal
    /// counter (§2023:13.18.14.4 GR7/GR8/GR9).</summary>
    private MethodDecl Compose(ReportModel r, ReportGroupModel group, int gi, ReportLineModel line, int li)
    {
        var b = B;
        var body = new List<EmitStmt>();
        var ln = b.NewLocal("__ln", RuntimeRefs.Types.ReportLineImage);
        body.Add(b.LocalDecl(ln, b.Call(RuntimeRefs.CobolReport.NewLine, Engine(r))));
        // The horizontal counter (§2023:13.18.14.4 GR7 — the rightmost occupied column, 0 at line start) exists
        // only when some operand is relative; every placed item then updates it (GR9).
        Local? hc = null;
        if (line.Fields.Any(f => f.Columns.Any(c => c.Relative)))
        {
            hc = b.NewLocal("__hc", Int);
            body.Add(b.Commented(b.LocalDecl(hc, b.Constant(Int, 0)), "the §2023:13.18.14.4 GR7 horizontal counter"));
        }
        // The step anchors of this line's repeating entries (§2023:13.18.38.4 GR12): each holds the base column of
        // ONE printable placement, written by its first repetition and read (never rewritten) by the rest, so
        // the displacement Σ ordinal × integer-3 lands on the column the item occupies in repetition 0.
        var anchors = new Dictionary<int, Local>();
        foreach (var a in line.Fields.SelectMany(f => f.Columns)
                     .Where(c => c.Kind == ReportColumnKindModel.AnchorSeed)
                     .Select(c => c.AnchorId).Distinct().Order())
        {
            anchors[a] = b.NewLocal($"__ra{a}", Int);
            body.Add(b.Commented(b.LocalDecl(anchors[a], b.Constant(Int, 0)), "§2023:13.18.38.4 GR12 — a repeating entry's step anchor"));
        }
        var locals = new ComposeLocals(ln, hc, anchors);
        foreach (var f in line.Fields)
            body.AddRange(FieldPlacements(r, gi, PresencePlan.SlotOf(PlanOf(r, group).Fields, f), f, locals));
        // the buffer's characters: ReportLineImage's override of Object.ToString, called through the declaration it overrides (ECMA-335 III.4.2 callvirt), so the receiver is the object
        body.Add(b.Return(b.Call(RuntimeRefs.Object.ToString_, b.Convert(b.Load(b.LocalAt(ln)), new PrimitiveType(Primitive.Object), ConversionKind.Reference, isImplicit: false))));
        return b.Stamp(new MethodDecl($"__RPT_C_{r.CsIndex}_{gi}_{li}", [], Str, Nullability.Oblivious, false, Visibility.Private, b.Block([.. body]), [])) with
        {
            Comments = [b.Stamp(new Comment($"{r.Name} {group.Kind} line {li + 1}", CommentPlacement.OwnLine))],
        };
    }

    /// <summary>The placement of <paramref name="image"/> at <paramref name="column"/> of the line (<c>CobolReport.Place</c>, which tests the §2023:13.18.14.4 GR4
    /// column overlap and GR5 page width as it places).</summary>
    private EmitStmt Place(ReportModel r, ComposeLocals locals, EmitExpr column, EmitExpr image) =>
        B.Do(B.Call(RuntimeRefs.CobolReport.Place, Engine(r), B.Load(B.LocalAt(locals.Line)), column, image));

    private EmitExpr I(int value) => B.Constant(Int, value);

    private EmitExpr Read(Local local) => B.Load(B.LocalAt(local));

    private EmitStmt Assign(Local local, EmitExpr value, string comment) => B.Commented(B.Do(B.Store(B.LocalAt(local), value)), comment);

    private EmitExpr Plus(EmitExpr left, int right) => B.Binary(BinaryOp.Add, left, I(right));

    /// <summary>One printable entry's placements in the compose body (see <see cref="Compose"/>). The COBOL-85 shape — one absolute operand, unconditional, no VARYING,
    /// in an all-absolute line — is its single placement.</summary>
    /// <param name="gi">The group's index in its report — the engine's <c>ReportGroup.Index</c>.</param>
    /// <param name="presentSlot">The item's slot in the group's presence snapshot (<see cref="PresencePlan"/>),
    /// −1 when it carries no PRESENT WHEN chain, no GROUP INDICATE clause and no repetition guard.</param>
    private List<EmitStmt> FieldPlacements(ReportModel r, int gi, int presentSlot, ReportFieldModel f, ComposeLocals locals)
    {
        var b = B;
        int width = f.PrintItem.DisplayTextWidth;
        if (locals.HorizontalCounter is null && f.Columns.Count == 1 && presentSlot < 0 && f.Varyings.Count == 0)
        {
            int before = ecState.ArgumentEvaluations;
            var single = new List<EmitStmt>();
            var image = FieldImage(r, f, 0, single);
            single.Add(Place(r, locals, I(f.Columns[0].AbsoluteLeftmost(width)), image));
            return WithoutValue(before, single, ItemWithoutValue);
        }
        // The placement's presence — ALL THREE suppressors §2023:13.18.63.4 GR22 names ("a GROUP INDICATE, PRESENT
        // WHEN, or OCCURS clause with the DEPENDING phrase may suppress the appearance of the item"), in one test:
        // the PRESENT WHEN chain (§2023:13.18.41.4 GR2b) and every enclosing repeating entry's OCCURS … DEPENDING test
        // (§2023:13.18.38.4 GR13) as the group's presence SNAPSHOT recorded them before any LINE clause was processed;
        // and the GROUP INDICATE condition, which §2023:13.18.28.4 GR1 makes "the same effect as a
        // PRESENT WHEN clause" whose condition the engine owns and adds to the slot (ReportGroup.SetGroupIndicated).
        // An absent item places nothing and never advances the horizontal counter, so an indicated item
        // with a relative COLUMN operand needs nothing of its own.
        // A chain naming the counter of the entry's own multiple COLUMN clause has one slot per placement (PresenceSlotCount),
        // read inside the placement loop; every other chain has the one slot, read once for all placements.
        bool slotPerPlacement = presentSlot >= 0 && PresenceSlotCount(f) > 1;
        EmitExpr IsPresent(int slot) => b.Call(RuntimeRefs.CobolReport.IsPresent, Engine(r), I(gi), I(slot));
        List<EmitExpr> tests = presentSlot >= 0 && !slotPerPlacement ? [IsPresent(presentSlot)] : [];
        // An absent repetition 0 of a STEPped entry still fixes the step anchors: §2023:13.18.38.4 GR12b measures every later
        // repetition from the column the items occupy in the preceding repetition, and a WHOLLY absent field occupies none, so its
        // layout is the one its entry takes when present: EVERY operand's hoisted seed is written OUTSIDE every
        // presence test — the field's and each placement's — at the column the operands before it would leave the horizontal
        // counter on. The hoist serves a wholly absent field and an absent operand 0; a LATER operand (repetition > 0) of a
        // PRESENT field has its anchor rewritten from the live counter INSIDE the field guard (below).
        var statements = AnchorSeeds(f, locals);
        var guarded = new List<EmitStmt>();
        for (int rep = 0; rep < f.Columns.Count; rep++)
        {
            // VARYING counters (§2023:13.18.64.4 GR3/GR4): each placement runs in its OWN block that declares every counter in
            // scope at the value its declaring entry's occurrence gives it, so a SOURCE, a subscript or a FROM/BY
            // expression names a counter by its one compose-local variable whichever placement of whichever field reads it.
            // A present operand's anchor is the column GR8 gives it NOW: an absent earlier operand never advanced the horizontal
            // counter (§2023:13.18.41.4 GR2b), so the hoisted seed — which assumes every earlier operand present — would put
            // this operand at a column no GR8 computation reaches. Operand 0 reads the same counter the hoisted
            // seed does, so only a later operand needs the rewrite.
            var spec = f.Columns[rep];
            if (rep > 0 && spec.Kind == ReportColumnKindModel.AnchorSeed)
                guarded.Add(Assign(locals.Anchors[spec.AnchorId], Plus(Read(locals.Hc), spec.Value),
                    "§2023:13.18.14.4 GR8 — the live counter, an absent earlier operand left it in place"));
            int evaluated = ecState.ArgumentEvaluations;
            var occurrence = VaryingCounters(r, f.Varyings, rep);
            var placement = new List<EmitStmt>();
            // The operand this repetition takes (§2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4 — the ONE cycling reader is
            // ReportFieldModel.SourceAt). The index is the repetition ORDINAL, so a PRESENT WHEN that suppresses
            // the item does not shift the assignment (GR23's last sentence).
            var image = FieldImage(r, f, rep, placement);
            if (ecState.ArgumentEvaluations > evaluated)
            {
                // an item without a value leaves the horizontal counter where it was, as an absent one does (§2023:13.18.41.4 GR2b), so the value is formed before the counter moves
                var formed = b.NewLocal(ctx.Names.Next(NameStems.ReportImage), Str);
                placement.Add(b.LocalDecl(formed, image));
                image = Read(formed);
            }
            switch (spec.Kind)
            {
                case ReportColumnKindModel.Absolute:
                    // GR6 b)-d): LEFT, RIGHT or CENTER fixes the leftmost column from integer-1 and the printable-size
                    // (ReportColumnSpec.AbsoluteLeftmost — the ONE computation the bind-time width walk uses too).
                    placement.Add(Place(r, locals, I(spec.AbsoluteLeftmost(width)), image));
                    if (locals.HorizontalCounter is { } absoluteHc)
                        placement.Add(Assign(absoluteHc, I(spec.AbsoluteRightmost(width)), "§2023:13.18.14.4 GR9"));
                    break;
                case ReportColumnKindModel.Relative:
                    placement.Add(Assign(locals.Hc, Plus(Read(locals.Hc), spec.Value), "§2023:13.18.14.4 GR8 — leftmost = horizontal counter + integer-2"));
                    placement.Add(Place(r, locals, Read(locals.Hc), image));
                    placement.Add(Assign(locals.Hc, Plus(Read(locals.Hc), width - 1), "§2023:13.18.14.4 GR9"));
                    break;
                case ReportColumnKindModel.AnchorSeed:
                    // Repetition 0 of a STEP'd repeating entry whose COLUMN operand is relative: place as GR8
                    // says AND remember the column, because §2023:13.18.38.4 GR12 measures the later repetitions from
                    // the column this one occupies, not from the horizontal counter (which holds its RIGHTMOST); the
                    // anchor is the one written for this operand — repetition 0's hoisted seed (AnchorSeeds), or, for a later
                    // operand, the live-counter rewrite at the top of this iteration.
                    placement.Add(Place(r, locals, Read(locals.Anchors[spec.AnchorId]), image));
                    placement.Add(Assign(locals.Hc, Plus(Read(locals.Anchors[spec.AnchorId]), width - 1), "§2023:13.18.14.4 GR9"));
                    break;
                default:
                    placement.Add(b.Commented(Place(r, locals, Plus(Read(locals.Anchors[spec.AnchorId]), spec.Value), image),
                        $"§2023:13.18.38.4 GR12 — {spec.Value} columns right of repetition 0"));
                    if (locals.HorizontalCounter is { } stepHc)
                        placement.Add(Assign(stepHc, Plus(Read(locals.Anchors[spec.AnchorId]), spec.Value + width - 1), "§2023:13.18.14.4 GR9"));
                    break;
            }
            if (slotPerPlacement)
                occurrence.Add(b.Commented(b.If(IsPresent(presentSlot + rep), b.Block([.. placement])),
                    $"presence at placement {rep + 1} (§2023:13.18.41.4 GR2b)"));
            else occurrence.AddRange(placement);
            occurrence = WithoutValue(evaluated, occurrence, ItemWithoutValue);
            if (f.Varyings.Count > 0)
                guarded.Add(b.Commented(b.Block([.. occurrence]), $"VARYING counters at placement {rep + 1} (§2023:13.18.64.4 GR3)", CommentPlacement.OwnLine));
            else guarded.AddRange(occurrence);
        }
        if (tests.Count > 0)
            statements.Add(b.Commented(b.If(b.Chain(LogicalOp.AndAlso, tests), b.Block([.. guarded])),
                "presence (§2023:13.18.41.4 GR2b / §2023:13.18.28.4 GR1 / §2023:13.18.38.4 GR13)"));
        else statements.AddRange(guarded);
        return statements;
    }

    /// <summary>The step anchor of every operand of <paramref name="f"/>'s multiple COLUMN clause that is the seed of one
    /// (<see cref="ReportColumnKindModel.AnchorSeed"/>), written before any presence test (§2023:13.18.38.4 GR12: "the column repetition 0
    /// would occupy"). Each seed is the column its operand takes when every operand before it is present (§2023:13.18.14.4
    /// GR8/GR9), tracked as a base expression plus a constant: the column the operand would occupy for a later repetition when its whole
    /// field is absent. A field that IS present rewrites each later operand's anchor from the live counter just before the placement
    /// (<see cref="FieldPlacements"/>), because an absent earlier operand never advanced it (§2023:13.18.41.4 GR2b).</summary>
    private List<EmitStmt> AnchorSeeds(ReportFieldModel f, ComposeLocals locals)
    {
        var seeds = new List<EmitStmt>();
        if (!f.Columns.Any(c => c.Kind == ReportColumnKindModel.AnchorSeed)) return seeds;
        Func<EmitExpr> basis = () => Read(locals.Hc);
        int delta = 0;
        int width = f.PrintItem.DisplayTextWidth;
        foreach (var c in f.Columns)
            switch (c.Kind)
            {
                case ReportColumnKindModel.Absolute:
                    (basis, delta) = (() => I(0), c.AbsoluteRightmost(width));
                    break;
                case ReportColumnKindModel.Relative:
                    delta += c.Value + width - 1;
                    break;
                case ReportColumnKindModel.AnchorSeed:
                {
                    var anchor = locals.Anchors[c.AnchorId];
                    seeds.Add(Assign(anchor, Plus(basis(), delta + c.Value), "§2023:13.18.14.4 GR8 + §2023:13.18.38.4 GR12"));
                    (basis, delta) = (() => Read(anchor), width - 1);
                    break;
                }
                default:
                {
                    var anchor = locals.Anchors[c.AnchorId];
                    (basis, delta) = (() => Read(anchor), c.Value + width - 1);
                    break;
                }
            }
        return seeds;
    }

    /// <summary>ONE repetition's OCCURS … DEPENDING presence test as a boolean (ISO §2023:13.18.38.4 GR13 with
    /// §2023:13.18.63.4 GR22). GR13: the repetition count is data-name-1 when its value lies in integer-1 through
    /// (integer-2 − 1), and integer-2 otherwise ("the report group is processed as though the OCCURS clause had
    /// been written without the TO and DEPENDING phrases"), so repetition <c>Ordinal</c> appears exactly when it
    /// is below that count. The test is one term of the group's presence probe (<see cref="PresencePlan"/>), so
    /// data-name-1 is read once per presentation, at the point GR13 names — "just before the processing for the
    /// first LINE clause of the report group" — and every placement of the group sees that one value.</summary>
    private EmitExpr RepetitionTest(ReportRepetitionGuard g)
    {
        if (g.Spec.DependingItem is not { } dn || places.OccurrenceOf(dn, g.Spec.DependingOccurrence) is not { } place) return B.Constant(Bool, true);
        // The GR13 count through the ONE repetition-count reader (PlaceTree.ReportDependingCount), which a table(ALL) argument over a repeating sum counter reads too.
        return B.Binary(BinaryOp.Less, I(g.Ordinal), Tree.Places.ReportDependingCount(new AllCount.ReportDepending(place, g.Spec.Min, g.Spec.Max)));
    }

    /// <summary>Whether a condition gates <paramref name="entry"/>, so that it has a presence slot: ALL THREE suppressors §2023:13.18.63.4 GR22 names that
    /// can absent an entry: the §2023:13.18.41 PRESENT WHEN chain, the entry's GROUP INDICATE clause and the §2023:13.18.38.4 GR13 count of every
    /// enclosing repeating entry with a DEPENDING phrase. One slot of the group's presence snapshot (<see cref="PresencePlan"/>) for all keeps
    /// §2023:13.18.35.4 GR4c's "these clauses are taken into account in computing the trial sum" true of them at once: the placement
    /// and the page-fit test of a line read the one answer.</summary>
    private static bool Conditioned(IReportPresence entry) => entry.PresentWhen.Count > 0 || entry.IndicatedBy is not null || entry.RepetitionGuards.Count > 0;

    /// <summary>Declare the VARYING counters in scope at placement <paramref name="rep"/> (ISO §2023:13.18.64.4 GR3): "For the first occurrence, the value of
    /// arithmetic-expression-1 is moved to data-name-1 … For the second and subsequent occurrences, the value of arithmetic-expression-2 is added to data-name-1." Occurrence
    /// <c>n</c> (zero-based) of the DECLARING entry therefore holds FROM + n × BY — written as that CLOSED FORM, not as
    /// an accumulator, because an entry made repeating by an OCCURS clause (§2023:13.18.38 Format 3) is REPLAYED into one
    /// field per repetition and an accumulator local to a field could not span them. The two forms are equal, not
    /// approximately: GR3 adds arithmetic-expression-2 itself, and both operands are landed as integers ONCE
    /// (<see cref="VaryValue"/> — a noninteger value is GR5's EC-REPORT-VARYING).
    /// <para>The one case the closed form is NOT the recurrence is §2023:13.18.64.3 SR3's "may be referenced in
    /// arithmetic-expression-2 of the same VARYING clause": a BY that names a counter of its own entry adds a value that
    /// changes with each step. That entry's counters are then advanced <c>n</c> times, in clause order, each step adding
    /// BY evaluated against the counters as the previous step left them.</para>
    /// <para>⛔ THE COUNTER IS AN Int128. GR1: "an independent temporary integer data item that shall
    /// be large enough to contain the maximum expected value" — the expression's own range, which the numeric
    /// renderer widens to Int128 for any operator.</para>
    /// <para>Counters are declared one DECLARING ENTRY at a time, outermost first, because a counter's FROM and BY may
    /// name the counters of the entries above it (§2023:13.18.64.3 SR3). Each counter is a local of the tree, declared to the place builder
    /// (<see cref="PlaceTree.Declare"/>) after its FROM is built, so every later read of it (a SOURCE, a subscript, a later FROM or BY) is that local.</para>
    /// <para>⛔ A COUNTER WITHOUT A VALUE (<see cref="WithoutValue"/>). With <paramref name="valued"/>, each counter is evaluated in a window of its own, and one whose evaluation can
    /// be left gets an answer there, which is false where it has no value or a counter its expressions name has none; the reader asks the answers of the counters it names. Without
    /// it (a printable item, which is not placed when its VARYING clause has no value) nothing is caught here, and the condition leaves the placement.</para></summary>
    private List<EmitStmt> VaryingCounters(ReportModel r, IReadOnlyList<ReportVaryingUse> varyings, int rep, CounterValues? valued = null)
    {
        var b = B;
        var k = K;
        var statements = new List<EmitStmt>();
        Local Declare(ReportVaryingModel counter)
        {
            var local = b.NewLocal(LocalNames.Of(counter.Local), Wide);
            Tree.Places.Declare(counter.Local, local);
            return local;
        }
        // One evaluation of a counter: its steps and its value, and whether a condition in an argument can leave it. A counter it can leave gets its answer.
        (List<EmitStmt> Steps, EmitExpr Value, int Before) Evaluate(ReportVaryingModel counter, Func<List<EmitStmt>, EmitExpr> value)
        {
            int before = ecState.ArgumentEvaluations;
            var steps = new List<EmitStmt>();
            var result = value(steps);
            if (ecState.Active && ecState.ArgumentEvaluations > before) valued?.Answer(b, ctx.Names, counter);
            return (steps, result, before);
        }
        // The counter's local takes FROM's value (or the closed form's): in its declaration, or, where it can be without one, in a window that answers for it.
        void Establish(ReportVaryingModel counter, IEnumerable<ReportVaryingModel> named, (List<EmitStmt> Steps, EmitExpr Value, int Before) evaluated, string comment)
        {
            var asked = valued?.Of(named) ?? [];
            if (!asked.IsEmpty) valued!.Answer(b, ctx.Names, counter);
            if (valued?.Of([counter]) is not [var answer])
            {
                statements.AddRange(evaluated.Steps);
                statements.Add(b.Commented(b.LocalDecl(Declare(counter), evaluated.Value), comment));
                return;
            }
            var local = Declare(counter);
            statements.Add(b.LocalDecl(local, b.Default(Wide)));
            statements.AddRange(WhereValued(asked, WithoutValue(evaluated.Before,
                [.. evaluated.Steps, b.Commented(b.Do(b.Store(b.LocalAt(local), evaluated.Value)), comment)], CounterWithoutValue, Without(answer)), Without(answer)));
        }
        EmitStmt Without(Local answer) => b.Do(b.Store(b.LocalAt(answer), b.Constant(Bool, false)));
        foreach (var entryUses in varyings.GroupBy(u => u.Counter.Group))
        {
            var uses = entryUses.ToList();
            int n = uses[0].Ordinal + (uses[0].PerPlacement ? rep : 0);
            // A BY carrying operand-evaluation steps is stepped too: GR3b adds "the value of
            // arithmetic-expression-2" at each occurrence, and a function's value "is determined when the function is
            // referenced at runtime" (§2023:8.4.3.2.4 GR1), so the closed form's ONE evaluation of BY is not the recurrence.
            if (uses.Any(u => u.Counter.Recurrent || StepsOf(u.Counter.By) is not null))
            {
                foreach (var counter in uses.Select(u => u.Counter))
                    Establish(counter, counter.NamedBy(counter.FromWords), Evaluate(counter, steps =>
                    {
                        steps.AddRange(Steps(StepsOf(counter.From)));
                        return VaryValue(r, counter, counter.From, "FROM");
                    }), $"VARYING {counter.Name} FROM (§2023:13.18.64.4 GR3a)");
                if (n > 0)
                {
                    var vi = b.NewLocal("__vi", Int);
                    var advances = uses.Select(u => (u.Counter, By: Evaluate(u.Counter, steps =>
                    {
                        steps.AddRange(Steps(StepsOf(u.Counter.By)));
                        return VaryValue(r, u.Counter, u.Counter.By, "BY");
                    }))).ToList();
                    // A BY may name a counter of its own entry on either side of it in the clause, so the counters that can be without a value are all known before a step is written.
                    if (valued is not null)
                        while (advances.FirstOrDefault(a => valued.Of([a.Counter]).IsEmpty && !valued.Of(a.Counter.NamedBy(a.Counter.ByWords)).IsEmpty) is { Counter: { } dependent })
                            valued.Answer(b, ctx.Names, dependent);
                    var step = new List<EmitStmt>();
                    foreach (var (counter, by) in advances)
                    {
                        if (!Tree.Places.TryLocal(counter.Local, out var local)) throw new InvalidOperationException($"VARYING counter {counter.Name} is advanced before it is declared");
                        List<EmitStmt> advance = [.. by.Steps, b.Do(b.Store(b.LocalAt(local), k.Add(Read(local), by.Value)))];
                        step.AddRange(valued?.Of([counter]) is [var answer]
                            ? WhereValued(valued.Of(counter.NamedBy(counter.ByWords).Append(counter)), WithoutValue(by.Before, advance, CounterWithoutValue, Without(answer)), Without(answer))
                            : advance);
                    }
                    statements.Add(b.Commented(b.For([b.LocalDecl(vi, I(0))], b.Binary(BinaryOp.Less, Read(vi), I(n)), b.PostIncrement(vi), b.Block([.. step])),
                        $"occurrence {n + 1}: BY added per step (§2023:13.18.64.4 GR3b, §2023:13.18.64.3 SR3)"));
                }
                continue;
            }
            foreach (var counter in uses.Select(u => u.Counter))
                Establish(counter, n == 0 ? counter.NamedBy(counter.FromWords) : counter.NamedBy(counter.FromWords).Concat(counter.NamedBy(counter.ByWords)), Evaluate(counter, steps =>
                {
                    steps.AddRange(Steps(StepsOf(counter.From)));
                    var from = VaryValue(r, counter, counter.From, "FROM");
                    return n == 0 ? from : k.Add(from, k.Mul(I(n), VaryValue(r, counter, counter.By, "BY")));
                }), n == 0 ? $"VARYING {counter.Name}, occurrence 1 (§2023:13.18.64.4 GR3a)" : $"VARYING {counter.Name}, occurrence {n + 1} (§2023:13.18.64.4 GR3)");
        }
        if (valued is not null) statements.InsertRange(0, valued.Answers.Select(answer => b.LocalDecl(answer, b.Constant(Bool, true))));
        return statements;
    }

    /// <summary>⛔ WHICH VARYING COUNTERS HAVE A VALUE, for the readers of one declaration of them (<see cref="VaryingCounters"/>): an answer for each counter whose evaluation a
    /// condition in an argument can leave, true until it has. A counter with no answer always has a value.</summary>
    private sealed class CounterValues
    {
        private readonly Dictionary<ReportVaryingModel, Local> _answers = new(ReferenceEqualityComparer.Instance);
        private readonly List<Local> _order = [];

        /// <summary>The answers, in the order they were asked for.</summary>
        internal IReadOnlyList<Local> Answers => _order;

        /// <summary>Give <paramref name="counter"/> an answer, once.</summary>
        internal void Answer(EmitBuilder b, NameAllocator names, ReportVaryingModel counter)
        {
            if (_answers.ContainsKey(counter)) return;
            var answer = b.NewLocal(names.Next(NameStems.IntermediateEntry), Bool);
            _answers.Add(counter, answer);
            _order.Add(answer);
        }

        /// <summary>The answers of those of <paramref name="counters"/> that can be without a value.</summary>
        internal ImmutableArray<Local> Of(IEnumerable<ReportVaryingModel> counters) =>
            [.. counters.Distinct().Where(_answers.ContainsKey).Select(c => _answers[c])];
    }

    /// <summary><paramref name="evaluation"/> where every counter it names has a value (<paramref name="counters"/>, their answers), else <paramref name="otherwise"/>.</summary>
    private List<EmitStmt> WhereValued(ImmutableArray<Local> counters, List<EmitStmt> evaluation, params ImmutableArray<EmitStmt> otherwise)
    {
        if (counters.IsEmpty) return evaluation;
        var b = B;
        var test = counters.Length == 1 ? Read(counters[0]) : b.Chain(LogicalOp.AndAlso, [.. counters.Select(Read)]);
        return [b.If(test, b.Block([.. evaluation]), otherwise.IsEmpty ? null : b.Block(otherwise))];
    }

    /// <summary>A VARYING FROM/BY value as an <see cref="Int128"/> integer (ISO §2023:13.18.64.4 GR3a/GR3b; absent ⇒ 1). The value lands in its OWN lane — fixed point
    /// unscaled at its scale, binary64, or a standard-decimal intermediate — through <c>CobolReport.VaryingInteger</c>, which applies GR5: "If the
    /// evaluation of arithmetic-expression-1 or arithmetic-expression-2 produces a noninteger value and the VARYING
    /// clause was specified in a report description entry, the EC-REPORT-VARYING exception condition is set to
    /// exist". A scale-0 fixed-point value is an integer by construction and needs no test. The expression is evaluated
    /// under the presenting statement's EC-SIZE checking (<see cref="UnderPresentingChecking(Func{EmitExpr})"/>).</summary>
    private EmitExpr VaryValue(ReportModel r, ReportVaryingModel v, BoundExpr? e, string phrase) =>
        InnerOf(e) is not { } value ? K.W(I(1)) : UnderPresentingChecking(() => VaryInteger(r, v, value, phrase));

    /// <summary>One render of <see cref="VaryValue"/>'s integer.</summary>
    private EmitExpr VaryInteger(ReportModel r, ReportVaryingModel v, BoundExpr e, string phrase)
    {
        var b = B;
        NumX x = num.Render(e, ReceiverContext.None);
        var detail = b.Constant(Str, $"report {r.Name}: VARYING {v.Name} {phrase} evaluated to a noninteger value (ISO §2023:13.18.64.4 GR5)");
        if (x.Carrier is Binary64Carrier or SdidiCarrier)
            return x.Node.Type switch
            {
                PrimitiveType { Kind: Primitive.Double } => b.Call(RuntimeRefs.CobolReport.VaryingInteger_Double_String, null, x.Node, detail),
                PrimitiveType { Kind: Primitive.Single } => b.Call(RuntimeRefs.CobolReport.VaryingInteger_Double_String, null, b.Convert(x.Node, Dbl, ConversionKind.NumericWiden, isImplicit: true), detail),
                _ when EmitTypeText.Same(x.Node.Type, RuntimeRefs.Types.CobolDec) => b.Call(RuntimeRefs.CobolReport.VaryingInteger_CobolDec_String, null, x.Node, detail),
                _ => throw new InvalidOperationException($"report {r.Name}: VARYING {v.Name} {phrase} has a {EmitTypeText.Format(x.Node.Type)} value, no lane of CobolReport.VaryingInteger"),
            };
        var unscaled = NumericRenderer.AlignNode(x, x.Scale);   // the unsigned-wide lane lands in Int128 here
        return x.Scale == 0 && x.Carrier is not UnsignedWideCarrier
            ? K.W(unscaled)
            : b.Call(RuntimeRefs.CobolReport.VaryingInteger_Int128_Int32_String, null, K.W(unscaled), I(x.Scale), detail);
    }

    /// <summary>One evaluation of a PRESENT WHEN clause's condition-1 (ISO §2023:13.18.41.4 GR2), under the presenting statement's EC-SIZE checking
    /// (<see cref="UnderPresentingChecking(Func{EmitExpr})"/>).</summary>
    private EmitExpr PresentTest(BoundCondition condition) => UnderPresentingChecking(() => cond.Node(condition));

    /// <summary>⛔ A REPORT CLAUSE OPERAND'S STEPS RUN AT EACH EVALUATION. The binder drains each clause
    /// operand's operand-evaluation steps — a function activation, a §2023:15.4 subscript temporary store — into the operand
    /// itself (<c>ReportWriterBinder.BindReportGroupClauses</c>): a condition as a <see cref="BoundUdfEvaluated"/>, which
    /// is its own per-evaluation window; an expression as a <see cref="BoundUdfEvaluatedExpr"/> (<see cref="StepsOf"/> /
    /// <see cref="InnerOf"/>); a SOURCE operand and a CODE place beside the value. Every site that evaluates one places
    /// its steps immediately before, through the ONE statement emitter (<see cref="ConditionRenderer.Steps"/>).</summary>
    private ImmutableArray<EmitStmt> Steps(IReadOnlyList<BoundStatement>? steps) => steps is null ? [] : cond.Steps(steps);

    /// <summary>⛔ WHAT A REPORT DOES WITHOUT A VALUE ONE OF ITS CLAUSES ASKS FOR. An exception condition in an argument activates no function (§2023:8.4.3.2.4 GR6a), and "execution resumes
    /// at the next report item, line, or report group, whichever follows in logical order" (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5; §2014:14.9.15.3 GR8; §2002:14.8.15.3 GR8). The run
    /// time answers such a condition <c>DispatchResult.NoValue</c> wherever it arises, and the clause's evaluation, <paramref name="evaluation"/>, is left here and nowhere else:
    /// <list type="bullet">
    /// <item>a printable item's placement (SOURCE, its VARYING clause): the item is not placed (<see cref="FieldPlacements"/>);</item>
    /// <item>a PRESENT WHEN condition: the entry is absent, and the group's other conditions are evaluated (<see cref="PresenceProbe"/>);</item>
    /// <item>a VARYING counter that a PRESENT WHEN condition or a SUM addend may name: those that name it have no value, and the others have theirs
    /// (<see cref="VaryingCounters"/>, <see cref="WhereValued"/>);</item>
    /// <item>a SUM addend: it adds nothing, and the other addends are added (<see cref="Addend"/>);</item>
    /// <item>the CODE identifier: the value in force stays (<see cref="Code"/>), which <paramref name="otherwise"/> answers.</item>
    /// </list>
    /// An evaluation with no argument in it comes back as it is; <paramref name="evaluated"/> is <see cref="EcState.ArgumentEvaluations"/> before it was lowered.</summary>
    private List<EmitStmt> WithoutValue(int evaluated, List<EmitStmt> evaluation, string comment, params ImmutableArray<EmitStmt> otherwise)
    {
        if (!ecState.Active || ecState.ArgumentEvaluations == evaluated) return evaluation;
        var b = B;
        var signal = b.NewLocal(ctx.Names.Next(NameStems.ActivationResume), RuntimeRefs.Types.RaiseResumeSignal);
        var noValue = b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.RaiseResumeSignal.get_TargetPc, Read(signal)), I(DispatchResult.NoValue));
        return [b.Commented(b.Try(b.Block([.. evaluation]), [b.Catch(RuntimeRefs.Types.RaiseResumeSignal, signal, noValue, b.Block(otherwise))]), comment)];
    }

    /// <summary>The steps an expression carrier holds (<see cref="Steps"/>), or null.</summary>
    private static IReadOnlyList<BoundStatement>? StepsOf(BoundExpr? e) => (e as BoundUdfEvaluatedExpr)?.Activations;

    /// <summary>The value an expression carrier holds, without its steps (<see cref="Steps"/>).</summary>
    [return: System.Diagnostics.CodeAnalysis.NotNullIfNotNull(nameof(e))]
    private static BoundExpr? InnerOf(BoundExpr? e) => e is BoundUdfEvaluatedExpr u ? u.Inner : e;

    /// <summary>One printable item's image at REPETITION <paramref name="rep"/> — the
    /// operand §2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4 assign to that repetition, rendered by the rule its OWN clause
    /// carries.
    /// <para>⛔ TWO CLAUSES, TWO RULES, AND THEY ARE NOT THE SAME RULE. A SOURCE operand is "the
    /// sending operand of an implicit MOVE statement in which the data item referenced by identifier-1 is moved
    /// to the printable item" (§2023:13.18.53.4 GR1), so it goes through the orchestrator's ONE MOVE conversion
    /// (<c>ElementaryMoveConverter.Convert</c> — PIC-governed alignment and editing, JUSTIFIED honoured). A VALUE operand is an
    /// INITIALIZATION: §2023:13.18.63.4 GR21 imports GR7 ("aligned … except that initialization is not affected by a
    /// JUSTIFIED clause and no editing takes place") and GR8, and §2023:13.18.63.3 SR34 imports SR11 (an
    /// alphanumeric-edited or national-edited picture's editing characters "do not cause editing of the initial
    /// value"), so it goes through the ONE VALUE recipe the working-storage lane uses
    /// (<see cref="ValueInitializer.InitializerFrom"/>). Routing a VALUE through the MOVE applied all three
    /// excluded transforms and printed three different wrong answers.</para>
    /// <para>The synthetic print item is StoreAsImage for numerics, so both paths yield the printable CHARACTER
    /// image for every category (the display format / edit-mask / string-store renders).</para></summary>
    /// <param name="rep">The PLACEMENT index within this field (one per COLUMN operand). The entry-wide
    /// repetition ORDINAL — what §2023:13.18.63.4 GR23 counts when it assigns "successive operands to successive
    /// repeating printable items", and what §2023:13.18.38's replay makes span the OCCURS repetitions too — is
    /// <see cref="ReportFieldModel.RepetitionOrdinal"/> + this index.</param>
    /// <param name="before">The compose statements before the placement that reads the image: the SOURCE operand's steps and a PROHIBITED transfer's rule-7 keep
    /// (see <see cref="KeptOnProhibitedInexact"/>).</param>
    private EmitExpr FieldImage(ReportModel r, ReportFieldModel f, int rep, List<EmitStmt> before)
    {
        // The SOURCE operand's own steps (a function activation, a §2023:15.4 subscript store) run here, once
        // per placement, before the value is read: §2023:13.18.53.4 GR1/GR2's implicit MOVE / COMPUTE "is executed implicitly
        // whenever the associated item is printed", and the transfer below is rendered up to three times.
        before.AddRange(Steps(f.SourceAt(f.RepetitionOrdinal + rep).Steps));
        var (plain, rounding, compute) = TransferImage(r, f, rep, raiseOnSizeError: false);
        var image = UnderPresentingChecking(plain, () => TransferImage(r, f, rep, raiseOnSizeError: false).Image);
        // The RAISING final transfer exists only for an implicit COMPUTE (a MOVE cannot raise) in a compilation group that
        // uses exception checking at all (else no statement can set the flag: the zero-scaffolding gate). EC-SIZE-TRUNCATION
        // enabled implies the family enabled, so it is rendered with the checked kernels too.
        var raising = compute && ecState.Active
            ? RenderChecked(() => TransferImage(r, f, rep, raiseOnSizeError: true).Image)
            : null;
        if (rounding == CobolRounding.Prohibited) return KeptOnProhibitedInexact(f, image, raising, before);
        return raising is null ? image : B.Conditional(K.RuntimeTruncationChecking(), raising, image);
    }

    /// <summary>⛔ THE PRESENTING STATEMENT'S EC-SIZE CHECKING GOVERNS THE REPORT COMPOSE. §2023:7.3.25.4 GR6
    /// enables checking "for the procedure division statements and procedure division headers that follow in the
    /// compilation group", so a TURN written at the REPORT SECTION entry enables nothing there, and §2023:14.7.5 names GENERATE
    /// among the statements whose execution the size error condition "may occur as a result of": the implicit COMPUTE
    /// (§2023:13.18.53.4 GR2 — "executed implicitly whenever the associated item is printed"; §2023:13.18.54.4 GR4 for a SUM
    /// counter's ROUNDED face), the PRESENT WHEN conditions and the VARYING expressions run as part of the GENERATE or
    /// TERMINATE that presents the group, and THAT statement's state decides them. One compose serves every such
    /// statement, so the state arrives at run time (<c>ReportWriterEmitter.EmitPresenting</c> sets it) and the compose is rendered
    /// both ways: <paramref name="plain"/>, as no statement's checking, and <paramref name="render"/> again under
    /// <see cref="EcState.ComposeSizeChecking"/>, where every receiver-less numeric render takes the CHECKED kernels
    /// exactly as it does inside a statement with EC-SIZE checking (<c>NumericRenderer.CheckedFor</c>), so an
    /// intermediate past its range raises EC-SIZE-OVERFLOW (§2023:14.7.5 no-phrase rule 3) for the presenting statement's
    /// guard. Two equal renders (nothing arithmetic in them) emit once; a compilation group with no exception checking
    /// emits the plain render alone (<see cref="EcState.Active"/>).</summary>
    private EmitExpr UnderPresentingChecking(EmitExpr plain, Func<EmitExpr> render)
    {
        if (!ecState.Active) return plain;
        var chk = RenderChecked(render);
        return string.Equals(EmitTreeDump.Dump(chk), EmitTreeDump.Dump(plain), StringComparison.Ordinal)
            ? plain
            : B.Conditional(B.Binary(BinaryOp.NotEqual, K.RuntimeChecks(), K.Checks(SizeChecks.None)), chk, plain);
    }

    /// <inheritdoc cref="UnderPresentingChecking(EmitExpr, Func{EmitExpr})"/>
    private EmitExpr UnderPresentingChecking(Func<EmitExpr> render) => UnderPresentingChecking(render(), render);

    /// <summary><paramref name="render"/> under <see cref="EcState.ComposeSizeChecking"/> — the one writer of that
    /// scope, which its end restores (see <see cref="UnderPresentingChecking(EmitExpr, Func{EmitExpr})"/>).</summary>
    private T RenderChecked<T>(Func<T> render)
    {
        using (ecState.ComposeSizeChecking.Push(true))
            return render();
    }

    /// <summary>⛔ §2023:14.7.4.3 RULE 7 IN A PRINTABLE ITEM'S IMPLICIT COMPUTE. "If the
    /// PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the resultant
    /// identifier, the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and the
    /// content of the resultant identifier is unchanged": a SOURCE ... ROUNDED MODE IS PROHIBITED operand (§2023:13.18.53.4
    /// GR2) and a SUM counter printed with ROUNDED MODE IS PROHIBITED (§2023:13.18.54.4 GR4) are implicit COMPUTE
    /// statements whose resultant is the printable item, with no SIZE ERROR phrase. Every landing raises
    /// <c>CobolSizeError.ProhibitedInexact</c> before it stores, so while the presenting statement does not enable
    /// EC-SIZE-TRUNCATION the image is formed inside the ONE rule-7 keep
    /// (<see cref="SizeErrorScope.ProhibitedInexactKeep"/>) and the presentation continues (docs/CONFORMANCE.md
    /// DOC-A.1-70) — uncaught, the raise ended the run unit.
    /// The printable item's unchanged content is SPACES: a printable item is not storage, it is a horizontal division of
    /// a report line whose value "is determined solely by a SOURCE, SUM, or VALUE clause" (§2023:13.8.6.2.3), and each
    /// presentation composes the line afresh from a space-filled buffer (<c>CobolReport.NewLine</c>), so before the
    /// implicit COMPUTE its columns hold spaces — placed at the item's columns, so the horizontal
    /// counter and the column-overlap test see the item exactly as they would a stored one.
    /// <para>Under the presenting statement's EC-SIZE-TRUNCATION checking (<paramref name="raising"/>, see
    /// <see cref="FieldImage"/>) there is no keep: the condition is set to exist and §2023:14.6.13.1.3 processes it, so the
    /// raise leaves the compose for the statement's guard.</para></summary>
    private EmitExpr KeptOnProhibitedInexact(ReportFieldModel f, EmitExpr image, EmitExpr? raising, List<EmitStmt> before)
    {
        var b = B;
        var kept = b.NewLocal(ctx.Names.Next(NameStems.ReportImage), Str);
        before.Add(b.Commented(b.LocalDecl(kept, b.Constant(Str, new string(' ', f.PrintItem.DisplayTextWidth))), "the unchanged printable item (§2023:14.7.4.3 GR7)"));
        var keep = SizeErrorScope.ProhibitedInexactKeep(b, ctx.Names, [b.Do(b.Store(b.LocalAt(kept), image))]);
        before.Add(raising is null
            ? keep
            : b.Commented(b.If(K.RuntimeTruncationChecking(), b.Block(b.Do(b.Store(b.LocalAt(kept), raising))), b.Block(keep)),
                "the presenting statement's checking (kb/Work PB4031)"));
        return Read(kept);
    }

    /// <summary>The image of <see cref="FieldImage"/>, the ROUNDING MODE of its transfer (§2023:14.7.4) and whether
    /// the transfer is an implicit COMPUTE — the one transfer that has a RAISING form (<paramref name="raiseOnSizeError"/>,
    /// <c>ElementaryMoveConverter.Convert</c>'s; a MOVE and a VALUE ignore it).</summary>
    private (EmitExpr Image, CobolRounding Rounding, bool Compute) TransferImage(ReportModel r, ReportFieldModel f, int rep, bool raiseOnSizeError)
    {
        var b = B;
        BoundOperand source;
        // The transfer's ROUNDING MODE (§2023:14.7.4). Only a report value clause's own ROUNDED phrase sets it:
        // §2023:13.18.53.4 GR2 for a SOURCE operand and §2023:13.18.54.4 GR4 for a SUM counter's printable face. With no
        // phrase the transfer is §2023:13.18.53.4 GR1's MOVE / GR4's MOVE, which truncates.
        var rounding = CobolRounding.Truncation;
        switch (f.SourceAt(f.RepetitionOrdinal + rep))
        {
            case FieldValueSource v:
                // §2023:13.18.63 — an initialization, NOT the §2023:13.18.53.4 GR1 implicit MOVE (see the remarks above).
                return (Data.ValueOf(f.PrintItem, v.Raw), rounding, false);
            case FieldReferenceSource { Value: { } operand }:
                // SOURCE identifier-1 (§2023:13.18.53.4 GR1's implicit MOVE sender), bound by the ONE operand binder: a
                // storage item with its subscripts and reference modification, a LINE-COUNTER / PAGE-COUNTER (§2023:8.4.3.15
                // SR1 — composed at presentation time, AFTER the §2023:13.18.35.4 GR6 counter update, so a PH line's
                // LINE-COUNTER prints the PH's own line number), a sum counter or a VARYING counter. One conversion.
                source = operand;
                break;
            case FieldReferenceSource bad:
                return (K.Loud(Str, $"report {r.Name}: SOURCE '{bad.Written}' was rejected at bind (ISO §2023:13.18.53.3 SR4)"), rounding, false);
            case FieldSumSource s:
                // The SUM counter is the printable entry's source item (§2023:13.18.54.4 GR4 — "the content of the
                // sum counter is moved, according to the general rules of the MOVE statement, to the printable
                // item"), reached through the ONE sum-counter place the procedure division also reads and writes:
                // one identity, one accessor, one conversion. The counter is indexed by its
                // ENTRY ORDINAL (GR1) — `First(Id == name)` would pick whichever entry spelled its data-name
                // first.
                var sum = r.Sums[s.CounterId];
                // §2023:13.18.54.4 GR4 — with the clause's ROUNDED phrase "the content of the sum counter is computed
                // according to the general rules for the COMPUTE statement with the ROUNDED phrase".
                var counter = new BoundFieldOperand(new ReportSumCounterPlace(r.CsIndex, s.CounterId, sum.Family.Register));
                // Only the ROUNDED face is a COMPUTE; without the phrase GR4's transfer is a MOVE, which cannot raise.
                bool sumCompute = sum.Rounding != CobolRounding.Truncation;
                var moved = converter.Convert(counter, f.PrintItem, rounding: sum.Rounding, raiseOnSizeError: raiseOnSizeError && sumCompute);
                // ⛔ …but only while the counter's SIZE ERROR INDICATOR is unset (GR4: "If the associated size error
                // indicator is set, an EC-REPORT-SUM-SIZE exception condition is set to exist and the printable item
                // is filled with spaces"). The engine answers the indicator and raises the
                // condition; the fill is unconditional, so it is decided here and not by the raise.
                return (b.Conditional(b.Call(RuntimeRefs.CobolReport.SumPresentable, Engine(r), I(s.CounterId)), moved,
                    b.Constant(Str, new string(' ', f.PrintItem.DisplayTextWidth))), sum.Rounding, sumCompute);
            case FieldComputeSource { Value: { } expr } cs:
                // §2023:13.18.53.4 GR2 — "Arithmetic-expression-1 specifies the operand of an implicit COMPUTE
                // statement that is executed implicitly whenever the associated item is printed. If the ROUNDED
                // phrase is specified, the implicit COMPUTE statement has the corresponding ROUNDED phrase."
                // The COMPUTE's receiving operand is the printable item, so the transfer IS the one conversion
                // every other operand takes — with the clause's rounding mode.
                return (converter.Convert(new BoundComputedOperand(expr), f.PrintItem, rounding: cs.Rounding, raiseOnSizeError: raiseOnSizeError,
                    unroundedCompute: !cs.HasRoundedPhrase), cs.Rounding, true);
            case FieldComputeSource bad:
                return (K.Loud(Str, $"report {r.Name}: SOURCE '{bad.Written}' was rejected at bind (ISO §2023:13.18.53.3 SR4)"), rounding, false);
            default:
                return (K.Loud(Str, $"report {r.Name}: SOURCE operand not resolvable to storage (ISO §2023:13.18.53.3 SR4)"), rounding, false);
        }
        // §1985:VI.6.19.4 GR5 / §2023:14.9.25.4 GR4: a GROUP sender's implicit MOVE converts nothing.
        return (MoveClassifier.IsGroupSender(source)
            ? converter.GroupSenderImage(source, f.PrintItem)
            : converter.Convert(source, f.PrintItem, rounding: rounding), rounding, false);
    }

    // ⛔ A format-4 VALUE operand's raw text is never recognized into a BoundOperand (a quoted literal, an ALL
    // literal, a figurative, else a numeric literal) to push it through
    // `converter.Convert`, i.e. through §2023:13.18.53.4 GR1's implicit MOVE: §2023:13.18.63.4 GR21/GR7/GR8 and
    // §2023:13.18.63.3 SR34/SR11 say a VALUE is an INITIALIZATION and exclude exactly the transforms a MOVE applies,
    // so a raw-text→BoundOperand recognition chain would be a SECOND, DIVERGENT copy of the decode
    // `ValueInitializer` already owns (its figurative/ALL/edited arms, the CCVS alphanumeric-on-numeric
    // leniency, the LOCALE compose). `FieldImage` calls that one recipe.
}
