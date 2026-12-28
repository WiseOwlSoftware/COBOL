// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// <b>The one left-to-right operand order</b>, of a statement and of a function's argument list.
/// <para>A STATEMENT: "the identifiers within a statement are evaluated in left to right order as the first operation of the
/// execution of that statement" (ISO §2023:14.6.4 GR7; §2002:14.5.4; §2014:14.6.4). A <see cref="Sequence"/> takes the operands of a
/// statement, an arithmetic expression, a boolean expression or a relation, and each binder of a list of sending operands opens one.</para>
///
/// <para>A FUNCTION (<see cref="Window"/>), ISO §2023:8.4.3.2.4 GR2: "At the time reference is
/// made to a function, its arguments are evaluated individually in the order specified in the list of arguments,
/// from left to right. An argument being evaluated may itself be a function-identifier or may be an expression
/// containing function-identifiers." It governs every function-identifier (GR1's three name forms are all
/// "a function-identifier") so the intrinsic call and the user-defined activation share it here.</para>
///
/// <para><b>Why it is needed.</b> A user-defined function activation is a statement-scoped PRE-op
/// (<c>ProcedureBindState.PendingPreOps</c>, hoisted ahead of the statement that consumes its result), and an argument
/// that merely reads state (an identifier, an arithmetic expression, an intrinsic result) is rendered at the
/// consumer, after every hoisted activation. Without this order a later argument's activation would run before the
/// earlier argument was evaluated: <c>FUNCTION SUM(A, FUNCTION BUMP(A))</c> would sum A's value after BUMP had
/// changed it, although the argument to its left is evaluated first.</para>
///
/// <para><b>The mechanism.</b> A <see cref="Window"/> is opened around one function's argument list. Every argument
/// operand bound inside it is recorded with the pending pre-op range it registered. When a later argument
/// registered pre-ops (an activation, an inline invocation, a function-bearing subscript store) every earlier
/// argument whose value can still change is materialized into its own intermediate result item by the one
/// materializer (<see cref="SendingValueTemp.Materialize"/>, the same §2023:14.9.25.4 GR1 temp a MOVE sender gets),
/// and the store is placed on the pending list at the position its argument finished binding, i.e. before the
/// later argument's pre-ops. The list order is the evaluation order, so no argument can observe a later one.</para>
///
/// <para><b>A held argument keeps its description.</b> An intrinsic function reads an argument's description as
/// well as its value (ABS, MAX, MIN, MEDIAN and MEAN return a COPY of an argument's item, §2023:15.59.4, §2023:15.63.4, §2023:15.61.4; DISPLAY
/// and <c>FUNCTION LENGTH</c> measure it), and the intermediate result item an argument is held in has its own digits. A held
/// argument that is a function whose result copies an argument's item (<see cref="NeedsItsArguments"/>) is therefore not held as
/// a value: <see cref="Hold"/> holds its arguments and the call is read over them, a pure selection reading what it read at its
/// place. Any other held argument is described by its value (<c>FunctionDeviceText.Field</c>).</para>
///
/// <para><b>A table(ALL) argument is a sequence of arguments, and is held as a table.</b> §2023:15.3 AR14: "When ALL is
/// specified as a subscript, the effect is as if each table element associated with that subscript position were specified", each
/// evaluated where it stands in the list. <c>IntrinsicArgumentBinder.TryBindAllArgument</c> records the operand it builds like any other, and
/// <see cref="StoreAt"/> holds it with <see cref="SendingValueTemp.MaterializeTableAll"/>: a compiler-temporary TABLE of the element's
/// own description, copied from the enumeration at the argument's place, which the call then enumerates in its stead - so a nested call
/// naming an ALL is held by holding its arguments (<see cref="Hold"/>) like every other selecting call.</para>
///
/// <para><b>An object property is an argument evaluated in its place.</b> Its value is temp-1,
/// "determined as though the associated get property method were invoked" (§2023:8.4.3.9.4 GR1), so the GET IS the
/// argument's evaluation. Every property reference in a function argument is sending, an intrinsic argument always
/// is, and a user function's identifier argument is BY REFERENCE "other than an object property" (§2023:8.4.3.2.4 GR5a),
/// so <see cref="Record"/> moves the GETs the argument registered from the statement-level property list (whose
/// wrap runs them ahead of every pre-op of the statement) onto the pending pre-op list at the argument's position.
/// The argument then counts as one that registered pre-ops, an earlier argument it could change is frozen before it,
/// and the activation consuming its temp still follows it.</para>
///
/// <para><b>What is not frozen, and why.</b> A literal or figurative constant cannot change
/// (<see cref="SendingValueTemp.Hold"/> answers null). A compiler temporary (a user function's result, an
/// earlier snapshot, an object-property or inline-invocation value) is written once, at its own position in the
/// list, and no later argument writes it. A BY REFERENCE identifier argument of a user function designates its
/// storage, and §2023:8.4.3.2.4 GR6a says "the values of argument-1 are made available to the activated function at
/// the time control is transferred": the caller of <see cref="Window.Freeze"/> never offers it. A boolean-expression
/// argument is stored by COMPUTE Format 2's own store into a boolean item of §2023:8.8.2 GR10's length
/// (<see cref="SendingValueTemp.MaterializeBoolean"/>); the one shape left alone is a boolean expression whose
/// length is a run-time value, which no intermediate item can describe.</para>
/// </summary>
internal sealed class OperandOrder(BinderContext ctx, SendingValueTemp temps, OperandEvaluationWindow window)
{
    private readonly OperandEvaluationWindow _window = window;
    private readonly Stack<Window> _open = new();
    private readonly DataBinder _data = ctx.Data;

