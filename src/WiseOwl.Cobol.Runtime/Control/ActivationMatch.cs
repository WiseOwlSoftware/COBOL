// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE MATCH RELATION OF ISO §2023:9.3.6 (method resolution) OVER A PAIR OF ACTIVATION DESCRIPTIONS, asked at run time
/// by the generated universal-dispatch switch (<c>__CobolInvoke</c>): <see cref="Matches"/> for a
/// parameter (match rule 3 — every universal argument is BY REFERENCE, §2023:14.9.23.3 SR6) and
/// <see cref="ReturningMatches"/> (match rules 6 / 7). A method that does not match is not bound; the search continues up
/// the INHERITS chain and ends in EC-OO-METHOD (§2023:9.3.6 resolution step 6). The method §2023:9.3.6 binds is then asked
/// the CONFORMANCE relations (§2023:14.9.23.4 GR7c): <see cref="ArgumentConformance"/> and <see cref="ReturningConformance"/>.
/// The two are different questions and neither is the other's equality: match rule 3 e) is an identity of a CLAUSE
/// LIST, so two alphanumeric groups MATCH whatever their sizes (neither carries any of the clauses) and a group never
/// matches a <c>PIC X(n)</c>; conformance then admits a formal group no larger than the argument (§2023:14.8.2.2 SR1)
/// and refuses a larger one. Every argument here comes from <see cref="ActivationDescription"/>s the compiler built
/// in one place (<c>ActivationDescriptions</c>).
/// <para>⛔ THE TYPED INVOKE LANE ASKS THE SAME RELATIONS AT COMPILE TIME: a typed receiver's
/// descriptions are all static, so <c>OoBinder.ByReferenceArgumentVerdict</c> asks <see cref="MatchViolation"/> (the match's
/// description half) and <see cref="ArgumentConformance.ParameterViolation"/> without GR7 c)'s universal-only ANY LENGTH
/// ban — one relation, read at two times, so the two lanes cannot answer one argument differently. What the typed lane REFUSES
/// is decided by §2023:14.9.23.3 SR5c's conformance alone: a conforming argument that does not match is legal source, and the
/// typed statement raises EC-OO-METHOD when it runs (<see cref="NoMatchingMethod"/>), the answer the universal switch gives
/// (kb/Work PB7491).</para>
/// </summary>
[GeneratedCodeCallable]
public static class ActivationMatch
{
    /// <summary>ISO §2023:9.3.6 match rule 3, for one BY REFERENCE parameter of the invocation: does
    /// <paramref name="argument"/> (whose run-time value is <paramref name="value"/>) match <paramref name="formal"/> of
    /// a method of the object <paramref name="receiver"/>? The description half (<see cref="MatchViolation"/>), and for
    /// an ACTIVE-CLASS formal 3 d) 4./5., a condition on the argument's VALUE — "the corresponding parameter shall
    /// evaluate to an object reference of the same class specified in the invocation" / "to the factory of the class
    /// specified in the invocation".</summary>
    [GeneratedCodeCallable]
    public static bool Matches(ActivationDescription argument, object? value, ActivationDescription formal,
        CobolObject receiver) =>
        MatchViolation(argument, formal, ConformanceClauses.InForce) is null
        && (argument.Shape is ActivationShape.Omitted
            || formal is not { Shape: ActivationShape.ObjectReference, ObjectKind: ObjectReferenceKind.ActiveClass }
            || ActiveClassValueMatches(value, formal.Factory, receiver));

