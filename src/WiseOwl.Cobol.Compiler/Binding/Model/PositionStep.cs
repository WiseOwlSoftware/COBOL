// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>A step a position runs each time it is read (<see cref="PositionEvaluated.Steps"/>). The model orders the steps and reads none: a
/// step is a statement of the bound tree (<c>BoundStatement</c>, the one kind), which the lowering renders.</summary>
public abstract record PositionStep;
