// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>An alphabet-name a COLLATING SEQUENCE clause or phrase wrote (the file control entry's, the OBJECT-COMPUTER's PROGRAM
/// COLLATING SEQUENCE, a SORT or MERGE statement's),
/// with what it names in each of the two disjoint alphabet classes, read where it is written
/// (<c>SpecialNamesBinder.WrittenAlphabet</c>): the one value the class test <c>SpecialNamesBinder.CollatingAlphabetFault</c> and
/// the key resolutions read, so none looks the name up again.</summary>
/// <param name="Name">The alphabet-name as written, for the diagnostics.</param>
/// <param name="Alphanumeric">The alphanumeric alphabet the name declares, or null.</param>
/// <param name="National">The national alphabet the name declares, or null.</param>
/// <param name="DeclarationRefused">The word names no alphabet because the ALPHABET clause that declared it failed its own
/// screens (that clause reported; a second "not declared" would be false about the source).</param>
public sealed record CollatingAlphabet(string Name, AlphabetDef? Alphanumeric, AlphabetDef? National, bool DeclarationRefused)
{
    /// <summary>The name declares an alphabet of either class.</summary>
    public bool IsAlphabetName => Declared is not null;

    /// <summary>The alphabet the name declares, the alphanumeric one first (the two classes are disjoint, so at most one is
    /// set for a name declared once).</summary>
    public AlphabetDef? Declared => Alphanumeric ?? National;
}
