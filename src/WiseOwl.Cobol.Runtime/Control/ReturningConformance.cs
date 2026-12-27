// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// ISO §2023:14.8.3's conformance of a pair of RETURNING items, over two activation descriptions, the one copy
/// (<see cref="PairViolation"/>) every lane asks, each after its own ANY LENGTH rule: a universal INVOKE's bound method
/// (<see cref="ReturningViolation"/>, §2023:14.9.23.4 GR7c, a violation being EC-OO-UNIVERSAL, with
/// <see cref="ActiveClassReturningViolation"/> for an ACTIVE-CLASS returning item) and a CALL whose activated program is
/// located by name at run time, or whose formals the bind-time lane knows (<see cref="CallReturningViolation"/>). The SET and MOVE validities it shares with the match (<see cref="ActivationMatch.ReturningMatches"/>) and the
/// argument conformance (<see cref="ArgumentConformance"/>) are <see cref="ActivationClauses"/>'s.
/// </summary>
[GeneratedCodeCallable]
public static class ReturningConformance
{
    /// <summary>ISO §2023:14.8.3 for the RETURNING items of a CALL whose activated program is located by name at run time: <paramref name="sending"/> is the activated program's returning item, <paramref name="receiving"/>
    /// the activating element's. §2023:14.8.3 does not split on the program-specifier as §2023:14.8.2 does, so every lane asks the
    /// one rule, <see cref="PairViolation"/>, with §2023:14.8.3.3 "Additionally" 4) and 5) for ANY LENGTH. Null when
    /// the pair conforms, else the reason.</summary>
    /// <param name="receiving">The returning item of the activating element.</param>
    /// <param name="sending">The returning item of the activated element.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites; null for those of the running element's
    /// edition.</param>
    public static string? CallReturningViolation(ActivationDescription receiving, ActivationDescription sending,
        ConformanceClauses? clauses = null)
    {
        var c = clauses ?? ConformanceClauses.InForce;
        // §2023:14.8.3.3's "Additionally" 4) / 5) are rules of an elementary pair; opposite a group, §2023:14.8.3.2 governs, where
        // an ANY LENGTH sending item is as long as its receiver by §2023:13.18.2.4 GR1b (PairViolation).
        bool elementary = ActivationClauses.IsElementaryData(receiving) && ActivationClauses.IsElementaryData(sending);
        // 4) "If the receiving operand is described with the ANY LENGTH clause, the sending operand shall also be
        // described with the ANY LENGTH clause."
        if (elementary && receiving.AnyLength && !sending.AnyLength)
            return $"the receiving item ({receiving}) is described with the ANY LENGTH clause and the returning item "
                + $"({sending}) is not (ISO {c.ReturningElementary} \"Additionally\" 4))";
        // 5) "If the sending operand is described with the ANY LENGTH clause, the length of the sending operand is
        // considered to match the length of the receiving operand", the LENGTH and nothing else: the receiving item is
        // compared as if it were described with ANY LENGTH, every other clause still compared (the
        // sibling of §2023:14.8.2.3.2 "Additionally" d)). The sending item stands where the relaxed formal stands there.
        if (elementary && sending.AnyLength && !receiving.AnyLength)
            return string.Equals(receiving.Category, sending.Category, StringComparison.Ordinal)
                   && ActivationClauses.SameClausesAtFormalLength(receiving, sending, c)
                ? null
                : $"the returning item ({sending}) and the receiving item ({receiving}) are not described with the same "
                  + $"clauses (ISO {c.ReturningElementary}, \"Additionally\" 5))"
                  + ActivationClauses.ClauseDifference(receiving, sending, c, "receiving item", "returning item");
        return PairViolation(receiving, sending, c);
    }

    /// <summary>ISO §2023:14.8.3 for the returning item of a method §2023:9.3.6 has bound (§2023:14.9.23.4 GR7c):
    /// <paramref name="sending"/> is the method's returning item, <paramref name="receiving"/> the invocation's. Null when
    /// the pair conforms, else the reason.</summary>
    /// <param name="receiving">The returning item of the activating element.</param>
    /// <param name="sending">The returning item of the activated element.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites; null for those of the running element's
    /// edition.</param>
    [GeneratedCodeCallable]
    public static string? ReturningViolation(ActivationDescription receiving, ActivationDescription sending,
        ConformanceClauses? clauses = null)
    {
        var c = clauses ?? ConformanceClauses.InForce;
        if (sending.AnyLength)
            return "the returning item is described with the ANY LENGTH clause, which a method invoked through a "
                + $"universal object reference shall not have (ISO {c.UniversalInvoke})";
        return PairViolation(receiving, sending, c);
    }