    private DrainQueue<BoundStatement> Pending => ctx.Data.Procedure.PendingPreOps;

    /// <summary>Open the window of one function's argument list. Windows nest like the function references do (an
    /// argument may itself be a function-identifier); dispose the window when the argument list is done.</summary>
    internal Window Open()
    {
        var window = new Window(this);
        _open.Push(window);
        return window;
    }

    /// <summary>Record an argument operand just bound in the innermost open window, with the pending mark from
    /// before it bound (<paramref name="before"/>, the operand-evaluation window's <see cref="OperandEvaluationWindow.Mark"/>)
    /// to now. The GETs of the object properties the argument named move onto the pending list here, at the argument's
    /// position (<see cref="OperandEvaluationWindow.PlacePropertyGetsAtArgument"/>; §2023:8.4.3.9.4 GR1 with §2023:8.4.3.2.4 GR2,
    /// see the class summary). Outside any window (nothing evaluates arguments) it is ignored.</summary>
    internal void Record(BoundOperand operand, OperandEvaluationWindow.PendingMark before)
    {
        if (_open.Count == 0) return;
        _window.PlacePropertyGetsAtArgument(before);
        _open.Peek().Entries.Add(new Entry(operand, before.PreOps, Pending.Mark()));
    }

    /// <summary>The binder replaced an argument operand the window has already recorded: the window keys
    /// every entry by REFERENCE to the operand as bound, and <see cref="Window.Settle"/> / <see cref="Window.Freeze"/> match the call's
    /// arguments against those keys, so an operand swapped for an equal-valued one (the scale-0 form of an Integer-row argument,
    /// <c>IntrinsicResultType.IntegerRowArguments</c>) must say so here, or it is never frozen and is read after a later argument's
    /// activation, which loses §2023:8.4.3.2.4 GR2's left-to-right order. The pending counts of the entry stay: the replacement registers
    /// no pre-op of its own. Ignored outside any window, as <see cref="Record"/> is.</summary>
    internal void Rebind(BoundOperand recorded, BoundOperand replacement)
    {
        if (_open.Count == 0) return;
        var entries = _open.Peek().Entries;
        int at = entries.FindIndex(e => ReferenceEquals(e.Operand, recorded));
        if (at >= 0) entries[at] = entries[at] with { Operand = replacement };
    }

    internal readonly record struct Entry(BoundOperand Operand, int Before, int After);

    /// <summary>One function's argument list. See <see cref="OperandOrder"/>.</summary>
    internal sealed class Window(OperandOrder owner) : IDisposable
    {
        internal List<Entry> Entries { get; } = [];

