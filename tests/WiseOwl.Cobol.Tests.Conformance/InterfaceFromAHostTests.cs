// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// An INTERFACE-ID is the .NET interface of its name for a program written in C#. "The inheriting interface has all the method specifications defined for the inherited interface definition or
/// definitions" (ISO §2023:9.3.10), so it extends each interface that its INHERITS clause names: the host calls an inherited method through it, and gives it where the inherited interface is asked for. The
/// methods that are executed are those of the object's class (§2023:9.3.6).
/// </summary>
public sealed class InterfaceFromAHostTests
{
    private const string Library = """
        IDENTIFICATION DIVISION.
        INTERFACE-ID. IFHROOT.
        PROCEDURE DIVISION.
        METHOD-ID. FROM-ROOT.
        PROCEDURE DIVISION.
        END METHOD FROM-ROOT.
        END INTERFACE IFHROOT.
        IDENTIFICATION DIVISION.
        INTERFACE-ID. IFHLEFT INHERITS FROM IFHROOT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            INTERFACE IFHROOT.
        PROCEDURE DIVISION.
        METHOD-ID. FROM-LEFT.
        PROCEDURE DIVISION.
        END METHOD FROM-LEFT.
        METHOD-ID. OF-BOTH.
        PROCEDURE DIVISION.
        END METHOD OF-BOTH.
        END INTERFACE IFHLEFT.
        IDENTIFICATION DIVISION.
        INTERFACE-ID. IFHRIGHT INHERITS FROM IFHROOT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            INTERFACE IFHROOT.
        PROCEDURE DIVISION.
        METHOD-ID. FROM-RIGHT.
        PROCEDURE DIVISION.
        END METHOD FROM-RIGHT.
        METHOD-ID. OF-BOTH.
        PROCEDURE DIVISION.
        END METHOD OF-BOTH.
        END INTERFACE IFHRIGHT.
        IDENTIFICATION DIVISION.
        INTERFACE-ID. IFHJOIN INHERITS FROM IFHLEFT IFHRIGHT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            INTERFACE IFHLEFT INTERFACE IFHRIGHT.
        PROCEDURE DIVISION.
        METHOD-ID. FROM-JOIN.
        PROCEDURE DIVISION.
        END METHOD FROM-JOIN.
        END INTERFACE IFHJOIN.
        IDENTIFICATION DIVISION.
        CLASS-ID. IFHBASIC INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE INTERFACE IFHLEFT.
        OBJECT. IMPLEMENTS IFHLEFT.
        PROCEDURE DIVISION.
        METHOD-ID. FROM-ROOT.
        PROCEDURE DIVISION.
            DISPLAY "ROOT OF BASIC".
        END METHOD FROM-ROOT.
        METHOD-ID. FROM-LEFT.
        PROCEDURE DIVISION.
            DISPLAY "LEFT OF BASIC".
        END METHOD FROM-LEFT.
        METHOD-ID. OF-BOTH.
        PROCEDURE DIVISION.
            DISPLAY "BOTH OF BASIC".
        END METHOD OF-BOTH.
        END OBJECT.
        END CLASS IFHBASIC.
        IDENTIFICATION DIVISION.
        CLASS-ID. IFHCLASS INHERITS FROM IFHBASIC.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS IFHBASIC INTERFACE IFHJOIN.
        OBJECT. IMPLEMENTS IFHJOIN.
        PROCEDURE DIVISION.
        METHOD-ID. FROM-LEFT OVERRIDE.
        PROCEDURE DIVISION.
            DISPLAY "LEFT OF CLASS".
        END METHOD FROM-LEFT.
        METHOD-ID. FROM-RIGHT.
        PROCEDURE DIVISION.
            DISPLAY "RIGHT OF CLASS".
        END METHOD FROM-RIGHT.
        METHOD-ID. FROM-JOIN.
        PROCEDURE DIVISION.
            DISPLAY "JOIN OF CLASS".
        END METHOD FROM-JOIN.
        END OBJECT.
        END CLASS IFHCLASS.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. IFHMAKE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS IFHCLASS INTERFACE IFHJOIN.
        DATA DIVISION.
        LINKAGE SECTION.
        01 MADE USAGE OBJECT REFERENCE IFHJOIN.
        PROCEDURE DIVISION RETURNING MADE.
            INVOKE IFHCLASS "NEW" RETURNING MADE.
            GOBACK.
        END PROGRAM IFHMAKE.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. IFHOBJECT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS IFHCLASS.
        DATA DIVISION.
        LINKAGE SECTION.
        01 MADE USAGE OBJECT REFERENCE IFHCLASS.
        PROCEDURE DIVISION RETURNING MADE.
            INVOKE IFHCLASS "NEW" RETURNING MADE.
            GOBACK.
        END PROGRAM IFHOBJECT.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. IFHTAKE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            INTERFACE IFHROOT.
        DATA DIVISION.
        LINKAGE SECTION.
        01 GIVEN USAGE OBJECT REFERENCE IFHROOT.
        PROCEDURE DIVISION USING BY VALUE GIVEN.
            INVOKE GIVEN "FROM-ROOT".
            GOBACK.
        END PROGRAM IFHTAKE.
        """;

    private const string Host = """
        using System;
        using Cobol.IFHLIB;
        using WiseOwl.Cobol.Runtime.Control;

        internal static class Program
        {
            private static void AskRoot(IFHROOT root) => root.FROM_ROOT();
            private static void AskRight(IFHRIGHT right) { right.FROM_ROOT(); right.FROM_RIGHT(); right.OF_BOTH(); }

            private static void Main() => RunUnit.Run(_ =>
            {
                IFHJOIN join = IFHMAKE.Call()!;
                join.FROM_JOIN();
                join.FROM_LEFT();
                join.FROM_RIGHT();
                join.FROM_ROOT();
                join.OF_BOTH();
                AskRoot(join);
                AskRight(join);
                IFHTAKE.Call(join);
                IFHCLASS made = (IFHCLASS)IFHOBJECT.Call()!;
                AskRight(made);
                AskRoot(made);
                IFHLEFT left = made;
                left.FROM_LEFT();
                IFHTAKE.Call(made);
            });
        }
        """;

    [Theory]
    [InlineData(BackendId.CSharp)]
    [InlineData(BackendId.CilCecil)]
    [InlineData(BackendId.CilSrm)]
    public void TheHostUsesAnInheritingInterface_AsEachInterfaceItInherits(BackendId backend)
    {
        string dir = ScratchDirectory.Create("interface-host");
        try
        {
            NonCobolElement.CompileCobol(dir, "IFHLIB", Library, 2023, backend: backend);
            NonCobolElement.CompileCSharp(dir, "IFHHOST", Host, runtimeConfigOf: "IFHLIB", "IFHLIB");
            var (exit, stdout, detail) = CutRunner.RunExit(Path.Combine(dir, "IFHHOST.dll"), dir);
            Assert.True(exit == 0, detail);
            string[] join = ["JOIN OF CLASS", "LEFT OF CLASS", "RIGHT OF CLASS", "ROOT OF BASIC", "BOTH OF BASIC"],
                right = ["ROOT OF BASIC", "RIGHT OF CLASS", "BOTH OF BASIC"];
            const string root = "ROOT OF BASIC";
            Assert.Equal([.. join, root, .. right, root, .. right, root, "LEFT OF CLASS", root], stdout.ReplaceLineEndings("\n").TrimEnd().Split('\n'));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
