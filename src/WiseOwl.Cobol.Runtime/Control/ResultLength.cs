// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Tables;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// How much of a function's or method's result is in use, asked by one activation and answered by the element it activates. The result "is the content of the
/// data item referenced by that RETURNING phrase" (ISO §2023:14.6.5). It crosses at its maximum length, the one length the two sides' descriptions share
/// (§2023:14.8.3.2: "For an operand that is described as a variable-occurrence data item, the maximum length is used"), while of an occurs-depending group
/// "only that part of the table area that is specified by the value of the data item referenced by data-name-1" is used (§2023:13.18.38.4 GR8 a).
/// <para>Neither side infers what the other did. The conformance rules do not compare the OCCURS clause (§2023:9.3.8.2.3), so an activating element that sees a
/// prototype, an interface's method or an overridden method cannot know where the activated element keeps its count, nor whether its table varies. An activating element
/// whose result temporary has data-name-1 outside the group makes one of these for the activation and passes it with the activation; every activated element whose
/// RETURNING item ends in a table of a varying number of occurrences answers the one it is handed, wherever its own data-name-1 is. An answer therefore belongs to its activation: a nested, a
/// recursive or an abandoned activation has another one or none. One that was not answered states that the element's RETURNING item has one length, the maximum.</para>
/// <para>The answer is the part not in use, counted from the end. The table is the group's trailing storage (§2023:13.18.38.3 SR22), and what precedes it can be
/// divided differently on the two sides, or have no fixed length (§2023:8.5.1.12), so the unused part is what both can measure from their own table alone. A dynamic-capacity
/// table has no maximum; its capacity is the count of the occurs-depending table it corresponds to (§2023:8.5.1.12.3).</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class ResultLength
{
    private (long Count, int Minimum, int? Maximum, int ElementBits)? _answer;

    /// <summary>A question for one activation.</summary>
    [GeneratedCodeCallable]
    public ResultLength() { }

    /// <summary>The activated element ends with <paramref name="count"/> in data-name-1 of its RETURNING item, whose table has <paramref name="minimum"/> to
    /// <paramref name="maximum"/> occurrences of <paramref name="elementBits"/> bits. The value is stated as it is, within the bounds or not.</summary>
    /// <param name="count">The content of data-name-1 where the element ends.</param>
    /// <param name="minimum">The fewest occurrences of the table.</param>
    /// <param name="maximum">The most occurrences of the table.</param>
    /// <param name="elementBits">The size of one occurrence, in bits.</param>
    [GeneratedCodeCallable]
    public void Answer(Occurrence count, int minimum, int maximum, int elementBits) => _answer = (count.Value, minimum, maximum, elementBits);

    /// <summary>The activated element ends with <paramref name="capacity"/> occurrences in the dynamic-capacity table its RETURNING item ends in.</summary>
    /// <param name="capacity">The current capacity of the table.</param>
    [GeneratedCodeCallable]
    public void AnswerCapacity(long capacity) => _answer = (capacity, 0, null, 0);

    /// <summary>The number of occurrences in use of the activating element's own table, which has <paramref name="minimum"/> to <paramref name="maximum"/> occurrences of
    /// <paramref name="elementBits"/> bits: all of them when the activated element gave no answer. Where the two elements differ in length, an occurrence of which the
    /// result holds a part is in use. A count within the activated table's bounds is within this one's; a count outside them stays outside, for
    /// EC-BOUND-ODO to find where the result is referenced (§2023:13.18.38.4 GR7).</summary>
    /// <param name="minimum">The fewest occurrences of the activating element's table.</param>
    /// <param name="maximum">The most occurrences of it.</param>
    /// <param name="elementBits">The size of one of its occurrences, in bits.</param>
    [GeneratedCodeCallable]
    public long Occurrences(int minimum, int maximum, int elementBits)
    {
        if (_answer is null) return maximum;
        (long count, int least, int? most, int answeredBits) = _answer.Value;
        if (most is null) return Math.Clamp(count, minimum, maximum);
        Int128 unused = (Int128)most.Value - count;
        if (elementBits != answeredBits && elementBits != 0)
        {
            Int128 bits = unused * answeredBits;
            unused = bits / elementBits;
            if (bits < 0 && bits % elementBits != 0) unused--;   // rounded down, as the occurrences in use are rounded up
        }
        long used = (long)Int128.Clamp(maximum - unused, long.MinValue, long.MaxValue);
        return count >= least && count <= most ? Math.Clamp(used, minimum, maximum) : used;
    }
}
