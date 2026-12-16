// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The VALIDATE statement emitter (ISO/IEC 1989:2002 §14.8.46; §2023:14.9.50; docs/rearchitecture/DESIGN-validate-facility.md). It lays out
/// the five stages of §2023:14.9.50.4 GR4 as passes over the ONE element list the binder expanded (<see cref="BoundValidate.Steps"/>): "Each stage is
/// executed for all the elements of the operand before each next stage", so a stage is a pass over every element and never a pass per element.
/// Each stage's TEST is a bound condition the one condition renderer renders; the emitter owns only the internal indicator (GR5) and the order.
/// <para>Stage two (input distribution) moves each DESTINATION clause's sending value, the item or the default stage one
/// established in its temporary, and runs whether or not any exception checking is enabled: it changes the receivers.</para>
/// <para>Stages one (format validation), three (content validation), four (relation validation, the INVALID clause) and five (error indication,
/// EC-VALIDATE-FORMAT, EC-VALIDATE-CONTENT and EC-VALIDATE-RELATION) are built. The internal indicator of an element is one C# local assigned the initial valid value at the start of the statement; each stage that finds
/// the element invalid adds its kind as a bit, so an element inside a table's loop keeps, in one local, which kinds any of its occurrences took, which
/// is all stage five asks ("If any of these internal indicators is set to invalid on format…"). An occurrence takes one kind at most (GR5: "An
/// indicator is set to indicate an error only if it is in its initial valid state"): stage three checks an elementary occurrence only when its
/// stage-one test holds ("An elementary item that is invalid on format does not undergo a content check"), asked again of the same content, which no
/// stage changes (GR5, GR9), and stage four only when the occurrence is still valid ("a data item that is invalid on content does not
/// undergo a relation check"): its indicator for an element outside every loop, stage three's answer recorded per occurrence for an element of a
/// table, so a function a content check activates runs once. The statement changes no content of the operand (GR5: "the content of the invalid data item does not change"), so with
/// the conditions' checking off, no condition that activates a function (§2023:8.4.3.2.4 GR1) and no DESTINATION clause among its elements it has no
/// effect and emits nothing.</para></summary>
internal sealed class ValidateEmitter(EmitContext ctx, ConditionRenderer cond, EcEmitter ec, MoveEmitter move, InitializeEmitter initialize)
{
    /// <summary>The initial valid value of an element's internal indicator (§2023:14.9.50.4 GR5).</summary>
    private const int Valid = 0;

    /// <summary>"invalid on format" (§2023:14.9.50.4 GR5), the indicator's format bit.</summary>
    private const int InvalidOnFormat = 1;

    /// <summary>"invalid on content" (§2023:14.9.50.4 GR5), the indicator's content bit.</summary>
    private const int InvalidOnContent = 2;

    /// <summary>"invalid on relation" (§2023:14.9.50.4 GR5), the indicator's relation bit.</summary>
    private const int InvalidOnRelation = 4;

    private const string FormatEc = "EC-VALIDATE-FORMAT";

    private const string ContentEc = "EC-VALIDATE-CONTENT";

    private const string RelationEc = "EC-VALIDATE-RELATION";

