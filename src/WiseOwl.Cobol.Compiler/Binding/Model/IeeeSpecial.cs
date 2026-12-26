// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The three non-finite values ISO §2023:14.9.39.4 GR33 / GR34 / GR35 name — "a canonical representation of
/// infinity" / "of a quiet NaN" / "of a signaling NaN … as described in ISO/IEC 60559:2020, Clause 3, for the
/// basic interchange format corresponding to the usage of identifier-14".</summary>
public enum IeeeSpecial
{
    /// <summary>GR33 — an infinity.</summary>
    Infinity,
    /// <summary>GR34 — a QUIET NaN, "with the payload set to an implementor-defined value".</summary>
    QuietNaN,
    /// <summary>GR35 — a SIGNALING NaN, likewise with an implementor-defined payload.</summary>
    SignalingNaN,
}
