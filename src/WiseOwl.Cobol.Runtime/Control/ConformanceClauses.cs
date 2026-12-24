// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE CLAUSES A CONFORMANCE REASON CITES, AS THE EDITION IN FORCE NUMBERS THEM: the one table the reasons of
/// <see cref="ArgumentConformance"/>, <see cref="ReturningConformance"/> and <see cref="ActivationClauses"/> cite from, so a COBOL-2002
/// or COBOL-2014 compile reports the rule of its own edition and not the 2023 number. The conformance chapter's rules are written
/// alike in the three editions (§2002:14.7, §2014:14.8, §2023:14.8.2 and §2023:14.8.3), its rule numbers and "Additionally" letters
/// agree, and only the clause designators and the list of clauses the elementary rule compares differ. The table carries the
/// chapter's own clauses and every rule of another chapter a reason cross-references (type equivalence, variable-length groups,
/// NULL, the group MOVE, the SET rules, arithmetic expressions, the universal INVOKE's conformance rule), so no reason writes a
/// designator of its own. A rule an edition lacks (COBOL-2002 has no variable-length group: dynamic-length items and
/// dynamic-capacity tables came with COBOL-2014) is cited at the edition that introduced it, never at COBOL-2023's number.
/// The compiler picks its edition's instance (<c>ConformanceChapter.Of</c> in the compiler's binding model); the run time asks
/// <see cref="InForce"/>, the running element's; the COBOL-2002 name-bound relation
/// (<see cref="ArgumentConformance.NameBoundParameterViolation"/>) is §2002's by definition and asks <see cref="Iso2002"/>.
/// </summary>
[GeneratedCodeCallable]
public sealed class ConformanceClauses
{
    private ConformanceClauses(string field, bool comparesStrongAndAligned, string parameters, string argumentCount, string groupItems, string byReference,
        string byContent, string byReferenceClauses, string returning, string returningGeneral, string returningGroups,
        string returningElementary, string typeEquivalence, string variableLengthGroups, string variableLengthGeneral,
        string variableLengthMatching, string variableLengthSignature, string nullOperand, string groupMove, string setRules, string arithmeticExpressions,
        string universalInvoke, string interfaceConformance, string interfaceClauses,
        string interfaceStrongTypeRule, string variableLengthConformance, string methodMatch, MoveCitations move, string moveClass, string moveStrongType, string moveVariableLength)
    {
        Field = field;
        ComparesStrongAndAligned = comparesStrongAndAligned;
        Parameters = parameters;
        ArgumentCount = argumentCount;
        GroupItems = groupItems;
        ByReference = byReference;
        ByContent = byContent;
        ByReferenceClauses = byReferenceClauses;
        Returning = returning;
        ReturningGeneral = returningGeneral;
        ReturningGroups = returningGroups;
        ReturningElementary = returningElementary;
        TypeEquivalence = typeEquivalence;
        VariableLengthGroups = variableLengthGroups;
        VariableLengthGeneral = variableLengthGeneral;
        VariableLengthMatching = variableLengthMatching;
        VariableLengthSignature = variableLengthSignature;
        NullOperand = nullOperand;
        GroupMove = groupMove;
        SetRules = setRules;
        ArithmeticExpressions = arithmeticExpressions;
        UniversalInvoke = universalInvoke;
        InterfaceConformance = interfaceConformance;
        InterfaceClauses = interfaceClauses;
        InterfaceStrongTypeRule = interfaceStrongTypeRule;
        VariableLengthConformance = variableLengthConformance;
        MethodMatch = methodMatch;
        Move = move;
        MoveClass = moveClass;
        MoveStrongType = moveStrongType;
        MoveVariableLength = moveVariableLength;
    }

    /// <summary>The name of the static field that holds this table (<see cref="Iso2002"/>, <see cref="Iso2014"/> or
    /// <see cref="Iso2023"/>): the code generator names the table its compile chose in the emitted text, so the run time asks
    /// the same edition's clauses without comparing an edition year.</summary>
    public string Field { get; }

