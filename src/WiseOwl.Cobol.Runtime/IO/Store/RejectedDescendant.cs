// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A DESCENDANT the OPEN's adoption rule rejected (2.2.1.6 R6 step 3; <see cref="StoreOpening.Open"/>): its ledger
/// when readable (its <c>fresh</c> and <c>released</c> pages and its own pages were never committed, and the fence's
/// retirement returns them to the FREE tree, <see cref="StorePromotion"/>).</summary>
internal sealed record RejectedDescendant(Ledger? Ledger);
