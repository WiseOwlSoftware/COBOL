// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The SUM clause (ISO §2023:13.18.54): the registration of a report's counters with the groups that print them, the additions a GENERATE drives, and the rolled totals and the UPON
/// details of another report, which register once every engine and group exists (<see cref="CrossEngineAdditions"/>).</summary>
internal sealed class ReportSumEmitter(EmitContext ctx, NumericRenderer num, EcState ecState, ReportClauseEmitter clauses, ReportVaryingEmitter varying, ReportPresenceEmitter presence) : ReportEmitter(ctx)
{
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly EmitType Apply = new GenericInstance(RuntimeRefs.Types.Func_2, [Wide, Wide]);
    private static readonly ArrayType Names = new(Str);

    private const string AddendWithoutValue = "no function was activated, so the addend has no value and adds nothing (§2023:14.9.16.4 GR8, §2023:13.18.54.4 GR9)";

    /// <summary>The SUM counters of <paramref name="r"/> (§2023:13.18.54): each counter's registration with the group that prints it and its generate-driven terms.
    /// One carrier, never a narrowing cast. The counter, every addend and
    /// the term's total are Int128 end to end (the carrier the compiler gives every 19-38-digit numeric
    /// item) and GR1's digit count (up to the 31 digit positions a numeric PICTURE may describe,
    /// §2023:13.18.40.3 SR14) is the engine's capacity. An alignment or a term
    /// total past Int128 is past every counter's capacity: the checked Align raises CobolSizeError and the
    /// checked term sum OverflowException, and the engine takes either as GR3's size error.
    /// The arithmetic mode (§2023:11.9.5.2 GR1 NATIVE / GR3 STANDARD-DECIMAL, both name the SUM clause) selects
    /// how each addend is evaluated: an arithmetic-expression addend renders through the unit's own lane
    /// (a CobolDec SDIDI under STANDARD-DECIMAL, landed by NumericRenderer.AlignNode's Dec arm), exactly as the
    /// same expression in a COMPUTE would. The accumulation itself is one aligned addition of two
    /// fixed-point values ≤ 31 digits each, whose ≤ 32-digit exact result both engines represent without
    /// rounding (§2023:8.8.1.5.2, a 34-digit SDIDI never rounds a ≤ 34-digit value), so the Int128 addition is
    /// the standard-decimal result as well as the native one.</summary>
    public IEnumerable<EmitStmt> Sums(ReportModel r, ReportGroupLocals groups)
    {
        var b = B;
        foreach (var sum in r.Sums)
        {
            int printedGi = r.Groups.IndexOf(sum.PrintedIn);
            // A conditioned SUM entry passes its slot in its group's presence snapshot: absent at a
            // presentation suppresses the end-of-group reset (§2023:13.18.41.4 GR3g / §2023:13.18.54.4 GR10), and the
            // printable face reads the same snapshot, so one answer governs both halves.
            int slot = ReportPresenceEmitter.PresencePlan.SlotOf(presence.PlanOf(r, sum.PrintedIn).Sums, sum);
            // GR1's digit count rides the registration: it is the counter's capacity, and an addition past it is
            // the GR3 size error that sets the entry's indicator.
            yield return b.Do(b.Call(RuntimeRefs.CobolReport.AddSum, Engine(r), I(sum.Id), I(sum.ResetLevel), groups.Of(r, printedGi),
                I(sum.Family.Register.Pic?.Digits ?? 0), slot >= 0 ? I(slot) : b.Omitted(RuntimeRefs.CobolReport.AddSum, 4)));
            // One term per `SUM … [UPON …]` group (§2023:13.18.54.3 SR1 + §2023:13.18.54.4 GR1/GR7c2):
            // the counter belongs to the ENTRY and the UPON filter to its own group. Each addend is the bound identifier's value (subscripts and
            // all) rendered through the one numeric renderer, so a table addend is an ordinary indexed read
            // rather than a run-time loud.
            foreach (var term in sum.Terms)
            {
                // A rolled total is not this term's GENERATE-driven addition: GR9 sums a clause's
                // addends "separately according to the above rules", and a data-name-1 addend's rule is GR7 a)/b),
                // added when its group is processed, so it registers with that group (RegisterRolled) and
                // this term keeps only the addends a GENERATE adds. A term of rolled addends alone adds nothing here.
                var driven = term.Addends.Where(a => !a.Rolled).ToList();
                if (driven.Count == 0) continue;
                // null = no UPON phrase (GR7 c) 1): every GENERATE for this report). An UPON phrase whose
                // operands were ALL rejected registers the empty filter instead, so a suppressed COBOL2046
                // accumulates on nothing rather than on everything: the absence of the phrase and the
                // failure to resolve it are opposite answers, and the fallback has to be the narrow one.
                // A detail of another report fires on that report's GENERATE, so it registers with that report's
                // engine (CrossEngineAdditions); only the details of this report stay in the local filter.
                var upon = term.Upon.Where(d => d.Detail is not null).ToList();
                var local = upon.Where(d => ReferenceEquals(d.Owner, r)).ToList();
                EmitExpr? filter = term.Upon.Count == 0 ? b.Constant(Names, null)
                    : upon.Count == 0 ? b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [Str]), null)
                    : local.Count > 0 ? b.ArrayInit(Str, [.. local.Select(d => (EmitExpr)b.Constant(Str, d.Detail!.Name!))])
                    : null;
                if (filter is null) continue;
                var additions = Additions(r, sum, driven.Select(a => new SumOperand(TotalOf(sum, a), a.Value, sum.CountersNamedBy(a))), $"report {r.Name}: SUM addend was rejected at bind (ISO §2023:13.18.54.3 SR5)");
                yield return b.Do(b.Call(RuntimeRefs.CobolReport.AddSumTerm, Engine(r), I(sum.Id), additions, filter));
            }
        }
    }

    /// <summary>The number of the sum <paramref name="addend"/> is added into. ISO §2023:13.18.54.4 GR9: "If the SUM clause specifies more than one addend, the result is the
    /// same as when all the addends were summed separately according to the above rules and the results added together", so each addend of the clause, whatever SUM phrase
    /// it is written in, has its own. At 1985 the clause has one, the counter (<see cref="DialectBehavior.SumAddendsAreTotalledSeparately"/>).</summary>
    private int TotalOf(ReportSumModel sum, ReportSumAddend addend)
    {
        if (!DialectBehaviors.IsActive(DialectBehavior.SumAddendsAreTotalledSeparately, Ctx.Data.DialectLevel)) return 0;
        if (!_totals.TryGetValue(addend, out int total))
        {
            int next = 0;
            foreach (var a in sum.Terms.SelectMany(t => t.Addends)) _totals[a] = next++;
            total = _totals[addend];
        }
        return total;
    }

    private readonly Dictionary<ReportSumAddend, int> _totals = new(ReferenceEqualityComparer.Instance);

    /// <summary>The additions of <paramref name="addends"/> into a SUM counter, the array the engine performs one after the other: the
    /// generate-driven term and the rolled registration both are this. <c>SUM A B</c> is <c>SUM A SUM B</c>: an addend finer than the counter loses its extra digits, and one
    /// too large for it is the size error, by itself (<see cref="TotalOf"/>). The clause is one operation of the arithmetic its addends put in force (§2002:8.8.1.3), decided at bind.</summary>
    private EmitExpr Additions(ReportModel r, ReportSumModel sum, IEnumerable<SumOperand> addends, string rejected, ReportItemOccurrence? source = null)
    {
        using var arithmetic = sum.NativeArithmetic is { } native ? Ctx.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
        return B.ArrayInit(RuntimeRefs.Types.SumAddition,
            [.. addends.Select(a => (EmitExpr)B.New(RuntimeRefs.SumAddition.New, I(a.Total), Addition(r, sum, a, rejected, source)))]);
    }

    /// <summary>One addition into a total of a SUM counter (<see cref="TotalOf"/>; "the counter" below is that total), as a closure. ISO §2023:13.18.54.4 GR3: "The adding is consistent with the
    /// general rules of the ADD statement with the ON SIZE ERROR phrase or, in the case of an arithmetic expression,
    /// the COMPUTE statement with the ON SIZE ERROR phrase", so it is
    /// <c>ADD addend TO counter</c>: the addend is the initial evaluation
    /// (<c>NumericRenderer.Sum</c>), combined with the counter's content at the wider of the two scales
    /// and stored once at the counter's scale with its capacity, its ROUNDED mode and its size-error test (the
    /// receiver's profile, GR1); an expression is an operand of <c>COMPUTE counter = counter + (expression)</c> (<see cref="Added"/>). The counter's content arrives as the closure's argument and the stored content is the
    /// closure's value. A null addend was refused at bind, and the closure then fails loudly rather than add nothing.
    /// <para>The combination is the final transfer into the counter (<c>outermost</c>), so under ARITHMETIC IS STANDARD, whose techniques "used in handling … the SUM
    /// clause" are standard arithmetic's (§2002:11.8.4.2 GR2), the standard intermediate data item is rounded to 31 digits as an ADD statement's is
    /// (§2002:8.8.1.3.1.3 situation 3).</para>
    /// <para>An addend without a value adds nothing and leaves the others (GR9): it is evaluated in its own window (<see cref="Addend"/>), and so is each VARYING counter
    /// (<see cref="ReportVaryingEmitter.VaryingCounters"/>), whose failure is passed on to the addends that name it and to no other.</para>
    /// <para>A rolled addend's own VARYING counters (§2023:13.18.64.4 GR3): the SOURCE operand of the entry a rolled total (<paramref name="source"/>)
    /// adds may name a VARYING counter in scope at that entry, whose value is the entry's own occurrence's, a compose-local when the entry prints. The
    /// addition runs when the entry's group is processed, so it declares the same locals for the occurrence it adds, by the one emission the compose uses
    /// (<see cref="ReportVaryingEmitter.VaryingCounters"/>), before the addends that read them.</para></summary>
    private EmitExpr Addition(ReportModel r, ReportSumModel sum, SumOperand addend, string rejected, ReportItemOccurrence? source)
    {
        var b = B;
        var family = sum.Family;
        var rcv = new ReceiverContext(family.Scale, Real: false, sum.Rounding, Checks: SizeChecks.All,
            IntegerDigits: Math.Max(0, (family.Register.Pic?.DigitPositions ?? 0) - family.Scale), Rounded: sum.HasRoundedPhrase);
        var counter = b.NewLocal("__c", Wide);
        var body = new List<EmitStmt>();
        var valued = new ReportVaryingEmitter.CounterValues();
        // The counters an addend names stand at the occurrence whose value it is: a rolled addend's source entry's, or, for an addend
        // read at a GENERATE, this sum counter's own (§2023:13.18.64.4 GR3, GR4; §2023:13.18.54.4 GR1).
        if (addend.Counters.Count > 0)
            body.AddRange(source is null ? varying.VaryingCounters(r, sum.Varyings, 0, valued)
                : varying.VaryingCounters(source.Family.Report, source.Varyings, source.Family.Columns > 1 ? source.Coordinates[^1] : 0, valued));
        // The addend's operand-evaluation steps run inside the closure, before the addition reads it: the addition is the addend's evaluation (GR3's ADD / COMPUTE).
        var apply = addend.Value is { } value
            ? NumericRenderer.StoreNode(Added(new NumX(Read(counter), family.Scale), value, Addend(value, valued.Of(addend.Counters), rcv, body), rcv),
                Tree.Places.Profile(family.Register), sum.Rounding, raiseOnSizeError: true)
            : K.Loud(Wide, rejected);
        body.Add(b.Return(apply));
        return Closures.Lambda(b, [counter], [.. body], Apply, isStatic: false);
    }

    /// <summary>The addition's result: <c>ADD addend TO counter</c>, or for an arithmetic expression <c>COMPUTE counter = counter + (expression)</c>
    /// (§2023:13.18.54.4 GR3), whose addition is an operation of the expression, by the techniques of the arithmetic in effect for it
    /// (<see cref="NumericRenderer.Combine"/>), and not the digit-preserving sum of an ADD.</summary>
    private NumX Added(NumX counter, BoundExpr addend, NumX value, in ReceiverContext rcv) =>
        IsArithmeticExpression(addend) ? num.Combine(counter, "+", value, rcv, outermost: true) : num.SumInto(counter, "+", value, rcv);

    private static bool IsArithmeticExpression(BoundExpr addend) =>
        ReportClauseEmitter.InnerOf(addend) is BoundBinary or BoundNegate or BoundPower;

    /// <summary>An addend of one addition: the total it is added into (<see cref="TotalOf"/>), its value, null when it was refused at bind, and the VARYING counters it names.</summary>
    private readonly record struct SumOperand(int Total, BoundExpr? Value, IReadOnlyList<ReportVaryingModel> Counters);

    /// <summary>One addend of a SUM clause as an operand of the addition, its operand-evaluation steps added to <paramref name="body"/>. An addend that evaluates a function's arguments can
    /// be left without a value (<see cref="ReportClauseEmitter.WithoutValue"/>), and so can one that names a VARYING counter that can be (<paramref name="counters"/>, the answers of those): it is held in a
    /// local that adds nothing until the evaluation has given it a value, and the other addends are added (§2023:13.18.54.4 GR9).</summary>
    private NumX Addend(BoundExpr addend, ImmutableArray<Local> counters, in ReceiverContext rcv, List<EmitStmt> body)
    {
        var b = B;
        int evaluated = ecState.ArgumentEvaluations;
        var evaluation = new List<EmitStmt>(clauses.Steps(ReportClauseEmitter.StepsOf(addend)));
        var operand = ReportClauseEmitter.InnerOf(addend);
        var value = IsArithmeticExpression(operand) ? num.Render(operand, rcv, keepWide: true)
            : num.Sum([operand], NumericRenderer.Total, rcv, SumResultants.FixedPoint);
        if (counters.IsEmpty && ecState.ArgumentEvaluations == evaluated)
        {
            body.AddRange(evaluation);
            return value;
        }
        var held = value.Held(b, node =>
        {
            var local = b.NewLocal(Ctx.Names.Next(NameStems.IntermediateEntry), node.Type);
            body.Add(b.LocalDecl(local, b.Default(node.Type)));
            evaluation.Add(b.Do(b.Store(b.LocalAt(local), node)));
            return Read(local);
        });
        body.AddRange(varying.WhereValued(counters, clauses.WithoutValue(evaluated, evaluation, AddendWithoutValue)));
        return held;
    }

    /// <summary>The additions a counter receives from something that is not its own report's GENERATE loop, registered
    /// once every report's engine and groups exist, a registration names the other engine's object, so
    /// it cannot be written while that engine is still unconstructed:
    /// <list type="bullet">
    /// <item><b>UPON on a detail of another report</b> (§2023:13.18.54.4 GR7c.2, SR7's report-name qualifier): the event is
    /// that detail's GENERATE, executed against its report's engine, so the addition registers there
    /// (<c>AddGenerateTrigger</c>), once per appearance of the detail in the phrase.</item>
    /// <item><b>A rolled total</b> (GR6/GR7 a)/b)): the addition registers with the report GROUP that contains data-name-1
    /// (<c>AddRolled</c>) and happens when that group is processed, in a counter's own report or another's (SR4 g)).
    /// Additions on one group run in the order registered, and the order is the edition's
    /// (<see cref="DialectBehavior.SumAdditionsInDependencyOrder"/>): from 2002 an addition that reads a
    /// counter follows the additions INTO it (<see cref="InDependencyOrder"/>); at 1985 a group's crossfooting runs
    /// counter by counter in the order the counters are defined, then its rolling forward
    /// (<see cref="RegisterInDefinitionOrder"/>).</item>
    /// </list></summary>
    public IEnumerable<EmitStmt> CrossEngineAdditions(IReadOnlyList<ReportModel> reports, ReportGroupLocals groups)
    {
        var b = B;
        var live = reports.Where(rr => rr.File is not null).ToList();   // an RD with no file failed at bind
        foreach (var target in live)
            foreach (var sum in target.Sums)
                foreach (var term in sum.Terms)
                {
                    var driven = term.Addends.Where(a => !a.Rolled).ToList();
                    var remote = term.Upon.Where(d => d.Detail is not null && !ReferenceEquals(d.Owner, target)).ToList();
                    if (driven.Count == 0 || remote.Count == 0) continue;
                    var additions = Additions(target, sum, driven.Select(a => new SumOperand(TotalOf(sum, a), a.Value, sum.CountersNamedBy(a))), $"report {target.Name}: SUM addend was rejected at bind (ISO §2023:13.18.54.3 SR5)");
                    foreach (var d in remote)
                        yield return b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.AddGenerateTrigger, Engine(d.Owner!), b.Constant(Str, d.Detail!.Name!), Engine(target),
                            I(sum.Id), additions)), $"UPON a detail of report {d.Owner!.Name} (ISO §2023:13.18.54.4 GR7c.2)");
                }

        // Written order: report by report, each report's counters in counter-id order (the order their entries are
        // defined), each counter's addends as written.
        var pending = new List<RolledRegistration>();
        foreach (var target in live)
            foreach (var sum in target.Sums)
                foreach (var a in sum.Terms.SelectMany(t => t.Addends).Where(a => a.Rolled))
                    foreach (var o in a.RolledFrom)
                        pending.Add(new(target, sum, TotalOf(sum, a), o));
        var registrations = DialectBehaviors.IsActive(DialectBehavior.SumAdditionsInDependencyOrder, Ctx.Data.DialectLevel)
            ? InDependencyOrder(pending).Select(p => RegisterRolled([p], groups))
            : RegisterInDefinitionOrder(pending, groups);
        foreach (var registration in registrations) yield return registration;
    }

    /// <summary>One rolled addition owed to total <see cref="Total"/> (<see cref="TotalOf"/>) of counter <see cref="Sum"/> of report <see cref="Target"/> by the entry
    /// occurrence <see cref="Source"/> (§2023:13.18.54.4 GR6/GR7).</summary>
    private readonly record struct RolledRegistration(ReportModel Target, ReportSumModel Sum, int Total, ReportItemOccurrence Source)
    {
        /// <summary>A crossfoot (§1985:XIII.3.19.4 GR9a): the addend is defined in the counter's own report group.</summary>
        public bool CrossFoots => ReferenceEquals(Sum.PrintedIn, Source.Family.Group);
    }

    /// <summary>The 2002 and later order of the rolled additions, §2023:13.18.54.4 GR6: "The additions necessary to
    /// compute its value are completed before the adding of the operand into the current sum counter". The additions one group's processing makes into one
    /// counter stand together, because their results are added together once (GR9), after those of every counter of the same group they read; written order
    /// otherwise.</summary>
    private static List<RolledRegistration> InDependencyOrder(List<RolledRegistration> written)
    {
        var into = new Dictionary<(ReportGroupModel Group, ReportSumModel Counter), List<RolledRegistration>>();
        foreach (var p in written)
        {
            var key = (p.Source.Family.Group, p.Sum);
            if (!into.TryGetValue(key, out var additions)) into.Add(key, additions = []);
            additions.Add(p);
        }
        var ordered = new List<RolledRegistration>(written.Count);
        foreach (var p in written) Complete(p.Source.Family.Group, p.Sum);
        return ordered;

        // A chain that never terminates (SR4 e)) is refused at bind; the removal ends it here.
        void Complete(ReportGroupModel group, ReportSumModel counter)
        {
            if (!into.Remove((group, counter), out var additions)) return;
            foreach (var p in additions)
                if (p.Source.Sum is { } read) Complete(group, read);
            ordered.AddRange(additions);
        }
    }

    /// <summary>The 1985 order of a group's rolled additions. §1985:XIII.3.20.4 GR10 processes a
    /// control footing by a) crossfooting, then b) rolling forward. §1985:XIII.3.19.4 GR9a orders the crossfooting:
    /// "Crossfooting is performed according to the sequence in which sum counters are defined within the control footing
    /// report group. That is, all crossfooting into the first sum counter defined in the control footing report group is
    /// completed, and then all crossfooting into the second sum counter defined in the control footing report group is
    /// completed." So an addend counter defined later in the group is read before its own crossfoot, and
    /// "When one of the addends is the sum counter defined by the data description entry in which that SUM clause
    /// appears, the initial value of that sum counter at the time of summation is used in the summing operation".
    /// All of one counter's crossfoot addends are therefore one registration (the engine stores the counter after the last of its additions, so an
    /// addend that is the counter reads its initial value), made in counter-id order, which is the order the entries are defined;
    /// a counter appears as an addend as many times as it is written (GR10's "as many times as the addend is referenced").
    /// The rolling forward follows, an addition per addend, reading counters whose crossfooting is complete.</summary>
    private IEnumerable<EmitStmt> RegisterInDefinitionOrder(List<RolledRegistration> written, ReportGroupLocals groups)
    {
        foreach (var counter in written.Where(p => p.CrossFoots).GroupBy(p => p.Sum, ReferenceEqualityComparer.Instance))
        {
            yield return RegisterRolled([.. counter], groups);
        }
        foreach (var p in written.Where(p => !p.CrossFoots))
            yield return RegisterRolled([p], groups);
    }

    /// <summary>Register the additions <paramref name="registered"/>, into one counter and of addends of
    /// one report group, on that group (§2023:13.18.54.4 GR7 a)/b)). They are the ADD of each source's value
    /// (<see cref="Additions"/>), and their presence slot is the sources' one slot: several sources are one registration only
    /// at 1985 (<see cref="RegisterInDefinitionOrder"/>), whose report groups have no PRESENT WHEN clause and no OCCURS
    /// clause, so every slot there is −1.</summary>
    private EmitStmt RegisterRolled(IReadOnlyList<RolledRegistration> registered, ReportGroupLocals groups)
    {
        var b = B;
        var (rolledTarget, rolledSum, _, source) = registered[0];
        ReportItemOccurrence[] sources = [.. registered.Select(p => p.Source)];
        var sourceReport = source.Family.Report;
        int gi = sourceReport.Groups.IndexOf(source.Family.Group);
        // GR11: the slot of the addend entry in its group's presence snapshot; −1 is unconditional.
        int SlotOf(ReportItemOccurrence o) => o.Sum is { } counter
            ? ReportPresenceEmitter.PresencePlan.SlotOf(presence.PlanOf(sourceReport, counter.PrintedIn).Sums, counter)
            : ReportPresenceEmitter.PresencePlan.SlotOf(presence.PlanOf(sourceReport, o.Family.Group).Items, o);
        int slot = SlotOf(source);
        if (sources.Length > 1 && sources.Any(o => SlotOf(o) != -1 || o.CountersNamed().Count > 0))
            throw new InvalidOperationException($"report {rolledTarget.Name}: a crossfoot of several addends into one counter "
                + "(§1985:XIII.3.19.4 GR9a) names an addend whose presence is conditional or whose value depends on a VARYING "
                + "counter, which no 1985 report group can have");
        string names = string.Join(", ", sources.Select(o => $"'{o.Family.Name}'"));
        var additions = Additions(rolledTarget, rolledSum, registered.Select(p => new SumOperand(p.Total, p.Source.Value, p.Source.CountersNamed())),
            $"report {rolledTarget.Name}: the value of data-name-1 {names} is not a number a sum counter can add (ISO §2023:13.18.54.4 GR6)",
            sources.Length == 1 ? source : null);
        // The group's own counter arithmetic (roll forward: the addend is a counter; crossfoot: the counter is the group's
        // own) precedes its USE BEFORE REPORTING declarative; a data entry into another group's counter follows it.
        bool crossFoot = source.Sum is not null || ReferenceEquals(rolledSum.PrintedIn, source.Family.Group);
        return b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.AddRolled, Engine(rolledTarget), groups.Of(sourceReport, gi), I(rolledSum.Id), I(slot), additions, b.Constant(Bool, crossFoot))),
            $"rolled total of {names} (ISO §2023:13.18.54.4 GR6/GR7)");
    }
}