    /// <summary>ISO §2023:14.8.3.3 rule 2: the conformance of an ACTIVE-CLASS returning item, which depends on how the method
    /// was invoked, for a method invoked through a UNIVERSAL object reference. Rule 2 b) describes the
    /// sending operand of the SET it compares by the invocation: 1. an object-class-name, 2. SELF or SUPER, 3. a reference
    /// described with an interface-name, 4. "any other object reference" - "the sending operand has the same description as
    /// that object reference". A universal INVOKE is rule 2 b) 4. with a universal invoking reference, so the sending
    /// operand is a UNIVERSAL object reference, whatever class the object turns out to be (the class of the object is a
    /// run-time fact the rule never asks; the compile-time lane's <c>OoConformance.ReturningSender</c> is the same rule over
    /// the bound description). Its SET into the invocation's returning item is valid only when that item is itself
    /// universal (§2023:14.9.39.3 SR8): SR10, SR12 and SR14 each close their list of senders (an interface-name, an
    /// object-class-name, ACTIVE-CLASS, SELF, NULL) without a universal reference, so a receiving item described with an
    /// interface-name, an object-class-name or ACTIVE-CLASS does not conform, through the one table both phases ask
    /// (<see cref="ObjectReferenceSet.Refusal"/>).
    /// <para>This is the activator's check of §2023:14.9.23.4 GR7c) ("the rules for conformance specified in … 14.8.3 …
    /// apply"), asked only when the returning item is ACTIVE-CLASS; every other returning item is
    /// <see cref="ReturningViolation"/>. It is a separate relation because its violation, unlike that one's, does not stop
    /// the invocation from proceeding into typed code when no checking is enabled: the delivered object is still narrowed
    /// to the receiving item's class (<see cref="CobolObject.NarrowUniversal{T}"/>), the floor that never lets a
    /// non-conforming object into a typed field. Null when the item is not ACTIVE-CLASS, the receiving item is not an
    /// object reference (<see cref="ReturningViolation"/> reports that pair), or the pair conforms.</para></summary>
    /// <param name="receiving">The returning item of the invocation.</param>
    /// <param name="sending">The returning item of the method.</param>
    public static string? ActiveClassReturningViolation(ActivationDescription receiving, ActivationDescription sending)
    {
        if (sending is not { Shape: ActivationShape.ObjectReference, ObjectKind: ObjectReferenceKind.ActiveClass }
            || receiving.Shape is not ActivationShape.ObjectReference) return null;
        return ObjectReferenceSet.Refusal(UniversalInvokedSender, ActivationClauses.ObjectOperand(receiving),
                ObjectReferenceSet.Rules2023) is { } why
            ? $"the returning item ({sending}) is described ACTIVE-CLASS and the method is invoked through a UNIVERSAL "
              + "object reference, so the sending operand is a universal object reference (ISO §2023:14.8.3.3 GR2b.4), "
              + $"which is not a valid sending operand of a SET into the receiving item ({receiving}): {why}"
            : null;
    }

    /// <summary>§2023:14.8.3.3 rule 2 b) 4. through a universal invoking reference: "the same description as that object
    /// reference", universal, which names no class, interface or phrase.</summary>
    private static readonly ObjectReferenceOperand UniversalInvokedSender =
        new(ObjectReferenceKind.Universal, null, false, false, null, null);

