// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>An atom of the polynomial <see cref="TypeSixClassifier"/> builds for an arithmetic expression at an integer argument position: a
/// term of the expression that is not a constant. An <paramref name="Integer"/> atom takes integer values only (a fixed-point item's integer
/// count of its least unit, an integer function, an index-name, a counter register); a real atom any value (a floating-point item, a
/// numeric function). <paramref name="Digits"/> bounds an integer atom's magnitude, |x| &lt; 10^Digits, or is null when it is
/// unknown; <paramref name="Scale"/> is the item's scale, so the item's value is x × 10^(−Scale) (0 for any other atom).</summary>
internal readonly record struct PolynomialAtom(BoundExpr Term, bool Integer, int? Digits, int Scale);
