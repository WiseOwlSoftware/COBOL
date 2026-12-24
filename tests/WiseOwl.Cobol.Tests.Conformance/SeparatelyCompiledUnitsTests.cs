// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Conformance.RecompiledModuleTests;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE SAME SOURCE UNITS MEAN THE SAME COMPILED TOGETHER OR APART (docs/manual/separately-compiled-units.md): what a unit names from another is what the external repository
/// holds of it (§2023:8.13), so no answer below depends on where a unit was compiled. Each case is compiled as one group and as one module a unit; both display the same. A run
/// unit may also mix units compiled at different editions: a description is the same at every edition, and a statement follows the edition of the unit that holds it.
/// </summary>
public sealed class SeparatelyCompiledUnitsTests
{
    private static string Returns(string name, string type, string statements) => $"""
        METHOD-ID. {name}.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R {type}.
        PROCEDURE DIVISION RETURNING R.
            {statements}
        END METHOD {name}.

        """;

    private static string Interface(string name, string methods, string inherits = "", string repository = "") => $"""
        IDENTIFICATION DIVISION.
        INTERFACE-ID. {name}{inherits}.
        {(repository.Length > 0 ? $"ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    {repository}." : "")}
        PROCEDURE DIVISION.
        {methods}
        END INTERFACE {name}.

        """;

    private const string PropertyOf = "DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 V PIC X(2) VALUE \"BV\" PROPERTY.";

    private static readonly (string, string) First = ("P9234A", Class("P9234A", "BASE", "CLASS BASE", Method("FA", "DISPLAY \"FA\"."), Method("MA", "DISPLAY \"MA\".")));

    private static readonly (string, string) Second = ("P9234B", Class("P9234B", "BASE", "CLASS BASE", Method("FB", "DISPLAY \"FB\"."),
        Method("MB", "DISPLAY \"MB\".") + Returns("RB", "PIC X(2)", "MOVE \"RB\" TO R."), data: PropertyOf));

    private static readonly (string, string) Both = ("P9234C", Class("P9234C", "P9234A P9234B", "CLASS P9234A CLASS P9234B", "", ""));

    private static readonly (string, string) Under = ("P9234D", Class("P9234D", "P9234C", "CLASS P9234C", "",
        Method("MB", "DISPLAY \"D\". INVOKE SUPER \"MB\".", " OVERRIDE")));

    private static readonly (string, string) Held = ("P9234H", """
        IDENTIFICATION DIVISION.
        CLASS-ID. P9234H INHERITS FROM BASE USING ELEM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE
            CLASS ELEM.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 E USAGE OBJECT REFERENCE ELEM.
        PROCEDURE DIVISION.
        METHOD-ID. PUT.
        DATA DIVISION.
        LINKAGE SECTION.
        01 P USAGE OBJECT REFERENCE ELEM.
        PROCEDURE DIVISION USING P.
            SET E TO P.
        END METHOD PUT.
        METHOD-ID. ASK.
        PROCEDURE DIVISION.
            INVOKE E "MB".
            INVOKE ELEM "FB".
            DISPLAY E :: "RB".
        END METHOD ASK.
        END OBJECT.
        END CLASS P9234H.

        """);

    private static readonly (string, string) Expanding = ("P9234X", Class("P9234X", "P9234A P9234E",
        "CLASS P9234A CLASS P9234C CLASS P9234H CLASS P9234E EXPANDS P9234H USING P9234C", "", ""));

    private static readonly (string, string) ExpandingAgain = ("P9234Y", Class("P9234Y", "P9234Z P9234X", "CLASS P9234Z CLASS P9234X", "", ""));

    private const string StrongGroup = "01 GT TYPEDEF STRONG.\n   05 G1 USAGE OBJECT REFERENCE BASE.\n   05 N1 PIC 9.\n";

