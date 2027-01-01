// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// The one edition window of a catalogued element, and the one verdict it gives. Three catalogs carry an
/// element's editions: the construct registry (<see cref="ConstructDialectStatus"/>), the intrinsic-function catalog
/// (<c>IntrinsicSig</c>) and the exception-name catalog (<c>EcInfo.IntroducedIn</c>). No catalog writes the
/// window comparison itself or decides its own severity, for otherwise catalogs could disagree (a removed function
/// an error under <c>--permissive</c> where every removed construct is a warning). Every catalog hands its columns to this type, which
/// alone says where the element stands at an edition (<see cref="StatusAt"/>) and what the gate reports there
/// (<see cref="VerdictAt"/>, whose severity is <see cref="EditionSeverityPolicy"/>'s).
/// </summary>
/// <param name="IntroducedIn">The first edition that has the element (85/2002/2014/2023).</param>
/// <param name="RemovedIn">The first edition that removed it (null: never).</param>
/// <param name="ObsoleteIn">The first edition whose obsolete list names it (null: never).</param>
/// <param name="ArchaicIn">The first edition whose archaic list names it (null: never). An element on both lists in turn
/// (archaic in one edition, obsolete in a later one) is obsolete from <paramref name="ObsoleteIn"/> on.</param>
public readonly record struct EditionWindow(int IntroducedIn, int? RemovedIn = null, int? ObsoleteIn = null, int? ArchaicIn = null)
{
    /// <summary>The availability verdict at <paramref name="edition"/> (the year as <c>--std</c> spells it).</summary>
    public ConstructAvailability StatusAt(int edition)
    {
        if (edition < IntroducedIn) return ConstructAvailability.NotYetIntroduced;
        if (RemovedIn is { } r && edition >= r) return ConstructAvailability.Removed;
        if (ObsoleteIn is { } o && edition >= o) return ConstructAvailability.Obsolete;
        if (ArchaicIn is { } a && edition >= a) return ConstructAvailability.Archaic;
        return ConstructAvailability.Available;
    }

    /// <summary>True when the element is in force at <paramref name="edition"/>: introduced and not yet removed, whether or not
    /// flagged obsolete. An obsolete element is still a supported one (§1985:I.1.5.2.3: "A conforming implementation of Standard
    /// COBOL is required to support obsolete language elements"), so <see cref="ConstructAvailability.Obsolete"/> is in force:
    /// the one spelling of that rule for every site that branches on the edition fact.</summary>
    public bool IsInForceAt(int edition) =>
        StatusAt(edition) is ConstructAvailability.Available or ConstructAvailability.Obsolete or ConstructAvailability.Archaic;

    /// <summary>The one report verdict of a windowed element at <paramref name="edition"/>, or null when it is in force and
    /// unflagged: the availability, the severity <see cref="EditionSeverityPolicy"/> dictates for it (a removed element is an
    /// error, or a warning where the compilation accepts it, whichever catalog holds it; <paramref name="withoutEffect"/>: the element
    /// has no effect on the program), the code the catalog reports that
    /// availability under (<paramref name="codes"/>: catalogs keep their own codes as data; an obsolete element is the one flag
    /// code <see cref="EditionCodes.ObsoleteFlag"/> in every catalog) and, for an obsolete or removed
    /// element, the edition flag naming <paramref name="construct"/> as
    /// <paramref name="display"/>.</summary>
    public EditionVerdict? VerdictAt(EditionInfo edition, EditionGateCodes codes, string construct, string display, bool withoutEffect = false)
    {
        var availability = StatusAt(edition.Year);
        if (availability == ConstructAvailability.Available) return null;
        var (code, flag) = availability switch
        {
            ConstructAvailability.NotYetIntroduced => (codes.NotYetIntroduced, (EditionFlag?)null),
            ConstructAvailability.Removed => (codes.Removed ?? throw new System.Diagnostics.UnreachableException(
                $"{display}: removed by an edition, in a catalog that states no code for a removed element"), new EditionFlag(EditionFlagKind.Removed, construct, display, RemovedIn!.Value)),
            ConstructAvailability.Obsolete => (EditionCodes.ObsoleteFlag, new EditionFlag(EditionFlagKind.Obsolete, construct, display, ObsoleteIn!.Value)),
            ConstructAvailability.Archaic => (EditionCodes.ObsoleteFlag, new EditionFlag(EditionFlagKind.Archaic, construct, display, ArchaicIn!.Value)),
            _ => throw new ArgumentOutOfRangeException(nameof(edition), availability, "an availability with no code"),
        };
        return new EditionVerdict(availability, EditionSeverityPolicy.For(availability, edition, withoutEffect), code, flag);
    }
}

/// <summary>The codes one catalog reports the verdicts of its <see cref="EditionWindow"/> under: the codes are the
/// catalog's data, the verdict and its severity are the window's.</summary>
/// <param name="NotYetIntroduced">The code of an element the edition has not introduced.</param>
/// <param name="Removed">The code of an element the edition removed, or null for a catalog no edition has removed an element of (the
/// intrinsic functions): the first such removal needs a code of its own.</param>
public readonly record struct EditionGateCodes(string NotYetIntroduced, string? Removed = null);
