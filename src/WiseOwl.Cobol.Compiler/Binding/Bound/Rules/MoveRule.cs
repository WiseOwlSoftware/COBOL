// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>WHICH §2023:14.9.25.3 syntax rule refused a sender/receiver pair — the part of a refusal a caller frames
/// (its diagnostic code); the rule text itself is <see cref="MoveRefusal.Reason"/>.</summary>
public enum MoveRule
{
    /// <summary>SR2 — a strongly-typed group receiver takes only a same-type group.</summary>
    StrongGroup,
    /// <summary>SR6 / SR7 / SR8 — the source-shape rules (ZERO to alphabetic, non-boolean figurative to boolean,
    /// the fixed-width binary family to a non-numeric receiver).</summary>
    SourceShape,
    /// <summary>SR9 — a variable-length group moves only to or from a compatible group (§2023:8.5.1.12).</summary>
    VariableLength,
    /// <summary>SR10 — Table 16 itself, "for all other cases not described in Syntax rules 8 and 9".</summary>
    Table16,
}