    /// <summary>⛔ WHETHER THE EDITION'S RULES COMPARE THE FACTS COBOL-2023 ADDED TO A DESCRIPTION: the STRONG phrase and the EXTERNAL clause of a type
    /// declaration (§2023:8.5.3.1, which §2002:8.5.3 and §2014:8.5.3 do not compare) and the ALIGNED clause (kb/Work PB7701: the match §2023:9.3.6, the
    /// interface conformance §2023:9.3.8.2.3, the BY REFERENCE argument §2023:14.8.2.3.2 and the returning item §2023:14.8.3.3, whose 2002 and 2014
    /// lists do not name it). A description states them at every edition; the relation asks here whether to compare them, so the edition of the
    /// statement that asks decides (docs/manual/separately-compiled-units.md). The compiler's <c>EditionInfo.TypeEquivalenceComparesStrongAndExternal</c> and
    /// <c>EditionInfo.ClauseIdentityComparesAligned</c> are the same fact.</summary>
    public bool ComparesStrongAndAligned { get; }

    /// <summary>The parameters clause (§2023:14.8.2): the whole of the argument half of the chapter.</summary>
    public string Parameters { get; }

    /// <summary>The clause stating that the numbers of arguments and formal parameters are equal (§2023:14.8.2.1).</summary>
    public string ArgumentCount { get; }

    /// <summary>The group-items clause: rule 1 (BY REFERENCE), rule 2 (BY CONTENT) and the strongly-typed sentence.</summary>
    public string GroupItems { get; }

    /// <summary>The elementary-items-passed-by-reference clause.</summary>
    public string ByReference { get; }

    /// <summary>The elementary-items-passed-by-content-or-by-value clause.</summary>
    public string ByContent { get; }

    /// <summary>The clauses rule 2 of <see cref="ByReference"/> says the two definitions "shall have the same", as that edition
    /// lists them.</summary>
    public string ByReferenceClauses { get; }

    /// <summary>The returning-items clause (§2023:14.8.3): the whole of the returning half of the chapter.</summary>
    public string Returning { get; }

    /// <summary>The returning-items general clause (§2023:14.8.3.1): a returning item in the activating element if and only if
    /// one in the activated element. COBOL-2002 and COBOL-2014 state it in the clause's own text.</summary>
    public string ReturningGeneral { get; }

    /// <summary>The returning-items group-items clause (§2023:14.8.3.2): the alphanumeric group's length rule and the strongly-typed sentence.</summary>
    public string ReturningGroups { get; }

    /// <summary>The returning-items elementary-items clause (§2023:14.8.3.3): the object-reference rules and the clause identity.</summary>
    public string ReturningElementary { get; }

    /// <summary>Where "two typed items are of the same type" and two type declarations are equivalent (§2023:8.5.3.1).</summary>
    public string TypeEquivalence { get; }

    /// <summary>The variable-length groups clause, the compatibility the group rules ask (§2023:8.5.1.12).</summary>
    public string VariableLengthGroups { get; }

    /// <summary>The variable-length groups text that says such a group is compatible only with a group (§2023:8.5.1.12.1).</summary>
    public string VariableLengthGeneral { get; }

    /// <summary>The matching of corresponding tables, which gives the pair its lengths (§2023:8.5.1.12.3).</summary>
    public string VariableLengthMatching { get; }

    /// <summary>The parametric-polymorphism rule that makes a variable-length group's matching information part of the method
    /// resolution signature (§2023:9.3.5.3 GR7).</summary>
    public string VariableLengthSignature { get; }

    /// <summary>The syntax rule naming where the predefined address NULL may be written (§2023:8.4.3.10.3).</summary>
    public string NullOperand { get; }

    /// <summary>The MOVE general rule that defines an elementary move, so a move into or from a group is not one (§2023:14.9.25.4 GR4).</summary>
    public string GroupMove { get; }

    /// <summary>The SET statement's syntax-rules clause (§2023:14.9.39.3), the rules "as if a SET statement were performed"
    /// reaches; <see cref="ObjectReferenceSet"/> holds the designators.</summary>
    public string SetRules { get; }

    /// <summary>The definition of an arithmetic expression's operands (§2023:8.8.1.1), the sending operand of rule 2 a)'s COMPUTE.</summary>
    public string ArithmeticExpressions { get; }

    /// <summary>The INVOKE general rule that applies the chapter to a method invoked through a universal object reference and
    /// bans ANY LENGTH there (§2023:14.9.23.4 GR7c).</summary>
    public string UniversalInvoke { get; }

    /// <summary>The conformance between interfaces (§2023:9.3.8.2.3), whose numbered conditions the pair-mode identity of two
    /// descriptions is asked under; the three editions number them alike.</summary>
    public string InterfaceConformance { get; }