        public void Dispose()
        {
            if (owner._open.Count == 0 || !ReferenceEquals(owner._open.Peek(), this))
                throw new InvalidOperationException("OperandOrder windows must close in the reverse order they opened");
            owner._open.Pop();
        }

        /// <summary>Settle the window: for every operand in <paramref name="candidates"/> that a later argument's
        /// pre-ops would otherwise overtake, store its value in an intermediate result item at the position its
        /// argument finished binding, and return the replacement operand (keyed by reference to the operand as
        /// bound). Operands that need no freeze are absent from the result. The caller passes the operands whose
        /// value is read at the activation (in argument order) and swaps the replacements in.
        /// <para><paramref name="describedValue"/> is true when the frozen operand's description is read as well as its value
        /// (an intrinsic function's argument: <c>FunctionValueField</c>) and false when only its value is (a
        /// user-defined function's BY CONTENT / BY VALUE argument). Then a nested function whose returned value copies one of its
        /// arguments' items (<see cref="NeedsItsArguments"/>) is not frozen as a value, which keeps the value and loses the
        /// item copied: its own arguments are frozen where they are and the call is read after them.</para>
        /// <para><paramref name="identified"/> are the arguments that cross BY REFERENCE: they are not frozen, and the tests of their bounds are made where
        /// they are written when a later argument activates something (<see cref="Holder.Test"/>).</para></summary>
        internal Dictionary<BoundOperand, BoundOperand> Freeze(IEnumerable<BoundOperand> candidates, bool describedValue = false, IEnumerable<BoundOperand>? identified = null)
        {
            var frozen = new Dictionary<BoundOperand, BoundOperand>(ReferenceEqualityComparer.Instance);
            var wanted = new HashSet<BoundOperand>(candidates, ReferenceEqualityComparer.Instance);
            var tested = new HashSet<BoundOperand>(identified ?? [], ReferenceEqualityComparer.Instance);
            if (wanted.Count == 0 && tested.Count == 0) return frozen;
            // needs[i]: some later argument registered pre-ops, so entry i would be read after them.
            var needs = new bool[Entries.Count];
            bool later = false;
            // The bounds of an argument that crosses BY REFERENCE are tested in the activation's identification step, before an argument's value is taken.
            int evaluated = tested.Count == 0 ? -1 : owner.LastEvaluatedBeforeATest([.. Entries.Select(e => wanted.Contains(e.Operand) || tested.Contains(e.Operand) ? e.Operand : null)]);
            for (int i = Entries.Count - 1; i >= 0; i--)
            {
                needs[i] = later || i <= evaluated;
                later |= Entries[i].After > Entries[i].Before;
            }
            int shift = 0;
            for (int i = 0; i < Entries.Count; i++)
            {
                var operand = Entries[i].Operand;
                if (needs[i] && operand is BoundFieldOperand { Place: var place } && tested.Contains(operand))
                {
                    var holder = new Holder(owner, Entries[i].After + shift);
                    holder.Test(place);
                    shift += holder.Added;
                    continue;
                }
                if (!needs[i] || !wanted.Contains(operand) || IsStable(operand)) continue;
                if (owner.Hold(operand, Entries[i].After + shift, describedValue, out int added) is not { } replacement) continue;
                shift += added;
                frozen[operand] = replacement.PlacedAs(operand);
            }
            return frozen;
        }

        /// <summary>The intrinsic form: every argument of the bound call settles, and the call is returned with the
        /// frozen operands swapped in (the argument-class screens already ran on the operands as written). The swap
        /// changes no type: the call's §2023:15.2 type (<see cref="BoundIntrinsicCall.ResultType"/>) was decided from the
        /// arguments as written when the call was built, and the <c>with</c> keeps it, a frozen arithmetic expression is
        /// a scale-0 temporary (an integer data item) where the expression it replaced was not one, so a type re-read from
        /// the swapped arguments would depend on whether a later argument activated a user-defined function.</summary>
        internal BoundExpr Settle(BoundExpr result)
        {
            if (result is not BoundIntrinsicCall call) return result;
            var frozen = Freeze(call.Args, describedValue: true);
            if (frozen.Count == 0) return result;
            return call with { Args = [.. call.Args.Select(a => frozen.GetValueOrDefault(a) ?? a)] };
        }

    }

