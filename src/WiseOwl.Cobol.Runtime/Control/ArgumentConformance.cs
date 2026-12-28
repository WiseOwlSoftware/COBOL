// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// ISO §2023:14.8.2's conformance of an argument to its formal parameter, over a pair of activation descriptions, the
/// one copy every lane asks:
/// <list type="bullet">
/// <item>a method §2023:9.3.6 has bound (<see cref="ActivationMatch"/>), asked at run time of a universal INVOKE by
/// §2023:14.9.23.4 GR7c ("the rules for conformance specified in 14.8.2, Parameters and 14.8.3, Returning items apply"), a
/// violation being EC-OO-UNIVERSAL, and at compile time of a typed one: <see cref="ParameterViolation"/>,
/// with <see cref="ActiveClassFormalViolation"/> for an ACTIVE-CLASS formal;</item>
/// <item>a CALL whose activated program is located by name at run time, through
/// <see cref="BoundaryItem"/> at <c>ProgramTable.CallProgram</c>, and every bind-time lane whose formals are known
/// (<c>ParameterConformance</c>): <see cref="CallArgumentViolation"/>.</item>
/// </list>
/// The §2023:14.8.2.2 group rules and the §2023:14.8.2.3.2 object-reference identity are one copy each, shared by both
/// lanes; the returning half is <see cref="ReturningConformance"/>, and the identities and statement validities the
/// relations share are <see cref="ActivationClauses"/>'s.
/// </summary>
[GeneratedCodeCallable]
public static class ArgumentConformance
{
    /// <summary>ISO §2023:14.8.2 for a BY REFERENCE parameter of a method §2023:9.3.6 has bound: asked at run time of a method
    /// bound through a universal receiver (§2023:14.9.23.4 GR7c) and at compile time of a typed one (§2023:14.9.23.3 SR5c,
    /// §2023:14.8.1), one relation read at two times. Null when the pair conforms, else the reason. The
    /// elementary and object-reference identities of §2023:14.8.2.3.2 rules 1-3 are what match rule 3 d)/e) already
    /// proved (rule 4, an ACTIVE-CLASS formal, depends on the invocation and is <see cref="ActiveClassFormalViolation"/>'s);
    /// what remains is the group rules of §2023:14.8.2.2 and the class-pointer paragraph's "of the same type", which 3 e)'s
    /// clause identity does not prove: two pointers restricted alike under two type-names have the same USAGE clause
    /// (<see cref="RestrictedPointerTypeViolation"/>). GR7 c)'s own ANY LENGTH ban is not a relation of a pair:
    /// it bans the bound method's description whatever its arguments (an OMITTED one included, which §2023:9.3.6 3) b) exempts
    /// from further checking), and only for a universal receiver, so the universal switch raises it unconditionally for
    /// such a method (<c>UniversalInvocation.Binds</c>) and the typed lane, which it does not govern, never meets it.</summary>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the formal parameter it corresponds to.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites; null for those of the running
    /// element's edition.</param>
    [GeneratedCodeCallable]
    public static string? ParameterViolation(ActivationDescription argument, ActivationDescription formal,
        ConformanceClauses? clauses = null)
    {
        if (argument.Shape is ActivationShape.Omitted) return null;
        var c = clauses ?? ConformanceClauses.InForce;
        // The match already required the same type-name of a strongly-typed group (§2023:8.5.2.1: it is the class and
        // category) and the same class of every other pair, so what §2023:14.8.2.2 still asks is the type's §2023:8.5.3.1
        // equivalence, the §2023:8.5.1.12 compatibility and rule 1's sizes, the one group arm the CALL lane asks too.
        if (ReferenceGroupViolation(argument, formal, c) is { } groupWhy) return groupWhy;
        // §2023:14.8.2.3.2's class-pointer paragraph: the match proved the category and the USAGE clause, not the type.
        if (IsPointerClass(argument) && IsPointerClass(formal)
            && RestrictedPointerTypeViolation(argument, formal, c) is { } pointerWhy) return pointerWhy;
        // §2023:14.8.2.3.2 "Additionally" b) / c): a bit / national group matches the same number of positions.
        return formal.Shape is ActivationShape.AsIfElementaryGroup && !ActivationClauses.SameLength(argument, formal)
            ? $"the formal parameter ({formal}) and the argument ({argument}) have different numbers of positions "
              + $"(ISO {c.ByReference} \"Additionally\" b) / c))"
            : null;
    }

