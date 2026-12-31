// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// How two run units share the end of a sequential file when one of them always has unsent records. A connector that goes on writing never empties its input-output areas by itself, so
/// a transaction would be kept from the end of the file for as long as the program runs. The transaction that is refused leaves a sign
/// (<see cref="Host.EntryMutex.AnnounceRefusal"/>); the next WRITE of the connector finds it (<see cref="Host.EntryMutex.UnsentIsAwaited"/>), sends its areas with its own record, and
/// begins a REST: until it ends every WRITE sends its record at once and nothing keeps a transaction out.
/// <para>The rest ends by itself, so a refused run unit that was killed or has given up costs the connector no more than this. It is ten times the interval of the RETRY phrase
/// (<see cref="RetryDiscipline.RetryInterval"/>). A program without that phrase tries again when it likes, perhaps after the rest: its next refusal then begins a rest of twice the
/// time since the last one began, up to <see cref="Longest"/>, so one that asks at least that often gets the end of the file.</para>
/// </summary>
internal struct UnsentRest
{
    /// <summary>The first rest of a connector, and the shortest.</summary>
    internal static readonly TimeSpan Shortest = 10 * RetryDiscipline.RetryInterval;

    /// <summary>The longest rest.</summary>
    internal static readonly TimeSpan Longest = TimeSpan.FromMinutes(1);

    /// <summary>The least time between two signs of one connector: a sign makes the lock file longer, and a program may ask again without a pause.</summary>
    private static readonly TimeSpan BetweenSigns = RetryDiscipline.RetryInterval / 2;

    /// <summary>When the rest ends, when the last one began, and when the connector last left a sign (0: never).</summary>
    private long _until, _begun, _signed;

    /// <summary>Whether nothing may stay in the connector's areas now. Outside a rest it asks for no time.</summary>
    internal bool IsOn
    {
        get
        {
            if (_until == 0) return false;
            if (Now < _until) return true;
            _until = 0;
            return false;
        }
    }

    /// <summary>The connector's unsent records have kept a transaction out, and are sent now.</summary>
    internal void Begin()
    {
        long now = Now, since = _begun == 0 ? 0 : now - _begun;
        _begun = now;
        _until = now + Math.Clamp(2 * since, (long)Shortest.TotalMilliseconds, (long)Longest.TotalMilliseconds);
    }

    /// <summary>Whether the connector, whose own transaction was kept out, is to leave a sign: it has left none just now.</summary>
    internal bool SignIsDue()
    {
        long now = Now;
        if (_signed != 0 && now - _signed < BetweenSigns.TotalMilliseconds) return false;
        _signed = now;
        return true;
    }

    /// <summary>Milliseconds, on a clock no change of the date moves.</summary>
    private static long Now => Clock.Value?.Invoke() ?? Environment.TickCount64;

    /// <summary>Test seam: the clock of the connectors on this flow, so that a witness ends a rest without sleeping through it.</summary>
    internal static readonly AsyncLocal<Func<long>?> Clock = new();
}
