// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>What a class-condition operand rule reads of the operand: its CATEGORY through the one operand-category reader,
/// its USAGE, whether it is an intrinsic function-identifier (SR3's second sentence), and the two description facts
/// §1985:VI.6.3.1.2's NUMERIC bar adds: an item described as alphabetic (PICTURE A, which this compiler
/// carries as category alphanumeric with <c>PicInfo.IsAlphabetic</c>), and a group holding an elementary item described
/// with an operational sign.</summary>
internal readonly record struct ClassOperandFacts(PicCategory? Category, Usage? Usage, bool Function, bool Alphabetic,
    bool SignedGroup);