    /// <summary>ISO §2023:14.8.2.2 for a parameter passed by reference, the one copy both lanes ask (a universal INVOKE's
    /// bound method, <see cref="ParameterViolation"/>, and a CALL, <see cref="CallArgumentViolation"/>): "If either the
    /// formal parameter or the corresponding argument is a strongly-typed group item, both shall be of the same type"
    /// (§2023:8.5.3.1's equivalence, <see cref="ActivationDescription.StrongType"/>); "If either … is a variable length group,
    /// … shall be compatible, as described in 8.5.1.12"; and rule 1 for an alphanumeric group: "that argument or the
    /// formal parameter … shall be an alphanumeric group item or an elementary item of category alphanumeric, and the
    /// formal parameter shall be described with the same number or a smaller number of bytes as the corresponding
    /// argument". Null when neither side is such a group, or when the pair conforms.</summary>
    private static string? ReferenceGroupViolation(ActivationDescription argument, ActivationDescription formal,
        ConformanceClauses c)
    {
        if (formal.Shape is ActivationShape.StrongGroup || argument.Shape is ActivationShape.StrongGroup)
            return StrongTypeViolation(argument, formal, c);
        if (formal.Shape is ActivationShape.VariableLengthGroup || argument.Shape is ActivationShape.VariableLengthGroup)
        {
            // Compatibility is the whole rule for two variable-length groups (§2023:3.11: a variable-length group is no
            // "alphanumeric group item"). Opposite a FIXED alphanumeric group, rule 1 binds that side too, measured in
            // the lengths §2023:8.5.1.12.3 gives the pair ("the dynamic-capacity table is considered to be the same length
            // as the corresponding table"): the tally the one walk keeps.
            var widths = new GroupCharTally();
            if (ActivationClauses.VariableLengthViolation(argument, formal, "argument", "formal parameter", c, widths) is { } vlWhy)
                return vlWhy;
            return (formal.Shape is ActivationShape.AlphanumericGroup || argument.Shape is ActivationShape.AlphanumericGroup)
                   && widths.Second > widths.First
                ? $"the formal parameter ({widths.Second} character positions, as {c.VariableLengthMatching} measures the pair) is "
                  + $"larger than the argument ({widths.First}) (ISO {c.GroupItems} rule 1)"
                : null;
        }
        if (formal.Shape is not ActivationShape.AlphanumericGroup && argument.Shape is not ActivationShape.AlphanumericGroup)
            return null;
        if (!ActivationClauses.IsAlphanumericGroupPartner(formal) || !ActivationClauses.IsAlphanumericGroupPartner(argument))
            return $"the formal parameter ({formal}) and the argument ({argument}): opposite an alphanumeric group the other "
                + $"item shall be an alphanumeric group item or an elementary item of category alphanumeric (ISO {c.GroupItems} rule 1)";
        // The size of an item whose length is a run-time value is the most it can have, as "the maximum length is used" for an occurs-depending group, on either
        // side; an ANY LENGTH formal is as long as its argument (§2023:13.18.2.4 GR1). At run time an argument states the length it then has.
        return formal.AnyLength || formal.Positions <= argument.Positions ? null
            : $"the formal parameter ({Size(formal)} character positions) is larger than the argument "
              + $"({Size(argument)}) (ISO {c.GroupItems} rule 1)";

        static string Size(ActivationDescription d) => (d.PositionsAreMaximum ? "at most " : "") + d.Positions.ToString(System.Globalization.CultureInfo.InvariantCulture);
    }