    public void Emit(BoundValidate v)
    {
        var w = ctx.Writer;
        bool anyContent = v.Elements().Any(e => e.ContentValid is not null), anyRelation = v.Elements().Any(e => e.RelationInvalid is not null);
        bool raisesFormat = ec.EnabledHere(FormatEc);
        bool raisesContent = ec.EnabledHere(ContentEc) && anyContent;
        bool raisesRelation = ec.EnabledHere(RelationEc) && anyRelation;
        bool distributes = v.Elements().Any(e => e.Distributes);
        // The stages run whenever they have an effect (GR4: "Each stage is executed for all the elements of the operand before each next stage"):
        // an exception condition stage five sets, or a function or method a condition they evaluate activates (§2023:8.4.3.2.4 GR1), which is an
        // effect whatever the checking. With neither, stages one, three and four change nothing (GR5) and are left out.
        bool checks = raisesFormat || raisesContent || raisesRelation || v.Activates;
        if (!checks && !distributes)
        {
            w.Line("// VALIDATE: no exception-name of the facility is enabled at this statement, no condition it evaluates activates a function and no element has a DESTINATION clause, so no stage has an effect (ISO §2023:14.9.50.4 GR5, GR6 e)");
            return;
        }

        if (!v.Elements().Any() && !v.Activates)
        {
            w.Line("// VALIDATE: no element of the operand has a check, so no stage applies and none is raised (ISO §2023:14.9.50.4 GR4)");
            return;
        }

        int id = ctx.Names.NextEc();
        var indicators = new Dictionary<ValidateElement, string>(ReferenceEqualityComparer.Instance);
        if (checks)
            foreach (var element in v.Elements().Where(e => e.FormatValid is not null || e.ContentValid is not null || e.RelationInvalid is not null))
            {
                string indicator = $"__vi{id}_{indicators.Count}";
                indicators[element] = indicator;
                w.Line($"int {indicator} = {Valid};   // internal indicator, initially valid (ISO §2023:14.9.50.4 GR5)");
            }
        bool runsContent = checks && anyContent, runsRelation = checks && anyRelation;

        // §2023:14.9.50.4 GR5: "If any data description contains an OCCURS clause, internal indicators are assigned independently to each
        // occurrence of the data item". The one local above records which kinds any occurrence took, all stage five asks; stage four asks, per
        // occurrence, whether that occurrence is still valid after stage three. For an element outside every loop that is its indicator. For an
        // element of a table whose content stage three checked, stage three records each occurrence's answer in walk order and stage four reads them
        // back in the same order (both stages walk the same loops over the same counts, and neither changes the operand, GR5), so the content check,
        // which may activate a function (§2023:8.4.3.2.4 GR1), is evaluated once per occurrence.
        var looped = new HashSet<ValidateElement>(v.Steps.SelectMany(step => step.Accept(TopLevelLoops.Instance)).SelectMany(l => l.Elements()),
            ReferenceEqualityComparer.Instance);
        var stillValid = new Dictionary<ValidateElement, (string Record, string Cursor)>(ReferenceEqualityComparer.Instance);
        if (runsRelation)
            foreach (var element in v.Elements().Where(e => e.ContentValid is not null && e.RelationInvalid is not null && looped.Contains(e)))
            {
                string record = $"__vs{id}_{stillValid.Count}", cursor = $"__vc{id}_{stillValid.Count}";
                stillValid[element] = (record, cursor);
                w.Line($"var {record} = new global::System.Collections.Generic.List<bool>();   // per occurrence: still valid after stage three (GR5)");
                w.Line($"int {cursor} = 0;");
            }

        // §2002:14.8.46.3 GR7 c: a table's occurrence count is fixed at stage one "for this and all subsequent stages", so a stage-two move into
        // the DEPENDING item cannot change it. A loop at the operand's top level (under no other loop) is counted once here; a nested one at each entry to it.
        var counts = new Dictionary<ValidateLoop, string>(ReferenceEqualityComparer.Instance);
        if (distributes)
            foreach (var loop in v.Steps.SelectMany(step => step.Accept(TopLevelLoops.Instance)))
            {
                string count = $"__vn{id}_{counts.Count}";
                counts[loop] = count;
                w.Line($"long {count} = {PlaceRenderer.OccurrenceCount(loop.Count)};   // the occurrences every stage processes (§2002:14.8.46.3 GR7c)");
            }

        // §2023:13.18.41.4 GR5: a PRESENT WHEN clause's condition-2 "is evaluated at the beginning of the execution of the format validation stage", and
        // its answer holds "at this and all subsequent stages", so stage one records it, per occurrence, and every later stage reads the record: a
        // bool outside every loop, else a list in walk order read back by a cursor each later stage resets (each stage walks the same loops over the
        // same counts and enters the same present subjects).
        var presence = new Dictionary<ValidatePresent, (string Record, string? Cursor)>(ReferenceEqualityComparer.Instance);
        foreach (var (present, inLoop) in v.Steps.SelectMany(step => step.Accept(PresentSubjects.Outside)))
        {
            string record = $"__vp{id}_{presence.Count}";
            if (inLoop)
            {
                string cursor = $"__vpc{id}_{presence.Count}";
                presence[present] = (record, cursor);
                w.Line($"var {record} = new global::System.Collections.Generic.List<bool>();   // per occurrence: condition-2 of a PRESENT WHEN clause (§2023:13.18.41.4 GR5)");
                w.Line($"int {cursor} = 0;");
            }
            else
            {
                presence[present] = (record, null);
                w.Line($"bool {record} = false;   // condition-2 of a PRESENT WHEN clause (§2023:13.18.41.4 GR5)");
            }
        }
        var plan = new StagePlan(counts, presence);

        // The default values the later stages read (§2002:13.16.16.3 GR2, GR3): one per element, whatever the occurrence, held in its temporary
        // ahead of stage one, which establishes it where GR1's circumstance holds (each reader asks that per occurrence).
        foreach (var d in v.Defaults)
        {
            if (d.FromClause is { } fromClause) move.Emit(fromClause);
            if (d.Initialize is { } init) initialize.Emit(init);
        }

        // Stage one — format validation (GR6 a): every element with a PICTURE, SIGN or USAGE check, in definition order.
        w.Line("// VALIDATE — stage one, format validation (ISO §2023:14.9.50.4 GR6 a; §2002:14.8.46.3 GR6a)");
        Walk(v.Steps, new FormatStage(ctx, cond, indicators), plan, first: true);

        if (distributes)
        {
            // Stage two — input distribution (GR6 b): each DESTINATION clause's moves, in definition order (§2002:13.16.17.3 GR1-GR6).
            w.Line("// VALIDATE — stage two, input distribution (§2002:14.8.46.3 GR6b; §2002:13.16.17.3)");
            Walk(v.Steps, new DistributionStage(ctx, cond, move), plan, first: false);
        }

        // Stage three runs whenever the stages do and an element has a content check: its answer sets EC-VALIDATE-CONTENT, gates stage four (an
        // element invalid on content does not undergo a relation check, GR5) and activates the functions its WHEN conditions reference; it runs in
        // full before stage four (GR4).
        if (runsContent)
        {
            // Stage three — content validation (GR6 c): each element's CLASS tests and content-validation entries, in definition order except that
            // a subordinate is checked before its group (§2002:14.8.46.3 GR6c: "content validation on the subordinate data item is applied before
            // content validation on the group item"). An elementary occurrence invalid on format is not checked (GR5).
            w.Line("// VALIDATE — stage three, content validation (ISO §2023:14.9.50.4 GR6 c; §2002:14.8.46.3 GR6c)");
            Walk(v.Steps, new ElementStage(GroupOrder.AfterSubordinates, e =>
            {
                if (e.ContentValid is not { } content || !indicators.TryGetValue(e, out var indicator)) return;
                if (stillValid.TryGetValue(e, out var held))
                {
                    // The occurrence's answer, recorded for stage four: the content is checked only when the format test holds (GR5).
                    string valid = e.FormatValid is { } checkedFormat ? $"({cond.Render(checkedFormat)}) && ({cond.Render(content)})" : $"({cond.Render(content)})";
                    string answer = held.Record + "v";
                    w.Line($"bool {answer} = {valid};");
                    string failed = e.FormatValid is { } format1 ? $"!{answer} && ({cond.Render(format1)})" : $"!{answer}";
                    w.Line($"if ({failed}) {indicator} |= {InvalidOnContent};   // invalid on content; the content is unchanged (GR5)");
                    w.Line($"{held.Record}.Add({answer});");
                    return;
                }
                string invalid = e.FormatValid is { } format ? $"({cond.Render(format)}) && !({cond.Render(content)})" : $"!({cond.Render(content)})";
                w.Line($"if ({invalid}) {indicator} |= {InvalidOnContent};   // invalid on content; the content is unchanged (GR5)");
            }), plan, first: false);
        }

        if (runsRelation)
        {
            // Stage four — relation validation (GR6 d): each element's INVALID clauses, a subordinate before its group (§2002:14.8.46.3 GR6d:
            // "relation validation on the subordinate data item is applied before relation validation on the group item"). The clause takes effect
            // only while the indicator is still valid (§2023:13.18.31.4 GR2): an occurrence invalid on format or on content is not checked (GR5).
            w.Line("// VALIDATE — stage four, relation validation (ISO §2023:14.9.50.4 GR6 d; §2002:14.8.46.3 GR6d)");
            Walk(v.Steps, new ElementStage(GroupOrder.AfterSubordinates, e =>
            {
                if (e.RelationInvalid is not { } relation || !indicators.TryGetValue(e, out var indicator)) return;
                var invalid = new List<string>(3);
                if (stillValid.TryGetValue(e, out var held))
                    invalid.Add($"{held.Record}[{held.Cursor}++]");   // first, so every occurrence advances the cursor
                else if (!looped.Contains(e))
                    invalid.Add($"{indicator} == {Valid}");   // its own indicator: stage one set its format bit, stage three its content bit
                else if (e.FormatValid is { } format)
                    invalid.Add($"({cond.Render(format)})");   // an occurrence with no content check: its format test, asked again of unchanged content
                invalid.Add($"({cond.Render(relation)})");
                w.Line($"if ({string.Join(" && ", invalid)}) {indicator} |= {InvalidOnRelation};   // invalid on relation; the content is unchanged (GR5)");
            }), plan, first: false);
        }

        if (indicators.Count == 0) return;
        // Stage five — error indication (GR6 e): "If any of these internal indicators is set to invalid on format, an EC-VALIDATE-FORMAT exception
        // condition is set to exist, if any of these internal indicators is set to invalid on content, an EC-VALIDATE-CONTENT exception condition is
        // set to exist, and if any of these internal indicators is set to invalid on relation, an EC-VALIDATE-RELATION exception condition is set to
        // exist". Each is nonfatal, so execution continues as if each had not been set (GR6), and each is raised in that order.
        w.Line("// VALIDATE — stage five, error indication (ISO §2023:14.9.50.4 GR6e)");
        string any = string.Join(" | ", indicators.Values);
        if (raisesFormat)
            using (w.Block($"if ((({any}) & {InvalidOnFormat}) != 0)"))
                ec.EmitConditionRaise(FormatEc, "VALIDATE: an element is invalid on format (ISO §2023:14.9.50.4 GR6e)");
        if (raisesContent)
            using (w.Block($"if ((({any}) & {InvalidOnContent}) != 0)"))
                ec.EmitConditionRaise(ContentEc, "VALIDATE: an element is invalid on content (ISO §2023:14.9.50.4 GR6e)");
        if (raisesRelation)
            using (w.Block($"if ((({any}) & {InvalidOnRelation}) != 0)"))
                ec.EmitConditionRaise(RelationEc, "VALIDATE: an element is invalid on relation (ISO §2023:14.9.50.4 GR6e)");
    }

