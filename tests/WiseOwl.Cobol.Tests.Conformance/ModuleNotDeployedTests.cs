// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A CLASS WHOSE MODULE IS NOT DEPLOYED (ISO §2023:14.9.23.4 GR7b; §2014:14.9.22.3 GR7b; §2002:14.8.22.3 GR7b): "If the method is not found or the resources necessary to
/// execute the method are not available, the EC-OO-METHOD exception condition is set to exist", which is a property of the execution of the INVOKE. The program runs up
/// to the statement, an applicable USE procedure is executed, and the statement's returning item keeps its value. Each case compiles its modules, runs them
/// complete, removes a module's file and runs the client again (DESIGN-external-repository §15.4).
/// </summary>
public sealed class ModuleNotDeployedTests
{
    private const string ClassK = """
        IDENTIFICATION DIVISION.
        CLASS-ID. K INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. NEXTNO.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9(4).
        PROCEDURE DIVISION RETURNING R.
            MOVE 6 TO R.
        END METHOD NEXTNO.
        METHOD-ID. SECONDNO.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9(4).
        PROCEDURE DIVISION RETURNING R.
            MOVE 7 TO R.
        END METHOD SECONDNO.
        END FACTORY.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
            DISPLAY "K".
        END METHOD SHOW.
        END OBJECT.
        END CLASS K.
        """;

    /// <summary>A class of another module that inherits K: it has the methods of K's interfaces through K alone.</summary>
    private const string SubclassS = """
        IDENTIFICATION DIVISION.
        CLASS-ID. S INHERITS FROM K.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS K.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. OWNNO.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9(4).
        PROCEDURE DIVISION RETURNING R.
            MOVE 8 TO R.
        END METHOD OWNNO.
        END FACTORY.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW OVERRIDE.
        PROCEDURE DIVISION.
            INVOKE SUPER "SHOW". DISPLAY "S".
        END METHOD SHOW.
        END OBJECT.
        END CLASS S.
        """;

    private const string InterfaceI = """
        IDENTIFICATION DIVISION.
        INTERFACE-ID. I.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
        END METHOD SHOW.
        END INTERFACE I.
        """;

    /// <summary>A class of another module that implements I and has a method with a formal parameter of class K.</summary>
    private const string ClassC = """
        IDENTIFICATION DIVISION.
        CLASS-ID. C INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE CLASS K INTERFACE I.
        OBJECT. IMPLEMENTS I.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
            DISPLAY "C".
        END METHOD SHOW.
        METHOD-ID. TAKE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X OBJECT REFERENCE K.
        PROCEDURE DIVISION USING X.
            IF X = NULL DISPLAY "TAKE NULL" ELSE DISPLAY "TAKE" END-IF.
        END METHOD TAKE.
        END OBJECT.
        END CLASS C.
        """;

    /// <summary>A program whose USE procedure names the condition and resumes with the next statement.</summary>
    private static string Client(string repository, string data, string procedure) => $"""
        >>TURN EC-OO CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P8494C.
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
        END PROGRAM P8494C.
        """;

    private static (int exitCode, string stdout, string stderr) Run(string dir)
    {
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P8494C.dll"), dir);
        return (exit, stdout.ReplaceLineEndings("\n").TrimEnd('\n'), stderr);
    }