    /// <summary>§2023:14.8.2.2's strongly-typed sentence, which carries no passing-mode qualification, it follows rules 1 (BY
    /// REFERENCE) and 2 (BY CONTENT) and governs both: "If either the formal parameter or the corresponding argument is a
    /// strongly-typed group item, both shall be of the same type" (§2023:8.5.3.1's equivalence,
    /// <see cref="ActivationDescription.StrongType"/>). Null when neither side is strongly typed, or both are of one type.</summary>
    private static string? StrongTypeViolation(ActivationDescription argument, ActivationDescription formal,
        ConformanceClauses c) =>
        formal.Shape is not ActivationShape.StrongGroup && argument.Shape is not ActivationShape.StrongGroup
        || formal.StrongType is not null && TypeIdentityText.Same(formal.StrongType, argument.StrongType, c)
            ? null
            : formal.Shape is ActivationShape.StrongGroup && argument.Shape is ActivationShape.StrongGroup
                ? $"the formal parameter ({formal}) and the argument ({argument}) are not of the same type — two type "
                  + $"declarations of one type-name are the same type only when equivalent (ISO {c.GroupItems}; {c.TypeEquivalence})"
                : $"the formal parameter ({formal}) and the argument ({argument}) are not of the same type — a "
                  + $"strongly-typed group item conforms only to a group item of its type (ISO {c.GroupItems}; {c.TypeEquivalence})";

    /// <summary>ISO §2023:14.8.2 for one argument of a CALL whose activated program is located by name at run time:
    /// a dynamic Format-1 CALL, or a program-prototype whose details §2023:12.3.8.4 GR10c takes from the external
    /// repository, so no formal was known when the activating element was compiled. §2023:14.9.4.4 GR3d: "the rules for
    /// conformance specified in 14.8.2, Parameters and 14.8.3, Returning items apply. If a violation of these rules is
    /// detected, the EC-PROGRAM-ARG-MISMATCH exception condition is set to exist". Null when the pair conforms, else the
    /// reason.
    /// <para><paramref name="specifiedProgram"/> selects the elementary rule both §2023:14.8.2.3.2 and §2023:14.8.2.3.3 split on: rule
    /// 1 governs "a program for which there is no program-specifier in the REPOSITORY paragraph of the activating element
    /// and there is no NESTED phrase", and there "the formal parameter shall be of the same length as the corresponding
    /// argument", a length, which this relation does not hold (<see cref="BoundaryItem.Length"/> does, and
    /// <see cref="BoundaryItem.ArgumentViolation"/> asks it when this answers null); rule 2 governs a program "for which
    /// there is a program-specifier", where BY REFERENCE "the definition of the formal parameter and the definition of the
    /// argument shall have the same ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses"
    /// and BY CONTENT / BY VALUE a COMPUTE, a SET or a MOVE shall be valid. Every other paragraph (the object-reference
    /// and class-pointer rules, §2023:14.8.2.2's group rules, the SET paragraph of §2023:14.8.2.3.3) governs both lanes alike.</para></summary>
    /// <param name="mode">How the argument is passed: by reference, by content or by value.</param>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the formal parameter it corresponds to.</param>
    /// <param name="specifiedProgram">Whether the activating element has a program-specifier for the program.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites; null for those of the running
    /// element's edition.</param>
    public static string? CallArgumentViolation(CobolPassMode mode, ActivationDescription argument,
        ActivationDescription formal, bool specifiedProgram, ConformanceClauses? clauses = null)
    {
        if (argument.Shape is ActivationShape.Omitted) return null;
        var c = clauses ?? ConformanceClauses.InForce;
        return mode is CobolPassMode.Reference
            ? ByReferenceViolation(argument, formal, specifiedProgram, c)
            : ByContentViolation(argument, formal, specifiedProgram, c);
    }

