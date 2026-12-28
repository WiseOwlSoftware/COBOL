// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using Antlr4.Runtime.Atn;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The stacks of the rules that the readings of a text have open (<see cref="ReadingWalk"/>), as one graph in which the same stack is the same object.
/// <para>In a nest of n statements every level may be the one that goes on, so the stacks of a place are n, and those of the next place are the same and one more. A set of frames is therefore a
/// tree over the numbers of its frames (a Patricia tree, the highest bit first): two sets share every part they have in common, equal sets are one object, and a set with one more frame costs as many
/// new nodes as the number has bits.</para>
/// </summary>
internal sealed class StackGraph
{
    /// <summary>A rule entered: the state gone on with when it ends, and the stacks below it. Both are null for the end of the outermost rule.</summary>
    public sealed record Frame(ATNState? Return, Stacks? Below);

    /// <summary>A set of frames that is not empty. One frame has no <see cref="Bit"/>; a larger set holds the frames whose number has the bit clear and those that have it set, and all of them agree in
    /// the bits above it (<see cref="Key"/>).</summary>
    public sealed class Stacks
    {
        internal Stacks(int number, int key, Frame only) => (Number, Key, Only) = (number, key, only);

        internal Stacks(int number, int key, int bit, Stacks clear, Stacks set) => (Number, Key, Bit, Clear, Set) = (number, key, bit, clear, set);

        /// <summary>A number of its own for each set of a graph.</summary>
        public int Number { get; }

        public Frame? Only { get; }

        public Stacks? Clear { get; }

        public Stacks? Set { get; }

        internal int Key { get; }

        internal int Bit { get; }

        /// <summary>Each stack of the set by itself, the one of the frame made last first: in a nest, the innermost.</summary>
        public IEnumerable<Stacks> Each()
        {
            var open = new Stack<Stacks>([this]);
            while (open.TryPop(out var at))
                if (at.Only is not null) yield return at;
                else
                {
                    open.Push(at.Clear!);
                    open.Push(at.Set!);
                }
        }

        /// <summary>The frame on top of each stack of the set, in the order of <see cref="Each"/>.</summary>
        public IEnumerable<Frame> Frames() => Each().Select(stack => stack.Only!);
    }

    private readonly Dictionary<(int Return, int Below), Stacks> _frames = [];
    private readonly Dictionary<(int Clear, int Set), Stacks> _sets = [];
    private readonly WalkWork _work;
    private int _made;

    public StackGraph(WalkWork work) => (_work, Outermost) = (work, new Stacks(_made++, 0, new Frame(null, null)));

    /// <summary>The stack that is empty: the outermost rule ends.</summary>
    public Stacks Outermost { get; }

    /// <summary>The one stack that goes on at <paramref name="returnTo"/> over <paramref name="below"/>.</summary>
    public Stacks Call(ATNState returnTo, Stacks below)
        => _frames.TryGetValue((returnTo.stateNumber, below.Number), out var known) ? known
            : _frames[(returnTo.stateNumber, below.Number)] = new Stacks(Next(), _frames.Count + 1, new Frame(returnTo, below));

    public Stacks Union(Stacks one, Stacks other)
    {
        if (one == other) return one;
        if (one.Bit < other.Bit) (one, other) = (other, one);
        if (one.Bit != 0)
        {
            if (one.Bit == other.Bit && one.Key == other.Key) return Of(one.Key, one.Bit, Union(one.Clear!, other.Clear!), Union(one.Set!, other.Set!));
            if (one.Bit > other.Bit && Above(other.Key, one.Bit) == one.Key)
                return (other.Key & one.Bit) == 0 ? Of(one.Key, one.Bit, Union(one.Clear!, other), one.Set!) : Of(one.Key, one.Bit, one.Clear!, Union(one.Set!, other));
        }
        int bit = 1 << BitOperations.Log2((uint)(one.Key ^ other.Key));
        return (one.Key & bit) == 0 ? Of(Above(one.Key, bit), bit, one, other) : Of(Above(one.Key, bit), bit, other, one);
    }

    private int Next()
    {
        _work.Steps++;
        return _made++;
    }

    private static int Above(int key, int bit) => key & ~(2 * bit - 1);

    private Stacks Of(int key, int bit, Stacks clear, Stacks set)
        => _sets.TryGetValue((clear.Number, set.Number), out var known) ? known : _sets[(clear.Number, set.Number)] = new Stacks(Next(), key, bit, clear, set);
}

/// <summary>What the walks of one parser cost: a step is a token gone over, a node of a graph of stacks, or a state found to go on where the rules of a set of stacks end. The tests of the cost of a fault count it.</summary>
internal sealed class WalkWork
{
    public long Steps { get; set; }
}
