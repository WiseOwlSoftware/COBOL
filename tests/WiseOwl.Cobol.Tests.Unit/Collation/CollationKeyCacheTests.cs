// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Collation;
using WiseOwl.Cobol.Runtime.Collation.Cache;
using WiseOwl.Cobol.Runtime.IO;
using Xunit;
using WiseOwl.Cobol.Runtime.Collation.Locale;

namespace WiseOwl.Cobol.Tests.Unit.Collation;

/// <summary>
/// The collation key cache (Runtime/Collation/Cache/, kb/Work PB106): a cached key IS the collator's key (same
/// object on a hit, equal order always); the counters count; LRU keeps the recently used and evicts the rest,
/// size-based (FIFO) evicts the oldest; a disabled cache is a pass-through; over-long texts are built but not stored;
/// concurrent callers get one key per text and the maximum is a real bound once they stop (kb/Work PB377); the
/// per-collator instances stay apart; and the consumers that compare the same values many times — SORT/MERGE key
/// columns and the LOCALE key sequence — go through it and order exactly as the streaming comparison does.
/// </summary>
[Collection("process-globals")]   // kb/Work PB126: mutates WISEOWL_COBOL_COLLATION_CACHE (restored in a finally) and
                                  // identity-asserts the engine's shared key caches (LocaleCollationResolver.GetKey /
                                  // CollationKeyCache.Shared), which the locale tests' ClearCache flushes —
                                  // one collection for every process-global mutator/asserter.
public sealed class CollationKeyCacheTests
{
    [Fact]
    public void GetKey_CachesOneKeyPerText_AndCounts()
    {
        var cache = new CollationKeyCache(Collator.Root, new CacheConfig(MaxEntries: 100));
        var k1 = cache.GetKey("hello");
        var k2 = cache.GetKey("hello");
        Assert.Same(k1, k2);
        Assert.Equal(1, cache.Count);
        Assert.Equal(1, cache.Hits);
        Assert.Equal(1, cache.Misses);
        Assert.Equal(0, k1.CompareTo(Collator.Root.GetKey("hello")));
        Assert.True(cache.TryGet("hello", out var found) && ReferenceEquals(found, k1));
        Assert.False(cache.TryGet("world", out _));
        Assert.Equal(1, cache.Count);                       // TryGet never builds
        var entry = Assert.Single(cache.Entries);
        Assert.Equal("hello", entry.Text);
        Assert.Equal(2, entry.HitCount);                    // the second GetKey and the TryGet
        Assert.True(entry.LastAccess >= entry.CreatedAt);
        Assert.True(entry.Age >= TimeSpan.Zero && entry.IdleFor <= entry.Age);
        Assert.Equal(cache.Compare("apple", "banana"), Math.Sign(Collator.Root.Compare("apple", "banana")));
        cache.Clear();
        Assert.Equal(0, cache.Count);
        Assert.Equal(2, cache.Hits);                        // counters survive Clear (the second GetKey and the TryGet)
    }

    /// <summary>The lookup by a span of characters (kb/Work PB6552) is the same map: a span finds the key a string built,
    /// a string finds the key a span built, the counters count both, a disabled cache passes through, and a hit allocates
    /// nothing.</summary>
    [Fact]
    public void GetKey_ByCharacters_IsTheSameMap_AndAHitAllocatesNothing()
    {
        var cache = new CollationKeyCache(Collator.Root, new CacheConfig(MaxEntries: 100));
        var byString = cache.GetKey("hello");
        Span<char> buffer = ['x', 'h', 'e', 'l', 'l', 'o', 'y'];
        Assert.Same(byString, cache.GetKey(buffer[1..6]));
        var bySpan = cache.GetKey(buffer[..5]);              // "xhell": a miss, stored under its own string
        Assert.True(cache.TryGet("xhell", out var found) && ReferenceEquals(found, bySpan));
        Assert.Equal(0, bySpan.CompareTo(Collator.Root.GetKey("xhell")));
        Assert.Equal(2, cache.Count);
        Assert.Equal(2, cache.Misses);
        Assert.Equal(2, cache.Hits);
        long before = GC.GetAllocatedBytesForCurrentThread();
        for (int i = 0; i < 100; i++) cache.GetKey(buffer[1..6]);
        Assert.Equal(0, GC.GetAllocatedBytesForCurrentThread() - before);

        var off = new CollationKeyCache(Collator.Root, new CacheConfig(Enabled: false));
        Assert.Equal(0, off.GetKey(buffer[1..6]).CompareTo(byString));
        Assert.Equal(0, off.Count);
    }

