// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;

namespace WiseOwl.Cobol.Runtime.Collation.Cache;

/// <summary>How a <see cref="CollationKeyCache"/> makes room when it is full.</summary>
public enum CacheEvictionStrategy
{
    /// <summary>Evict the entries used least recently (by last-access time) — the default; a SORT or an index that
    /// revisits the same key values keeps them.</summary>
    LeastRecentlyUsed = 0,
    /// <summary>Evict the OLDEST entries (by insertion time) — first in, first out: cheaper bookkeeping (no access
    /// stamp on hits), right for a stream of mostly-new values.</summary>
    SizeBased = 1,
}

/// <summary>
/// The configuration of a <see cref="CollationKeyCache"/>: whether caching is on at all, how many keys a cache
/// holds, how it evicts, and how long a text may be to be cached. Immutable; <see cref="Default"/> is what the
/// runtime uses unless <see cref="FromEnvironment"/> (read once by <see cref="CollationRuntime"/>) or a host says
/// otherwise.
/// </summary>
/// <param name="Enabled">False turns every cache into a pass-through (<c>GetOrBuild</c> builds, stores nothing).</param>
/// <param name="MaxEntries">The number of keys a cache holds before it evicts (per cache — one per collator).</param>
/// <param name="Eviction">The eviction strategy.</param>
/// <param name="MaxTextLength">Texts longer than this (in UTF-16 code units) are built but never stored — a single
/// multi-megabyte key must not displace thousands of useful ones.</param>
/// <param name="EvictionFraction">When full, the fraction of <see cref="MaxEntries"/> evicted at once (amortizes the
/// eviction scan; 0.25 = evict down to three quarters).</param>
public sealed record CacheConfig(
    bool Enabled = true,
    int MaxEntries = 8192,
    CacheEvictionStrategy Eviction = CacheEvictionStrategy.LeastRecentlyUsed,
    int MaxTextLength = 512,
    double EvictionFraction = 0.25)
{
    /// <summary>The environment variable: <c>off</c>, <c>false</c> or <c>0</c> disables caching; a positive number of
    /// keys sets <see cref="MaxEntries"/>; unset or blank keeps the default; any other value is unreadable
    /// (<see cref="FromEnvironment"/>).</summary>
    public const string SizeVariable = "COBOL_COLLATION_CACHE";

    /// <summary>The environment variable: <c>lru</c> (the default) or <c>fifo</c> / <c>size</c>; unset or blank keeps the
    /// default; any other value is unreadable (<see cref="FromEnvironment"/>).</summary>
    public const string EvictionVariable = "COBOL_COLLATION_CACHE_EVICTION";

    /// <summary>The defaults: enabled, 8,192 keys per collator, LRU, texts up to 512 code units, evict a quarter at a time.</summary>
    public static CacheConfig Default { get; } = new();

    /// <summary>A pass-through configuration.</summary>
    public static CacheConfig Disabled { get; } = new(Enabled: false, MaxEntries: 0);

    /// <summary>The configuration the environment asks for (see <see cref="SizeVariable"/>, <see cref="EvictionVariable"/>),
    /// over <see cref="Default"/>. ⛔ A variable SET to a value outside its vocabulary throws a <see cref="FormatException"/>
    /// naming the variable, its value and what it accepts (kb/Work PB5918): it is an input the runtime cannot resolve, and
    /// keeping the default for it ran the program under a cache nobody asked for, with no message. Its one caller, the
    /// run-unit start-up hook <c>CollationRuntime.Initialize</c>, stops the run with that message: this layer names no
    /// run-unit type (DESIGN-architecture-review §8.1), so the stop is the hook's.</summary>
    public static CacheConfig FromEnvironment() =>
        Parse(Environment.GetEnvironmentVariable(SizeVariable), Environment.GetEnvironmentVariable(EvictionVariable));

    /// <summary><see cref="FromEnvironment"/>'s vocabulary over the two values as read (null = unset), so a test exercises
    /// an unreadable value without setting a process-wide variable that every concurrent run unit would read.</summary>
    internal static CacheConfig Parse(string? sizeValue, string? evictionValue)
    {
        var config = Default;
        string size = sizeValue?.Trim() ?? "";
        if (size.Length != 0)
        {
            if (size.Equals("off", StringComparison.OrdinalIgnoreCase) || size.Equals("false", StringComparison.OrdinalIgnoreCase) || size == "0")
                config = config with { Enabled = false, MaxEntries = 0 };
            else if (int.TryParse(size, NumberStyles.None, CultureInfo.InvariantCulture, out int n) && n > 0)
                config = config with { MaxEntries = n };
            else
                throw Unreadable(SizeVariable, size, "off, false, 0 or a positive number of keys", $"keep the default ({Default.MaxEntries} keys)");
        }
        string eviction = evictionValue?.Trim() ?? "";
        if (eviction.Length != 0)
        {
            if (eviction.Equals("fifo", StringComparison.OrdinalIgnoreCase) || eviction.Equals("size", StringComparison.OrdinalIgnoreCase))
                config = config with { Eviction = CacheEvictionStrategy.SizeBased };
            else if (eviction.Equals("lru", StringComparison.OrdinalIgnoreCase))
                config = config with { Eviction = CacheEvictionStrategy.LeastRecentlyUsed };
            else
                throw Unreadable(EvictionVariable, eviction, "lru, fifo or size", "keep the default (lru)");
        }
        return config;
    }

    /// <summary>The run-unit stop's message shape for an unreadable setting (<c>EnvironmentSetting.Unreadable</c>, in the
    /// control layer this layer cannot name), carried by a <see cref="FormatException"/>.</summary>
    private static FormatException Unreadable(string variable, string value, string accepted, string unsetMeans) =>
        new($"{variable}='{value}' is not {accepted}; unset it to {unsetMeans}");

    /// <summary>Validate the values (a negative size, a fraction outside (0, 1]).</summary>
    public CacheConfig Validated()
    {
        if (MaxEntries < 0) throw new ArgumentOutOfRangeException(nameof(MaxEntries), MaxEntries, "must be ≥ 0");
        if (MaxTextLength < 0) throw new ArgumentOutOfRangeException(nameof(MaxTextLength), MaxTextLength, "must be ≥ 0");
        if (EvictionFraction is <= 0 or > 1) throw new ArgumentOutOfRangeException(nameof(EvictionFraction), EvictionFraction, "must be in (0, 1]");
        return this;
    }
}
