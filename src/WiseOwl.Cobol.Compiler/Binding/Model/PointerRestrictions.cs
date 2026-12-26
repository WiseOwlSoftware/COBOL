// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The two restrictions of a restricted program- or function-pointer as text: the TO phrase of its USAGE clause, by the prototype it
/// names, and what it may contain.</summary>
internal static class PointerRestrictions
{
    /// <summary>⛔ WHAT A RESTRICTED PROGRAM- OR FUNCTION-POINTER ITEM MAY CONTAIN — the one reader of
    /// <see cref="DataItem.PointerRestrictionIdentity"/>: the identity of its prototype's signature
    /// (<see cref="PrototypeSignatures.Identity(RestrictedPrototype)"/>, stamped by <see cref="PrototypeSignatures.StampContentRestrictions"/>), so two pointers
    /// restricted to differently named prototypes of ONE signature have equal identities (ISO §2023:13.18.60.4 GR25 / GR26: the
    /// pointer "shall contain only the predefined address NULL or the address of a program with the same signature"). A
    /// pointer no stamp reached names a prototype its unit's tables do not hold — refused where it was declared — and its
    /// identity is its TO phrase (<see cref="NamedRestriction(DataItem)"/>), which no signature identity
    /// (<see cref="PrototypeSignatures.CanonicalPrefix"/>) can equal. Null for an unrestricted pointer and for any other item. ⛔ It answers the
    /// SET relation's question only — §2023:14.9.39.3 SR20 / SR22, through <c>ActivationDescription.ContentRestriction</c>, and
    /// the rules that send to it. It is NOT the pointer's type, not its USAGE clause and not its description in a signature:
    /// §2023:14.8.2.3.2's "of the same type", §2023:9.3.6 3 e), §2023:14.8.3.3, the pair-mode checks of §2023:9.3.8.2.3, §2023:8.5.3.1's
    /// type-declaration equivalence and the signature graph itself (<see cref="PrototypeSignatures.Same"/>, §2023:13.7.3 SR2) compare the TO phrase by
    /// the prototype it names (<see cref="NamedRestriction(DataItem)"/>).</summary>
    public static string? SignatureRestriction(DataItem pointer) =>
        pointer.PointerRestrictionIdentity ?? NamedRestriction(pointer);

    /// <summary>⛔ THE TO PHRASE OF A RESTRICTED PROGRAM- OR FUNCTION-POINTER'S USAGE CLAUSE, AS AN IDENTITY:
    /// <c>TO</c> and the folded externalized name of the prototype it names — the written name for one the unit's
    /// tables do not hold. ISO §2023:9.3.6 match rule 3 e), §2023:14.8.2.3.2 rule 2 and §2023:14.8.3.3 ask "the same ... USAGE clauses",
    /// and §2023:8.5.3.1's equivalence the same of two type declarations' items: the standard lists the clause texts that match
    /// on meaning (currency strings, DECIMAL-POINT IS COMMA, the LOCALE phrase) and none for the TO phrase, so
    /// <c>TO P1</c> and <c>TO P2</c> are two USAGE clauses whatever the two prototypes' signatures, and a prototype whose
    /// details come from the external repository (§2023:12.3.8.4 GR10c) is a name as a group one is (docs/CONFORMANCE.md D-RP1). Null for an
    /// unrestricted pointer and for any other item. The phrase as the entry spells it is the description's reader text
    /// (<c>ItemDescriptions.ElementaryClauses</c>).</summary>
    public static string? NamedRestriction(DataItem pointer) =>
        pointer.Pic is { RestrictedPrototypeName: { } name } ? NamedRestriction(pointer.RestrictedPrototype?.ExternalizedName ?? name) : null;

    /// <summary><see cref="NamedRestriction(DataItem)"/> for a prototype named <paramref name="externalizedName"/>.</summary>
    public static string NamedRestriction(string externalizedName) => "TO " + CobolNames.Fold(externalizedName);
}
