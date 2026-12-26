// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Where a reservation meets the format's last page. A changing statement is refused at its reservation, before
/// it takes its claim. A retirement (a promotion or an OPEN's fence, which answers no '24' and has already taken its claim)
/// is refused only at the page it writes past the end (<see cref="PageOrigin.Beyond"/>).</summary>
internal enum BoundaryAt
{
    /// <summary>The reservation is refused when its bound passes the format's last page.</summary>
    Reservation,

    /// <summary>The reservation lists the pages past the format's last as <see cref="PageOrigin.Beyond"/>.</summary>
    Take,
}
