// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using static WiseOwl.Cobol.Lowering.Emit.EmitText;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The VALIDATE statement emitter (ISO/IEC 1989:2002 §14.8.46; §2023:14.9.50; docs/rearchitecture/DESIGN-validate-facility.md). It lays out
/// the five stages of §2023:14.9.50.4 GR4 as passes over the ONE element list the binder expanded (<see cref="BoundValidate.Steps"/>): "Each stage is
/// executed for all the elements of the operand before each next stage", so a stage is a pass over every element and never a pass per element.
/// Each stage's TEST is a bound condition the one condition renderer renders; the emitter owns only the internal indicator (GR5) and the order.
/// <para>Stage two (input distribution) moves each DESTINATION clause's sending value, the item or the default stage one
/// established in its temporary, and runs whether or not any exception checking is enabled: it changes the receivers.</para>
/// <para>Stages one (format validation), three (content validation), four (relation validation, the INVALID clause) and five (error indication:
/// EC-VALIDATE-FORMAT, EC-VALIDATE-CONTENT and EC-VALIDATE-RELATION, then the VALIDATE-STATUS clauses) are built. The internal indicator of an element is one C# local assigned the initial valid value at the start of the statement; each stage that finds
/// the element invalid adds its kind as a bit, so an element inside a table's loop keeps, in one local, which kinds any of its occurrences took, which
/// is all stage five asks ("If any of these internal indicators is set to invalid on format…"). An occurrence takes one kind at most (GR5: "An
/// indicator is set to indicate an error only if it is in its initial valid state"): stage three checks an elementary occurrence only when its
/// stage-one test holds ("An elementary item that is invalid on format does not undergo a content check"), asked again of the same content, which no
/// stage changes (GR5, GR9), and stage four only when the occurrence is still valid ("a data item that is invalid on content does not
/// undergo a relation check"): its indicator for an element outside every loop, stage three's answer recorded per occurrence for an element of a
/// table, so a function a content check activates runs once. The statement changes no content of the operand (GR5: "the content of the invalid data item does not change"), so with
/// the conditions' checking off, no condition that activates a function (§2023:8.4.3.2.4 GR1) and no DESTINATION clause among its elements it has no
/// effect and emits nothing.</para>
/// <para>An element a VALIDATE-STATUS clause names (<see cref="ValidateStatusMark"/>) has an indicator per occurrence besides: an int when it lies in
/// no table, else a dictionary keyed by its occurrence numbers, holding the kinds of every element at or below it at that occurrence (GR6 e: a group is
/// invalid on a kind a subordinate is). Stage one reaching the occurrence makes it valid; an occurrence it does not reach keeps "a unique value
/// signifying not processed" (GR5), and one outside the operand (identifier-1 pins another occurrence of a table above it) is not referenced by the
/// statement at all (§2023:13.18.62.4 GR6).</para></summary>
internal sealed class ValidateEmitter(EmitContext ctx, ConditionRenderer cond, NumericRenderer num, EcEmitter ec, MoveEmitter move, InitializeEmitter initialize,
    SequentialIoEmitter io, PlaceTable places)
{
    /// <summary>The initial valid value of an element's internal indicator (§2023:14.9.50.4 GR5).</summary>
    private const int Valid = 0;

    /// <summary>"invalid on format" (§2023:14.9.50.4 GR5), the indicator's format bit.</summary>
    private const int InvalidOnFormat = 1;

    /// <summary>"invalid on content" (§2023:14.9.50.4 GR5), the indicator's content bit.</summary>
    private const int InvalidOnContent = 2;

    /// <summary>"invalid on relation" (§2023:14.9.50.4 GR5), the indicator's relation bit.</summary>
    private const int InvalidOnRelation = 4;

    /// <summary>"a unique value signifying not processed" (§2023:14.9.50.4 GR5): an occurrence of an element a VALIDATE-STATUS clause names that the
    /// statement did not process, "neither valid nor invalid" to the clause (§2023:13.18.62.4 GR7).</summary>
    private const int NotProcessed = -1;

    /// <summary>An occurrence of an element a VALIDATE-STATUS clause names that is no element of this statement's operand: identifier-1 is another
    /// occurrence of a table above it, so the clause does not reference it (§2023:13.18.62.4 GR6).</summary>
    private const int NotAnElement = -2;

    private const string FormatEc = "EC-VALIDATE-FORMAT";

    private const string ContentEc = "EC-VALIDATE-CONTENT";

    private const string RelationEc = "EC-VALIDATE-RELATION";

    private const string VaryingEc = "EC-VALIDATE-VARYING";

    /// <summary>Whether the statement being emitted wrote a jump to its end label: a raise of EC-VALIDATE-VARYING, which makes the statement
    /// unsuccessful (<see cref="SetCounter"/>), or a RESUME NEXT STATEMENT out of stage five's declarative (<see cref="EmitStageFive"/>); so the label
    /// is written.</summary>
    private bool _endReached;

    /// <summary>Puts back the record a statement filled with spaces for its stages (§2023:14.9.50.4 GR8), before anything outside the statement can
    /// read it: stage five's declaratives, a raise of EC-VALIDATE-VARYING, the statement's end; null when the statement fills none.</summary>
    private Action? _restoreRecord;

    /// <summary>The indicator of each element a VALIDATE-STATUS clause names (<see cref="ValidateStatusTarget"/>), by its local's name.</summary>
    private readonly Dictionary<ValidateStatusTarget, string> _targets = new(ReferenceEqualityComparer.Instance);

    /// <summary>The indicators, at the occurrence being walked, of the marked elements that enclose the walk's position (<see cref="Mark"/>): each kind an
    /// element below them takes is added to them too (<see cref="Flag"/>).</summary>
    private readonly List<string> _marks = [];

    public void Emit(BoundValidate v)
    {
        var w = ctx.Writer;
        bool anyContent = v.Elements().Any(e => e.ContentValid is not null), anyRelation = v.Elements().Any(e => e.RelationInvalid is not null);
        bool raisesFormat = ec.EnabledHere(FormatEc);
        bool raisesContent = ec.EnabledHere(ContentEc) && anyContent;
        bool raisesRelation = ec.EnabledHere(RelationEc) && anyRelation;
        bool distributes = v.Elements().Any(e => e.Distributes);
        // A VARYING counter's expression that may be noninteger raises EC-VALIDATE-VARYING where it is evaluated (§2023:13.18.64.4 GR6).
        bool raisesVarying = ec.EnabledHere(VaryingEc)
            && v.Steps.SelectMany(step => step.Loops()).Any(l => l.Counters.Any(c => c.From is not null || c.By is not null));
        // The stages run whenever they have an effect (GR4: "Each stage is executed for all the elements of the operand before each next stage"):
        // an exception condition stage five sets, or a function or method a condition or a VARYING counter's expression activates
        // (§2023:8.4.3.2.4 GR1), which is an effect whatever the checking, or a noninteger VARYING value. With none, stages one, three and four
        // change nothing (GR5) and are left out.
        // A VALIDATE-STATUS clause naming an element is an effect of its own (§2023:13.18.62.4 GR4, GR6), whatever the checking.
        bool checks = raisesFormat || raisesContent || raisesRelation || raisesVarying || v.Activates || v.Statuses.Count > 0;
        if (!checks && !distributes)
        {
            w.Line("// VALIDATE: no exception-name of the facility is enabled at this statement, no condition it evaluates activates a function and no element has a DESTINATION clause, so no stage has an effect (ISO §2023:14.9.50.4 GR5, GR6 e)");
            return;
        }

        if (!v.Elements().Any() && !v.Activates && v.Statuses.Count == 0)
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

        // The indicators of the elements the VALIDATE-STATUS clauses name, per occurrence (GR5: "assigned independently to each occurrence"), each not
        // processed until stage one reaches the occurrence.
        _targets.Clear();
        foreach (var target in v.Statuses.SelectMany(e => e.Clauses).SelectMany(c => c.For).Select(r => r.Target))
        {
            if (_targets.ContainsKey(target)) continue;
            string indicator = $"__vt{id}_{_targets.Count}";
            _targets[target] = indicator;
            int dimensions = target.Item.Item.SubscriptArity;
            w.Line(dimensions == 0
                ? $"int {indicator} = {NotProcessed};   // the internal indicator of an element a VALIDATE-STATUS clause names (ISO §2023:14.9.50.4 GR5)"
                : $"var {indicator} = new global::System.Collections.Generic.Dictionary<{KeyType(dimensions)}, int>();   // per occurrence processed: the internal "
                    + "indicator of an element a VALIDATE-STATUS clause names (ISO §2023:14.9.50.4 GR5)");
        }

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

        // §2023:14.9.50.4 GR7c: the DEPENDING item "is evaluated as soon as the clause is encountered during the format validation stage", and the
        // value "establishes, for this and all subsequent stages of processing of the current VALIDATE statement, the number of occurrences". So
        // stage one reads a variable count where its walk meets the table (never ahead of it: a table under a PRESENT WHEN subject that is absent
        // is not met, and a condition stage one evaluates first may change the item), and every later stage reads what stage one held, whatever a
        // stage-two move or an activated function did to the DEPENDING item since. A table outside every loop is met at most once per stage and
        // holds one count; a table inside a loop is met once per occurrence of the loop and holds a list read back by a cursor, in walk order. A
        // fixed count needs no hold, and with stage one the only stage none is needed. An occurs-depending table's count is the statement's own hold
        // (ValidateLoop.Hold, which stage one fills where it meets the table), so the counts held here are the dynamic-capacity tables'.
        bool laterStages = distributes || runsContent || runsRelation;
        var counts = new Dictionary<ValidateLoop, (string Record, string? Cursor)>(ReferenceEqualityComparer.Instance);
        if (laterStages)
        {
            var outer = new HashSet<ValidateLoop>(v.Steps.SelectMany(step => step.Accept(TopLevelLoops.Instance)), ReferenceEqualityComparer.Instance);
            foreach (var loop in v.Steps.SelectMany(step => step.Loops()).Where(l => l.Count is AllCount.Capacity))
            {
                string record = $"__vn{id}_{counts.Count}";
                if (outer.Contains(loop))
                {
                    counts[loop] = (record, null);
                    w.Line($"long {record} = 0;   // the occurrences every stage processes, read by stage one (§2023:14.9.50.4 GR7c)");
                }
                else
                {
                    string cursor = $"__vnc{id}_{counts.Count}";
                    counts[loop] = (record, cursor);
                    w.Line($"var {record} = new global::System.Collections.Generic.List<long>();   // per entry to the table: its occurrences, read by stage one (§2023:14.9.50.4 GR7c)");
                    w.Line($"int {cursor} = 0;");
                }
            }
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
        // The statement's end. A raise of EC-VALIDATE-VARYING ends the statement, which is unsuccessful (§2023:13.18.64.4 GR6): a RESUME NEXT
        // STATEMENT that returns to the raise site leaves it at this label (§2023:14.9.33.4 GR2a). So does one out of stage five's declarative.
        string end = $"__vend{id}";
        string? unsuccessful = raisesVarying ? end : null;
        _endReached = false;
        var plan = new StagePlan(counts, presence, (counters, occurrence) => EstablishCounters(counters, occurrence, unsuccessful), Establish, Mark);

        // The number of occurrences of the occurs-depending table identifier-1 holds, held from the DEPENDING item as the statement begins, so every
        // reference made before stage one meets the table reads a value the statement holds (§2023:14.9.50.4 GR7 c; BoundValidate.Counts).
        if (v.Counts.Count > 0) w.Line(cond.StepsText(v.Counts).TrimEnd('\n'));

        // The default values the later stages read (§2002:13.16.16.3 GR2, GR3): one per element, whatever the occurrence, held in its temporary
        // ahead of stage one, which establishes it where GR1's circumstance holds (each reader asks that per occurrence).
        Establish(v.Defaults);

        // §2023:14.9.50.4 GR8: identifier-1 in a record of a RECORD VARYING ... DEPENDING file is "processed by the VALIDATE statement as though filled
        // or extended on the right, as applicable, by spaces" beyond the record length the DEPENDING item holds. The statement changes no content
        // (GR5), so the record is filled for the stages and its own image put back before anything outside the statement reads it.
        _restoreRecord = null;
        if (v.VaryingRecordFile is { } varying && io.VaryingDepending(varying) is { } depending && places.Of(v.Written.Item.Root) is { } fileRecord)
        {
            string saved = $"__vr{id}", length = $"__vrl{id}";
            w.Line($"string {saved} = {PlaceRenderer.GroupImage(fileRecord, "VALIDATE record image of")};   // the record, put back after stage four (GR5)");
            w.Line($"long {length} = (long)({PlaceRenderer.CountRead(depending)});   // the record length the DEPENDING item holds (§2023:13.18.43.4 GR13a)");
            using (w.Block($"if ({length} < {saved}.Length)"))
                w.Node(io.ImageInto(ctx.NodeBuilder, fileRecord, FileDoors.Image(ctx.NodeBuilder, RuntimeApi.FileFilledBeyond(saved, length, varying.ShortRecordFillNational)), storesIntoOwnItem: false));
            _restoreRecord = () =>
            {
                using (w.Block($"if ({length} < {saved}.Length)"))
                    w.Node(io.ImageInto(ctx.NodeBuilder, fileRecord, FileDoors.Image(ctx.NodeBuilder, saved), storesIntoOwnItem: false));
            };
        }

        // Stage one — format validation (GR6 a): every element with a PICTURE, SIGN or USAGE check, in definition order.
        w.Line("// VALIDATE — stage one, format validation (ISO §2023:14.9.50.4 GR6 a; §2002:14.8.46.3 GR6a)");
        Walk(v.Steps, new FormatStage(ctx, cond, indicators, Flag), plan, first: true);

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
                    w.Line($"if ({failed}) {Flag(indicator, InvalidOnContent)}   // invalid on content; the content is unchanged (GR5)");
                    w.Line($"{held.Record}.Add({answer});");
                    return;
                }
                string invalid = e.FormatValid is { } format ? $"({cond.Render(format)}) && !({cond.Render(content)})" : $"!({cond.Render(content)})";
                w.Line($"if ({invalid}) {Flag(indicator, InvalidOnContent)}   // invalid on content; the content is unchanged (GR5)");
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
                w.Line($"if ({string.Join(" && ", invalid)}) {Flag(indicator, InvalidOnRelation)}   // invalid on relation; the content is unchanged (GR5)");
            }), plan, first: false);
        }

        _restoreRecord?.Invoke();
        EmitStageFive(indicators, raisesFormat, raisesContent, raisesRelation, id, end);
        EmitStatuses(v, id);
        if (_endReached) w.Line($"{end}: ;   // the end of the VALIDATE, reached early by a RESUME NEXT STATEMENT (§2023:14.9.33.4 GR2; §2023:14.9.50.4 GR3)");
    }

    /// <summary>Stage five, error indication (§2023:14.9.50.4 GR6e), over the internal indicators of the elements: each condition whose kind an
    /// indicator holds is set to exist, in the order the rule names them, and the FIRST one raised alone selects the exception processing
    /// (§2023:14.9.49.4 GR11; §2002:14.8.45.3 GR11: "The exception condition that is used to determine which USE statement to select is the first one
    /// that occurs in the order of evaluation of the statement that causes the exception to exist"). A later condition is set, and is the last exception
    /// status when the statement ends (§2023:14.6.13.1.1), but runs no declarative and no WHEN phrase, even when the first selects none. It is set after
    /// the selection, so EXCEPTION-STATUS in the declarative names the condition that caused it (§2023:14.6.13.1.1). A RESUME NEXT STATEMENT out of the
    /// declarative leaves the statement at <paramref name="end"/>, past the VALIDATE-STATUS clauses (§2023:14.9.33.4 GR2; §2023:14.9.50.4 GR3); a
    /// declarative that completes normally continues the statement "as if the exception condition had not been set to exist" (§2023:14.9.50.4 GR6).</summary>
    private void EmitStageFive(Dictionary<ValidateElement, string> indicators, bool raisesFormat, bool raisesContent, bool raisesRelation, int id, string end)
    {
        var w = ctx.Writer;
        if (indicators.Count == 0) return;
        // Stage five — error indication (GR6 e): "If any of these internal indicators is set to invalid on format, an EC-VALIDATE-FORMAT exception
        // condition is set to exist, if any of these internal indicators is set to invalid on content, an EC-VALIDATE-CONTENT exception condition is
        // set to exist, and if any of these internal indicators is set to invalid on relation, an EC-VALIDATE-RELATION exception condition is set to
        // exist".
        var raised = new List<(string Ec, int Kind, string Why)>(3);
        if (raisesFormat) raised.Add((FormatEc, InvalidOnFormat, "VALIDATE: an element is invalid on format (ISO §2023:14.9.50.4 GR6e)"));
        if (raisesContent) raised.Add((ContentEc, InvalidOnContent, "VALIDATE: an element is invalid on content (ISO §2023:14.9.50.4 GR6e)"));
        if (raisesRelation) raised.Add((RelationEc, InvalidOnRelation, "VALIDATE: an element is invalid on relation (ISO §2023:14.9.50.4 GR6e)"));
        if (raised.Count == 0) return;
        w.Line("// VALIDATE — stage five, error indication (ISO §2023:14.9.50.4 GR6e); the first condition raised selects (ISO §2023:14.9.49.4 GR11)");
        string kinds = $"__vk{id}";
        w.Line($"int {kinds} = {string.Join(" | ", indicators.Values)};");
        string? selected = raised.Count > 1 ? $"__vx{id}" : null;
        if (selected is not null) w.Line($"bool {selected} = false;   // a condition of this statement has been raised, and selected (ISO §2023:14.9.49.4 GR11)");
        for (int i = 0; i < raised.Count; i++)
        {
            var (name, kind, why) = raised[i];
            using (w.Block($"if (({kinds} & {kind}) != 0)"))
            {
                ec.EmitConditionSet(name, why);
                if (i == 0)
                {
                    Select(name);
                    continue;
                }
                using (w.Block($"if (!{selected})"))
                    Select(name);
            }
        }

        void Select(string name)
        {
            if (selected is not null) w.Line($"{selected} = true;");
            string r = ec.EmitConditionSelection(name);
            if (!ec.UnitHasDispatchFunnel) return;   // no declarative and no WHEN phrase: nothing can RESUME
            _endReached = true;
            w.Line($"if ({r} == {RuntimeApi.Access.DispatchResultResumeNext}) goto {end};   // RESUME NEXT STATEMENT (ISO §2023:14.9.33.4 GR2; §2023:14.9.50.4 GR3)");
        }
    }

    /// <summary>Stage five's VALIDATE-STATUS clauses (§2023:14.9.50.4 GR6 e: the data items whose entries contain a clause "with a FOR phrase that
    /// references an element of the operand are updated ... in the order in which their data description entries are specified in the data division"),
    /// after the exception conditions the stage sets. For each occurrence of each entry's subject (§2023:13.18.62.4 GR8), its clauses in the order
    /// written until one takes effect (GR5): ERROR where an identifier-2's indicator is set to a kind its ON phrase names, or to any kind without one
    /// (GR2); NO ERROR where it is valid on those kinds (GR3); an occurrence not processed is neither (GR7). The clause that takes effect moves
    /// literal-1 or identifier-1 to the subject (GR4). Where none does and a clause names an element of the operand at that occurrence, the subject is
    /// initialized (GR6, GR7); otherwise it is unchanged.</summary>
    private void EmitStatuses(BoundValidate v, int id)
    {
        if (v.Statuses.Count == 0) return;
        var w = ctx.Writer;
        w.Line("// VALIDATE — stage five, the VALIDATE-STATUS clauses that name an element of the operand, in data-division order (ISO §2023:14.9.50.4 GR6 e; §2023:13.18.62.4)");
        int entryNumber = 0, read = 0;
        foreach (var entry in v.Statuses)
        {
            string done = $"__vsd{id}_{entryNumber}", referenced = $"__vsr{id}_{entryNumber}";
            entryNumber++;
            void Occurrence(int dimension)
            {
                if (dimension < entry.Occurrences.Count)
                {
                    var d = entry.Occurrences[dimension];
                    string o = LocalNames.Of(d.Var);
                    using (w.Block($"for (long {o} = 1; {o} <= {d.Occurs}; {o}++)"))   // each occurrence of the subject (GR8)
                        Occurrence(dimension + 1);
                    return;
                }
                using (w.Block("// one occurrence of the subject of a VALIDATE-STATUS entry (§2023:13.18.62.4 GR8)"))
                {
                    w.Line($"bool {done} = false, {referenced} = false;");
                    foreach (var clause in entry.Clauses)
                    {
                        if (clause.For.Count == 0) continue;   // it names no element of this operand
                        using (w.Block($"if (!{done})"))   // the clauses in the order written, until one takes effect (GR5)
                        {
                            var effects = new List<string>(clause.For.Count);
                            foreach (var r in clause.For)
                            {
                                string state = $"__vss{id}_{read++}";
                                w.Line($"int {state} = {StateOf(r, state)};");
                                w.Line($"if ({state} != {NotAnElement}) {referenced} = true;   // identifier-2 references an element of the operand (GR6)");
                                int on = (int)clause.On;
                                effects.Add((clause.Error, on) switch
                                {
                                    (true, 0) => $"{state} > {Valid}",                                  // GR2 a: not its initial valid value
                                    (true, _) => $"{state} > {Valid} && ({state} & {on}) != 0",         // GR2 b: a kind the ON phrase names
                                    (false, 0) => $"{state} == {Valid}",                                // GR3 a: still its initial valid value
                                    (false, _) => $"{state} >= {Valid} && ({state} & {on}) == 0",       // GR3 b: none of the kinds the ON phrase names
                                });
                            }
                            using (w.Block($"if ({string.Join(" || ", effects.Select(e => $"({e})"))})"))
                            {
                                move.Emit(clause.Move);   // the implicit MOVE into the subject (GR4)
                                w.Line($"{done} = true;");
                            }
                        }
                    }
                    using (w.Block($"if (!{done} && {referenced})"))   // GR6, GR7: an implicit INITIALIZE without the VALUE or REPLACING phrases
                        initialize.Emit(entry.Initialize);
                }
            }
            Occurrence(0);
        }
    }

    /// <summary>The indicator one VALIDATE-STATUS clause reads: the element's at the occurrence the read names, not processed where stage one did not
    /// reach it, and <see cref="NotAnElement"/> where the occurrence lies outside the operand (identifier-1's subscripts pin another occurrence of a
    /// table above it). <paramref name="local"/> names the read, for its out variable.</summary>
    private string StateOf(ValidateStatusRead r, string local)
    {
        string indicator = _targets[r.Target];
        if (r.Occurrence.Count == 0) return indicator;
        var pinned = r.Target.Pinned;
        string absent = pinned.Count == 0 ? $"{NotProcessed}"
            : $"({string.Join(" && ", pinned.Select((p, d) => $"(long)({PositionRenderer.Render(r.Occurrence[d])}) == (long)({PositionRenderer.Render(p)})"))} ? {NotProcessed} : {NotAnElement})";
        return $"{indicator}.TryGetValue({Key(r.Occurrence)}, out int {local}v) ? {local}v : {absent}";
    }

    /// <summary>A marked element at one occurrence (<see cref="ValidateStatusMark"/>): stage one (<paramref name="first"/>) records it processed, valid
    /// so far (§2023:14.9.50.4 GR5), and every stage adds the kinds the elements of <paramref name="body"/> take to its indicator (<see cref="Flag"/>).</summary>
    private void Mark(ValidateStatusMark m, bool first, Action body)
    {
        var w = ctx.Writer;
        string indicator = _targets[m.Target];
        using (w.Block("// an element a VALIDATE-STATUS clause names, at this occurrence (ISO §2023:14.9.50.4 GR5)"))
        {
            string slot = indicator;
            if (m.Occurrence.Count > 0)
            {
                w.Line($"var {indicator}k = {Key(m.Occurrence)};");
                slot = $"{indicator}[{indicator}k]";
            }
            if (first) w.Line($"{slot} = {Valid};   // processed: its indicator is assigned the initial valid value (GR5)");
            _marks.Add(slot);
            body();
            _marks.RemoveAt(_marks.Count - 1);
        }
    }

    /// <summary>The statement that adds <paramref name="kind"/> to an element's indicator and to the indicator of every marked element enclosing it
    /// (<see cref="Mark"/>; GR6 e: a group "is considered invalid" on the kinds its subordinates are).</summary>
    private string Flag(string indicator, int kind) =>
        _marks.Count == 0 ? $"{indicator} |= {kind};" : $"{{ {indicator} |= {kind}; {string.Join(" ", _marks.Select(m => $"{m} |= {kind};"))} }}";

    /// <summary>The key of an occurrence: its occurrence numbers, outermost first, one long or a tuple of them.</summary>
    private static string Key(IReadOnlyList<Position> occurrence) =>
        occurrence.Count == 1 ? $"(long)({PositionRenderer.Render(occurrence[0])})"
            : $"({string.Join(", ", occurrence.Select(p => $"(long)({PositionRenderer.Render(p)})"))})";

    /// <summary>The type of <see cref="Key"/> for <paramref name="dimensions"/> occurrence numbers.</summary>
    private static string KeyType(int dimensions) =>
        dimensions == 1 ? "long" : $"({string.Join(", ", Enumerable.Repeat("long", dimensions))})";

    /// <summary>The counters of one table's VARYING clause at the start of occurrence <paramref name="occurrence"/>, at every stage that processes
    /// it (§2023:13.18.64.4 GR3: "For the first occurrence, the value of arithmetic-expression-1 is moved to data-name-1 ... For the second and
    /// subsequent occurrences, the value of arithmetic-expression-2 is added to data-name-1"), in the order written, so a BY may read a counter the
    /// clause set before it.</summary>
    private void EstablishCounters(IReadOnlyList<ValidateCounter> counters, string occurrence, string? unsuccessful)
    {
        var w = ctx.Writer;
        if (counters.Count == 0) return;
        using (w.Block($"if ({occurrence} == 1)"))
            foreach (var c in counters) SetCounter(c, first: true, unsuccessful);
        using (w.Block("else"))
            foreach (var c in counters) SetCounter(c, first: false, unsuccessful);
    }

    /// <summary>Fill the temporaries of <paramref name="defaults"/>: the statement's default values ahead of stage one
    /// (<see cref="BoundValidate.Defaults"/>), or, by stage one at each occurrence once the counters hold its values, the cell of a default that
    /// depends on the occurrence (<see cref="ValidateLoop.Establishes"/>, <see cref="ValidatePinned.Establishes"/>). Each runs its selection steps first (<see cref="ValidateDefault.Reads"/>).</summary>
    private void Establish(IReadOnlyList<ValidateDefault> defaults)
    {
        foreach (var d in defaults)
        {
            if (d.Reads.Count > 0) ctx.Writer.Line(cond.StepsText(d.Reads).TrimEnd('\n'));
            if (d.FromClause is { } fromClause) move.Emit(fromClause);
            if (d.Initialize is { } init) initialize.Emit(init);
        }
    }

    /// <summary>One counter at one occurrence: arithmetic-expression-1 moved to it (<paramref name="first"/>) or arithmetic-expression-2 added, each
    /// 1 when its phrase is absent, after the functions the expression activates. The value lands as the counter's integer
    /// (<c>VaryingCounters.Integer</c>); a noninteger value is EC-VALIDATE-VARYING, "the execution of the VALIDATE statement is unsuccessful, and the
    /// content of the receiving items is undefined" (§2023:13.18.64.4 GR6), raised here when its checking is enabled. A scale-0 fixed-point value is
    /// an integer by construction. <paramref name="unsuccessful"/> is the statement's end label when the condition is raised, null when its checking
    /// is not enabled.</summary>
    private void SetCounter(ValidateCounter c, bool first, string? unsuccessful)
    {
        var w = ctx.Writer;
        string local = LocalNames.Of(c.Counter), op = first ? "=" : "+=";
        string phrase = first ? "FROM" : "BY";
        string rule = first ? "§2023:13.18.64.4 GR3a" : "§2023:13.18.64.4 GR3b";
        if ((first ? c.From : c.By) is not { } e)
        {
            w.Line($"{local} {op} 1;   // VARYING {c.Name}: no {phrase} phrase ({rule})");
            return;
        }
        if (e is BoundUdfEvaluatedExpr carried)
        {
            w.Line(cond.StepsText(carried.Activations).TrimEnd('\n'));
            e = carried.Inner;
        }
        NumX x = num.Render(e, ReceiverContext.None);
        string args;
        if (x.Real || x.Dec) args = x.Expr;
        else
        {
            string unscaled = NumericRenderer.Align(x, x.Scale);
            if (x.Scale == 0 && !x.U)
            {
                w.Line($"{local} {op} (Int128)({unscaled});   // VARYING {c.Name} {phrase} ({rule})");
                return;
            }
            args = $"{unscaled}, {x.Scale}";
        }
        if (unsuccessful is null)
        {
            w.Line($"{local} {op} {RuntimeApi.VaryingCounterInteger(args + ", out _")};   // VARYING {c.Name} {phrase} ({rule}; EC-VALIDATE-VARYING not enabled)");
            return;
        }
        string integral = local + "ok";
        w.Line($"{local} {op} {RuntimeApi.VaryingCounterInteger($"{args}, out bool {integral}")};   // VARYING {c.Name} {phrase} ({rule})");
        using (w.Block($"if (!{integral})"))
        {
            _restoreRecord?.Invoke();
            ec.EmitConditionRaise(VaryingEc, $"VALIDATE: VARYING {c.Name} {phrase} evaluated to a noninteger value (ISO §2023:13.18.64.4 GR6)",
                CsLiteral($"VALIDATE: VARYING {c.Name} {phrase} evaluated to a noninteger value (ISO §2023:13.18.64.4 GR6)"));
            _endReached = true;
            w.Line($"goto {unsuccessful};   // resumed: the statement is unsuccessful and ends here (§2023:13.18.64.4 GR6; §2023:14.9.33.4 GR2a)");
        }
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
            foreach (var cursor in plan.Presence.Values.Select(p => p.Cursor).Concat(plan.Counts.Values.Select(c => c.Cursor)))
                if (cursor is not null) ctx.Writer.Line($"{cursor} = 0;");
        var walker = new StageWalker(ctx, cond, stage, plan, first);
        foreach (var step in steps) step.Accept(walker);
    }

    /// <summary>What every stage's walk shares: the occurrence counts stage one fixed (§2002:14.8.46.3 GR7c), and the record of each PRESENT WHEN
    /// clause's answer with its read cursor, null for a subject outside every loop.</summary>
    private sealed record StagePlan(Dictionary<ValidateLoop, (string Record, string? Cursor)> Counts, Dictionary<ValidatePresent, (string Record, string? Cursor)> Presence,
        Action<IReadOnlyList<ValidateCounter>, string> EstablishCounters, Action<IReadOnlyList<ValidateDefault>> Establish, Action<ValidateStatusMark, bool, Action> Mark);

    /// <summary>The present subjects (<see cref="ValidatePresent"/>) of a step, each with whether a loop encloses it, through the exhaustive visitor.</summary>
    private sealed class PresentSubjects(bool inLoop) : IValidateStepVisitor<IEnumerable<(ValidatePresent Present, bool InLoop)>>
    {
        public static readonly PresentSubjects Outside = new(false);
        private static readonly PresentSubjects Inside = new(true);
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidateElement e) => [];
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidateLoop l) => l.Body.SelectMany(step => step.Accept(Inside));
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidateGroup g) => g.Members.SelectMany(step => step.Accept(this));
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidatePinned p) => p.Body.SelectMany(step => step.Accept(this));
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidatePresent p) => [(p, inLoop), .. p.Body.SelectMany(step => step.Accept(this))];
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidateStatusMark m) => m.Body.SelectMany(step => step.Accept(this));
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
        public IEnumerable<ValidateLoop> Visit(ValidatePinned p) => p.Body.SelectMany(step => step.Accept(this));   // processed once: no repetition
        public IEnumerable<ValidateLoop> Visit(ValidateStatusMark m) => m.Body.SelectMany(step => step.Accept(this));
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
            // §2023:14.9.50.4 GR7c: the DEPENDING item is evaluated as soon as the format validation stage meets the table; the count every stage
            // reads (l.Count) is that hold.
            if (first && l.Hold.Count > 0) w.Line(cond.StepsText(l.Hold).TrimEnd('\n'));
            // A loop the binder kept for its hold alone: no occurrence has a step, and no counter's expression activates a function.
            if (l.Body.Count == 0 && (!first || l.Establishes.Count == 0) && !l.Counters.Any(c => c.From is BoundUdfEvaluatedExpr || c.By is BoundUdfEvaluatedExpr))
                return false;
            string i = LocalNames.Of(l.Var);
            string count = PlaceRenderer.OccurrenceCount(l.Count);
            if (plan.Counts.TryGetValue(l, out var held))
            {
                // §2023:14.9.50.4 GR7c: stage one reads the count where it meets the table; every later stage reads stage one's.
                if (held.Cursor is null)
                {
                    if (first) w.Line($"{held.Record} = {count};   // the DEPENDING item, evaluated as the format validation stage meets the table (GR7c)");
                    count = held.Record;
                }
                else
                {
                    string entry = held.Record + "e";
                    if (first)
                    {
                        w.Line($"long {entry} = {count};   // the DEPENDING item, evaluated as the format validation stage meets the table (GR7c)");
                        w.Line($"{held.Record}.Add({entry});");
                    }
                    else w.Line($"long {entry} = {held.Record}[{held.Cursor}++];   // the count stage one held for this entry (GR7c)");
                    count = entry;
                }
            }
            if (l.Counters.Count == 0)
            {
                Occurrences(l, i, count);
                return false;
            }
            // The counters of the table's VARYING clause, "an independent temporary integer data item that shall be large enough to contain the
            // maximum expected value" (§2023:13.18.64.4 GR1): Int128, the widest native fixed-point carrier, one per stage's walk.
            using (w.Block($"// VARYING {string.Join(", ", l.Counters.Select(c => c.Name))}: established for each occurrence at this stage (§2023:13.18.64.4 GR3)"))
            {
                foreach (var c in l.Counters) w.Line($"Int128 {LocalNames.Of(c.Counter)} = 0;");
                Occurrences(l, i, count);
            }
            return false;
        }

        private void Occurrences(ValidateLoop l, string i, string count)
        {
            using (ctx.Writer.Block($"for (long {i} = 1; {i} <= {count}; {i}++)"))
            {
                plan.EstablishCounters(l.Counters, i);
                if (first) plan.Establish(l.Establishes);   // stage one assigns each occurrence's default to its cell (§2023:13.18.17.4 GR1)
                foreach (var step in l.Body) step.Accept(this);
            }
        }

        /// <summary>The one occurrence identifier-1 pins in a table whose entry wrote a VARYING clause: its counters established for occurrences 1
        /// through the pinned one at this stage (§2023:13.18.64.4 GR3), the defaults that read them, then the steps below it, once.</summary>
        public bool Visit(ValidatePinned p)
        {
            var w = ctx.Writer;
            string o = LocalNames.Of(p.Var);
            using (w.Block($"// VARYING {string.Join(", ", p.Counters.Select(c => c.Name))}: identifier-1 is one occurrence; the counters hold its values (§2023:13.18.64.4 GR3)"))
            {
                foreach (var c in p.Counters) w.Line($"Int128 {LocalNames.Of(c.Counter)} = 0;");
                using (w.Block($"for (long {o} = 1; {o} <= {PositionRenderer.Render(p.Occurrence)}; {o}++)"))
                    plan.EstablishCounters(p.Counters, o);
                if (first) plan.Establish(p.Establishes);   // stage one assigns the occurrence's default to its cell (§2023:13.18.17.4 GR1)
                foreach (var step in p.Body) step.Accept(this);
            }
            return false;
        }

        public bool Visit(ValidateGroup g)
        {
            if (stage.Order is GroupOrder.BeforeSubordinates) stage.Element(g.Group);
            foreach (var step in g.Members) step.Accept(this);
            if (stage.Order is GroupOrder.AfterSubordinates) stage.Element(g.Group);
            return false;
        }

        /// <summary>An element a VALIDATE-STATUS clause names, at this occurrence (<see cref="ValidateEmitter.Mark"/>).</summary>
        public bool Visit(ValidateStatusMark m)
        {
            plan.Mark(m, first, () => { foreach (var step in m.Body) step.Accept(this); });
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
    private sealed class FormatStage(EmitContext ctx, ConditionRenderer cond, Dictionary<ValidateElement, string> indicators, Func<string, int, string> flag)
        : IValidateElementStage
    {
        public GroupOrder Order => GroupOrder.BeforeSubordinates;

        public void Element(ValidateElement e)
        {
            if (e.FormatValid is { } format && indicators.TryGetValue(e, out var indicator))
                ctx.Writer.Line($"if (!({cond.Render(format)})) {flag(indicator, InvalidOnFormat)}   // invalid on format; the content is unchanged (GR5)");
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
