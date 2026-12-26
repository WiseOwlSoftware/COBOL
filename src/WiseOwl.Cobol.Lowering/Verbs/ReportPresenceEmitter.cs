// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>THE PRESENCE OF A REPORT GROUP'S ENTRIES (ISO §2023:13.18.41 PRESENT WHEN, §2023:13.18.28 GROUP INDICATE, §2023:13.18.38.4 GR13 OCCURS … DEPENDING): the slots of the group's
/// conditioned entries (<see cref="PlanOf"/>) and the probe that answers them once per presentation (<see cref="PresenceProbe"/>). A line's compose method, a group's construction
/// and a SUM counter's registration read the same plan.</summary>
internal sealed class ReportPresenceEmitter(EmitContext ctx, PlaceTable places, ConditionRenderer cond, EcState ecState, ReportClauseEmitter clauses, ReportVaryingEmitter varying) : ReportEmitter(ctx)
{
    public static readonly ArrayType Flags = new(Bool);

    private const string EntryWithoutValue = "no function was activated, so the condition has no value: the entry is absent (§2023:14.9.16.4 GR8)";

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
    internal sealed class PresencePlan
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
    public PresencePlan PlanOf(ReportModel r, ReportGroupModel group)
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
    /// <remarks>An entry whose condition has no value is absent (<see cref="ReportClauseEmitter.WithoutValue"/>): what follows the entry in logical order is what the GENERATE goes on with, and the conditions of
    /// the other entries are evaluated.</remarks>
    public MethodDecl? PresenceProbe(ReportModel r, ReportGroupModel group, int gi)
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
                        if (canBeLeft) body.AddRange(clauses.WithoutValue(before, [b.Do(b.Store(b.LocalAt(answer), test))], EntryWithoutValue));
                    }
                    else
                    {
                        // The clause names a VARYING counter: evaluate it with the counters at the occurrence the entry stands in, the same compose-locals a placement
                        // declares (VaryingCounters, §2023:13.18.64.3 SR2), in a block of its own.
                        body.Add(b.LocalDecl(answer, b.Constant(Bool, false)));
                        var valued = new ReportVaryingEmitter.CounterValues();
                        var at = varying.VaryingCounters(r, entry.PresentCounters, rep, valued);
                        before = ecState.ArgumentEvaluations;
                        at.AddRange(varying.WhereValued(valued.Of(named.Select(u => u.Counter)),
                            clauses.WithoutValue(before, [b.Do(b.Store(b.LocalAt(answer), PresentTest(condition)))], EntryWithoutValue)));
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
    public static int PresenceSlotCount(ReportFieldModel f) =>
        f.PresentCounters.Any(u => u.PerPlacement) ? f.Columns.Count : 1;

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

    /// <summary>One evaluation of a PRESENT WHEN clause's condition-1 (ISO §2023:13.18.41.4 GR2), under the presenting statement's EC-SIZE checking
    /// (<see cref="ReportClauseEmitter.UnderPresentingChecking(Func{EmitExpr})"/>).</summary>
    private EmitExpr PresentTest(BoundCondition condition) => clauses.UnderPresentingChecking(() => cond.Node(condition));
}