    /// <summary>A stage whose rendering of one element is the given action, taking a group where <paramref name="order"/> says.</summary>
    private sealed class ElementStage(GroupOrder order, Action<ValidateElement> render) : IValidateElementStage
    {
        public GroupOrder Order => order;
        public void Element(ValidateElement e) => render(e);
    }

    /// <summary>Where a stage takes a group that is an element of its own (<see cref="ValidateGroup"/>) against its subordinates.</summary>
    private enum GroupOrder
    {
        /// <summary>Definition order: the group, then its subordinates (stages one and two).</summary>
        BeforeSubordinates,

        /// <summary>Every subordinate before the group (stage three, §2002:14.8.46.3 GR6c; stage four, GR6d).</summary>
        AfterSubordinates,
    }

    /// <summary>One stage over the steps, through the generated exhaustive step visitor: a new kind of step is a compile error here,
    /// never a step whose test is left out. A loop renders once for every stage, over the count stage one fixed when the plan holds it; a present
    /// subject is evaluated by the <paramref name="first"/> stage, stage one, and read back by every later one (<see cref="StagePlan.Presence"/>).</summary>
    private void Walk(IReadOnlyList<ValidateStep> steps, IValidateElementStage stage, StagePlan plan, bool first)
    {
        if (!first)
            foreach (var (_, cursor) in plan.Presence.Values)
                if (cursor is not null) ctx.Writer.Line($"{cursor} = 0;");
        var walker = new StageWalker(ctx, cond, stage, plan, first);
        foreach (var step in steps) step.Accept(walker);
    }

