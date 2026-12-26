// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The rational value domain a §15.x.3 "The value of argument-1 shall be …" rule states for a §2023:15.4.1
/// binary64-family row. §2023:15.3 AR14
/// makes a value outside it EC-ARGUMENT-FUNCTION, and the renderer screens it on the exact operand before the
/// binary64 conversion (<c>NumericArguments.DomainScaled</c> / <c>DomainDec</c> / <c>DomainReal</c>), because a
/// correctly-rounded conversion moves a value across the bound. <c>IntrinsicArgumentDomainDriftTests</c> derives
/// the column from the standard's own rule text, so a new row with such a rule cannot omit it.</summary>
public enum IntrinsicDomain { None, ClosedUnit, NonNegative, Positive, AboveMinusOne }
