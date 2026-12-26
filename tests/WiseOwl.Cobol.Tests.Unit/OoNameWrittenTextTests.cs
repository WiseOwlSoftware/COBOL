// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A diagnostic about a class, an interface or a method names it as the CLASS-ID, INTERFACE-ID or METHOD-ID wrote it
/// (<c>OoClassSymbol.DisplayName</c>, <c>OoInterfaceSymbol.DisplayName</c>, <c>OoMethodSymbol.DisplayName</c>), never as the
/// comparison key: at --std 2002 the lexer holds U+10A0, a letter §2023's case table folds and §2002's Annex D does not
/// (§2002:8.1.2.1 GR4c), in a private-use stand-in (<c>CobolNames.EditionSpelling</c>), and every OO message printed the key.
/// Each program refuses one rule per arm; the expected text is the word each definition wrote.
/// </summary>
public sealed class OoNameWrittenTextTests
{
    /// <summary>§2002:9.3.7.1.2 GR5 / §2023:9.3.8.2.3 GR5: "the description of the returning item of the corresponding method in
    /// interface-2 shall not directly or indirectly reference interface-1" (<c>OoConformance.ReturningCircularity</c>).</summary>
    private const string Circularity = """
               IDENTIFICATION DIVISION.
               INTERFACE-ID. IႠCIRC.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY. CLASS CႠCIRC.
               PROCEDURE DIVISION.
               IDENTIFICATION DIVISION.
               METHOD-ID. M.
               DATA DIVISION.
               LINKAGE SECTION.
               01 R USAGE OBJECT REFERENCE CႠCIRC.
               PROCEDURE DIVISION RETURNING R.
               END METHOD M.
               END INTERFACE IႠCIRC.
               IDENTIFICATION DIVISION.
               CLASS-ID. CႠCIRC INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY. CLASS BASE CLASS CႠCIRC INTERFACE IႠCIRC.
               IDENTIFICATION DIVISION.
               OBJECT. IMPLEMENTS IႠCIRC.
               PROCEDURE DIVISION.
               IDENTIFICATION DIVISION.
               METHOD-ID. M.
               DATA DIVISION.
               LINKAGE SECTION.
               01 R USAGE OBJECT REFERENCE CႠCIRC.
               PROCEDURE DIVISION RETURNING R.
                   SET R TO SELF
                   GOBACK.
               END METHOD M.
               END OBJECT.
               END CLASS CႠCIRC.
        """;

    /// <summary>The implements arm (a BY VALUE prototype formal implemented BY REFERENCE, judged by the conformance rules of
    /// §2023:9.3.8.2.3, which §2023:9.3.11 asks of an implementing class), the override arm (the same rules against an overridden
    /// method) and both INVOKE arms (a typed
    /// receiver whose class defines no such method; a USING count that does not match the method's formals).</summary>
    private const string Implements = """
               IDENTIFICATION DIVISION.
               INTERFACE-ID. IႠB.
               PROCEDURE DIVISION.
               METHOD-ID. MႠX.
               DATA DIVISION.
               LINKAGE SECTION.
               01 A PIC S9(4) COMP-5.
               PROCEDURE DIVISION USING BY VALUE A.
               END METHOD MႠX.
               END INTERFACE IႠB.
               IDENTIFICATION DIVISION.
               CLASS-ID. CႠB INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY. CLASS BASE INTERFACE IႠB.
               IDENTIFICATION DIVISION.
               OBJECT. IMPLEMENTS IႠB.
               PROCEDURE DIVISION.
               METHOD-ID. MႠX.
               DATA DIVISION.
               LINKAGE SECTION.
               01 A PIC S9(4) COMP-5.
               PROCEDURE DIVISION USING BY REFERENCE A.
                   CONTINUE.
               END METHOD MႠX.
               END OBJECT.
               END CLASS CႠB.
               IDENTIFICATION DIVISION.
               CLASS-ID. DႠB INHERITS FROM CႠB.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY. CLASS CႠB INTERFACE IႠB.
               IDENTIFICATION DIVISION.
               OBJECT. IMPLEMENTS IႠB.
               PROCEDURE DIVISION.
               METHOD-ID. MႠX OVERRIDE.
               DATA DIVISION.
               LINKAGE SECTION.
               01 A PIC S9(4) COMP-5.
               PROCEDURE DIVISION USING BY VALUE A.
                   CONTINUE.
               END METHOD MႠX.
               END OBJECT.
               END CLASS DႠB.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OONAMES.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY. CLASS CႠB.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 O USAGE OBJECT REFERENCE CႠB.
               PROCEDURE DIVISION.
                   INVOKE O "MႠX"
                   INVOKE O "NOPE"
                   STOP RUN.
               END PROGRAM OONAMES.
        """;

    /// <summary>A second method of one name in an instance definition (the class table builder's roster), and a PROPERTY clause on
    /// an item subject to OCCURS (§2023:13.18.42.3 SR2, the property-subject arm).</summary>
    private const string Roster = """
               IDENTIFICATION DIVISION.
               CLASS-ID. PႠA INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY. CLASS BASE.
               IDENTIFICATION DIVISION.
               OBJECT.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 TBL.
                  05 TႠV PIC X OCCURS 2 PROPERTY.
               PROCEDURE DIVISION.
               METHOD-ID. MႠX.
               PROCEDURE DIVISION.
                   CONTINUE.
               END METHOD MႠX.
               METHOD-ID. MႠX.
               PROCEDURE DIVISION.
                   CONTINUE.
               END METHOD MႠX.
               END OBJECT.
               END CLASS PႠA.
        """;

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ReturningCircularity_NamesBothInterfacesAsWritten(int edition)
    {
        string all = Refusals(Circularity, edition);
        Assert.Contains("class 'CႠCIRC', method 'M': RETURNING: the returning item of this method references 'IႠCIRC' (through 'CႠCIRC') "
                        + "and the returning item of the corresponding method references 'CႠCIRC' (through 'CႠCIRC')", all);
        Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ImplementsOverrideAndInvokeDiagnostics_NameClassInterfaceAndMethodAsWritten(int edition)
    {
        string all = Refusals(Implements, edition);
        Assert.Contains("class 'CႠB', method 'MႠX': formal #1: BY REFERENCE here but BY VALUE on the corresponding parameter of the "
                        + "'IႠB' prototype", all);
        Assert.Contains("class 'DႠB', method 'MႠX' overriding 'CႠB'.'MႠX'", all);
        Assert.Contains("INVOKE \"MႠX\": 0 USING argument(s) for 1 formal parameter(s)", all);
        Assert.Contains("INVOKE 'O' \"NOPE\": class 'CႠB' (and its inheritance chain) does not define an instance method", all);
        Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RosterAndPropertyDiagnostics_NameClassMethodAndSubjectAsWritten(int edition)
    {
        string all = Refusals(Roster, edition);
        Assert.Contains("class 'PႠA': a second method named 'MႠX'", all);
        Assert.Contains("class 'PႠA': property subject 'TႠV'", all);
        Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
    }

    private static string Refusals(string program, int edition)
    {
        string dir = ScratchDirectory.Create("pb7021oo");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, program);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            return string.Join("\n", r.Diagnostics.Errors());
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
