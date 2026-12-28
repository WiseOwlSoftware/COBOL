// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A METHOD THAT THE DEPLOYED MODULE OF ITS CLASS DOES NOT HAVE (ISO §2023:14.9.23.4 GR7b; §2014:14.9.22.3 GR7b; §2002:14.8.22.3 GR7b): "If the method is not found or the
/// resources necessary to execute the method are not available, the EC-OO-METHOD exception condition is set to exist", which is a property of the execution of the INVOKE. The
/// class's module is there and is not the one the client was compiled with: it was compiled again from another source, or its file is damaged. Every case compiles its modules,
/// runs them, changes a module and runs the client again, which is not compiled again (DESIGN-external-repository §15.4). The condition is raised for a method that is gone and for a damaged file, the
/// resources this implementation checks (docs/CONFORMANCE.md DOC-A.1-102). A class that is no longer what the client was compiled with in another way ends the run unit with the reason.
/// </summary>
public sealed class RecompiledModuleTests
{
    internal static string Class(string name, string inherits, string repository, string factory, string objectHalf, string implements = "", string final = "", string data = "") => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. {name}{final} INHERITS FROM {inherits}.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            {repository}.
        FACTORY.
        PROCEDURE DIVISION.
        {factory}
        END FACTORY.
        OBJECT.{implements}
        {data}
        PROCEDURE DIVISION.
        {objectHalf}
        END OBJECT.
        END CLASS {name}.

        """;

    private static string Returning(string name, string statements, string picture = "9(4)") => $"""
        METHOD-ID. {name}.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC {picture}.
        PROCEDURE DIVISION RETURNING R.
            {statements}
        END METHOD {name}.

        """;

    internal static string Method(string name, string statements, string attributes = "") => $"""
        METHOD-ID. {name}{attributes}.
        PROCEDURE DIVISION.
            {statements}
        END METHOD {name}.

        """;

    private const string PropertyP = "DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 P PIC 9(4) PROPERTY VALUE 3.";

    private static readonly string ClassK = K();

    private static string K(string factory = "", string show = "", string data = PropertyP, string final = "", string name = "K") => Class(name, "BASE", "CLASS BASE",
        factory.Length > 0 ? factory : Returning("NEXTNO", "MOVE 6 TO R.") + Returning("SECONDNO", "MOVE 7 TO R."),
        show.Length > 0 ? show : Method("SHOW", "DISPLAY \"K\"."), final: final, data: data);

    private static readonly string ClassS = S("K", "CLASS K", Method("SHOW", "INVOKE SUPER \"SHOW\". DISPLAY \"S\".", " OVERRIDE"));

    private static string S(string inherits, string repository, string show) => Class("S", inherits, repository, Returning("OWNNO", "MOVE 8 TO R."), show);

    private static string InterfaceI(string more = "") => $"""
        IDENTIFICATION DIVISION.
        INTERFACE-ID. I.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
        END METHOD SHOW.
        {more}
        END INTERFACE I.

