// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The pair-mode identity of two activation descriptions, ISO §2023:9.3.8.2.3, the prototype signature identity:
/// <see cref="SignatureDifference"/>. Unlike the activation relations
/// (<see cref="ActivationMatch"/>, <see cref="ArgumentConformance"/>, <see cref="ReturningConformance"/>), whose two sides
/// are an argument and a formal, it is symmetric. The description identities it shares with them (the object-reference
/// identity, the elementary clause identity, the §2023:8.5.1.12 walk) are <see cref="ActivationClauses"/>'s, one copy each.
/// </summary>
public static class ActivationSignature
{
    /// <summary>The pair-mode identity of two descriptions: do
    /// <paramref name="first"/> and <paramref name="second"/> describe one parameter or returning item the same, as ISO
    /// §2023:9.3.8.2.3 asks of two interfaces' corresponding items? Rule 2 for an object reference (2 c): "described with the
    /// same object-class-name, and the presence or absence of the FACTORY and ONLY phrases is the same in both
    /// interfaces"); rule 3 for any other formal parameter, rule 6 for a returning item: "the same ALIGNED, ANY LENGTH,
    /// BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses", exceptions a) / b) and the LOCALE
    /// sentence carried by <see cref="ActivationDescription.Clauses"/> and <see cref="ActivationDescription.LocaleExternal"/>;
    /// rule 7: "If either of the corresponding formal parameters or returning items in interface-1 or interface-2 is a
    /// strongly-typed group item, both are of the same type". Its askers are:§2023:11.7.3 SR9 (an override, through
    /// §2023:9.3.8.2.3), §2023:9.3.11 (IMPLEMENTS), interface-to-interface conformance, §2023:8.4.3.9.3 SR7 ("The data description of the
    /// item specified in the RETURNING phrase of the get property method shall be the same as the data description of the
    /// item specified as the USING parameter of the set property method") and the identity conversion of a
    /// variable-length MOVE's corresponding elementary tables. Unlike the activation relations, whose two sides are an
    /// argument and a formal, it is symmetric;<paramref name="firstRole"/> and <paramref name="secondRole"/> only name the
    /// sides in its reason. Null when the two are the same description.
    /// <list type="bullet">
    /// <item>A bit / national group is "treated as though it were an elementary data item … described with PICTURE 1(m)"
    /// / "N(m)" (§2023:13.18.29.4 GR1b / GR2 b)), so it is the same description as the elementary item of that picture and
    /// usage, and its <see cref="ActivationDescription.Clauses"/> carry that picture (<c>ItemDescriptions.Of</c>).</item>
    /// <item>An alphanumeric group carries none of rule 3's clauses, and an elementary item carries its PICTURE clause, so
    /// a group is never the same description as an elementary item, whatever their lengths; two groups are the same
    /// description at the same length. The conformance between
    /// two interfaces states otherwise ("An alphanumeric group item that is not strongly typed is, for the purpose of
    /// conformance checking, considered to be equivalent to an elementary alphanumeric data item of the same length",
    /// §2023:9.3.8.2.3), so its askers describe such a group as that elementary item before they ask this relation
    /// (the compiler's <c>ItemDescriptions.OfInterfaceConformance</c>).</item>
    /// <item>A variable-length group's matching information is part of the method resolution signature (§2023:9.3.5.3 GR7:
    /// "If the parameter is a variable-length group, sufficient information to determine if this group would match the
    /// group is specified in the invoke statement"), so it is never the same description as a fixed-length group, and two
    /// are the same when compatible (§2023:8.5.1.12), with every variable-length item opposite a variable-length item, at the same
    /// collapsed length. The conformance between two interfaces asks no length (<see cref="InterfaceDifference"/>).</item>
    /// <item>A restricted class pointer's USAGE clause carries its TO phrase, which rules 3 and 6 ("the same … USAGE
    /// clauses") compare by the prototype or type it names (<see cref="ActivationDescription.Clauses"/>): the reading the
    /// group-member arm (rule 7, §2023:8.5.3.1) and the activation rules take (docs/conformance D-RP1), so an override
    /// <c>USING TO Q2</c> over a base <c>USING TO Q1</c> is refused whatever the two prototypes' signatures.
    /// The signature graph asks the same of a prototype's formal: §2023:13.7.3 SR2 and §2023:10.6.2 SR2 compare two
    /// prototypes' formals through this relation, and a pointer formal's description is its USAGE clause.
    /// What a pointer may contain (<see cref="ActivationDescription.ContentRestriction"/>) is the SET relation's question
    /// (<see cref="ActivationClauses.MaySet"/>), never this one's.</item>
    /// </list></summary>
    /// <param name="first">The description in one interface.</param>
    /// <param name="second">The description of the corresponding item in the other; the relation is symmetric.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites.</param>
    /// <param name="firstRole">How the reason names the first item.</param>
    /// <param name="secondRole">How the reason names the second item.</param>
    /// <param name="everyClause">Whether every clause of the two descriptions is compared, and not only the ones the rule
    /// lists.</param>
    public static string? SignatureDifference(ActivationDescription first, ActivationDescription second,
        ConformanceClauses clauses, string firstRole = "item", string secondRole = "corresponding item", bool everyClause = false)
    {
        string Both() => $"the {firstRole} ({first}) and the {secondRole} ({second})";
        if (first.Shape is ActivationShape.ObjectReference || second.Shape is ActivationShape.ObjectReference)
        {
            if (first.Shape is not ActivationShape.ObjectReference || second.Shape is not ActivationShape.ObjectReference)
                return $"{Both()} are not both object references (ISO {clauses.InterfaceConformance} rules 2 / 3)";
            // A parameter-name of the skeleton bound as itself opposite another name, agreeing on every other axis: the
            // two are the same description in an expansion whose actual is that name, and in no other, each
            // expansion's question (§2023:9.3.8.2.4), so the skeleton admits it.
            if (TurnsOnParameterName(first, second)) return null;
            return first.ObjectNameIsParameter == second.ObjectNameIsParameter
                   && ActivationClauses.SameObjectReferenceDescription(first, second)
                ? null
                : $"{Both()} are not described with the same object-reference phrases — the same kind, the same "
                  + "class-name or interface-name, and the same FACTORY and ONLY phrases (ISO " + clauses.InterfaceConformance + " rule 2)";
        }
        // Both strongly typed: a weakly-typed group's description carries its type identity too, and below COBOL-2023 it can
        // equal a strong one's (§2002:8.5.3 p6), but a strong and a weak group are never the same description.
        if (first.Shape is ActivationShape.StrongGroup || second.Shape is ActivationShape.StrongGroup)
            return first.Shape == second.Shape && first.StrongType is not null
                   && TypeIdentityText.Same(first.StrongType, second.StrongType, clauses)
                ? null
                : $"{Both()} are not of the same type — a strongly-typed group item is the same description only as a "
                  + $"strongly-typed group item of an equivalent type declaration (ISO {clauses.InterfaceStrongTypeRule}; "
                  + $"{clauses.TypeEquivalence})";
        if (first.Shape is ActivationShape.VariableLengthGroup || second.Shape is ActivationShape.VariableLengthGroup)
        {
            if (first.Shape is not ActivationShape.VariableLengthGroup || second.Shape is not ActivationShape.VariableLengthGroup)
                return $"{Both()}: one is a variable-length group and the other is not, and a variable-length group's "
                    + $"matching information is part of the method resolution signature (ISO {clauses.VariableLengthSignature})";
            if (VariableLengthDifference(first, second, clauses, firstRole, secondRole) is { } vlWhy) return vlWhy;
            int firstLength = ActivationClauses.AtomsOf(first).Sum(a => a.Chars),
                secondLength = ActivationClauses.AtomsOf(second).Sum(a => a.Chars);
            return firstLength == secondLength ? null
                : $"{Both()} are of different lengths ({firstLength} and {secondLength} character positions, as their "
                  + "group layouts count them)";
        }
        if (first.Shape is ActivationShape.AlphanumericGroup || second.Shape is ActivationShape.AlphanumericGroup)
            return first.Shape is ActivationShape.AlphanumericGroup && second.Shape is ActivationShape.AlphanumericGroup
                ? first.Positions == second.Positions ? null
                    : $"{Both()} are groups of different lengths"
                : $"{Both()}: a group carries none of the {clauses.InterfaceClauses} "
                  + "clauses an elementary item is described with, so the two are not described "
                  + $"the same (ISO {clauses.InterfaceConformance} rules 3 / 6)";
        // Rules 3 / 6 ask "the same ... USAGE clauses", and a class pointer's USAGE clause carries its TO phrase, compared
        // by what it names (Clauses) as the activation rules' clause identity compares it (§2023:9.3.6 3) e, §2023:14.8.3.3),
        // for every asker, the prototype signature graph included.
        return first.AnyLength == second.AnyLength && ActivationClauses.SameElementaryClauses(first, second, clauses)
               && (!everyClause || first.Aligned == second.Aligned)
            ? null
            : $"{Both()} are not described with the same {Listed(first, second, clauses, everyClause)} "
              + $"clauses (ISO {clauses.InterfaceConformance} rules 3 / 6)"
              + ActivationClauses.ClauseDifference(first, second, clauses, firstRole, secondRole, everyClause);
    }