    /// <summary>Open the sequence of the sending operands of one statement, expression or relation.</summary>
    /// <param name="identificationStep">The statement identifies its operands in one step (<see cref="OperandIdentification"/>), which runs after the
    /// pre-ops and before the statement reads a value.</param>
    internal Sequence Operands(bool identificationStep = false) => new(this, identificationStep);

    /// <summary>Is a bound of <paramref name="operand"/> tested in the identification step of the statement it is written in?</summary>
    private bool IsTestedInTheStep(object? operand) =>
        _data.OperandBoundsChecking && (operand as Place ?? (operand as BoundFieldOperand)?.Place) is { } place && ItemIdentification.BoundsTests(place).Any();

    /// <summary>Is <paramref name="operand"/> a function or an expression, which no identification step holds: its evaluation, and a condition in it, come
    /// where its value is taken?</summary>
    private static bool IsEvaluatedForItsValue(object? operand) => operand switch
    {
        BoundComputedOperand { Expr: var expr } => IsEvaluatedForItsValue(expr),
        BoundBoolOperand { Expr: var expr } => IsEvaluatedForItsValue(expr),
        BoundNumLiteral or BoundExprError or BoundHeldValue or BoundBoolLiteral or BoundBoolAll or BoundBoolError => false,
        BoundExpr or BoundBoolExpr => true,
        _ => false,
    };

    /// <summary>The index of the last of <paramref name="operands"/> that is evaluated for its value and written before one whose bounds the
    /// identification step tests, or -1. Its value is taken before the step, and what is written before it is held or tested before it, so the first
    /// exception condition of the statement is that of the operand written first (§2023:14.6.4 GR7).</summary>
    private int LastEvaluatedBeforeATest(IReadOnlyList<object?> operands)
    {
        int tested = operands.Count - 1;
        while (tested >= 0 && !IsTestedInTheStep(operands[tested])) tested--;
        int evaluated = tested - 1;
        while (evaluated >= 0 && !IsEvaluatedForItsValue(operands[evaluated])) evaluated--;
        return Math.Max(evaluated, -1);
    }

    /// <summary>The sending operands of one statement, expression or relation, in the order they are written (ISO §2023:14.6.4 GR7).
    /// <para>The binder binds each operand, in source order, through the sequence (<see cref="Operand"/>, <see cref="Expr"/>,
    /// <see cref="Boolean"/>, <see cref="Item"/>; a receiving one through <see cref="Receiving"/>), asks the operand rules of the operands
    /// as written, and builds its node from <see cref="Of{T}"/>: an operand that a later operand's pre-ops (a user-defined function's
    /// activation, an inline method invocation, a property's GET, a function-bearing subscript's store) would overtake is held in an
    /// intermediate result item, stored where its own binding ended. A statement whose operands activate nothing holds nothing. A binder whose
    /// operand is more than one bound value (a CALL argument) binds it itself and says how to hold it (<see cref="Bound"/>,
    /// <see cref="Settle"/>).</para>
    /// <para>The evaluation of an identifier includes the taking of its value: §2023:14.9.4.4 GR3a sets "evaluated" (identifier-2, whose
    /// value the program is given) apart from "item identification is done" (identifier-3, passed by reference). So a data item before an
    /// activation is held as a function before it is. A receiving operand is identified and not held.</para></summary>
    internal sealed class Sequence(OperandOrder owner, bool identificationStep)
    {
        private readonly List<(Action<Holder>? Hold, int Before, int After, object? Bound)> _operands = [];
        private readonly Dictionary<object, object> _held = new(ReferenceEqualityComparer.Instance);
        private StorageOverlap.Operands? _stored;
        private int _firstAfterAStore = int.MaxValue;
        private bool _settled;

        /// <summary>Bind the next sending operand.</summary>
        internal BoundOperand Operand(Func<BoundOperand> bind) => Take(bind, static (h, o) => h.Operand(o));

