// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What the OPEN's adoption rule decided (2.2.1.6 R6): the work slot's class, whether the work slot was
/// adopted (a verified DESCENDANT) or the committed meta, and whether the OPEN fenced.</summary>
internal readonly record struct Adoption(WorkSlotClass WorkSlot, bool WorkAdopted, bool Fenced);
