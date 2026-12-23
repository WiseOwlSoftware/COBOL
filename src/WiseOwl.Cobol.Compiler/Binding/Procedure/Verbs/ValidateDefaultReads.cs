// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>How one reference a VALIDATE statement makes reads its data item (§2002:13.16.16.3 GR1): the item's content
/// (<see cref="Content"/>), or <see cref="Read"/>, a temporary that <see cref="Select"/> fills each time the reference is read with the default value
/// stage one established where GR1's circumstance holds, and with the content otherwise; <see cref="Refused"/> when the reference is one the binder
/// refused (reported).</summary>
internal readonly record struct ReferenceRead(Place? Read, IReadOnlyList<BoundStatement>? Select, bool Refused)
{
    /// <summary>The reference reads the item's content: no default value can differ from it.</summary>
    public static ReferenceRead Content => default;

    /// <summary>The reference was refused (reported where it was classified).</summary>
    public static ReferenceRead Refusal => new(null, null, Refused: true);

    /// <summary>The reference reads <paramref name="read"/>, which <paramref name="select"/> fills with the default where it is established and
    /// with the item's content otherwise.</summary>
    public static ReferenceRead Default(Place read, IReadOnlyList<BoundStatement> select) => new(read, select, Refused: false);
}

/// <summary>
/// ⛔ §2002:13.16.16.3 GR1 IN WHAT THE VALIDATE STATEMENT EVALUATES: where a default value is established for an element of the operand,
/// "any subsequent reference to that data item during the execution of the current VALIDATE statement uses the default value rather than the
/// actual content of the item". A WHEN phrase of a content-validation entry (stage three) and an INVALID clause (stage four) are evaluated after
/// stage one, so each reference they make to such an element reads the default where GR1's circumstance holds for the occurrence it names, and the
/// content otherwise. So does each reference the statement's other operands make: a VARYING clause's FROM and BY expressions
/// (<see cref="SubstituteValue"/>), a DEFAULT clause's identifier-1 with its subscripts, and the subscripts, reference modifiers and function
/// arguments that identify a DESTINATION clause's or a VALIDATE-STATUS clause's identifier-1 (<see cref="SubstituteIdentified"/>).
/// <para>The choice in a condition is made per simple condition, the one place the reference is read: a simple condition <c>c</c> whose references
/// <c>r1 … rn</c> can read a default becomes the evaluation <c>select(r1) … select(rn); c[ri := read(ri)]</c> (a
/// <see cref="BoundUdfEvaluated"/>), where <c>select(r)</c> fills <c>read(r)</c> with the default where <c>established(r)</c> holds and with
/// the content otherwise. Each simple condition evaluates its references' circumstances when it is itself evaluated, so a simple condition
/// an AND or OR does not reach evaluates none, and the condition grows by one selection per reference, never by a copy of the simple condition
/// per combination of circumstances. Each reference's circumstance is a property of the occurrence at that moment, which nothing changes
/// between the simple conditions of one condition, so selecting for each simple condition alone is the same as selecting for the whole. The
/// functions a condition activates ahead of a test (a <see cref="BoundUdfEvaluated"/>'s activations) read their arguments' selections, each
/// step's filled immediately ahead of it, since a selection's own subscript may be the value an earlier step computed.</para>
/// <para><b>Every reference, wherever it sits.</b> The rewrite is the generated <see cref="BoundOperandRewrite"/> under the reference policy of
/// <see cref="BoundReferences"/>: a place in an operand position is one reference (a decorated or wrapping place the outer one), and inside a
/// place only the positions it computes are references, a subscript's or a reference modifier's item read (<see cref="PositionItemRead"/>:
/// <c>T (I)</c> references <c>I</c>); a current occurrence count reads its places for the statement's meaning, so only the positions inside
/// them are. The positions inside a reference are rewritten before the reference is classified, so <c>T (A)</c> names the occurrence the default of
/// <c>A</c> gives, whether or not <c>T</c> reads a default itself. A reference that reads a default is replaced by its selection, in an operand position by the selection's place and in a position
/// by a read of it. A receiver of an activation's own step is a compiler temporary, never an element of the operand, so it reads its content.
/// A selection is the temporary of the item's own description, so every fact a rebuilt node derived from the item's description holds of it.
/// A selection that cannot stand where the reference stood is answered as unreached, never read as content.</para>
/// </summary>
internal static class ValidateDefaultReads
{
    /// <summary><paramref name="condition"/> with each reference <paramref name="readOf"/> answers with a default read through it where its
    /// circumstance holds. Null when a reference was refused (reported by <paramref name="readOf"/>) or is one this rewrite cannot reach
    /// (<paramref name="unreached"/>, for the caller to report).</summary>
    public static BoundCondition? Substitute(BoundCondition condition, Func<Place, ReferenceRead> readOf, out Place? unreached)
    {
        var state = new State(readOf);
        var rewritten = Rewrite(condition, ref state);
        unreached = state.Unreached;
        return state.Failed ? null : rewritten;
    }