    /// <summary>The clauses conditions 3 and 6 of <see cref="InterfaceConformance"/> say two corresponding items have the same, as this
    /// edition lists them, and match rule 3 e) of a method invocation the same list (§2023:9.3.6; §2014:9.3.6, neither ALIGNED;
    /// COBOL-2002 has no match).</summary>
    public string InterfaceClauses { get; }

    /// <summary>The condition of <see cref="InterfaceConformance"/> that asks a strongly-typed group pair to be of one type
    /// (§2023:9.3.8.2.3 GR7; the 2014 transcription prints the conditions as items).</summary>
    public string InterfaceStrongTypeRule { get; }

    /// <summary>The paragraph of the conformance between interfaces that says when two variable-length groups conform (§2023:9.3.8.2.3);
    /// COBOL-2002 has no such group, so its table cites the edition that introduced the paragraph.</summary>
    public string VariableLengthConformance { get; }

    /// <summary>The clause whose rules say which method an invocation matches (§2023:9.3.6, "method invocation"), whose rule numbers 2014 and 2023 share;
    /// COBOL-2002 binds by name (§2002:9.3.5) and asks no match, so its table cites the edition that introduced the rules.</summary>
    public string MethodMatch { get; }

    /// <summary>The citations of the MOVE rules a MOVE of the pair would break (rule 2 d of <see cref="ByContent"/>: "the conformance
    /// rules are the same as for a MOVE statement"), as this edition numbers them (§2023:14.9.25.3).</summary>
    public MoveCitations Move { get; }

    /// <summary>The MOVE syntax rule that bars a sender or receiver of class index, object or pointer (§2023:14.9.25.3 SR1).</summary>
    public string MoveClass { get; }

    /// <summary>The MOVE syntax rule, and the clause behind it, that sends a strongly-typed group receiver only a group of the same
    /// type (§2023:14.9.25.3 SR2, §2023:8.5.3.3).</summary>
    public string MoveStrongType { get; }

    /// <summary>The MOVE syntax rule that asks compatible groups of a variable-length group (§2023:14.9.25.3 SR9); COBOL-2002 has no
    /// such group, so its table cites the edition that introduced the rule.</summary>
    public string MoveVariableLength { get; }

    /// <summary>COBOL-2002, §2002:14.7: "the same BLANK WHEN ZERO, JUSTIFIED, PICTURE, USAGE, and SIGN clauses" (§2002:14.7.1.2.1).
    /// COBOL-2002 has no variable-length group; those rules cite COBOL-2014, which introduced them.</summary>
    [GeneratedCodeCallable]
    public static readonly ConformanceClauses Iso2002 = new(
        field: nameof(Iso2002), comparesStrongAndAligned: false, parameters: "§2002:14.7.1", argumentCount: "§2002:14.7.1",
        groupItems: "§2002:14.7.1.1", byReference: "§2002:14.7.1.2.1", byContent: "§2002:14.7.1.2.2",
        byReferenceClauses: "BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN and USAGE",
        returning: "§2002:14.7.2", returningGeneral: "§2002:14.7.2",
        returningGroups: "§2002:14.7.2.1", returningElementary: "§2002:14.7.2.2",
        typeEquivalence: "§2002:8.5.3",
        variableLengthGroups: "§2014:8.5.1.9", variableLengthGeneral: "§2014:8.5.1.9", variableLengthMatching: "§2014:8.5.1.9.2",
        variableLengthSignature: "§2014:9.3.5.2",
        nullOperand: "§2002:8.4.2.10.2", groupMove: "§2002:14.8.24.3 GR2", setRules: ObjectReferenceSet.Rules2002,
        arithmeticExpressions: "§2002:8.8.1", universalInvoke: "§2002:14.8.22.3 GR7c",
        interfaceConformance: "§2002:9.3.7.1.2",
        interfaceClauses: "ANY LENGTH, BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN and USAGE", interfaceStrongTypeRule: "§2002:9.3.7.1.2 GR7", variableLengthConformance: "§2014:9.3.8.1.2",
        methodMatch: "§2014:9.3.6",
        move: MoveCitations.Iso2002, moveClass: "§2002:14.8.24.2 SR1", moveStrongType: "§2002:14.8.24.2 SR2 / §2002:8.5.3.2",
        moveVariableLength: "§2014:14.9.24.2 SR9");

