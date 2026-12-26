// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The clauses of the standard's identical-description lists that are properties of the ENTRY rather than
/// of <see cref="PicInfo"/> — written once for every asker: ISO §2023:8.5.3.1 (type equivalence), §2023:9.3.6 3) (method
/// matching), §2023:9.3.8.2.3 rules 3/6 (interface conformance: overrides, IMPLEMENTS), §2023:14.8.2.3.2 rule 2 (BY REFERENCE
/// arguments) and §2023:14.8.3.3 (returning items). The PICTURE clause itself is <see cref="PictureClauseIdentity"/>,
/// carried on <see cref="PicInfo.Clause"/>.</summary>
public static class DescriptionClauses
{
    /// <summary>ALIGNED (§2023:13.18.1), at an edition whose lists name it
    /// (<see cref="EditionInfo.ClauseIdentityComparesAligned"/>), and DYNAMIC LENGTH with its LIMIT phrase and its structure's definition (§2023:13.18.19; the name never, DESIGN-external-repository §6.4), asked of
    /// both sides; null when they agree. Comparing neither would let <c>PIC 1(8) USAGE BIT ALIGNED</c> cross BY REFERENCE into
    /// <c>PIC 1(8) USAGE BIT</c>, and <c>PIC X DYNAMIC LENGTH</c> override <c>PIC X</c>. The activation and
    /// pair-mode relations read both clauses from the description's clause key (<c>ActivationDescriptions</c>), and this
    /// predicate is the §2023:8.5.3.1 profile compare's (<see cref="StrongTypeModel"/>).</summary>
    /// <param name="x">The formal parameter (or the sending returning item / one type's item).</param>
    /// <param name="y">The argument (or the receiving returning item / the other type's item).</param>
    /// <param name="edition">The edition whose list of clauses is asked.</param>
    public static string? AlignedOrDynamicLengthMismatch(DataItem x, DataItem y, EditionInfo edition)
    {
        if (edition.ClauseIdentityComparesAligned && x.IsAligned != y.IsAligned)
            return $"ALIGNED mismatch (the clause is specified for the {(x.IsAligned ? "formal" : "argument")} only — "
                + "the corresponding items shall have the same ALIGNED clause)";
        if (x.IsDynamicLength != y.IsDynamicLength)
            return "DYNAMIC LENGTH mismatch (the clause is specified for the "
                + $"{(x.IsDynamicLength ? "formal" : "argument")} only — the corresponding items shall have the "
                + "same DYNAMIC LENGTH clause)";
        // The structure is compared by its DEFINITION, never its name: a name is a word of its source element, and two
        // separately compiled elements name one layout two ways (DESIGN-external-repository §6.4).
        if (x.IsDynamicLength && (x.DynMaxSize != y.DynMaxSize
                || DynamicLengthStructure.KeyOf(x.DynStructure) != DynamicLengthStructure.KeyOf(y.DynStructure)))
            return $"DYNAMIC LENGTH mismatch (maximum size {x.DynMaxSize} vs {y.DynMaxSize}, structure "
                + $"{x.DynStructure?.Name ?? "(implementor)"} vs {y.DynStructure?.Name ?? "(implementor)"} — the "
                + "corresponding items shall have the same DYNAMIC LENGTH clause, its LIMIT and STRUCTURE phrases "
                + "included)";
        return null;
    }
}