    /// <summary>⛔ THE DESCRIPTION HALF OF ISO §2023:9.3.6 MATCH RULE 3 — the ONE copy both INVOKE lanes ask
    /// (OO_DESIGN D6 item 6): the universal switch at run time (<see cref="Matches"/>) and the
    /// typed binder at compile time, where every description is static (§2023:14.9.23.4 GR7b) locates the method by §2023:9.3.6
    /// for every INVOKE). Rules 3 a), 3 b), 3 c), 3 d) 1.–3. and 3 e); 3 d) 4./5. is the value half, which
    /// <see cref="Matches"/> asks of the run-time object and the typed lane answers by §2023:14.8.2.3.2 rule 4. Null when
    /// <paramref name="argument"/> matches <paramref name="formal"/>, else the reason.
    /// <para>3 e) is a CLAUSE-LIST identity, so a group, which has no PICTURE clause, matches only a formal that has none either, and
    /// the unique data item reference modification creates, an elementary item of its category, usage and length
    /// (docs/CONFORMANCE.md D-RM1), matches an elementary formal described as that item is and no alphanumeric group. Its ANY LENGTH item is read
    /// through §2023:14.8.2.3.2 "Additionally" d) / e) (docs/CONFORMANCE.md D-RM1 b)): an ANY LENGTH formal's length is
    /// considered to match the argument's, so the argument is compared as if it too were described with ANY LENGTH
    /// (<see cref="ActivationDescription.AnyLengthClauses"/>), and an ANY LENGTH argument needs an ANY LENGTH formal.</para></summary>
    public static string? MatchViolation(ActivationDescription argument, ActivationDescription formal, ConformanceClauses clauses)
    {
        // 3 a) "is specified with the BY REFERENCE phrase" — a BY VALUE formal never matches.
        if (formal.ByValue)
            return $"the formal parameter ({formal}) is specified BY VALUE, and a parameter passed by reference matches "
                + $"only a BY REFERENCE formal parameter (ISO {clauses.MethodMatch} GRL3.3a)";
        // 3 b) "if the passed parameter is specified with the OMITTED phrase, shall be specified with the OPTIONAL
        // phrase. No further checking is performed on this parameter".
        if (argument.Shape is ActivationShape.Omitted)
            return formal.Optional ? null
                : $"the argument is OMITTED and the formal parameter ({formal}) is not described with the OPTIONAL "
                  + $"phrase (ISO {clauses.MethodMatch} GRL3.3b)";
        // 3 c) "is the same class and category": an object reference opposite an object reference only.
        if ((formal.Shape is ActivationShape.ObjectReference) != (argument.Shape is ActivationShape.ObjectReference))
            return $"the argument ({argument}) and the formal parameter ({formal}) are not of the same class and "
                + $"category (ISO {clauses.MethodMatch} GRL3.3c)";
        // 3 d) 1.–3.: the same description; an ACTIVE-CLASS formal's 4./5. is the value half (see Matches).
        if (formal.Shape is ActivationShape.ObjectReference)
            return formal.ObjectKind is ObjectReferenceKind.ActiveClass
                   || ActivationClauses.SameObjectReferenceDescription(argument, formal)
                ? null
                : $"the argument ({argument}) is not described as the formal parameter ({formal}) is (ISO {clauses.MethodMatch} GRL3.3d)";
        if (!string.Equals(argument.Category, formal.Category, StringComparison.Ordinal))
            return $"the argument ({argument}) and the formal parameter ({formal}) are not of the same class and "
                + $"category (ISO {clauses.MethodMatch} GRL3.3c)";
        // 3 e) the same ALIGNED (from COBOL-2023), ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN and USAGE clauses
        // (3 e) 1./2. folded into the PICTURE identity, 3. the LOCALE), the ANY LENGTH item read as above.
        return ActivationClauses.SameClausesAtFormalLength(argument, formal, clauses)
            ? null
            : $"the argument ({argument}) and the formal parameter ({formal}) are not described with the same "
              + $"{clauses.InterfaceClauses} clauses (ISO {clauses.MethodMatch} GRL3.3e)" + ActivationClauses.ClauseDifference(argument, formal, clauses);
    }

    /// <summary>⛔ THE TYPED LANE'S RUN-TIME ANSWER TO A STATIC NON-MATCH (kb/Work PB7491): an INVOKE whose arguments conform to the method the
    /// compiler sees (§2023:14.9.23.3 SR5c — legal source) but one of which does not match its formal under <see cref="MatchViolation"/>. No
    /// method of the name an object of the receiver's class has matches either, so §2023:9.3.6 locates none: "otherwise, the EC-OO-METHOD exception condition is set to exist"
    /// (§2023:9.3.6 6); §2023:14.9.23.4 GR7b "the method invocation is not successful"). Raised when checking for it is enabled at the INVOKE;
    /// unchecked, the run unit terminates with no condition raised (<see cref="ExceptionEngine.OoMethodViolation"/>), as the universal
    /// switch's root (<see cref="CobolObject.__CobolInvoke"/>) answers the same pair. It never returns.</summary>
    [GeneratedCodeCallable]
    public static void NoMatchingMethod(string method, string reason) =>
        throw ExceptionState.OoMethodViolation(
            $"INVOKE \"{method}\": no method of that name matches the invocation (ISO §2023:9.3.6 GRL2.6; §2023:14.9.23.4 GR7b): {reason}");

    /// <summary>⛔ THE MATCH OF A REFERENCE-MODIFIED ARGUMENT WHOSE LENGTH IS A RUN-TIME VALUE with a parameter that every method of the name describes alike
    /// (§2023:9.3.6 match rule 3 e)): it matches when the slice has the <paramref name="matching"/> positions of the parameter, else no method does. Where the methods
    /// can differ the object's class asks <see cref="MethodInvocation.ForSlice"/>. A pair whose length is unknown at compile time is refused there
    /// (§2023:14.9.23.3 SR5c), so this runs only for source compiled with the conformance checking off.</summary>
    [GeneratedCodeCallable]
    public static void RequireSlice(string method, int positions, int matching)
    {
        if (positions != matching) NoMatchingMethod(method, SliceDifference(positions, matching));
    }