    private static readonly (string, string)[] TwoPrototypes =
    [
        ("P9236K", Class("P9236K", "BASE", "CLASS BASE", "", Method("MK", "DISPLAY \"MK\"."))),
        ("P9236U", Interface("P9236U", Returns("SPEAK", "USAGE OBJECT REFERENCE", ""))),
        ("P9236I", Interface("P9236I", Returns("SPEAK", "USAGE OBJECT REFERENCE P9236K", ""), repository: "CLASS P9236K")),
        ("P9236M", Interface("P9236M", "", " INHERITS FROM P9236U P9236I", "INTERFACE P9236U INTERFACE P9236I")),
        ("P9236C", Class("P9236C", "BASE", "CLASS BASE CLASS P9236K INTERFACE P9236M", "",
            Returns("SPEAK", "USAGE OBJECT REFERENCE P9236K", "DISPLAY \"SPEAK\". INVOKE P9236K \"NEW\" RETURNING R."), " IMPLEMENTS P9236M.")),
    ];

    /// <summary>One case: its units, each a module of its own when they are compiled apart, the client, and what it displays.</summary>
    private sealed record Case((string Name, string Source)[] Units, string Client, string Displayed);

    private static readonly Dictionary<string, Case> Cases = new()
    {
        // The property's temporary item is of the group's type, whose object reference is described by the standard class.
        ["a property whose type is a strong group with a reference to BASE"] = new([("P9233Z", Class("P9233Z", "BASE", "CLASS BASE", "", """
            METHOD-ID. NEWV.
            PROCEDURE DIVISION.
                MOVE 4 TO N1 OF V.
            END METHOD NEWV.
            METHOD-ID. GET PROPERTY PV.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R TYPE GT.
            PROCEDURE DIVISION RETURNING R.
                MOVE V TO R.
            END METHOD.
            """, data: "DATA DIVISION.\nWORKING-STORAGE SECTION.\n" + StrongGroup + "01 V TYPE GT."))],
            Client("CLASS BASE CLASS P9233Z PROPERTY PV", StrongGroup + "01 O USAGE OBJECT REFERENCE P9233Z.\n01 X TYPE GT.", """
                INVOKE P9233Z "NEW" RETURNING O.
                INVOKE O "NEWV".
                MOVE 4 TO N1 OF X.
                IF PV OF O = X DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF.
                MOVE 5 TO N1 OF X.
                IF PV OF O = X DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF.
            """), "EQUAL|UNEQUAL"),

        // §2023:9.3.9: a subclass has the interface and implementation of "one or more classes", in its object and in its factory object.
        ["the methods, factory methods and properties of a second superclass"] = new([First, Second, Both],
            Client("CLASS P9234C PROPERTY V", "01 O USAGE OBJECT REFERENCE P9234C.\n01 U USAGE OBJECT REFERENCE.", """
                INVOKE P9234C "NEW" RETURNING O.
                INVOKE O "MA".
                INVOKE O "MB".
                INVOKE P9234C "FA".
                INVOKE P9234C "FB".
                DISPLAY O :: "RB".
                DISPLAY V OF O.
                MOVE "NV" TO V OF O.
                DISPLAY V OF O.
                SET U TO O.
                INVOKE U "MB".
            """), "MA|MB|FA|FB|RB|BV|NV|MB"),

        // §2023:8.4.3.8.4: SUPER reaches the inherited methods, those of the superclass's second superclass among them; and an object of a subclass is one of that class's.
        ["SUPER and a SET where the second superclass is another module's"] = new([First, Second, Both, Under],
            Client("CLASS P9234B CLASS P9234D", "01 O USAGE OBJECT REFERENCE P9234D.\n01 B USAGE OBJECT REFERENCE P9234B.", """
                INVOKE P9234D "NEW" RETURNING O.
                SET B TO O.
                INVOKE B "MB".
                INVOKE P9234D "FB".
            """), "D|MB|FB"),

        // §2023:9.3.12: an expansion "is treated in all respects the same as if it were a class that is not a parameterized class".
        ["an expansion that is a second superclass, and a class above it"] = new([First, Second, Both, Held, Expanding,
            ("P9234Z", Class("P9234Z", "BASE", "CLASS BASE", "", Method("MZ", "DISPLAY \"MZ\"."))), ExpandingAgain],
            Client("CLASS P9234C CLASS P9234X CLASS P9234Y", "01 O USAGE OBJECT REFERENCE P9234C.\n01 X USAGE OBJECT REFERENCE P9234X.\n01 Y USAGE OBJECT REFERENCE P9234Y.", """
                INVOKE P9234C "NEW" RETURNING O.
                INVOKE P9234X "NEW" RETURNING X.
                INVOKE X "PUT" USING O.
                INVOKE X "ASK".
                INVOKE X "MA".
                INVOKE P9234Y "NEW" RETURNING Y.
                INVOKE Y "PUT" USING O.
                INVOKE Y "ASK".
                INVOKE Y "MZ".
            """), "MB|FB|RB|MA|MB|FB|RB|MZ"),

        // A program names a class it does not use: "there shall be information in the external repository for the class" (§2023:12.3.8.3 SR6), a parameterized one too.
        ["a specifier of a parameterized class that nothing expands"] = new([Held], Client("CLASS P9234H", "", "    DISPLAY \"NAMED\"."), "NAMED"),

        // The prototype of the inheriting interface that conforms to the other one is the one the reference invokes.
        ["an interface that inherits two prototypes of a name with different returning classes"] = new(TwoPrototypes,
            Client("CLASS P9236C INTERFACE P9236M", "01 O USAGE OBJECT REFERENCE P9236C.\n01 MI USAGE OBJECT REFERENCE P9236M.\n01 U USAGE OBJECT REFERENCE.", """
                INVOKE P9236C "NEW" RETURNING O.
                SET MI TO O.
                INVOKE MI "SPEAK" RETURNING U.
                INVOKE U "MK".
            """), "SPEAK|MK"),

        // §2023:11.6.3 SR5: an interface has the property methods of the interfaces it inherits.
        ["a property of an inherited interface"] = new([
            ("P9234P", Interface("P9234P", """
                METHOD-ID. GET PROPERTY V.
                DATA DIVISION.
                LINKAGE SECTION.
                01 R PIC X(2).
                PROCEDURE DIVISION RETURNING R.
                END METHOD.
                METHOD-ID. SET PROPERTY V.
                DATA DIVISION.
                LINKAGE SECTION.
                01 L PIC X(2).
                PROCEDURE DIVISION USING L.
                END METHOD.
                """)),
            ("P9234Q", Interface("P9234Q", "", " INHERITS FROM P9234P", "INTERFACE P9234P")),
            ("P9234R", Class("P9234R", "BASE", "CLASS BASE INTERFACE P9234Q", "", "", " IMPLEMENTS P9234Q.", data: PropertyOf))],
            Client("CLASS P9234R INTERFACE P9234Q PROPERTY V", "01 O USAGE OBJECT REFERENCE P9234R.\n01 QI USAGE OBJECT REFERENCE P9234Q.", """
                INVOKE P9234R "NEW" RETURNING O.
                SET QI TO O.
                DISPLAY V OF QI.
                MOVE "NV" TO V OF QI.
                DISPLAY V OF QI.
            """), "BV|NV"),

        // §2023:12.3.8.4 GR6: a class of the group, or of the external repository, that is externalized BASE is the one the specifier names; the standard class answers when there is none.
        ["a class of the user's named BASE"] = new([("BASE", """
            IDENTIFICATION DIVISION.
            CLASS-ID. BASE.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. HELLO.
            PROCEDURE DIVISION.
                DISPLAY "THE USER'S".
            END METHOD HELLO.
            END FACTORY.
            END CLASS BASE.

            """), ("P9237S", Class("P9237S", "BASE", "CLASS BASE", "", ""))], Client("CLASS P9237S", "", "    INVOKE P9237S \"HELLO\"."), "THE USER'S"),
    };