        /// <summary>State that the statement stores into <paramref name="stored"/> while operands are still to be read, by the order its
        /// own rules or our determination give (INSPECT §2023:14.9.22.4 GR19 and D-INS1, STRING D-STR1, UNSTRING D-UNS1). A data item that
        /// may share storage with one of these is identified where it is written and not held: the statement takes its value at the item's
        /// own turn, whatever stands after it and whatever checking is on. The storage is asked for when the sequence ends, so the
        /// receiving operands may be written after the sending ones.</summary>
        internal void ReadAtTheirTurnAfterStoresInto(IEnumerable<Place> stored) => _stored = new StorageOverlap.Operands(stored);

        /// <summary>State that the operands bound from here on may be read after a store of the statement (<see cref="ReadAtTheirTurnAfterStoresInto"/>).</summary>
        internal void StoresBegin() => _firstAfterAStore = _operands.Count;

        private Place? ReadAtItsTurn(int at) =>
            at >= _firstAfterAStore && _operands[at].Bound is BoundFieldOperand { Place: var place } && _stored?.MayShareStorage(place) == true ? place : null;

        /// <summary>Bind the next arithmetic operand.</summary>
        internal BoundExpr Expr(Func<BoundExpr> bind) => Take(bind, static (h, e) => h.Expr(e));

        /// <summary>Bind the next boolean operand.</summary>
        internal BoundBoolExpr Boolean(Func<BoundBoolExpr> bind) => Take(bind, static (h, b) => h.Boolean(b));

        /// <summary>Bind the next operand, a data item whose content is sent (null: refused).</summary>
        internal Place? Item(Func<Place?> bind) => Take(bind, static (h, p) => p is null ? null : h.Item(p));

        /// <summary>Bind the next operand, a receiving one (null: refused): it is identified and not held, and an activation its identification makes is a
        /// later operand's to the operands before it. The statement's own wrap serves its property.</summary>
        internal Place? Receiving(Func<Place?> bind)
        {
            var before = owner._window.Mark;
            var bound = bind();
            Identified(before, bound);
            return bound;
        }

        /// <summary>State that the next operand is bound and only identified, <paramref name="before"/> being the mark from before it: a receiving
        /// operand, or an argument that crosses BY REFERENCE. Its subscripts are evaluated where it is written, and the tests of its bounds, which are
        /// part of the identification (§2023:14.6.4), are made there when a later operand activates something. <paramref name="place"/> is null for an
        /// operand that names no place.</summary>
        internal void Identified(OperandEvaluationWindow.PendingMark before, Place? place)
        {
            if (_settled) throw new InvalidOperationException("OperandOrder: an operand is bound after the sequence is settled");
            _operands.Add((place is null ? null : h => h.Test(place), before.PreOps, owner.Pending.Mark(), place));
        }

        /// <summary>State that the next operand is bound, <paramref name="before"/> being the mark from before it: <paramref name="hold"/> holds
        /// it. A property GET of a held operand takes the
        /// operand's own place among the pre-ops (§2023:8.4.3.9.4 GR1), except the first operand's, which runs ahead of every pre-op
        /// already. <paramref name="bound"/> is the operand as bound: a place, an operand or an expression.</summary>
        internal void Bound(OperandEvaluationWindow.PendingMark before, object? bound, Action<Holder> hold)
        {
            if (_settled) throw new InvalidOperationException("OperandOrder: an operand is bound after the sequence is settled");
            if (_operands.Count > 0) owner._window.PlacePropertyGetsAtArgument(before);
            _operands.Add((hold, before.PreOps, owner.Pending.Mark(), bound));
        }

        /// <summary><paramref name="written"/>, an operand this sequence bound, as the statement reads it: held, or as written when no later
        /// operand overtakes it. The first question ends the sequence.</summary>
        [return: System.Diagnostics.CodeAnalysis.NotNullIfNotNull(nameof(written))]
        internal T? Of<T>(T? written) where T : class
        {
            Settle();
            return written is not null && _held.TryGetValue(written, out var held) ? (T)held : written;
        }

