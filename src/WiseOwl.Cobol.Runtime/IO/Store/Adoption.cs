// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What the OPEN's adoption rule decided (which meta page is the file): the work slot's class, whether the work slot
/// (a verified descendant) or the committed meta was adopted, and whether the OPEN fenced.</summary>
internal readonly record struct Adoption(WorkSlotClass WorkSlot, bool WorkAdopted, bool Fenced)
{
    /// <summary>The transaction whose COMMIT the committed meta has, and which the adopted state still has to clear away; 0 for none.</summary>
    public ulong Landed { get; init; }
}