    public static TheoryData<string, int, BackendId> Runs()
    {
        var runs = new TheoryData<string, int, BackendId>();
        foreach (string name in Cases.Keys)
        {
            runs.Add(name, 2002, BackendId.CSharp);
            runs.Add(name, 2023, BackendId.CSharp);
            runs.Add(name, 2023, BackendId.CilCecil);
            runs.Add(name, 2023, BackendId.CilSrm);
        }
        return runs;
    }

    [Theory]
    [MemberData(nameof(Runs))]
    public void TheUnits_MeanTheSame_InOneGroupAndApart(string name, int edition, BackendId backend)
    {
        var c = Cases[name];
        foreach (bool apart in (bool[])[false, true])
        {
            string dir = ScratchDirectory.Create("separate-units");
            try
            {
                if (apart)
                    foreach (var (unit, source) in c.Units) NonCobolElement.CompileCobol(dir, unit, source, edition, backend: backend, definitions: true);
                NonCobolElement.CompileCobol(dir, Program, (apart ? "" : string.Concat(c.Units.Select(u => u.Source))) + c.Client, edition, backend: backend, definitions: true);
                Assert.Equal((0, $"START|{c.Displayed}|END 0001", ""), Run(dir));
            }
            finally { ScratchDirectory.Remove(dir); }
        }
    }

