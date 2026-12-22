// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// The CORRESPONDING bound nodes (P7 Step 10e: the binder half moved to
// Binding/Procedure/Verbs/CorrespondingBinder.cs; these types STAY here — consumed by the emitter,
// BoundStores, UsageCollectionPass, the EC categorizer, and the source-generated visitor).

/// <summary>The verb a CORRESPONDING statement expands into per-pair implied statements
/// (ISO §2023:14.9.25.2 MOVE Format 2 / §2023:14.9.2.2 ADD Format 3 / §2023:14.9.44.2 SUBTRACT Format 3).</summary>
public enum CorrVerb { Move, Add, Subtract }

/// <summary>One hoisted group-operand anchor, emitted ONCE before the first implied statement — §2023:14.7.6: all item
/// identification for the pairs (including any subscript on the group operands) is done at the START of the
/// statement, never per implied statement. Exactly one field is set: <paramref name="RefGroup"/> is a member-path
/// group anchored by a <c>ref var</c> local (its table subscripts evaluate exactly once — the backend renders the
/// group place), or <paramref name="ViewOffset"/> is a Tier-B REDEFINES view group's computed window offset (a typed
/// position) pinned by a <c>long</c> local. <paramref name="Local"/> is that local by its identity
/// (<see cref="MethodLocal"/>), which the backend names where it declares it.</summary>
public sealed record CorrespondingHoist(MethodLocal Local, Place? RefGroup, Position? ViewOffset);

/// <summary>One corresponding pair (§2023:14.7.6): the resolved sending and receiving <see cref="Place"/>s of an
/// implied per-pair statement. Both are anchored on the statement's hoisted group locals where applicable.</summary>
public sealed record CorrespondingPair(Place Source, Place Target)
{
    /// <summary>MOVE CORRESPONDING only: the pair's implied MOVE (§2023:14.9.25.4 GR11 — "the same as if the user had
    /// referred to each pair of corresponding identifiers in separate MOVE statements"), BOUND through
    /// <c>MoveBinder.BindMoveOf</c> so it carries the storage facts and classification the written MOVE of the same
    /// two items does (the binder builds it, not the emitter). Null for ADD / SUBTRACT, whose implied
    /// statements are arithmetic. A child statement, so the generated <c>StatementChildren</c> walk reaches it.</summary>
    public BoundMove? Move { get; init; }

    /// <summary>ADD and SUBTRACT CORRESPONDING under ARITHMETIC IS STANDARD: whether this pair's implied statement uses native
    /// arithmetic (<c>NativeArithmeticOperations.PairUsesNativeArithmetic</c>); null when the statement decides nothing of its own.</summary>
    public bool? NativeArithmeticOperation { get; init; }
}

/// <summary>A MOVE/ADD/SUBTRACT CORRESPONDING statement, expanded at BIND time into its corresponding pairs in D1
/// declaration order (§2023:14.7.6 — "the order in which the elements in the group data item immediately following
/// CORRESPONDING are specified"). <paramref name="Rounding"/> is the statement's ONE rounded-phrase mode, applied
/// to EVERY pair store (§2023:14.9.2.2/§2023:14.9.44.2 — a single rounded-phrase after the receiving group); MOVE carries
/// <see cref="CobolRounding.Truncation"/>. <paramref name="Rounded"/> says whether that phrase is written (<see cref="Receiver.Rounded"/>). <paramref name="SizeError"/> is STATEMENT-level (§2023:14.7.6): one latching
/// flag across all checked pair stores, ONE phrase dispatch after every pair completes, the NOT branch suppressed
/// when any pair erred — never a per-pair phrase.</summary>
public sealed record BoundCorresponding(
    CorrVerb Verb,
    IReadOnlyList<CorrespondingHoist> Hoists,
    IReadOnlyList<CorrespondingPair> Pairs,
    CobolRounding Rounding,
    bool Rounded,
    SizeErrorPhrase? SizeError,
    Place SendingGroup,
    Place ReceivingGroup) : BoundStatement, IArithmeticStatement, IBoundImplicitOperands
{
    /// <summary>The statement WROTE the two group operands (<see cref="SendingGroup"/>, <see cref="ReceivingGroup"/>); the member pairs and
    /// the hoisted anchors are what the binder expanded them into, not references the program made (X3.23-1985 USE FOR DEBUGGING
    /// general rule 5: "explicitly references").</summary>
    public IEnumerable<object> ImplicitOperands => [Hoists, Pairs];

    /// <summary>COBOL-85 MOVE only: the identification steps of the two group operands (the statement pre-ops their subscripts
    /// registered), run again before EACH pair's MOVE, because §1985:VI.6.19.4 GR2 evaluates "Any length evaluation or
    /// subscripting associated with identifier-2 ... immediately before the data is moved to the respective data item".
    /// Empty for every other verb and edition, whose operands are identified once, at the start.</summary>
    public IReadOnlyList<BoundStatement> PairIdentification { get; init; } = [];
}
