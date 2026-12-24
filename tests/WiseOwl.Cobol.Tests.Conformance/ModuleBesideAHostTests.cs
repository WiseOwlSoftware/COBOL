// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A COBOL MODULE BESIDE AN APPLICATION IS DEPLOYED, WHATEVER THE APPLICATION'S FORM (DESIGN-external-repository §15.4; the implementor-defined location of a
/// program, ISO §2023:14.9.4.4 GR3b, and of the resources of a method, ISO §2023:14.9.23.4 GR7b). The CLR of an application with a <c>.deps.json</c>, or in a single file, finds no
/// assembly that the application was not built with. The hosts here are such applications, published by the SDK, and the module <c>P8496K</c>, which has a
/// program and a class, is put beside them afterwards.
/// </summary>
public sealed class ModuleBesideAHostTests
{
    private const string Library = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P8496K.
        PROCEDURE DIVISION.
            DISPLAY "CALLED". GOBACK.
        END PROGRAM P8496K.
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
        END FACTORY.
        END CLASS K.
        """;

    /// <summary>A program that names the class, so its registration asks for the module, and calls the program of the same module.</summary>
    private const string User = """
        >>TURN EC-OO CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P8496U.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS K.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9(4) VALUE 1.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D SECTION.
            USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
        D-P.
            DISPLAY "EC-OO-METHOD". RESUME AT NEXT STATEMENT.
        END DECLARATIVES.
        M SECTION.
        M-P.
            CALL "P8496K" ON EXCEPTION DISPLAY "NOT FOUND" END-CALL.
            INVOKE K "NEXTNO" RETURNING A.
            DISPLAY A.
            GOBACK.
        END PROGRAM P8496U.
        """;

    private const string Main = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P8496M.
        PROCEDURE DIVISION.
            CALL "P8496U" ON EXCEPTION DISPLAY "USER NOT AVAILABLE" END-CALL.
            STOP RUN.
        END PROGRAM P8496M.
        """;

    /// <summary>Build a .NET application that runs the main program, which it references, with the SDK that runs the tests. It needs no package, so no network.</summary>
    private static string Publish(string dir, bool singleFile)
    {
        string project = Path.Combine(dir, "host"), output = Path.Combine(dir, "app");
        Directory.CreateDirectory(project);
        Directory.CreateDirectory(Path.Combine(dir, "no-packages"));
        // The first of each stops the search for one in the directories above, which may be this repository's.
        foreach (string file in (string[])["Directory.Build.props", "Directory.Build.targets", "Directory.Packages.props"]) File.WriteAllText(Path.Combine(project, file), "<Project />");
        File.WriteAllText(Path.Combine(project, "Host.cs"), "System.Reflection.Assembly.Load(\"P8496M\").EntryPoint!.Invoke(null, null);");
        File.WriteAllText(Path.Combine(project, "Host.csproj"), $"""
            <Project Sdk="Microsoft.NET.Sdk">
              <PropertyGroup>
                <OutputType>Exe</OutputType>
                <TargetFramework>net{Environment.Version.Major}.0</TargetFramework>
                <UseCurrentRuntimeIdentifier>true</UseCurrentRuntimeIdentifier>
                <SelfContained>false</SelfContained>
                <PublishSingleFile>{singleFile}</PublishSingleFile>
                <EnableSingleFileAnalyzer>false</EnableSingleFileAnalyzer>
                <RestoreSources>$(MSBuildThisFileDirectory)../no-packages</RestoreSources>
              </PropertyGroup>
              <ItemGroup>
                <Reference Include="P8496M"><HintPath>../P8496M.dll</HintPath></Reference>
                <Reference Include="WiseOwl.Cobol.Runtime"><HintPath>../WiseOwl.Cobol.Runtime.dll</HintPath></Reference>
              </ItemGroup>
            </Project>
            """);
        var psi = new ProcessStartInfo("dotnet") { WorkingDirectory = project };
        foreach (string argument in (string[])["publish", "Host.csproj", "-c", "Release", "-v", "q", "-nodeReuse:false", "-p:UseSharedCompilation=false", "-o", output]) psi.ArgumentList.Add(argument);
        var built = ProcessObserver.ObserveOrThrow(psi);
        Assert.True(built.ExitCode == 0, built.Stdout + built.Stderr);
        Assert.Equal(!singleFile, File.Exists(Path.Combine(output, "Host.deps.json")));
        Assert.Equal(!singleFile, File.Exists(Path.Combine(output, "P8496M.dll")));
        return output;
    }

