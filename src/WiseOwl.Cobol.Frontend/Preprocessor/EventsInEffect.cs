// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// Which of a list of directive events, in line order, are in effect at a line, newest first. PUSH and POP nest (§2023:7.3.20.4 GR1,
/// §2023:7.3.22.4 GR1), so the events in effect are a stack: each event has the one that was on top when it was written below it, and
/// every line has a top. A question at a line starts at that top and goes down, and passes neither the events after the line nor those a
/// POP took away: its cost does not grow with either.
/// <para>An event that a POP takes away while a later one stays (the implicit directives of an exception-checking PERFORM stay) is met on the
/// way down, so a reader still asks each event whether it is revoked.</para>
/// </summary>
public sealed class EventsInEffect
{
    private readonly int[] _below;
    private readonly List<int> _lines = [];   // the lines at which the top changes, ascending
    private readonly List<int> _tops = [];    // the top from that line on; -1 for none

    /// <param name="count">How many events there are.</param>
    /// <param name="from">The first line an event governs, not descending over the events.</param>
    /// <param name="until">The line of the POP that revokes an event, or <see cref="int.MaxValue"/>.</param>
    public EventsInEffect(int count, Func<int, int> from, Func<int, int> until)
    {
        _below = new int[count];
        int top = -1;
        void Top(int line, int value)
        {
            _lines.Add(_lines.Count == 0 ? line : Math.Max(line, _lines[^1]));
            _tops.Add(top = value);
        }
        void RevokeTo(int line)
        {
            while (top >= 0 && until(top) is var revoked && revoked <= line) Top(revoked, _below[top]);
        }
        for (int k = 0; k < count; k++)
        {
            int line = from(k);
            RevokeTo(line);
            _below[k] = top;
            Top(line, k);
        }
        RevokeTo(int.MaxValue - 1);
    }

    /// <summary>The newest event in effect at <paramref name="line"/>, or -1.</summary>
    public int At(int line)
    {
        int low = 0, high = _lines.Count;
        while (low < high)
        {
            int middle = (low + high) / 2;
            if (_lines[middle] > line) high = middle; else low = middle + 1;
        }
        return low == 0 ? -1 : _tops[low - 1];
    }

    /// <summary>The event in effect before <paramref name="index"/>, or -1.</summary>
    public int Below(int index) => _below[index];
}
