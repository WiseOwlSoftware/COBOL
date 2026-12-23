// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The VALIDATE statement emitter (ISO/IEC 1989:2002 §14.8.46; §2023:14.9.50; docs/rearchitecture/DESIGN-validate-facility.md), as nodes of family
/// <see cref="EmitFamily.InitializeAndValidate"/>. It lays out the five stages of §2023:14.9.50.4 GR4 as passes over the ONE element list the binder expanded
/// (<see cref="BoundValidate.Steps"/>): "Each stage is executed for all the elements of the operand before each next stage", so a stage is a pass over every element and never a
/// pass per element. Each stage's TEST is a bound condition the one condition renderer builds (<see cref="ConditionRenderer.Node"/>); the emitter owns only the internal indicator
/// (GR5) and the order.
/// <para>Stage two (input distribution) moves each DESTINATION clause's sending value, the item or the default stage one
/// established in its temporary, and runs whether or not any exception checking is enabled: it changes the receivers.</para>
/// <para>Stages one (format validation), three (content validation), four (relation validation, the INVALID clause) and five (error indication:
/// EC-VALIDATE-FORMAT, EC-VALIDATE-CONTENT and EC-VALIDATE-RELATION, then the VALIDATE-STATUS clauses) are built. The internal indicator of an element is one <c>int</c> local
/// assigned the initial valid value at the start of the statement; each stage that finds the element invalid adds its kind as a bit, so an element inside a table's loop keeps, in
/// one local, which kinds any of its occurrences took, which is all stage five asks ("If any of these internal indicators is set to invalid on format…"). An occurrence takes one
/// kind at most (GR5: "An indicator is set to indicate an error only if it is in its initial valid state"): stage three checks an elementary occurrence only when its stage-one test
/// holds ("An elementary item that is invalid on format does not undergo a content check"), asked again of the same content, which no stage changes (GR5, GR9), and stage four only
/// when the occurrence is still valid ("a data item that is invalid on content does not undergo a relation check"): its indicator for an element outside every loop, stage three's
/// answer recorded per occurrence for an element of a table, so a function a content check activates runs once. The statement changes no content of the operand (GR5: "the content
/// of the invalid data item does not change"), so with the conditions' checking off, no condition that activates a function (§2023:8.4.3.2.4 GR1) and no DESTINATION clause among
/// its elements it has no effect and builds nothing.</para>
/// <para>An element a VALIDATE-STATUS clause names (<see cref="ValidateStatusMark"/>) has an indicator per occurrence besides: an <c>int</c> when it lies in no table, else a
/// <c>Dictionary</c> keyed by its occurrence numbers (one <c>long</c>, or a value tuple of them outermost first), holding the kinds of every element at or below it at that occurrence
/// (GR6 e: a group is invalid on a kind a subordinate is). Stage one reaching the occurrence makes it valid; an occurrence it does not reach keeps "a unique value signifying not
/// processed" (GR5), and one outside the operand (identifier-1 pins another occurrence of a table above it) is not referenced by the statement at all (§2023:13.18.62.4 GR6).</para>
/// <para>Every occurrence variable the stages walk (<see cref="ValidateLoop.Var"/>, <see cref="ValidatePinned.Var"/>, <see cref="ValidateStatusDimension.Var"/>) and every VARYING
/// counter (<see cref="ValidateCounter.Counter"/>) is a <see cref="Local"/> declared to <see cref="PlaceTree"/> where its loop or block declares it, so an element's place, a
/// condition and an implicit MOVE inside the walk read it as nodes.</para>
/// <para>Every member returns the statements it builds, in the order they run (DESIGN-emit-tree.md section 4, "How a lowering hands back its statements"); a stage's
/// visitors return each step's.</para></summary>
internal sealed class ValidateEmitter(EmitContext ctx, ConditionRenderer cond, NumericRenderer num, EcEmitter ec, MoveEmitter move, InitializeEmitter initialize,
    SequentialIoEmitter io, PlaceTable places, IStatementSink statements)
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
    private const string RangeEc = "EC-RANGE-INVALID";

    private const string RelationEc = "EC-VALIDATE-RELATION";

    private const string VaryingEc = "EC-VALIDATE-VARYING";

    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary>Whether the statement being emitted jumps to its end label: a raise of EC-VALIDATE-VARYING, which makes the statement unsuccessful (<see cref="SetCounter"/>),
    /// or a RESUME NEXT STATEMENT out of stage five's declarative (<see cref="EmitStageFive"/>); so the label is placed.</summary>
    private bool _endReached;

    /// <summary>Whether the statement being emitted raises EC-VALIDATE-VARYING: its checking is enabled and a VARYING counter has an expression (<see cref="Emit"/>).</summary>
    private bool _raisesVarying;

    /// <summary>⛔ WHETHER A LOOP'S COUNTERS MUST BE EVALUATED EVEN WHEN NO OCCURRENCE HAS A STEP: data-name-1 is established "for each repetition of the associated data item
    /// during each stage" (§2023:13.18.64.4 GR3), and that evaluation is observable when an expression activates a function (§2023:8.4.3.2.4 GR1) or can raise
    /// EC-VALIDATE-VARYING (GR6) — a noninteger value ends the statement unsuccessfully whatever the elements' own checks.</summary>
    private bool EvaluatesCounters(ValidateLoop l) =>
        l.Counters.Any(c => c.From is BoundUdfEvaluatedExpr || c.By is BoundUdfEvaluatedExpr || _raisesVarying && (c.From is not null || c.By is not null));

    /// <summary>The statement that puts back the record a statement filled with spaces for its stages (§2023:14.9.50.4 GR8), before anything outside the statement
    /// can read it: stage five's declaratives, a raise of EC-VALIDATE-VARYING, the statement's end; null when the statement fills none.</summary>
    private Func<EmitStmt>? _restoreRecord;

    /// <summary>The indicator of each element a VALIDATE-STATUS clause names (<see cref="ValidateStatusTarget"/>).</summary>
    private readonly Dictionary<ValidateStatusTarget, Local> _targets = new(ReferenceEqualityComparer.Instance);

    /// <summary>The indicators, at the occurrence being walked, of the marked elements that enclose the walk's position (<see cref="Mark"/>): each kind an
    /// element below them takes is added to them too (<see cref="Flag"/>).</summary>
    private readonly List<Slot> _marks = [];

    /// <summary>The local of each VARYING counter of the walk being built (<see cref="ValidateCounter.Counter"/>), declared where its stage's block declares it.</summary>
    private readonly Dictionary<MethodLocal, Local> _counters = [];

    private EmitBuilder B => ctx.NodeBuilder;

    private ConditionRenderer Cond => cond;

    private MoveEmitter Moves => move;

    private PlaceTree Tree => (ctx.Tree ?? throw new InvalidOperationException("ValidateEmitter: the unit has no emit tree (every program class and OO class half has one)")).Places;

    /// <summary>The statements of a scope that declares walk variables (a loop's variable, a VARYING clause's counters): where a condition's per-evaluation window (a lambda,
    /// §2023:8.4.3.2.4 GR1) reads one, the variable is captured (<see cref="Closures.Convert"/>), and the scope gets a block of its own, as the next stage declares the same names.</summary>
    private ImmutableArray<EmitStmt> Scoped(ImmutableArray<EmitStmt> scope)
    {
        var converted = Closures.Convert(B, scope);
        return Closures.NeedsBlock(converted) ? [B.Block(converted)] : converted;
    }

    /// <summary>The block of a scope that declares walk variables, captured where a window reads one (<see cref="Scoped"/>).</summary>
    private Block ScopeBlock(ImmutableArray<EmitStmt> scope) => B.Block(Closures.Convert(B, scope));

    /// <summary>The VALIDATE statement's nodes.</summary>
    public ImmutableArray<EmitStmt> Emit(BoundValidate v)
    {
        bool anyContent = v.Elements().Any(e => e.ContentValid is not null), anyRelation = v.Elements().Any(e => e.RelationInvalid is not null);
        bool raisesFormat = ec.EnabledHere(FormatEc);
        bool raisesContent = ec.EnabledHere(ContentEc) && anyContent;
        bool raisesRelation = ec.EnabledHere(RelationEc) && anyRelation;
        // Stage three evaluates a content-validation entry's THROUGH range, which its collating sequence can invert (§2023:14.7.8 GR2; ThruMember raises it).
        bool raisesRange = ec.EnabledHere(RangeEc) && anyContent;
        bool distributes = v.Elements().Any(e => e.Distributes);
        // A VARYING counter's expression that may be noninteger raises EC-VALIDATE-VARYING where it is evaluated (§2023:13.18.64.4 GR6).
        bool raisesVarying = ec.EnabledHere(VaryingEc)
            && v.Steps.SelectMany(step => step.Loops()).Any(l => l.Counters.Any(c => c.From is not null || c.By is not null));
        // The stages run whenever they have an effect (GR4: "Each stage is executed for all the elements of the operand before each next stage"):
        // an exception condition stage five sets, or a function or method a condition or a VARYING counter's expression activates
        // (§2023:8.4.3.2.4 GR1), which is an effect whatever the checking, or a noninteger VARYING value, or an inverted range of a content check. With none, stages one, three and four
        // change nothing (GR5) and are left out.
        // A VALIDATE-STATUS clause naming an element is an effect of its own (§2023:13.18.62.4 GR4, GR6), whatever the checking.
        _raisesVarying = raisesVarying;
        bool checks = raisesFormat || raisesContent || raisesRelation || raisesVarying || raisesRange || v.Activates || v.Statuses.Count > 0;
        // No exception-name a stage can raise is enabled at this statement, no condition it evaluates activates a function and no element has a DESTINATION clause: no stage has an
        // effect (ISO §2023:14.9.50.4 GR5, GR6 e), and the statement builds nothing.
        if (!checks && !distributes) return [];
        // No element of the operand has a check: no stage applies and none is raised (ISO §2023:14.9.50.4 GR4) — except a VARYING counter's noninteger value, which the
        // processing of a table's occurrences raises whatever its elements' checks (§2023:13.18.64.4 GR3, GR6).
        if (!v.Elements().Any() && !v.Activates && v.Statuses.Count == 0 && !raisesVarying) return [];

        var b = B;
        using var family = b.Family(EmitFamily.InitializeAndValidate);
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        var indicators = new Dictionary<ValidateElement, Local>(ReferenceEqualityComparer.Instance);
        if (checks)
            foreach (var element in v.Elements().Where(e => e.FormatValid is not null || e.ContentValid is not null || e.RelationInvalid is not null))
            {
                var indicator = b.NewLocal(NameStems.ValidateIndicator.At(id, indicators.Count), Int);
                indicators[element] = indicator;
                run.Add(b.Commented(b.LocalDecl(indicator, I(Valid)), "internal indicator, initially valid (ISO §2023:14.9.50.4 GR5)"));
            }
        bool runsContent = checks && anyContent, runsRelation = checks && anyRelation;

        // The indicators of the elements the VALIDATE-STATUS clauses name, per occurrence (GR5: "assigned independently to each occurrence"), each not
        // processed until stage one reaches the occurrence.
        _targets.Clear();
        foreach (var target in v.Statuses.SelectMany(e => e.Clauses).SelectMany(c => c.For).Select(r => r.Target))
        {
            if (_targets.ContainsKey(target)) continue;
            int dimensions = target.Item.Item.SubscriptArity;
            var indicator = b.NewLocal(NameStems.ValidateTarget.At(id, _targets.Count), dimensions == 0 ? Int : IndicatorsByOccurrence(dimensions));
            _targets[target] = indicator;
            run.Add(dimensions == 0
                ? b.Commented(b.LocalDecl(indicator, I(NotProcessed)), "the internal indicator of an element a VALIDATE-STATUS clause names (ISO §2023:14.9.50.4 GR5)")
                : b.Commented(b.LocalDecl(indicator, b.New(RuntimeRefs.Dictionary_2.New.On(KeyType(dimensions), Int))),
                    "per occurrence processed: the internal indicator of an element a VALIDATE-STATUS clause names (ISO §2023:14.9.50.4 GR5)"));
        }

        // §2023:14.9.50.4 GR5: "If any data description contains an OCCURS clause, internal indicators are assigned independently to each
        // occurrence of the data item". The one local above records which kinds any occurrence took, all stage five asks; stage four asks, per
        // occurrence, whether that occurrence is still valid after stage three. For an element outside every loop that is its indicator. For an
        // element of a table whose content stage three checked, stage three records each occurrence's answer in walk order and stage four reads them
        // back in the same order (both stages walk the same loops over the same counts, and neither changes the operand, GR5), so the content check,
        // which may activate a function (§2023:8.4.3.2.4 GR1), is evaluated once per occurrence.
        var looped = new HashSet<ValidateElement>(v.Steps.SelectMany(step => step.Accept(TopLevelLoops.Instance)).SelectMany(l => l.Elements()),
            ReferenceEqualityComparer.Instance);
        var stillValid = new Dictionary<ValidateElement, Held>(ReferenceEqualityComparer.Instance);
        if (runsRelation)
            foreach (var element in v.Elements().Where(e => e.ContentValid is not null && e.RelationInvalid is not null && looped.Contains(e)))
            {
                run.AddRange(HeldList(NameStems.ValidateStillValid.At(id, stillValid.Count), NameStems.ValidateStillValidCursor.At(id, stillValid.Count), Bool, "per occurrence: still valid after stage three (GR5)", out var held));
                stillValid[element] = held;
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
        var counts = new Dictionary<ValidateLoop, Held>(ReferenceEqualityComparer.Instance);
        if (laterStages)
        {
            var outer = new HashSet<ValidateLoop>(v.Steps.SelectMany(step => step.Accept(TopLevelLoops.Instance)), ReferenceEqualityComparer.Instance);
            foreach (var loop in v.Steps.SelectMany(step => step.Loops()).Where(l => l.Count is AllCount.Capacity))
            {
                string record = NameStems.ValidateCount.At(id, counts.Count);
                if (outer.Contains(loop))
                {
                    var single = b.NewLocal(record, Long);
                    counts[loop] = new Held(single, null);
                    run.Add(b.Commented(b.LocalDecl(single, b.Constant(Long, 0L)), "the occurrences every stage processes, read by stage one (§2023:14.9.50.4 GR7c)"));
                }
                else
                {
                    run.AddRange(HeldList(record, NameStems.ValidateCountCursor.At(id, counts.Count), Long, "per entry to the table: its occurrences, read by stage one (§2023:14.9.50.4 GR7c)",
                        out var list));
                    counts[loop] = list;
                }
            }
        }

        // §2023:13.18.41.4 GR5: a PRESENT WHEN clause's condition-2 "is evaluated at the beginning of the execution of the format validation stage", and
        // its answer holds "at this and all subsequent stages", so stage one records it, per occurrence, and every later stage reads the record: a
        // bool outside every loop, else a list in walk order read back by a cursor each later stage resets (each stage walks the same loops over the
        // same counts and enters the same present subjects).
        var presence = new Dictionary<ValidatePresent, Held>(ReferenceEqualityComparer.Instance);
        foreach (var (present, inLoop) in v.Steps.SelectMany(step => step.Accept(PresentSubjects.Outside)))
        {
            string record = NameStems.ValidatePresence.At(id, presence.Count);
            if (inLoop)
            {
                run.AddRange(HeldList(record, NameStems.ValidatePresenceCursor.At(id, presence.Count), Bool, "per occurrence: condition-2 of a PRESENT WHEN clause (§2023:13.18.41.4 GR5)",
                    out var list));
                presence[present] = list;
            }
            else
            {
                var single = b.NewLocal(record, Bool);
                presence[present] = new Held(single, null);
                run.Add(b.Commented(b.LocalDecl(single, b.Constant(Bool, false)), "condition-2 of a PRESENT WHEN clause (§2023:13.18.41.4 GR5)"));
            }
        }
        // The statement's end. A raise of EC-VALIDATE-VARYING ends the statement, which is unsuccessful (§2023:13.18.64.4 GR6): a RESUME NEXT
        // STATEMENT that returns to the raise site leaves it at this label (§2023:14.9.33.4 GR2a). So does one out of stage five's declarative.
        var end = b.NewLabel(NameStems.ValidateEnd.At(id));
        LabelRef? unsuccessful = raisesVarying ? end : null;
        _endReached = false;
        var plan = new StagePlan(counts, presence, (counters, occurrence) => EstablishCounters(counters, occurrence, unsuccessful), Establish, Mark);

        // The number of occurrences of the occurs-depending table identifier-1 holds, held from the DEPENDING item as the statement begins, so every
        // reference made before stage one meets the table reads a value the statement holds (§2023:14.9.50.4 GR7 c; BoundValidate.Counts).
        run.AddRange(Steps(v.Counts));

        // The default values the later stages read (§2002:13.16.16.3 GR2, GR3): one per element, whatever the occurrence, held in its temporary
        // ahead of stage one, which establishes it where GR1's circumstance holds (each reader asks that per occurrence).
        run.AddRange(Establish(v.Defaults));

        // §2023:14.9.50.4 GR8: identifier-1 in a record of a RECORD VARYING ... DEPENDING file is "processed by the VALIDATE statement as though filled
        // or extended on the right, as applicable, by spaces" beyond the record length the DEPENDING item holds. The statement changes no content
        // (GR5), so the record is filled for the stages and its own image put back before anything outside the statement reads it.
        _restoreRecord = null;
        if (v.VaryingRecordFile is { } varying && io.VaryingDepending(varying) is { } depending && places.Of(v.Written.Item.Root) is { } fileRecord)
            run.AddRange(FillRecordBeyondLength(id, varying, depending, fileRecord));

        // Stage one — format validation (GR6 a): every element with a PICTURE, SIGN or USAGE check, in definition order.
        run.AddRange(Stage("VALIDATE — stage one, format validation (ISO §2023:14.9.50.4 GR6 a; §2002:14.8.46.3 GR6a)",
            Walk(v.Steps, new FormatStage(this, indicators), plan, first: true)));

        if (distributes)
            // Stage two — input distribution (GR6 b): each DESTINATION clause's moves, in definition order (§2002:13.16.17.3 GR1-GR6).
            run.AddRange(Stage("VALIDATE — stage two, input distribution (§2002:14.8.46.3 GR6b; §2002:13.16.17.3)",
                Walk(v.Steps, new DistributionStage(this), plan, first: false)));

        // Stage three runs whenever the stages do and an element has a content check: its answer sets EC-VALIDATE-CONTENT, gates stage four (an
        // element invalid on content does not undergo a relation check, GR5) and activates the functions its WHEN conditions reference; it runs in
        // full before stage four (GR4).
        if (runsContent)
            // Stage three — content validation (GR6 c): each element's CLASS tests and content-validation entries, in definition order except that
            // a subordinate is checked before its group (§2002:14.8.46.3 GR6c: "content validation on the subordinate data item is applied before
            // content validation on the group item"). An elementary occurrence invalid on format is not checked (GR5).
            run.AddRange(Stage("VALIDATE — stage three, content validation (ISO §2023:14.9.50.4 GR6 c; §2002:14.8.46.3 GR6c)",
                Walk(v.Steps, new ElementStage(GroupOrder.AfterSubordinates, e => ContentCheck(e, indicators, stillValid)), plan, first: false)));

        if (runsRelation)
            // Stage four — relation validation (GR6 d): each element's INVALID clauses, a subordinate before its group (§2002:14.8.46.3 GR6d:
            // "relation validation on the subordinate data item is applied before relation validation on the group item"). The clause takes effect
            // only while the indicator is still valid (§2023:13.18.31.4 GR2): an occurrence invalid on format or on content is not checked (GR5).
            run.AddRange(Stage("VALIDATE — stage four, relation validation (ISO §2023:14.9.50.4 GR6 d; §2002:14.8.46.3 GR6d)",
                Walk(v.Steps, new ElementStage(GroupOrder.AfterSubordinates, e => RelationCheck(e, indicators, stillValid, looped)), plan, first: false)));

        if (_restoreRecord is { } restore) run.Add(restore());
        run.AddRange(EmitStageFive(indicators, raisesFormat, raisesContent, raisesRelation, id, end));
        run.AddRange(EmitStatuses(v, id));
        if (_endReached)
            run.Add(b.Commented(b.Label(end), "the end of the VALIDATE, reached early by a RESUME NEXT STATEMENT (§2023:14.9.33.4 GR2; §2023:14.9.50.4 GR3)"));
        return run.ToImmutable();
    }

    /// <summary>A stage's walk, its banner the comment over its first statement.</summary>
    private ImmutableArray<EmitStmt> Stage(string banner, ImmutableArray<EmitStmt> walk) =>
        Bannered(walk, banner);

    /// <summary><paramref name="statements"/>, <paramref name="banner"/> the comment over the first.</summary>
    private ImmutableArray<EmitStmt> Bannered(ImmutableArray<EmitStmt> statements, string banner) =>
        [.. statements.Select((statement, i) => i == 0 ? B.Commented(statement, banner, CommentPlacement.OwnLine) : statement)];

    /// <summary>The operand-evaluation steps <paramref name="steps"/> (a DEPENDING item's hold, a function a default or a counter's expression activates), each through the one
    /// statement emitter, where the statement stands.</summary>
    private ImmutableArray<EmitStmt> Steps(IEnumerable<BoundStatement> steps) =>
        [.. steps.SelectMany(step => statements.EmitStatement(step).Statements)];

    /// <summary>§2023:14.9.50.4 GR8's fill of a record of a RECORD VARYING ... DEPENDING file beyond the record length its DEPENDING item holds: the record's image saved, the
    /// length read (§2023:13.18.43.4 GR13a), and while the length falls short of the image the image filled beyond it (<c>CobolFile.FilledBeyond</c>, the file's short-record
    /// fill) and stored as the record's; <see cref="_restoreRecord"/> stores the saved image back. A record the tree builds no store into is a defect of the record-area store, and it
    /// surfaces.</summary>
    private ImmutableArray<EmitStmt> FillRecordBeyondLength(int id, FileModel varying, Place depending, Place fileRecord)
    {
        var b = B;
        var saved = b.NewLocal(NameStems.ValidateRecord.At(id), Str);
        var length = b.NewLocal(NameStems.ValidateRecordLength.At(id), Long);
        var savedDecl = b.Commented(b.LocalDecl(saved, Tree.GroupImage(fileRecord, transfer: false)), "the record, put back after stage four (GR5)");
        var lengthDecl = b.Commented(b.LocalDecl(length, Tree.LongOf(Tree.CountRead(depending))), "the record length the DEPENDING item holds (§2023:13.18.43.4 GR13a)");
        EmitExpr Short() => b.Binary(BinaryOp.Less, b.Load(b.LocalAt(length)),
            b.Convert(b.Call(RuntimeRefs.String.get_Length, b.Load(b.LocalAt(saved))), Long, ConversionKind.NumericWiden));
        EmitStmt ImageInto(EmitExpr image) =>
            RecordAreaStore.TryImageInto(ctx.Tree!, fileRecord, image, storesIntoOwnItem: false, out var store) ? store
                : throw new InvalidOperationException($"VALIDATE: the record area '{fileRecord.Item.CobolName}' of a RECORD VARYING DEPENDING file has no tree for its image store "
                    + "(RecordAreaStore.TryImageInto), so §2023:14.9.50.4 GR8's fill cannot be built");
        var fill = b.If(Short(), b.Block(ImageInto(b.Call(RuntimeRefs.CobolFile.FilledBeyond, null, b.Load(b.LocalAt(saved)), b.Load(b.LocalAt(length)),
            b.Constant(Bool, varying.ShortRecordFillNational)))));
        _restoreRecord = () => b.If(Short(), b.Block(ImageInto(b.Load(b.LocalAt(saved)))));
        return [savedDecl, lengthDecl, fill];
    }

    /// <summary>Stage three for one element: its content test, asked only where its format test holds (GR5), its answer recorded for stage four where the element lies in a
    /// table and has an INVALID clause (<paramref name="stillValid"/>).</summary>
    private ImmutableArray<EmitStmt> ContentCheck(ValidateElement e, Dictionary<ValidateElement, Local> indicators, Dictionary<ValidateElement, Held> stillValid)
    {
        if (e.ContentValid is not { } content || !indicators.TryGetValue(e, out var indicator)) return [];
        var b = B;
        const string why = "invalid on content; the content is unchanged (GR5)";
        if (stillValid.TryGetValue(e, out var held))
        {
            // The occurrence's answer, recorded for stage four: the content is checked only when the format test holds (GR5).
            var answer = b.NewLocal(held.Record.Name + "v", Bool);
            var declaration = b.LocalDecl(answer, e.FormatValid is { } checkedFormat ? b.Logical(LogicalOp.AndAlso, cond.Node(checkedFormat), cond.Node(content)) : cond.Node(content));
            EmitExpr notAnswer = b.Unary(UnaryOp.Not, b.Load(b.LocalAt(answer)));
            var flagged = b.Commented(b.If(e.FormatValid is { } format1 ? b.Logical(LogicalOp.AndAlso, notAnswer, cond.Node(format1)) : notAnswer,
                b.Block(Flag(indicator, InvalidOnContent))), why);
            return [declaration, flagged, b.Do(b.Call(RuntimeRefs.List_1.Add.On(Bool), b.Load(b.LocalAt(held.Record)), b.Load(b.LocalAt(answer))))];
        }
        EmitExpr invalid = e.FormatValid is { } format
            ? b.Logical(LogicalOp.AndAlso, cond.Node(format), b.Unary(UnaryOp.Not, cond.Node(content)))
            : b.Unary(UnaryOp.Not, cond.Node(content));
        return [b.Commented(b.If(invalid, b.Block(Flag(indicator, InvalidOnContent))), why)];
    }

    /// <summary>Stage four for one element: its INVALID clauses' relation, asked only while the occurrence is still valid (§2023:13.18.31.4 GR2; GR5).</summary>
    private ImmutableArray<EmitStmt> RelationCheck(ValidateElement e, Dictionary<ValidateElement, Local> indicators, Dictionary<ValidateElement, Held> stillValid,
        HashSet<ValidateElement> looped)
    {
        if (e.RelationInvalid is not { } relation || !indicators.TryGetValue(e, out var indicator)) return [];
        var b = B;
        var invalid = new List<EmitExpr>(3);
        if (stillValid.TryGetValue(e, out var held))
            invalid.Add(held.Next(b, Bool));   // first, so every occurrence advances the cursor
        else if (!looped.Contains(e))
            invalid.Add(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(indicator)), I(Valid)));   // its own indicator: stage one set its format bit, stage three its content bit
        else if (e.FormatValid is { } format)
            invalid.Add(cond.Node(format));   // an occurrence with no content check: its format test, asked again of unchanged content
        invalid.Add(cond.Node(relation));
        return [b.Commented(b.If(b.Chain(LogicalOp.AndAlso, invalid), b.Block(Flag(indicator, InvalidOnRelation))), "invalid on relation; the content is unchanged (GR5)")];
    }

    /// <summary>Stage five, error indication (§2023:14.9.50.4 GR6e), over the internal indicators of the elements: each condition whose kind an
    /// indicator holds is set to exist, in the order the rule names them, and the FIRST one raised alone selects the exception processing
    /// (§2023:14.9.49.4 GR11; §2002:14.8.45.3 GR11: "The exception condition that is used to determine which USE statement to select is the first one
    /// that occurs in the order of evaluation of the statement that causes the exception to exist"). A later condition is set, and is the last exception
    /// status when the statement ends (§2023:14.6.13.1.1), but runs no declarative and no WHEN phrase, even when the first selects none. It is set after
    /// the selection, so EXCEPTION-STATUS in the declarative names the condition that caused it (§2023:14.6.13.1.1). A RESUME NEXT STATEMENT out of the
    /// declarative leaves the statement at <paramref name="end"/>, past the VALIDATE-STATUS clauses (§2023:14.9.33.4 GR2; §2023:14.9.50.4 GR3); a
    /// declarative that completes normally continues the statement "as if the exception condition had not been set to exist" (§2023:14.9.50.4 GR6).</summary>
    private ImmutableArray<EmitStmt> EmitStageFive(Dictionary<ValidateElement, Local> indicators, bool raisesFormat, bool raisesContent, bool raisesRelation, int id,
        LabelRef end)
    {
        if (indicators.Count == 0) return [];
        // Stage five — error indication (GR6 e): "If any of these internal indicators is set to invalid on format, an EC-VALIDATE-FORMAT exception
        // condition is set to exist, if any of these internal indicators is set to invalid on content, an EC-VALIDATE-CONTENT exception condition is
        // set to exist, and if any of these internal indicators is set to invalid on relation, an EC-VALIDATE-RELATION exception condition is set to
        // exist".
        var raised = new List<(string Ec, int Kind, string Why)>(3);
        if (raisesFormat) raised.Add((FormatEc, InvalidOnFormat, "VALIDATE: an element is invalid on format (ISO §2023:14.9.50.4 GR6e)"));
        if (raisesContent) raised.Add((ContentEc, InvalidOnContent, "VALIDATE: an element is invalid on content (ISO §2023:14.9.50.4 GR6e)"));
        if (raisesRelation) raised.Add((RelationEc, InvalidOnRelation, "VALIDATE: an element is invalid on relation (ISO §2023:14.9.50.4 GR6e)"));
        if (raised.Count == 0) return [];
        var b = B;
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        var kinds = b.NewLocal(NameStems.ValidateKinds.At(id), Int);
        run.Add(b.Commented(b.LocalDecl(kinds, indicators.Values.Select(i => (EmitExpr)b.Load(b.LocalAt(i))).Aggregate((all, next) => b.Binary(BinaryOp.Or, all, next))),
            "VALIDATE — stage five, error indication (ISO §2023:14.9.50.4 GR6e); the first condition raised selects (ISO §2023:14.9.49.4 GR11)", CommentPlacement.OwnLine));
        Local? selected = raised.Count > 1 ? b.NewLocal(NameStems.ValidateSelected.At(id), Bool) : null;
        if (selected is not null)
            run.Add(b.Commented(b.LocalDecl(selected, b.Constant(Bool, false)), "a condition of this statement has been raised, and selected (ISO §2023:14.9.49.4 GR11)"));
        for (int i = 0; i < raised.Count; i++)
        {
            var (name, kind, why) = raised[i];
            bool firstRaised = i == 0;
            var set = ec.EmitConditionSet(name, why);
            ImmutableArray<EmitStmt> body = firstRaised
                ? [.. set, .. Select(name)]
                : [.. set, b.If(b.Unary(UnaryOp.Not, b.Load(b.LocalAt(selected!))), b.Block(Select(name)))];
            run.Add(b.If(b.Binary(BinaryOp.NotEqual, b.Binary(BinaryOp.And, b.Load(b.LocalAt(kinds)), I(kind)), I(0)), b.Block(body)));
        }
        return run.ToImmutable();

        ImmutableArray<EmitStmt> Select(string name)
        {
            var selecting = ImmutableArray.CreateBuilder<EmitStmt>();
            if (selected is not null) selecting.Add(b.Do(b.Store(b.LocalAt(selected), b.Constant(Bool, true))));
            selecting.AddRange(ec.SelectCondition(name, out var r));
            if (!ec.UnitHasDispatchFunnel) return selecting.ToImmutable();   // no declarative and no WHEN phrase: nothing can RESUME
            _endReached = true;
            selecting.Add(b.Commented(b.If(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(r)), I(DispatchResult.ResumeNext)), b.Block(b.Goto(end))),
                "RESUME NEXT STATEMENT (ISO §2023:14.9.33.4 GR2; §2023:14.9.50.4 GR3)"));
            return selecting.ToImmutable();
        }
    }

    /// <summary>Stage five's VALIDATE-STATUS clauses (§2023:14.9.50.4 GR6 e: the data items whose entries contain a clause "with a FOR phrase that
    /// references an element of the operand are updated ... in the order in which their data description entries are specified in the data division"),
    /// after the exception conditions the stage sets. For each occurrence of each entry's subject (§2023:13.18.62.4 GR8), its clauses in the order
    /// written until one takes effect (GR5): ERROR where an identifier-2's indicator is set to a kind its ON phrase names, or to any kind without one
    /// (GR2); NO ERROR where it is valid on those kinds (GR3); an occurrence not processed is neither (GR7). The clause that takes effect moves
    /// literal-1 or identifier-1 to the subject (GR4). Where none does and a clause names an element of the operand at that occurrence, the subject is
    /// initialized (GR6, GR7); otherwise it is unchanged.</summary>
    private ImmutableArray<EmitStmt> EmitStatuses(BoundValidate v, int id)
    {
        if (v.Statuses.Count == 0) return [];
        var b = B;
        int entryNumber = 0, read = 0;
        var written = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var entry in v.Statuses)
        {
            string doneName = NameStems.ValidateStatusDone.At(id, entryNumber), referencedName = NameStems.ValidateStatusReferenced.At(id, entryNumber);
            entryNumber++;
            ImmutableArray<EmitStmt> Occurrence(int dimension)
            {
                if (dimension < entry.Occurrences.Count)
                {
                    var d = entry.Occurrences[dimension];
                    var o = b.NewLocal(LocalNames.Of(d.Var), Long);
                    Tree.Declare(d.Var, o);
                    // each occurrence of the subject (GR8)
                    return Scoped([For(o, b.Constant(Long, (long)d.Occurs), Occurrence(dimension + 1))]);
                }
                var done = b.NewLocal(doneName, Bool);
                var referenced = b.NewLocal(referencedName, Bool);
                var subject = ImmutableArray.CreateBuilder<EmitStmt>();
                subject.Add(b.LocalDecl(done, b.Constant(Bool, false)));
                subject.Add(b.LocalDecl(referenced, b.Constant(Bool, false)));
                foreach (var clause in entry.Clauses)
                {
                    if (clause.For.Count == 0) continue;   // it names no element of this operand
                    // the clauses in the order written, until one takes effect (GR5)
                    var notDone = b.Unary(UnaryOp.Not, b.Load(b.LocalAt(done)));
                    var clauseRun = ImmutableArray.CreateBuilder<EmitStmt>();
                    var effects = new List<EmitExpr>(clause.For.Count);
                    foreach (var r in clause.For)
                    {
                        var state = b.NewLocal(NameStems.ValidateStatusState.At(id, read++), Int);
                        clauseRun.AddRange(DeclareState(r, state));
                        clauseRun.Add(b.Commented(b.If(b.Binary(BinaryOp.NotEqual, b.Load(b.LocalAt(state)), I(NotAnElement)),
                            b.Block(b.Do(b.Store(b.LocalAt(referenced), b.Constant(Bool, true))))), "identifier-2 references an element of the operand (GR6)"));
                        effects.Add(Effect(state, clause.Error, (int)clause.On));
                    }
                    // the implicit MOVE into the subject (GR4)
                    clauseRun.Add(b.If(b.Chain(LogicalOp.OrElse, effects), b.Block([.. Steps(clause.Reads), .. move.Emit(clause.Move),
                        b.Do(b.Store(b.LocalAt(done), b.Constant(Bool, true)))])));
                    subject.Add(b.If(notDone, b.Block(clauseRun.ToImmutable())));
                }
                // GR6, GR7: an implicit INITIALIZE without the VALUE or REPLACING phrases
                subject.Add(b.If(b.Logical(LogicalOp.AndAlso, b.Unary(UnaryOp.Not, b.Load(b.LocalAt(done))), b.Load(b.LocalAt(referenced))),
                    b.Block(initialize.Emit(entry.Initialize))));
                return [b.Commented(b.Block(subject.ToImmutable()), "one occurrence of the subject of a VALIDATE-STATUS entry (§2023:13.18.62.4 GR8)", CommentPlacement.OwnLine)];
            }
            written.AddRange(Occurrence(0));
        }
        return Bannered(written.ToImmutable(), "VALIDATE — stage five, the VALIDATE-STATUS clauses that name an element of the operand, in data-division order "
            + "(ISO §2023:14.9.50.4 GR6 e; §2023:13.18.62.4)");
    }

    /// <summary>Whether the clause takes effect on the state <paramref name="state"/> one of its identifier-2s holds (§2023:13.18.62.4 GR2, GR3): ERROR where the state is a kind,
    /// any (GR2 a) or one the ON phrase names (GR2 b); NO ERROR where it is valid, on every kind (GR3 a) or on the kinds the ON phrase names (GR3 b). A state not processed or
    /// outside the operand is neither.</summary>
    private EmitExpr Effect(Local state, bool error, int on)
    {
        var b = B;
        EmitExpr State() => b.Load(b.LocalAt(state));
        EmitExpr OnKinds(BinaryOp test) => b.Binary(test, b.Binary(BinaryOp.And, State(), I(on)), I(0));
        return (error, on) switch
        {
            (true, 0) => b.Binary(BinaryOp.Greater, State(), I(Valid)),                                                           // GR2 a: not its initial valid value
            (true, _) => b.Logical(LogicalOp.AndAlso, b.Binary(BinaryOp.Greater, State(), I(Valid)), OnKinds(BinaryOp.NotEqual)),   // GR2 b: a kind the ON phrase names
            (false, 0) => b.Binary(BinaryOp.Equal, State(), I(Valid)),                                                                // GR3 a: still its initial valid value
            (false, _) => b.Logical(LogicalOp.AndAlso, b.Binary(BinaryOp.GreaterOrEqual, State(), I(Valid)), OnKinds(BinaryOp.Equal)),  // GR3 b: none of the kinds named
        };
    }

    /// <summary>Declare <paramref name="state"/>, the indicator one VALIDATE-STATUS clause reads: the element's at the occurrence the read names, not processed where stage one did
    /// not reach it, and <see cref="NotAnElement"/> where the occurrence lies outside the operand (identifier-1's subscripts pin another occurrence of a table above it).</summary>
    private ImmutableArray<EmitStmt> DeclareState(ValidateStatusRead r, Local state)
    {
        var b = B;
        var indicator = _targets[r.Target];
        if (r.Occurrence.Count == 0) return [b.LocalDecl(state, b.Load(b.LocalAt(indicator)))];
        var pinned = r.Target.Pinned;
        EmitExpr absent = pinned.Count == 0 ? I(NotProcessed)
            : b.Conditional(b.Chain(LogicalOp.AndAlso, [.. pinned.Select((p, d) => (EmitExpr)b.Binary(BinaryOp.Equal, Tree.LongPositionOf(r.Occurrence[d]), Tree.LongPositionOf(p)))]),
                I(NotProcessed), I(NotAnElement));
        var found = b.NewLocal(state.Name + "v", Int);
        var dictionary = (GenericInstance)indicator.Type;
        return [b.LocalDecl(state), b.LocalDecl(found), b.Do(b.Store(b.LocalAt(state), b.Conditional(
            b.Call(RuntimeRefs.Dictionary_2.TryGetValue.On([.. dictionary.Args]), b.Load(b.LocalAt(indicator)), Key(r.Occurrence), b.AddressOf(b.LocalAt(found), EmitRefKind.Out)),
            b.Load(b.LocalAt(found)), absent)))];
    }

    /// <summary>A marked element at one occurrence (<see cref="ValidateStatusMark"/>): stage one (<paramref name="first"/>) records it processed, valid
    /// so far (§2023:14.9.50.4 GR5), and every stage adds the kinds the elements of <paramref name="body"/> take to its indicator (<see cref="Flag"/>).</summary>
    private ImmutableArray<EmitStmt> Mark(ValidateStatusMark m, bool first, Func<ImmutableArray<EmitStmt>> body)
    {
        var b = B;
        var indicator = _targets[m.Target];
        var block = ImmutableArray.CreateBuilder<EmitStmt>();
        var slot = new Slot(indicator, null);
        if (m.Occurrence.Count > 0)
        {
            var key = b.NewLocal(indicator.Name + "k", KeyType(m.Occurrence.Count));
            block.Add(b.LocalDecl(key, Key(m.Occurrence)));
            slot = new Slot(indicator, key);
        }
        if (first) block.Add(b.Commented(slot.Assign(b, I(Valid)), "processed: its indicator is assigned the initial valid value (GR5)"));
        _marks.Add(slot);
        block.AddRange(body());
        _marks.RemoveAt(_marks.Count - 1);
        return [b.Commented(b.Block(block.ToImmutable()), "an element a VALIDATE-STATUS clause names, at this occurrence (ISO §2023:14.9.50.4 GR5)", CommentPlacement.OwnLine)];
    }

    /// <summary>The statement that adds <paramref name="kind"/> to an element's indicator and to the indicator of every marked element enclosing it
    /// (<see cref="Mark"/>; GR6 e: a group "is considered invalid" on the kinds its subordinates are).</summary>
    private ImmutableArray<EmitStmt> Flag(Local indicator, int kind)
    {
        var b = B;
        var own = new Slot(indicator, null).Add(b, I(kind));
        return _marks.Count == 0 ? [own] : [b.Block([own, .. _marks.Select(m => m.Add(b, I(kind)))])];
    }

    /// <summary>The key of an occurrence: its occurrence numbers, outermost first, one <c>long</c> or a value tuple of them.</summary>
    private EmitExpr Key(IReadOnlyList<Position> occurrence)
    {
        if (occurrence.Count == 1) return Tree.LongPositionOf(occurrence[0]);
        var numbers = occurrence.Select(Tree.LongPositionOf).ToImmutableArray();
        return B.New(TupleConstructor(occurrence.Count).On([.. Enumerable.Repeat<EmitType>(Long, occurrence.Count)]), numbers);
    }

    /// <summary>The type of <see cref="Key"/> for <paramref name="dimensions"/> occurrence numbers.</summary>
    private static EmitType KeyType(int dimensions) =>
        dimensions == 1 ? Long : new GenericInstance(TupleConstructor(dimensions).DeclaringType, [.. Enumerable.Repeat<EmitType>(Long, dimensions)]);

    /// <summary>The indicators of an element in a table, by occurrence (<see cref="Key"/>).</summary>
    private static EmitType IndicatorsByOccurrence(int dimensions) => new GenericInstance(RuntimeRefs.Types.Dictionary_2, [KeyType(dimensions), Int]);

    /// <summary>The constructor of the value tuple of <paramref name="dimensions"/> occurrence numbers. A table is nested seven levels deep at most in the catalogue's tuples; a
    /// deeper key would need the eighth element's nesting (<c>TRest</c>), which no VALIDATE-STATUS entry has reached, and it is refused rather than mis-keyed.</summary>
    private static CtorRef TupleConstructor(int dimensions) => dimensions switch
    {
        2 => RuntimeRefs.ValueTuple_2.New,
        3 => RuntimeRefs.ValueTuple_3.New,
        4 => RuntimeRefs.ValueTuple_4.New,
        5 => RuntimeRefs.ValueTuple_5.New,
        6 => RuntimeRefs.ValueTuple_6.New,
        7 => RuntimeRefs.ValueTuple_7.New,
        _ => throw new InvalidOperationException($"VALIDATE: an occurrence key of {dimensions} occurrence numbers (a VALIDATE-STATUS element nested in more than seven tables)"),
    };

    /// <summary><c>for (long o = 1; o &lt;= count; o++) { body }</c>: <paramref name="count"/> is read before each occurrence.</summary>
    private For For(Local o, EmitExpr count, ImmutableArray<EmitStmt> body)
    {
        var b = B;
        return b.For([b.LocalDecl(o, b.Constant(Long, 1L))], b.Binary(BinaryOp.LessOrEqual, b.Load(b.LocalAt(o)), count), b.PostIncrement(o), b.Block(body));
    }

    /// <summary>The counters of one table's VARYING clause at the start of occurrence <paramref name="occurrence"/>, at every stage that processes
    /// it (§2023:13.18.64.4 GR3: "For the first occurrence, the value of arithmetic-expression-1 is moved to data-name-1 ... For the second and
    /// subsequent occurrences, the value of arithmetic-expression-2 is added to data-name-1"), in the order written, so a BY may read a counter the
    /// clause set before it.</summary>
    private ImmutableArray<EmitStmt> EstablishCounters(IReadOnlyList<ValidateCounter> counters, Local occurrence, LabelRef? unsuccessful)
    {
        if (counters.Count == 0) return [];
        var b = B;
        return [b.If(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(occurrence)), b.Constant(Long, 1L)),
            b.Block([.. counters.SelectMany(c => SetCounter(c, first: true, unsuccessful))]),
            b.Block([.. counters.SelectMany(c => SetCounter(c, first: false, unsuccessful))]))];
    }

    /// <summary>Fill the temporaries of <paramref name="defaults"/>: the statement's default values ahead of stage one
    /// (<see cref="BoundValidate.Defaults"/>), or, by stage one at each occurrence once the counters hold its values, the cell of a default that
    /// depends on the occurrence (<see cref="ValidateLoop.Establishes"/>, <see cref="ValidatePinned.Establishes"/>). Each runs its selection steps first (<see cref="ValidateDefault.Reads"/>).</summary>
    private ImmutableArray<EmitStmt> Establish(IReadOnlyList<ValidateDefault> defaults)
    {
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var d in defaults)
        {
            run.AddRange(Steps(d.Reads));
            if (d.FromClause is { } fromClause) run.AddRange(move.Emit(fromClause));
            if (d.Initialize is { } init) run.AddRange(initialize.Emit(init));
        }
        return run.ToImmutable();
    }

    /// <summary>One counter at one occurrence: arithmetic-expression-1 moved to it (<paramref name="first"/>) or arithmetic-expression-2 added, each
    /// 1 when its phrase is absent, after the functions the expression activates. The value lands as the counter's integer
    /// (<c>VaryingCounters.Integer</c>); a noninteger value is EC-VALIDATE-VARYING, "the execution of the VALIDATE statement is unsuccessful, and the
    /// content of the receiving items is undefined" (§2023:13.18.64.4 GR6), raised here when its checking is enabled. A scale-0 fixed-point value is
    /// an integer by construction. <paramref name="unsuccessful"/> is the statement's end label when the condition is raised, null when its checking
    /// is not enabled.</summary>
    private ImmutableArray<EmitStmt> SetCounter(ValidateCounter c, bool first, LabelRef? unsuccessful)
    {
        var b = B;
        var counter = _counters[c.Counter];
        string phrase = first ? "FROM" : "BY";
        string rule = first ? "§2023:13.18.64.4 GR3a" : "§2023:13.18.64.4 GR3b";
        EmitStmt Land(EmitExpr value, string why) => b.Commented(b.Do(b.Store(b.LocalAt(counter),
            first ? value : b.Call(RuntimeRefs.Int128.op_Addition, null, b.Load(b.LocalAt(counter)), value))), why);
        if ((first ? c.From : c.By) is not { } e)
            return [Land(WideOf(b.Constant(Int, 1)), $"VARYING {c.Name}: no {phrase} phrase ({rule})")];
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        if (e is BoundUdfEvaluatedExpr carried)
        {
            run.AddRange(Steps(carried.Activations));
            e = carried.Inner;
        }
        NumX x = num.Render(e, ReceiverContext.None);
        ImmutableArray<EmitExpr> args;
        MethodRef integer;
        if (x.Real || x.Dec)
        {
            args = [x.Node];
            integer = x.Real ? RuntimeRefs.VaryingCounters.Integer_Double_RefBoolean : RuntimeRefs.VaryingCounters.Integer_CobolDec_RefBoolean;
        }
        else
        {
            var unscaled = NumericRenderer.AlignNode(x, x.Scale);
            if (x.Scale == 0 && !x.U)
            {
                run.Add(Land(WideOf(unscaled), $"VARYING {c.Name} {phrase} ({rule})"));
                return run.ToImmutable();
            }
            args = [WideOf(unscaled), b.Constant(Int, x.Scale)];
            integer = RuntimeRefs.VaryingCounters.Integer_Int128_Int32_RefBoolean;
        }
        var integral = b.NewLocal(counter.Name + "ok", Bool);
        run.Add(b.LocalDecl(integral));
        var landed = b.Call(integer, null, [.. args, b.AddressOf(b.LocalAt(integral), EmitRefKind.Out)]);
        if (unsuccessful is null)
        {
            run.Add(Land(landed, $"VARYING {c.Name} {phrase} ({rule}; EC-VALIDATE-VARYING not enabled)"));
            return run.ToImmutable();
        }
        run.Add(Land(landed, $"VARYING {c.Name} {phrase} ({rule})"));
        string why = $"VALIDATE: VARYING {c.Name} {phrase} evaluated to a noninteger value (ISO §2023:13.18.64.4 GR6)";
        var notIntegral = b.Unary(UnaryOp.Not, b.Load(b.LocalAt(integral)));
        var raise = ImmutableArray.CreateBuilder<EmitStmt>();
        if (_restoreRecord is { } restore) raise.Add(restore());
        raise.AddRange(ec.RaiseCondition(VaryingEc, why, () => b.Constant(Str, why)));
        _endReached = true;
        raise.Add(b.Commented(b.Goto(unsuccessful), "resumed: the statement is unsuccessful and ends here (§2023:13.18.64.4 GR6; §2023:14.9.33.4 GR2a)"));
        run.Add(b.If(notIntegral, b.Block(raise.ToImmutable())));
        return run.ToImmutable();
    }

    /// <summary><paramref name="value"/> as the <c>Int128</c> a counter holds: an <c>int</c> or <c>long</c> through <c>Int128</c>'s implicit operator, as C# converts it.</summary>
    private EmitExpr WideOf(EmitExpr value)
    {
        var b = B;
        return value.Type switch
        {
            PrimitiveType { Kind: Primitive.Int128 } => value,
            PrimitiveType { Kind: Primitive.Int64 } => b.Convert(value, Wide, ConversionKind.UserDefined, isImplicit: false, RuntimeRefs.Int128.op_Implicit_Int64),
            PrimitiveType { Kind: Primitive.Int32 } => b.Convert(value, Wide, ConversionKind.UserDefined, isImplicit: false, RuntimeRefs.Int128.op_Implicit_Int32),
            _ => throw new InvalidOperationException($"VALIDATE: a VARYING counter's value of type {EmitTypeText.Format(value.Type)}, which no Int128 operator takes"),
        };
    }

    private EmitExpr I(int value) => B.Constant(Int, value);

    /// <summary>The declarations of a list a stage-one walk fills in walk order and every later stage reads back by its cursor (<paramref name="held"/>).</summary>
    private ImmutableArray<EmitStmt> HeldList(string record, string cursor, EmitType element, string why, out Held held)
    {
        var b = B;
        var list = b.NewLocal(record, new GenericInstance(RuntimeRefs.Types.List_1, [element]));
        var at = b.NewLocal(cursor, Int);
        held = new Held(list, at);
        return [b.Commented(b.LocalDecl(list, b.New(RuntimeRefs.List_1.New.On(element))), why), b.LocalDecl(at, I(0))];
    }

    /// <summary>What stage one holds for the later stages: one local (<paramref name="Cursor"/> null), or a list read back in walk order by its cursor.</summary>
    private readonly record struct Held(Local Record, Local? Cursor)
    {
        /// <summary>The next entry of the list, <c>record[cursor++]</c>.</summary>
        public EmitExpr Next(EmitBuilder b, EmitType element) =>
            b.Call(RuntimeRefs.List_1.get_Item.On(element), b.Load(b.LocalAt(Record)), b.PostIncrement(Cursor ?? throw new InvalidOperationException("a held value that is no list has no next entry")));
    }

    /// <summary>An indicator: an <c>int</c> local (<paramref name="Key"/> null), or the entry of a dictionary of them at the occurrence the key local holds.</summary>
    private readonly record struct Slot(Local Indicators, Local? Key)
    {
        private MethodRef Accessor(MethodRef open) => open.On([.. ((GenericInstance)Indicators.Type).Args]);

        public EmitExpr Read(EmitBuilder b) => Key is { } key
            ? b.Call(Accessor(RuntimeRefs.Dictionary_2.get_Item), b.Load(b.LocalAt(Indicators)), b.Load(b.LocalAt(key)))
            : b.Load(b.LocalAt(Indicators));

        public EmitStmt Assign(EmitBuilder b, EmitExpr value) => Key is { } key
            ? b.Do(b.Call(Accessor(RuntimeRefs.Dictionary_2.set_Item), b.Load(b.LocalAt(Indicators)), b.Load(b.LocalAt(key)), value))
            : b.Do(b.Store(b.LocalAt(Indicators), value));

        /// <summary><c>indicator |= kind</c>; of a dictionary's entry, the compound assignment through its indexer, which evaluates the dictionary and the key once.</summary>
        public EmitStmt Add(EmitBuilder b, EmitExpr kind) => Key is { } key
            ? b.Do(b.IndexerCompound(b.Load(b.LocalAt(Indicators)), Accessor(RuntimeRefs.Dictionary_2.get_Item), Accessor(RuntimeRefs.Dictionary_2.set_Item),
                b.Load(b.LocalAt(key)), BinaryOp.Or, kind))
            : Assign(b, b.Binary(BinaryOp.Or, Read(b), kind));
    }

    /// <summary>A stage whose rendering of one element is the given function, taking a group where <paramref name="order"/> says.</summary>
    private sealed class ElementStage(GroupOrder order, Func<ValidateElement, ImmutableArray<EmitStmt>> render) : IValidateElementStage
    {
        public GroupOrder Order => order;
        public ImmutableArray<EmitStmt> Element(ValidateElement e) => render(e);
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
    private ImmutableArray<EmitStmt> Walk(IReadOnlyList<ValidateStep> steps, IValidateElementStage stage, StagePlan plan, bool first)
    {
        var b = B;
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        if (!first)
            foreach (var cursor in plan.Presence.Values.Select(p => p.Cursor).Concat(plan.Counts.Values.Select(c => c.Cursor)))
                if (cursor is not null) run.Add(b.Do(b.Store(b.LocalAt(cursor), I(0))));
        var walker = new StageWalker(this, stage, plan, first);
        foreach (var step in steps) run.AddRange(step.Accept(walker));
        return run.ToImmutable();
    }

    /// <summary>What every stage's walk shares: the occurrence counts stage one fixed (§2002:14.8.46.3 GR7c), and the record of each PRESENT WHEN
    /// clause's answer with its read cursor, null for a subject outside every loop.</summary>
    private sealed record StagePlan(Dictionary<ValidateLoop, Held> Counts, Dictionary<ValidatePresent, Held> Presence,
        Func<IReadOnlyList<ValidateCounter>, Local, ImmutableArray<EmitStmt>> EstablishCounters, Func<IReadOnlyList<ValidateDefault>, ImmutableArray<EmitStmt>> Establish,
        Func<ValidateStatusMark, bool, Func<ImmutableArray<EmitStmt>>, ImmutableArray<EmitStmt>> Mark);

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
        public IEnumerable<(ValidatePresent Present, bool InLoop)> Visit(ValidateEstablish e) => [];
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
        public IEnumerable<ValidateLoop> Visit(ValidateEstablish e) => [];
        public IEnumerable<ValidateLoop> Visit(ValidateStatusMark m) => m.Body.SelectMany(step => step.Accept(this));
    }

    /// <summary>What one stage builds for one element, and where it takes a group against its subordinates.</summary>
    private interface IValidateElementStage
    {
        GroupOrder Order { get; }
        ImmutableArray<EmitStmt> Element(ValidateElement e);
    }

    /// <summary>One stage's walk of the steps: each visit returns the statements of its step.</summary>
    private sealed class StageWalker(ValidateEmitter owner, IValidateElementStage stage, StagePlan plan, bool first) : IValidateStepVisitor<ImmutableArray<EmitStmt>>
    {
        private EmitBuilder B => owner.B;

        public ImmutableArray<EmitStmt> Visit(ValidateElement e) => stage.Element(e);

        /// <summary>The statements of <paramref name="steps"/>, in order.</summary>
        private ImmutableArray<EmitStmt> Each(IEnumerable<ValidateStep> steps)
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (var step in steps) run.AddRange(step.Accept(this));
            return run.ToImmutable();
        }

        public ImmutableArray<EmitStmt> Visit(ValidateLoop l)
        {
            var b = B;
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            // §2023:14.9.50.4 GR7c: the DEPENDING item is evaluated as soon as the format validation stage meets the table; the count every stage
            // reads (l.Count) is that hold.
            if (first && l.Hold.Count > 0) run.AddRange(owner.Steps(l.Hold));
            // A loop the binder kept for its hold alone: no occurrence has a step, and no counter's evaluation is observable.
            if (l.Body.Count == 0 && (!first || l.Establishes.Count == 0) && !owner.EvaluatesCounters(l))
                return run.ToImmutable();
            EmitExpr count = owner.Tree.OccurrenceCount(l.Count);
            if (plan.Counts.TryGetValue(l, out var held))
            {
                const string read = "the DEPENDING item, evaluated as the format validation stage meets the table (GR7c)";
                // §2023:14.9.50.4 GR7c: stage one reads the count where it meets the table; every later stage reads stage one's.
                if (held.Cursor is null)
                {
                    if (first) run.Add(b.Commented(b.Do(b.Store(b.LocalAt(held.Record), count)), read));
                    count = b.Load(b.LocalAt(held.Record));
                }
                else
                {
                    var entry = b.NewLocal(held.Record.Name + "e", Long);
                    if (first)
                    {
                        run.Add(b.Commented(b.LocalDecl(entry, count), read));
                        run.Add(b.Do(b.Call(RuntimeRefs.List_1.Add.On(Long), b.Load(b.LocalAt(held.Record)), b.Load(b.LocalAt(entry)))));
                    }
                    else run.Add(b.Commented(b.LocalDecl(entry, held.Next(b, Long)), "the count stage one held for this entry (GR7c)"));
                    count = b.Load(b.LocalAt(entry));
                }
            }
            if (l.Counters.Count == 0)
            {
                run.AddRange(Occurrences(l, count));
                return run.ToImmutable();
            }
            // The counters of the table's VARYING clause, "an independent temporary integer data item that shall be large enough to contain the
            // maximum expected value" (§2023:13.18.64.4 GR1): Int128, the widest native fixed-point carrier, one per stage's walk.
            ImmutableArray<EmitStmt> block = [.. DeclareCounters(l.Counters), .. Occurrences(l, count)];
            run.Add(b.Commented(owner.ScopeBlock(block), $"VARYING {string.Join(", ", l.Counters.Select(c => c.Name))}: established for each occurrence at this stage (§2023:13.18.64.4 GR3)",
                CommentPlacement.OwnLine));
            return run.ToImmutable();
        }

        /// <summary>The counters of a VARYING clause, each an <c>Int128</c> local starting at zero, declared to the place tree for the conditions and places that read it.</summary>
        private ImmutableArray<EmitStmt> DeclareCounters(IReadOnlyList<ValidateCounter> counters)
        {
            var b = B;
            var declarations = ImmutableArray.CreateBuilder<EmitStmt>(counters.Count);
            foreach (var c in counters)
            {
                var counter = b.NewLocal(LocalNames.Of(c.Counter), Wide);
                owner.Tree.Declare(c.Counter, counter);
                owner._counters[c.Counter] = counter;
                declarations.Add(b.LocalDecl(counter, owner.WideOf(b.Constant(Int, 0))));
            }
            return declarations.MoveToImmutable();
        }

        private ImmutableArray<EmitStmt> Occurrences(ValidateLoop l, EmitExpr count)
        {
            var b = B;
            var i = b.NewLocal(LocalNames.Of(l.Var), Long);
            owner.Tree.Declare(l.Var, i);
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            body.AddRange(plan.EstablishCounters(l.Counters, i));
            if (first) body.AddRange(plan.Establish(l.Establishes));   // stage one assigns each occurrence's default to its cell (§2023:13.18.17.4 GR1)
            body.AddRange(Each(l.Body));
            return owner.Scoped([owner.For(i, count, body.ToImmutable())]);
        }

        /// <summary>The one occurrence identifier-1 pins in a table whose entry wrote a VARYING clause: its counters established for occurrences 1
        /// through the pinned one at this stage (§2023:13.18.64.4 GR3), the defaults that read them, then the steps below it, once.</summary>
        public ImmutableArray<EmitStmt> Visit(ValidatePinned p)
        {
            var b = B;
            var block = ImmutableArray.CreateBuilder<EmitStmt>();
            block.AddRange(DeclareCounters(p.Counters));
            var o = b.NewLocal(LocalNames.Of(p.Var), Long);
            owner.Tree.Declare(p.Var, o);
            var position = owner.Tree.LongPositionOf(p.Occurrence);
            block.Add(owner.For(o, position, plan.EstablishCounters(p.Counters, o)));
            if (first) block.AddRange(plan.Establish(p.Establishes));   // stage one assigns the occurrence's default to its cell (§2023:13.18.17.4 GR1)
            block.AddRange(Each(p.Body));
            return [b.Commented(owner.ScopeBlock(block.ToImmutable()),
                $"VARYING {string.Join(", ", p.Counters.Select(c => c.Name))}: identifier-1 is one occurrence; the counters hold its values (§2023:13.18.64.4 GR3)", CommentPlacement.OwnLine)];
        }

        public ImmutableArray<EmitStmt> Visit(ValidateGroup g)
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            if (stage.Order is GroupOrder.BeforeSubordinates) run.AddRange(stage.Element(g.Group));
            run.AddRange(Each(g.Members));
            if (stage.Order is GroupOrder.AfterSubordinates) run.AddRange(stage.Element(g.Group));
            return run.ToImmutable();
        }

        /// <summary>A default stage one establishes at its element's place; no other stage acts on it.</summary>
        public ImmutableArray<EmitStmt> Visit(ValidateEstablish e) => first ? plan.Establish([e.Default]) : [];

        /// <summary>An element a VALIDATE-STATUS clause names, at this occurrence (<see cref="ValidateEmitter.Mark"/>).</summary>
        public ImmutableArray<EmitStmt> Visit(ValidateStatusMark m) => plan.Mark(m, first, () => Each(m.Body));

        /// <summary>A present subject: stage one evaluates condition-2 and records the answer (§2023:13.18.41.4 GR5); every stage processes the subject
        /// and its subordinates only where it is true (GR5 a, b).</summary>
        public ImmutableArray<EmitStmt> Visit(ValidatePresent p)
        {
            var b = B;
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            var held = plan.Presence[p];
            const string evaluated = "PRESENT WHEN condition-2, evaluated at the beginning of format validation (§2023:13.18.41.4 GR5)";
            EmitExpr present;
            if (!first) present = held.Cursor is null ? b.Load(b.LocalAt(held.Record)) : held.Next(b, Bool);
            else if (held.Cursor is null)
            {
                run.Add(b.Commented(b.Do(b.Store(b.LocalAt(held.Record), owner.Cond.Node(p.Present))), evaluated));
                present = b.Load(b.LocalAt(held.Record));
            }
            else
            {
                var answer = b.NewLocal(held.Record.Name + "t", Bool);
                run.Add(b.Commented(b.LocalDecl(answer, owner.Cond.Node(p.Present)), evaluated));
                run.Add(b.Do(b.Call(RuntimeRefs.List_1.Add.On(Bool), b.Load(b.LocalAt(held.Record)), b.Load(b.LocalAt(answer)))));
                present = b.Load(b.LocalAt(answer));
            }
            run.Add(b.If(present, b.Block(Each(p.Body))));
            return run.ToImmutable();
        }
    }

    /// <summary>Stage one for one element: its format test, the first stage, so an occurrence that fails it was valid until now (GR5 NOTE: "An
    /// indicator is set to indicate an error only if it is in its initial valid state"). The default values it establishes (§2002:14.8.46.3 GR6 a,
    /// last paragraph) are held ahead of it (<see cref="BoundValidate.Defaults"/>).</summary>
    private sealed class FormatStage(ValidateEmitter owner, Dictionary<ValidateElement, Local> indicators) : IValidateElementStage
    {
        public GroupOrder Order => GroupOrder.BeforeSubordinates;

        public ImmutableArray<EmitStmt> Element(ValidateElement e)
        {
            if (e.FormatValid is not { } format || !indicators.TryGetValue(e, out var indicator)) return [];
            var b = owner.B;
            return [b.Commented(b.If(b.Unary(UnaryOp.Not, owner.Cond.Node(format)), b.Block(owner.Flag(indicator, InvalidOnFormat))),
                "invalid on format; the content is unchanged (GR5)")];
        }
    }

    /// <summary>Stage two for one element (§2002:13.16.17.3): the item's default value when one is established and DEFAULT NONE is not specified
    /// (GR3), nothing when it is (GR4), and otherwise the item's content (GR2), moved to each identifier-1 in the order written (GR6).</summary>
    private sealed class DistributionStage(ValidateEmitter owner) : IValidateElementStage
    {
        public GroupOrder Order => GroupOrder.BeforeSubordinates;

        public ImmutableArray<EmitStmt> Element(ValidateElement e)
        {
            if (e.FromActual is not { } fromActual) return [];
            if (e.DefaultApplies is not { } applies) return Moved(fromActual);
            var b = owner.B;
            var test = owner.Cond.Node(applies);
            var established = b.Block(e.FromDefault is { } fromDefault ? Moved(fromDefault) : []);
            var actual = b.Block(Moved(fromActual));
            return [e.FromDefault is null
                ? b.Commented(b.If(test, established, actual), "DEFAULT NONE: a default is established, so the receivers are unchanged (§2002:13.16.17.3 GR4)")
                : b.If(test, established, actual)];
        }

        /// <summary>The MOVEs <paramref name="moves"/>, in the order written (GR6).</summary>
        private ImmutableArray<EmitStmt> Moved(IEnumerable<BoundMove> moves) => [.. moves.SelectMany(m => owner.Moves.Emit(m))];
    }
}