    /// <summary>Compile the modules, build the host, let <paramref name="deploy"/> put modules beside it, and assert what the application displays.</summary>
    private static void AssertDisplays(string expected, bool singleFile, Action<string, string> deploy, BackendId? backend = null, int edition = 2023)
    {
        string dir = ScratchDirectory.Create("beside-host");
        try
        {
            NonCobolElement.CompileCobol(dir, "P8496K", Library, edition, backend: backend);
            NonCobolElement.CompileCobol(dir, "P8496U", User, edition, backend: backend);
            NonCobolElement.CompileCobol(dir, "P8496M", Main, edition, backend: backend);
            string app = Publish(dir, singleFile);
            File.Copy(Path.Combine(dir, "P8496U.dll"), Path.Combine(app, "P8496U.dll"));
            deploy(Path.Combine(dir, "P8496K.dll"), app);
            var run = ProcessObserver.ObserveOrThrow(new ProcessStartInfo(Path.Combine(app, OperatingSystem.IsWindows() ? "Host.exe" : "Host")) { WorkingDirectory = app });
            Assert.Equal((0, expected, ""), (run.ExitCode, run.Stdout.ReplaceLineEndings("\n").TrimEnd('\n'), run.Stderr));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]
    [InlineData(false, BackendId.CSharp)]
    [InlineData(false, BackendId.CilCecil)]
    [InlineData(false, BackendId.CilSrm)]
    [InlineData(true, BackendId.CSharp)]
    [InlineData(true, BackendId.CilCecil)]
    [InlineData(true, BackendId.CilSrm)]
    [InlineData(false, BackendId.CSharp, 2014)]
    [InlineData(false, BackendId.CSharp, 2002)]
    public void AModuleBesideTheHost_HasItsProgramAndItsClass(bool singleFile, BackendId backend, int edition = 2023) =>
        AssertDisplays("CALLED\n0006", singleFile, (module, app) => File.Copy(module, Path.Combine(app, "P8496K.dll")), backend, edition);

    [Fact]   // A module is found by its assembly's name, as a program is found in a module whose file has another name.
    public void AModuleWhoseFileHasAnotherName_IsFound() =>
        AssertDisplays("CALLED\n0006", singleFile: false, (module, app) => File.Copy(module, Path.Combine(app, "OTHER.dll")));

    [Theory]
    [InlineData(false, 2023)]
    [InlineData(true, 2023)]
    [InlineData(false, 2014)]
    [InlineData(false, 2002)]
    public void AModuleThatIsNotThere_IsTheConditionOfTheStatementThatNeedsIt(bool singleFile, int edition) =>
        AssertDisplays("NOT FOUND\nEC-OO-METHOD\n0001", singleFile, (_, _) => { }, edition: edition);

    [Fact]   // As in an application whose CLR looks at the file (RecompiledModuleTests).
    public void AModuleThatCannotBeLoaded_IsTheConditionOfTheStatementThatNeedsIt() =>
        AssertDisplays("NOT FOUND\nEC-OO-METHOD\n0001", singleFile: false, (_, app) => File.WriteAllText(Path.Combine(app, "P8496K.dll"), "not an assembly"));

    [Fact]   // Two builds of one name are no answer to which is meant, so neither is used.
    public void OfTwoModulesOfOneName_NoneIsUsed() =>
        AssertDisplays("NOT FOUND\nEC-OO-METHOD\n0001", singleFile: false, (module, app) =>
        {
            File.Copy(module, Path.Combine(app, "OTHER.dll"));
            string again = Path.Combine(Path.GetDirectoryName(module)!, "again");
            Directory.CreateDirectory(again);
            NonCobolElement.CompileCobol(again, "P8496K", Library.Replace("MOVE 6", "MOVE 7"));
            File.Copy(Path.Combine(again, "P8496K.dll"), Path.Combine(app, "SECOND.dll"));
        });

    [Fact]   // An assembly name is bound once in a process, so a module that arrives after a stand-in was made for it cannot be loaded, and the CALL says why.
    public void AModuleDeployedAfterItWasFoundAbsent_IsNotAvailable_AndTheReasonIsStated()
    {
        string dir = ScratchDirectory.Create("late");
        try
        {
            NonCobolElement.CompileCobol(dir, "P8496K", Library);
            // A name is looked for once in a run unit, so the program that meets the absent module does not call the one that is called later.
            NonCobolElement.CompileCobol(dir, "P8496U", User.Replace("CALL \"P8496K\" ON EXCEPTION DISPLAY \"NOT FOUND\" END-CALL.", ""));
            NonCobolElement.CompileCobol(dir, "P8496L", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P8496L.
                PROCEDURE DIVISION.
                    CALL "P8496K". GOBACK.
                END PROGRAM P8496L.
                """);
            NonCobolElement.CompileCSharp(dir, "LATEHOST", """
                using System;
                using System.IO;
                Cobol.P8496U.P8496U.Call();
                File.Move("P8496K.off", "P8496K.dll");
                try { Cobol.P8496L.P8496L.Call(); }
                catch (Exception e) { Console.WriteLine(e.GetBaseException().Message); }
                """, "P8496U", "P8496U", "P8496L");
            File.Move(Path.Combine(dir, "P8496K.dll"), Path.Combine(dir, "P8496K.off"));
            var (_, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "LATEHOST.dll"), dir);
            Assert.StartsWith("EC-OO-METHOD\n0001", stdout, StringComparison.Ordinal);
            Assert.Contains("it was deployed after the process had begun without it", stdout + stderr, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
