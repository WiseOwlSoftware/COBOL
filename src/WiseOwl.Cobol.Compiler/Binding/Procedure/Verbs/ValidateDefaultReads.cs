// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>How one reference a VALIDATE condition makes reads its data item (§2002:13.16.16.3 GR1): the item's content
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
/// ⛔ §2002:13.16.16.3 GR1 INSIDE A CONDITION THE VALIDATE STATEMENT EVALUATES: where a default value is established for an element of the operand,
/// "any subsequent reference to that data item during the execution of the current VALIDATE statement uses the default value rather than the
/// actual content of the item". A WHEN phrase of a content-validation entry (stage three) and an INVALID clause (stage four) are evaluated after
/// stage one, so each reference they make to such an element reads the default where GR1's circumstance holds for the occurrence it names, and the
/// content otherwise.
/// <para>The choice is made per simple condition, the one place the reference is read: a simple condition <c>c</c> whose references
/// <c>r1 … rn</c> can read a default becomes the evaluation <c>select(r1) … select(rn); c[ri := read(ri)]</c> (a
/// <see cref="BoundUdfEvaluated"/>), where <c>select(r)</c> fills <c>read(r)</c> with the default where <c>established(r)</c> holds and with
/// the content otherwise. Each simple condition evaluates its references' circumstances when it is itself evaluated, so a simple condition
/// an AND or OR does not reach evaluates none, and the condition grows by one selection per reference, never by a copy of the simple condition
/// per combination of circumstances. Each reference's circumstance is a property of the occurrence at that moment, which nothing changes
/// between the simple conditions of one condition, so selecting for each simple condition alone is the same as selecting for the whole. The
/// functions a condition activates ahead of a test (a <see cref="BoundUdfEvaluated"/>'s activations) read their arguments' selections, filled
/// ahead of them.</para>
/// <para><b>Every reference, wherever it sits.</b> The rewrite is the generated <see cref="BoundOperandRewrite"/> under the reference policy of
/// <see cref="BoundReferences"/>: a place in an operand position is one reference (a decorated or wrapping place the outer one), and inside a
/// place only the positions it computes are references, a subscript's or a reference modifier's item read (<see cref="PositionItemRead"/>:
/// <c>T (I)</c> references <c>I</c>); a current occurrence count reads its places for the statement's meaning, so only the positions inside
/// them are. A reference that reads a default is replaced by its selection, in an operand position by the selection's place and in a position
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
        var answers = new Dictionary<object, ReferenceRead>(ReferenceEqualityComparer.Instance);
        var state = new State((key, place) =>
        {
            if (!answers.TryGetValue(key, out var read)) answers[key] = read = readOf(place);
            return read;
        });
        var rewritten = Rewrite(condition, ref state);
        unreached = state.Unreached;
        return state.Failed ? null : rewritten;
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

    /// <summary>The <paramref name="activations"/> rewritten, each preceded by the selections its references read. A selection reads the reference as
    /// the activation does, through the locals its identification declared (<see cref="BoundIdentify"/>), so it stands between the two: inside the sequence of an
    /// invocation, and for a function, whose activation owns its identification, inside the sequence that makes of it.</summary>
    private static IReadOnlyList<BoundStatement> SelectedAhead(IReadOnlyList<BoundStatement> activations, ref State state)
    {
        var placed = new List<BoundStatement>(activations.Count);
        void Place(BoundStatement activation, ref State selecting) =>
            placed.Add(Selected(activation, ref selecting, (rewritten, select) => { placed.AddRange(select); return rewritten; }));
        foreach (var activation in activations)
            switch (activation)
            {
                case BoundSequence sequence:
                    placed.Add(sequence with { Steps = SelectedAhead(sequence.Steps, ref state) });
                    break;
                case BoundCallProgram { Identify: { } identify } call:
                    placed.Add(new BoundSequence(SelectedAhead([identify, call with { Identify = null }], ref state)));
                    break;
                default:
                    Place(activation, ref state);
                    break;
            }
        return placed;
    }

    /// <summary>The rewrite's state: the classifier (one answer per reference, by its node), the selections the references read so far, whether
    /// the walk is inside a place (where only positions are references), and the failure.</summary>
    private struct State(Func<object, Place, ReferenceRead> classify)
    {
        public readonly Func<object, Place, ReferenceRead> Classify = classify;
        public List<BoundStatement> Select = [];
        public bool InPlace;
        public bool Failed;
        public Place? Unreached;
    }

    private readonly struct Policy : IBoundMemberRewriter<State>
    {
        public static object Rewrite(object value, Type declared, ref State state)
        {
            if (state.Failed) return value;
            switch (value)
            {
                case PositionItemRead position:
                {
                    var named = new MemberPlace(position.Path, position.Item);
                    var read = state.Classify(position, named);
                    if (read.Refused) { state.Failed = true; return value; }
                    if (read.Read is null) return value;
                    // The selection is a temporary of the item's own description, read as a position the way the item was.
                    if (read.Read is not MemberPlace selection) return Unreached(named, value, ref state);
                    state.Select.AddRange(read.Select!);
                    return new PositionItemRead(selection.Path, selection.MemberItem, position.Form);
                }
                case AllCount:
                case IdentifiedFragment:   // an identification reads the positions of its reference, never the content
                    return Inside(value, ref state);
                case Place place when !state.InPlace:
                {
                    var read = state.Classify(place, place);
                    if (read.Refused) { state.Failed = true; return value; }
                    if (read.Read is null) return Inside(value, ref state);
                    if (!declared.IsInstanceOfType(read.Read)) return Unreached(place, value, ref state);
                    state.Select.AddRange(read.Select!);
                    return read.Read;
                }
                case BoundMove move:
                    return Move(move, ref state);
                default:
                    return BoundOperandRewrite.Members<Policy, State>(value, ref state);
            }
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
