// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary><c>MOVE source TO targets</c> (single sending operand): the explicit MOVE statement, and the
/// implicit move of every <c>… FROM</c> / <c>… INTO</c> phrase, which <see cref="ImplicitOf"/> identifies.
/// <para>The MOVE statement's move and the implicit move of a FROM or INTO phrase are built by <c>MoveBinder</c>, at bind time. A phrase's move is never
/// synthesized in the emitter, which is downstream of every bind-time MOVE screen and of the storage facts codegen
/// itself consumes, there <c>RELEASE R FROM WS-NUM</c> would escape the §2023:14.9.25.3 Table-16 refusal its explicit twin
/// draws, and <c>RELEASE N FROM QUOTE</c> would abort the RUN because <c>DataBindState.ImageForcedItems</c> had never seen the
/// receiver. The I-O and sort emitters never write
/// <c>new BoundMove</c>.</para></summary>
public sealed record BoundMove(BoundOperand Source, IReadOnlyList<Place> Targets) : BoundStatement, IBoundImplicitOperands
{
    /// <summary>The element moves of a group move are the statement's meaning (§2023:14.6.9.2), their element places and the DEPENDING items their
    /// counts read are not operands the program wrote (X3.23-1985 USE FOR DEBUGGING general rules 5 and 9: a group reference does not
    /// reference its subordinates).</summary>
    public IEnumerable<object> ImplicitOperands => ElementMoves.Count == 0 ? [] : [ElementMoves];

    /// <summary>Per-target stores, the §2023:14.9.25.4 GR2/GR3 sending operand for that receiver and the dispatch
    /// kind it classifies to, computed once at construction by the single authority
    /// (<see cref="MoveClassifier"/>), a computed record
    /// property, so every construction (the explicit MOVE statement and every implicit phrase move alike)
    /// carries them; the emitter renders by store and re-derives nothing.
    /// <para><see cref="Source"/> stays the written sending operand and is what every syntax screen reads
    /// (§2023:14.9.25.3 SR5/SR6/SR7 in <c>MoveBinder</c> and <c>VersionConformancePass.GateMove</c>): GR2/GR3
    /// substitute a VALUE, not a written figurative constant, and gating on the substitution would reject
    /// <c>MOVE "" TO PIC 9(3)</c>, which the standard permits.</para></summary>
    public IReadOnlyList<MoveStore> Stores { get; } = MoveClassifier.Classify(Source, Targets);

    /// <summary>The phrase this move is the implicit move of, or null for the explicit MOVE statement. It rides
    /// the node so a later consumer (a diagnostic, an edition gate) can name the statement without asking its
    /// parent, which a generic bound-tree walk cannot see.</summary>
    public ImplicitMovePhrase? ImplicitOf { get; init; }

    /// <summary>The element moves a §2023:14.9.25.4 GR9 group move owes after its character-position transfer (ISO
    /// §2023:14.6.9.2's last sentence, "Correspondingly numbered elements are moved according to the rules of the MOVE
    /// statement") one per corresponding table pair whose elementary elements are not identically
    /// described, in the receivers' order. Empty for every other move.
    /// <para>The list is on the move, not on a wrapping statement: GR9 is reached by the explicit MOVE and by every implicit
    /// move <c>MoveBinder.BindMoveOf</c> binds (READ / RETURN … INTO, WRITE / REWRITE / RELEASE … FROM, GOBACK …
    /// RETURNING), so a wrapper only the MOVE verb returned would leave those arms moving element images.</para></summary>
    public IReadOnlyList<TableElementMove> ElementMoves { get; init; } = [];

    /// <summary>This move over the same sender with its receivers replaced by <paramref name="targets"/>, which
    /// must be the receivers' own places with their run-time address fragments identified
    /// (<c>OperandIdentification</c>): the same items, so every screen <c>MoveBinder.BindMoveOf</c> asked of this
    /// move still holds, and <see cref="Stores"/> is recomputed over the new places by construction (a
    /// <c>with</c> expression would copy the stale <see cref="Stores"/>). A verb whose binder identifies its operands once
    /// at the head of the statement (§2023:14.6.4 7); UNSTRING's INTO / DELIMITER IN stores) rebuilds its bound moves
    /// through this. A move that owes §2023:14.6.9.2 element moves cannot be retargeted (their places carry their own
    /// subscripts) and that is refused loudly rather than answered with the unfrozen ones.</summary>
    public BoundMove Retargeted(IReadOnlyList<Place> targets) =>
        ElementMoves.Count == 0
            ? new BoundMove(Source, targets) { ImplicitOf = ImplicitOf }
            : throw new InvalidOperationException("a MOVE that owes element moves (ISO §2023:14.6.9.2) cannot be retargeted to frozen places");
}

/// <summary>One corresponding table pair's element moves (ISO §2023:14.6.9.2): for <see cref="Var"/> =
/// 1‥min(<see cref="SendingCount"/>, <see cref="ReceivingCount"/>), the bound elementary <see cref="Move"/> of
/// sending element <c>Var</c> to receiving element <c>Var</c>, after the group transfer has recreated or
/// overwritten the receiving table (§2023:14.6.9.2 rules 1 and 2: superfluous sending elements are not moved; the
/// receiving elements past the sender's capacity stay space filled, as does a dynamic receiver's tail up to its
/// minimum capacity). Both counts are §2023:14.6.9.1's current capacities (a fixed table's occurrence count, an
/// occurs-depending table's DEPENDING value, a dynamic-capacity table's current capacity) read after the group
/// transfer, so the receiver's is the recreated one.
/// <para><see cref="Move"/> is null exactly when <see cref="Unsupported"/> names a shape whose element places this
/// implementation cannot build (a table reached through a storage form the bind-time cursor does not walk); the
/// backend renders that loud rather than leave the element images unconverted.</para></summary>
/// <param name="Target">The index of the receiving operand in <see cref="BoundMove.Targets"/>.</param>
/// <param name="Var">The element loop counter, by its identity (<see cref="MethodLocal"/>): the backend
/// names it.</param>
/// <param name="SendingCount">The current capacity of the sending table. Null only beside an <paramref name="Unsupported"/>
/// text, when the table's elements could not be reached.</param>
/// <param name="ReceivingCount">The current capacity of the receiving table, null in the same case as
/// <paramref name="SendingCount"/>.</param>
/// <param name="Move">The move of one element, null when <paramref name="Unsupported"/> is not.</param>
/// <param name="Unsupported">What could not be built, for the run-time guard and the diagnostic; null when
/// <paramref name="Move"/> is set.</param>
public sealed record TableElementMove(
    int Target, MethodLocal Var, AllCount? SendingCount, AllCount? ReceivingCount, BoundMove? Move, string? Unsupported);
