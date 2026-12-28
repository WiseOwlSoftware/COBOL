// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>The typed evaluation stack of the walk that <see cref="IlBodyBuilder"/> makes of a body. Its slots are linked, each to the one below, and never change, so the stack at a branch is the
/// stack's top slot: a call with thousands of arguments that each hold a branch keeps one slot for each argument, not a copy of the pending ones for each branch.</summary>
internal sealed class EvaluationStack
{
    /// <summary>A slot and the ones below it.</summary>
    public sealed class Slot(StackSlot value, Slot? below)
    {
        /// <summary>What the slot holds.</summary>
        public StackSlot Value => value;

        /// <summary>The slot below it.</summary>
        public Slot? Below => below;

        /// <summary>How many slots there are, this one and those below it.</summary>
        public int Depth { get; } = (below?.Depth ?? 0) + 1;
    }

    /// <summary>The top slot; null when the stack is empty.</summary>
    public Slot? Top { get; set; }

    /// <summary>The stack's depth.</summary>
    public int Count => Top?.Depth ?? 0;

    /// <summary>Puts <paramref name="value"/> on the stack.</summary>
    public void Push(StackSlot value) => Top = new Slot(value, Top);

    /// <summary>Takes the top value of a stack that is not empty.</summary>
    public StackSlot Pop()
    {
        StackSlot value = Top!.Value;
        Top = Top.Below;
        return value;
    }

    /// <summary>The lowest slot in which two stacks of one depth hold values no join admits (<see cref="IlStackTypes.Merges"/>), or null.</summary>
    public static (Slot A, Slot B)? FirstUnmerged(Slot? a, Slot? b)
    {
        (Slot, Slot)? found = null;
        for (; a is not null && b is not null && !ReferenceEquals(a, b); (a, b) = (a.Below, b.Below))
            if (!IlStackTypes.Merges(a.Value, b.Value)) found = (a, b);
        return found;
    }
}