    internal static string SliceDifference(int positions, int matching) =>
        $"the reference-modified argument has {positions} positions and the formal parameter has {matching}";

    /// <summary>ISO §2023:9.3.6 match rule 3 d) 4./5. evaluated on the argument's VALUE: the class "specified in the
    /// invocation" is the class of the object the method is invoked on (§2023:9.3.6: "it is the class of the actual object
    /// referenced at runtime"), so a non-FACTORY ACTIVE-CLASS formal needs an object of exactly that class and a FACTORY
    /// one that class's factory object. A NULL reference references no object of any class; it is admitted, as SET
    /// admits NULL into every object-reference receiver (§2023:14.9.39.3) and the typed lane admits a NULL argument for an
    /// ACTIVE-CLASS formal.</summary>
    private static bool ActiveClassValueMatches(object? value, bool factory, CobolObject receiver)
    {
        if (value is null) return true;
        Type wanted = factory
            ? receiver.__FactoryClassType ?? receiver.GetType()
            : receiver.__InstanceClassType ?? receiver.GetType();
        return value.GetType() == wanted;
    }

    /// <summary>ISO §2023:9.3.6 match rules 4 c)/d) and 5 c)/d), for one parameter of the invocation passed BY CONTENT
    /// (rule 4) or BY VALUE (rule 5): when <paramref name="formal"/> is "class index, object, or pointer" it "may be a
    /// receiving data item in a SET statement with the parameter of the invocation as a sending data item", otherwise "may
    /// be a receiving data item in a MOVE statement" with it as the sender. "May be" is the statement's validity, as for
    /// <see cref="ReturningMatches"/>. A literal that would truncate still matches: resolution step 5 repeats the search
    /// "ignoring the requirements ... that the SET and MOVE statements not cause truncation", and validity never asks it.
    /// The a) phrase agreement and the b) OMITTED rule are syntax rules of a typed INVOKE (§2023:14.9.23.3 SR5a / SR5b and
    /// SR18), asked before this. Null when <paramref name="argument"/> matches, else the reason.</summary>
    public static string? ContentMatchViolation(ActivationDescription argument, ActivationDescription formal, ConformanceClauses clauses)
    {
        (string set, string move) = formal.ByValue ? ("GRL3.5c", "GRL3.5d")
            : ("GRL3.4c", "GRL3.4d");
        if (ActivationClauses.SetClass(formal) is { } setClass)
            return ActivationClauses.MaySet(setClass, formal, argument, clauses)
                ? null
                : $"the formal parameter ({formal}) may not be the receiving item of a SET statement with the argument "
                  + $"({argument}) as the sending item (ISO {clauses.MethodMatch} {set})";
        return ActivationClauses.MoveViolation(argument, formal, clauses) is { } why
            ? $"the formal parameter ({formal}) may not be the receiving item of a MOVE statement with the argument "
              + $"({argument}) as the sending item (ISO {clauses.MethodMatch} {move}): {why}"
            : null;
    }

    /// <summary>ISO §2023:9.3.6 match rules 6 and 7, split on the INVOCATION's returning item <paramref name="receiving"/>:
    /// when it is "usage OBJECT REFERENCE, POINTER or INDEX" the method's returning item <paramref name="sending"/> "may
    /// be a sending item in a SET statement with the returning item as the receiving item" (rule 6,
    /// <see cref="ActivationClauses.MaySet"/>), otherwise it "may be a sending item in a MOVE statement" (rule 7,
    /// <see cref="ActivationClauses.MoveViolation"/>).
    /// "May be" is the statement's VALIDITY — its syntax rules over the two descriptions — not only which statement
    /// applies: a method returning <c>PIC 9V99</c> does not match an invocation returning <c>PIC X(4)</c> (Table 16:
    /// Numeric Noninteger → Alphanumeric is "No"), so the search goes on up the INHERITS chain and ends in EC-OO-METHOD
    /// (§2023:9.3.6 6)) rather than binding the method and failing its §2023:14.8.3 conformance.</summary>
    [GeneratedCodeCallable]
    public static bool ReturningMatches(ActivationDescription receiving, ActivationDescription sending) =>
        ActivationClauses.SetClass(receiving) is { } setClass
            ? ActivationClauses.MaySet(setClass, receiving, sending, ConformanceClauses.InForce)
            : ActivationClauses.MoveViolation(sending, receiving, ConformanceClauses.InForce) is null;
}
