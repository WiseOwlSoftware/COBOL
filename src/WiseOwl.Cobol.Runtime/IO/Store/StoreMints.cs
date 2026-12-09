// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>⛔ THE STORE'S MINTS (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.6 R3's corollary, 2.2.1.7; kb/Work
/// PB6609): the generation page 2 carried when this store last saw or wrote it, and the three mints no page 2 the store writes
/// ever lowers — the highest generation claimed or seen (<see cref="Stamp"/>), the release ordinals and the transaction ids
/// this store has drawn. EVERY GENERATION IS CLAIMED BEFORE ANYTHING CARRIES IT: the next claim is one above the generation
/// last seen and above every claim, so a claim a refused or dead statement took is never issued again.</summary>
internal sealed class StoreMints
{
    /// <summary>Page 2's generation as this store last saw or wrote it (2.2.1.7).</summary>
    public ulong LastSeen { get; set; }

    /// <summary>The highest generation claimed or seen — the own last claim and page 2's <c>stamp mint</c> alike.</summary>
    public ulong Stamp { get; private set; }

    /// <summary>The highest release ordinal this store has seen or drawn.</summary>
    public ulong Release { get; private set; }

    /// <summary>The highest transaction id bound this store has seen or claimed.</summary>
    public ulong Transaction { get; private set; }

    /// <summary>Take <paramref name="m"/>'s mints and generation into the store's.</summary>
    public void See(MetaPage m)
    {
        Stamp = Math.Max(Stamp, Math.Max(m.StampMint, m.Generation));
        Release = Math.Max(Release, m.ReleaseMint);
        Transaction = Math.Max(Transaction, m.TransactionMint);
    }

    /// <summary>A generation claimed elsewhere (a promotion's own claim P) raises the stamp mint to it.</summary>
    public void Raise(ulong generation) => Stamp = Math.Max(Stamp, generation);

    /// <summary>The next claim: one above the highest of the generation last seen, page 2's mint as last read and this
    /// store's own last claim (2.2.1.7).</summary>
    public ulong NextClaim() => Math.Max(LastSeen, Stamp) + 1;

    /// <summary>Claim the next generation (<see cref="NextClaim"/>).</summary>
    public ulong Claim() => Stamp = NextClaim();

    /// <summary>A changing statement's draws over <paramref name="meta"/>: <paramref name="ordinals"/> release ordinals, and
    /// the transaction id a first change under commit control drew (<paramref name="drawnTransaction"/>, 0 for none), whose
    /// claim makes the transaction mint at least the id + 1 (2.2.1.10, finding R4-2).</summary>
    public void Draw(MetaPage meta, int ordinals, ulong drawnTransaction)
    {
        Release = Math.Max(Release, meta.ReleaseMint) + (ulong)ordinals;
        Transaction = Math.Max(Math.Max(Transaction, meta.TransactionMint), drawnTransaction == 0 ? 0 : drawnTransaction + 1);
    }

    /// <summary><paramref name="m"/> carrying the store's mints: every page 2 the store writes is written from its
    /// memory, so no mint on page 2 ever decreases.</summary>
    public MetaPage With(MetaPage m) => m with
    {
        StampMint = Math.Max(m.StampMint, Stamp),
        ReleaseMint = Math.Max(m.ReleaseMint, Release),
        TransactionMint = Math.Max(m.TransactionMint, Transaction),
    };
}
