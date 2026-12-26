// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The ISO §2023:15.2 function-type classification — THE return-type column of the catalog (deep-dive D1):
/// Integer → scale-0 native integer; Numeric → exact NumX (unscaled long + scale) or double for the §2023:15.4.1
/// floating-math family; Alphanumeric/National → string; Boolean → bool; Index → occurrence number.</summary>
public enum IntrinsicType { Alphanumeric, Boolean, National, Numeric, Integer, Index }
