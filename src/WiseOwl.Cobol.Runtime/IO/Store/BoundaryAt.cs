// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>When a reservation meets the format's last page (2.2.1.9): the changing statement's BOUNDARY is at its
/// reservation, before its claim, and a retirement (a promotion, an OPEN's fence: no '24', its claim already taken) is
/// refused only at the page it writes past the end (<see cref="PageOrigin.Beyond"/>).</summary>
internal enum BoundaryAt
{
    /// <summary>The reservation is refused when its bound passes the format's last page.</summary>
    Reservation,

    /// <summary>The reservation lists the pages past the format's last as <see cref="PageOrigin.Beyond"/>.</summary>
    Take,
}