    [Fact]
    public void StaticForm_UsesTheSharedRootCache()
    {
        var k = CollationKeyCache.GetOrBuild("shared-form");
        Assert.Same(k, CollationKeyCache.Shared.GetKey("shared-form"));
        Assert.Same(Collator.Root, CollationKeyCache.Shared.Collator);
        Assert.Same(CollationKeyCache.Shared, CollationKeyCache.For(Collator.Root));
        Assert.Equal(0, k.CompareTo(CollationKey.Build("shared-form")));
    }

    [Fact]
    public void Lru_EvictsTheLeastRecentlyUsed()
    {
        // 8 entries max; a full cache evicts down to 8 − ceil(8 × 0.375) = 5 entries.
        var cache = new CollationKeyCache(Collator.Root, new CacheConfig(MaxEntries: 8, EvictionFraction: 0.375));
        for (int i = 0; i < 8; i++) cache.GetKey($"k{i}");
        Assert.Equal(8, cache.Count);
        // Touch k0..k3 so k4..k7 are the least recently used.
        Thread.Sleep(2);
        for (int i = 0; i < 4; i++) cache.GetKey($"k{i}");
        Thread.Sleep(2);
        cache.GetKey("k8");                                 // 9 > 8: evict the 4 least recently used
        Assert.Equal(4, cache.Evictions);
        Assert.Equal(5, cache.Count);
        for (int i = 0; i < 4; i++) Assert.True(cache.TryGet($"k{i}", out _), $"k{i} (recently used) should survive");
        Assert.True(cache.TryGet("k8", out _));
        for (int i = 4; i < 8; i++) Assert.False(cache.TryGet($"k{i}", out _), $"k{i} (least recently used) should be gone");
        // Correctness never depends on presence.
        Assert.Equal(0, cache.GetKey("k5").CompareTo(Collator.Root.GetKey("k5")));
    }

    [Fact]
    public void FirstInFirstOut_EvictsTheOldest()
    {
        var cache = new CollationKeyCache(Collator.Root, new CacheConfig(MaxEntries: 8, Eviction: CacheEvictionStrategy.FirstInFirstOut, EvictionFraction: 0.5));
        for (int i = 0; i < 8; i++) { cache.GetKey($"k{i}"); Thread.Sleep(1); }
        for (int i = 0; i < 4; i++) cache.GetKey($"k{i}");  // touching does not matter for FIFO
        cache.GetKey("k8");
        Assert.True(cache.Count <= 4);
        for (int i = 0; i < 4; i++) Assert.False(cache.TryGet($"k{i}", out _), $"k{i} (oldest) should be gone");
        Assert.True(cache.TryGet("k7", out _));
        Assert.True(cache.TryGet("k8", out _));
    }

    [Fact]
    public void Disabled_AndOverlongTexts_AreBuiltNotStored()
    {
        var off = new CollationKeyCache(Collator.Root, CacheConfig.Disabled);
        var k = off.GetKey("x");
        Assert.NotSame(k, off.GetKey("x"));
        Assert.Equal(0, off.Count);
        Assert.Equal(2, off.Misses);
        Assert.Equal(0, k.CompareTo(Collator.Root.GetKey("x")));
        var small = new CollationKeyCache(Collator.Root, new CacheConfig(MaxTextLength: 4));
        small.GetKey("short");                              // 5 > 4: not stored
        small.GetKey("ok");
        Assert.Equal(1, small.Count);
        Assert.Throws<ArgumentOutOfRangeException>(() => new CacheConfig(MaxEntries: -1).Validated());
        Assert.Throws<ArgumentOutOfRangeException>(() => new CacheConfig(EvictionFraction: 0).Validated());
    }

