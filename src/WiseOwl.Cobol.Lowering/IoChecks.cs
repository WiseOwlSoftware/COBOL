// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering;

/// <summary>The EC-I-O checking of one statement for one file (<see cref="EcEmitter.IoChecksFor"/>), as masks of <c>ExceptionCatalog.IoBit</c> bits.</summary>
/// <param name="Mask">The names whose checking is enabled whatever the file's open mode.</param>
/// <param name="LocMask">Those of <paramref name="Mask"/> enabled WITH LOCATION: the same bit positions, so the generated <c>__IoCheckEc</c> answers §2023:15.32.3 RV1 for
/// the name it raises, and one name's LOCATION gives another no location information.</param>
/// <param name="InModes">The names enabled only for a file in the open modes a WHEN phrase names (§2023:14.9.28.4 GR14).</param>
internal sealed record IoChecks(int Mask, int LocMask, IReadOnlyList<ModeChecks> InModes)
{
    /// <summary>No EC-I-O name can be enabled for the file at the statement.</summary>
    public static readonly IoChecks None = new(0, 0, []);

    public bool Any => Mask != 0 || InModes.Count > 0;

    /// <summary>Some name's checking carries LOCATION, so the hook is given the statement and its location.</summary>
    public bool AnyLocation => LocMask != 0 || InModes.Any(m => m.LocMask != 0);

    /// <summary>The same checking: the lists are compared by their members.</summary>
    public bool SameAs(IoChecks other) => Mask == other.Mask && LocMask == other.LocMask && InModes.SequenceEqual(other.InModes);
}

/// <summary>The names enabled for a file in one of <paramref name="Modes"/> (a bit mask of <c>FileOpenMode</c> ordinals), and those of them enabled WITH LOCATION.</summary>
internal readonly record struct ModeChecks(int Modes, int Mask, int LocMask);
