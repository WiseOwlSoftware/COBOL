// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>How a catalog row binds: <see cref="Runtime"/>, a runtime body; <see cref="Fold"/>, a
/// compile-time fold. Every function of the catalog has one of the two.</summary>
public enum IntrinsicBind { Runtime, Fold }
