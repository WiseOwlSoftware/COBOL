// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The match relation of ISO §2023:9.3.6 (method resolution) over a pair of activation descriptions, asked at run time
/// by the generated universal-dispatch switch (<c>__CobolInvoke</c>): <see cref="Matches"/> for a
/// parameter (match rule 3, every universal argument is BY REFERENCE, §2023:14.9.23.3 SR6) and
/// <see cref="ReturningMatches"/> (match rules 6 / 7). A method that does not match is not bound; the search continues up
/// the INHERITS chain and ends in EC-OO-METHOD (§2023:9.3.6 resolution step 6). The method §2023:9.3.6 binds is then asked
/// the CONFORMANCE relations (§2023:14.9.23.4 GR7c): <see cref="ArgumentConformance"/> and <see cref="ReturningConformance"/>.
/// The two are different questions and neither is the other's equality: match rule 3 e) is an identity of a clause
/// list, so two alphanumeric groups match whatever their sizes (neither carries any of the clauses) and a group never
/// matches a <c>PIC X(n)</c>; conformance then admits a formal group no larger than the argument (§2023:14.8.2.2 SR1)
/// and refuses a larger one. Every argument here comes from <see cref="ActivationDescription"/>s the compiler built
/// in one place (<c>ActivationDescriptions</c>).
/// <para>The typed INVOKE lane asks the same relations at compile time: a typed receiver's
/// descriptions are all static, so <c>InvocationArgumentVerdicts.ByReferenceArgumentVerdict</c> asks <see cref="MatchViolation"/> (the match's
/// description half) and <see cref="ArgumentConformance.ParameterViolation"/> without GR7 c)'s universal-only ANY LENGTH
/// ban, one relation, read at two times, so the two lanes cannot answer one argument differently. What the typed lane refuses
/// is decided by §2023:14.9.23.3 SR5c's conformance alone: a conforming argument that does not match is legal source, and the
/// typed statement raises EC-OO-METHOD when it runs (<see cref="NoMatchingMethod"/>), the answer the universal switch gives.</para>
/// </summary>
[GeneratedCodeCallable]
public static class ActivationMatch
{
    /// <summary>ISO §2023:9.3.6 match rule 3, for one BY REFERENCE parameter of the invocation: does
    /// <paramref name="argument"/> (whose run-time value is <paramref name="value"/>) match <paramref name="formal"/> of
    /// a method of the object <paramref name="receiver"/>? The description half (<see cref="MatchViolation"/>), and for
    /// an ACTIVE-CLASS formal 3 d) 4./5., a condition on the argument's VALUE: "the corresponding parameter shall
    /// evaluate to an object reference of the same class specified in the invocation" / "to the factory of the class
    /// specified in the invocation".</summary>
    /// <param name="argument">The description of the argument at the invocation.</param>
    /// <param name="value">The argument's content at run time, read for an ACTIVE-CLASS formal only.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    /// <param name="receiver">The object the method is invoked on.</param>
    [GeneratedCodeCallable]
    public static bool Matches(ActivationDescription argument, object? value, ActivationDescription formal,
        CobolObject receiver) =>
        MatchViolation(argument, formal, ConformanceClauses.InForce) is null
        && (!AsksForValue(argument, formal) || ActiveClassValueMatches(value, formal.Factory, receiver));

    /// <summary><see cref="Matches"/> of <paramref name="argument"/>, whose content is read only where the
    /// rule asks for it: a long argument is not composed to be described.</summary>
    internal static bool ArgumentMatches(CobolInvokeArg argument, ActivationDescription formal, CobolObject receiver) =>
        MatchViolation(argument.Description, formal, ConformanceClauses.InForce) is null
        && (!AsksForValue(argument.Description, formal) || ActiveClassValueMatches(argument.Value, formal.Factory, receiver));

    /// <summary>Whether match rule 3 d) 4./5. governs the pair, the rules of an ACTIVE-CLASS formal, which are a condition on the argument's value.</summary>
    private static bool AsksForValue(ActivationDescription argument, ActivationDescription formal) =>
        argument.Shape is not ActivationShape.Omitted && formal is { Shape: ActivationShape.ObjectReference, ObjectKind: ObjectReferenceKind.ActiveClass };