    /// <summary>COBOL-2014, §2014:14.8: "the same BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses" (§2014:14.8.1.2.1).</summary>
    [GeneratedCodeCallable]
    public static readonly ConformanceClauses Iso2014 = new(
        field: nameof(Iso2014), comparesStrongAndAligned: false, parameters: "§2014:14.8.1", argumentCount: "§2014:14.8.1",
        groupItems: "§2014:14.8.1.1", byReference: "§2014:14.8.1.2.1", byContent: "§2014:14.8.1.2.2",
        byReferenceClauses: "BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN and USAGE",
        returning: "§2014:14.8.2", returningGeneral: "§2014:14.8.2",
        returningGroups: "§2014:14.8.2.1", returningElementary: "§2014:14.8.2.2",
        typeEquivalence: "§2014:8.5.3",
        variableLengthGroups: "§2014:8.5.1.9", variableLengthGeneral: "§2014:8.5.1.9", variableLengthMatching: "§2014:8.5.1.9.2",
        variableLengthSignature: "§2014:9.3.5.2",
        nullOperand: "§2014:8.4.2.10.2", groupMove: "§2014:14.9.24.3 GR4", setRules: ObjectReferenceSet.Rules2014,
        arithmeticExpressions: "§2014:8.8.1", universalInvoke: "§2014:14.9.22.3 GR7c",
        interfaceConformance: "§2014:9.3.8.1.2",
        interfaceClauses: "ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN and USAGE", interfaceStrongTypeRule: "§2014:9.3.8.1.2 GR7", variableLengthConformance: "§2014:9.3.8.1.2",
        methodMatch: "§2014:9.3.6",
        move: MoveCitations.Iso2014, moveClass: "§2014:14.9.24.2 SR1", moveStrongType: "§2014:14.9.24.2 SR2 / §2014:8.5.3.2",
        moveVariableLength: "§2014:14.9.24.2 SR9");

    /// <summary>The table of the running element's edition (<see cref="Exceptions.ExceptionEngine.Edition"/>), which the reasons a
    /// run-time activation check gives cite.</summary>
    internal static ConformanceClauses InForce =>
        Exceptions.IsoCitations.OfEdition(Exceptions.ExceptionState.Edition, Iso2002, Iso2014, Iso2023);

    /// <summary>COBOL-2023, §2023:14.8.2 and §2023:14.8.3: "the same ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN,
    /// and USAGE clauses" (§2023:14.8.2.3.2).</summary>
    [GeneratedCodeCallable]
    public static readonly ConformanceClauses Iso2023 = new(
        field: nameof(Iso2023), comparesStrongAndAligned: true, parameters: "§2023:14.8.2", argumentCount: "§2023:14.8.2.1",
        groupItems: "§2023:14.8.2.2", byReference: "§2023:14.8.2.3.2", byContent: "§2023:14.8.2.3.3",
        byReferenceClauses: "ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN and USAGE",
        returning: "§2023:14.8.3", returningGeneral: "§2023:14.8.3.1",
        returningGroups: "§2023:14.8.3.2", returningElementary: "§2023:14.8.3.3",
        typeEquivalence: "§2023:8.5.3.1",
        variableLengthGroups: "§2023:8.5.1.12", variableLengthGeneral: "§2023:8.5.1.12.1", variableLengthMatching: "§2023:8.5.1.12.3",
        variableLengthSignature: "§2023:9.3.5.3 GR7",
        nullOperand: "§2023:8.4.3.10.3", groupMove: "§2023:14.9.25.4 GR4", setRules: ObjectReferenceSet.Rules2023,
        arithmeticExpressions: "§2023:8.8.1.1", universalInvoke: "§2023:14.9.23.4 GR7c",
        interfaceConformance: "§2023:9.3.8.2.3",
        interfaceClauses: "ALIGNED, ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN and USAGE", interfaceStrongTypeRule: "§2023:9.3.8.2.3 GR7", variableLengthConformance: "§2023:9.3.8.2.3",
        methodMatch: "§2023:9.3.6",
        move: MoveCitations.Iso2023, moveClass: "§2023:14.9.25.3 SR1", moveStrongType: "§2023:14.9.25.3 SR2 / §2023:8.5.3.3",
        moveVariableLength: "§2023:14.9.25.3 SR9");
}
