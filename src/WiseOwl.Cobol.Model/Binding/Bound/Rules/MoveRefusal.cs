// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>One refusal of the §2023:14.9.25.3 validity question: the rule and its reason text.</summary>
public readonly record struct MoveRefusal(MoveRule Rule, string Reason);
