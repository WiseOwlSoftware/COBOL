// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The facts that belong to one activation: carried by the activation's own frame of the run unit's one
/// activation record (<c>ModuleStack</c>, through <see cref="IActivationIdentity.Running"/>), so an activation boundary
/// pushes one value with the frame it already pushes and the frame's pop restores the activator's. A fact added here
/// therefore reaches every boundary at once.
/// <list type="bullet">
/// <item><see cref="Selector"/>: the runtime element whose declaratives §2023:14.6.13.1.4 #3 selects over for a nonfatal
/// condition raised at a runtime site (§2023:14.9.49.4 GR3, GR4a: "the source element that contains the statement that
/// caused the condition"). A program's activation installs the program; a method's prologue
/// installs its own selection where it is in scope (<c>ModuleStack.InstallSelector</c>); null outside every activation. A
/// runtime raise site (a CONVERT substitution, a dynamic table's growth) knows no statement of its own, only the activation it
/// runs in, so any selector fixed elsewhere would let a callee's raise run the activator's declaratives. A generated element
/// overrides <see cref="INonfatalSelector.NonfatalDispatch"/> only when it has Format-3 selection machinery; every other one
/// answers <see cref="DispatchResult.NoHandler"/> by the interface default, so installing it unconditionally is correct.</item>
/// <item><see cref="Edition"/>: the edition the activated element, a program, a function or a method, was compiled for, so a run-time answer that differs by edition
/// answers by its text and a run-time message cites its rules.</item>
/// <item><see cref="ActivatorExternalMask"/>: the activating element's EC-EXTERNAL half (§2023:14.8.4.1), as
/// <see cref="ExternalChecks"/> bits, latched at the activation boundary before the activated element's checking scope
/// opens; the activated element's external-item registrations combine it (bitwise AND) with their own half.</item>
/// <item><see cref="ActivatorApplyCommit"/>: the activating element's EC-FLOW-APPLY-COMMIT checking (§2023:12.4.6.3.4 GR3,
/// GR4), which the activation of an APPLY COMMIT clause raises under.</item>
/// </list>
/// A method activation inherits what its prologue does not install (its frame is pushed with the running context), and the
/// main program's activation has no activating element, so its two activator facts are the root's: zero and false.
/// </summary>
/// <param name="Selector">The declaratives of the running element, or null when it has none that a nonfatal condition could
/// select.</param>
/// <param name="Edition">The edition the running element was compiled for, as its year.</param>
/// <param name="ActivatorExternalMask">The external-item conditions the activating element has checking on for, as
/// <see cref="ExternalChecks"/> bits.</param>
/// <param name="ActivatorApplyCommit">Whether the activating element has checking for EC-FLOW-APPLY-COMMIT on.</param>
public readonly record struct ActivationContext(INonfatalSelector? Selector, int Edition, int ActivatorExternalMask,
    bool ActivatorApplyCommit)
{
    /// <summary>The activated element is a COBOL-85 element. Outside every activation of a run unit whose main program has not
    /// started, <see cref="Edition"/> is COBOL-2023, the edition of a caller that states none, and this is false.</summary>
    [EditionDerived]
    public bool IsCobol85 => DialectBehaviors.HasNoExceptionConditions(Edition);

    /// <summary>How many nonfatal conditions of this activation's statements a USE procedure or a WHEN phrase has handled so far
    /// (<see cref="ExceptionEngine.HandledNonfatals"/>). A statement compares it with the value it had when the statement began:
    /// "If a phrase that specifies a NOT condition is specified in the statement and an exception condition is set to exist, the
    /// imperative-statement in that phrase is not executed" (§2023:14.6.13.1.4 3); §2014:14.6.12.1.3 3); §2002:14.5.12.1.3 3)). It
    /// belongs to the activation because the condition does: what a function activated for an operand handles inside itself is no
    /// condition of the statement.</summary>
    public int HandledNonfatals { get; init; }
}
