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
/// <para>Stages one (format validation), three (content validation) and five (error indication, EC-VALIDATE-FORMAT and EC-VALIDATE-CONTENT) are
/// built. The internal indicator of an element is one C# local assigned the initial valid value at the start of the statement; each stage that finds
/// the element invalid adds its kind as a bit, so an element inside a table's loop keeps, in one local, which kinds any of its occurrences took, which
/// is all stage five asks ("If any of these internal indicators is set to invalid on format…"). An occurrence takes one kind at most (GR5: "An
/// indicator is set to indicate an error only if it is in its initial valid state"): stage three checks an elementary occurrence only when its
/// stage-one test holds ("An elementary item that is invalid on format does not undergo a content check"), asked again of the same content, which no
/// stage changes (GR5, GR9). The statement changes no content of the operand (GR5: "the content of the invalid data item does not change"), so with
/// the conditions' checking off and no DESTINATION clause among its elements it has no effect and emits nothing.</para></summary>
internal sealed class ValidateEmitter(EmitContext ctx, ConditionRenderer cond, EcEmitter ec, MoveEmitter move, InitializeEmitter initialize)
{
    /// <summary>The initial valid value of an element's internal indicator (§2023:14.9.50.4 GR5).</summary>
    private const int Valid = 0;

    /// <summary>"invalid on format" (§2023:14.9.50.4 GR5), the indicator's format bit.</summary>
    private const int InvalidOnFormat = 1;

    /// <summary>"invalid on content" (§2023:14.9.50.4 GR5), the indicator's content bit.</summary>
    private const int InvalidOnContent = 2;

    private const string FormatEc = "EC-VALIDATE-FORMAT";

    private const string ContentEc = "EC-VALIDATE-CONTENT";

    public void Emit(BoundValidate v)
    {
        var w = ctx.Writer;
        bool raisesFormat = ec.EnabledHere(FormatEc);
        bool raisesContent = ec.EnabledHere(ContentEc) && v.Elements().Any(e => e.ContentValid is not null);
        bool distributes = v.Elements().Any(e => e.Distributes);
        if (!raisesFormat && !raisesContent && !distributes)
        {
            w.Line("// VALIDATE: no exception-name of the facility is enabled at this statement and no element has a DESTINATION clause, so no stage has an effect (ISO §2023:14.9.50.4 GR5, GR6 e)");
            return;
        }

        if (!v.Elements().Any())
        {
            w.Line("// VALIDATE: no element of the operand has a check, so no stage applies and none is raised (ISO §2023:14.9.50.4 GR4)");
            return;
        }

        int id = ctx.Names.NextEc();
        var indicators = new Dictionary<ValidateElement, string>(ReferenceEqualityComparer.Instance);
        foreach (var element in v.Elements().Where(e => raisesFormat && e.FormatValid is not null || raisesContent && e.ContentValid is not null))
        {
            string indicator = $"__vi{id}_{indicators.Count}";
            indicators[element] = indicator;
            w.Line($"int {indicator} = {Valid};   // internal indicator, initially valid (ISO §2023:14.9.50.4 GR5)");
        }

        // §2002:14.8.46.3 GR7 c: a table's occurrence count is fixed at stage one "for this and all subsequent stages", so a stage-two move into
        // the DEPENDING item cannot change it. A loop at the operand's top level is counted once here; a nested one at each entry to it.
        var counts = new Dictionary<ValidateLoop, string>(ReferenceEqualityComparer.Instance);
        if (distributes)
            foreach (var step in v.Steps)
            {
                if (step.Accept(TopLevelLoop.Instance) is not { } loop) continue;
                string count = $"__vn{id}_{counts.Count}";
                counts[loop] = count;
                w.Line($"long {count} = {PlaceRenderer.OccurrenceCount(loop.Count)};   // the occurrences every stage processes (§2002:14.8.46.3 GR7c)");
            }

        // Stage one — format validation (GR6 a): every element with a PICTURE, SIGN or USAGE check, in definition order, and the default value of
        // every element stage two can move (§2002:13.16.16.3 GR1-GR3).
        w.Line("// VALIDATE — stage one, format validation (ISO §2023:14.9.50.4 GR6 a; §2002:14.8.46.3 GR6a)");
        Walk(v.Steps, new FormatStage(ctx, cond, indicators, initialize, move), counts);

        if (distributes)
        {
            // Stage two — input distribution (GR6 b): each DESTINATION clause's moves, in definition order (§2002:13.16.17.3 GR1-GR6).
            w.Line("// VALIDATE — stage two, input distribution (§2002:14.8.46.3 GR6b; §2002:13.16.17.3)");
            Walk(v.Steps, new DistributionStage(ctx, cond, move), counts);
        }

        if (raisesContent)
        {
            // Stage three — content validation (GR6 c): each element's CLASS tests and content-validation entries, in definition order (a
            // subordinate before its group, §2002:14.8.46.3 GR6c). An elementary occurrence invalid on format is not checked (GR5).
            w.Line("// VALIDATE — stage three, content validation (ISO §2023:14.9.50.4 GR6 c; §2002:14.8.46.3 GR6c)");
            Walk(v.Steps, new ElementStage(e =>
            {
                if (e.ContentValid is not { } content || !indicators.TryGetValue(e, out var indicator)) return;
                string invalid = e.FormatValid is { } format ? $"({cond.Render(format)}) && !({cond.Render(content)})" : $"!({cond.Render(content)})";
                w.Line($"if ({invalid}) {indicator} |= {InvalidOnContent};   // invalid on content; the content is unchanged (GR5)");
            }), counts);
        }

        if (indicators.Count == 0) return;
        // Stage five — error indication (GR6 e): "If any of these internal indicators is set to invalid on format, an EC-VALIDATE-FORMAT exception
        // condition is set to exist, if any of these internal indicators is set to invalid on content, an EC-VALIDATE-CONTENT exception condition is
        // set to exist". Both are nonfatal, so execution continues as if each had not been set (GR6), and each is raised in that order.
        w.Line("// VALIDATE — stage five, error indication (ISO §2023:14.9.50.4 GR6e)");
        string any = string.Join(" | ", indicators.Values);
        if (raisesFormat)
            using (w.Block($"if ((({any}) & {InvalidOnFormat}) != 0)"))
                ec.EmitConditionRaise(FormatEc, "VALIDATE: an element is invalid on format (ISO §2023:14.9.50.4 GR6e)");
        if (raisesContent)
            using (w.Block($"if ((({any}) & {InvalidOnContent}) != 0)"))
                ec.EmitConditionRaise(ContentEc, "VALIDATE: an element is invalid on content (ISO §2023:14.9.50.4 GR6e)");
    }