    /// <summary>The conformance of one universal or typed argument to a method bound by name alone: COBOL-2002
    /// resolves a method by its name ("if a method with the method-name specified in the invocation is defined in the class of
    /// the object, that method is bound", §2002:9.3.5), so there is no match to ask first, and the bound method's formal
    /// parameter must satisfy §2002:14.7.1 ("Parameters") whole, "the rules for conformance specified in 14.7 ... apply. If a
    /// violation of these rules is detected, the EC-OO-UNIVERSAL exception condition is set to exist" (§2002:14.8.22.3 GR7c)
    /// for a universal reference, a compile-time refusal for a typed one (§2002:14.8.22.2 SR5c). It is the one relation of
    /// the BY REFERENCE argument of §2023:14.8.2 (<see cref="CallArgumentViolation"/> with a program-specifier, whose words
    /// §2002:14.7.1.1 and §2002:14.7.1.2.1 print), under two rules a method adds. An OMITTED argument needs an OPTIONAL
    /// formal: "If an OMITTED phrase is specified, an OPTIONAL phrase shall be specified for the corresponding formal
    /// parameter" (§2002:14.8.22.2 SR17). A BY VALUE formal never conforms to a BY REFERENCE argument, which is all a
    /// universal INVOKE passes (§2002:14.8.22.2 SR6) and all a typed one passes by reference: "If a BY CONTENT or BY
    /// REFERENCE phrase is specified for an argument, a BY REFERENCE phrase shall be specified or implied for the
    /// corresponding formal parameter" (§2002:14.8.22.2 SR5a). Null when the pair conforms, else the reason.</summary>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the formal parameter it corresponds to.</param>
    [GeneratedCodeCallable]
    public static string? NameBoundParameterViolation(ActivationDescription argument, ActivationDescription formal)
    {
        if (formal.ByValue)
            return $"the formal parameter ({formal}) is specified BY VALUE and the argument is passed by reference (ISO "
                + "§2002:14.8.22.2 SR5a)";
        if (argument.Shape is ActivationShape.Omitted)
            return formal.Optional ? null
                : $"the argument is OMITTED and the formal parameter ({formal}) is not described with the OPTIONAL "
                  + "phrase (ISO §2002:14.8.22.2 SR17)";
        return CallArgumentViolation(CobolPassMode.Reference, argument, formal, specifiedProgram: true, clauses: ConformanceClauses.Iso2002);
    }

    /// <summary>The legality of a by reference METHOD argument that §2023:9.3.6 does not match (<see cref="ActivationMatch.MatchViolation"/>
    /// answered <paramref name="noMatch"/>), asked of a typed INVOKE at compile time (§2023:14.9.23.3 SR5c). Null when the
    /// source is legal (the pair conforms and the statement raises EC-OO-METHOD when it runs) else the reason it is refused.
    /// §2023:14.8.2.1: "If both an argument and its corresponding formal parameters are elementary items, the conformance rules for
    /// elementary items apply; otherwise, the conformance rules for group items apply." The rules of two items described as elementary
    /// (§2023:14.8.2.3.2 rules 1-3, the class-pointer paragraph, rule 2's clause identity with "Additionally" a), d), e)) are
    /// the identities match rule 3 c)-e) compares, so such a pair that does not match does not conform and its refusal is the
    /// match's reason. "Additionally" b) and c) are no clause identity: a bit or national group conforms to an elementary bit or national item of the
    /// same number of positions whatever its other clauses are, a JUSTIFIED one included, so
    /// a pair with such a group is asked the elementary rules themselves. A pair with a group on either side takes §2023:14.8.2.2, whose rule 1 admits an alphanumeric group
    /// opposite an elementary alphanumeric item of no fewer bytes, a pair 3 e)'s clause identity never matches, so the
    /// group rules decide it (<see cref="ByReferenceViolation"/> under rule 2's "a method" arm). Match rules 3 a) and 3 b) restate
    /// syntax rules (§2023:14.9.23.3 SR5a: a BY REFERENCE argument needs a BY REFERENCE formal; SR18: OMITTED needs OPTIONAL), so
    /// their non-match is a refusal whatever the descriptions.</summary>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the formal parameter it corresponds to.</param>
    /// <param name="noMatch">The reason the match relation gave.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites; null for those of the running
    /// element's edition.</param>
    public static string? NonMatchingParameterViolation(ActivationDescription argument, ActivationDescription formal,
        string noMatch, ConformanceClauses? clauses = null) =>
        !formal.ByValue && argument.Shape is not ActivationShape.Omitted && (HasGroupRule(argument) || HasGroupRule(formal))
            ? ByReferenceViolation(argument, formal, specifiedProgram: true, clauses ?? ConformanceClauses.InForce)
            : noMatch;

    /// <summary>Whether §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1's length sentence governs a pair: two items treated as
    /// elementary (§2023:14.8.2.1: a bit or national group is one) neither of which is of class object or pointer, and no
    /// value without storage, whose length rule 1 cannot measure.</summary>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the formal parameter it corresponds to.</param>
    public static bool IsLengthRulePair(ActivationDescription argument, ActivationDescription formal) =>
        ActivationClauses.IsElementaryData(argument) && ActivationClauses.IsElementaryData(formal);

