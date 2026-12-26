// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Where a reserved page came from, in the order a reservation takes them.</summary>
internal enum PageOrigin
{
    /// <summary>A <c>released</c> page of the ledger.</summary>
    Released,

    /// <summary>A page of the FREE set.</summary>
    Free,

    /// <summary>A page at or past the page count: the file grows.</summary>
    Growth,

    /// <summary>A page the format has no number for (past its 2^32 pages; <see cref="BoundaryAt.Take"/>): the bound's
    /// slack beyond the last page. It is never written: taking it is the boundary (<see cref="Reservation.TryTake"/>).</summary>
    Beyond,
}