        private T Take<T>(Func<T> bind, Func<Holder, T, T> hold)
        {
            var before = owner._window.Mark;
            var bound = bind();
            Bound(before, bound, h => { if (bound is not null) _held[bound] = hold(h, bound)!; });
            return bound;
        }

        /// <summary>End the sequence: hold every operand a later one would overtake.</summary>
        internal void Settle()
        {
            if (_settled) return;
            _settled = true;
            int last = _operands.FindLastIndex(o => o.After > o.Before);   // every operand before this one is overtaken
            if (identificationStep) last = Math.Max(last, owner.LastEvaluatedBeforeATest([.. _operands.Select(o => o.Bound)]) + 1);
            int shift = 0;
            for (int i = 0; i < last; i++)
            {
                var holder = new Holder(owner, _operands[i].After + shift);
                if (ReadAtItsTurn(i) is { } live) holder.Test(live);
                else _operands[i].Hold?.Invoke(holder);
                shift += holder.Added;
            }
        }
    }

    /// <summary>One operand's holds, placed on the pending list from <paramref name="at"/> on (<see cref="Sequence.Of{T}"/>).</summary>
    internal sealed class Holder(OperandOrder owner, int at)
    {
        /// <summary>The number of pre-ops the holds placed.</summary>
        internal int Added { get; private set; }

        /// <summary>An operand held with its description (<see cref="OperandOrder.Hold"/>): a DISPLAY or a STRING reads the characters of the
        /// item a function references, and a relation asks its class. An expression is held item by item (<see cref="Expr"/>,
        /// <see cref="Boolean"/>): its identifiers are evaluated in order and its operations follow them. An operand no intermediate item
        /// describes (an address) is answered as it is.</summary>
        internal BoundOperand Operand(BoundOperand operand)
        {
            switch (operand)
            {
                case BoundComputedOperand { Expr: not BoundIntrinsicCall } computed:
                    return computed with { Expr = Expr(computed.Expr) };
                case BoundBoolOperand boolean:
                    return boolean with { Expr = Boolean(boolean.Expr) };
            }
            if (IsStable(operand)) return operand;
            var held = owner.Hold(operand, at + Added, describedValue: true, out int added);
            Added += added;
            return (operand, held) switch
            {
                (_, null) => operand,
                (BoundFieldOperand field, BoundFieldOperand { Place: var place }) => field with { Place = place },
                _ => (held with { ExpressionAsWritten = operand.ExpressionAsWritten }).PlacedAs(operand),
            };
        }

        /// <summary>The tests of the bounds of <paramref name="place"/>, an operand that is identified and not held, made here
        /// (<see cref="OperandIdentification.Test"/>).</summary>
        internal void Test(Place place)
        {
            var identification = new OperandIdentification(owner._data);
            identification.Test(place);
            if (identification.Step() is not { } step) return;
            owner.Pending.InsertAt(at + Added, step);
            Added++;
        }

        /// <summary>The data item <paramref name="place"/> names, held.</summary>
        internal Place Item(Place place) => ((BoundFieldOperand)Operand(new BoundFieldOperand(place))).Place;

        /// <summary>An arithmetic expression with each item it reads held. A function is held by holding its arguments, so that its value keeps
        /// every digit; FUNCTION RANDOM, a function without arguments and one that reads the current locale depend on when they are evaluated, and are held as
        /// values, and so is every function where a condition of its evaluation can be told: the later operand is not evaluated when it is raised.</summary>
        internal BoundExpr Expr(BoundExpr expr) => expr switch
        {
            BoundNumRef r => r with { Place = Item(r.Place) },
            BoundBinary b => b with { Left = Expr(b.Left), Right = Expr(b.Right) },
            BoundNegate n => n with { Operand = Expr(n.Operand) },
            BoundPower p => p with { Base = Expr(p.Base), Exp = Expr(p.Exp) },
            BoundIntrinsicCall { Args.Count: > 0, Sig.Id: not IntrinsicFunction.Random, CurrentLocaleCategory: null } call when !owner._data.FunctionChecking => Arguments(call),
            // The length of an occurs-depending group (FUNCTION LENGTH, BYTE-LENGTH) reads data-name-1, so the count is what is held; the count of a based
            // group is read only when the group has an address, so its length is held as the value it is.
            BoundOdoExtent { BasedAddress: null } extent => extent with { Depending = Item(extent.Depending) },
            BoundIntrinsicCall or BoundIndexRef or BoundLinageCounterRef or BoundReportCounterRef or BoundOdoExtent => Value(expr),
            // A literal, a refused operand and a value already held change with nothing; an expression that carries its own activations evaluates them
            // with it, and a report's VARYING counter or a position the compiler holds is written by no operand.
            BoundNumLiteral or BoundExprError or BoundHeldValue or BoundPerEvaluationExpr or BoundVaryingCounterRef or BoundPositionRead => expr,
            _ => throw new InvalidOperationException($"OperandOrder: {expr.GetType().Name} has no statement of how it is held against a later operand"),
        };