    /// <summary>§2023:14.8.2.3.2, Elementary items passed by reference, and §2023:14.8.2.2 SR1 through
    /// <see cref="ReferenceGroupViolation"/>.</summary>
    private static string? ByReferenceViolation(ActivationDescription argument, ActivationDescription formal,
        bool specifiedProgram, ConformanceClauses c)
    {
        // "If either the formal parameter or the corresponding argument is an object reference, the corresponding
        // argument or formal parameter shall be an object reference following these rules" (rules 1-3).
        if (formal.Shape is ActivationShape.ObjectReference || argument.Shape is ActivationShape.ObjectReference)
            return formal.Shape is ActivationShape.ObjectReference && argument.Shape is ActivationShape.ObjectReference
                   && ActivationClauses.SameObjectReferenceDescription(argument, formal)
                ? null
                : $"the formal parameter ({formal}) and the argument ({argument}) are not object references of the same "
                  + $"description (ISO {c.ByReference} rules 1-3)";
        // "If either the argument or the formal parameter is of class pointer, the corresponding formal parameter or
        // argument shall be of class pointer and the corresponding items shall be of the same category. If either is a
        // restricted pointer, both shall be restricted and of the same type" - RestrictedPointerTypeViolation.
        if (IsPointerClass(formal) || IsPointerClass(argument))
            return !IsPointerClass(formal) || !IsPointerClass(argument)
                   || !string.Equals(formal.Category, argument.Category, StringComparison.Ordinal)
                ? $"the formal parameter ({formal}) and the argument ({argument}) are not pointers of the same category "
                  + $"(ISO {c.ByReference})"
                : RestrictedPointerTypeViolation(argument, formal, c);
        if (ReferenceGroupViolation(argument, formal, c) is { } groupWhy) return groupWhy;
        if (!ActivationClauses.IsElementaryData(argument) || !ActivationClauses.IsElementaryData(formal) || !specifiedProgram)
            return null;
        // "Additionally" e): "If the argument is described with the ANY LENGTH clause, the corresponding formal parameter
        // shall be described with the ANY LENGTH clause."
        if (argument.AnyLength && !formal.AnyLength)
            return $"the argument ({argument}) is described with the ANY LENGTH clause and the formal parameter is not "
                + $"(ISO {c.ByReference} \"Additionally\" e))";
        // Rule 2. "Additionally" b) / c): a bit group matches an elementary bit item, a national group an elementary
        // national item, of the same number of positions.
        if (argument.Shape is ActivationShape.AsIfElementaryGroup || formal.Shape is ActivationShape.AsIfElementaryGroup)
            // "Additionally" d): the length of an ANY LENGTH formal "is considered to match the length of the corresponding argument".
            return ActivationClauses.AsIfElementaryPartners(argument, formal.AnyLength ? formal with { Positions = argument.Positions, PositionsAreMaximum = argument.PositionsAreMaximum } : formal) ? null
                : $"the formal parameter ({formal}) and the argument ({argument}) do not match (ISO {c.ByReference} "
                  + "\"Additionally\" b) / c))"
                  + (formal.AnyLength ? "" : ActivationClauses.LengthDifference(argument, formal, "argument", "formal parameter"));
        // "Additionally" d): an ANY LENGTH formal's "length is considered to match the length of the corresponding
        // argument", the length and nothing else, so the argument is compared as if it were described with ANY LENGTH
        // and every other clause of rule 2 (JUSTIFIED, SIGN, BLANK WHEN ZERO, USAGE, …) is still compared: the reading
        // match rule 3 e) gives the same pair (SameClausesAtFormalLength). An ANY LENGTH formal is
        // reached by a function and by a contained program the NESTED phrase activates (§2023:13.18.2.3 SR2).
        return string.Equals(argument.Category, formal.Category, StringComparison.Ordinal)
               && ActivationClauses.SameClausesAtFormalLength(argument, formal, c)
            ? null
            : $"the formal parameter ({formal}) and the argument ({argument}) are not described with the same "
              + $"{c.ByReferenceClauses} clauses (ISO {c.ByReference} rule 2"
              + (formal.AnyLength ? ", \"Additionally\" d))" : ")") + ActivationClauses.ClauseDifference(argument, formal, c);
    }