    [Fact]
    public void Config_FromEnvironment()
    {
        string? oldSize = Environment.GetEnvironmentVariable(CacheConfig.SizeVariable);
        string? oldEv = Environment.GetEnvironmentVariable(CacheConfig.EvictionVariable);
        try
        {
            Environment.SetEnvironmentVariable(CacheConfig.SizeVariable, "1234");
            Environment.SetEnvironmentVariable(CacheConfig.EvictionVariable, "fifo");
            var c = CacheConfig.FromEnvironment();
            Assert.True(c.Enabled);
            Assert.Equal(1234, c.MaxEntries);
            Assert.Equal(CacheEvictionStrategy.FirstInFirstOut, c.Eviction);
            Environment.SetEnvironmentVariable(CacheConfig.SizeVariable, "off");
            Assert.False(CacheConfig.FromEnvironment().Enabled);
            Environment.SetEnvironmentVariable(CacheConfig.SizeVariable, " ");
            Environment.SetEnvironmentVariable(CacheConfig.EvictionVariable, "LRU");
            Assert.Equal(CacheConfig.Default.MaxEntries, CacheConfig.FromEnvironment().MaxEntries);   // blank = the default
            Assert.Equal(CacheEvictionStrategy.LeastRecentlyUsed, CacheConfig.FromEnvironment().Eviction);
        }
        finally
        {
            Environment.SetEnvironmentVariable(CacheConfig.SizeVariable, oldSize);
            Environment.SetEnvironmentVariable(CacheConfig.EvictionVariable, oldEv);
        }
    }

    /// <summary>The vocabulary over values as read (kb/Work PB5918), never through the process environment: an unreadable
    /// value set there would stop every run unit another test class starts meanwhile.</summary>
    [Theory]
    [InlineData(null, null, true, 8192, CacheEvictionStrategy.LeastRecentlyUsed)]
    [InlineData("", "", true, 8192, CacheEvictionStrategy.LeastRecentlyUsed)]
    [InlineData("FALSE", null, false, 0, CacheEvictionStrategy.LeastRecentlyUsed)]
    [InlineData("0", "FIFO", false, 0, CacheEvictionStrategy.FirstInFirstOut)]
    [InlineData(" 64 ", "Fifo", true, 64, CacheEvictionStrategy.FirstInFirstOut)]
    public void Config_Parse_ReadsTheVocabulary(string? size, string? eviction, bool enabled, int maxEntries, CacheEvictionStrategy strategy)
    {
        var c = CacheConfig.Parse(size, eviction);
        Assert.Equal(enabled, c.Enabled);
        Assert.Equal(maxEntries, c.MaxEntries);
        Assert.Equal(strategy, c.Eviction);
    }

    [Theory]
    [InlineData("nonsense", null, "WISEOWL_COBOL_COLLATION_CACHE='nonsense' is not off, false, 0 or a positive number of keys; unset it to keep the default (8192 keys)")]
    [InlineData("-5", null, "WISEOWL_COBOL_COLLATION_CACHE='-5' is not off, false, 0 or a positive number of keys; unset it to keep the default (8192 keys)")]
    [InlineData("+5", null, "WISEOWL_COBOL_COLLATION_CACHE='+5' is not off, false, 0 or a positive number of keys; unset it to keep the default (8192 keys)")]
    [InlineData("99999999999", null, "WISEOWL_COBOL_COLLATION_CACHE='99999999999' is not off, false, 0 or a positive number of keys; unset it to keep the default (8192 keys)")]
    [InlineData(null, " lurr ", "WISEOWL_COBOL_COLLATION_CACHE_EVICTION='lurr' is not lru or fifo; unset it to keep the default (lru)")]
    // kb/Work PB6429: "size" was a second spelling of fifo kept for the misnamed SizeBased value; it is no longer read.
    [InlineData(null, "size", "WISEOWL_COBOL_COLLATION_CACHE_EVICTION='size' is not lru or fifo; unset it to keep the default (lru)")]
    public void Config_Parse_RefusesAnUnreadableValue_NamingTheVariable(string? size, string? eviction, string message)
    {
        var e = Assert.Throws<FormatException>(() => CacheConfig.Parse(size, eviction));
        Assert.Equal(message, e.Message);
    }