        """;

    private static string C(bool implements) => Class("C", "BASE", implements ? "CLASS BASE INTERFACE I" : "CLASS BASE", "", Method("SHOW", "DISPLAY \"C\"."), implements ? " IMPLEMENTS I." : "");

    internal const string Program = "P8495C";

    /// <summary>A program whose USE procedure names the condition and resumes with the next statement, after the definitions <paramref name="own"/> of its own module.</summary>
    internal static string Client(string repository, string data, string procedure, string own = "") => $"""
        >>TURN EC-OO CHECKING ON
        {own}
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {Program}.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            {repository}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9(4) VALUE 1.
        01 STAT PIC X(12).
        {data}
        PROCEDURE DIVISION.
        DECLARATIVES.
        D SECTION.
            USE AFTER EXCEPTION CONDITION EC-OO.
        D-P.
            MOVE FUNCTION EXCEPTION-STATUS TO STAT.
            DISPLAY STAT.
            RESUME AT NEXT STATEMENT.
        END DECLARATIVES.
        M SECTION.
        M-P.
            DISPLAY "START".
        {procedure}
            DISPLAY "END " A.
            STOP RUN.
        END PROGRAM {Program}.
        """;

    private const string Damaged = "";

    /// <summary>One case: the modules in the order they are compiled, the client, what it displays with them, the modules as they are deployed afterwards
    /// (<see cref="Damaged"/> for a file that is no assembly), and what the same client displays then.</summary>
    private sealed record Case((string Name, string Source)[] Modules, string Client, string Complete, (string Name, string Source)[] Changed, string Displayed);

    private static readonly Dictionary<string, Case> Cases = new()
    {
        ["the method is gone"] = new([("P8495K", ClassK)], Client("CLASS K", "", """
                INVOKE K "NEXTNO" RETURNING A.
                DISPLAY "BETWEEN".
                MOVE K :: "NEXTNO" TO A.
                INVOKE K "SECONDNO" RETURNING A.
            """), "BETWEEN|END 0007", [("P8495K", K(Returning("OTHERNO", "MOVE 5 TO R.") + Returning("SECONDNO", "MOVE 9 TO R.")))],
            "EC-OO-METHOD|BETWEEN|EC-OO-METHOD|END 0009"),

        ["the returning item has another description"] = new([("P8495K", ClassK)], Client("CLASS K", "", "    INVOKE K \"NEXTNO\" RETURNING A."), "END 0006",
            [("P8495K", K(Returning("NEXTNO", "MOVE \"AB\" TO R.", "X(4)")))], "EC-OO-METHOD|END 0001"),

        // BY REFERENCE: the argument keeps its value, because no method is executed.
        ["the formal parameter has another description"] = new([("P8495K", Taking("X(5)", "MOVE \"zz\" TO X."))], Client("CLASS K", "01 O OBJECT REFERENCE K.\n01 X PIC X(5) VALUE \"ab\".", """
                INVOKE K "NEW" RETURNING O.
                INVOKE O "TAKE" USING X.
                DISPLAY X.
            """), "zz|END 0001", [("P8495K", Taking("9(5) COMP-5", "MOVE 1 TO X."))], "EC-OO-METHOD|ab|END 0001"),

        ["the method of an object is gone"] = new([("P8495K", ClassK)], Client("CLASS K", "01 O OBJECT REFERENCE K.\n01 U OBJECT REFERENCE.", """
                INVOKE K "NEW" RETURNING O.
                INVOKE O "SHOW".
                SET U TO O.
                INVOKE U "SHOW".
                INVOKE U AS K "SHOW".
            """), "K|K|K|END 0001", [("P8495K", K(show: Method("DISPLAYIT", "DISPLAY \"K2\".")))], "EC-OO-METHOD|EC-OO-METHOD|EC-OO-METHOD|END 0001"),

        ["the property is gone"] = new([("P8495K", ClassK)], Client("CLASS K PROPERTY P", "01 O OBJECT REFERENCE K.", """
                INVOKE K "NEW" RETURNING O.
                MOVE P OF O TO A.
                MOVE 5 TO P OF O.
                DISPLAY "BETWEEN".
            """), "BETWEEN|END 0003", [("P8495K", K(data: PropertyP.Replace(" PROPERTY", "")))], "EC-OO-METHOD|EC-OO-METHOD|BETWEEN|END 0001"),

        ["the property has no SET method any more"] = new([("P8495K", ClassK)], Client("CLASS K PROPERTY P", "01 O OBJECT REFERENCE K.", """
                INVOKE K "NEW" RETURNING O.
                MOVE 5 TO P OF O.
                MOVE P OF O TO A.
            """), "END 0005", [("P8495K", K(data: PropertyP.Replace("PROPERTY", "PROPERTY WITH NO SET")))], "EC-OO-METHOD|END 0003"),

        // The object an inner invocation returns is the operand of the outer one, in an arithmetic expression.
        ["the method of an operand's operand is gone"] = new(
            [("P8495K", K(show: Returning("VAL", "MOVE 4 TO R."))), ("P8495F", Class("F", "BASE", "CLASS BASE CLASS K", """
                METHOD-ID. MAKE.
                DATA DIVISION.
                LINKAGE SECTION.
                01 R OBJECT REFERENCE K.
                PROCEDURE DIVISION RETURNING R.
                    INVOKE K "NEW" RETURNING R.
                END METHOD MAKE.
                """, ""))], Client("CLASS K CLASS F", "", """
                COMPUTE A = 1 + F :: "MAKE" :: "VAL".
                DISPLAY A.
                IF F :: "MAKE" :: "VAL" = 4 DISPLAY "FOUR" END-IF.
            """), "0005|FOUR|END 0005", [("P8495K", K(show: Returning("ANOTHER", "MOVE 4 TO R.")))], "EC-OO-METHOD|0001|EC-OO-METHOD|END 0001"),

        ["the file is damaged"] = new([("P8495K", ClassK)], Client("CLASS K", "01 O OBJECT REFERENCE K.", """
                IF O = NULL DISPLAY "NULL" END-IF.
                INVOKE K "NEXTNO" RETURNING A.
                INVOKE K "NEW" RETURNING O.
                INVOKE O "SHOW".
            """), "NULL|K|END 0006", [("P8495K", Damaged)], "NULL|EC-OO-METHOD|EC-OO-METHOD|EC-OO-NULL|END 0001"),

        ["the class no longer implements an interface the client does not use it by"] = new([("P8495I", InterfaceI()), ("P8495D", C(true))], Client("CLASS C INTERFACE I",
            "01 X OBJECT REFERENCE C.\n01 Y OBJECT REFERENCE I.", """
                INVOKE C "NEW" RETURNING X.
                INVOKE X "SHOW".
                IF Y = NULL DISPLAY "NULL" END-IF.
            """), "C|NULL|END 0001", [("P8495D", C(false))], "C|NULL|END 0001"),

        // The search for a method begins in the class of the object (§2023:9.3.6), whichever class had it when the client was compiled.
        ["the method is defined in the class and no longer in its superclass"] = new([("P8495K", K(show: Method("SHOW", "DISPLAY \"K\".") + MovingTake("k"))), ("P8495S", S("K", "CLASS K", Method("OWN", "DISPLAY \"OWN\".")))],
            Client("CLASS K CLASS S", "01 X OBJECT REFERENCE S.\n01 U OBJECT REFERENCE.\n01 T PIC X(5) VALUE \"ab\".", """
                INVOKE S "NEXTNO" RETURNING A.
                DISPLAY A.
                INVOKE S "NEW" RETURNING X.
                INVOKE X "SHOW".
                SET U TO X.
                INVOKE U "SHOW".
                INVOKE X "TAKE" USING T RETURNING A.
                DISPLAY T.
            """), "0006|K|K|k|END 0003", [("P8495K", K(Returning("SECONDNO", "MOVE 7 TO R."), Method("ANOTHER", "DISPLAY \"K\"."))),
                ("P8495S", Class("S", "K", "CLASS K", Returning("NEXTNO", "MOVE 9 TO R."), Method("SHOW", "DISPLAY \"S\".") + MovingTake("s")))], "0009|S|S|s|END 0003"),

        // X names K and has one factory object in the run unit (§2023:8.6.4), whichever program invokes it and whatever each names besides.
        ["the class that a class of two programs names is damaged"] = new([("P8495K", ClassK), ("P8495X", """
            IDENTIFICATION DIVISION.
            CLASS-ID. X INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE CLASS K.
            FACTORY.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CNT PIC 9(4) VALUE 0.
            01 KEEP OBJECT REFERENCE K.
            PROCEDURE DIVISION.
            METHOD-ID. COUNTUP.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R PIC 9(4).
            PROCEDURE DIVISION RETURNING R.
                ADD 1 TO CNT.
                MOVE CNT TO R.
            END METHOD COUNTUP.
            END FACTORY.
            END CLASS X.
            """), ("P8495P", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. P8495P.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS K CLASS X.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A PIC 9(4).
            01 O OBJECT REFERENCE K.
            PROCEDURE DIVISION.
                INVOKE X "COUNTUP" RETURNING A.
                DISPLAY "P " A.
                IF O = NULL DISPLAY "NULL" END-IF.
                GOBACK.
            END PROGRAM P8495P.
            """)], Client("CLASS X", "", """
                INVOKE X "COUNTUP" RETURNING A.
                CALL "P8495P".
                CANCEL "P8495P".
                INVOKE X "COUNTUP" RETURNING A.
            """), "P 0002|NULL|END 0003", [("P8495K", Damaged)], "P 0002|NULL|END 0003"),

        ["a recursive method invokes a method that is gone"] = new([("P8495K", ClassK), ("P8495R", ">>TURN EC-OO CHECKING ON\n" + Class("R", "BASE", "CLASS BASE CLASS K", """
            METHOD-ID. GODOWN.
            DATA DIVISION.
            LINKAGE SECTION.
            01 N PIC 9(4).
            PROCEDURE DIVISION USING N.
            DECLARATIVES.
            E SECTION.
                USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
            E-P.
                DISPLAY "IN R " FUNCTION EXCEPTION-STATUS.
                RESUME AT NEXT STATEMENT.
            END DECLARATIVES.
            M SECTION.
            M-P.
                ADD 1 TO N.
                IF N < 4 INVOKE SELF "GODOWN" USING N ELSE INVOKE K "NEXTNO" RETURNING N END-IF.
                DISPLAY N.
            END METHOD GODOWN.
            """, ""))], Client("CLASS R CLASS K", "", "    INVOKE R \"GODOWN\" USING A.\n    INVOKE K \"NEXTNO\" RETURNING A."), "0006|0006|0006|END 0006",
            [("P8495K", K(Returning("OTHERNO", "MOVE 5 TO R.")))], "IN R EC-OO-METHOD|0004|0004|0004|EC-OO-METHOD|END 0004"),

        ["an exception object is of a class whose method is gone"] = new([("P8495K", ClassK)], Client("CLASS K", "01 O OBJECT REFERENCE K.", """
                INVOKE K "NEW" RETURNING O.
                RAISE O.
                INVOKE O "SHOW".
            """).Replace("END DECLARATIVES.", "OBJ SECTION.\n    USE AFTER EXCEPTION OBJECT K.\nOBJ-P.\n    DISPLAY \"RAISED\".\n    RESUME AT NEXT STATEMENT.\nEND DECLARATIVES."),
            "RAISED|K|END 0001", [("P8495K", K(show: Method("ANOTHER", "DISPLAY \"K2\".")))], "RAISED|EC-OO-METHOD|END 0001"),

        ["an exception object is of a damaged class"] = new([("P8495K", ClassK)], Client("CLASS K", "01 O OBJECT REFERENCE K.", """
                INVOKE K "NEW" RETURNING O.
                IF O NOT = NULL RAISE O END-IF.
            """).Replace("END DECLARATIVES.", "OBJ SECTION.\n    USE AFTER EXCEPTION OBJECT K.\nOBJ-P.\n    DISPLAY \"RAISED\".\n    RESUME AT NEXT STATEMENT.\nEND DECLARATIVES."),
            "RAISED|END 0001", [("P8495K", Damaged)], "EC-OO-METHOD|END 0001"),

        // The search for a method begins in the class of the object and goes on above it (§2023:9.3.6), and neither statement needs K, which defined the method when the client was compiled.
        ["the class no longer inherits from the superclass that defined the method, and defines it"] = new([("P8495K", ClassK), ("P8495S", S("K", "CLASS K", Method("OWN", "DISPLAY \"OWN\".")))],
            Client("CLASS S CLASS T", "01 X OBJECT REFERENCE S.\n01 Z OBJECT REFERENCE T.", """
                INVOKE S "NEW" RETURNING X.
                INVOKE X "SHOW".
                INVOKE X "OWN".
                INVOKE T "NEW" RETURNING Z.
                INVOKE Z "SHOW".
                INVOKE S "NEXTNO" RETURNING A.
            """, Class("T", "S", "CLASS S", "", Method("OWN", "DISPLAY \"T\".", " OVERRIDE"))), "K|OWN|K|END 0006",
            [("P8495S", S("BASE", "CLASS BASE", Method("SHOW", "DISPLAY \"S\".") + Method("OWN", "DISPLAY \"OWN\".")))], "S|OWN|S|EC-OO-METHOD|END 0001"),

        // Nothing invokes the prototype that the class does not have.
        ["the interface that a class implements has a method more"] = new([("P8495I", InterfaceI())], Client("CLASS C INTERFACE I", "01 X OBJECT REFERENCE C.\n01 Y OBJECT REFERENCE I.", """
                INVOKE C "NEW" RETURNING X.
                SET Y TO X.
                INVOKE Y "SHOW".
            """, C(true)), "C|END 0001", [("P8495I", InterfaceI("METHOD-ID. MORE.\nPROCEDURE DIVISION.\nEND METHOD MORE."))], "C|END 0001"),

        ["the superclass has lost a method that is invoked and one that is not"] = new([("P8495K", K(show: Method("SHOW", "DISPLAY \"K\".") + Method("OTHERWAY", "DISPLAY \"O\"."))),
                ("P8495S", S("K", "CLASS K", Method("OWN", "DISPLAY \"OWN\".")))], Client("CLASS S", "01 X OBJECT REFERENCE S.", """
                INVOKE S "NEW" RETURNING X.
                INVOKE X "OWN".
                INVOKE X "SHOW".
                INVOKE S "OWNNO" RETURNING A.
            """), "OWN|K|END 0008", [("P8495K", K(Returning("NEXTNO", "MOVE 6 TO R."), Method("ANOTHER", "DISPLAY \"K\".")))], "OWN|EC-OO-METHOD|END 0008"),

        ["the class a called program names is damaged"] = new([("P8495K", ClassK), ("P8495P", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. P8495P.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS K.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O OBJECT REFERENCE K.
            PROCEDURE DIVISION.
                IF O = NULL DISPLAY "CALLED" ELSE INVOKE O "SHOW" END-IF.
                GOBACK.
            END PROGRAM P8495P.
            """)], Client("CLASS BASE", "", "    CALL \"P8495P\" ON EXCEPTION DISPLAY \"NOT CALLED\" END-CALL."), "CALLED|END 0001", [("P8495K", Damaged)], "CALLED|END 0001"),
    };

    /// <summary>A class that is there and is no longer what the client was compiled with: what the client displays before the run unit ends, and what the report of the ending says. When the CLR cannot
    /// load the class, no statement of the program that names it is executed; when the class does not conform, the statement that converts its object ends the run unit.</summary>
    private static readonly Dictionary<string, (Case Case, string Reason)> Mismatches = new()
    {
        ["the class is gone"] = (new([("P8495K", ClassK)], Client("CLASS K", "01 O OBJECT REFERENCE K.", """
                IF O = NULL DISPLAY "NULL" END-IF.
                INVOKE K "NEXTNO" RETURNING A.
                INVOKE K "NEW" RETURNING O.
                INVOKE O "SHOW".
            """), "NULL|K|END 0006", [("P8495K", K(name: "ANOTHER"))], ""), "Could not load type 'Cobol.P8495K."),

        ["one class of two is gone"] = (new([("P8495K", ClassK + K(name: "L"))], Client("CLASS K CLASS L", "01 O OBJECT REFERENCE K.\n01 Q OBJECT REFERENCE L.", """
                INVOKE L "SECONDNO" RETURNING A.
                INVOKE L "NEW" RETURNING Q.
                INVOKE Q "SHOW".
                INVOKE K "NEXTNO" RETURNING A.
                INVOKE K "NEW" RETURNING O.
                IF O = NULL DISPLAY "NULL" END-IF.
            """), "K|END 0006", [("P8495K", K(name: "ANOTHER") + K(name: "L"))], ""), "Could not load type 'Cobol.P8495K."),

        ["the class no longer implements the interface"] = (new([("P8495I", InterfaceI()), ("P8495D", C(true))], Client("CLASS C INTERFACE I", "01 X OBJECT REFERENCE C.\n01 Y OBJECT REFERENCE I.", """
                INVOKE C "NEW" RETURNING X.
                SET Y TO X.
                INVOKE Y "SHOW".
            """), "C|END 0001", [("P8495D", C(false))], "START"), "the class 'C' of the deployed module 'P8495D' does not inherit from or implement 'I' of the module 'P8495I'"),

        // Nothing the client does rests on the interface, so its methods are executed.
        ["the class no longer inherits from the superclass"] = (new([("P8495K", ClassK), ("P8495S", ClassS)], Client("CLASS K CLASS S", "01 X OBJECT REFERENCE S.\n01 Y OBJECT REFERENCE K.", """
                INVOKE S "NEW" RETURNING X.
                SET Y TO X.
                INVOKE Y "SHOW".
                INVOKE K "NEXTNO" RETURNING A.
            """), "K|S|END 0006", [("P8495S", S("BASE", "CLASS BASE", Method("SHOW", "DISPLAY \"S\".")))], "START"), "the class 'S' of the deployed module 'P8495S' does not inherit from or implement 'K' of the module 'P8495K'"),

        // T inherits from K through S, so it no longer does either.
        ["the superclass of a class of the client's module no longer inherits from its superclass"] = (new([("P8495K", ClassK), ("P8495S", ClassS)],
            Client("CLASS K CLASS T", "01 X OBJECT REFERENCE T.\n01 Y OBJECT REFERENCE K.", """
                INVOKE T "NEW" RETURNING X.
                SET Y TO X.
                INVOKE Y "SHOW".
            """, Class("T", "S", "CLASS S", "", Method("OWN", "DISPLAY \"T\"."))), "K|S|END 0001", [("P8495S", S("BASE", "CLASS BASE", Method("SHOW", "DISPLAY \"S\".")))], "START"),
            "the class 'T' of the deployed module 'P8495C' does not inherit from or implement 'K' of the module 'P8495K'"),

        ["the superclass is FINAL"] = (new([("P8495K", ClassK), ("P8495S", ClassS)], Client("CLASS K CLASS S", "01 X OBJECT REFERENCE S.", """
                INVOKE K "NEXTNO" RETURNING A.
                INVOKE S "NEW" RETURNING X.
                INVOKE S "OWNNO" RETURNING A.
                IF X = NULL DISPLAY "NULL" ELSE INVOKE X "SHOW" END-IF.
            """), "K|S|END 0008", [("P8495K", K(final: " IS FINAL"))], ""), "Could not load type 'Cobol.P8495"),

        ["the superclass of a class of the client's module is FINAL"] = (new([("P8495K", ClassK)], Client("CLASS S", "01 X OBJECT REFERENCE S.", """
                INVOKE S "NEW" RETURNING X.
                IF X = NULL DISPLAY "NULL" ELSE INVOKE X "SHOW" END-IF.
            """, ClassS), "K|S|END 0001", [("P8495K", K(final: " IS FINAL"))], ""), "Could not load type 'Cobol.P8495"),

        ["the method that a class of the client's module overrides is FINAL"] = (new([("P8495K", ClassK)], Client("CLASS S", "01 X OBJECT REFERENCE S.", """
                INVOKE S "NEW" RETURNING X.
                IF X = NULL DISPLAY "NULL" ELSE INVOKE X "SHOW" END-IF.
            """, ClassS), "K|S|END 0001", [("P8495K", K(show: Method("SHOW", "DISPLAY \"K\".", " IS FINAL")))], "START"), "Cobol.P8495"),
    };

    private static string MovingTake(string text) => $"""
        METHOD-ID. TAKE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC X(5).
        01 R PIC 9(4).
        PROCEDURE DIVISION USING X RETURNING R.
            MOVE "{text}" TO X.
            MOVE 3 TO R.
        END METHOD TAKE.

        """;

    private static string Taking(string picture, string statements) => K(show: $"""
        METHOD-ID. TAKE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC {picture}.
        PROCEDURE DIVISION USING X.
            {statements}
        END METHOD TAKE.
        """);

    public static TheoryData<string, int, BackendId> Runs() => RunsOf(Cases.Keys);

    public static TheoryData<string, int, BackendId> MismatchRuns() => RunsOf(Mismatches.Keys);

    private static TheoryData<string, int, BackendId> RunsOf(IEnumerable<string> names)
    {
        var runs = new TheoryData<string, int, BackendId>();
        foreach (string name in names)
        {
            runs.Add(name, 2002, BackendId.CSharp);
            runs.Add(name, 2014, BackendId.CilCecil);
            runs.Add(name, 2023, BackendId.CilSrm);
            runs.Add(name, 2023, BackendId.CSharp);
        }
        return runs;
    }

    internal static (int exitCode, string stdout, string stderr) Run(string dir)
    {
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, Program + ".dll"), dir);
        return (exit, string.Join('|', stdout.ReplaceLineEndings("\n").TrimEnd('\n').Split('\n').Select(l => l.TrimEnd())), stderr);
    }

    internal static void Deploy(string dir, IEnumerable<(string Name, string Source)> modules, int edition, BackendId backend)
    {
        foreach (var (name, source) in modules)
            if (source == Damaged) File.WriteAllText(Path.Combine(dir, name + ".dll"), "not an assembly");
            else NonCobolElement.CompileCobol(dir, name, source, edition, backend: backend);
    }

    [Theory]
    [MemberData(nameof(Runs))]
    public void TheStatementThatNeedsTheMethod_RaisesTheCondition_AndTheOthersAreExecuted(string name, int edition, BackendId backend)
    {
        var c = Cases[name];
        string dir = ScratchDirectory.Create("recompiled");
        try
        {
            Deploy(dir, [.. c.Modules, (Program, c.Client)], edition, backend);
            Assert.Equal((0, "START|" + c.Complete, ""), Run(dir));
            Deploy(dir, c.Changed, edition, backend);
            Assert.Equal((0, "START|" + c.Displayed, ""), Run(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]
    [MemberData(nameof(MismatchRuns))]
    public void AClassThatIsAnotherNow_EndsTheRunUnit_AndTheReasonNamesTheModule(string name, int edition, BackendId backend)
    {
        var (c, reason) = Mismatches[name];
        string dir = ScratchDirectory.Create("recompiled-other");
        try
        {
            Deploy(dir, [.. c.Modules, (Program, c.Client)], edition, backend);
            Assert.Equal((0, "START|" + c.Complete, ""), Run(dir));
            Deploy(dir, c.Changed, edition, backend);
            var (exit, stdout, stderr) = Run(dir);
            Assert.Equal((1, c.Displayed), (exit, stdout));
            Assert.StartsWith("abnormal run-unit termination: ", stderr, StringComparison.Ordinal);
            Assert.Contains(reason, stderr, StringComparison.Ordinal);
            Assert.DoesNotContain("Unhandled exception", stderr, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Whether a class can run is not a question of which program names its damaged or absent superclass first: the class is compiled whole and its superclass's stand-in was made for every
    /// module there is. The second program names a class nothing had named when the stand-in was made.</summary>
    [Theory]
    [InlineData(BackendId.CSharp, true)]
    [InlineData(BackendId.CSharp, false)]
    [InlineData(BackendId.CilCecil, true)]
    [InlineData(BackendId.CilCecil, false)]
    [InlineData(BackendId.CilSrm, true)]
    [InlineData(BackendId.CilSrm, false)]
    public void ASubclassOfAClassThatIsNotAvailable_IsNamedInAnyOrder(BackendId backend, bool damaged)
    {
        static string Called(string id, string cls) => $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {id}.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS {cls}.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 F OBJECT REFERENCE FACTORY OF {cls}.
            01 O OBJECT REFERENCE {cls}.
            01 A PIC 9(4).
            PROCEDURE DIVISION.
                IF F = NULL DISPLAY "{id}" END-IF.
                IF F NOT = NULL INVOKE F "NEXTNO" RETURNING A END-IF.
                IF O NOT = NULL INVOKE O "SHOW" END-IF.
                GOBACK.
            END PROGRAM {id}.
            """;
        string dir = ScratchDirectory.Create("recompiled-stand-in-order");
        try
        {
            Deploy(dir, [("P8495K", ClassK), ("P8495S", ClassS), ("P8495P", Called("P8495P", "K")), ("P8495Q", Called("P8495Q", "S"))], 2023, backend);
            foreach (string[] order in new string[][] { ["P8495P", "P8495Q", "P8495P"], ["P8495Q", "P8495P", "P8495Q"] })
            {
                Deploy(dir, [("P8495K", ClassK), (Program, Client("CLASS BASE", "", string.Join('\n', order.Select(p => $"    CALL \"{p}\" ON EXCEPTION DISPLAY \"NO {p}\" END-CALL."))))], 2023, backend);
                string expected = $"START|{string.Join('|', order)}|END 0001";
                Assert.Equal((0, expected, ""), Run(dir));
                if (damaged) Deploy(dir, [("P8495K", Damaged)], 2023, backend);
                else File.Delete(Path.Combine(dir, "P8495K.dll"));
                Assert.Equal((0, expected, ""), Run(dir));
            }
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A program whose code names a class that is gone is not located by the CALL that activates it (§2023:14.9.4.4 GR3b), and its caller goes on, before and after another program of the same module set has run.</summary>
    [Theory]
    [InlineData(BackendId.CSharp)]
    [InlineData(BackendId.CilCecil)]
    [InlineData(BackendId.CilSrm)]
    public void AProgramThatNamesAClassThatIsGone_IsNotLocated_WhateverRanBefore(BackendId backend)
    {
        static string Called(string id, string cls) => $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {id}.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS {cls}.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O OBJECT REFERENCE {cls}.
            PROCEDURE DIVISION.
                INVOKE {cls} "NEW" RETURNING O.
                INVOKE O "SHOW".
                GOBACK.
            END PROGRAM {id}.
            """;
        string calls = """
                CALL "P8495P" ON EXCEPTION DISPLAY "NO P" END-CALL.
                CALL "P8495Q" ON EXCEPTION DISPLAY "NO Q" END-CALL.
                CALL "P8495P" ON EXCEPTION DISPLAY "NO P" END-CALL.
            """;
        string dir = ScratchDirectory.Create("recompiled-order");
        try
        {
            Deploy(dir, [("P8495K", ClassK + K(name: "L")), ("P8495P", Called("P8495P", "K")), ("P8495Q", Called("P8495Q", "L")), (Program, Client("CLASS BASE", "", calls))], 2023, backend);
            Assert.Equal((0, "START|K|K|K|END 0001", ""), Run(dir));
            Deploy(dir, [("P8495K", K(name: "ANOTHER") + K(name: "L"))], 2023, backend);
            Assert.Equal((0, "START|NO P|K|NO P|END 0001", ""), Run(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Every form in which a reference of another module's class is converted, in a complete deployment: nothing is asked that a class compiled as it is does not answer. ACTIVE-CLASS, ONLY, FACTORY OF, a
    /// superclass, an interface and an interface above it, a universal reference and an object-view, as sender, receiver, argument, formal parameter and returning item.</summary>
    [Theory]
    [InlineData(2002, BackendId.CSharp)]
    [InlineData(2014, BackendId.CilCecil)]
    [InlineData(2023, BackendId.CilSrm)]
    [InlineData(2023, BackendId.CSharp)]
    public void ACompleteDeployment_ConvertsEveryFormOfReference(int edition, BackendId backend)
    {
        static string Linked(string name, string item, string statement, string attributes = "") => $"""
            METHOD-ID. {name}{attributes}.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R OBJECT REFERENCE {item}.
            PROCEDURE DIVISION RETURNING R.
                {statement}
            END METHOD {name}.

            """;
        string above = "IDENTIFICATION DIVISION.\nINTERFACE-ID. I0.\nPROCEDURE DIVISION.\nMETHOD-ID. SHOW.\nPROCEDURE DIVISION.\nEND METHOD SHOW.\nEND INTERFACE I0.\n";
        string below = "IDENTIFICATION DIVISION.\nINTERFACE-ID. I1 INHERITS FROM I0.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    INTERFACE I0.\nPROCEDURE DIVISION.\nEND INTERFACE I1.\n";
        string k = Class("K", "BASE", "CLASS BASE INTERFACE I0 INTERFACE I1",
            Linked("MYFAC", "FACTORY OF ACTIVE-CLASS", "SET R TO SELF.") + Linked("MAKE", "ACTIVE-CLASS", "INVOKE SELF \"NEW\" RETURNING R."),
            Method("SHOW", "DISPLAY \"K\".") + Linked("ME", "ACTIVE-CLASS", "SET R TO SELF.") + Linked("ONLYK", "K ONLY", "INVOKE K \"NEW\" RETURNING R.") + """
            METHOD-ID. SWAPIT.
            DATA DIVISION.
            LINKAGE SECTION.
            01 P OBJECT REFERENCE K.
            01 Q OBJECT REFERENCE I0.
            PROCEDURE DIVISION USING P Q.
                SET P TO SELF.
                SET Q TO SELF.
            END METHOD SWAPIT.
            """, " IMPLEMENTS I1.");
        string s = Class("S", "K", "CLASS K", "", Linked("ME", "ACTIVE-CLASS", "INVOKE SUPER \"ME\" RETURNING R.", " OVERRIDE") + Method("SHOW", "DISPLAY \"S\".", " OVERRIDE"));
        string own = Class("L", "S", "CLASS S CLASS K", "", Linked("ME", "ACTIVE-CLASS", "INVOKE SUPER \"ME\" RETURNING R.", " OVERRIDE")
            + Method("SELVES", "SET Z TO SELF. INVOKE Z \"SHOW\"."), data: "DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 Z OBJECT REFERENCE K.");
        string client = Client("CLASS K CLASS S CLASS L INTERFACE I0 INTERFACE I1 CLASS BASE", """
            01 O OBJECT REFERENCE K.
            01 OO OBJECT REFERENCE K ONLY.
            01 F OBJECT REFERENCE FACTORY OF K.
            01 FO OBJECT REFERENCE FACTORY OF K ONLY.
            01 U OBJECT REFERENCE.
            01 OS OBJECT REFERENCE S.
            01 OL OBJECT REFERENCE L.
            01 Y1 OBJECT REFERENCE I1.
            01 Y0 OBJECT REFERENCE I0.
            01 B OBJECT REFERENCE BASE.
            """, """
                INVOKE K "MAKE" RETURNING O.
                INVOKE K "MAKE" RETURNING OO.
                INVOKE K "MYFAC" RETURNING F.
                INVOKE K "MYFAC" RETURNING FO.
                INVOKE F "MAKE" RETURNING O.
                INVOKE FO "MAKE" RETURNING OO.
                SET FO TO K.
                SET F TO S.
                SET O TO OO.
                INVOKE O "ONLYK" RETURNING OO.
                SET U TO OO.
                SET OO TO U AS K ONLY.
                SET O TO U AS K.
                INVOKE O "SHOW".
                INVOKE S "MAKE" RETURNING OS.
                SET O TO OS.
                INVOKE O "SHOW".
                INVOKE O "ME" RETURNING O.
                SET Y1 TO OS.
                SET Y0 TO Y1.
                INVOKE Y0 "SHOW".
                SET Y0 TO OO.
                SET B TO OS.
                INVOKE OS "SWAPIT" USING O Y0.
                INVOKE Y0 "SHOW".
                INVOKE L "NEW" RETURNING OL.
                INVOKE OL "ME" RETURNING OS.
                INVOKE OL "SELVES".
                SET Y1 TO OL.
                INVOKE Y1 "SHOW".
            """, own);
        string dir = ScratchDirectory.Create("recompiled-complete");
        try
        {
            Deploy(dir, [("P8495I", above + below), ("P8495K", k), ("P8495S", s), (Program, client)], edition, backend);
            Assert.Equal((0, "START|K|S|S|S|S|S|END 0001", ""), Run(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A SUPER whose method is now defined in the superclass itself and no longer above it finds it there (§2023:8.4.3.8.4 GR3).</summary>
    [Theory]
    [InlineData(BackendId.CSharp)]
    [InlineData(BackendId.CilCecil)]
    [InlineData(BackendId.CilSrm)]
    public void AMethodInvokedThroughSuper_IsFound_WhereItIsDefinedNow(BackendId backend)
    {
        string dir = ScratchDirectory.Create("recompiled-super-moved");
        try
        {
            string t = Class("T", "S", "CLASS S", "", Method("SHOW", "INVOKE SUPER \"SHOW\". DISPLAY \"T\".", " OVERRIDE"));
            string client = Client("CLASS T", "01 X OBJECT REFERENCE T.", "    INVOKE T \"NEW\" RETURNING X.\n    INVOKE X \"SHOW\".", t);
            Deploy(dir, [("P8495K", ClassK), ("P8495S", S("K", "CLASS K", Method("OWN", "DISPLAY \"OWN\"."))), (Program, client)], 2023, backend);
            Assert.Equal((0, "START|K|T|END 0001", ""), Run(dir));
            Deploy(dir, [("P8495K", K(show: Method("ANOTHER", "DISPLAY \"K\"."))), ("P8495S", S("K", "CLASS K", Method("SHOW", "DISPLAY \"S\".") + Method("OWN", "DISPLAY \"OWN\".")))], 2023, backend);
            Assert.Equal((0, "START|S|T|END 0001", ""), Run(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>What ends the run unit when no checking is in effect: the statement is reached, and the reason names the module and what is wrong with it (docs/CONFORMANCE.md DOC-A.1-102).</summary>
    [Theory]
    [InlineData("the method is gone", "the deployed module of 'K' has no method 'NEXTNO' of the description this program was compiled with")]
    [InlineData("the file is damaged", "the module 'P8495K' is deployed and cannot be loaded")]
    public void WithoutChecking_TheRunUnitEndsAtTheStatement_AndTheReasonNamesTheModule(string name, string reason)
    {
        var c = Cases[name];
        string dir = ScratchDirectory.Create("recompiled-unchecked");
        try
        {
            Deploy(dir, [.. c.Modules, (Program, c.Client.Replace(">>TURN EC-OO CHECKING ON", ""))], 2023, BackendId.CSharp);
            Deploy(dir, c.Changed, 2023, BackendId.CSharp);
            var (exit, stdout, stderr) = Run(dir);
            Assert.NotEqual(0, exit);
            Assert.StartsWith("START", stdout, StringComparison.Ordinal);
            Assert.DoesNotContain("END", stdout, StringComparison.Ordinal);
            Assert.Contains(reason, stderr, StringComparison.Ordinal);
            Assert.DoesNotContain("Unhandled exception", stderr, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A file whose headers can be read and whose code cannot is found out where the code is compiled: the run unit ends there, and the report says that the file is damaged
    /// (docs/manual/separately-compiled-units.md).</summary>
    [Fact]
    public void AFileWithDamagedCode_EndsTheRunUnit_AndTheReasonSaysSo()
    {
        string dir = ScratchDirectory.Create("recompiled-damaged-code");
        try
        {
            Deploy(dir, [("P8495K", ClassK), (Program, Client("CLASS K", "", "    INVOKE K \"NEXTNO\" RETURNING A."))], 2023, BackendId.CSharp);
            string file = Path.Combine(dir, "P8495K.dll");
            byte[] image = File.ReadAllBytes(file);
            using (var pe = new System.Reflection.PortableExecutable.PEReader(new MemoryStream(image)))
            {
                var metadata = System.Reflection.Metadata.PEReaderExtensions.GetMetadataReader(pe);
                foreach (var h in metadata.MethodDefinitions)
                    if (metadata.GetMethodDefinition(h) is { RelativeVirtualAddress: > 0 and var rva } method && metadata.GetString(method.Name).StartsWith("NEXTNO", StringComparison.Ordinal))
                    {
                        var section = pe.PEHeaders.SectionHeaders[pe.PEHeaders.GetContainingSectionIndex(rva)];
                        image.AsSpan(rva - section.VirtualAddress + section.PointerToRawData, 12).Fill(0xFF);   // the header of the body, and what it says of the length
                    }
            }
            File.WriteAllBytes(file, image);
            var (exit, stdout, stderr) = Run(dir);
            Assert.Equal((1, "START"), (exit, stdout));
            Assert.Contains("the file of a module that is deployed is damaged, so its code cannot be executed (BadImageFormatException", stderr, StringComparison.Ordinal);
            Assert.DoesNotContain("Unhandled exception", stderr, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>SUPER reaches a method of the superclass (§2023:8.4.3.8.4 GR3), which is gone from the superclass's module: the condition is raised in the method that executes the INVOKE.</summary>
    [Theory]
    [InlineData(BackendId.CSharp)]
    [InlineData(BackendId.CilCecil)]
    [InlineData(BackendId.CilSrm)]
    public void AMethodInvokedThroughSuper_IsNotFound_WhereTheInvokeIsExecuted(BackendId backend)
    {
        string dir = ScratchDirectory.Create("recompiled-super");
        try
        {
            string subclass = S("K", "CLASS K", Method("SHOW", "DISPLAY \"BEFORE\". INVOKE SUPER \"SHOW\". DISPLAY \"S\".", " OVERRIDE"));
            string client = Client("CLASS S", "01 X OBJECT REFERENCE S.", "    INVOKE S \"NEW\" RETURNING X.\n    INVOKE X \"SHOW\".");
            Deploy(dir, [("P8495K", ClassK), ("P8495S", subclass), (Program, client)], 2023, backend);
            Assert.Equal((0, "START|BEFORE|K|S|END 0001", ""), Run(dir));
            Deploy(dir, [("P8495K", K(show: Method("ANOTHER", "DISPLAY \"K\".")))], 2023, backend);
            var (exit, stdout, stderr) = Run(dir);
            Assert.NotEqual(0, exit);
            Assert.Equal("START|BEFORE", stdout);
            Assert.Contains("the deployed module of 'K' has no method 'SHOW'", stderr, StringComparison.Ordinal);
            Assert.DoesNotContain("Unhandled exception", stderr, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A class made by EXPANDS from another module's skeleton is in an assembly of its own (DESIGN-external-repository §10.5), so it is changed, damaged and absent as any class is. "An expansion of
    /// a parameterized class is treated in all respects the same as if it were a class that is not a parameterized class" (§2023:9.3.12).</summary>
    [Theory]
    [InlineData(BackendId.CSharp)]
    [InlineData(BackendId.CilCecil)]
    [InlineData(BackendId.CilSrm)]
    public void AnExpansionInAnAssemblyOfItsOwn_IsAnsweredAsAnyClass(BackendId backend)
    {
        const string Expansion = "HOLD-BOX", Repository = "CLASS K CLASS HOLD CLASS HOLD-BOX EXPANDS HOLD USING K";
        static string Skeleton(string more) => Class("HOLD", "BASE", "CLASS BASE CLASS ELEM", "", Method("HI", "DISPLAY \"HI\".") + more).Replace("INHERITS FROM BASE.", "INHERITS FROM BASE USING ELEM.");
        string create = "    INVOKE HOLD-BOX \"NEW\" RETURNING X.\n    IF X NOT = NULL INVOKE X \"HI\"", second = " INVOKE X \"MORE\"";
        string dir = ScratchDirectory.Create("recompiled-expansion"), other = ScratchDirectory.Create("recompiled-expansion-other");
        try
        {
            Deploy(dir, [("P8495K", ClassK + Skeleton(Method("MORE", "DISPLAY \"MORE\"."))), (Program, Client(Repository, "01 X OBJECT REFERENCE HOLD-BOX.", create + second + " END-IF."))], 2023, backend);
            string deployed = Path.Combine(dir, Expansion + ".dll");
            Assert.True(File.Exists(deployed), "the expansion has no assembly of its own");
            Assert.Equal((0, "START|HI|MORE|END 0001", ""), Run(dir));
            Deploy(other, [("P8495K", ClassK + Skeleton("")), (Program, Client(Repository, "01 X OBJECT REFERENCE HOLD-BOX.", create + " END-IF."))], 2023, backend);
            File.Copy(Path.Combine(other, Expansion + ".dll"), deployed, overwrite: true);
            Assert.Equal((0, "START|HI|EC-OO-METHOD|END 0001", ""), Run(dir));
            Deploy(dir, [(Expansion, Damaged)], 2023, backend);
            Assert.Equal((0, "START|EC-OO-METHOD|END 0001", ""), Run(dir));
            File.Delete(deployed);
            Assert.Equal((0, "START|EC-OO-METHOD|END 0001", ""), Run(dir));
        }
        finally
        {
            ScratchDirectory.Remove(dir);
            ScratchDirectory.Remove(other);
        }
    }
}