    /// <summary>§2023:14.8.2.3.3, Elementary items passed by content or by value, and §2023:14.8.2.2 SR2 for a group.</summary>
    private static string? ByContentViolation(ActivationDescription argument, ActivationDescription formal,
        bool specifiedProgram, ConformanceClauses c)
    {
        // "If the formal parameter is of class pointer or an object reference described without the ACTIVE-CLASS phrase,
        // the conformance rules shall be the same as if a SET statement were performed in the activating runtime element
        // with the argument as the sending operand and the corresponding formal parameter as the receiving operand." The
        // predefined NULL is the one value a SET sends there (MaySet's NULL arm); it is no MOVE operand.
        if (ActivationClauses.SetClass(formal) is { } setClass and not ActivationCategory.Index)
            return ActivationClauses.MaySet(setClass, formal, argument, c) ? null
                : $"the argument ({argument}) is not a valid sending operand of a SET into the formal parameter ({formal}) "
                  + $"(ISO {c.ByContent})";
        if (argument.Shape is ActivationShape.PredefinedNull)
            return "NULL is a sending operand only of a SET into a data item of class pointer or object reference, and the "
                + $"formal parameter ({formal}) is neither (ISO {c.ByContent}; {c.NullOperand})";
        // §2023:14.8.2.2's strongly-typed sentence governs BY CONTENT as it governs BY REFERENCE: a strongly-typed group argument
        // reaches only a formal of its type, whatever a MOVE of the pair would allow (MOVE's SR2 keys only the receiving
        // side, so a strongly-typed group argument into a PIC X formal would conform here).
        if (StrongTypeViolation(argument, formal, c) is { } strongWhy) return strongWhy;
        // §2023:14.8.2.2 SR2: "If the argument is passed by content, the conformance rules are the same as for a MOVE
        // statement with the argument as the sending operand and the corresponding formal parameter as the receiving
        // operand": a variable-length group included (its sentence is MOVE's SR9 too), and an arithmetic expression has
        // no character image for a group move to copy (§2023:14.9.25.4 GR4).
        if (IsGroup(formal) || IsGroup(argument))
            return argument.Shape is ActivationShape.Expression
                ? $"an arithmetic expression has no character image for the group move into the formal parameter ({formal}) "
                  + $"to copy (ISO {c.GroupItems} rule 2; {c.GroupMove})"
                : ContentMoveViolation(argument, formal, c);
        if (!specifiedProgram) return null;   // rule 1: the length sentence, BoundaryItem's
        // Rule 2 b): "If the formal parameter is an index data item, … the same as for a SET statement": identifier-2 "shall
        // reference a data item of class index" (§2023:14.9.39.3 SR2), and SR3 refuses a literal or an expression.
        if (formal.Category is ActivationCategory.Index)
            return argument.Category is ActivationCategory.Index && argument.Shape is ActivationShape.Elementary ? null
                : $"the argument ({argument}) is not a data item of class index, which a SET into an index data item "
                  + $"formal parameter requires (ISO {c.ByContent} rule 2 b); {c.SetRules} SR2 / SR3)";
        // Rule 2 a): "If the formal parameter is numeric, the conformance rules are the same as for a COMPUTE statement",
        // a numeric sending operand (§2023:8.8.1.1: an identifier of class numeric, a numeric literal, ZERO, an expression).
        if (formal.Category is ActivationCategory.Numeric && !formal.AnyLength)
            return argument.Category is ActivationCategory.Numeric || ActivationClauses.FigurativeSenderOf(argument)?.HasFlag(FigurativeSender.Zero) is true ? null
                : $"the argument ({argument}) is not a numeric sending operand of the COMPUTE into the numeric formal "
                  + $"parameter ({formal}) (ISO {c.ByContent} rule 2 a); {c.ArithmeticExpressions})";
        // Rule 2 c): an ANY LENGTH formal's "length is considered to match", length only, so rule 2 d)'s MOVE asks the
        // category pair. Rule 2 d): "Otherwise, the conformance rules are the same as for a MOVE statement".
        return ContentMoveViolation(argument, formal, c);
    }

