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
/// runs them, changes a module and runs the client again, which is not compiled again (DESIGN-external-repository §15.4).
/// </summary>
public sealed class RecompiledModuleTests
{
    private static string Class(string name, string inherits, string repository, string factory, string objectHalf, string implements = "", string final = "", string data = "") => $"""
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

    private static string Method(string name, string statements, string attributes = "") => $"""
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

    private const string Program = "P8495C";

    /// <summary>A program whose USE procedure names the condition and resumes with the next statement, after the definitions <paramref name="own"/> of its own module.</summary>
    private static string Client(string repository, string data, string procedure, string own = "") => $"""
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

        ["the class is gone"] = new([("P8495K", ClassK)], Client("CLASS K", "01 O OBJECT REFERENCE K.", """
                IF O = NULL DISPLAY "NULL" END-IF.
                INVOKE K "NEXTNO" RETURNING A.
                INVOKE K "NEW" RETURNING O.
                INVOKE O "SHOW".
            """), "NULL|K|END 0006", [("P8495K", K(name: "ANOTHER"))], "NULL|EC-OO-METHOD|EC-OO-METHOD|EC-OO-NULL|END 0001"),

        // The module still has the other class, whose methods are executed.
        ["one class of two is gone"] = new([("P8495K", ClassK + K(name: "L"))], Client("CLASS K CLASS L", "01 O OBJECT REFERENCE K.\n01 Q OBJECT REFERENCE L.", """
                INVOKE L "SECONDNO" RETURNING A.
                INVOKE L "NEW" RETURNING Q.
                INVOKE Q "SHOW".
                INVOKE K "NEXTNO" RETURNING A.
                INVOKE K "NEW" RETURNING O.
                IF O = NULL DISPLAY "NULL" END-IF.
            """), "K|END 0006", [("P8495K", K(name: "ANOTHER") + K(name: "L"))], "K|EC-OO-METHOD|EC-OO-METHOD|NULL|END 0007"),

        ["the class no longer implements the interface"] = new([("P8495I", InterfaceI()), ("P8495D", C(true))], Client("CLASS C INTERFACE I", "01 X OBJECT REFERENCE C.\n01 Y OBJECT REFERENCE I.", """
                INVOKE C "NEW" RETURNING X.
                SET Y TO X.
                INVOKE Y "SHOW".
            """), "C|END 0001", [("P8495D", C(false))], "EC-OO-METHOD|EC-OO-NULL|END 0001"),

        // Nothing the client does rests on the interface, so its methods are executed.
        ["the class no longer implements an interface the client does not use it by"] = new([("P8495I", InterfaceI()), ("P8495D", C(true))], Client("CLASS C INTERFACE I",
            "01 X OBJECT REFERENCE C.\n01 Y OBJECT REFERENCE I.", """
                INVOKE C "NEW" RETURNING X.
                INVOKE X "SHOW".
                IF Y = NULL DISPLAY "NULL" END-IF.
            """), "C|NULL|END 0001", [("P8495D", C(false))], "C|NULL|END 0001"),

        ["the class no longer inherits from the superclass"] = new([("P8495K", ClassK), ("P8495S", ClassS)], Client("CLASS K CLASS S", "01 X OBJECT REFERENCE S.\n01 Y OBJECT REFERENCE K.", """
                INVOKE S "NEW" RETURNING X.
                SET Y TO X.
                INVOKE Y "SHOW".
                INVOKE K "NEXTNO" RETURNING A.
            """), "K|S|END 0006", [("P8495S", S("BASE", "CLASS BASE", Method("SHOW", "DISPLAY \"S\".")))], "EC-OO-METHOD|EC-OO-NULL|END 0006"),

        // A FINAL class shall not be a superclass (§2023:11.3.4 GR3), so no method of S can be executed, and K's own are.
        ["the superclass is FINAL"] = new([("P8495K", ClassK), ("P8495S", ClassS)], Client("CLASS K CLASS S", "01 X OBJECT REFERENCE S.", """
                INVOKE K "NEXTNO" RETURNING A.
                INVOKE S "NEW" RETURNING X.
                INVOKE S "OWNNO" RETURNING A.
                IF X = NULL DISPLAY "NULL" ELSE INVOKE X "SHOW" END-IF.
            """), "K|S|END 0008", [("P8495K", K(final: " IS FINAL"))], "EC-OO-METHOD|EC-OO-METHOD|NULL|END 0006"),

        ["the superclass of a class of the client's module is FINAL"] = new([("P8495K", ClassK)], Client("CLASS S", "01 X OBJECT REFERENCE S.", """
                INVOKE S "NEW" RETURNING X.
                IF X = NULL DISPLAY "NULL" ELSE INVOKE X "SHOW" END-IF.
            """, ClassS), "K|S|END 0001", [("P8495K", K(final: " IS FINAL"))], "EC-OO-METHOD|NULL|END 0001"),

        ["the method that a class of the client's module overrides is FINAL"] = new([("P8495K", ClassK)], Client("CLASS S", "01 X OBJECT REFERENCE S.", """
                INVOKE S "NEW" RETURNING X.
                IF X = NULL DISPLAY "NULL" ELSE INVOKE X "SHOW" END-IF.
            """, ClassS), "K|S|END 0001", [("P8495K", K(show: Method("SHOW", "DISPLAY \"K\".", " IS FINAL")))], "EC-OO-METHOD|NULL|END 0001"),

        // The class has every method the client was compiled to invoke through the interface.
        ["the interface that a class of the client's module implements has a method more"] = new([("P8495I", InterfaceI())], Client("CLASS C INTERFACE I",
            "01 X OBJECT REFERENCE C.\n01 Y OBJECT REFERENCE I.", """
                INVOKE C "NEW" RETURNING X.
                SET Y TO X.
                INVOKE Y "SHOW".
            """, C(true)), "C|END 0001", [("P8495I", InterfaceI("METHOD-ID. MORE.\nPROCEDURE DIVISION.\nEND METHOD MORE."))], "C|END 0001"),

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

    private static string Taking(string picture, string statements) => K(show: $"""
        METHOD-ID. TAKE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC {picture}.
        PROCEDURE DIVISION USING X.
            {statements}
        END METHOD TAKE.
        """);

    public static TheoryData<string, int, BackendId> Runs()
    {
        var runs = new TheoryData<string, int, BackendId>();
        foreach (string name in Cases.Keys)
        {
            runs.Add(name, 2002, BackendId.CSharp);
            runs.Add(name, 2014, BackendId.CilCecil);
            runs.Add(name, 2023, BackendId.CilSrm);
            runs.Add(name, 2023, BackendId.CSharp);
        }
        return runs;
    }

    private static (int exitCode, string stdout, string stderr) Run(string dir)
    {
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, Program + ".dll"), dir);
        return (exit, string.Join('|', stdout.ReplaceLineEndings("\n").TrimEnd('\n').Split('\n').Select(l => l.TrimEnd())), stderr);
    }

    private static void Deploy(string dir, IEnumerable<(string Name, string Source)> modules, int edition, BackendId backend)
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

    /// <summary>What ends the run unit when no checking is in effect: the statement is reached, and the reason names the module and what is wrong with it (docs/CONFORMANCE.md DOC-A.1-102).</summary>
    [Theory]
    [InlineData("the method is gone", "the deployed module of 'K' has no method 'NEXTNO' of the description this program was compiled with")]
    [InlineData("the file is damaged", "the module 'P8495K' is deployed and cannot be loaded")]
    [InlineData("the class no longer implements the interface", "the module 'P8495D' that is deployed is not the one its users were compiled with ('C' of the module deployed does not inherit from or implement 'I')")]
    [InlineData("the superclass is FINAL", "the module 'P8495S' that is deployed is not the one its users were compiled with (a class of it inherits from 'K', which is FINAL)")]
    [InlineData("the superclass of a class of the client's module is FINAL", "its class 'K' is FINAL, and a class of the module 'P8495C' inherits from it")]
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