    /// <summary><paramref name="value"/>, an expression the statement evaluates (a VARYING clause's FROM or BY, §2023:13.18.64.4 GR3), read as
    /// <see cref="Substitute"/> reads a condition's operands: the selections ride it as its own evaluation (<see cref="BoundUdfEvaluatedExpr"/>), after the
    /// functions it activates. Null as <see cref="Substitute"/> is.</summary>
    public static BoundExpr? SubstituteValue(BoundExpr value, Func<Place, ReferenceRead> readOf, out Place? unreached)
    {
        var (activations, inner) = value is BoundUdfEvaluatedExpr carried ? (carried.Activations, carried.Inner) : ([], value);
        if (SubstituteIdentified(inner, activations, readsItem: true, readOf, out unreached) is not { } read) return null;
        return read.Steps.Count == 0 ? read.Value : new BoundUdfEvaluatedExpr(read.Steps, read.Value);
    }

    /// <summary><paramref name="operand"/>, a clause's sending operand or the place of its receiver, with the steps that identify it: the
    /// <paramref name="identification"/> its resolution staged, each reference it makes read as <see cref="Substitute"/> reads one, then the
    /// selections the operand's own positions read. The item <paramref name="operand"/> names is itself a reference that reads its default only where
    /// <paramref name="readsItem"/> says so: a receiver is stored, and a VALIDATE-STATUS clause moves "the current content" of its identifier-1
    /// (§2023:13.18.62.4 GR4). Null as <see cref="Substitute"/> is.</summary>
    public static (T Value, IReadOnlyList<BoundStatement> Steps)? SubstituteIdentified<T>(T operand, IReadOnlyList<BoundStatement> identification,
        bool readsItem, Func<Place, ReferenceRead> readOf, out Place? unreached) where T : class
    {
        var state = new State(readOf);
        var steps = SelectedAhead(identification, ref state);
        state.InPlace = !readsItem;
        var value = (T)Policy.Rewrite(operand, typeof(T), ref state);
        unreached = state.Unreached;
        return state.Failed ? null : (value, [.. steps, .. state.Select]);
    }

    private static BoundCondition Rewrite(BoundCondition c, ref State state)
    {
        switch (c)
        {
            case BoundLogical l:
                var operands = new List<BoundCondition>(l.Operands.Count);
                foreach (var operand in l.Operands) operands.Add(Rewrite(operand, ref state));
                return l with { Operands = operands };
            case BoundNot n:
                return n with { Operand = Rewrite(n.Operand, ref state) };
            case BoundTableComparison t:
                // Each step's references name the occurrence being compared, so their selections run where the step is asked, not ahead of the loop.
                var steps = state;
                var compared = t.Rewritten(condition => Rewrite(condition, ref steps));
                state = steps;
                return compared;
            case BoundUdfEvaluated u:
                // The functions a later operand of AND or OR activates run ahead of it, so their arguments' selections are filled ahead of them.
                var activations = SelectedAhead(u.Activations, ref state);
                return u with { Activations = activations, Inner = Rewrite(u.Inner, ref state) };
            default:
                return Selected(c, ref state, static (atom, select) => select.Count == 0 ? atom : new BoundUdfEvaluated(select, atom));
        }
    }

