// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>How a catalog row binds: <see cref="Runtime"/>, a runtime body; <see cref="Fold"/>, a
/// compile-time fold. Every function of the catalog has one of the two.</summary>
public enum IntrinsicBind { Runtime, Fold }