    /// <summary>Do two interfaces' corresponding items conform (ISO §2023:9.3.8.2.3 rules 2, 3, 6 and 7 and its two closing paragraphs;
    /// §2014:9.3.8.1.2, §2002:9.3.7.1.2)? <see cref="SignatureDifference"/>, but for two variable-length groups, whose own paragraph
    /// states the whole rule: "Variable-length groups conform if they are compatible groups, and all variable-length data items
    /// correspond to variable-length data items". It asks no length, where the paragraph before it asks an alphanumeric group "of
    /// the same length", and §2023:8.5.1.12.2 defines compatibility for "groups of unequal lengths", so two groups whose fixed
    /// material after the last variable-length item differs in length conform; the parameter rules ask the same of an argument
    /// (§2023:14.8.2.2: "shall be compatible"). The descriptions are the compiler's <c>OfInterfaceConformance</c>. Null when the two
    /// conform.</summary>
    /// <param name="first">The description in one interface.</param>
    /// <param name="second">The description of the corresponding item in the other; the relation is symmetric.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites.</param>
    /// <param name="firstRole">How the reason names the first item.</param>
    /// <param name="secondRole">How the reason names the second item.</param>
    public static string? InterfaceDifference(ActivationDescription first, ActivationDescription second,
        ConformanceClauses clauses, string firstRole = "item", string secondRole = "corresponding item") =>
        first.Shape is ActivationShape.VariableLengthGroup && second.Shape is ActivationShape.VariableLengthGroup
            ? VariableLengthDifference(first, second, clauses, firstRole, secondRole)
            : SignatureDifference(first, second, clauses, firstRole, secondRole);