    /// <summary>A stage whose rendering of one element is the given action.</summary>
    private sealed class ElementStage(Action<ValidateElement> render) : IValidateElementStage
    {
        public void Element(ValidateElement e) => render(e);
    }

    /// <summary>One stage over the steps, through the generated exhaustive step visitor: a new kind of step is a compile error here,
    /// never a step whose test is left out. A loop renders once for every stage, over the count stage one fixed when <paramref name="counts"/> holds it.</summary>
    private void Walk(IReadOnlyList<ValidateStep> steps, IValidateElementStage stage, Dictionary<ValidateLoop, string> counts)
    {
        var walker = new StageWalker(ctx, stage, counts);
        foreach (var step in steps) step.Accept(walker);
    }

    /// <summary>The step itself when it is a loop, else null: the generated exhaustive visitor makes a new kind of step a compile error here,
    /// where a type filter over the steps would pass it in silence.</summary>
    private sealed class TopLevelLoop : IValidateStepVisitor<ValidateLoop?>
    {
        public static readonly TopLevelLoop Instance = new();
        public ValidateLoop? Visit(ValidateElement e) => null;
        public ValidateLoop? Visit(ValidateLoop l) => l;
    }

    /// <summary>What one stage renders for one element.</summary>
    private interface IValidateElementStage
    {
        void Element(ValidateElement e);
    }

    private sealed class StageWalker(EmitContext ctx, IValidateElementStage stage, Dictionary<ValidateLoop, string> counts) : IValidateStepVisitor<bool>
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
            string count = counts.TryGetValue(l, out var held) ? held : PlaceRenderer.OccurrenceCount(l.Count);
            using (w.Block($"for (long {i} = 1; {i} <= {count}; {i}++)"))
                foreach (var step in l.Body) step.Accept(this);
            return false;
        }
    }

    /// <summary>Stage one for one element: its format test, the first stage, so an occurrence that fails it was valid until now (GR5 NOTE: "An
    /// indicator is set to indicate an error only if it is in its initial valid state"), and the default value stages two and three may read
    /// (§2002:14.8.46.3 GR6 a, last paragraph: "A default value is established for each data item to which the circumstances defined under
    /// 13.16.16, DEFAULT clause apply").</summary>
    private sealed class FormatStage(EmitContext ctx, ConditionRenderer cond, Dictionary<ValidateElement, string> indicators,
        InitializeEmitter initialize, MoveEmitter move) : IValidateElementStage
    {
        public void Element(ValidateElement e)
        {
            if (e.FormatValid is { } format && indicators.TryGetValue(e, out var indicator))
                ctx.Writer.Line($"if (!({cond.Render(format)})) {indicator} |= {InvalidOnFormat};   // invalid on format; the content is unchanged (GR5)");
            if (e.DefaultFromClause is { } fromClause) move.Emit(fromClause);
            if (e.DefaultInitialize is { } init) initialize.Emit(init);
        }
    }

    /// <summary>Stage two for one element (§2002:13.16.17.3): the item's default value when one is established and DEFAULT NONE is not specified
    /// (GR3), nothing when it is (GR4), and otherwise the item's content (GR2), moved to each identifier-1 in the order written (GR6).</summary>
    private sealed class DistributionStage(EmitContext ctx, ConditionRenderer cond, MoveEmitter move) : IValidateElementStage
    {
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
