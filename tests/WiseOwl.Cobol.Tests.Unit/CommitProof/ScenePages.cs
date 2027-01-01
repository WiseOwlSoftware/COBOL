// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Store;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>The pages of the relative and indexed files of a scene. They belong to the physical file and not to its path, so a file that is moved keeps them, and the one that is made in the place of
/// another has its own. The file on the host stays empty: it has the locks and the name, and is all there is of
/// a file in which nobody has made room for a page.</summary>
internal sealed class ScenePages(FaultHostMedium.Machine machine)
{
    private readonly Dictionary<PhysicalFileIdentity, MemoryPageMedium> _pages = [];

    /// <summary>The memory of the scene's stores: in that of the process the stores of other tests, and what the machine has left, would say when a page goes to the medium.</summary>
    private readonly StoreMemory _memory = new(StoreMemory.OfProcess.Limit, static () => false);

    /// <summary>The paths of a scene's files, in the order in which a COMMIT takes the locks of their logs, so that it is the same in every run.</summary>
    internal static string[] Names(string directory, int count) =>
        [.. Enumerable.Range(0, count).Select(i => Path.Combine(directory, $"f{i}.dat")).OrderBy(static f => LogLockPlace.Of(SidecarLockFiles.LockDirectoryOf(f)))];

    /// <summary>Make the files, empty, so that their identities, which say in what order a COMMIT takes the ends, are in the order of <paramref name="paths"/>, or in the opposite one.</summary>
    internal static void MakeInOrder(string[] paths, bool areEndsInOrder)
    {
        string[] made = [.. paths.Select(static n => n + ".new")];
        foreach (string file in made) File.WriteAllBytes(file, []);
        made = [.. made.OrderBy(static f => HostFile.IdentityAt(f), Comparer<PhysicalFileIdentity?>.Create(PhysicalFileIdentity.Order))];
        for (int i = 0; i < paths.Length; i++) File.Move(made[areEndsInOrder ? i : paths.Length - 1 - i], paths[i]);
    }

    /// <summary>Do a statement that may open the file at <paramref name="path"/>, for <paramref name="actor"/>, whose every write, sync and cut of a page is a step, or for nobody of the scene.</summary>
    internal void Open(FileRegistry registry, FileOrg org, string path, Interleaving.Actor? actor, Action open)
    {
        path = FaultHostMedium.EndOf(path);   // the OPEN follows a link
        PageMediumObserver.AtPath = at =>
            HostFile.IdentityAt(at) is { } file && Known(file) is { } pages && pages.Open("asks").Length > 0 ? new SteppingPageMedium(() => pages, at, machine, actor) : null;
        if (org is not FileOrg.Sequential)   // the pages are asked for when the file is there
            PageMediumObserver.Value = _ => new SteppingPageMedium(() => Of(registry.Transactions.Changes.OfFull(path)?.NewFilePath ?? path), path, machine, actor);
        PageMediumObserver.Memory = _memory;
        try { open(); }
        finally { (PageMediumObserver.Value, PageMediumObserver.Memory) = (null, null); }
    }

    private MemoryPageMedium? Known(PhysicalFileIdentity file)
    {
        lock (_pages) return _pages.GetValueOrDefault(file);
    }

    private MemoryPageMedium Of(string path)
    {
        var file = HostFile.IdentityAt(path) ?? throw new InvalidOperationException($"no file is at '{path}'");
        lock (_pages)
        {
            if (!_pages.TryGetValue(file, out var pages)) _pages[file] = pages = new();
            return pages;
        }
    }

    /// <summary>Everything so far is on the medium.</summary>
    internal void Sync()
    {
        foreach (var pages in _pages.Values) pages.Open("seed").Sync();
    }

    /// <summary>The power fails: <paramref name="survives"/> is asked for each page that was not synced whether the medium has it.</summary>
    internal void LosePower(Func<bool> survives)
    {
        foreach (var pages in _pages.Values) pages.PowerLoss(_ => survives());
    }
}

/// <summary>The pages of a store, whose every write, sync and truncation is a step of a run unit. Nothing of a dead one reaches them.</summary>
internal sealed class SteppingPageMedium(Func<MemoryPageMedium> pages, string path, FaultHostMedium.Machine machine, Interleaving.Actor? actor) : IPageMedium
{
    private MemoryPageMedium.Handle? _pages;

    private MemoryPageMedium.Handle Inner => _pages ??= pages().Open(Guid.NewGuid().ToString("N"));

    private void Do(string what, Action operation)
    {
        actor?.Stop(what, canBeRefused: true);
        if (actor is not { IsDead: true }) operation();
    }

    public long Length => Inner.Length;

    public void Read(uint page, Span<byte> destination) => Inner.Read(page, destination);

    public void Write(uint page, ReadOnlySpan<byte> source)
    {
        actor?.Stop($"write page {page}", canBeRefused: true);
        Inner.Write(page, source);
    }

    public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => PageWiseMedium.WriteRun(this, first, pages);

    public void ReadAt(long offset, Span<byte> destination) => PageWiseMedium.ReadAt(this, offset, destination);

    public void WriteAt(long offset, ReadOnlySpan<byte> source) => PageWiseMedium.WriteAt(this, offset, source);

    public void Allocate(long length)
    {
        if (length > Inner.Length) Do("make room", () => Inner.Allocate(length));
    }

    /// <summary>None: the log is written, so that every record of it is a step.</summary>
    public ILogView? Map(long offset, int length, int? storedFrom) => null;

    public void Sync() => Do("sync pages", Inner.Sync);

    public void SyncName() => Do("sync name", () => machine.Disk.NameIsDurable(path));

    public void SetLength(long bytes) => Do("setlength pages", () => Inner.SetLength(bytes));
}
