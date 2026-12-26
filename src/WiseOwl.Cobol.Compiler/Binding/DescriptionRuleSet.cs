// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;

// CS8509, a switch expression with no arm for a named member, is the point of this file: a clause that one of its switches forgets does not
// compile. CS8524 asks besides for an arm for a value no member names. Such a value (a set of two clauses) is no clause, and throws as an
// unmatched switch expression does.
#pragma warning disable CS8524

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>What receives a data description that another entry wrote.</summary>
internal enum DescriptionReceiver
{
    /// <summary>The subject of a TYPE clause (ISO §2023:13.18.57.4 GR1).</summary>
    TypeSubject,

    /// <summary>The subject of a SAME AS clause (§2023:13.18.49.4 GR1).</summary>
    SameAsSubject,

    /// <summary>A subordinate that either clause reproduces: it has "the same names, descriptions, and hierarchy" as the one it reproduces
    /// (§2023:13.18.57.4 GR2 a), §2023:13.18.49.4 GR2 a)).</summary>
    Member,

    /// <summary>A temporary the compiler makes, or a subordinate of one: a function's result (§2023:8.4.3.2.4 GR1, "the description, class,
    /// and category of the temporary data item is that specified by the description in the linkage section of the item specified in the
    /// RETURNING phrase"), an inline method invocation's (§2023:8.4.3.4.4 GR1), a property reference's, and the intermediate item of
    /// §2023:14.9.25.4 GR1.</summary>
    Temporary,
}

/// <summary>What becomes of one clause of a description that is handed on.</summary>
internal enum ClauseCarry
{
    /// <summary>The receiver has the clause, unless it writes one itself.</summary>
    Carried,

    /// <summary>The receiver has the clause, and the code that makes the receiver gives it: the structure of a subordinate (OCCURS and
    /// REDEFINES, whose names and registers belong to each copy), and EXTERNAL, which a type gives to the record and not to the entry.</summary>
    Composed,

    /// <summary>The receiver does not have the clause.</summary>
    Excluded,
}

/// <summary>
/// Which clauses of a data description travel to what receives it: one switch for each receiver, one arm for each clause of the general format
/// (<see cref="DataClauseKind"/>). A clause added to the general format does not compile until each receiver says what becomes of it.
/// <see cref="DescriptionCopier"/> carries the answers out.
/// <para>Both clauses that hand a description on state an EXCLUSION list, so a clause is carried unless the list names it or the entry it
/// would come from cannot write it. The lists are the same in every edition that has the clauses (TYPE: §2002:13.16.55.3 GR1,
/// §2014:13.18.57.3 GR1, §2023:13.18.57.4 GR1; SAME AS: §2002:13.16.47.3 GR1, §2014:13.18.49.3 GR1, §2023:13.18.49.4 GR1), but that the
/// COBOL-2002 list does not name CONSTANT RECORD, a clause COBOL-2002 does not have. So the rules take no edition.</para>
/// </summary>
internal static class DescriptionRuleSet
{
    /// <summary>Every clause of the general format, each once.</summary>
    internal static readonly ImmutableArray<DataClauseKind> Clauses =
        [.. Enum.GetValues<DataClauseKind>().Where(static kind => kind is not (DataClauseKind.None or DataClauseKind.Unrecognized))];

    /// <summary>What becomes of the clause <paramref name="kind"/> of a description that <paramref name="receiver"/> receives.</summary>
    internal static ClauseCarry CarryOf(DescriptionReceiver receiver, DataClauseKind kind) => receiver switch
    {
        DescriptionReceiver.TypeSubject => OntoTypeSubject(kind),
        DescriptionReceiver.SameAsSubject => OntoSameAsSubject(kind),
        DescriptionReceiver.Member => OntoMember(kind),
        DescriptionReceiver.Temporary => OntoTemporary(kind),
    };

    /// <summary>§2023:13.18.57.4 GR1: "as though the data description identified by type-name-1 had been coded in place of the TYPE clause,
    /// excluding the level-number, name, alignment, and the GLOBAL, SELECT WHEN, and TYPEDEF clauses specified for type-name-1".</summary>
    private static ClauseCarry OntoTypeSubject(DataClauseKind kind) => kind switch
    {
        // Named by the rule. SYNCHRONIZED and ALIGNED are its "alignment"; GR2 d) aligns a group subject "as though it were a level 1 item".
        DataClauseKind.Synchronized or DataClauseKind.Aligned
            or DataClauseKind.Global or DataClauseKind.SelectWhen or DataClauseKind.Typedef => ClauseCarry.Excluded,

        // A type declaration writes none: beside TYPEDEF, §2023:13.16.3 SR13 refuses CONSTANT RECORD and SR3 REDEFINES, and it is an entry of
        // level 1 (SR15), which has no OCCURS clause (§2023:13.18.38.3 SR1). A SAME AS clause is expanded before its entry is copied.
        DataClauseKind.ConstantRecord or DataClauseKind.Redefines or DataClauseKind.Occurs or DataClauseKind.SameAs => ClauseCarry.Excluded,

        // §2023:13.18.22.4 GR3: "the record descriptions in which it is specified are also external" (TypeExpansion.AcquireExternalFromType).
        DataClauseKind.External => ClauseCarry.Composed,

        DataClauseKind.Picture or DataClauseKind.Usage or DataClauseKind.GroupUsage or DataClauseKind.Sign
            or DataClauseKind.Value          // GR3: the subject's own is used when it writes one
            or DataClauseKind.Based          // GR4: the subject's own applies when it writes one
            or DataClauseKind.Type           // the identity of the type the declaration is itself described with
            or DataClauseKind.Justified or DataClauseKind.BlankWhenZero
            or DataClauseKind.AnyLength or DataClauseKind.DynamicLength
            or DataClauseKind.Property or DataClauseKind.Validation => ClauseCarry.Carried,

        DataClauseKind.None or DataClauseKind.Unrecognized => throw NoClause(kind),
    };