        /// <summary>A boolean expression with each item it reads held.</summary>
        internal BoundBoolExpr Boolean(BoundBoolExpr expr) => expr switch
        {
            BoundBoolRef r => r with { Place = Item(r.Place) },
            BoundBoolBinary b => b with { Left = Boolean(b.Left), Right = Boolean(b.Right) },
            BoundBoolNot n => n with { Operand = Boolean(n.Operand) },
            BoundBoolShift s => s with { Operand = Boolean(s.Operand), Count = Expr(s.Count) },
            BoundBoolCall c => BooleanFunction(c),
            BoundBoolLiteral or BoundBoolAll or BoundBoolError => expr,
            _ => throw new InvalidOperationException($"OperandOrder: {expr.GetType().Name} has no statement of how it is held against a later operand"),
        };

        /// <summary>A boolean function, held as a numeric one is (<see cref="Expr"/>): as its value where a condition of its evaluation can be told, unless its length is known at
        /// run time alone.</summary>
        private BoundBoolExpr BooleanFunction(BoundBoolCall function)
        {
            if (!owner._data.FunctionChecking || owner.StoreAt(new BoundBoolOperand(function), at + Added, out int added) is not BoundFieldOperand { Place: var place })
                return function with { Call = Arguments(function.Call) };
            Added += added;
            return new BoundBoolRef(place);
        }

        private BoundExpr Value(BoundExpr expr)
        {
            var held = owner.StoreAt(new BoundComputedOperand(expr) { FunctionValue = expr is BoundIntrinsicCall }, at + Added, out int added);
            Added += added;
            return held switch
            {
                null => expr,
                BoundComputedOperand { Expr: var value } => value,
                BoundFieldOperand { Place: var place } => new BoundNumRef(place),
                _ => throw new InvalidOperationException($"OperandOrder: a numeric value was held as a {held.GetType().Name}"),
            };
        }

        // `with` keeps the call's ResultType, which the arguments as written gave.
        private BoundIntrinsicCall Arguments(BoundIntrinsicCall call)
        {
            int first = Added;
            var held = call with { Args = [.. call.Args.Select(Operand)] };
            owner._window.MarkHeldArguments(at + first, Added - first);
            return held;
        }
    }

    private static bool IsStable(BoundOperand operand) =>
        operand is BoundFieldOperand { Place: var place } && place.Item.Root.IsCompilerTemp || operand is BoundComputedOperand { Expr: BoundHeldValue };