    /// <summary>What every stage's walk shares: the occurrence counts stage one fixed (§2002:14.8.46.3 GR7c), and the record of each PRESENT WHEN
    /// clause's answer with its read cursor, null for a subject outside every loop.</summary>
    private sealed record StagePlan(Dictionary<ValidateLoop, string> Counts, Dictionary<ValidatePresent, (string Record, string? Cursor)> Presence);

    /// <summary>The present subjects (<see cref="ValidatePresent"/>) of a step, each with whether a loop encloses it, through the exhaustive visitor.</summary>
    private sealed class PresentSubjects(bool inLoop) : IValidateStepVisitor<IEnumerable<(ValidatePresent Present, bool InLoop)>>
    {
        public static readonly PresentSubjects Outside = new(false);
        private static readonly PresentSubjects Inside = new(true);
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidateElement e) => [];
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidateLoop l) => l.Body.SelectMany(step => step.Accept(Inside));
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidateGroup g) => g.Members.SelectMany(step => step.Accept(this));
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidatePresent p) => [(p, inLoop), .. p.Body.SelectMany(step => step.Accept(this))];
    }

    /// <summary>The loops of a step that no other loop encloses: the step itself when it is a loop, a group's members' own, else none. The generated
    /// exhaustive visitor makes a new kind of step a compile error here, where a type filter over the steps would pass it in silence.</summary>
    private sealed class TopLevelLoops : IValidateStepVisitor<IEnumerable<ValidateLoop>>
    {
        public static readonly TopLevelLoops Instance = new();
        public IEnumerable<ValidateLoop> Visit(ValidateElement e) => [];
        public IEnumerable<ValidateLoop> Visit(ValidateLoop l) => [l];
        public IEnumerable<ValidateLoop> Visit(ValidateGroup g) => g.Members.SelectMany(step => step.Accept(this));
        public IEnumerable<ValidateLoop> Visit(ValidatePresent p) => p.Body.SelectMany(step => step.Accept(this));
    }

    /// <summary>What one stage renders for one element, and where it takes a group against its subordinates.</summary>
    private interface IValidateElementStage
    {
        GroupOrder Order { get; }
        void Element(ValidateElement e);
    }

    private sealed class StageWalker(EmitContext ctx, ConditionRenderer cond, IValidateElementStage stage, StagePlan plan, bool first)
        : IValidateStepVisitor<bool>
    {
        public bool Visit(ValidateElement e)
        {
            stage.Element(e);
            return false;
        }

        public bool Visit(ValidateLoop l)
        {
            var w = ctx.Writer;
            string i = LocalNames.Of(l.Var);
            string count = plan.Counts.TryGetValue(l, out var held) ? held : PlaceRenderer.OccurrenceCount(l.Count);
            using (w.Block($"for (long {i} = 1; {i} <= {count}; {i}++)"))
                foreach (var step in l.Body) step.Accept(this);
            return false;
        }

        public bool Visit(ValidateGroup g)
        {
            if (stage.Order is GroupOrder.BeforeSubordinates) stage.Element(g.Group);
            foreach (var step in g.Members) step.Accept(this);
            if (stage.Order is GroupOrder.AfterSubordinates) stage.Element(g.Group);
            return false;
        }

        /// <summary>A present subject: stage one evaluates condition-2 and records the answer (§2023:13.18.41.4 GR5); every stage processes the subject
        /// and its subordinates only where it is true (GR5 a, b).</summary>
        public bool Visit(ValidatePresent p)
        {
            var w = ctx.Writer;
            var (record, cursor) = plan.Presence[p];
            string present;
            if (!first) present = cursor is null ? record : $"{record}[{cursor}++]";
            else if (cursor is null)
            {
                w.Line($"{record} = {cond.Render(p.Present)};   // PRESENT WHEN condition-2, evaluated at the beginning of format validation (§2023:13.18.41.4 GR5)");
                present = record;
            }
            else
            {
                present = record + "t";
                w.Line($"bool {present} = {cond.Render(p.Present)};   // PRESENT WHEN condition-2, evaluated at the beginning of format validation (§2023:13.18.41.4 GR5)");
                w.Line($"{record}.Add({present});");
            }
            using (w.Block($"if ({present})"))
                foreach (var step in p.Body) step.Accept(this);
            return false;
        }
    }

    /// <summary>Stage one for one element: its format test, the first stage, so an occurrence that fails it was valid until now (GR5 NOTE: "An
    /// indicator is set to indicate an error only if it is in its initial valid state"). The default values it establishes (§2002:14.8.46.3 GR6 a,
    /// last paragraph) are held ahead of it (<see cref="BoundValidate.Defaults"/>).</summary>
    private sealed class FormatStage(EmitContext ctx, ConditionRenderer cond, Dictionary<ValidateElement, string> indicators) : IValidateElementStage
    {
        public GroupOrder Order => GroupOrder.BeforeSubordinates;

        public void Element(ValidateElement e)
        {
            if (e.FormatValid is { } format && indicators.TryGetValue(e, out var indicator))
                ctx.Writer.Line($"if (!({cond.Render(format)})) {indicator} |= {InvalidOnFormat};   // invalid on format; the content is unchanged (GR5)");
        }
    }

    /// <summary>Stage two for one element (§2002:13.16.17.3): the item's default value when one is established and DEFAULT NONE is not specified
    /// (GR3), nothing when it is (GR4), and otherwise the item's content (GR2), moved to each identifier-1 in the order written (GR6).</summary>
    private sealed class DistributionStage(EmitContext ctx, ConditionRenderer cond, MoveEmitter move) : IValidateElementStage
    {
        public GroupOrder Order => GroupOrder.BeforeSubordinates;

        public void Element(ValidateElement e)
        {
            if (e.FromActual is not { } fromActual) return;
            var w = ctx.Writer;
            if (e.DefaultApplies is not { } applies)
            {
                foreach (var m in fromActual) move.Emit(m);
                return;
            }
            using (w.Block($"if ({cond.Render(applies)})"))
            {
                if (e.FromDefault is { } fromDefault) foreach (var m in fromDefault) move.Emit(m);
                else w.Line("// DEFAULT NONE: a default is established, so the receivers are unchanged (§2002:13.16.17.3 GR4)");
            }
            using (w.Block("else"))
                foreach (var m in fromActual) move.Emit(m);
        }
    }
}
