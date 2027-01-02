// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>
/// The memory that the page caches of all open stores of a process share, under one limit. A cache asks for more a few pages at a time, when it needs them (<see cref="PageCache"/>). At the limit the
/// pages come from the store that has gone longest without using its oldest page, so a file nobody reads any more gives its memory to the one that is read.
/// <para>The default limit is the smaller of 256 MiB and an eighth of the memory the process may have, which in a container is the container's; <see cref="Variable"/> sets another. Under memory pressure
/// (<see cref="GCMemoryInfo.HighMemoryLoadThresholdBytes"/>) no cache grows beyond what it starts with.</para>
/// <para>The arrays of the pages are this memory's too. One that a cache has no use for, or that a closed store leaves, waits here for the next page of any store (<see cref="GiveArray"/>): were it left
/// to the garbage collector, a process that opens files and closes them, or makes one checkpoint after the other, would grow to a multiple of the limit before the collector sees a reason to run.</para>
/// <para>Order of the locks: this object's, then a cache's. A cache never calls in here with its own lock held.</para>
/// </summary>
internal sealed class StoreMemory
{
    /// <summary>The environment variable that sets the limit.</summary>
    public const string Variable = "WISEOWL_COBOL_STORE_CACHE";

    /// <summary>The default limit on a machine with room: 256 MiB.</summary>
    public const long MostByDefault = 256L << 20;

    /// <summary>The smallest limit: a smaller request is raised to it, so that a store holds the paths of its trees.</summary>
    public const long LeastBytes = 1L << 20;

    /// <summary>The pages a cache gets or gives at once.</summary>
    public const int Step = 64;

    /// <summary>What a page takes: its bytes, and its node with the place of every entry.</summary>
    public const int BytesOfPage = PageHeader.PageSize + 512;

    private static StoreMemory? _ofProcess;

    private readonly Lock _gate = new();
    private readonly List<Share> _shares = [];

    /// <summary>The arrays that wait, by their pages, and how many pages they are together.</summary>
    private readonly Dictionary<int, Stack<byte[]>> _arrays = [];
    private int _waiting;
    private readonly Func<bool> _isScarce;
    private int _used, _lookAt = 16;
    private long _now;

    /// <summary>A memory of <paramref name="pages"/> pages; <paramref name="isScarce"/> says whether the machine has little left.</summary>
    public StoreMemory(int pages, Func<bool>? isScarce = null) => (Limit, _isScarce) = (Math.Max(1, pages), isScarce ?? IsMachineShort);

    /// <summary>The memory of every store this process opens. Read at the first OPEN, inside the activation boundary that reports an unreadable setting.</summary>
    public static StoreMemory OfProcess
    {
        get
        {
            if (_ofProcess is { } made) return made;
            var limit = new StoreMemory(PagesIn(LimitFrom(Environment.GetEnvironmentVariable(Variable), GC.GetGCMemoryInfo().TotalAvailableMemoryBytes)));
            return Interlocked.CompareExchange(ref _ofProcess, limit, null) ?? limit;
        }
    }

    /// <summary>The limit in bytes that <paramref name="value"/> (null: unset) asks for, in a process that may have <paramref name="available"/> bytes.</summary>
    internal static long LimitFrom(string? value, long available)
    {
        string text = value?.Trim() ?? "";
        long limit = text.Length == 0 ? (available > 0 ? Math.Min(MostByDefault, available / 8) : MostByDefault)
            : SortMemory.ParseSize(text) ?? throw EnvironmentSetting.Unreadable(Variable, text, "a byte count with an optional K, M or G suffix (powers of 1024)",
                "keep the default (an eighth of the memory, at most 256M)");
        return Math.Max(limit, LeastBytes);
    }

    private static int PagesIn(long bytes) => (int)Math.Min(int.MaxValue / 8, bytes / BytesOfPage);

    /// <summary>The pages all stores together hold at most.</summary>
    public int Limit { get; }

    /// <summary>The pages the stores have now.</summary>
    public int Used => Volatile.Read(ref _used);

    /// <summary>The stores have changed nodes that no page on the medium has, and more of them than there is room for: a checkpoint is the one way to have less.</summary>
    public bool IsOver => Used > Limit;

    /// <summary>Whether <paramref name="pages"/> pages are free that no store has.</summary>
    public bool HasUnused(int pages) => Used + pages <= Limit;

    /// <summary>The time, for "used longest ago": how many pages were put into a cache so far.</summary>
    public long Now => Volatile.Read(ref _now);

    /// <summary><paramref name="pages"/> pages are put into a cache: the time goes on.</summary>
    public long Tick(int pages) => Interlocked.Add(ref _now, pages);

