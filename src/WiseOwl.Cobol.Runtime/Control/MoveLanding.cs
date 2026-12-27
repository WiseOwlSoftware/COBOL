// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The record of a non-numeric elementary formal, filled by §2023:14.2.3 GR9's MOVE at the activation boundary.
/// The activated unit's compiler renders the receiving half of "a MOVE statement" into a record of the formal's
/// description, the alignment, space or boolean-zero fill and JUSTIFIED of §2023:14.6.8, the editing of an edited formal and
/// GR4's unedited group move (§2023:14.9.25.4 GR4, GR6), as <paramref name="Record"/>, over the sending half the activating element
/// states for the argument (<see cref="CobolArg.Sending"/>, which it renders from the argument's own description). The
/// record crosses as a character cell BY CONTENT with no numeric description, which the formal's text adapter reads as its
/// own (GR11). An argument that states no sending operand (a non-COBOL activator's) crosses unchanged.
/// </summary>
/// <param name="Record">The record's characters for one sending operand: the compiler's receiving half of the MOVE.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class MoveLanding(Func<MoveSending, string> Record) : CarrierLanding
{
    /// <inheritdoc/>
    public override CobolArg Land(in CobolArg arg, NumProfile? formal, bool checking) =>
        arg.Carrier.IsNull || arg.Sending is not { } sent ? arg
            : arg with { Carrier = ManagedPointer<string>.Cell(Record(sent)), Num = null, Sending = null };
}