    [Fact]
    public void ConcurrentCallers_GetOneKeyPerText_AndNeverAWrongOne()
    {
        var cache = new CollationKeyCache(Collator.Root, new CacheConfig(MaxEntries: 64, EvictionFraction: 0.25));
        string[] texts = Enumerable.Range(0, 200).Select(i => $"text-{i % 90}").ToArray();
        var seen = new System.Collections.Concurrent.ConcurrentDictionary<string, CollationKey>();
        Parallel.For(0, 4000, new ParallelOptions { MaxDegreeOfParallelism = 8 }, i =>
        {
            string t = texts[i % texts.Length];
            var k = cache.GetKey(t);
            Assert.Equal(0, k.CompareTo(Collator.Root.GetKey(t)));   // always the right key …
            seen.AddOrUpdate(t, k, (_, prev) => prev);
        });
        Assert.True(cache.Count <= 64);
        Assert.True(cache.Hits + cache.Misses == 4000);
        // … and while an entry lives, every caller sees the same instance.
        var e = cache.Entries.FirstOrDefault();
        if (e is not null) Assert.Same(e.Key, cache.GetKey(e.Text));
    }

    [Fact]
    public void TheMaximum_IsABound_OnceTheCallersStop_HoweverTheyRaced()
    {
        // kb/Work PB377. MaxEntries is a QUIESCENCE bound: while callers are inserting the count rides above it
        // (an insert has to push it over before anything evicts, and a batch counts its removals once at the end),
        // but when the last caller has returned the cache must be back within it.
        //
        // It was not. The thread inside an eviction pass took its removal budget as a SNAPSHOT, and every caller
        // that overflowed while it held the flag found the flag taken, went on, and left no trace of itself
        // anywhere — so an overflow raised mid-pass was DROPPED, and the cache stayed over its maximum until some
        // later insert happened to find the flag clear. When the workload ends inside a pass, that insert never
        // comes. Measured on the pre-fix cache: 1,594 keys in a cache configured with 512, and in the shape the
        // test above uses, all 90 distinct texts in a cache configured with 64 — which is the Linux-only red that
        // `Count <= 64` reported on 3 of 8 CI runs and that a re-run always hid.
        //
        // The callers here all stop on ONE flag, so they leave together and the round has a real chance of ending
        // while a pass is still in flight — the shape that fails. Against the pre-fix cache this failed 23 of 30
        // rounds; six rounds put a regression past 99.9% certain to be caught.
        const int max = 512;
        // child-budget-exempt: in-process threads of a cache stress test, no child process.
        int threads = Math.Max(16, Environment.ProcessorCount * 2);
        string[] texts = [.. Enumerable.Range(0, 1600).Select(i => $"pb377-{i}")];
        for (int round = 0; round < 6; round++)
        {
            var cache = new CollationKeyCache(Collator.Root, new CacheConfig(MaxEntries: max, EvictionFraction: 0.01));
            int stop = 0;
            using var start = new ManualResetEventSlim(false);
            var workers = new Thread[threads];
            for (int t = 0; t < threads; t++)
            {
                int seed = t;
                workers[t] = new Thread(() =>
                {
                    start.Wait();
                    for (int i = 0; Volatile.Read(ref stop) == 0; i++) cache.GetKey(texts[(i + seed) % texts.Length]);
                })
                { IsBackground = true };
                workers[t].Start();
            }
            start.Set();
            Thread.Sleep(15);
            Volatile.Write(ref stop, 1);
            foreach (var w in workers) w.Join();
            Assert.True(cache.Count <= max, $"round {round}: the cache settled at {cache.Count} keys, over its maximum of {max}");
            Assert.Equal(cache.Count, cache.Entries.Count);       // and the counter agrees with the map it counts
        }
    }