    /// <summary>The MOVE question of §2023:14.8.2.2 SR2 / §2023:14.8.2.3.3 rule 2 d) with the argument as the sending operand:
    /// <see cref="ActivationClauses.MoveViolation"/> for an argument with storage or a value of a known category, and for a
    /// figurative constant or an ALL literal, whose category the receiving context chooses (§2023:8.3.3.6.4 GR1), a MOVE valid
    /// under any of the three categories it can take, every bind-time lane asks this too (<c>ParameterConformance</c>).</summary>
    private static string? ContentMoveViolation(ActivationDescription argument, ActivationDescription formal,
        ConformanceClauses c)
    {
        string? why = IsFigurative(argument)
            ? FigurativeCategories.Select(category => ActivationClauses.MoveViolation(argument with { Table16 = category }, formal, c))
                .Aggregate((first, next) => first is null || next is null ? null : first)
            : ActivationClauses.MoveViolation(argument, formal, c);
        return why is null ? null
            : $"the argument ({argument}) is not a valid sending operand of a MOVE to the formal parameter ({formal}): {why} "
              + $"(ISO {c.ByContent} rule 2 d) / {c.GroupItems} rule 2)";
    }

    /// <summary>A figurative constant or an ALL literal written as an argument.</summary>
    private static bool IsFigurative(ActivationDescription d) => ActivationClauses.FigurativeSenderOf(d) is not null;

    /// <summary>The Table 16 rows a figurative constant or an ALL literal can stand in (§2023:8.3.3.6.4 GR1).</summary>
    private static readonly Table16Category[] FigurativeCategories =
        [Table16Category.Alphanumeric, Table16Category.National, Table16Category.Boolean];

    private static bool IsPointerClass(ActivationDescription d) =>
        d.Shape is ActivationShape.Elementary && d.Category is ActivationCategory.DataPointer
            or ActivationCategory.ProgramPointer or ActivationCategory.FunctionPointer;

    /// <summary>A group whose conformance is stated by a rule of its own, not by rule 2's clause identity: §2023:14.8.2.2 for an alphanumeric,
    /// strongly-typed or variable-length group, §2023:14.8.2.3.2 "Additionally" b) / c) for a bit or national group.</summary>
    private static bool HasGroupRule(ActivationDescription d) =>
        IsGroup(d) || d.Shape is ActivationShape.AsIfElementaryGroup;

    private static bool IsGroup(ActivationDescription d) =>
        d.Shape is ActivationShape.AlphanumericGroup or ActivationShape.StrongGroup or ActivationShape.VariableLengthGroup;

    /// <summary>ISO §2023:14.8.2.3.2's class-pointer paragraph for two pointers of one category ("If either is a restricted
    /// pointer, both shall be restricted and of the same type") the one copy a BY REFERENCE argument of a CALL
    /// (<see cref="ByReferenceViolation"/>) and of a method §2023:9.3.6 has bound (<see cref="ParameterViolation"/>) ask. "Of the
    /// same type" is §2023:8.5.3.1's relation over two typed items (§2023:13.18.60.3 SR18 / SR19 make every restricted data- or
    /// program-pointer one): "The items are described with TYPE clauses that reference equivalent type declarations", whose
    /// equivalence requires "the same type-name" and "the same … USAGE clauses", the pointers'
    /// <see cref="ActivationDescription.PointerType"/>s and their USAGE clauses' TO phrases
    /// (<see cref="ActivationDescription.Clauses"/>, compared by what they name). It is not the SET relation: two pointers
    /// restricted to two prototypes of one signature, or alike but under two type-names, are refused here and admitted by a
    /// SET or a BY CONTENT pass (<see cref="ActivationClauses.MaySet"/>), as an object reference of a subclass is (docs/conformance D-RP1).
    /// An untyped restricted pointer (the unique item an address-identifier
    /// creates, a FUNCTION-POINTER TO entry, which no TYPEDEF rule governs) is of the type its USAGE clause states, so
    /// opposite it only the USAGE clauses are compared. Null when the pair conforms.</summary>
    private static string? RestrictedPointerTypeViolation(ActivationDescription argument, ActivationDescription formal,
        ConformanceClauses c)
    {
        bool argumentRestricted = argument.Clauses != ActivationDescription.Unrestricted;
        bool formalRestricted = formal.Clauses != ActivationDescription.Unrestricted;
        if (!argumentRestricted && !formalRestricted) return null;
        if (argumentRestricted != formalRestricted)
            return $"the {(formalRestricted ? "formal parameter" : "argument")} ({(formalRestricted ? formal : argument)}) is a "
                + $"restricted pointer and the {(formalRestricted ? "argument" : "formal parameter")} "
                + $"({(formalRestricted ? argument : formal)}) is not (ISO {c.ByReference})";
        if (!TypeIdentityText.Same(argument.Clauses, formal.Clauses, c))
            return $"the formal parameter ({formal}) and the argument ({argument}) are restricted pointers that are not of the "
                + $"same type: their USAGE clauses name different restrictions (ISO {c.ByReference}; {c.TypeEquivalence})"
                + ActivationClauses.ClauseDifference(argument, formal, c);
        // §2023:8.5.3.1 defines "the same type" for two typed items. An item described with no TYPE clause, the unique item an
        // address-identifier creates (§2023:8.4.3.11.4 GR2: "restricted to the type of identifier-1"; INVOKE passes one BY
        // REFERENCE, §2023:14.9.23.3 SR9), an untyped FUNCTION-POINTER TO entry, has no type declaration to compare, and is
        // of the type its USAGE clause states, which the clause identity above has compared (docs/conformance D-RP1).
        return argument.PointerType is null || formal.PointerType is null
               || TypeIdentityText.Same(argument.PointerType, formal.PointerType, c) ? null
            : $"the formal parameter ({formal}) and the argument ({argument}) are restricted alike but are not of the same "
              + "type: they are not described with TYPE clauses that reference equivalent type declarations (ISO "
              + $"{c.ByReference}; {c.TypeEquivalence})";
    }