    /// <summary>The description half of ISO §2023:9.3.6 match rule 3, the one copy both INVOKE lanes ask:
    /// the universal switch at run time (<see cref="Matches"/>) and the
    /// typed binder at compile time, where every description is static (§2023:14.9.23.4 GR7b locates the method by §2023:9.3.6
    /// for every INVOKE). Rules 3 a), 3 b), 3 c), 3 d) 1. to 3. and 3 e); 3 d) 4./5. is the value half, which
    /// <see cref="Matches"/> asks of the run-time object and the typed lane answers by §2023:14.8.2.3.2 rule 4. Null when
    /// <paramref name="argument"/> matches <paramref name="formal"/>, else the reason.
    /// <para>3 e) is a clause-list identity, so a group, which has no PICTURE clause, matches only a formal that has none either, and
    /// the unique data item reference modification creates, an elementary item of its category, usage and length
    /// (docs/conformance D-RM1), matches an elementary formal described as that item is and no alphanumeric group. Its ANY LENGTH item is read
    /// through §2023:14.8.2.3.2 "Additionally" d) / e) (docs/conformance D-RM1 b)): an ANY LENGTH formal's length is
    /// considered to match the argument's, so the argument is compared as if it too were described with ANY LENGTH
    /// (<see cref="ActivationDescription.AnyLengthClauses"/>), and an ANY LENGTH argument needs an ANY LENGTH formal.</para></summary>
    /// <param name="argument">The description of the argument at the invocation.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites.</param>
    public static string? MatchViolation(ActivationDescription argument, ActivationDescription formal, ConformanceClauses clauses)
    {
        // 3 a) "is specified with the BY REFERENCE phrase": a BY VALUE formal never matches.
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
        // 3 d) 1. to 3.: the same description; an ACTIVE-CLASS formal's 4./5. is the value half (see Matches).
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

    /// <summary>The typed lane's run-time answer to a static non-match: an INVOKE whose arguments conform to the method the
    /// compiler sees (§2023:14.9.23.3 SR5c, legal source) but one of which does not match its formal under <see cref="MatchViolation"/>. No
    /// method of the name an object of the receiver's class has matches either, so §2023:9.3.6 locates none: "otherwise, the EC-OO-METHOD exception condition is set to exist"
    /// (§2023:9.3.6 6); §2023:14.9.23.4 GR7b "the method invocation is not successful"). Raised when checking for it is enabled at the INVOKE;
    /// unchecked, the run unit terminates with no condition raised (<see cref="ExceptionEngine.Violation"/>), as the universal
    /// switch's root (<see cref="CobolObject.__CobolInvoke"/>) answers the same pair. It never returns.</summary>
    /// <param name="method">The method-name of the invocation, for the message.</param>
    /// <param name="reason">Why the method of that name does not match, as the message gives it.</param>
    [GeneratedCodeCallable]
    public static void NoMatchingMethod(string method, string reason) =>
        throw RunUnit.Current.Exceptions.Violation(CheckedCondition.OoMethod,
            $"INVOKE \"{method}\": no method of that name matches the invocation (ISO §2023:9.3.6 GRL2.6; §2023:14.9.23.4 GR7b): {reason}");

    /// <summary>The match of a reference-modified argument whose length is a run-time value with a parameter that every method of the name describes alike
    /// (§2023:9.3.6 match rule 3 e)): it matches when the slice has the <paramref name="matching"/> positions of the parameter, else no method does. Where the methods
    /// can differ the object's class asks <see cref="MethodInvocation.ForSlice"/>. A pair whose length is unknown at compile time is refused there
    /// (§2023:14.9.23.3 SR5c), so this runs only for source compiled with the conformance checking off.</summary>
    /// <param name="method">The method-name of the invocation, for the message.</param>
    /// <param name="positions">The evaluated length of the slice, in positions.</param>
    /// <param name="matching">The one length that matches, in positions.</param>
    [GeneratedCodeCallable]
    public static void RequireSlice(string method, int positions, int matching)
    {
        if (positions != matching) NoMatchingMethod(method, SliceDifference(positions, matching));
    }

    /// <summary>The match of an argument <c>ADDRESS OF FUNCTION identifier-1</c> passed by content or by value with a function-pointer
    /// parameter, asked when the function is located (§2023:9.3.6 match rules 4 c) and 5): a SET of the address into the parameter
    /// needs the signature of its prototype (§2023:14.9.39.3 SR20, <see cref="ProgramAddresses.FunctionSignatureMatches"/>), and an address of
    /// another signature matches no method of the name.</summary>
    /// <param name="method">The method-name of the invocation, for the message.</param>
    /// <param name="address">The function's address as the argument holds it.</param>
    /// <param name="signature">The signature of the parameter's function-prototype, or null for a parameter without
    /// one.</param>
    [GeneratedCodeCallable]
    public static void RequireFunction(string method, FunctionPointer address, string? signature)
    {
        if (!RunUnit.Current.Programs.Addresses.FunctionSignatureMatches(address, signature))
            NoMatchingMethod(method, $"the function '{address.Name}' that ADDRESS OF FUNCTION locates does not have the signature of the formal parameter's prototype");
    }

    internal static string SliceDifference(int positions, int matching) =>
        $"the reference-modified argument has {positions} positions and the formal parameter has {matching}";

    /// <summary>ISO §2023:9.3.6 match rule 3 d) 4./5. evaluated on the argument's value: the class "specified in the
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
    /// <see cref="ReturningMatches"/>. A literal that would be truncated passes this relation: whether it does is a question of its value,
    /// which the method search asks apart (steps 3 to 5; <c>LiteralTruncation</c>).
    /// The a) phrase agreement and the b) OMITTED rule are syntax rules of a typed INVOKE (§2023:14.9.23.3 SR5a / SR5b and
    /// SR18), asked before this. Null when <paramref name="argument"/> matches, else the reason.</summary>
    /// <param name="argument">The description of the argument at the invocation.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites.</param>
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

    /// <summary>Why no statement at all can take <paramref name="sending"/> to <paramref name="receiving"/>, or null: a SET takes two items of one class of index, object or pointer
    /// (the predefined NULL is of the class of the pointer or object item it meets, §2023:8.4.3.10.4) and a MOVE two items of none of them (§2023:14.9.25.3 SR1), and a boolean item has
    /// no numeric value for a numeric one. It asks less than the validity of the SET or the MOVE (<see cref="ContentMatchViolation"/>), whose other refusals still have a value to transfer.</summary>
    /// <param name="sending">The description of the item the value is in.</param>
    /// <param name="receiving">The description of the item the value goes to.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites.</param>
    public static string? Untransferable(ActivationDescription sending, ActivationDescription receiving, ConformanceClauses clauses)
    {
        string? setClass = ActivationClauses.SetClass(receiving);
        bool oneClass = sending.Shape is ActivationShape.PredefinedNull ? setClass is not (null or ActivationCategory.Index)
            : string.Equals(ActivationClauses.SetClass(sending), setClass, StringComparison.Ordinal);
        if (!oneClass) return $"one of the two is of class index, object or pointer and the other is not of that class (ISO {clauses.MoveClass})";
        return setClass is null && sending.Table16 is Table16Category.Boolean && receiving.Table16 is Table16Category.NumericInteger or Table16Category.NumericNoninteger
            ? ActivationClauses.MoveViolation(sending, receiving, clauses) : null;
    }

    /// <summary>The criteria of an exact match over two descriptions (§2023:9.3.6, 1) to 3)). They are the identities match rule 3 c) to e) states for an argument passed by reference, so that
    /// relation is asked, with one difference: rule 3 e) reads the ANY LENGTH clause of a parameter as one that takes an argument of any length (docs/conformance D-RM1 a)), because an
    /// argument passed by reference would else have no such parameter to match. Criterion 3 only prefers one of several methods that match, and asks "the same ANY LENGTH ... clauses"
    /// as it says: an item without the clause is described otherwise than a parameter with it.</summary>
    /// <param name="argument">The description of the argument at the invocation.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    /// <param name="clauses">The edition's clause numbers, which the reason cites.</param>
    public static bool DescribedAlike(ActivationDescription argument, ActivationDescription formal, ConformanceClauses clauses) =>
        argument.AnyLength == formal.AnyLength && MatchViolation(argument, formal with { ByValue = false }, clauses) is null;

    /// <summary>Whether the argument <paramref name="argument"/>, passed by content or by VALUE, meets <paramref name="formal"/> in the step of the search it is in
    /// (§2023:9.3.6 steps 1 to 5; <see cref="CobolInvokeArg.Step"/>): it is passed as the parameter is specified (match rules 4 a) and 5 a)), an omitted one has an OPTIONAL parameter
    /// (4 b) and 5 b), which is an exact match), the SET or MOVE is valid (<see cref="ContentMatchViolation"/>), and in steps 1 and 2 the two are described alike
    /// (<see cref="DescribedAlike"/>). In steps 3 and 4 a literal is not truncated (<paramref name="capacity"/>). An ACTIVE-CLASS parameter is met by an object of the class the method is
    /// invoked on, exactly (exact-match criteria 2 d) and e)).</summary>
    internal static bool Meets(CobolInvokeArg argument, ActivationDescription formal, LiteralCapacity capacity, CobolObject receiver)
    {
        var sent = argument.Sent!.Value;
        if (sent.Mode is CobolPassMode.Value != formal.ByValue) return false;
        if (argument.Omitted) return formal.Optional;
        if (formal is { Shape: ActivationShape.ObjectReference, ObjectKind: ObjectReferenceKind.ActiveClass })
            return argument.Description.Shape is ActivationShape.ObjectReference or ActivationShape.PredefinedNull
                && ActiveClassValueMatches(sent.Carrier.ObjectReferenceValue, formal.Factory, receiver);
        var clauses = ConformanceClauses.InForce;
        if (ContentMatchViolation(ActivationClauses.SentAddress(argument.Description, sent.Carrier), formal, clauses) is not null) return false;
        return argument.Step switch
        {
            MethodMatchStep.Exact => argument.Equivalent is { } described && DescribedAlike(described, formal, clauses),
            MethodMatchStep.Match => argument.Literal is not { } literal || !capacity.Truncates(literal),
            _ => true,
        };
    }

    /// <summary>ISO §2023:9.3.6 match rules 6 and 7, split on the invocation's returning item <paramref name="receiving"/>:
    /// when it is "usage OBJECT REFERENCE, POINTER or INDEX" the method's returning item <paramref name="sending"/> "may
    /// be a sending item in a SET statement with the returning item as the receiving item" (rule 6,
    /// <see cref="ActivationClauses.MaySet"/>), otherwise it "may be a sending item in a MOVE statement" (rule 7,
    /// <see cref="ActivationClauses.MoveViolation"/>).
    /// "May be" is the statement's validity (its syntax rules over the two descriptions) not only which statement
    /// applies: a method returning <c>PIC 9V99</c> does not match an invocation returning <c>PIC X(4)</c> (Table 16:
    /// Numeric Noninteger → Alphanumeric is "No"), so the search goes on up the INHERITS chain and ends in EC-OO-METHOD
    /// (§2023:9.3.6 6)) rather than binding the method and failing its §2023:14.8.3 conformance.</summary>
    /// <param name="receiving">The description of the invocation's RETURNING item.</param>
    /// <param name="sending">The description of the method's own returning item.</param>
    [GeneratedCodeCallable]
    public static bool ReturningMatches(ActivationDescription receiving, ActivationDescription sending) =>
        ActivationClauses.SetClass(receiving) is { } setClass
            ? ActivationClauses.MaySet(setClass, receiving, sending, ConformanceClauses.InForce)
            : ActivationClauses.MoveViolation(sending, receiving, ConformanceClauses.InForce) is null;
}
