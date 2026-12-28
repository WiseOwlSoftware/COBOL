// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The census of reference shapes the resolver defers. Every
/// deferred answer of the reference resolver (<c>RefOutcome.Deferred</c>) names one member, so the list of legal reference shapes Wise Owl COBOL has
/// not built is this enum and nowhere else; <c>DeferredShapes.Describe</c> (beside the resolver's answer) gives each its text and its
/// owner. A new deferral is a new member, and every member has a description.</summary>
public enum DeferredShape
{
    /// <summary>LINAGE-COUNTER / LINE-COUNTER / PAGE-COUNTER (§2023:8.4.3.14 / §2023:8.4.3.15) reached the resolver at a
    /// site that does not route the special register to its runtime source.</summary>
    UnroutedSpecialRegister,
    /// <summary>An expression subscript or reference-modifier bound in a context with no statement to evaluate it
    /// in (a data-division resolver has no segment materializer).</summary>
    SegmentWithoutStatement,
    /// <summary>A subscript or reference-modifier expression whose own operand is a deferred shape.</summary>
    DeferredSegmentOperand,
}
