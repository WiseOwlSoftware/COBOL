// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ <b>THE REFERENCE-TIME *-ARG-OMITTED FACT OF A FORMAL PARAMETER</b> (kb/Work PB971) — carried by the formal's
/// root <see cref="DataItem"/> (<see cref="DataItem.OmittedGuard"/>) and copied onto the ROOT segment of every
/// <see cref="AccessPath"/> built from that item, so every reference the backend renders through the path is
/// checked, whatever verb or operand position produced it. ISO §2023:14.9.4.4 GR12 (program), §2023:8.4.3.2.4 GR8 (function)
/// and §2023:14.9.23.4 GR10 (method) each set the kind's condition to exist when "a parameter for which the
/// omitted-argument condition is true is referenced … except as an argument or in the omitted-argument
/// condition"; the two exemptions never render the path (the condition reads <see cref="OmittedProbe"/>; a
/// forwarded whole formal forwards its carrier), so they need no list here.
/// <para>Set only when the compilation group can enable the kind's condition at all
/// (<c>TurnState.AnyEnabledFor</c>): with no such >>TURN the reference renders exactly as before — the
/// zero-scaffolding invariant — because the raise could never fire.</para>
/// </summary>
/// <param name="Presence">How the activated element learns that the argument was omitted: the formal's own
/// <see cref="OmittedProbe"/>, the one presence fact the omitted-argument condition and a forward read too. A program or
/// function formal's guarded reference reads its carrier's <see cref="OmittedProbe.Carrier.PresenceMember"/>; a method
/// formal's reads its presence parameter (<see cref="OmittedProbe.MethodFlag"/>).</param>
/// <param name="Kind">Which of the three conditions a reference raises: the kind of the activated element that owns the formal from 2014,
/// and <see cref="ActivatedElementKind.Program"/> for every element at 2002, whose one condition is EC-PROGRAM-ARG-OMITTED
/// (<see cref="WiseOwl.Cobol.Editions.ExceptionNameRule.OmittedArgumentRaisedKind"/>; kb/Work PB6107).</param>
/// <param name="FormalName">The COBOL name, for the diagnostic detail.</param>
/// <param name="PassesCarrier">True when the root segment the guard rides is a reference-type CARRIER that is passed
/// through the guard rather than taken by <c>ref</c>: a carrier-resident formal's <c>ManagedPointer</c> carrier (whose
/// <see cref="CarrierValueSegment"/> then applies to what the guard hands back) or a cell-backed class's
/// <c>StorageCell</c>. A fact about the root, never a piece of its text (kb/Work PB4320).</param>
public sealed record OmittedFormalGuard(OmittedProbe Presence, ActivatedElementKind Kind, string FormalName,
    bool PassesCarrier = false)
{
    /// <summary>The identifier of the <c>bool</c> that is TRUE when the argument was omitted: a program or function formal's presence member of
    /// the program class, a method formal's presence parameter.</summary>
    public string PresenceName => Presence switch
    {
        OmittedProbe.Carrier carrier => carrier.PresenceMember,
        OmittedProbe.MethodFlag flag => flag.FlagParam,
    };

    /// <summary>The guard a root segment over <paramref name="root"/> carries: the item's own, else — for a
    /// Tier-A/Tier-B view of a REDEFINES class whose canonical is the formal — the canonical's (a redefinition
    /// of the formal names the formal's storage).</summary>
    public static OmittedFormalGuard? Of(DataItem root) => root.OmittedGuard ?? root.Class?.Canonical.OmittedGuard;
}
