// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The Report Writer half of the Roslyn backend (ISO/IEC 1989:2023 §2023:13.14–§2023:13.18 / §2023:14.9.16/.21/.46;
/// REPORT_WRITER_DESIGN §4; P7 Step 9f — a real collaborator over the per-unit
/// <see cref="EmitContext"/>): per report an engine instance field (<c>__RPT_n</c>, a <c>CobolReport</c>),
/// constructed in <c>__Activate</c> alongside the file registration; per report LINE one generated COMPOSE
/// method invoked by the engine at presentation time. Every printable item renders through the orchestrator's
/// ONE MOVE conversion (<c>ConvertSource</c>) — which IS §2023:13.18.53.4 GR1's "SOURCE specifies the sending operand
/// of an implicit MOVE statement to the printable item" (PIC-governed alignment/editing; the legacy's byte-copy
/// content bugs cannot recur by construction). No byte plans, no registration kinds — the typed-native singular
/// pattern.
/// </summary>
internal sealed class ReportWriterEmitter(
    EmitContext ctx, NumericRenderer num, PlaceTable places, MoveEmitter move, ConditionRenderer cond,
    DispatchState dispatch, EcState ecState, EcEmitter ec)
{
    /// <summary>The DATA DIVISION emitter of THIS unit, built once on first use — the report lane reaches it for
    /// exactly one thing: <see cref="DataEmitter.ValueImageOf"/>, the ONE §2023:13.18.63 VALUE recipe a format-4
    /// operand is initialized by (kb/Work PB506). Lazy and cached because a compose method asks once per
    /// printable item per repetition, and a DataEmitter builds a PhysicalModel and its slicer/codec collaborators.</summary>
    private DataEmitter? _data;
    private DataEmitter Data => _data ??= new DataEmitter(ctx);

    /// <summary>Emit the per-report class members: the engine field, the NumProfile statics of the numeric
    /// printable items (synthetic items live outside the storage forest, so <c>RecordStructEmitter.ProfiledItems</c>
    /// never sees them), and the per-line compose methods.</summary>
    public void EmitReportMembers(CodeWriter w)
    {
        var reports = ctx.Data.Reports.Declared;
        if (reports.Count == 0) return;
        w.Line();
        foreach (var r in reports)
            w.Line($"private CobolReport __RPT_{r.CsIndex} = null!;   // RD {r.Name} (ISO §2023:13.14) — constructed in __Activate");
        // The NumProfile of each SUM counter's implicitly-defined register (ISO §2023:13.18.54.4 GR1 — "a conceptual
        // data item that behaves as a data item of the category numeric"). Like a printable item, the register
        // lives OUTSIDE the storage forest, so RecordStructEmitter.ProfiledItems never sees it — and unlike a printable
        // item it is a RECEIVER too (GR12), so the store needs its profile emitted here (kb/Work PB840).
        // ONE profile per SUM ENTRY: a repeating entry's occurrences share the one register (kb/Work PB1271).
        foreach (var r in reports)
            foreach (var family in r.SumFamilies)
                if (family.Register.Pic is { } rpic)
                    w.Line($"private static readonly NumProfile {family.Register.ProfileName} = {EmitHole.Text(NumProfileTree.Of(rpic, ctx.SignEncoding))};"
                        + $"   // {r.Name} sum counter {family.BaseId}{(family.Count > 1 ? $"..{family.BaseId + family.Count - 1}" : "")}"
                        + $"{(family.Name is null ? "" : $" '{family.Name}'")} (ISO §2023:13.18.54.4 GR1)");
        // The NumProfile of each report's PAGE-COUNTER register (ISO §2023:8.4.3.15.4 GR1 — a temporary unsigned
        // integer data item maintained per report). Same reason as the sum counter above: the register lives
        // outside the storage forest and §2023:8.4.3.15.3 SR1 makes it a RECEIVER, so its store needs a profile
        // (kb/Work PB429).
        foreach (var r in reports)
            if (r.PageCounterRegister.Pic is { } ppic)
                w.Line($"private static readonly NumProfile {r.PageCounterRegister.ProfileName} = {EmitHole.Text(NumProfileTree.Of(ppic, ctx.SignEncoding))};"
                    + $"   // {r.Name} PAGE-COUNTER (ISO §2023:8.4.3.15.4 GR1)");
        foreach (var r in reports)
            foreach (var (group, gi) in r.Groups.Select((g, i) => (g, i)))
            {
                EmitPresenceProbe(r, group, gi, w);
                foreach (var (line, li) in group.Lines.Select((l, i) => (l, i)))
                {
                    // Profiles first (declaration order is irrelevant for statics, but keep them adjacent).
                    foreach (var f in line.Fields)
                        if (f.PrintItem.Pic is { Category: PicCategory.Numeric, IsFloat: false } pic)
                            w.Line($"private static readonly NumProfile {f.PrintItem.ProfileName} = {EmitHole.Text(NumProfileTree.Of(pic, ctx.SignEncoding))};");
                    EmitCompose(r, group, gi, line, li, w);
                }
            }
    }

    /// <summary>⛔ ONE PRESENCE SNAPSHOT PER GROUP PRESENTATION (kb/Work PB1272) — the slots of one report group's
    /// conditioned entries, in a fixed order: each conditioned LINE (its PRESENT WHEN chain AND its enclosing
    /// OCCURS … DEPENDING counts, <see cref="LinePresent"/>), each conditioned printable item (its field-local
    /// chain AND its repetition guards), each conditioned SUM entry the group prints (its FULL chain). ISO
    /// §2023:13.18.41.4 GR2 evaluates every condition-1 of the group "before the processing of any LINE clauses for the
    /// report group" and §2023:13.18.38.4 GR13 evaluates data-name-1 "just before the processing for the first LINE
    /// clause", so the engine runs the probe ONCE, before the page-fit test, and the placement, the compose and the
    /// sum reset all read its answers. The compose used to evaluate an item's chain itself — after the page advance
    /// the group's own fit test had caused — and the engine re-ran a SUM entry's chain at the end of the group.
    /// A GROUP INDICATE condition is NOT a slot: §2023:13.18.28.4 GR1 makes it the engine's own state, which this
    /// group's page advance legitimately re-arms (kb/Work PB1244).</summary>
    private sealed class PresencePlan
    {
        /// <summary>One slot: the C# boolean, and the VARYING counters its PRESENT WHEN chain names, declared at occurrence
        /// <paramref name="Rep"/> of the placements before the boolean is read (§2023:13.18.64.3 SR2; kb/Work PB5624).</summary>
        public readonly record struct Test(string Expr, IReadOnlyList<ReportVaryingUse> Counters, int Rep);

        public List<Test> Tests { get; } = [];

        /// <summary>Append a slot, returning its number.</summary>
        public int Add(string expr, IReadOnlyList<ReportVaryingUse> counters, int rep = 0)
        {
            Tests.Add(new Test(expr, counters, rep));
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
            if (LinePresent(l) is { } lp) plan.Lines[l] = plan.Add(lp, l.PresentCounters);
            foreach (var f in l.Fields)
                if (f.PresentWhen.Count > 0 || f.RepetitionGuards.Count > 0)
                {
                    // A chain naming a counter of the field's OWN entry reads a different occurrence at each placement of
                    // a multiple COLUMN clause (GR3), so each placement has its own slot, consecutive from Fields[f].
                    string test = string.Join(" && ", [.. f.PresentWhen.Count > 0 ? [PresentExpr(f.PresentWhen)] : (string[])[],
                                                        .. f.RepetitionGuards.Select(RepetitionTest)]);
                    for (int rep = 0; rep < PresenceSlotCount(f); rep++)
                    {
                        int slot = plan.Add(test, f.PresentCounters, rep);
                        if (rep == 0) plan.Fields[f] = slot;
                    }
                }
        }
        // A SUM counter's presence is BOTH halves of §2023:13.18.54.4 GR10 — its PRESENT WHEN chain and its occurrence's
        // OCCURS … DEPENDING tests (kb/Work PB1271): an absent occurrence's counter is neither printed nor reset.
        foreach (var s in r.Sums)
            if (ReferenceEquals(s.PrintedIn, group) && (s.PresentWhen.Count > 0 || s.RepetitionGuards.Count > 0))
            {
                List<string> terms = [.. s.PresentWhen.Count > 0 ? [PresentExpr(s.PresentWhen)] : (string[])[],
                                      .. s.RepetitionGuards.Select(RepetitionTest)];
                plan.Sums[s] = plan.Add(string.Join(" && ", terms), s.PresentCounters);
            }
        // A SOURCE / VALUE entry's occurrence is absent exactly when its full chain or its OCCURS … DEPENDING count says
        // so (§2023:13.18.54.4 GR11) — the SUM entry's twin above, and read in the same snapshot, by the rolled addition.
        foreach (var o in r.ItemOccurrences)
            if (o.Sum is null && ReferenceEquals(o.Family.Group, group)
                && (o.PresentWhen.Count > 0 || o.RepetitionGuards.Count > 0))
            {
                List<string> terms = [.. o.PresentWhen.Count > 0 ? [PresentExpr(o.PresentWhen)] : (string[])[],
                                      .. o.RepetitionGuards.Select(RepetitionTest)];
                plan.Items[o] = plan.Add(string.Join(" && ", terms), o.PresentCounters,
                    o.Family.Columns > 1 ? o.Coordinates[^1] : 0);
            }
        _plans[group] = plan;
        return plan;
    }

    /// <summary>The per-group presence probe the engine runs once per presentation (see <see cref="PresencePlan"/>);
    /// nothing for a group with no conditioned entry.</summary>
    private void EmitPresenceProbe(ReportModel r, ReportGroupModel group, int gi, CodeWriter w)
    {
        var plan = PlanOf(r, group);
        if (plan.Tests.Count == 0) return;
        using (w.Block($"private void __RPT_P_{r.CsIndex}_{gi}(bool[] __p)   // {r.Name} {group.Kind} presence (ISO §2023:13.18.41.4 GR2 / §2023:13.18.38.4 GR13)"))
            for (int k = 0; k < plan.Tests.Count; k++)
            {
                var (expr, counters, rep) = plan.Tests[k];
                if (counters.Count == 0) { w.Line($"__p[{k}] = {expr};"); continue; }
                // The chain names a VARYING counter: evaluate it at the occurrence the slot stands for, with the same
                // compose-locals a placement declares (EmitVaryingCounters), in a block of its own.
                using (w.Block($"// presence slot {k}: VARYING counters at occurrence {rep + 1} (§2023:13.18.64.3 SR2)"))
                {
                    EmitVaryingCounters(r, counters, rep, w);
                    w.Line($"__p[{k}] = {expr};");
                }
            }
    }

    /// <summary>How many presence slots a printable item takes: one per placement when its PRESENT WHEN chain names a counter
    /// its own entry repeats through a multiple COLUMN clause (<see cref="ReportVaryingUse.PerPlacement"/>), else one.</summary>
    private static int PresenceSlotCount(ReportFieldModel f) =>
        f.PresentCounters.Any(u => u.PerPlacement) ? f.Columns.Count : 1;

    /// <summary>Emit one report line's compose method: a space-filled buffer of the report's line width, each
    /// printable item placed at its COLUMN (§2023:13.18.14) with the value the §2023:13.18.53.4 GR1/GR3 implicit MOVE
    /// produces — evaluated when the ENGINE invokes the method, i.e. at presentation time, after LINE-COUNTER
    /// was set to this line's number (§2023:13.18.35.4 GR6). A field-local PRESENT WHEN chain guards its placements
    /// (§2023:13.18.41.4 GR2b — an absent item places nothing and never advances the horizontal counter, GR3f);
    /// a multiple COLUMN entry places once per operand (§2023:13.18.14.4 GR12) with its VARYING counters stepped
    /// per repetition (§2023:13.18.64.4 GR3); a relative (PLUS) operand places against the line's horizontal
    /// counter (§2023:13.18.14.4 GR7/GR8/GR9).</summary>
    private void EmitCompose(ReportModel r, ReportGroupModel group, int gi, ReportLineModel line, int li, CodeWriter w)
    {
        using (w.Block($"private string __RPT_C_{r.CsIndex}_{gi}_{li}()   // {r.Name} {group.Kind} line {li + 1}"))
        {
            w.Line($"var __ln = {RuntimeApi.ReportNewLine(r.CsIndex)};");
            // The horizontal counter (§2023:13.18.14.4 GR7 — the rightmost occupied column, 0 at line start) exists
            // only when some operand is relative; every placed item then updates it (GR9).
            bool needsHc = line.Fields.Any(f => f.Columns.Any(c => c.Relative));
            if (needsHc) w.Line("int __hc = 0;   // the §2023:13.18.14.4 GR7 horizontal counter");
            // The step anchors of this line's repeating entries (§2023:13.18.38.4 GR12): each holds the base column of
            // ONE printable placement, written by its first repetition and read (never rewritten) by the rest, so
            // the displacement Σ ordinal × integer-3 lands on the column the item occupies in repetition 0.
            foreach (var a in line.Fields.SelectMany(f => f.Columns)
                         .Where(c => c.Kind == ReportColumnKindModel.AnchorSeed)
                         .Select(c => c.AnchorId).Distinct().Order())
                w.Line($"int __ra{a} = 0;   // §2023:13.18.38.4 GR12 — a repeating entry's step anchor");
            foreach (var f in line.Fields)
                EmitFieldPlacements(r, gi, PresencePlan.SlotOf(PlanOf(r, group).Fields, f), f, needsHc, w);
            w.Line("return __ln.ToString();");
        }
    }

    /// <summary>Emit one printable entry's placements into the compose body (see <see cref="EmitCompose"/>).
    /// The COBOL-85 shape — one absolute operand, unconditional, no VARYING, in an all-absolute line — keeps
    /// its exact single-statement emission (the characterization-pinned text).</summary>
    /// <param name="gi">The group's index in its report — the engine's <c>ReportGroup.Index</c>.</param>
    /// <param name="presentSlot">The item's slot in the group's presence snapshot (<see cref="PresencePlan"/>),
    /// −1 when it carries neither a PRESENT WHEN chain nor a repetition guard.</param>
    private void EmitFieldPlacements(ReportModel r, int gi, int presentSlot, ReportFieldModel f, bool needsHc, CodeWriter w)
    {
        if (!needsHc && f.Columns.Count == 1 && presentSlot < 0 && !f.GroupIndicate && f.Varyings.Count == 0)
        {
            string single = FieldImage(r, f, 0, w);
            w.Line($"{RuntimeApi.ReportPlace(r.CsIndex, "__ln", f.Columns[0].AbsoluteLeftmost(f.PrintItem.DisplayTextWidth), single)};");
            return;
        }
        // The placement's presence — ALL THREE suppressors §2023:13.18.63.4 GR22 names ("a GROUP INDICATE, PRESENT
        // WHEN, or OCCURS clause with the DEPENDING phrase may suppress the appearance of the item"), in one test:
        // the PRESENT WHEN chain (§2023:13.18.41.4 GR2b) and every enclosing repeating entry's OCCURS … DEPENDING test
        // (§2023:13.18.38.4 GR13) as the group's presence SNAPSHOT recorded them before any LINE clause was processed
        // (kb/Work PB1272); and the GROUP INDICATE condition, which §2023:13.18.28.4 GR1 makes "the same effect as a
        // PRESENT WHEN clause" whose condition the engine owns (GroupIndicatePresent, per detail group — kb/Work
        // PB1244). An absent item places nothing and never advances the horizontal counter, so an indicated item
        // with a relative COLUMN operand needs nothing of its own.
        // A chain naming the counter of the entry's own multiple COLUMN clause has one slot per placement (PresenceSlotCount),
        // read inside the placement loop; every other chain has the one slot, read once for all placements.
        bool slotPerPlacement = presentSlot >= 0 && PresenceSlotCount(f) > 1;
        string[] tests = [.. presentSlot >= 0 && !slotPerPlacement ? [RuntimeApi.ReportIsPresent(r.CsIndex, gi, presentSlot)] : (string[])[],
                          .. f.GroupIndicate ? [$"__RPT_{r.CsIndex}.GroupIndicatePresent"] : (string[])[]];
        // An absent repetition 0 of a STEPped entry still fixes the step anchors: §2023:13.18.38.4 GR12b measures every later
        // repetition from the column the items occupy in the preceding repetition, and a WHOLLY absent field occupies none, so its
        // layout is the one its entry takes when present (kb/Work PB6178): EVERY operand's hoisted seed is written OUTSIDE every
        // presence test — the field's and each placement's — at the column the operands before it would leave the horizontal
        // counter on. The hoist serves a wholly absent field and an absent operand 0; a LATER operand (repetition > 0) of a
        // PRESENT field has its anchor rewritten from the live counter INSIDE the field guard (below, kb/Work PB6146).
        EmitAnchorSeeds(f, w);
        using IDisposable? guard = tests.Length > 0
            ? w.Block($"if ({string.Join(" && ", tests)})   // presence (§2023:13.18.41.4 GR2b / §2023:13.18.28.4 GR1 / §2023:13.18.38.4 GR13)")
            : null;
        for (int rep = 0; rep < f.Columns.Count; rep++)
        {
            // VARYING counters (§2023:13.18.64.4 GR3/GR4): each placement runs in its OWN block that declares every counter in
            // scope at the value its declaring entry's occurrence gives it, so a SOURCE, a subscript or a FROM/BY
            // expression names a counter by its one compose-local variable whichever placement of whichever field reads it.
            // A present operand's anchor is the column GR8 gives it NOW: an absent earlier operand never advanced the horizontal
            // counter (§2023:13.18.41.4 GR2b), so the hoisted seed — which assumes every earlier operand present — would put
            // this operand at a column no GR8 computation reaches (kb/Work PB6146). Operand 0 reads the same counter the hoisted
            // seed does, so only a later operand needs the rewrite.
            if (rep > 0 && f.Columns[rep].Kind == ReportColumnKindModel.AnchorSeed)
                w.Line($"__ra{f.Columns[rep].AnchorId} = __hc + {f.Columns[rep].Value};   // §2023:13.18.14.4 GR8 — the live counter, an absent earlier operand left it in place");
            using IDisposable? occurrence = f.Varyings.Count > 0
                ? w.Block($"// VARYING counters at placement {rep + 1} (§2023:13.18.64.4 GR3)") : null;
            EmitVaryingCounters(r, f.Varyings, rep, w);
            using IDisposable? placementPresent = slotPerPlacement
                ? w.Block($"if ({RuntimeApi.ReportIsPresent(r.CsIndex, gi, presentSlot + rep)})   // presence at placement {rep + 1} (§2023:13.18.41.4 GR2b)")
                : null;
            var spec = f.Columns[rep];
            // The operand this repetition takes (§2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4 — the ONE cycling reader is
            // ReportFieldModel.SourceAt). The index is the repetition ORDINAL, so a PRESENT WHEN that suppresses
            // the item does not shift the assignment (GR23's last sentence).
            string image = FieldImage(r, f, rep, w);
            switch (spec.Kind)
            {
                case ReportColumnKindModel.Absolute:
                    // GR6 b)-d): LEFT, RIGHT or CENTER fixes the leftmost column from integer-1 and the printable-size
                    // (ReportColumnSpec.AbsoluteLeftmost — the ONE computation the bind-time width walk uses too).
                    w.Line($"{RuntimeApi.ReportPlace(r.CsIndex, "__ln", spec.AbsoluteLeftmost(f.PrintItem.DisplayTextWidth), image)};");
                    if (needsHc) w.Line($"__hc = {spec.AbsoluteRightmost(f.PrintItem.DisplayTextWidth)};   // §2023:13.18.14.4 GR9");
                    break;
                case ReportColumnKindModel.Relative:
                    w.Line($"__hc += {spec.Value};   // §2023:13.18.14.4 GR8 — leftmost = horizontal counter + integer-2");
                    w.Line($"{RuntimeApi.ReportPlace(r.CsIndex, "__ln", "__hc", image)};");
                    w.Line($"__hc += {f.PrintItem.DisplayTextWidth - 1};   // §2023:13.18.14.4 GR9");
                    break;
                case ReportColumnKindModel.AnchorSeed:
                    // Repetition 0 of a STEP'd repeating entry whose COLUMN operand is relative: place as GR8
                    // says AND remember the column, because §2023:13.18.38.4 GR12 measures the later repetitions from
                    // the column this one occupies, not from the horizontal counter (which holds its RIGHTMOST); the
                    // anchor is the one written for this operand — repetition 0's hoisted seed (EmitAnchorSeeds), or, for a later
                    // operand, the live-counter rewrite at the top of this iteration.
                    w.Line($"{RuntimeApi.ReportPlace(r.CsIndex, "__ln", $"__ra{spec.AnchorId}", image)};");
                    w.Line($"__hc = __ra{spec.AnchorId} + {f.PrintItem.DisplayTextWidth - 1};   // §2023:13.18.14.4 GR9");
                    break;
                default:
                    w.Line($"{RuntimeApi.ReportPlace(r.CsIndex, "__ln", $"__ra{spec.AnchorId} + {spec.Value}", image)};"
                        + $"   // §2023:13.18.38.4 GR12 — {spec.Value} columns right of repetition 0");
                    if (needsHc)
                        w.Line($"__hc = __ra{spec.AnchorId} + {spec.Value + f.PrintItem.DisplayTextWidth - 1};   // §2023:13.18.14.4 GR9");
                    break;
            }
        }
    }

    /// <summary>Write the step anchor of every operand of <paramref name="f"/>'s multiple COLUMN clause that is the seed of one
    /// (<see cref="ReportColumnKindModel.AnchorSeed"/>), before any presence test (§2023:13.18.38.4 GR12: "the column repetition 0
    /// would occupy"). Each seed is the column its operand takes when every operand before it is present (§2023:13.18.14.4
    /// GR8/GR9), tracked as a base expression plus a constant: the column the operand would occupy for a later repetition when its whole
    /// field is absent. A field that IS present rewrites each later operand's anchor from the live counter just before the placement
    /// (<see cref="EmitFieldPlacements"/>), because an absent earlier operand never advanced it (§2023:13.18.41.4 GR2b; kb/Work PB6146).</summary>
    private static void EmitAnchorSeeds(ReportFieldModel f, CodeWriter w)
    {
        if (!f.Columns.Any(c => c.Kind == ReportColumnKindModel.AnchorSeed)) return;
        string basis = "__hc";
        int delta = 0;
        int width = f.PrintItem.DisplayTextWidth;
        foreach (var c in f.Columns)
            switch (c.Kind)
            {
                case ReportColumnKindModel.Absolute:
                    (basis, delta) = ("0", c.AbsoluteRightmost(width));
                    break;
                case ReportColumnKindModel.Relative:
                    delta += c.Value + width - 1;
                    break;
                case ReportColumnKindModel.AnchorSeed:
                    w.Line($"__ra{c.AnchorId} = {basis} + {delta + c.Value};   // §2023:13.18.14.4 GR8 + §2023:13.18.38.4 GR12");
                    (basis, delta) = ($"__ra{c.AnchorId}", width - 1);
                    break;
                default:
                    (basis, delta) = ($"__ra{c.AnchorId}", c.Value + width - 1);
                    break;
            }
    }

    /// <summary>ONE repetition's OCCURS … DEPENDING presence test as a C# boolean (ISO §2023:13.18.38.4 GR13 with
    /// §2023:13.18.63.4 GR22). GR13: the repetition count is data-name-1 when its value lies in integer-1 through
    /// (integer-2 − 1), and integer-2 otherwise ("the report group is processed as though the OCCURS clause had
    /// been written without the TO and DEPENDING phrases"), so repetition <c>Ordinal</c> appears exactly when it
    /// is below that count. The test is one term of the group's presence probe (<see cref="PresencePlan"/>), so
    /// data-name-1 is read once per presentation, at the point GR13 names — "just before the processing for the
    /// first LINE clause of the report group" — and every placement of the group sees that one value.</summary>
    private string RepetitionTest(ReportRepetitionGuard g)
    {
        if (g.Spec.DependingItem is not { } dn || places.Of(dn) is not { } place) return "true";
        // The GR13 count through the ONE occurrence-count renderer (AllCount.ReportDepending), which a table(ALL)
        // argument over a repeating sum counter reads too (kb/Work PB1271).
        return $"{g.Ordinal} < {PlaceRenderer.OccurrenceCount(new AllCount.ReportDepending(place, g.Spec.Min, g.Spec.Max))}";
    }

    /// <summary>ONE presence delegate per report line, carrying BOTH suppressors §2023:13.18.63.4 GR22 names that
    /// can absent a whole line: the §2023:13.18.41 PRESENT WHEN chain and the §2023:13.18.38.4 GR13 count of every
    /// enclosing repeating entry with a DEPENDING phrase. Composing them here rather than in two delegates is
    /// what keeps §2023:13.18.35.4 GR4c's "these clauses are taken into account in computing the trial sum" true of
    /// both at once — the line's slot of the group's presence snapshot (<see cref="PresencePlan"/>) holds the one
    /// answer the placement and the page-fit test both read. Null when the line is unconditional (the
    /// characterization-pinned three-argument construction).</summary>
    private string? LinePresent(ReportLineModel l)
    {
        if (l.PresentWhen.Count == 0 && l.RepetitionGuards.Count == 0) return null;
        List<string> terms = [.. l.PresentWhen.Count > 0 ? [PresentExpr(l.PresentWhen)] : (string[])[],
                              .. l.RepetitionGuards.Select(RepetitionTest)];
        return string.Join(" && ", terms);
    }

    /// <summary>Declare the VARYING counters in scope at placement <paramref name="rep"/> of <paramref name="f"/> (ISO
    /// §2023:13.18.64.4 GR3): "For the first occurrence, the value of arithmetic-expression-1 is moved to data-name-1 … For
    /// the second and subsequent occurrences, the value of arithmetic-expression-2 is added to data-name-1." Occurrence
    /// <c>n</c> (zero-based) of the DECLARING entry therefore holds FROM + n × BY — written as that CLOSED FORM, not as
    /// an accumulator, because an entry made repeating by an OCCURS clause (§2023:13.18.38 Format 3) is REPLAYED into one
    /// field per repetition and an accumulator local to a field could not span them. The two forms are equal, not
    /// approximately: GR3 adds arithmetic-expression-2 itself, and both operands are landed as integers ONCE
    /// (<see cref="VaryValue"/> — a noninteger value is GR5's EC-REPORT-VARYING).
    /// <para>The one case the closed form is NOT the recurrence is §2023:13.18.64.3 SR3's "may be referenced in
    /// arithmetic-expression-2 of the same VARYING clause": a BY that names a counter of its own entry adds a value that
    /// changes with each step. That entry's counters are then advanced <c>n</c> times, in clause order, each step adding
    /// BY evaluated against the counters as the previous step left them (kb/Work PB1306).</para>
    /// <para>⛔ THE COUNTER IS AN Int128 (kb/Work PB1305). GR1: "an independent temporary integer data item that shall
    /// be large enough to contain the maximum expected value" — the expression's own range, which the numeric
    /// renderer widens to Int128 for any operator. The locals were `long`, so `FROM 2 * 3 - 5` was a CS0266
    /// backend crash on conforming source.</para>
    /// <para>Counters are declared one DECLARING ENTRY at a time, outermost first, because a counter's FROM and BY may
    /// name the counters of the entries above it (§2023:13.18.64.3 SR3).</para></summary>
    private void EmitVaryingCounters(ReportModel r, IReadOnlyList<ReportVaryingUse> varyings, int rep, CodeWriter w)
    {
        foreach (var entryUses in varyings.GroupBy(u => u.Counter.Group))
        {
            var uses = entryUses.ToList();
            int n = uses[0].Ordinal + (uses[0].PerPlacement ? rep : 0);
            // A BY carrying operand-evaluation steps (kb/Work PB4517) is stepped too: GR3b adds "the value of
            // arithmetic-expression-2" at each occurrence, and a function's value "is determined when the function is
            // referenced at runtime" (§2023:8.4.3.2.4 GR1), so the closed form's ONE evaluation of BY is not the recurrence.
            if (uses.Any(u => u.Counter.Recurrent || StepsOf(u.Counter.By) is not null))
            {
                foreach (var u in uses)
                {
                    EmitSteps(StepsOf(u.Counter.From), w);
                    w.Line($"Int128 {LocalNames.Of(u.Counter.Local)} = {VaryValue(r, u.Counter, u.Counter.From, "FROM")};"
                        + $"   // VARYING {u.Counter.Name} FROM (§2023:13.18.64.4 GR3a)");
                }
                if (n > 0)
                    w.Line($"for (int __vi = 0; __vi < {n}; __vi++) {{ "
                        + string.Join(" ", uses.Select(u => StepsText(StepsOf(u.Counter.By))
                            + $"{LocalNames.Of(u.Counter.Local)} += {VaryValue(r, u.Counter, u.Counter.By, "BY")};"))
                        + " }   // occurrence " + (n + 1) + ": BY added per step (§2023:13.18.64.4 GR3b, §2023:13.18.64.3 SR3)");
                continue;
            }
            foreach (var u in uses)
            {
                EmitSteps(StepsOf(u.Counter.From), w);
                string from = VaryValue(r, u.Counter, u.Counter.From, "FROM");
                w.Line(n == 0
                    ? $"Int128 {LocalNames.Of(u.Counter.Local)} = {from};   // VARYING {u.Counter.Name}, occurrence 1 (§2023:13.18.64.4 GR3a)"
                    : $"Int128 {LocalNames.Of(u.Counter.Local)} = {from} + {n} * {VaryValue(r, u.Counter, u.Counter.By, "BY")};"
                        + $"   // VARYING {u.Counter.Name}, occurrence {n + 1} (§2023:13.18.64.4 GR3)");
            }
        }
    }

    /// <summary>A VARYING FROM/BY value as an <see cref="Int128"/> integer C# expression (ISO §2023:13.18.64.4 GR3a/GR3b;
    /// absent ⇒ 1). The value lands in its OWN lane — fixed point unscaled at its scale, binary64, or a
    /// standard-decimal intermediate — through <c>CobolReport.VaryingInteger</c>, which applies GR5: "If the
    /// evaluation of arithmetic-expression-1 or arithmetic-expression-2 produces a noninteger value and the VARYING
    /// clause was specified in a report description entry, the EC-REPORT-VARYING exception condition is set to
    /// exist". A scale-0 fixed-point value is an integer by construction and needs no test. The expression is evaluated
    /// under the presenting statement's EC-SIZE checking (<see cref="UnderPresentingChecking(Func{string})"/>, kb/Work
    /// PB4031).</summary>
    private string VaryValue(ReportModel r, ReportVaryingModel v, BoundExpr? e, string phrase) =>
        InnerOf(e) is not { } value ? "(Int128)1" : UnderPresentingChecking(() => VaryInteger(r, v, value, phrase));

    /// <summary>One render of <see cref="VaryValue"/>'s integer.</summary>
    private string VaryInteger(ReportModel r, ReportVaryingModel v, BoundExpr e, string phrase)
    {
        NumX x = num.Render(e, ReceiverContext.None);
        string detail = CsLiteral($"report {r.Name}: VARYING {v.Name} {phrase} evaluated to a noninteger value "
            + "(ISO §2023:13.18.64.4 GR5)");
        if (x.Real || x.Dec) return RuntimeApi.ReportVaryingInteger($"{x.Expr}, {detail}");
        string unscaled = NumericRenderer.Align(x, x.Scale);   // the unsigned-wide lane lands in Int128 here
        return x.Scale == 0 && !x.U
            ? $"(Int128)({unscaled})"
            : RuntimeApi.ReportVaryingInteger($"{unscaled}, {x.Scale}, {detail}");
    }

    /// <summary>A PRESENT WHEN chain as ONE C# boolean expression — the AND of the chain (ISO §2023:13.18.41.4 GR2b:
    /// an absent ancestor absents every subordinate, so presence = every condition true), evaluated under the
    /// presenting statement's EC-SIZE checking (<see cref="UnderPresentingChecking(Func{string})"/>, kb/Work PB4031).</summary>
    private string PresentExpr(IReadOnlyList<BoundCondition> conds) =>
        UnderPresentingChecking(() => string.Join(" && ", conds.Select(c => $"({cond.Render(c)})")));

    /// <summary>⛔ A REPORT CLAUSE OPERAND'S STEPS RUN AT EACH EVALUATION (kb/Work PB4517). The binder drains each clause
    /// operand's operand-evaluation steps — a function activation, a §2023:15.4 subscript temporary store — into the operand
    /// itself (<c>ReportWriterBinder.BindReportGroupClauses</c>): a condition as a <see cref="BoundUdfEvaluated"/>, which
    /// renders as its own IIFE; an expression as a <see cref="BoundUdfEvaluatedExpr"/> (<see cref="StepsOf"/> /
    /// <see cref="InnerOf"/>); a SOURCE operand and a CODE place beside the value. Every site that evaluates one emits
    /// its steps immediately before, through the ONE statement capture (<c>ConditionRenderer.StepsText</c>).</summary>
    private void EmitSteps(IReadOnlyList<BoundStatement>? steps, CodeWriter w)
    {
        if (steps is not null) w.Line(StepsText(steps).TrimEnd('\n'));
    }

    /// <summary>The steps as statement text for a position inside a line or a lambda body; empty for none.</summary>
    private string StepsText(IReadOnlyList<BoundStatement>? steps) => steps is null ? "" : cond.StepsText(steps);

    /// <summary>The steps an expression carrier holds (<see cref="EmitSteps"/>), or null.</summary>
    private static IReadOnlyList<BoundStatement>? StepsOf(BoundExpr? e) => (e as BoundUdfEvaluatedExpr)?.Activations;

    /// <summary>The value an expression carrier holds, without its steps (<see cref="EmitSteps"/>).</summary>
    [return: System.Diagnostics.CodeAnalysis.NotNullIfNotNull(nameof(e))]
    private static BoundExpr? InnerOf(BoundExpr? e) => e is BoundUdfEvaluatedExpr u ? u.Inner : e;

    /// <summary>The C# expression of one printable item's image at REPETITION <paramref name="rep"/> — the
    /// operand §2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4 assign to that repetition, rendered by the rule its OWN clause
    /// carries.
    /// <para>⛔ TWO CLAUSES, TWO RULES, AND THEY ARE NOT THE SAME RULE (kb/Work PB506). A SOURCE operand is "the
    /// sending operand of an implicit MOVE statement in which the data item referenced by identifier-1 is moved
    /// to the printable item" (§2023:13.18.53.4 GR1), so it goes through the orchestrator's ONE MOVE conversion
    /// (<c>ConvertSource</c> — PIC-governed alignment and editing, JUSTIFIED honoured). A VALUE operand is an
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
    /// <see cref="ReportFieldModel.RepetitionOrdinal"/> + this index (kb/Work PB506 × PB565).</param>
    /// <param name="w">The compose body: a PROHIBITED transfer's rule-7 keep is emitted into it as statements before the
    /// placement that reads the returned image (see <see cref="KeptOnProhibitedInexact"/>).</param>
    private string FieldImage(ReportModel r, ReportFieldModel f, int rep, CodeWriter w)
    {
        // The SOURCE operand's own steps (a function activation, a §2023:15.4 subscript store — kb/Work PB4517) run here, once
        // per placement, before the value is read: §2023:13.18.53.4 GR1/GR2's implicit MOVE / COMPUTE "is executed implicitly
        // whenever the associated item is printed", and the transfer below is rendered up to three times.
        EmitSteps(f.SourceAt(f.RepetitionOrdinal + rep).Steps, w);
        var (plain, rounding, compute) = TransferImage(r, f, rep, raiseOnSizeError: false);
        string image = UnderPresentingChecking(plain, () => TransferImage(r, f, rep, raiseOnSizeError: false).Image);
        // The RAISING final transfer exists only for an implicit COMPUTE (a MOVE cannot raise) in a compilation group that
        // uses exception checking at all (else no statement can set the flag: the zero-scaffolding gate). EC-SIZE-TRUNCATION
        // enabled implies the family enabled, so it is rendered with the checked kernels too.
        string? raising = compute && ecState.Active
            ? RenderChecked(() => TransferImage(r, f, rep, raiseOnSizeError: true).Image)
            : null;
        if (rounding == CobolRounding.Prohibited) return KeptOnProhibitedInexact(f, image, raising, w);
        return raising is null ? image : $"({RuntimeApi.SizeTruncationChecking} ? {raising} : {image})";
    }

    /// <summary>⛔ THE PRESENTING STATEMENT'S EC-SIZE CHECKING GOVERNS THE REPORT COMPOSE (kb/Work PB4031). §2023:7.3.25.4 GR6
    /// enables checking "for the procedure division statements and procedure division headers that follow in the
    /// compilation group", so a TURN written at the REPORT SECTION entry enables nothing there, and §2023:14.7.5 names GENERATE
    /// among the statements whose execution the size error condition "may occur as a result of": the implicit COMPUTE
    /// (§2023:13.18.53.4 GR2 — "executed implicitly whenever the associated item is printed"; §2023:13.18.54.4 GR4 for a SUM
    /// counter's ROUNDED face), the PRESENT WHEN conditions and the VARYING expressions run as part of the GENERATE or
    /// TERMINATE that presents the group, and THAT statement's state decides them. One compose serves every such
    /// statement, so the state arrives at run time (<see cref="EmitPresenting"/> sets it) and the compose is rendered
    /// both ways: <paramref name="plain"/>, as no statement's checking, and <paramref name="render"/> again under
    /// <see cref="EcState.ComposeSizeChecking"/>, where every receiver-less numeric render takes the CHECKED kernels
    /// exactly as it does inside a statement with EC-SIZE checking (<c>NumericRenderer.CheckedFor</c>), so an
    /// intermediate past its range raises EC-SIZE-OVERFLOW (§2023:14.7.5 no-phrase rule 3) for the presenting statement's
    /// guard. Two equal renders (nothing arithmetic in them) emit once; a compilation group with no exception checking
    /// emits the plain render alone (<see cref="EcState.Active"/>).</summary>
    private string UnderPresentingChecking(string plain, Func<string> render)
    {
        if (!ecState.Active) return plain;
        string chk = RenderChecked(render);
        return EmitHole.SameText(chk, plain) ? plain : $"({RuntimeApi.SizeChecksEnabled} != {nameof(SizeChecks)}.{nameof(SizeChecks.None)} ? {chk} : {plain})";
    }

    /// <inheritdoc cref="UnderPresentingChecking(string, Func{string})"/>
    private string UnderPresentingChecking(Func<string> render) => UnderPresentingChecking(render(), render);

    /// <summary><paramref name="render"/> under <see cref="EcState.ComposeSizeChecking"/> — the one writer of that
    /// state, saved and restored (see <see cref="UnderPresentingChecking(string, Func{string})"/>).</summary>
    private T RenderChecked<T>(Func<T> render)
    {
        bool saved = ecState.ComposeSizeChecking;
        ecState.ComposeSizeChecking = true;
        try { return render(); }
        finally { ecState.ComposeSizeChecking = saved; }
    }

    /// <summary>⛔ §2023:14.7.4.3 RULE 7 IN A PRINTABLE ITEM'S IMPLICIT COMPUTE (kb/Work PB3990 review finding R1-1). "If the
    /// PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the resultant
    /// identifier, the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and the
    /// content of the resultant identifier is unchanged": a SOURCE ... ROUNDED MODE IS PROHIBITED operand (§2023:13.18.53.4
    /// GR2) and a SUM counter printed with ROUNDED MODE IS PROHIBITED (§2023:13.18.54.4 GR4) are implicit COMPUTE
    /// statements whose resultant is the printable item, with no SIZE ERROR phrase. Every landing raises
    /// <c>CobolSizeError.ProhibitedInexact</c> before it stores, so while the presenting statement does not enable
    /// EC-SIZE-TRUNCATION the image is formed inside the ONE rule-7 keep
    /// (<see cref="ArithmeticEmitter.EmitProhibitedInexactKeep"/>) and the presentation continues (docs/CONFORMANCE.md
    /// DOC-A.1-70) — uncaught, the raise ended the run unit.
    /// The printable item's unchanged content is SPACES: a printable item is not storage, it is a horizontal division of
    /// a report line whose value "is determined solely by a SOURCE, SUM, or VALUE clause" (§2023:13.8.6.2.3), and each
    /// presentation composes the line afresh from a space-filled buffer (<c>CobolReport.NewLine</c>), so before the
    /// implicit COMPUTE its columns hold spaces — placed at the item's columns, so the horizontal
    /// counter and the column-overlap test see the item exactly as they would a stored one.
    /// <para>Under the presenting statement's EC-SIZE-TRUNCATION checking (<paramref name="raising"/>, see
    /// <see cref="FieldImage"/>) there is no keep: the condition is set to exist and §2023:14.6.13.1.3 processes it, so the
    /// raise leaves the compose for the statement's guard.</para></summary>
    private string KeptOnProhibitedInexact(ReportFieldModel f, string image, string? raising, CodeWriter w)
    {
        string kept = $"__rimg{ctx.Names.NextEc()}";
        w.Line($"string {kept} = {CsLiteral(new string(' ', f.PrintItem.DisplayTextWidth))};   // the unchanged printable item (§2023:14.7.4.3 GR7)");
        if (raising is null)
        {
            ArithmeticEmitter.EmitProhibitedInexactKeep(w, ctx.Names, () => w.Line($"{kept} = {image};"));
            return kept;
        }
        w.Line($"if ({RuntimeApi.SizeTruncationChecking}) {kept} = {raising};   // the presenting statement's checking (kb/Work PB4031)");
        using (w.Block("else"))
            ArithmeticEmitter.EmitProhibitedInexactKeep(w, ctx.Names, () => w.Line($"{kept} = {image};"));
        return kept;
    }

    /// <summary>The image expression of <see cref="FieldImage"/>, the ROUNDING MODE of its transfer (§2023:14.7.4) and whether
    /// the transfer is an implicit COMPUTE — the one transfer that has a RAISING form (<paramref name="raiseOnSizeError"/>,
    /// <c>MoveEmitter.ConvertSource</c>'s; a MOVE and a VALUE ignore it).</summary>
    private (string Image, CobolRounding Rounding, bool Compute) TransferImage(ReportModel r, ReportFieldModel f, int rep,
        bool raiseOnSizeError)
    {
        BoundOperand source;
        // The transfer's ROUNDING MODE (§2023:14.7.4). Only a report value clause's own ROUNDED phrase sets it:
        // §2023:13.18.53.4 GR2 for a SOURCE operand and §2023:13.18.54.4 GR4 for a SUM counter's printable face. With no
        // phrase the transfer is §2023:13.18.53.4 GR1's MOVE / GR4's MOVE, which truncates (kb/Work PB852).
        var rounding = CobolRounding.Truncation;
        switch (f.SourceAt(f.RepetitionOrdinal + rep))
        {
            case FieldValueSource v:
                // §2023:13.18.63 — an initialization, NOT the §2023:13.18.53.4 GR1 implicit MOVE (see the remarks above).
                return (Data.ValueImageOf(f.PrintItem, v.Raw), rounding, false);
            case FieldReferenceSource { Value: { } operand }:
                // SOURCE identifier-1 (§2023:13.18.53.4 GR1's implicit MOVE sender), bound by the ONE operand binder: a
                // storage item with its subscripts and reference modification, a LINE-COUNTER / PAGE-COUNTER (§2023:8.4.3.15
                // SR1 — composed at presentation time, AFTER the §2023:13.18.35.4 GR6 counter update, so a PH line's
                // LINE-COUNTER prints the PH's own line number), a sum counter or a VARYING counter. One conversion.
                source = operand;
                break;
            case FieldReferenceSource bad:
                return (LoudValue("string",
                    $"report {r.Name}: SOURCE '{bad.Written}' was rejected at bind (ISO §2023:13.18.53.3 SR4)"), rounding, false);
            case FieldSumSource s:
                // The SUM counter is the printable entry's source item (§2023:13.18.54.4 GR4 — "the content of the
                // sum counter is moved, according to the general rules of the MOVE statement, to the printable
                // item"), reached through the ONE sum-counter place the procedure division also reads and writes
                // (kb/Work PB840): one identity, one accessor, one conversion. The counter is indexed by its
                // ENTRY ORDINAL (GR1) — `First(Id == name)` used to pick whichever entry spelled its data-name
                // first (kb/Work PB882).
                var sum = r.Sums[s.CounterId];
                // §2023:13.18.54.4 GR4 — with the clause's ROUNDED phrase "the content of the sum counter is computed
                // according to the general rules for the COMPUTE statement with the ROUNDED phrase".
                var counter = new BoundFieldOperand(new ReportSumCounterPlace(r.CsIndex, s.CounterId, sum.Family.Register));
                // Only the ROUNDED face is a COMPUTE; without the phrase GR4's transfer is a MOVE, which cannot raise.
                bool sumCompute = sum.Rounding != CobolRounding.Truncation;
                string moved = move.ConvertSource(counter, f.PrintItem, rounding: sum.Rounding,
                    raiseOnSizeError: raiseOnSizeError && sumCompute);
                // ⛔ …but only while the counter's SIZE ERROR INDICATOR is unset (GR4: "If the associated size error
                // indicator is set, an EC-REPORT-SUM-SIZE exception condition is set to exist and the printable item
                // is filled with spaces" — kb/Work PB1130). The engine answers the indicator and raises the
                // condition; the fill is unconditional, so it is decided here and not by the raise.
                return ($"({RuntimeApi.ReportSumPresentable(r.CsIndex, s.CounterId)} "
                    + $"? {moved} : {CsLiteral(new string(' ', f.PrintItem.DisplayTextWidth))})", sum.Rounding, sumCompute);
            case FieldComputeSource { Value: { } expr } cs:
                // §2023:13.18.53.4 GR2 — "Arithmetic-expression-1 specifies the operand of an implicit COMPUTE
                // statement that is executed implicitly whenever the associated item is printed. If the ROUNDED
                // phrase is specified, the implicit COMPUTE statement has the corresponding ROUNDED phrase."
                // The COMPUTE's receiving operand is the printable item, so the transfer IS the one conversion
                // every other operand takes — with the clause's rounding mode (kb/Work PB852).
                return (move.ConvertSource(new BoundComputedOperand(expr), f.PrintItem, rounding: cs.Rounding,
                    raiseOnSizeError: raiseOnSizeError), cs.Rounding, true);
            case FieldComputeSource bad:
                return (LoudValue("string",
                    $"report {r.Name}: SOURCE '{bad.Written}' was rejected at bind (ISO §2023:13.18.53.3 SR4)"), rounding, false);
            default:
                return (LoudValue("string",
                    $"report {r.Name}: SOURCE operand not resolvable to storage (ISO §2023:13.18.53.3 SR4)"), rounding, false);
        }
        // §1985:VI.6.19.4 GR5 / §2023:14.9.25.4 GR4: a GROUP sender's implicit MOVE converts nothing (kb/Work PB5807).
        return (MoveClassifier.IsGroupSender(source)
            ? move.GroupSenderImage(source, f.PrintItem)
            : move.ConvertSource(source, f.PrintItem, rounding: rounding), rounding, false);
    }

    // ⛔ `ValueOperand(string raw)` IS GONE (kb/Work PB506), and this comment stands where it was so it is not
    // re-added. It turned a format-4 VALUE operand's raw text into a BoundOperand — a quoted literal, an ALL
    // literal, a figurative, else a numeric literal — purely so the operand could be pushed through
    // `move.ConvertSource`, i.e. through §2023:13.18.53.4 GR1's implicit MOVE. §2023:13.18.63.4 GR21/GR7/GR8 and
    // §2023:13.18.63.3 SR34/SR11 say a VALUE is an INITIALIZATION and exclude exactly the transforms a MOVE applies,
    // so the whole raw-text→BoundOperand recognition chain was a SECOND, DIVERGENT copy of the decode
    // `ValueInitializer` already owns (its figurative/ALL/edited arms, the CCVS alphanumeric-on-numeric
    // leniency, the LOCALE compose). `FieldImage` now calls that one recipe.

    /// <summary>Emit the per-instance report-engine construction (called inside <c>__Activate</c>'s
    /// once-per-instance block, right after the file registration — hazard: the report FD must be
    /// registered BEFORE the engine's first write, REPORT_WRITER_DESIGN §4): the engine with its
    /// §2023:13.18.39.4 geometry, each group with its compose table, the CONTROL get/set delegates (§2023:13.18.16), the
    /// SUM counters (§2023:13.18.54), and the USE BEFORE REPORTING hooks (§2023:14.9.49 Format 2 GR8).</summary>
    public void EmitReportConstruction(CodeWriter w)
    {
        var reports = ctx.Data.Reports.Declared;
        if (reports.Count == 0) return;
        foreach (var r in reports)
        {
            if (r.File is null) continue;   // diagnosed at bind (§2023:13.18.46) — compile already failed
            w.Line($"__RPT_{r.CsIndex} = new CobolReport({CsLiteral(r.Name)}, {FileKeyExpr(r.File)}, "
                + $"{r.LineWidth}, {r.EnginePageWidth.ToString()}, {(r.Paged ? "true" : "false")}, {r.PageLimit}, {r.Heading}, {r.FirstDetail}, "
                + $"{r.LastControlHeading}, {r.LastDetail}, {r.Footing}) {{ Edition = {ctx.Data.DialectLevel} }};");
            // The CODE clause (§2023:13.18.12): the characters every logical record of this report begins with (GR1). A
            // literal is a constant; an identifier is READ by the engine at each body group (GR3 — the value is used
            // until the next evaluation), through the one string-carrier read the CONTROL operands use.
            if (r.Code is { } code)
            {
                if (code.Literal is { } literal)
                    w.Line($"__RPT_{r.CsIndex}.SetCode(static () => {CsLiteral(literal)});   // CODE literal-1 (§2023:13.18.12.4 GR1)");
                else if (code.Value is { } codePlace)
                    w.Line($"__RPT_{r.CsIndex}.SetCode(() => "
                        + (code.Steps is null   // a function-bearing subscript's store runs at each read (kb/Work PB4517)
                            ? CallEmitter.CallStringRead(codePlace)
                            : $"{{ {StepsText(code.Steps)}return {CallEmitter.CallStringRead(codePlace)}; }}")
                        + ");   // CODE identifier-1 (§2023:13.18.12.4 GR3)");
                else
                    w.Line(LoudStmt($"report {r.Name}: CODE identifier '{code.Written}' does not resolve to a place this "
                        + "backend can read (ISO §2023:13.18.12.4 GR3)"));
            }
            foreach (var (group, gi) in r.Groups.Select((g, i) => (g, i)))
            {
                // A conditioned line carries its slot in the group's presence snapshot, which the engine takes
                // once per presentation, BEFORE any LINE processing (§2023:13.18.41.4 GR2; kb/Work PB1272);
                // unconditional lines keep the three-argument construction (the characterization-pinned text). A
                // line that seeds or steps from a §2023:13.18.38.4 GR12c/GR12d step anchor adds the anchor triple,
                // which then forces the slot argument to be written out even when it is −1. A first line whose
                // LINE clause carries the NEXT PAGE phrase (§2023:13.18.35.2 Format 1; kb/Work PB1001) adds it as a
                // NAMED argument, so every phrase-less line keeps its text.
                var plan = PlanOf(r, group);
                string lines = group.Lines.Count == 0
                    ? "global::System.Array.Empty<ReportGroupLine>()"
                    : "new[] { " + string.Join(", ", group.Lines.Select((l, li) =>
                        $"new ReportGroupLine(ReportLineKind.{l.Kind}, {l.Value}, __RPT_C_{r.CsIndex}_{gi}_{li}"
                        + (plan.Lines.TryGetValue(l, out int ls) ? $", {ls}" : l.Anchor > 0 ? ", -1" : "")
                        + (l.Anchor > 0 ? $", {l.Anchor}, {l.RelativeBase}, {l.TrialInterval}" : "")
                        + (l.NextPage ? ", nextPage: true" : "") + ")")) + " }";
                w.Line($"var __rg{r.CsIndex}_{gi} = new ReportGroup(ReportGroupKind.{group.Kind}, "
                    + $"{CsLiteral(group.Name ?? "")}, {group.ControlLevel}, {lines});");
                if (plan.Tests.Count > 0)
                    w.Line($"__rg{r.CsIndex}_{gi}.SetPresence({plan.Tests.Count}, __RPT_P_{r.CsIndex}_{gi});");
                // The OR PAGE phrase of a control heading (§2023:13.18.57.2; kb/Work PB1298) — the engine reprints the
                // heading after each page advance (§2023:13.18.57.4 GR6c).
                if (group.OrPage)
                    w.Line($"__rg{r.CsIndex}_{gi}.OrPage = true;");
                // The NEXT GROUP clause (§2023:13.18.37; kb/Work PB957) — the bound runtime record, written verbatim; the
                // engine applies it after the group's last line (GR2).
                if (group.NextGroup is { } ng)
                    w.Line($"__rg{r.CsIndex}_{gi}.NextGroup = new ReportNextGroup(ReportNextGroupKind.{ng.Kind}, "
                        + $"{ng.Value}, {(ng.Reset ? "true" : "false")});");
                w.Line($"__RPT_{r.CsIndex}.AddGroup(__rg{r.CsIndex}_{gi});");
            }
            // CONTROL hierarchy (§2023:13.18.16), major→minor: get/set image delegates over the typed storage — the
            // CALL boundary's one string-carrier pair (CallStringRead/CallStringWrite), reused verbatim.
            foreach (var ctl in r.Controls)
            {
                if (ctl.IsFinal)
                {
                    w.Line($"__RPT_{r.CsIndex}.AddControl(true, static () => \"\", static __v => {{ }});   // FINAL (§2023:13.18.16.4 GR2 — never breaks)");
                    continue;
                }
                // ⛔ CITATION REPAIRED (kb/Work PB177 arm C): this said "ISO §2023:13.18.16.3 SR3", but SR3 is
                // "Data-name-1 shall not be subject to any OCCURS clauses" — a real clause answering a
                // different question. The §2023:13.18.16.3 SHAPE rules (SR3/SR5/SR7) and the §2023:13.18.60.3 SR10 INDEX
                // rule are REJECTED AT BIND TIME by ReportSectionBinder.ControlOperandShapeViolation (an INDEX operand except at COBOL-85, below)
                // never reaches this loop otherwise. What survives here is ONE implementation limit, labelled as one: an
                // unresolved operand — the shapes ReferenceResolver returns null for, which today are the
                // dynamic-capacity table entry and a leaf beneath one (both ALSO rejected at bind, by the IsTable
                // arm), so this limb is a backstop for a resolver shape not yet enumerated.
                // ⛔ A REFERENCE-MODIFIED OPERAND IS SAVED AND COMPARED AS ITS SLICE, NOT AS THE WHOLE ITEM
                // (kb/Work PB205). §2023:13.18.16.3 SR4 expressly permits the ref-mod and §2023:13.18.16.4 GR3 then defines
                // the prior control as having "the same data description as the corresponding data item" — which
                // for a reference-modified operand is the §2023:8.4.3.3.4 GR5 unique data item, the slice. The
                // positions are integer literals (SR4), so the view needs no expression machinery: it is the ONE
                // ref-mod view builder, reached by item instead of by parse context.
                if (ctl.Place is not { } place)
                {
                    w.Line(LoudStmt($"report {r.Name}: CONTROL operand '{ctl.Display}' does not resolve to a place "
                        + "this backend can save and restore as the prior control value (ISO §2023:13.18.16.4 GR3)"));
                    continue;
                }
                // ⛔ AN INDEX DATA ITEM CONTROL SAVES AND COMPARES ITS OCCURRENCE NUMBER (kb/Work PB5774). COBOL-85 provides for
                // it: "If the control data item is an index data item, the relation test is for the comparison of two index
                // data items" (§1985:XIII.3.7.4 GR3b), and the binder admits it only there (EditionInfo.ControlOperandMayBeIndexDataItem).
                // An index item has no digits, so the character-image channel below (FormatDisplay over a zero-digit profile)
                // would render every value as the same empty image and no break would ever be seen: the key is the value, in the
                // invariant culture, and the restore stores the value back the way SET stores one (SetEmitter.StoreSetTarget).
                if (place.DescribedItem is { Pic.Usage: Usage.Index })
                {
                    string indexKey = $"{num.FieldNum(place).Expr}.ToString(global::System.Globalization.CultureInfo.InvariantCulture)";
                    string indexValue = "long.Parse(__v, global::System.Globalization.CultureInfo.InvariantCulture)";
                    string indexStore = place.Item.StoreAsImage ? RuntimeApi.NumFormatImage(indexValue, place.Item.ProfileName) : indexValue;
                    w.Line($"__RPT_{r.CsIndex}.AddControl(false, () => {indexKey}, __v => {{ {PlaceRenderer.Write(place, indexStore)} }});"
                        + "   // index data item CONTROL (§1985:XIII.3.7.4 GR3b)");
                    continue;
                }
                // ⛔ A FLOATING-POINT CONTROL ITEM SAVES AND RESTORES ITS BIT PATTERN (kb/Work PB1234). No syntax
                // rule of §2023:13.18.16.3 excludes a floating-point data-name-1, and GR3's prior control has "the same
                // data description as the corresponding data item", so GR4 a)'s store and restore are same-usage
                // copies. The character-image channel below has no float restore (a string→double assignment),
                // and a DISPLAY image is a ROUNDED rendering besides, so the item was a run-time loud at program
                // activation. The float arm reads the item on its OWN carrier (the same-usage MOVE read), keys it
                // by its bits (CobolReport.FloatControlKey), writes it back through the item's own encoding, and
                // breaks on a VALUE change (CobolReport.FloatControlEqual). A reference-modified operand denotes a
                // character slice, not the item (§2023:8.4.3.3.4 GR5/GR6 — Place.DescribedItem is null for it), and keeps
                // the character arm.
                if (place.DescribedItem is { Pic: { IsFloat: true } fpic })
                {
                    string carrier = NumericRenderer.FloatCarrierRead(place, SendingRef.SameUsageMove);
                    string restored = RuntimeApi.ReportFloatControlValue("__v", fpic.IsSingle);
                    string store = place.Item.StoreAsImage ? NumericRenderer.ImageOfCarrier(restored, place.Item) : restored;
                    w.Line($"__RPT_{r.CsIndex}.AddControl(false, () => {RuntimeApi.ReportFloatControlKey(carrier)}, "
                        + $"__v => {{ {PlaceRenderer.Write(place, store)} }}, {RuntimeApi.ReportFloatControlEqual});"
                        + "   // floating-point CONTROL (§2023:13.18.16.4 GR3/GR4)");
                    continue;
                }
                // The prior-control save/compare/restore key is the item's CHARACTER IMAGE (§2023:13.18.16.4 GR3 —
                // representation-faithful for every category): read via the one string-carrier read; the
                // restore decodes through StoreDisplay for a native numeric leaf (the NumericImagePlace shape),
                // or splices the image for string-carried storage.
                string set = CallEmitter.CallPlaceIsString(place)
                    ? CallEmitter.CallStringWrite(place, "__v")
                    : PlaceRenderer.Write(place, RuntimeApi.NumStoreDisplay("__v", place.Item.ProfileName, PlaceRenderer.Read(place)));
                // ⛔ THE BREAK TEST IS THE PROGRAM'S COMPARISON (kb/Work PB1131). §2023:12.3.6.4 GR11c: the program
                // collating sequences "are used to determine the truth value of any alphanumeric comparisons and
                // national comparisons … Implicitly specified by the presence of a CONTROL clause", and §2023:13.18.16.4
                // GR3's test is one "for equality with the corresponding prior control" — an operand of the SAME
                // data description, so the comparison class is the item's own against itself, asked of the ONE
                // class rule a relation condition asks (CollateArgFor over the operand's category — a reference-
                // modified operand answers the slice's category, §2023:8.4.3.3.4 GR6c). No sequence ⇒ no argument:
                // the engine's code-unit compare of two equal-length images IS that comparison.
                var cat = CollatingSelection.OperandCategory(new BoundFieldOperand(place));
                string collate = ctx.CollateArgFor(cat, cat);
                // ⛔ A NUMERIC CONTROL IS COMPARED AS TWO NUMERIC OPERANDS (kb/Work PB5782). §1985:XIII.3.7.4 GR3a: "If
                // the control data item is a numeric data item, the relation test is for the comparison of two numeric
                // operands", and zero is "a unique value regardless of the sign" (§1985:VI.6.3.1.1.1; §2023:8.8.4.2.4).
                // An image-carried numeric item (zoned, packed or a REDEFINES view) can hold -0 and +0 as two different
                // images, so its break test decodes both images through the item's own profile; every other numeric
                // item's image is a function of its value, and the engine's equal-length image compare is the test.
                string equal = CallEmitter.IsImageCarriedNumeric(place)
                    ? $", static (__a, __b) => {RuntimeApi.ReportNumericControlEqual("__a", "__b", place.Item.ProfileName)}"
                    : collate.Length == 0 ? "" : $", static (__a, __b) => {RuntimeApi.StrCompare("__a", "__b", collate)} == 0";
                w.Line($"__RPT_{r.CsIndex}.AddControl(false, () => {CallEmitter.CallStringRead(place)}, __v => {{ {set} }}{equal});");
            }
            // SUM counters (§2023:13.18.54): the addend delegate yields the addends' total at the counter's scale
            // (GR3 — ADD-consistent accumulation; GR9 — multiple addends sum together).
            // ⛔ ONE CARRIER, NEVER A NARROWING CAST (kb/Work PB1509/PB1560/PB1666). The counter, every addend and
            // the term's total are Int128 end to end — the carrier the compiler gives every 19–38-digit numeric
            // item — and GR1's digit count (up to the 31 digit positions a numeric PICTURE may describe,
            // §2023:13.18.40.3 SR14) is the engine's capacity. The delegate used to be `() => (long)(…)`, so a 20-digit
            // addend wrapped modulo 2^64 into a wrong printed total with no size error. An alignment or a term
            // total past Int128 is past every counter's capacity: the checked Align raises CobolSizeError and the
            // checked term sum OverflowException, and the engine takes either as GR3's size error.
            // The arithmetic MODE (§2023:11.9.5.2 GR1 NATIVE / GR3 STANDARD-DECIMAL — both name the SUM clause) selects
            // how each ADDEND is evaluated: an arithmetic-expression addend renders through the unit's own lane
            // (a CobolDec SDIDI under STANDARD-DECIMAL, landed by NumericRenderer.Align's Dec arm), exactly as the
            // same expression in a COMPUTE would. The ACCUMULATION itself is one aligned addition of two
            // fixed-point values ≤ 31 digits each, whose ≤ 32-digit exact result both engines represent without
            // rounding (§2023:8.8.1.5.2 — a 34-digit SDIDI never rounds a ≤ 34-digit value), so the Int128 addition IS
            // the standard-decimal result as well as the native one.
            foreach (var sum in r.Sums)
            {
                int printedGi = r.Groups.IndexOf(sum.PrintedIn);
                // A conditioned SUM entry passes its slot in its group's presence snapshot — absent at a
                // presentation suppresses the end-of-group reset (§2023:13.18.41.4 GR3g / §2023:13.18.54.4 GR10), and the
                // printable face reads the same snapshot, so one answer governs both halves (kb/Work PB1272).
                string sumPresent = PresencePlan.SlotOf(PlanOf(r, sum.PrintedIn).Sums, sum) is var ss and >= 0 ? $", {ss}" : "";
                // GR1's digit count rides the registration: it is the counter's capacity, and an addition past it is
                // the GR3 size error that sets the entry's indicator (kb/Work PB1130).
                w.Line($"__RPT_{r.CsIndex}.AddSum({sum.Id}, {sum.ResetLevel}, "
                    + $"__rg{r.CsIndex}_{printedGi}{sumPresent});");
                // ONE TERM PER `SUM … [UPON …]` GROUP (§2023:13.18.54.3 SR1 + §2023:13.18.54.4 GR1/GR7c2 — kb/Work
                // PB482): the counter belongs to the ENTRY, the UPON filter belongs to its own group, and GR9
                // sums a group's addends together. Each addend is the bound identifier's value — subscripts and
                // all — rendered through the ONE numeric renderer, so a table addend is an ordinary indexed read
                // rather than the run-time loud it used to be.
                foreach (var term in sum.Terms)
                {
                    // ⛔ THE ADDITION IS THE ADD STATEMENT'S, EVALUATED BY THE ADD STATEMENT'S MACHINERY (kb/Work
                    // PB1686). §2023:13.18.54.4 GR3: "The adding is consistent with the general rules of the ADD statement
                    // with the ON SIZE ERROR phrase or, in the case of an arithmetic expression, the COMPUTE
                    // statement with the ON SIZE ERROR phrase", and GR9 sums a group's addends together — so ONE
                    // addition is `ADD addend-1 … addend-n TO counter`: the addends' sum is the one initial
                    // evaluation (ArithmeticEmitter.EmitInPlace's Fold), it is combined with the counter's content
                    // at the WIDER of the two scales, and the result is stored ONCE at the counter's scale with its
                    // capacity, its ROUNDED mode and its size-error test (the receiver's profile — GR1). The counter's
                    // content arrives as the closure's argument and the stored content is the closure's value. The
                    // former form aligned EACH addend to the counter's scale (and rounded it there) BEFORE adding, so
                    // an addend finer than the counter lost its extra digits one addend at a time: a 9V99 counter fed
                    // 1.000 then −0.005 held 1.00, where ADD of the same two values gives 0.99 (1.000 − 0.005 =
                    // 0.995, truncated). The SUM clause's own rounded-phrase (§2023:13.18.54.2) is the mode of that store (kb/Work PB852's determination; GR4 speaks of the SOURCE clause's phrase).
                    // ⛔ A ROLLED TOTAL IS NOT THIS TERM'S GENERATE-DRIVEN ADDITION (kb/Work PB1294): GR9 sums a clause's
                    // addends "separately according to the above rules", and a data-name-1 addend's rule is GR7 a)/b) —
                    // added when ITS group is processed — so it registers with that group (RegisterRolledAdditions) and
                    // this term keeps only the addends a GENERATE adds. A term of rolled addends alone adds nothing here.
                    var driven = term.Addends.Where(a => !a.Rolled).ToList();
                    if (driven.Count == 0) continue;
                    string addend = SumAddition(r, sum, driven.Select(a => a.Value),
                        $"report {r.Name}: SUM addend was rejected at bind (ISO §2023:13.18.54.3 SR5)");
                    // null = no UPON phrase (GR7 c) 1) — every GENERATE for this report). An UPON phrase whose
                    // operands were ALL rejected emits the EMPTY filter instead, so a suppressed COBOL2046
                    // accumulates on NOTHING rather than on everything: the absence of the phrase and the
                    // failure to resolve it are opposite answers, and the fallback has to be the narrow one.
                    // A detail of ANOTHER report fires on that report's GENERATE, so it registers with that report's
                    // engine (RegisterRemoteUpon); only the details of THIS report stay in the local filter.
                    var upon = term.Upon.Where(d => d.Detail is not null).ToList();
                    var local = upon.Where(d => ReferenceEquals(d.Owner, r)).ToList();
                    if (term.Upon.Count == 0)
                        w.Line($"__RPT_{r.CsIndex}.AddSumTerm({sum.Id}, {addend}, null);");
                    else if (upon.Count == 0)
                        w.Line($"__RPT_{r.CsIndex}.AddSumTerm({sum.Id}, {addend}, global::System.Array.Empty<string>());");
                    else if (local.Count > 0)
                        w.Line($"__RPT_{r.CsIndex}.AddSumTerm({sum.Id}, {addend}, "
                            + "new[] { " + string.Join(", ", local.Select(d => CsLiteral(d.Detail!.Name!))) + " });");
                }
            }
        }
        RegisterCrossEngineAdditions(w, reports);
        // ⛔ NO USE BEFORE REPORTING HOOK IS INSTALLED HERE (kb/Work PB369). The declarative run before a group is
        // produced is selected per STATEMENT (§2023:14.9.49.4 GR4 — "FORMATS 1 AND 2"), so it travels with the GENERATE /
        // TERMINATE call as the selector EmitBeforeReportingSelectors writes; an engine-wide hook installed by the
        // declaring program would run the declaring program's NON-global declaratives for a contained program's
        // GENERATE of a GLOBAL report, and could never run the contained program's own.
    }

    /// <summary>⛔ ONE ADDITION INTO A SUM COUNTER, AS A CLOSURE — the generate-driven term and the rolled addition both
    /// are this (kb/Work PB1294; the rule is kb/Work PB1686's). ISO §2023:13.18.54.4 GR3: "The adding is consistent with the
    /// general rules of the ADD statement with the ON SIZE ERROR phrase or, in the case of an arithmetic expression,
    /// the COMPUTE statement with the ON SIZE ERROR phrase", and GR9 sums the addends together — so ONE addition is
    /// <c>ADD addend-1 … addend-n TO counter</c>: the addends' sum is the one initial evaluation
    /// (<c>ArithmeticEmitter.EmitInPlace</c>'s Fold), combined with the counter's content at the WIDER of the two scales
    /// and stored ONCE at the counter's scale with its capacity, its ROUNDED mode and its size-error test (the
    /// receiver's profile — GR1). The counter's content arrives as the closure's argument and the stored content is the
    /// closure's value. A null addend was refused at bind, and the closure then fails loudly rather than add nothing.</summary>
    private string SumAddition(ReportModel r, ReportSumModel sum, IEnumerable<BoundExpr?> addends, string rejected,
        CodeWriter? w = null, ReportItemOccurrence? source = null)
    {
        var family = sum.Family;
        // The SUM clause is ONE operation of the arithmetic its addends put in force (§2002:8.8.1.3; kb/Work PB6730), decided at bind.
        using var arithmetic = sum.NativeArithmetic is { } native ? ctx.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
        var rcv = new ReceiverContext(family.Scale, Real: false, sum.Rounding, Checks: SizeChecks.All,
            IntegerDigits: Math.Max(0, (family.Register.Pic?.DigitPositions ?? 0) - family.Scale));
        var list = addends.ToList();
        // An addend's operand-evaluation steps (kb/Work PB4517) run inside the closure, before the addition reads it,
        // in addend order: the addition IS the addends' evaluation (GR3's ADD / COMPUTE).
        string steps = string.Concat(list.Select(a => StepsText(StepsOf(a))));
        var addendExprs = list.OfType<BoundExpr>().Select(a => InnerOf(a)).ToList();
        string apply = list.Any(a => a is null)
            ? LoudValue("Int128", rejected)
            : addendExprs.Count == 0
                ? "__c"
                : NumericRenderer.StoreExpr(
                    num.Combine(new NumX("__c", family.Scale), "+", num.Fold(addendExprs, rcv), rcv),
                    family.Scale, family.Register.ProfileName, sum.Rounding, raiseOnSizeError: true);
        // ⛔ A ROLLED ADDEND'S OWN VARYING COUNTERS (§2023:13.18.64.4 GR3): the SOURCE operand of the entry a rolled total
        // adds may name a VARYING counter in scope at that entry, whose value is the entry's own occurrence's — a
        // compose-local when the entry PRINTS. The addition runs when the entry's group is processed, so it declares the
        // same locals for the occurrence it adds, by the ONE emission the compose uses (EmitVaryingCounters), and the
        // closure becomes a block (kb/Work PB1294).
        string declarations = "";
        if (w is not null && source is { VaryingDependent: true })
        {
            int rep = source.Family.Columns > 1 ? source.Coordinates[^1] : 0;
            declarations = w.CaptureText(() => EmitVaryingCounters(source.Family.Report, source.Varyings, rep, w));
        }
        return declarations.Length == 0 && steps.Length == 0
            ? $"(Int128 __c) => {apply}"
            : $"(Int128 __c) => {{ {declarations}{steps} return {apply}; }}";
    }

    /// <summary>⛔ THE ADDITIONS A COUNTER RECEIVES FROM SOMETHING THAT IS NOT ITS OWN REPORT'S GENERATE LOOP, registered
    /// once EVERY report's engine and groups exist (kb/Work PB1294) — a registration names the OTHER engine's object, so
    /// it cannot be written while that engine is still unconstructed:
    /// <list type="bullet">
    /// <item><b>UPON on a detail of another report</b> (§2023:13.18.54.4 GR7c.2, SR7's report-name qualifier): the event is
    /// that detail's GENERATE, executed against ITS report's engine, so the addition registers there
    /// (<c>AddGenerateTrigger</c>), once per appearance of the detail in the phrase.</item>
    /// <item><b>A rolled total</b> (GR6/GR7 a)/b)): the addition registers with the report GROUP that contains data-name-1
    /// (<c>AddRolled</c>) and happens when that group is processed — in a counter's own report or another's (SR4 g)).
    /// Additions on one group run in the order registered, and the order is the edition's
    /// (<see cref="DialectBehavior.SumAdditionsInDependencyOrder"/>, kb/Work PB5894): from 2002 an addition that READS a
    /// counter follows the additions INTO it (<see cref="InDependencyOrder"/>); at 1985 a group's crossfooting runs
    /// counter by counter in the order the counters are defined, then its rolling forward
    /// (<see cref="RegisterInDefinitionOrder"/>).</item>
    /// </list></summary>
    private void RegisterCrossEngineAdditions(CodeWriter w, IReadOnlyList<ReportModel> reports)
    {
        var live = reports.Where(rr => rr.File is not null).ToList();   // an RD with no file failed at bind
        foreach (var target in live)
            foreach (var sum in target.Sums)
                foreach (var term in sum.Terms)
                {
                    var driven = term.Addends.Where(a => !a.Rolled).ToList();
                    var remote = term.Upon.Where(d => d.Detail is not null && !ReferenceEquals(d.Owner, target)).ToList();
                    if (driven.Count == 0 || remote.Count == 0) continue;
                    string addend = SumAddition(target, sum, driven.Select(a => a.Value),
                        $"report {target.Name}: SUM addend was rejected at bind (ISO §2023:13.18.54.3 SR5)");
                    foreach (var d in remote)
                        w.Line($"__RPT_{d.Owner!.CsIndex}.AddGenerateTrigger({CsLiteral(d.Detail!.Name!)}, "
                            + $"__RPT_{target.CsIndex}, {sum.Id}, {addend});   // UPON a detail of report {d.Owner.Name} (ISO §2023:13.18.54.4 GR7c.2)");
                }

        // Written order: report by report, each report's counters in counter-id order (the order their entries are
        // defined), each counter's addends as written.
        var pending = new List<RolledRegistration>();
        foreach (var target in live)
            foreach (var sum in target.Sums)
                foreach (var a in sum.Terms.SelectMany(t => t.Addends).Where(a => a.Rolled))
                    foreach (var o in a.RolledFrom)
                        pending.Add(new(target, sum, o));
        if (DialectBehaviors.IsActive(DialectBehavior.SumAdditionsInDependencyOrder, ctx.Data.DialectLevel))
            foreach (var p in InDependencyOrder(pending))
                RegisterRolled(w, p.Target, p.Sum, [p.Source]);
        else
            RegisterInDefinitionOrder(w, pending);
    }

    /// <summary>One rolled addition owed to counter <see cref="Sum"/> of report <see cref="Target"/> by the entry
    /// occurrence <see cref="Source"/> (§2023:13.18.54.4 GR6/GR7).</summary>
    private readonly record struct RolledRegistration(ReportModel Target, ReportSumModel Sum, ReportItemOccurrence Source)
    {
        /// <summary>A crossfoot (§1985:XIII.3.19.4 GR9a): the addend is defined in the counter's own report group.</summary>
        public bool CrossFoots => ReferenceEquals(Sum.PrintedIn, Source.Family.Group);
    }

    /// <summary>The 2002 and later order of a group's rolled additions — §2023:13.18.54.4 GR6: "The additions necessary to
    /// compute its value are completed before the adding of the operand into the current sum counter". Each step takes
    /// the first registration no still-pending one feeds: a registration R reads counter C when its source IS C's
    /// occurrence, and is fed by every pending registration of the SAME group that adds into C. Written order otherwise.</summary>
    private static List<RolledRegistration> InDependencyOrder(List<RolledRegistration> written)
    {
        var pending = new List<RolledRegistration>(written);
        var ordered = new List<RolledRegistration>(written.Count);
        while (pending.Count > 0)
        {
            int next = -1;
            for (int i = 0; i < pending.Count && next < 0; i++)
            {
                bool fed = false;
                for (int j = 0; j < pending.Count && !fed; j++)
                    fed = j != i && ReferenceEquals(pending[j].Source.Family.Group, pending[i].Source.Family.Group)
                        && pending[i].Source.Sum is { } read && ReferenceEquals(pending[j].Sum, read);
                if (!fed) next = i;
            }
            if (next < 0) next = 0;   // a cycle (SR4 e), already refused at bind): written order
            ordered.Add(pending[next]);
            pending.RemoveAt(next);
        }
        return ordered;
    }

    /// <summary>⛔ THE 1985 ORDER OF A GROUP'S ROLLED ADDITIONS (kb/Work PB5894, PB5895). §1985:XIII.3.20.4 GR10 processes a
    /// control footing by a) crossfooting, then b) rolling forward. §1985:XIII.3.19.4 GR9a orders the crossfooting:
    /// "Crossfooting is performed according to the sequence in which sum counters are defined within the control footing
    /// report group. That is, all crossfooting into the first sum counter defined in the control footing report group is
    /// completed, and then all crossfooting into the second sum counter defined in the control footing report group is
    /// completed." So an addend counter defined LATER in the group is read before its own crossfoot, and
    /// "When one of the addends is the sum counter defined by the data description entry in which that SUM clause
    /// appears, the initial value of that sum counter at the time of summation is used in the summing operation".
    /// All of one counter's crossfoot addends are therefore ONE addition (the closure reads every addend, the counter
    /// itself included, before it stores), registered in counter-id order, which is the order the entries are defined;
    /// a counter appears as an addend as many times as it is written (GR10's "as many times as the addend is referenced").
    /// The rolling forward follows, an addition per addend, reading counters whose crossfooting is complete.</summary>
    private void RegisterInDefinitionOrder(CodeWriter w, List<RolledRegistration> written)
    {
        foreach (var counter in written.Where(p => p.CrossFoots).GroupBy(p => p.Sum, ReferenceEqualityComparer.Instance))
        {
            var first = counter.First();
            RegisterRolled(w, first.Target, first.Sum, counter.Select(p => p.Source).ToList());
        }
        foreach (var p in written.Where(p => !p.CrossFoots))
            RegisterRolled(w, p.Target, p.Sum, [p.Source]);
    }

    /// <summary>Register ONE addition into <paramref name="rolledSum"/> of the addends <paramref name="sources"/>, all of
    /// one report group, on that group (§2023:13.18.54.4 GR7 a)/b)). The addition is the ADD of every source's value
    /// (<see cref="SumAddition"/>), and its presence slot is the sources' one slot: several sources are one addition only
    /// at 1985 (<see cref="RegisterInDefinitionOrder"/>), whose report groups have no PRESENT WHEN clause and no OCCURS
    /// clause, so every slot there is −1.</summary>
    private void RegisterRolled(CodeWriter w, ReportModel rolledTarget, ReportSumModel rolledSum, IReadOnlyList<ReportItemOccurrence> sources)
    {
        var source = sources[0];
        var sourceReport = source.Family.Report;
        int gi = sourceReport.Groups.IndexOf(source.Family.Group);
        // GR11 — the slot of the addend entry in its group's presence snapshot; −1 is unconditional.
        int SlotOf(ReportItemOccurrence o) => o.Sum is { } counter
            ? PresencePlan.SlotOf(PlanOf(sourceReport, counter.PrintedIn).Sums, counter)
            : PresencePlan.SlotOf(PlanOf(sourceReport, o.Family.Group).Items, o);
        int slot = SlotOf(source);
        if (sources.Count > 1 && sources.Any(o => SlotOf(o) != -1 || o.VaryingDependent))
            throw new InvalidOperationException($"report {rolledTarget.Name}: a crossfoot of several addends into one counter "
                + "(§1985:XIII.3.19.4 GR9a) names an addend whose presence is conditional or whose value depends on a VARYING "
                + "counter, which no 1985 report group can have");
        string names = string.Join(", ", sources.Select(o => $"'{o.Family.Name}'"));
        string addend = SumAddition(rolledTarget, rolledSum, sources.Select(o => o.Value).ToList(),
            $"report {rolledTarget.Name}: the value of data-name-1 {names} is not a number a sum counter can add (ISO §2023:13.18.54.4 GR6)",
            w, sources.Count == 1 ? source : null);
        // The group's OWN counter arithmetic (roll forward: the addend is a counter; crossfoot: the counter is the group's
        // own) precedes its USE BEFORE REPORTING declarative; a data entry into another group's counter follows it.
        string crossFoot = source.Sum is not null || ReferenceEquals(rolledSum.PrintedIn, source.Family.Group) ? "true" : "false";
        w.Line($"__RPT_{rolledTarget.CsIndex}.AddRolled(__rg{sourceReport.CsIndex}_{gi}, {rolledSum.Id}, {slot}, {addend}, {crossFoot});"
            + $"   // rolled total of {names} (ISO §2023:13.18.54.4 GR6/GR7)");
    }

    // ── The §2023:14.9.49.4 GR4 Format-2 selector (kb/Work PB369) ─────────────────────────────────────────────────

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

    /// <summary>Emit, for every report <paramref name="unit"/> can see whose GR4 chain has a qualifying
    /// declarative, the selector the engine asks just before producing each group (§2023:14.9.49.4 GR8): the unit's
    /// own declarative for the group — any, when the statement is this unit's (GR4 a)); only a GLOBAL one when
    /// the walk arrived from a contained program (GR4 b)) — run in THIS instance (the declaring program's data,
    /// §2023:8.4.6.2), else the next container outward. Records the reports whose statements pass it in
    /// <see cref="DispatchState.BeforeReportingSelectors"/>.</summary>
    public void EmitBeforeReportingSelectors(BoundUnit unit, CodeWriter w)
    {
        dispatch.BeforeReportingSelectors.Clear();
        EmitSelectors(unit.Bound.Declaratives ?? [], unit.Data.Reports.Visible,
            r => ChainSelects(unit, r, globalOnly: false),
            r => unit.Data.Reports.Depth(r) > 0 && ChainSelects(unit.Parent, r, globalOnly: true)
                ? $"return __outer.{SelectorName(r)}(__gi, true);   // GR4 b) — the next directly containing source element"
                : "return false;   // no qualifying declarative — the group is produced with none (GR4 b) exhausted)",
            asLocal: false, w);
    }

    /// <summary>The METHOD's half of §2023:14.9.49.4 GR4 (kb/Work PB1044): a method is a source element of its own
    /// (§2023:14.2.2 SR10 admits USE declaratives in a method definition; design SSOT §9.10), so its GENERATE and
    /// TERMINATE statements select over ITS declaratives — GR4 a) — and, being contained in no source element with a
    /// procedure division (§2023:14.2.2 SR12/SR13), GR4 b)'s outward walk has nowhere to go. The selectors are LOCAL
    /// FUNCTIONS of the method (they call its local <c>__RunUse</c> and capture its data), over the reports its
    /// class half owns. The caller restores <see cref="DispatchState.BeforeReportingSelectors"/> after the body.</summary>
    public void EmitMethodBeforeReportingSelectors(IReadOnlyList<BoundDeclarative> decls, CodeWriter w)
    {
        dispatch.BeforeReportingSelectors.Clear();
        EmitSelectors(decls, ctx.Data.Reports.Visible,
            r => decls.Any(d => d.ReportGroup is { } g && r.Groups.Contains(g)),
            _ => "return false;   // a method has no containing source element (GR4 b) exhausted)",
            asLocal: true, w);
    }

    /// <summary>The ONE selector emitter (programs: members; methods: local functions). Emits, for every report of
    /// <paramref name="reports"/> that <paramref name="selects"/>, the cached-delegate slot and the
    /// <c>__BeforeReporting_*</c> switch over <paramref name="decls"/>, ending in <paramref name="tail"/>.</summary>
    private void EmitSelectors(IReadOnlyList<BoundDeclarative> decls, IEnumerable<ReportModel> reports,
        Func<ReportModel, bool> selects, Func<ReportModel, string> tail, bool asLocal, CodeWriter w)
    {
        foreach (var r in reports)
        {
            if (!selects(r)) continue;
            dispatch.BeforeReportingSelectors.Add(r);
            w.Line();
            w.Line($"{(asLocal ? "" : "private ")}global::System.Func<int, bool>? {SelectorField(r)}{(asLocal ? " = null" : "")};   // RD {r.Name}: the cached selector (ISO §2023:14.9.49.4 GR4)");
            using (w.Block($"{(asLocal ? "" : "public ")}bool {SelectorName(r)}(int __gi, bool __globalOnly)   // RD {r.Name} — ISO §2023:14.9.49.4 GR4 / GR8"))
            {
                var cases = new List<string>();
                var seen = new HashSet<int>();
                for (int i = 0; i < decls.Count; i++)
                    if (decls[i].ReportGroup is { } g && r.Groups.IndexOf(g) is var gi and >= 0 && seen.Add(gi))
                        cases.Add(decls[i].Global
                            ? $"case {gi}: {dispatch.RunUseCall(i, decls[i].Range)}; return true;   // USE GLOBAL BEFORE REPORTING {g.Name}"
                            : $"case {gi}: if (!__globalOnly) {{ {dispatch.RunUseCall(i, decls[i].Range)}; return true; }} break;   // USE BEFORE REPORTING {g.Name} (GR4 a) only)");
                if (cases.Count > 0)
                    using (w.Block("switch (__gi)"))
                        foreach (string c in cases) w.Line(c);
                w.Line(tail(r));
            }
        }
    }

    /// <summary>The engine argument a GENERATE / TERMINATE passes: this unit's cached selector for
    /// <paramref name="r"/>, or nothing when no declarative in its GR4 chain names a group of the report.</summary>
    private string SelectorArgument(ReportModel r) =>
        dispatch.BeforeReportingSelectors.Contains(r)
            ? $"{SelectorField(r)} ??= __gi => {SelectorName(r)}(__gi, false)"
            : "";

    /// <summary>The engine of <paramref name="r"/> as THIS unit reaches it — its own field, or the declaring
    /// container's through the <c>__outer</c> chain for an inherited GLOBAL report (§2023:13.18.27.4 GR2).</summary>
    private string Engine(ReportModel r) => RuntimeApi.ReportEngine(r.CsIndex, ctx.Data.Reports.Depth(r));

    // ── Verb emission (ISO §2023:14.9.21 / §2023:14.9.16 / §2023:14.9.46) ───────────────────────────────────────────────────

    /// <summary>INITIATE: one engine call per report, in written order (§2023:14.9.21.4 GR5).</summary>
    public void EmitInitiate(BoundInitiate s)
    {
        foreach (var r in s.Reports)
            ctx.Writer.Line($"{Engine(r)}.Initiate();");
    }

    /// <summary>GENERATE: detail reporting names the detail group and prints it; summary reporting (the report-name form,
    /// §2023:14.9.16.4 GR2) prints no detail, and names only the detail it subtotals for and processes unprinted
    /// (<see cref="BoundGenerate.SummaryDetail"/>, kb/Work PB5249, PB5337).</summary>
    public void EmitGenerate(BoundGenerate s)
    {
        if (s.Detail is { } det && det.Name is null)
        {
            // A GENERATE-able detail always has a data-name (§2023:13.16.3 SR7) — unreachable unless the binder let
            // an unnamed group through; loud, never a silent wrong-group generate (§1.4).
            ctx.Writer.Line(LoudStmt($"GENERATE of an unnamed detail group of report {s.Report.Name}"));
            return;
        }
        string sel = SelectorArgument(s.Report);
        string call = s.Detail is { } d ? $"Generate({CsLiteral(d.Name!)}" : $"GenerateSummary({(s.SummaryDetail is { } sd ? CsLiteral(sd.Name!) : "null")}";
        EmitPresenting(() => ctx.Writer.Line($"{Engine(s.Report)}.{call}{(sel.Length > 0 ? ", " + sel : "")});"));
    }

    /// <summary>TERMINATE: one engine call per report, in written order (§2023:14.9.46.4 GR4).</summary>
    public void EmitTerminate(BoundTerminate s) =>
        EmitPresenting(() =>
        {
            foreach (var r in s.Reports)
                ctx.Writer.Line($"{Engine(r)}.Terminate({SelectorArgument(r)});");
        });

    /// <summary>The engine call(s) of a PRESENTING statement — a GENERATE or TERMINATE, the two statements that print report
    /// lines — inside the checking scope that carries the statement's EC-SIZE enablement to the compose and presence
    /// methods those calls run (kb/Work PB4031, PB4092; see <see cref="UnderPresentingChecking(string, Func{string})"/> and
    /// <see cref="FieldImage"/>): one run-time flag for each size condition the line enables
    /// (<see cref="EcState.SizeCheckRows"/>), which the compose reads back as the <see cref="SizeChecks"/> it passes to every
    /// checked operator (<c>ExceptionState.SizeChecksEnabled</c>) and, for EC-SIZE-TRUNCATION, as the raising final
    /// transfer's selector. The compile-time question is <see cref="EcState.EnabledChecks"/>, asked once here. The scope is
    /// the ONE save/set/restore every statement guard opens (<see cref="EcEmitter.OpenGateFlags"/>), so a USE BEFORE
    /// REPORTING procedure the engine runs between two groups starts from its own baseline and the flags stand again for
    /// the next compose. A statement whose line enables none of them emits the bare call.</summary>
    private void EmitPresenting(Action emitCalls)
    {
        var enabled = ecState.EnabledChecks;
        if (enabled == SizeChecks.None) { emitCalls(); return; }
        string[] flags = [.. EcState.SizeCheckRows.Where(row => (enabled & row.Bit) != 0).Select(row => row.Flag)];
        using (ec.OpenGateFlags(flags))
        using (ctx.Writer.Block("try"))
            emitCalls();
    }

    /// <summary>SUPPRESS PRINTING (§2023:14.9.45): name the group of the enclosing USE BEFORE REPORTING procedure
    /// (resolved at bind, <see cref="BoundSuppress.Group"/>) to its report's engine, which inhibits the CURRENT
    /// instance of that group only when the statement executes during that group's own hook (GR1/GR2; kb/Work
    /// PB1186) — printing, page advance, NEXT GROUP and LINE-COUNTER changes, but NOT the end-of-group sum reset.
    /// The argument is the group's ordinal in its report description: the <c>ReportGroup.Index</c> that
    /// <see cref="EmitReportConstruction"/>'s AddGroup order assigns and the §2023:14.9.49.4 GR4 selector switches on.</summary>
    public void EmitSuppress(BoundSuppress s) =>
        ctx.Writer.Line($"{Engine(s.Report)}.SuppressPrinting({s.Report.Groups.IndexOf(s.Group)});   "
            + $"// §2023:14.9.45.4 GR1 — {s.Group.Name ?? "(unnamed group)"}");
}
