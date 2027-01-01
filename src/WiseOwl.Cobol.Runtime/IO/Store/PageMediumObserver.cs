// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The one fault seam of the paged store engine's medium:
/// a test's wrapper of the medium every client of the engine opens its store through, per
/// async flow (the <see cref="RetryDiscipline.PauseObserver"/> precedent), so a case can refuse, tear or kill at any page write
/// through a real client, a keyed store behind a file connector (<c>KeyedStore</c>) or the message control system's store
/// (<c>McsStore</c>), with one fake medium (<c>DyingPageMedium</c>, <c>RefusingPageMedium</c>) and no second seam.</summary>
internal static class PageMediumObserver
{
    private static readonly AsyncLocal<Func<IPageMedium, IPageMedium>?> Wrapper = new();

    /// <summary>The wrapper installed in the calling flow, or null; a test sets it before opening a store and clears it
    /// in a <c>finally</c>.</summary>
    public static Func<IPageMedium, IPageMedium>? Value
    {
        get => Wrapper.Value;
        set => Wrapper.Value = value;
    }

    private static readonly AsyncLocal<StoreMemory?> Small = new();

    /// <summary>The memory of the stores a test opens in the calling flow, instead of <see cref="StoreMemory.OfProcess"/>: a small one has a checkpoint due after a few changes.</summary>
    public static StoreMemory? Memory
    {
        get => Small.Value;
        set => Small.Value = value;
    }

    private static readonly AsyncLocal<int?> SettlementBytes = new();

    /// <summary>The most edits one record of the log has for the end of a transaction, where a test asks for fewer than <see cref="KeyedStore"/> gives it, so that a short transaction takes several.</summary>
    public static int? LargestSettlement
    {
        get => SettlementBytes.Value;
        set => SettlementBytes.Value = value;
    }

    private static readonly AsyncLocal<Func<string, IPageMedium?>?> Pages = new();

    /// <summary>Gives the pages of the file at an absolute path in the calling flow, for a client that opens a file no connector of the run unit has (<see cref="DecidedTransactions"/>); null, as the
    /// answer or here: the file's own.</summary>
    public static Func<string, IPageMedium?>? AtPath
    {
        get => Pages.Value;
        set => Pages.Value = value;
    }

    /// <summary>The medium a client of the engine hands its <see cref="PagedFile"/>: <paramref name="medium"/> itself, or the
    /// calling flow's wrapper of it. The one place a client reads the seam.</summary>
    public static IPageMedium Observe(IPageMedium medium) => Wrapper.Value?.Invoke(medium) ?? medium;
}