    /// <summary>Compile the modules and the client at <paramref name="edition"/>, assert what the client displays with every module there, then without <paramref name="absent"/>.</summary>
    private static void AssertDisplays(int edition, string client, string complete, string absent, string without, params (string Name, string Source)[] modules)
    {
        string dir = ScratchDirectory.Create("absent-" + absent);
        try
        {
            foreach (var (name, source) in modules) NonCobolElement.CompileCobol(dir, name, source, edition);
            NonCobolElement.CompileCobol(dir, "P8494C", client, edition);
            var (exit, stdout, stderr) = Run(dir);
            Assert.Equal((0, complete, ""), (exit, stdout, stderr));
            File.Delete(Path.Combine(dir, absent + ".dll"));
            (exit, stdout, stderr) = Run(dir);
            Assert.Equal((0, without, ""), (exit, stdout, stderr));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnInvokeOfAMethodOfTheClass_RaisesTheCondition_EachTimeItIsExecuted(int edition) =>
        AssertDisplays(edition, Client("CLASS K", "", """
                INVOKE K "NEXTNO" RETURNING A.
                DISPLAY "BETWEEN".
                INVOKE K "SECONDNO" RETURNING A.
            """), "START\nBETWEEN\nEND 0007", "P8494K", "START\nEC-OO-METHOD\nBETWEEN\nEC-OO-METHOD\nEND 0001", ("P8494K", ClassK));

    [Theory]   // New is a method of the class's factory object, so no object is created and the returning item stays null.
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void NewOfTheClass_RaisesTheCondition_AndTheReferenceStaysNull(int edition) =>
        AssertDisplays(edition, Client("CLASS K", "01 O OBJECT REFERENCE K.", """
                INVOKE K "NEW" RETURNING O.
                IF O = NULL DISPLAY "NULL" END-IF.
                INVOKE O "SHOW".
            """), "START\nK\nEND 0001", "P8494K", "START\nEC-OO-METHOD\nNULL\nEC-OO-NULL\nEND 0001", ("P8494K", ClassK));

    [Theory]   // The class is there and its superclass is not, so neither a method it declares, nor one it inherits, nor New can be executed.
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AMethodOfASubclassOfTheClass_RaisesTheCondition(int edition) =>
        AssertDisplays(edition, Client("CLASS S", "01 O OBJECT REFERENCE S.", """
                INVOKE S "OWNNO" RETURNING A.
                INVOKE S "NEXTNO" RETURNING A.
                INVOKE S "NEW" RETURNING O.
                IF O = NULL DISPLAY "NULL" ELSE INVOKE O "SHOW" END-IF.
            """), "START\nK\nS\nEND 0006", "P8494K", "START\nEC-OO-METHOD\nEC-OO-METHOD\nEC-OO-METHOD\nNULL\nEND 0001", ("P8494K", ClassK), ("P8494S", SubclassS));

    [Theory]   // An inline invocation is an execution of INVOKE (§2023:8.4.3.4.4 GR1).
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnInlineInvocation_RaisesTheCondition(int edition) =>
        AssertDisplays(edition, Client("CLASS K", "", "    MOVE K :: \"NEXTNO\" TO A."), "START\nEND 0006", "P8494K", "START\nEC-OO-METHOD\nEND 0001", ("P8494K", ClassK));

    [Theory]   // The class's own methods answer: an interface has no procedure of its own (§2023:9.3.11), and a null reference to the absent class is a value like another.
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AMethodOfAnotherClass_IsExecuted_WhenTheInterfaceItImplementsOrTheClassOfItsParameterIsAbsent(int edition)
    {
        string client = Client("CLASS K CLASS C INTERFACE I", "01 O OBJECT REFERENCE K.\n01 X OBJECT REFERENCE C.\n01 Y OBJECT REFERENCE I.", """
                INVOKE C "NEW" RETURNING X.
                SET Y TO X.
                INVOKE Y "SHOW".
                INVOKE X "TAKE" USING O.
            """);
        const string All = "START\nC\nTAKE NULL\nEND 0001";
        (string, string)[] modules = [("P8494K", ClassK), ("P8494I", InterfaceI), ("P8494D", ClassC)];
        AssertDisplays(edition, client, All, "P8494I", All, modules);
        AssertDisplays(edition, client, All, "P8494K", All, modules);
    }

    [Theory]   // No object can be of the absent class, so its declarative is not selected (§2023:14.9.49.4 GR14) and the other one is.
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnExceptionObjectOfAnotherClass_SelectsItsOwnDeclarative(int edition) =>
        AssertDisplays(edition, """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. P8494C.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS K CLASS C.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X OBJECT REFERENCE C.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D SECTION.
                USE AFTER EXCEPTION OBJECT K.
            D-P.
                DISPLAY "OF K". RESUME AT NEXT STATEMENT.
            E SECTION.
                USE AFTER EXCEPTION OBJECT C.
            E-P.
                DISPLAY "OF C". RESUME AT NEXT STATEMENT.
            END DECLARATIVES.
            M SECTION.
            M-P.
                INVOKE C "NEW" RETURNING X.
                RAISE X.
                DISPLAY "END".
                STOP RUN.
            END PROGRAM P8494C.
            """, "OF C\nEND", "P8494K", "OF C\nEND", ("P8494K", ClassK), ("P8494I", InterfaceI), ("P8494D", ClassC));

    [Fact]   // Two modules of a run unit name different methods of the absent class, and the second is loaded by a CALL after the class was found absent.
    public void AProgramCalledLater_NamesAnotherMethodOfTheClass() =>
        AssertDisplays(2023, Client("CLASS K", "", """
                INVOKE K "NEXTNO" RETURNING A.
                CALL "P8494P".
            """), "START\n0007\nEND 0006", "P8494K", "START\nEC-OO-METHOD\nNOT EXECUTED\nEND 0001", ("P8494K", ClassK), ("P8494P", """
            >>TURN EC-OO CHECKING ON
            IDENTIFICATION DIVISION.
            PROGRAM-ID. P8494P.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS K.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A PIC 9(4) VALUE 2.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D SECTION.
                USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
            D-P.
                DISPLAY "NOT EXECUTED". RESUME AT NEXT STATEMENT.
            END DECLARATIVES.
            M SECTION.
            M-P.
                INVOKE K "SECONDNO" RETURNING A.
                IF A NOT = 2 DISPLAY A END-IF.
                GOBACK.
            END PROGRAM P8494P.
            """));

    private const string Unchecked = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P8494C.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS K.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9(4).
        PROCEDURE DIVISION.
            DISPLAY "START". INVOKE K "NEXTNO" RETURNING A. DISPLAY A. STOP RUN.
        END PROGRAM P8494C.
        """;

    [Fact]   // With no checking in effect no condition is raised, and the run unit ends at the statement with the reason (docs/CONFORMANCE.md DOC-A.1-102).
    public void WithoutChecking_TheRunUnitEndsAtTheStatement_AndNamesTheModule()
    {
        string dir = ScratchDirectory.Create("absent-unchecked");
        try
        {
            NonCobolElement.CompileCobol(dir, "P8494K", ClassK);
            NonCobolElement.CompileCobol(dir, "P8494C", Unchecked);
            File.Delete(Path.Combine(dir, "P8494K.dll"));
            var (exit, stdout, stderr) = Run(dir);
            Assert.NotEqual(0, exit);
            Assert.Equal("START", stdout);
            Assert.Contains("the module 'P8494K' is not deployed", stderr, StringComparison.Ordinal);
            Assert.DoesNotContain("Unhandled exception", stderr, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]   // The CLR answers every reference to an assembly it cannot load with its own failure, so the module that names one cannot run: its CALL's condition, or the main program's.
    public void AModuleThatIsDeployedAndCannotBeLoaded_RefusesTheModuleThatNamesIt()
    {
        string dir = ScratchDirectory.Create("unloadable");
        try
        {
            NonCobolElement.CompileCobol(dir, "P8494K", ClassK);
            NonCobolElement.CompileCobol(dir, "P8494C", Unchecked);
            File.WriteAllText(Path.Combine(dir, "P8494K.dll"), "not an assembly");
            var (exit, stdout, stderr) = Run(dir);
            Assert.NotEqual(0, exit);
            Assert.Equal("", stdout);
            Assert.Contains("the module 'P8494K', whose types it names, is deployed and cannot be loaded", stderr, StringComparison.Ordinal);
            Assert.DoesNotContain("Unhandled exception", stderr, StringComparison.Ordinal);

            NonCobolElement.CompileCobol(dir, "P8494M", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P8494M.
                PROCEDURE DIVISION.
                    CALL "P8494C" ON EXCEPTION DISPLAY "NOT AVAILABLE" END-CALL.
                    STOP RUN.
                END PROGRAM P8494M.
                """);
            var called = CutRunner.RunExit(Path.Combine(dir, "P8494M.dll"), dir);
            Assert.Equal((0, "NOT AVAILABLE"), (called.exitCode, called.stdout.TrimEnd()));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]   // SET has no EC-OO-METHOD (§2023:14.9.39.4), so the checking the program turns on for it is none of this statement's, and the message does not ask for it.
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ASetOfTheClassesFactoryObject_EndsTheRunUnit_AndSaysThatSetHasNoSuchCondition(int edition)
    {
        string dir = ScratchDirectory.Create("absent-set");
        try
        {
            NonCobolElement.CompileCobol(dir, "P8494K", ClassK, edition);
            NonCobolElement.CompileCobol(dir, "P8494C", Client("CLASS K", "01 F OBJECT REFERENCE FACTORY OF K.", """
                    SET F TO K. DISPLAY "SET".
                """), edition);
            Assert.Equal((0, "START\nSET\nEND 0001", ""), Run(dir));
            File.Delete(Path.Combine(dir, "P8494K.dll"));
            var (exit, stdout, stderr) = Run(dir);
            Assert.NotEqual(0, exit);
            Assert.Equal("START", stdout);
            Assert.Contains("the module 'P8494K' is not deployed", stderr, StringComparison.Ordinal);
            Assert.Contains("a SET statement has no such exception condition", stderr, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]   // An object is described by every interface its class implements and every one those inherit (§2023:9.3.10), which the absence of one of them does not change.
    [InlineData(BackendId.CSharp)]
    [InlineData(BackendId.CilCecil)]
    [InlineData(BackendId.CilSrm)]
    [InlineData(BackendId.CilSrm, 2014)]
    [InlineData(BackendId.CilCecil, 2002)]
    public void AnObjectKeepsTheInterfacesThatAnAbsentInterfaceInherits(BackendId backend, int edition = 2023)
    {
        string dir = ScratchDirectory.Create("absent-interface");
        try
        {
            NonCobolElement.CompileCobol(dir, "P8497A", InterfaceI, edition, backend: backend);
            NonCobolElement.CompileCobol(dir, "P8497B", """
                IDENTIFICATION DIVISION.
                INTERFACE-ID. I2 INHERITS FROM I.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    INTERFACE I.
                PROCEDURE DIVISION.
                METHOD-ID. SHOW2.
                PROCEDURE DIVISION.
                END METHOD SHOW2.
                END INTERFACE I2.
                """, edition, backend: backend);
            // C implements the absent interface itself, and E through an interface of its own module.
            NonCobolElement.CompileCobol(dir, "P8497C", Implementer("C", "I2", "INTERFACE I2") + "\n" + """
                IDENTIFICATION DIVISION.
                INTERFACE-ID. I3 INHERITS FROM I2.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    INTERFACE I2.
                PROCEDURE DIVISION.
                END INTERFACE I3.
                """ + "\n" + Implementer("E", "I3", "INTERFACE I3"), edition, backend: backend);
            NonCobolElement.CompileCobol(dir, "P8494C", Client("CLASS C CLASS E INTERFACE I INTERFACE I2", """
                01 C1 OBJECT REFERENCE C.
                01 E1 OBJECT REFERENCE E.
                01 X1 OBJECT REFERENCE I.
                01 X2 OBJECT REFERENCE I2.
                01 U OBJECT REFERENCE.
                """, """
                    INVOKE C "NEW" RETURNING C1. INVOKE E "NEW" RETURNING E1.
                    SET X1 TO C1. INVOKE X1 "SHOW".
                    SET X2 TO E1. SET X1 TO X2. INVOKE X1 "SHOW".
                    SET U TO E1. SET X1 TO U AS I. INVOKE X1 "SHOW". INVOKE X2 "SHOW2".
                """), edition, backend: backend);
            const string expected = "START\nC\nE\nE\nE2\nEND 0001";
            Assert.Equal((0, expected, ""), Run(dir));
            File.Delete(Path.Combine(dir, "P8497B.dll"));
            Assert.Equal((0, expected, ""), Run(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Implementer(string name, string implemented, string repository) => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. {name} INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE {repository}.
        OBJECT. IMPLEMENTS {implemented}.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
            DISPLAY "{name}".
        END METHOD SHOW.
        METHOD-ID. SHOW2.
        PROCEDURE DIVISION.
            DISPLAY "{name}2".
        END METHOD SHOW2.
        END OBJECT.
        END CLASS {name}.
        """;

    /// <summary>A library with every form of signature the CLR has for a method another assembly names, and a client that names each: its registration, then
    /// each member in a method of its own, so one that the stand-in declares differently fails alone, by name.</summary>
    [Fact]
    public void EveryFormOfSignature_IsFoundInTheStandIn()
    {
        string dir = ScratchDirectory.Create("absent-signatures");
        try
        {
            NonCobolElement.CompileCSharp(dir, "P8494X", """
                namespace Cobol.P8494X
                {
                    public class T : WiseOwl.Cobol.Runtime.BASE
                    {
                        public class Inner { public static T? Make(Inner[] x) => null; }
                        public T(int x) { }
                        public virtual void Arrays(int[] a, string[,] b, T[][] c) { }
                        public static void ByReference(ref T a, in int b, out decimal c) { c = 0; }
                        public static System.Collections.Generic.Dictionary<string, T[]>? Generic(System.Func<T, int?> f) => null;
                        public static U Of<U>(U x, System.Collections.Generic.List<U> y) => x;
                        public static unsafe int Pointers(int* p, void** q, delegate*<T, int> f) => 0;
                        public static void Unnamed() { }
                        public static void Runtime(WiseOwl.Cobol.Runtime.CobolArg[] a, System.Int128 b, System.DateTime c) { }
                    }
                    public interface N { int M(N other); }
                    public static class __CobolModule { public static void EnsureRegistered() { } }
                }
                """, runtimeConfigOf: null);
            NonCobolElement.CompileCSharp(dir, "P8494L", $$"""
                namespace Cobol.P8494L
                {
                    using Cobol.P8494X;
                    public static class __CobolModule
                    {
                        public static void EnsureRegistered() => WiseOwl.Cobol.Runtime.ProgramRegistry.RegisterModule("Cobol.P8494L.__CobolModule",
                            "{{RuntimeAbi.Version}}", {{RuntimeAbi.CallAbi}}, static () => { }, new System.Action[] { static () => Cobol.P8494X.__CobolModule.EnsureRegistered() });
                        public static void Late() => T.Unnamed();
                    }
                }
                """, runtimeConfigOf: null, "P8494X");
            NonCobolElement.CompileCobol(dir, "P8494C", "IDENTIFICATION DIVISION.\nPROGRAM-ID. P8494C.\nEND PROGRAM P8494C.\n");
            NonCobolElement.CompileCSharp(dir, "P8494H", $$"""
                using System; using System.Runtime.CompilerServices; using Cobol.P8494X; using WiseOwl.Cobol.Runtime;
                class Own : T, N { public Own() : base(1) { } public int M(N other) => 3; }
                static class H
                {
                    static void Try(string name, Action a)
                    {
                        string outcome = "returned";
                        try { a(); } catch (Exception e) { outcome = e.GetType().Name; }
                        Console.WriteLine(name + " " + outcome);
                    }
                    static void Main()
                    {
                        ProgramRegistry.Reset();
                        Try("register", static () => ProgramRegistry.RegisterModule("Cobol.P8494H.__CobolModule", "{{RuntimeAbi.Version}}", {{RuntimeAbi.CallAbi}}, static () => { },
                            new Action[] { static () => Cobol.P8494X.__CobolModule.EnsureRegistered() }));
                        Try("constructor", static () => new T(1));
                        Try("derived", static () => new Own());
                        Try("nested", static () => T.Inner.Make(null!));
                        Try("arrays", static () => { T? t = null; if (Environment.TickCount64 < 0) t!.Arrays(null!, null!, null!); });
                        Try("byreference", static () => { T t = null!; T.ByReference(ref t, 1, out _); });
                        Try("generic", static () => T.Generic(null!));
                        Try("method", static () => T.Of(1, null!));
                        Try("pointers", static () => { unsafe { T.Pointers(null, null, null); } });
                        Try("runtime", static () => T.Runtime(null!, 0, default));
                        Try("interface", static () => { N? n = null; if (Environment.TickCount64 < 0) n!.M(n); });
                        System.IO.Directory.Move("later", "found");
                        var late = System.Reflection.Assembly.LoadFrom(System.IO.Path.GetFullPath("found/P8494L.dll"));
                        try { late.GetType("Cobol.P8494L.__CobolModule")!.GetMethod("EnsureRegistered")!.Invoke(null, null); Console.WriteLine("late registered"); }
                        catch (Exception e) { Console.WriteLine("late " + e.InnerException!.GetType().Name + " " + e.InnerException.Message.Contains("deployed after the process had begun")); }
                    }
                }
                """, runtimeConfigOf: "P8494C", "P8494X");
            Directory.CreateDirectory(Path.Combine(dir, "later"));
            File.Move(Path.Combine(dir, "P8494L.dll"), Path.Combine(dir, "later", "P8494L.dll"));
            File.Delete(Path.Combine(dir, "P8494X.dll"));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P8494H.dll"), dir);
            Assert.True(exit == 0, stderr);
            const string Stop = nameof(CobolImplementorFatalException);
            Assert.Equal($"""
                register returned
                constructor {Stop}
                derived {Stop}
                nested {Stop}
                arrays returned
                byreference {Stop}
                generic {Stop}
                method {Stop}
                pointers {Stop}
                runtime {Stop}
                interface returned
                late CobolCallException True
                """.ReplaceLineEndings("\n"), stdout.ReplaceLineEndings("\n").TrimEnd('\n'));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
