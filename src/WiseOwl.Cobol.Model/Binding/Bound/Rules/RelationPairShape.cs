// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>Which §2023:8.8.4.2 comparison a relation's operand pair selects. <see cref="RelationPair"/> decides it once, from both
/// operands, for every relation surface (IF, EVALUATE pairings and ranges, PERFORM UNTIL, SEARCH WHEN, abbreviated relations), and
/// nothing else answers the question. A whole-group character image comparison is right for only one of the three shapes below, so it
/// cannot serve every group pair.</summary>
internal enum RelationPairShape
{
    /// <summary>Each operand compares as one item (an elementary item under its own class rules, a fixed-length
    /// group as ISO §2023:8.8.4.2.1 says: "For comparison, an alphanumeric group item shall be treated as an elementary
    /// alphanumeric data item") so a (weakly-typed, fixed-length) group's character image is its operand value.</summary>
    Flat,

    /// <summary>Two strongly-typed group items of the same type (§2023:8.8.4.2.3 SR1): ISO §2023:8.8.4.2.12, "each
    /// elementary item of the first operand is compared with the corresponding elementary item of the second
    /// operand, in accordance with the rules for comparison of elementary items and in the order in which the
    /// elementary items are specified". Image order is not element order for a signed, float, national-collated or
    /// pointer leaf, so this pair is lowered at bind to its element comparisons
    /// (<c>StrongGroupComparison</c>).</summary>
    StrongElementOrder,

    /// <summary>A pair one or both of whose operands is a variable-length group (§2023:8.5.1.12.1, "a group item whose
    /// data description has at least one dynamic-length elementary item or dynamic-capacity table as a
    /// subordinate item"), which "is not equivalent to an alphanumeric data item and may not undergo a comparison
    /// … unless the other operand is a compatible group"; a compatible pair compares by §2023:8.8.4.2.17.</summary>
    VariableLengthGroup,
}
