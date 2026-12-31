// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The ACCEPT / DISPLAY verb emitter, a collaborator over the per-unit
/// <see cref="EmitContext"/>. Every runtime member is a <c>RuntimeRefs</c> reference.</summary>
internal sealed class AcceptDisplayEmitter(EmitContext ctx, NumericRenderer num, MoveEmitter move, IStatementSink statements)
{
    /// <summary>DISPLAY (ISO §2023:14.9.11). A numeric operand takes the form <c>--numeric-display</c> selects, and keeps its operational sign (unlike a
    /// move to an alphanumeric receiver). The UPON device routing (§2023:14.9.11.3 SR2 / §2023:14.9.11.4 GR8): a mnemonic bound to SYSERR writes the
    /// standard-error stream; CONSOLE / SYSOUT and the no-UPON default use the standard display device (standard output).</summary>
    public ImmutableArray<EmitStmt> EmitDisplay(BoundDisplay d)
    {
        // The characters of each operand are OperandCharacters.DeviceImage's.
        // A variable-length group operand displays in the implementor-defined format §2023:14.9.11.4 GR7 leaves to
        // us, documented as docs/conformance A.1 item 57: the generated CurrentImage(), fixed
        // members by the record-image member law, dynamic members at their current extent, following the
        // §2023:15.50.4 RV7 LENGTH-sum geometry, so LENGTH(G) equals the displayed width (a national member contributes
        // the two bytes per position it occupies, D-N1). An ODO table beside a dynamic member displays at its current
        // count, and a table of variable-length elements (OCCURS DEPENDING or dynamic-capacity, in a declared group or
        // a cell-backed one) shows each occurrence's own current image. The gate is CurrentExtentTransferImageCapable,
        // the one-way twin of the carrier's CurrentExtentImageCapable that also admits a class pointer/object leaf; a
        // WRITE / RELEASE of such a record reads it back and asks the carrier's.
        // A REDEFINES view is not such an operand (its read is a string window), except a cell-backed
        // variable-length group view (an EXTERNAL record, an ADDRESS-OF-taken record), which composes the same
        // current-extent image from the cell (PlaceFacts.IsVarGroupOperand).
        // A strongly-typed group with a class pointer/object leaf is a legal identifier-1
        // (§2023:14.9.11.3 SR1 bars only an item OF class pointer/object; a strongly-typed group's class is its
        // type-name, §2023:8.5.2.1) whose GR1 device conversion is ours to define, docs/conformance A.1 item 56:
        // its storage image, each such leaf as 8 positions of reserved placeholder (D-SLOT). This is a one-way
        // transfer reader, so comparison and read-back keep refusing an image that cannot be inverted. An intrinsic
        // function's string argument asks the same reader, and the variable-length case above lives in it too, so
        // DISPLAY and a function argument cannot answer "what are this group's characters" differently.
        // A fixed-point numeric item is DISPLAY's GR1 device conversion, in the form the compilation selected
        // (--numeric-display DOC-A.1-56); every other operand is the transfer reader's, as above.
        return [DisplayNodes.Build(num, d, ctx.NumericDisplay), .. d.Host is HostValue.None ? [] : HostPhrases(EmitFamily.Display, d.OnException, d.NotOnException)];
    }

    /// <summary>The [NOT] ON EXCEPTION phrases of a transfer with an environment or command-line device: the exception is that the device had no value to give or could
    /// not take this one (<c>HostEnvironment.Found</c>).</summary>
    private ImmutableArray<EmitStmt> HostPhrases(EmitFamily family, IReadOnlyList<BoundStatement>? on, IReadOnlyList<BoundStatement>? notOn)
    {
        if (on is null && notOn is null) return [];
        var b = ctx.RequiredTree("the exception phrases of an environment or command-line device").Builder;
        using var _ = b.Family(family);
        return ConditionalPhrase.ComplementaryPair(b, statements, () => b.Unary(UnaryOp.Not, AcceptNodes.Found(b)), on, notOn);
    }

    /// <summary>ACCEPT (ISO §2023:14.9.1). Format 1 (device) is the GR1-GR4 transfer: 80-character card-image records
    /// from standard input (<c>AcceptSource.Device</c>), stored aligned left by size, explicitly not the MOVE
    /// rules (JUSTIFIED is irrelevant; GR4a left-aligned fill / GR4b leftmost truncation). Format 2 (temporal) is
    /// the GR6 transfer: the clock value as a conceptual UNSIGNED INTEGER USAGE DISPLAY item of fixed width
    /// (GR7-GR12) stored BY THE MOVE RULES, the bound implicit MOVE <see cref="BoundAccept.Store"/>, which the
    /// MOVE emitter renders.</summary>
    public ImmutableArray<EmitStmt> EmitAccept(BoundAccept a) => a.Kind switch
    {
        AcceptKind.Device => EmitAcceptDevice(a.Target),
        AcceptKind.EnvironmentVariable or AcceptKind.EnvironmentValue or AcceptKind.CommandLine or AcceptKind.ArgumentNumber or AcceptKind.ArgumentValue => EmitAcceptHostValue(a),
        _ => EmitAcceptTemporal(a),
    };

    /// <summary>A value of the environment or the command line: the device fills the conceptual item, the bound implicit MOVE transfers it, and the exception phrases follow.
    /// A variable that does not exist is a value of no characters, which leaves a character receiver spaces and a numeric one zero, as in GnuCOBOL; an argument
    /// after the last one is no value, and the receiver keeps its own.</summary>
    private ImmutableArray<EmitStmt> EmitAcceptHostValue(BoundAccept a)
    {
        var filled = AcceptNodes.BuildHostValue(ctx, num, a);
        var stored = move.Emit(a.Store!);
        if (a.Kind is AcceptKind.ArgumentValue)
        {
            var b = ctx.RequiredTree("ACCEPT FROM ARGUMENT-VALUE").Builder;
            using var family = b.Family(EmitFamily.Accept);
            stored = [b.If(AcceptNodes.Found(b), b.Block(stored))];
        }
        return [filled, .. stored, .. HostPhrases(EmitFamily.Accept, a.OnException, a.NotOnException)];
    }

    /// <summary>The Format 1 transfer (<see cref="AcceptNodes"/>).</summary>
    private ImmutableArray<EmitStmt> EmitAcceptDevice(Place target) => [AcceptNodes.BuildDevice(ctx, target, ctx.NumericDisplay, num.UnitDecimalPointIsComma)];

    /// <summary>Format 2: the temporal transfer (ISO §2023:14.9.1.4 GR6-GR12). Two steps, and only the first is
    /// ACCEPT's: the clock reading fills the GR7-GR12 conceptual item (an unsigned integer of usage display, the
    /// binder's compiler temp <see cref="BoundAccept.Conceptual"/>), then GR6's transfer "according to the rules for
    /// the MOVE statement" is the bound implicit MOVE <see cref="BoundAccept.Store"/>, rendered by the MOVE emitter.
    /// This method carries no receiver-category arm: it does not write its own numeric / edited /
    /// alphanumeric / national / float / group stores, a second copy of <c>ElementaryMoveConverter.ConvertSource</c>.</summary>
    private ImmutableArray<EmitStmt> EmitAcceptTemporal(BoundAccept a)
    {
        var clock = AcceptNodes.BuildClock(ctx, a);
        return [clock, .. move.Emit(a.Store!)];
    }
}
