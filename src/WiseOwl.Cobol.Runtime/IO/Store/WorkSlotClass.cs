// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>How the adoption rule classified the work slot (W, page 2) at OPEN against the committed meta.</summary>
internal enum WorkSlotClass
{
    /// <summary>W validates and its base is the committed generation: the last completed statement of the history.</summary>
    Descendant,

    /// <summary>W validates, its base is below the committed generation and its generation equals it: the promotion
    /// landed and its retirement did not.</summary>
    PromotionSource,

    /// <summary>Anything else: torn, superseded by a fence, or damaged.</summary>
    Foreign,
}
