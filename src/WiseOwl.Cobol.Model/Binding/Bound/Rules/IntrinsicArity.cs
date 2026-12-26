// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The §2023:15.3 arity model: a fixed argument count, optional trailing arguments (e.g. the RANDOM seed,
/// NUMVAL-C's currency), or a variable-length list (the statistical functions).</summary>
public enum IntrinsicArity { Fixed, OptionalTrailing, Variadic }