    /// <summary>ISO §2023:14.8.3's conformance of a pair of returning items, the one copy a universal INVOKE's bound method
    /// (<see cref="ReturningViolation"/>) and a CALL (<see cref="CallReturningViolation"/>) both ask; each lane asks its
    /// own ANY LENGTH rule first. Null when the pair conforms, else the reason.</summary>
    private static string? PairViolation(ActivationDescription receiving, ActivationDescription sending,
        ConformanceClauses c)
    {
        // §2023:14.8.3.3: "If either of the operands is an object reference, the corresponding item shall be an object
        // reference", and rule 1: a returning item "not described with an ACTIVE-CLASS phrase" conforms as "if a SET
        // statement were performed in the activated runtime element with the returning item in the activated element as
        // the sending operand and the corresponding returning item in the activating element as the receiving operand",
        // the §2023:14.9.39.3 table over the two descriptions. Rule 2's ACTIVE-CLASS sender is described
        // by how the method was invoked (2 b) 1., 4.), which this pair does not carry: a universal INVOKE is rule 2 b) 4.
        // and asks ActiveClassReturningViolation, so an ACTIVE-CLASS item conforms here.
        if (receiving.Shape is ActivationShape.ObjectReference || sending.Shape is ActivationShape.ObjectReference)
        {
            if (receiving.Shape is not ActivationShape.ObjectReference || sending.Shape is not ActivationShape.ObjectReference)
                return $"the returning item ({sending}) and the receiving item ({receiving}) are not both object references "
                    + $"(ISO {c.ReturningElementary})";
            if (sending.ObjectKind is ObjectReferenceKind.ActiveClass) return null;
            return ObjectReferenceSet.Refusal(ActivationClauses.ObjectOperand(sending), ActivationClauses.ObjectOperand(receiving),
                    c.SetRules) is { } why
                ? $"the returning item ({sending}) is not a valid sending operand of a SET into the receiving item "
                  + $"({receiving}): {why} (ISO {c.ReturningElementary} rule 1)"
                : null;
        }
        if (receiving.Shape is ActivationShape.StrongGroup || sending.Shape is ActivationShape.StrongGroup)
            return receiving.StrongType is not null
                   && TypeIdentityText.Same(receiving.StrongType, sending.StrongType, c)
                ? null
                : $"the returning items ({sending} / {receiving}) are not of the same type (ISO {c.ReturningGroups}; {c.TypeEquivalence})";
        if (receiving.Shape is ActivationShape.VariableLengthGroup || sending.Shape is ActivationShape.VariableLengthGroup)
            return ActivationClauses.VariableLengthViolation(receiving, sending, "receiving item", "returning item", c);
        // §2023:14.8.3.2: an alphanumeric group opposite "an alphanumeric group item or an elementary item of category
        // alphanumeric", and "the receiving operand shall be of the same length as the sending operand", which an ANY
        // LENGTH sending item is by construction: §2023:13.18.2.4 GR1b gives it "n repetitions of the picture symbol …,
        // where n is the length of the corresponding argument or returning item of the activating runtime element".
        if (receiving.Shape is ActivationShape.AlphanumericGroup || sending.Shape is ActivationShape.AlphanumericGroup)
        {
            bool alphanumeric = ActivationClauses.IsAlphanumericGroupPartner(receiving) && ActivationClauses.IsAlphanumericGroupPartner(sending);
            return alphanumeric && (sending.AnyLength || ActivationClauses.HasLength(receiving, sending.Positions))
                ? null
                : $"the returning item ({sending}) and the receiving item ({receiving}) are not two alphanumeric items "
                  + "of the same length" + (alphanumeric ? ActivationClauses.LengthDifference(receiving, sending, "receiving item", "returning item") : "")
                  + $" (ISO {c.ReturningGroups})";
        }
        // §2023:14.8.3.3 "Additionally" 2) / 3): a bit / national group matches a bit / national item of its positions.
        if (receiving.Shape is ActivationShape.AsIfElementaryGroup || sending.Shape is ActivationShape.AsIfElementaryGroup)
            return ActivationClauses.AsIfElementaryPartners(receiving, sending) ? null
                : $"the returning item ({sending}) and the receiving item ({receiving}) do not match (ISO {c.ReturningElementary} "
                  + "\"Additionally\" 2) / 3))" + ActivationClauses.LengthDifference(receiving, sending, "receiving item", "returning item");
        // §2023:14.8.3.3: "the receiving operand shall have the same ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED,
        // PICTURE, SIGN, and USAGE clauses". A class pointer's USAGE clause carries its TO phrase, compared by the
        // prototype or type it names (ActivationDescription.Clauses): the standard lists the clause texts that match on
        // meaning (currency strings, DECIMAL-POINT IS COMMA, LOCALE) and the TO phrase is not among them, so two
        // prototypes of one signature, or of a signature only the run unit knows (§2023:12.3.8.4 GR10c), are two USAGE
        // clauses. The signature relation is SET's (ActivationClauses.MaySet), which §2023:14.8.3.3 does not send this pair
        // to.
        return ActivationClauses.SameElementaryClauses(receiving, sending, c)
            ? null
            : $"the returning item ({sending}) and the receiving item ({receiving}) are not described with the same "
              + $"clauses (ISO {c.ReturningElementary})" + ActivationClauses.ClauseDifference(receiving, sending, c, "receiving item", "returning item");
    }
}
