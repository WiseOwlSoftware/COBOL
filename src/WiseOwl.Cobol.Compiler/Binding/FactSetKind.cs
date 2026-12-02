// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Passes;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The identity of each append-only fact set of <see cref="DataBindState"/>
/// (docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1), kb/Work PB2352): the name a pass uses to DECLARE that it appends to, reads early or reads whole one of them
/// (<see cref="PassViews"/>), which <c>BindPipeline.ValidateDag</c> checks against <see cref="FactSetContract"/> and
/// <see cref="AppendGate"/> checks against what the pass really does.</summary>
public enum FactSetKind
{
    /// <summary><see cref="DataBindState.WholeGroupReferenced"/>.</summary>
    WholeGroupReferenced,
    /// <summary><see cref="DataBindState.ImageForcedItems"/>.</summary>
    ImageForcedItems,
    /// <summary><see cref="DataBindState.CharacterChannelItems"/>.</summary>
    CharacterChannelItems,
    /// <summary><see cref="DataBindState.ActivationSites"/>.</summary>
    ActivationSites,
    /// <summary><see cref="DataBindState.NumericStores"/>.</summary>
    NumericStores,
    /// <summary><see cref="DataBindState.RangeCollations"/>.</summary>
    RangeCollations,
    /// <summary><see cref="DataBindState.ResolvedOperands"/>.</summary>
    ResolvedOperands,
}

/// <summary>When each fact set may be appended to, and when it is complete: the contract a pass's declared
/// <see cref="PassViews"/> is checked against (DESIGN-architecture-review §8.3 (1): "a fact set is appended only in a phase that declares it, read
/// early only by a pass that says so, and read whole only after its last appender"). One switch per question, so a new
/// <see cref="FactSetKind"/> that has no row does not compile.</summary>
public static class FactSetContract
{
    /// <summary>The phases whose passes may append to <paramref name="kind"/>. A pass's phase is its
    /// <see cref="IPassInfo.Produces"/>.</summary>
    public static IReadOnlyList<PassPhase> AppendPhases(FactSetKind kind) => kind switch
    {
        // Group items used as a whole character image: the FILE record areas at FileRecordImageLeavesMarked
        // (MarkFileRecordImageLeaves), the boundary formals and the bound tree's whole-group operands at UsageCollected.
        FactSetKind.WholeGroupReferenced => [PassPhase.FileRecordImageLeavesMarked, PassPhase.UsageCollected],
        // Elementary items forced to their character image: the Tier-B REDEFINES leaves at RedefinesClassified
        // (ClassifyRedefinesClasses), the report print faces at ReportsResolved (ResolveReports), the CALL cells at
        // ExternalAndGlobalBound (CallBindExternalAndGlobal), the claimed BASED and addressable cells at StorageCellsClaimed
        // (PtrBindBasedAndAddressables), the FILE record leaves at FileRecordImageLeavesMarked (MarkFileRecordImageLeaves), the
        // figurative-fill and ref-mod-store receivers while the procedure division binds (ProcedureBound).
        FactSetKind.ImageForcedItems => [PassPhase.RedefinesClassified, PassPhase.ReportsResolved, PassPhase.ExternalAndGlobalBound,
            PassPhase.StorageCellsClaimed, PassPhase.FileRecordImageLeavesMarked, PassPhase.ProcedureBound],
        FactSetKind.CharacterChannelItems => [PassPhase.UsageCollected],
        FactSetKind.ActivationSites => [PassPhase.ProcedureBound],
        FactSetKind.NumericStores => [PassPhase.UsageCollected],
        // The THROUGH range carriers (kb/Work PB3214): a level-88 VALUE THROUGH ... IN alphabet-name-1 makes one in the ENTRY
        // WALK, before the first resolve pass (PassPhase.None: no pass runs there, so the walk declares no view), and an
        // EVALUATE WHEN range in procedure binding; code generation reads the set whole, after binding.
        FactSetKind.RangeCollations => [PassPhase.None, PassPhase.ProcedureBound],
        // What each procedure-division operand resolved to and each source element's procedure state (kb/Work PB6388): recorded
        // at the procedure binder's identification steps, read whole by the post-bind flag pass.
        FactSetKind.ResolvedOperands => [PassPhase.ProcedureBound],
        _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "a fact set kind has no contract row"),
    };

    /// <summary>The last phase that appends to <paramref name="kind"/>: a whole read (<see cref="IReads{T}"/>) is legal
    /// only in a later phase.</summary>
    public static PassPhase LastAppendPhase(FactSetKind kind) => AppendPhases(kind)[^1];
}
