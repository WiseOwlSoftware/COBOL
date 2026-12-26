// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>A §15.x.3 rule about the argument list AS A WHOLE, which no per-position code can express.</summary>
/// <remarks>
/// ⛔ THIS EXISTS BECAUSE THE RULES DO, AND A PER-POSITION SCREEN WAS SILENTLY IGNORING THEM. §2023:15.59.3 AR2 and §2023:15.63.3 AR2
/// are not decoration: without them <c>FUNCTION MAX(1 "A")</c> is accepted, and every argument passes its own
/// position's check while the LIST is illegal.
/// </remarks>
public enum CrossArgRule
{
    /// <summary>No cross-argument constraint beyond the per-position kinds.</summary>
    None,

    /// <summary>§2023:15.59.3 AR2 / §2023:15.63.3 AR2 — "All arguments shall be of the same class with the exception that
    /// mixing of arguments of alphabetic and alphanumeric classes is allowed." (The exception is free here:
    /// <see cref="PicCategory"/> folds alphabetic into alphanumeric, so the two are one class in this model.)</summary>
    AllSameClass,

    /// <summary>§2023:15.37.3 AR2 / §2023:15.68.3 AR2 / §2023:15.48.3 AR3 / §2023:15.79.3 AR3 — the positions that share argument-1's
    /// declared kind shall agree in class with argument-1. Positions declared with a DIFFERENT kind (FIND-STRING's
    /// integer argument-3) are governed by their own rule and are not part of this one.</summary>
    MatchArgument1,
}