    /// <summary>The variable-length groups' sentence of §2023:9.3.8.2.3 over two such groups: compatible, and every variable-length item
    /// opposite a variable-length item (<see cref="GroupCompatibility.UnpairedTable"/>). Null when it holds.</summary>
    private static string? VariableLengthDifference(ActivationDescription first, ActivationDescription second,
        ConformanceClauses clauses, string firstRole, string secondRole) =>
        ActivationClauses.VariableLengthViolation(first, second, firstRole, secondRole, clauses)
        ?? (GroupCompatibility.UnpairedTable(ActivationClauses.AtomsOf(first), ActivationClauses.AtomsOf(second)) is { } table
            ? $"the dynamic-capacity table at relative byte position {table.Position} of the {(table.OnFirst ? firstRole : secondRole)} "
              + $"({(table.OnFirst ? first : second)}) corresponds to no variable-length data item of the "
              + $"{(table.OnFirst ? secondRole : firstRole)} ({(table.OnFirst ? second : first)}), and all variable-length data items "
              + $"shall correspond to variable-length data items (ISO {clauses.VariableLengthConformance})"
            : null);

    /// <summary>The clauses the relation compared: the edition's list, and ALIGNED before it when one description has the clause and
    /// the list lacks it (<paramref name="everyClause"/>: an asker of "the same data description", whose rule lists none).</summary>
    private static string Listed(ActivationDescription first, ActivationDescription second, ConformanceClauses clauses, bool everyClause) =>
        (everyClause && first.Aligned != second.Aligned && !clauses.ComparesStrongAndAligned ? "ALIGNED, " : "") + clauses.InterfaceClauses;

    /// <summary>True when the identity of two object-reference descriptions differs between the expansions of the
    /// skeleton being bound as itself (ISO §2023:9.3.8.2.4): one names a parameter-name, the two do not name one
    /// parameter-name, and they agree on the kind and the FACTORY and ONLY phrases, so an actual that is the other's
    /// class or interface makes them the same description and another does not.</summary>
    private static bool TurnsOnParameterName(ActivationDescription a, ActivationDescription b) =>
        (a.ObjectNameIsParameter || b.ObjectNameIsParameter)
        && !(a.ObjectNameIsParameter && b.ObjectNameIsParameter && CobolNames.Same(a.ObjectName, b.ObjectName))
        && a.ObjectKind == b.ObjectKind && a.Factory == b.Factory && a.Only == b.Only;
}
