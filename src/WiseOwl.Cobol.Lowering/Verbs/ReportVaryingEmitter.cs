// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>THE VARYING CLAUSE (ISO §2023:13.18.64): the counters in scope at one occurrence of an entry, declared as compose-locals (<see cref="VaryingCounters"/>) for a line's
/// placement, a PRESENT WHEN condition and a SUM addend alike, and which of them have a value there (<see cref="CounterValues"/>).</summary>
internal sealed class ReportVaryingEmitter(EmitContext ctx, NumericRenderer num, EcState ecState, ReportClauseEmitter clauses) : ReportEmitter(ctx)
{
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Dbl = new(Primitive.Double);

    private const string CounterWithoutValue = "no function was activated, so the counter has no value, nor has what names it (§2023:14.9.16.4 GR8)";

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
    /// <para>⛔ A COUNTER WITHOUT A VALUE (<see cref="ReportClauseEmitter.WithoutValue"/>). With <paramref name="valued"/>, each counter is evaluated in a window of its own, and one whose evaluation can
    /// be left gets an answer there, which is false where it has no value or a counter its expressions name has none; the reader asks the answers of the counters it names. Without
    /// it (a printable item, which is not placed when its VARYING clause has no value) nothing is caught here, and the condition leaves the placement.</para></summary>
    public List<EmitStmt> VaryingCounters(ReportModel r, IReadOnlyList<ReportVaryingUse> varyings, int rep, CounterValues? valued = null)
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
            if (ecState.Active && ecState.ArgumentEvaluations > before) valued?.Answer(b, Ctx.Names, counter);
            return (steps, result, before);
        }
        // The counter's local takes FROM's value (or the closed form's): in its declaration, or, where it can be without one, in a window that answers for it.
        void Establish(ReportVaryingModel counter, IEnumerable<ReportVaryingModel> named, (List<EmitStmt> Steps, EmitExpr Value, int Before) evaluated, string comment)
        {
            var asked = valued?.Of(named) ?? [];
            if (!asked.IsEmpty) valued!.Answer(b, Ctx.Names, counter);
            if (valued?.Of([counter]) is not [var answer])
            {
                statements.AddRange(evaluated.Steps);
                statements.Add(b.Commented(b.LocalDecl(Declare(counter), evaluated.Value), comment));
                return;
            }
            var local = Declare(counter);
            statements.Add(b.LocalDecl(local, b.Default(Wide)));
            statements.AddRange(WhereValued(asked, clauses.WithoutValue(evaluated.Before,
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
            if (uses.Any(u => u.Counter.Recurrent || ReportClauseEmitter.StepsOf(u.Counter.By) is not null))
            {
                foreach (var counter in uses.Select(u => u.Counter))
                    Establish(counter, counter.NamedBy(counter.FromWords), Evaluate(counter, steps =>
                    {
                        steps.AddRange(clauses.Steps(ReportClauseEmitter.StepsOf(counter.From)));
                        return VaryValue(r, counter, counter.From, "FROM");
                    }), $"VARYING {counter.Name} FROM (§2023:13.18.64.4 GR3a)");
                if (n > 0)
                {
                    var vi = b.NewLocal("__vi", Int);
                    var advances = uses.Select(u => (u.Counter, By: Evaluate(u.Counter, steps =>
                    {
                        steps.AddRange(clauses.Steps(ReportClauseEmitter.StepsOf(u.Counter.By)));
                        return VaryValue(r, u.Counter, u.Counter.By, "BY");
                    }))).ToList();
                    // A BY may name a counter of its own entry on either side of it in the clause, so the counters that can be without a value are all known before a step is written.
                    if (valued is not null)
                        while (advances.FirstOrDefault(a => valued.Of([a.Counter]).IsEmpty && !valued.Of(a.Counter.NamedBy(a.Counter.ByWords)).IsEmpty) is { Counter: { } dependent })
                            valued.Answer(b, Ctx.Names, dependent);
                    var step = new List<EmitStmt>();
                    foreach (var (counter, by) in advances)
                    {
                        if (!Tree.Places.TryLocal(counter.Local, out var local)) throw new InvalidOperationException($"VARYING counter {counter.Name} is advanced before it is declared");
                        List<EmitStmt> advance = [.. by.Steps, b.Do(b.Store(b.LocalAt(local), k.Add(Read(local), by.Value)))];
                        step.AddRange(valued?.Of([counter]) is [var answer]
                            ? WhereValued(valued.Of(counter.NamedBy(counter.ByWords).Append(counter)), clauses.WithoutValue(by.Before, advance, CounterWithoutValue, Without(answer)), Without(answer))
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
                    steps.AddRange(clauses.Steps(ReportClauseEmitter.StepsOf(counter.From)));
                    var from = VaryValue(r, counter, counter.From, "FROM");
                    return n == 0 ? from : k.Add(from, k.Mul(I(n), VaryValue(r, counter, counter.By, "BY")));
                }), n == 0 ? $"VARYING {counter.Name}, occurrence 1 (§2023:13.18.64.4 GR3a)" : $"VARYING {counter.Name}, occurrence {n + 1} (§2023:13.18.64.4 GR3)");
        }
        if (valued is not null) statements.InsertRange(0, valued.Answers.Select(answer => b.LocalDecl(answer, b.Constant(Bool, true))));
        return statements;
    }

    /// <summary>⛔ WHICH VARYING COUNTERS HAVE A VALUE, for the readers of one declaration of them (<see cref="VaryingCounters"/>): an answer for each counter whose evaluation a
    /// condition in an argument can leave, true until it has. A counter with no answer always has a value.</summary>
    internal sealed class CounterValues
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
    public List<EmitStmt> WhereValued(ImmutableArray<Local> counters, List<EmitStmt> evaluation, params ImmutableArray<EmitStmt> otherwise)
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
    /// under the presenting statement's EC-SIZE checking (<see cref="ReportClauseEmitter.UnderPresentingChecking(Func{EmitExpr})"/>).</summary>
    private EmitExpr VaryValue(ReportModel r, ReportVaryingModel v, BoundExpr? e, string phrase) =>
        ReportClauseEmitter.InnerOf(e) is not { } value ? K.W(I(1)) : clauses.UnderPresentingChecking(() => VaryInteger(r, v, value, phrase));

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
}