    [Fact]
    public void PerCollatorCaches_StayApart_AndAreReused()
    {
        var es = LocaleCollationResolver.ForLocale("es");
        var esCache = CollationKeyCache.For(es);
        Assert.Same(esCache, CollationKeyCache.For(es));
        Assert.NotSame(esCache, CollationKeyCache.Shared);
        var k = esCache.GetKey("ñ");
        Assert.Throws<ArgumentException>(() => k.CompareTo(CollationKeyCache.Shared.GetKey("ñ")));   // different collators
        Assert.Same(k, CollationKeyCache.For(es).GetKey("ñ"));
        Assert.Same(k, LocaleCollationResolver.GetKey("ñ", "es"));
    }

    // ---- integration: the LOCALE sequence, SORT/MERGE, the indexed key comparison --------------------------

    [Fact]
    public void LocaleCollation_KeyOf_UsesTheCache_AndOrdersLikeCompare()
    {
        var seq = new LocaleCollation("da");
        Assert.True(seq.SupportsKeys);
        var k1 = seq.KeyOf("Åse   ");                       // §2023:8.8.4.2.11: trailing spaces trimmed before keying
        var k2 = seq.KeyOf("Åse");
        Assert.Same(k1, k2);
        string[] words = ["Aase", "Åse", "aase", "øl", "Øl", "z", "æble", "a", "A", "AA", "Aa", "aa", "", "   "];
        foreach (string a in words)
            foreach (string b in words)
                Assert.Equal(Math.Sign(seq.Compare(a, b)), Math.Sign(seq.KeyOf(a)!.CompareTo(seq.KeyOf(b))));
        Assert.False(new AlphanumericCollation([65], [0], [65], 1).SupportsKeys);
    }

    [Fact]
    public void Sort_UnderALocaleSequence_OrdersLikeCompare_AndUsesKeys()
    {
        // A SORT with one alphanumeric key under the Swedish sequence: the result equals a stable sort by Compare.
        var seq = new LocaleCollation("sv");
        string[] records = ["ölm  ", "zed  ", "åsa  ", "abc  ", "ärlig", "Zoe  ", "øre  ", "aa   ", "ÅSA  ", "zed  "];
        const string name = "SD-CACHE-TEST";
        var keys = new[] { new CobolSort.Key(0, 5, Descending: false, Class: CobolSort.KeyClass.Alphanumeric, default) };
        CobolSort.Init(name, keys, seq, national: null);   // §2023:14.6.6 GR5 — Init IS the statement-start snapshot
        foreach (var r in records) CobolSort.Release(name, r, 0, 0, int.MaxValue);
        var before = CollationKeyCache.For(seq.Resolve()).Misses;
        CobolSort.Sort(name, duplicatesInOrder: true);
        var after = CollationKeyCache.For(seq.Resolve()).Misses;
        var sorted = new List<string>();
        while (CobolSort.Return(name, out string? rec)) sorted.Add(rec!);
        CobolSort.Close(name);
        var expected = records.Select((r, i) => (r, i)).OrderBy(x => x.r, Comparer<string>.Create(seq.Compare)).ThenBy(x => x.i).Select(x => x.r).ToList();
        Assert.Equal(expected, sorted);
        Assert.True(after > before, "the sort keyed its records through the cache");
        Assert.Equal("aa   ", sorted[0]);
        Assert.Equal("øre  ", sorted[^1]);                  // Swedish: ö/ø last (ø a secondary variant of ö; "ölm" < "øre" at level 1 on l < r)
    }
}