    /// <summary><paramref name="node"/> rewritten, with the selections its references read gathered and placed ahead of it by
    /// <paramref name="place"/>.</summary>
    private static T Selected<T>(T node, ref State state, Func<T, List<BoundStatement>, T> place) where T : class
    {
        var outer = state.Select;
        state.Select = [];
        var rewritten = (T)Policy.Rewrite(node, typeof(T), ref state);
        var select = state.Select;
        state.Select = outer;
        return place(rewritten, select);
    }

    /// <summary>The <paramref name="activations"/> rewritten, each preceded by the selections its references read.</summary>
    private static IReadOnlyList<BoundStatement> SelectedAhead(IReadOnlyList<BoundStatement> activations, ref State state)
    {
        var outer = state.Select;
        var steps = new List<BoundStatement>(activations.Count);
        foreach (var activation in activations)
        {
            var step = activation;
            IReadOnlyList<IdentifiedFragment> fragments = [];
            state.Select = [];
            if (step is BoundCallProgram { Identify: { } identify } call)
            {
                fragments = ((BoundIdentify)Policy.Rewrite(identify, typeof(BoundIdentify), ref state)).Fragments;
                steps.AddRange(state.Select);
                state.Select = [];
                step = call with { Identify = null };
            }
            step = (BoundStatement)Policy.Rewrite(step, typeof(BoundStatement), ref state);
            if (fragments.Count > 0)
            {
                // The activation evaluates its identification into locals as its own first operation (BoundCallProgram.Identify). A local that only a
                // selection reads now, the argument being the selection, is evaluated ahead of that selection instead.
                var held = new HashSet<MethodLocal>();
                _ = LocalsRead.Rewrite(step, typeof(BoundStatement), ref held);
                var kept = fragments.Where(f => held.Contains(f.Local)).ToList();
                if (kept.Count < fragments.Count) steps.Add(new BoundIdentify([.. fragments.Where(f => !held.Contains(f.Local))]));
                if (kept.Count > 0) step = (BoundCallProgram)step with { Identify = new BoundIdentify(kept) };
            }
            steps.AddRange(state.Select);
            steps.Add(step);
        }
        state.Select = outer;
        return steps;
    }

    /// <summary>What one reference became: its rewritten node, and the selections it reads, those of its own positions first. <paramref name="Reads"/>
    /// tells whether the node is the selection of the reference's value, rather than the reference with its positions rewritten.</summary>
    private sealed record Answer(object Node, IReadOnlyList<BoundStatement> Select, bool Reads);

    /// <summary>The rewrite's state: the classifier, what each reference became (one answer per node, so a node held twice reads one selection), the
    /// selections the references read so far, whether the walk is inside a place (where only positions are references), and the failure.</summary>
    private struct State(Func<Place, ReferenceRead> readOf)
    {
        public readonly Func<Place, ReferenceRead> ReadOf = readOf;
        public readonly Dictionary<object, Answer> Answers = new(ReferenceEqualityComparer.Instance);
        public List<BoundStatement> Select = [];
        public bool InPlace;
        public bool Failed;
        public Place? Unreached;
    }

    /// <summary>The method locals a node reads, gathered; the node is answered unchanged.</summary>
    private readonly struct LocalsRead : IBoundMemberRewriter<HashSet<MethodLocal>>
    {
        public static object Rewrite(object value, Type declared, ref HashSet<MethodLocal> state)
        {
            if (value is MethodLocal local) state.Add(local);
            return BoundOperandRewrite.Members<LocalsRead, HashSet<MethodLocal>>(value, ref state);
        }
    }

