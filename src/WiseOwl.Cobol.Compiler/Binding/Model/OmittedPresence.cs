// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ <b>WHERE THE OMITTED-ARGUMENT BOOLEAN OF A GUARDED FORMAL LIVES</b> (kb/Work PB971, PB6878, PB6872): the fact <see cref="OmittedFormalGuard.Presence"/> states, typed so a back end
/// reads it as a member or a parameter and never parses it out of C# text. Both carry the identifier the compiler allocated; what differs is what the identifier names.
/// <list type="bullet">
/// <item><see cref="Member"/> — a PROGRAM / FUNCTION formal's <c>bool</c> member of the program class (a property over the carrier's null state; a contained program's bridge declares it
/// too, kb/Work PB2096), true when the carrier is NULL (§2023:14.9.4.4 GR11).</item>
/// <item><see cref="Parameter"/> — a METHOD formal's <c>bool</c> presence parameter (§2023:14.9.23.4 GR9), in scope throughout the method body.</item>
/// </list>
/// </summary>
public closed record OmittedPresence
{
    private OmittedPresence() { }

    /// <summary>The allocated identifier of the member or the parameter.</summary>
    public abstract string Name { get; }

    /// <summary>A <c>bool</c> member of the program class.</summary>
    public sealed record Member(string MemberName) : OmittedPresence
    {
        /// <inheritdoc/>
        public override string Name => MemberName;
    }

    /// <summary>A <c>bool</c> parameter of the method.</summary>
    public sealed record Parameter(string ParameterName) : OmittedPresence
    {
        /// <inheritdoc/>
        public override string Name => ParameterName;
    }
}