    /// <summary>§2023:13.18.49.4 GR1: "as though the data description identified by data-name-1 had been coded in place of the SAME AS
    /// clause, excluding the level-number, name, and the CONSTANT RECORD, EXTERNAL, GLOBAL, REDEFINES, and SELECT WHEN clauses specified for
    /// data-name-1".</summary>
    private static ClauseCarry OntoSameAsSubject(DataClauseKind kind) => kind switch
    {
        // Named by the rule.
        DataClauseKind.ConstantRecord or DataClauseKind.External or DataClauseKind.Global or DataClauseKind.Redefines
            or DataClauseKind.SelectWhen => ClauseCarry.Excluded,

        // Data-name-1 writes none: §2023:13.18.49.3 SR5 refuses OCCURS, and a type declaration is no data item (§2023:13.18.58.4 GR2). A SAME
        // AS clause is expanded before its entry is copied.
        DataClauseKind.Occurs or DataClauseKind.Typedef or DataClauseKind.SameAs => ClauseCarry.Excluded,

        DataClauseKind.Picture or DataClauseKind.Usage or DataClauseKind.GroupUsage or DataClauseKind.Sign or DataClauseKind.Value
            or DataClauseKind.Synchronized or DataClauseKind.Aligned   // this rule does not exclude alignment
            or DataClauseKind.Type                                     // the identity of the type data-name-1 is described with
            or DataClauseKind.Based or DataClauseKind.Justified or DataClauseKind.BlankWhenZero
            or DataClauseKind.AnyLength or DataClauseKind.DynamicLength
            or DataClauseKind.Property or DataClauseKind.Validation => ClauseCarry.Carried,

        DataClauseKind.None or DataClauseKind.Unrecognized => throw NoClause(kind),
    };

    /// <summary>§2023:13.18.57.4 GR2 a) and §2023:13.18.49.4 GR2 a): a reproduced subordinate has the same description, so its entry's clauses
    /// travel whole, alignment included.</summary>
    private static ClauseCarry OntoMember(DataClauseKind kind) => kind switch
    {
        DataClauseKind.Occurs or DataClauseKind.Redefines => ClauseCarry.Composed,

        // Only an entry of level 1 writes these (§2023:13.16.3 SR6 and SR15, §2023:13.18.22.3 SR1, §2023:13.18.51.3 SR1). A SAME AS clause is
        // expanded before its entry is copied.
        DataClauseKind.External or DataClauseKind.Global or DataClauseKind.ConstantRecord or DataClauseKind.Typedef
            or DataClauseKind.SelectWhen or DataClauseKind.SameAs => ClauseCarry.Excluded,

        DataClauseKind.Picture or DataClauseKind.Usage or DataClauseKind.GroupUsage or DataClauseKind.Sign or DataClauseKind.Value
            or DataClauseKind.Synchronized or DataClauseKind.Aligned or DataClauseKind.Type or DataClauseKind.Based
            or DataClauseKind.Justified or DataClauseKind.BlankWhenZero
            or DataClauseKind.AnyLength or DataClauseKind.DynamicLength
            or DataClauseKind.Property or DataClauseKind.Validation => ClauseCarry.Carried,

        DataClauseKind.None or DataClauseKind.Unrecognized => throw NoClause(kind),
    };

    /// <summary>The description of the model item, alignment included (it decides the slack bytes of a group), less the clauses that say what
    /// the model is in its program and not what a value of it is.</summary>
    private static ClauseCarry OntoTemporary(DataClauseKind kind) => kind switch
    {
        DataClauseKind.Occurs => ClauseCarry.Composed,

        // A subordinate that redefines another is left out whole, and its clause with it (CompilerTemps.CloneSubordinates).
        DataClauseKind.Redefines => ClauseCarry.Excluded,

        // The statement stores a temporary before anything reads it, so no initial value of one is seen, and the FROM subscripts of a table
        // VALUE would name a dimension its root does not have. It is the operand of no VALIDATE statement, no object data (§2023:13.18.42.3
        // SR1), storage and no template that waits for an address (§2023:13.18.5), no linkage item that takes its length from an argument
        // (§2023:13.18.2.3 SR2), and no record that another program, a file or a type could name.
        DataClauseKind.Value or DataClauseKind.Validation or DataClauseKind.Property or DataClauseKind.Based or DataClauseKind.AnyLength
            or DataClauseKind.External or DataClauseKind.Global or DataClauseKind.ConstantRecord or DataClauseKind.Typedef
            or DataClauseKind.SelectWhen or DataClauseKind.SameAs => ClauseCarry.Excluded,

        DataClauseKind.Picture or DataClauseKind.Usage or DataClauseKind.GroupUsage or DataClauseKind.Sign
            or DataClauseKind.Synchronized or DataClauseKind.Aligned or DataClauseKind.Type
            or DataClauseKind.Justified or DataClauseKind.BlankWhenZero or DataClauseKind.DynamicLength => ClauseCarry.Carried,

        DataClauseKind.None or DataClauseKind.Unrecognized => throw NoClause(kind),
    };

    /// <summary>The empty set and the parser's error production are not clauses.</summary>
    internal static UnreachableException NoClause(DataClauseKind kind) => new($"{kind} is no clause of a data description entry");
}