    private readonly struct Policy : IBoundMemberRewriter<State>
    {
        public static object Rewrite(object value, Type declared, ref State state)
        {
            if (state.Failed) return value;
            switch (value)
            {
                case PositionItemRead position:
                    // The selection is a temporary of the item's own description, read as a position the way the item was.
                    return Reference(position, ref state, static p => new MemberPlace(p.Path, p.Item),
                        static (p, read) => read is MemberPlace selection ? new PositionItemRead(selection.Path, selection.MemberItem, p.Form) : null).Node;
                case AllCount:
                    return Inside(value, ref state);
                case Place place when !state.InPlace:
                {
                    var answer = Reference(place, ref state, static p => p, static (_, read) => read);
                    return answer.Reads && !declared.IsInstanceOfType(answer.Node) ? Unreached(place, value, ref state) : answer.Node;
                }
                case BoundMove move:
                    return Move(move, ref state);
                default:
                    return BoundOperandRewrite.Members<Policy, State>(value, ref state);
            }
        }

        /// <summary>What the reference <paramref name="node"/> makes becomes: its positions rewritten, then the item they name classified
        /// (<paramref name="named"/>) and, where it reads a default, replaced by the read of its selection (<paramref name="reading"/>, null when the
        /// selection cannot stand there). Its selections join the state's each time the node is met.</summary>
        private static Answer Reference<T>(T node, ref State state, Func<T, Place> named, Func<T, Place, object?> reading) where T : class
        {
            if (!state.Answers.TryGetValue(node, out var answer))
            {
                var outer = state.Select;
                state.Select = [];
                var positioned = (T)Inside(node, ref state);
                var select = state.Select;
                state.Select = outer;
                answer = new Answer(positioned, select, Reads: false);
                if (state.Failed) return answer;
                var place = named(positioned);
                var read = state.ReadOf(place);
                if (read.Refused) state.Failed = true;
                else if (read.Read is { } selected)
                {
                    if (reading(positioned, selected) is { } replaced) answer = new Answer(replaced, [.. select, .. read.Select!], Reads: true);
                    else Unreached(place, node, ref state);
                }
                if (state.Failed) return answer;
                state.Answers[node] = answer;
            }
            state.Select.AddRange(answer.Select);
            return answer;
        }

        /// <summary>The positions inside <paramref name="value"/>, a place or a current occurrence count, rewritten: the places it holds are the
        /// same reference, or read for the statement's meaning.</summary>
        private static object Inside(object value, ref State state)
        {
            bool outer = state.InPlace;
            state.InPlace = true;
            var rewritten = BoundOperandRewrite.Members<Policy, State>(value, ref state);
            state.InPlace = outer;
            return rewritten;
        }

        /// <summary>A function argument's move into its temporary, rebuilt through its constructor so its stores are classified over the operands it
        /// now moves (<see cref="BoundMove.Retargeted"/>'s rule: a <c>with</c> would keep the stale ones). A move that owes element moves cannot be
        /// rebuilt: their places carry their own operands.</summary>
        private static object Move(BoundMove move, ref State state)
        {
            var source = (BoundOperand)Rewrite(move.Source, typeof(BoundOperand), ref state);
            var targets = new List<Place>(move.Targets.Count);
            foreach (var target in move.Targets) targets.Add((Place)Rewrite(target, typeof(Place), ref state));
            if (state.Failed || (ReferenceEquals(source, move.Source) && targets.SequenceEqual(move.Targets, ReferenceEqualityComparer.Instance)))
                return move;
            if (move.ElementMoves.Count > 0)
                return Unreached(targets.FirstOrDefault() ?? move.Targets[0], move, ref state);
            return new BoundMove(source, targets) { ImplicitOf = move.ImplicitOf };
        }

        private static object Unreached(Place reference, object value, ref State state)
        {
            state.Unreached = reference;
            state.Failed = true;
            return value;
        }
    }
}
