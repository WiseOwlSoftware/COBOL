// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>The ACCEPT / DISPLAY verb emitter (P7 Step 9c — a real collaborator over the per-unit
/// <see cref="EmitContext"/>; the DISPLAY half moved in from the orchestrator partial, making the Step-5
/// filename honest). Every runtime-member fragment routes through <see cref="RuntimeApi"/>.</summary>
internal sealed class AcceptDisplayEmitter(EmitContext ctx, NumericRenderer num, MoveEmitter move)
{
    /// <summary>DISPLAY (ISO §2023:14.9.11): shows the sign-aware image (deSign defaults false — the operational sign is
    /// part of the displayed zoned representation, unlike a move to an alphanumeric receiver). The UPON device routing
    /// (§2023:14.9.11.3 SR2 / §2023:14.9.11.4 GR8): a mnemonic bound to SYSERR writes the standard-error stream; CONSOLE / SYSOUT
    /// and the no-UPON default use the standard display device (standard output) — the latter path is byte-identical.</summary>
    public ImmutableArray<EmitStmt> EmitDisplay(BoundDisplay d)
    {
        // A VARIABLE-LENGTH group operand displays in the implementor-defined format §2023:14.9.11.4 GR7 leaves to
        // us, documented as CONFORMANCE.md A.1 item 57: the generated CurrentImage() — fixed
        // members by the record-image member law, dynamic members at their CURRENT extent, following the
        // §2023:15.50.4 RV7 LENGTH-sum geometry, so LENGTH(G) equals the displayed width (a NATIONAL member contributes
        // the two bytes it occupies — D-N1 dissolved the old one-character divergence. An ODO table
        // beside a dynamic member displays at its CURRENT count, and a table of variable-length elements - OCCURS
        // DEPENDING or dynamic-capacity, in a declared group or a CELL-BACKED one - shows each
        // occurrence's own current image: the gate is CurrentExtentTransferImageCapable, the one-way twin of the
        // carrier's CurrentExtentImageCapable that also admits a class pointer/object leaf; a
        // WRITE / RELEASE of such a record reads it back and asks the carrier's).
        // ⛔ `vp is not RedefViewPlace`: a Tier-B class-tier VIEW's Read() is its string WINDOW — spelling
        // .CurrentImage() on it is CS1061 on `string` (whether a dynamic-length
        // member under REDEFINES is even legal is a screening question — the emitter defends
        // regardless, per the GroupImage doc's own law about window shapes).
        // A CELL-BACKED variable-length group view (an EXTERNAL record, an ADDRESS-OF-taken record)
        // is the exception: its view composes the same current-extent image from the cell, through the
        // same dispatcher (PlaceRenderer.VarGroupCurrentImage).
        // A strongly-typed group with a class pointer/object leaf: a legal identifier-1
        // (§2023:14.9.11.3 SR1 bars only an item OF class pointer/object; a strongly-typed group's class is its
        // type-name, §2023:8.5.2.1) whose GR1 device conversion is ours to define — CONFORMANCE.md A.1 item 56:
        // its STORAGE image, each such leaf as its 8 positions (a pointer's storage image an object's reserved placeholder, D-SLOT). The ONE-WAY
        // transfer reader (OperandText.AsTransferString), so comparison and read-back keep refusing a
        // non-injective, non-invertible image; an intrinsic function's string argument asks the same reader. The
        // variable-length arm described above lives in that reader too, so DISPLAY and a function
        // argument cannot answer "what are this group's characters" differently.
        // A fixed-point numeric item is DISPLAY's GR1 device conversion, in the form the compilation selected
        // (--numeric-display DOC-A.1-56); every other operand is the transfer reader's, as above.
        return [DisplayNodes.Build(num, d, ctx.NumericDisplay)];
    }

    /// <summary>ACCEPT (ISO §2023:14.9.1). Format 1 (device) is the GR1–GR4 transfer: 80-character card-image records
    /// from standard input (<c>AcceptSource.Device</c>), stored ALIGNED LEFT by SIZE — explicitly NOT the MOVE
    /// rules (JUSTIFIED is irrelevant; GR4a left-aligned fill / GR4b leftmost truncation). Format 2 (temporal) is
    /// the GR6 transfer: the clock value as a conceptual UNSIGNED INTEGER USAGE DISPLAY item of fixed width
    /// (GR7–GR12) stored BY THE MOVE RULES — the bound implicit MOVE <see cref="BoundAccept.Store"/>, which the
    /// MOVE emitter renders. (The legacy stored temporal text left-justified-raw for every
    /// receiver — a §2023:14.9.1.4 GR6 deviation its exact-width NIST receivers never exposed.)</summary>
    public ImmutableArray<EmitStmt> EmitAccept(BoundAccept a) => a.Kind == AcceptKind.Device ? EmitAcceptDevice(a.Target) : EmitAcceptTemporal(a);

    /// <summary>The Format 1 transfer (<see cref="AcceptNodes"/>).</summary>
    private ImmutableArray<EmitStmt> EmitAcceptDevice(Place target) => [AcceptNodes.BuildDevice(ctx, target, ctx.NumericDisplay, num.UnitDecimalPointIsComma)];

    /// <summary>Format 2 — the temporal transfer (ISO §2023:14.9.1.4 GR6–GR12). Two steps, and only the FIRST is
    /// ACCEPT's: the clock reading fills the GR7–GR12 conceptual item (an unsigned integer of usage display, the
    /// binder's compiler temp <see cref="BoundAccept.Conceptual"/>), then GR6's transfer "according to the rules for
    /// the MOVE statement" is the BOUND implicit MOVE <see cref="BoundAccept.Store"/>, rendered by the MOVE emitter.
    /// ⛔ This method carries no receiver-category arm: it does not write its own numeric / edited /
    /// alphanumeric / national / float / group stores — a second copy of <c>ElementaryMoveConverter.ConvertSource</c>.</summary>
    private ImmutableArray<EmitStmt> EmitAcceptTemporal(BoundAccept a)
    {
        var clock = AcceptNodes.BuildClock(ctx, a);
        return [clock, .. move.Emit(a.Store!)];
    }
}