    /// <summary>Does this CALL's returned VALUE depend on the descriptions of its arguments, not only on their values? ABS, MAX, MIN, MEDIAN and MEAN return a COPY of an argument's item (<see cref="FunctionDeviceForm.Argument"/>): what a
    /// function that reads the result sees (its value, <c>FUNCTION LENGTH</c>, DISPLAY) is that item, which the value held
    /// alone (<see cref="BoundHeldValue"/>) does not keep. Every other numeric function's temporary is described by
    /// its value (<see cref="FunctionDeviceForm.Value"/>), and the held value is all of it;
    /// DATE-OF-INTEGER / DAY-OF-INTEGER (<see cref="FunctionDeviceForm.FixedDigits"/>) is an item of fixed digits that no argument
    /// decides, so it is held as a value - evaluated at its place, where its own argument-function exception belongs to GR2's
    /// order - and what reads its text takes the digits from the call it was computed from (<c>FunctionDeviceText.HeldText</c>); a call GnuCOBOL
    /// folds to a literal (<see cref="FunctionDeviceForm.Literal"/>) is no call to hold. <see cref="ReadsArgumentDescriptions"/> names
    /// every form, so the next form says which kind it is.</summary>
    private static bool NeedsItsArguments(BoundOperand operand, out BoundComputedOperand computed, out BoundIntrinsicCall call)
    {
        if (operand is BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Numeric } numericCall } numeric
            && ReadsArgumentDescriptions(numericCall.Sig.DeviceForm))
        {
            (computed, call) = (numeric, numericCall);
            return true;
        }
        (computed, call) = (null!, null!);
        return false;
    }

    /// <summary>Does a function of this device form return a temporary the arguments' descriptions decide (a copy of an argument's item),
    /// rather than one the value alone (or a fixed number of digits) describes? Total over <see cref="FunctionDeviceForm"/>: a member
    /// it does not name throws.</summary>
    internal static bool ReadsArgumentDescriptions(FunctionDeviceForm form) => form switch
    {
        FunctionDeviceForm.Argument => true,
        FunctionDeviceForm.Value or FunctionDeviceForm.FixedDigits or FunctionDeviceForm.Literal => false,
        _ => throw new InvalidOperationException($"OperandOrder: FunctionDeviceForm.{form} has no statement of whether its temporary reads its arguments' descriptions"),
    };

    /// <summary>Hold <paramref name="operand"/> against a later argument's pre-ops, at <paramref name="index"/>: store it
    /// (<see cref="StoreAt"/>), or, when its description is read and it is a function whose result copies an argument
    /// (<see cref="NeedsItsArguments"/>), hold each of its arguments instead and answer the call over the held ones - the call is a
    /// pure selection over its arguments, so reading it later over values that cannot change is the call read at its place, and the
    /// item it copies is the item it copied. Null when nothing needs holding.</summary>
    private BoundOperand? Hold(BoundOperand operand, int index, bool describedValue, out int added)
    {
        added = 0;
        if (!describedValue || !NeedsItsArguments(operand, out var computed, out var call))
            return StoreAt(operand, index, out added);
        var args = new List<BoundOperand>(call.Args.Count);
        bool changed = false;
        foreach (var arg in call.Args)
        {
            if (!IsStable(arg) && Hold(arg, index + added, describedValue, out int stored) is { } held)
            {
                args.Add(held);
                added += stored;
                changed = true;
            }
            else args.Add(arg);
        }
        _window.MarkHeldArguments(index, added);
        // ResultType stays the one the arguments as written gave: `with` copies it.
        return changed ? computed with { Expr = call with { Args = args } } : null;
    }

    /// <summary>Materialize <paramref name="operand"/> with its registered pre-ops (the extent freeze, when there is
    /// one, and the store itself) placed at <paramref name="index"/>: <c>SendingValueTemp</c>'s one placement.</summary>
    private BoundOperand? StoreAt(BoundOperand operand, int index, out int added)
    {
        int start = Pending.Mark();
        added = 0;
        // A boolean-expression argument has its own store (COMPUTE Format 2's) and its own length (§2023:8.8.2 GR10); a
        // run-time length is the one shape no intermediate item can describe, and stays where it was.
        BoundOperand? held = operand switch
        {
            BoundBoolOperand { Expr: var boolean } => BooleanLengths.BoolResultLength(boolean) is int positions and > 0
                ? Item(temps.MaterializeBoolean(boolean, positions, "fnarg", index))
                : null,
            // A table(ALL) argument is a sequence of arguments (§2023:15.3), held as a table of its elements.
            BoundFieldOperand { Place: TableAllPlace all } => Item(temps.MaterializeTableAll(all, "fnarg", index)),
            _ => temps.Hold(operand, "fnarg", index),
        };
        if (held is not null) added = Pending.Mark() - start;
        return held;

        static BoundFieldOperand? Item(Place? place) => place is null ? null : new BoundFieldOperand(place);
    }
}