    /// <summary>ISO §2023:14.8.2.3.2 rule 4: the conformance of an ACTIVE-CLASS formal parameter, which depends on how the
    /// method was invoked, for a method invoked through a universal object reference (the formal half of
    /// <see cref="ReturningConformance.ActiveClassReturningViolation"/>, one invocation read twice). "If the formal parameter
    /// is described with the ACTIVE-CLASS phrase, one of the following conditions shall be true": a) "the method to be
    /// activated shall be invoked with the predefined object references SELF or SUPER, or with an object reference described
    /// with the ACTIVE-CLASS phrase", or b) "the method to be activated shall be invoked with that object-class-name or with
    /// an object reference described with that object-class-name and the ONLY phrase". A universal invoking reference is
    /// none of them, so an ACTIVE-CLASS formal that is handed an argument violates the rule whatever the argument is and
    /// whatever class the object has (every argument of a universal INVOKE is BY REFERENCE, §2023:14.9.23.3 SR6, so §2023:14.8.2.3.3's
    /// BY CONTENT paragraph is never reached; its two alternatives name the same two invocations). The compile-time lane
    /// asks the same rule of a typed invocation (<c>OoConformance.ActiveClassFormalMismatch</c>).
    /// <para>Asked only for an ACTIVE-CLASS formal of an object-reference argument that was supplied: an OMITTED argument
    /// has no description to conform (§2023:9.3.6 3) b)), and an argument of another shape never matched
    /// (<see cref="ActivationMatch.Matches"/>). A separate relation, like
    /// <see cref="ReturningConformance.ActiveClassReturningViolation"/>, because the invocation proceeds when no
    /// checking is enabled: the match (§2023:9.3.6 3) d) 4./5.) has already required the argument to be an object of the class
    /// the method runs on, so a typed formal never holds an object it cannot. Null when it does not apply.</para></summary>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the formal parameter it corresponds to.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites; null for those of the running
    /// element's edition.</param>
    public static string? ActiveClassFormalViolation(ActivationDescription argument, ActivationDescription formal,
        ConformanceClauses? clauses = null) =>
        formal is { Shape: ActivationShape.ObjectReference, ObjectKind: ObjectReferenceKind.ActiveClass }
        && argument.Shape is ActivationShape.ObjectReference
            ? $"the formal parameter ({formal}) is described ACTIVE-CLASS and the method is invoked through a UNIVERSAL "
              + "object reference, which is neither SELF, SUPER, an ACTIVE-CLASS reference nor "
              + $"{((clauses ?? ConformanceClauses.InForce) == ConformanceClauses.Iso2023 ? "an object-class-name" : "a class-name")} or ONLY reference, so the argument ({argument}) cannot conform (ISO {(clauses ?? ConformanceClauses.InForce).ByReference} rule 4)"
            : null;
}