    /// <summary>More pages for <paramref name="cache"/>, a <see cref="Step"/> if there are as many; at least <paramref name="least"/>, which it has in memory already and cannot do without. How many it got.
    /// <paramref name="starts"/>: it has less than every store may have.</summary>
    public int Grow(PageCache cache, int least, bool starts)
    {
        if (least <= 0 && !starts && _isScarce()) return 0;
        lock (_gate)
        {
            int wanted = Math.Max(Step, least);
            if (_used + wanted > Limit)
            {
                DropTheCollected();
                while (_used + wanted > Limit && TakeFromTheIdlest(cache, mustGive: _used + least > Limit)) { }
            }
            int given = Math.Max(least, Math.Min(wanted, Limit - _used));
            if (given <= 0) return 0;
            cache.Share ??= Joined(cache);
            cache.Share.Pages += given;
            _used += given;
            return given;
        }
    }

    /// <summary>How many arrays were made so far: what a test asks.</summary>
    internal int ArraysMade { get; private set; }

    /// <summary>An array for <paramref name="pages"/> whole pages, neighbours, whatever is in it.</summary>
    public byte[] TakeArray(int pages = 1)
    {
        lock (_gate)
        {
            if (_arrays.TryGetValue(pages, out var fitting) && fitting.TryPop(out byte[]? array))
            {
                _waiting -= pages;
                return array;
            }
            ArraysMade++;
            // Those that wait are of no use here. What the stores have and what waits stay within the limit together.
            foreach (var (length, others) in _arrays)
                while (_used + _waiting + pages > Limit && others.TryPop(out _)) _waiting -= length;
        }
        // It is used again and again, so it is made where the collector moves nothing: pages copied from one generation to the next would take their size again until the collector gives the old place back.
        return GC.AllocateUninitializedArray<byte>(pages * PageHeader.PageSize, pinned: true);
    }

    /// <summary>Nobody reads <paramref name="array"/> any more. It is kept, for one that is dropped leaves a gap nobody fills before the next full collection, and a new one is made beside it. A waiting
    /// array is always used before another of its length is made, so there are never more of a length than were in use at one time; those beyond the limit go when they wait.</summary>
    public void GiveArray(byte[] array)
    {
        int pages = array.Length / PageHeader.PageSize;
        lock (_gate)
        {
            if (_waiting >= Limit) return;
            if (!_arrays.TryGetValue(pages, out var waiting)) _arrays.Add(pages, waiting = []);
            waiting.Push(array);
            _waiting += pages;
        }
    }

    /// <summary><paramref name="pages"/> pages come back from <paramref name="share"/>.</summary>
    public void TakeBack(Share share, int pages)
    {
        lock (_gate)
        {
            share.Pages -= pages;
            _used -= pages;
        }
    }

    /// <summary>The store of <paramref name="share"/> is closed.</summary>
    public void Leave(Share share)
    {
        lock (_gate)
        {
            if (_shares.Remove(share)) _used -= share.Pages;
            share.Pages = 0;
        }
    }

    private Share Joined(PageCache cache)
    {
        if (_shares.Count >= _lookAt)
        {
            DropTheCollected();
            _lookAt = Math.Max(16, 2 * _shares.Count);
        }
        var share = new Share(cache);
        _shares.Add(share);
        return share;
    }

    /// <summary>A store whose run unit ended without a CLOSE has nobody who gives its pages back.</summary>
    private void DropTheCollected() => _shares.RemoveAll(share =>
    {
        if (share.Cache.TryGetTarget(out _)) return false;
        _used -= share.Pages;
        return true;
    });

    private bool TakeFromTheIdlest(PageCache asks, bool mustGive)
    {
        long oldest = mustGive ? long.MaxValue : asks.OldestUse;
        (Share? share, PageCache? idlest) = (null, null);
        foreach (var other in _shares)
            if (other.Cache.TryGetTarget(out var cache) && cache != asks && cache.OldestUse is var use && use < oldest) (oldest, share, idlest) = (use, other, cache);
        int given = idlest?.GiveUp(Step) ?? 0;
        if (given == 0) return false;
        share!.Pages -= given;
        _used -= given;
        return true;
    }

    private static bool IsMachineShort()
    {
        var memory = GC.GetGCMemoryInfo();
        return memory.HighMemoryLoadThresholdBytes > 0 && memory.MemoryLoadBytes >= memory.HighMemoryLoadThresholdBytes;
    }

    /// <summary>What one store's cache has of the memory. It does not keep the cache alive.</summary>
    internal sealed class Share(PageCache cache)
    {
        public WeakReference<PageCache> Cache { get; } = new(cache);

        public int Pages { get; set; }
    }
}