    private static string Takes(string data, string type) => Class("P9238C", "BASE", "CLASS BASE", "", $"""
        METHOD-ID. TAKE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 L {type}.
        PROCEDURE DIVISION USING L.
            DISPLAY "TAKEN".
        END METHOD TAKE.
        """, data: "DATA DIVISION.\nWORKING-STORAGE SECTION.\n" + data);

    private const string StrongRecord = "01 T TYPEDEF STRONG.\n   05 T1 PIC X(2).\n";

    public static TheoryData<int, int, BackendId> EditionPairs()
    {
        var pairs = new TheoryData<int, int, BackendId>();
        int[] editions = [2002, 2014, 2023];
        foreach (int ofClass in editions)
            foreach (int ofProgram in editions)
                pairs.Add(ofClass, ofProgram, ofClass == ofProgram ? BackendId.CSharp : ofClass < ofProgram ? BackendId.CilCecil : BackendId.CilSrm);
        return pairs;
    }

    /// <summary>Two strongly typed group items are "of the same type when their type definitions are equivalent" (§2023:8.8.4.2.12), whatever edition each unit was compiled at.</summary>
    [Theory]
    [MemberData(nameof(EditionPairs))]
    public void AStrongGroup_IsOfOneType_WhateverEditionDescribedIt(int ofClass, int ofProgram, BackendId backend)
    {
        var (exit, displayed) = Mixed(Takes(StrongRecord, "TYPE T"), ofClass, Client("CLASS P9238C", StrongRecord + "01 S TYPE T.\n01 U USAGE OBJECT REFERENCE.",
            "    INVOKE P9238C \"NEW\" RETURNING U.\n    INVOKE U \"TAKE\" USING S."), ofProgram, backend);
        Assert.Equal((0, "START|TAKEN|END 0001"), (exit, displayed));
    }

    /// <summary>An INVOKE through a universal reference with too few arguments follows the edition of the unit that holds it, whatever the class's is: at 2014 and 2023 no method
    /// matches, which sets EC-OO-METHOD in the program (§2023:14.9.23.4 GR7b; §2014:14.9.22.3 GR7b); at 2002 the method is found by its name and does not conform, which ends the
    /// run unit, the exception condition being one of the method and not of the statement (§2002:14.8.22.3 GR7c, §2002:14.7.1).</summary>
    [Theory]
    [MemberData(nameof(EditionPairs))]
    public void ANonconformingInvocation_IsWhatTheEditionOfTheInvokeSaysItIs(int ofClass, int ofProgram, BackendId backend)
    {
        var (exit, displayed) = Mixed(Takes("01 W PIC X.", "PIC X(2)"), ofClass, Client("CLASS P9238C", "01 U USAGE OBJECT REFERENCE.",
            "    INVOKE P9238C \"NEW\" RETURNING U.\n    INVOKE U \"TAKE\"."), ofProgram, backend);
        Assert.Equal((ofProgram is not 2002, ofProgram is 2002 ? "START" : "START|EC-OO-METHOD|END 0001"), (exit is 0, displayed));
    }

    private static (int Exit, string Displayed) Mixed(string cls, int ofClass, string program, int ofProgram, BackendId backend)
    {
        string dir = ScratchDirectory.Create("mixed-editions");
        try
        {
            NonCobolElement.CompileCobol(dir, "P9238C", cls, ofClass, backend: backend);
            NonCobolElement.CompileCobol(dir, Program, program, ofProgram, backend: backend);
            var (exit, displayed, _) = Run(dir);
            return (exit, displayed);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
