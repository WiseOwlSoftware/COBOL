// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY OO PASS-1 DIAGNOSTIC CARRIES ITS SOURCE POSITION (kb/Work PB975). <c>OoClassTableBuilder.Build</c> reported
/// through <c>edition.Error</c> without positioning the diagnostic cursor, so an unresolved INHERITS, a mismatched
/// END CLASS or a duplicate method printed <c>error COBOL0821: …</c> with no <c>file(line,col):</c> — in a
/// compilation group of several classes the user could not find the clause. Each source below marks the line a
/// diagnostic must land on with an inline <c>*&gt; @CODE</c> comment; the test asserts that EVERY error carries a
/// position and that each marked (code, line) pair was reported. A new pass-1 report that forgets its scope fails
/// the "every error is positioned" half the first time any source here reaches it.
/// </summary>
public sealed class OoClassTablePositionTests
{
    private static readonly Regex Positioned = new(@"\((\d+),(\d+)\): error (COBOL\d{4})", RegexOptions.Compiled);
    private static readonly Regex Marker = new(@"\*> @(\d{4})", RegexOptions.Compiled);

    public static TheoryData<string, string> Sources => new()
    {
        { "INHERITS", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PT1 INHERITS NOBASE. *> @0821
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS NOBASE.
            END CLASS PT1.
            """ },
        { "END-CLASS", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PT2.
            END CLASS PT2X. *> @2793
            """ },
        { "METHODS", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PT3.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. NEW.
            END METHOD NEW.
            END FACTORY.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. M1.
            END METHOD M1.
            METHOD-ID. M1. *> @0822
            END METHOD M1.
            METHOD-ID. M2.
            END METHOD M9. *> @2793
            METHOD-ID. M3 OVERRIDE. *> @0838
            END METHOD M3.
            END OBJECT.
            END CLASS PT3.
            """ },
        { "MULTIPLE-BASES", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PBZ.
            END CLASS PBZ.
            IDENTIFICATION DIVISION.
            CLASS-ID. PB1 INHERITS PBZ.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PBZ.
            END CLASS PB1.
            IDENTIFICATION DIVISION.
            CLASS-ID. PB2 INHERITS PBZ BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PBZ
                CLASS BASE.
            END CLASS PB2.
            IDENTIFICATION DIVISION.
            CLASS-ID. PT5 INHERITS PB1 PB2. *> @8989
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PB1
                CLASS PB2.
            END CLASS PT5.
            """ },
        // kb/Work PB1505 / PB1020: the §2023:11.3.3 INHERITS rules (COBOL2791) land on the INHERITS name, the
        // parameterized definition's included; kb/Work PB1503: the §2023:11.7.3 property-method rules (COBOL2790) on the
        // METHOD-ID and on the subject entry.
        { "INHERITS-RULES", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PS1 INHERITS PS1. *> @2791
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PS1.
            END CLASS PS1.
            IDENTIFICATION DIVISION.
            CLASS-ID. PS2 FINAL.
            END CLASS PS2.
            IDENTIFICATION DIVISION.
            CLASS-ID. PS3 INHERITS PS2 PS2. *> @2791
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PS2.
            END CLASS PS3.
            IDENTIFICATION DIVISION.
            CLASS-ID. PS4 INHERITS PS2 USING T. *> @2791
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PS2
                CLASS T.
            END CLASS PS4.
            """ },
        { "PROPERTY-METHODS", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PM1.
            OBJECT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 BAL PIC 9(4) PROPERTY WITH NO GET. *> @2790
            PROCEDURE DIVISION.
            METHOD-ID. GET PROPERTY BAL.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-R PIC 9(4).
            PROCEDURE DIVISION RETURNING LK-R.
            END METHOD.
            METHOD-ID. SET PROPERTY BAX. *> @2790
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-A PIC 9(4).
            01 LK-B PIC 9(4).
            PROCEDURE DIVISION USING LK-A LK-B.
            END METHOD.
            END OBJECT.
            END CLASS PM1.
            """ },
        { "INTERFACES", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. PI1.
            END INTERFACE PI1X. *> @2793
            IDENTIFICATION DIVISION.
            INTERFACE-ID. PI2 INHERITS NOIF. *> @0840
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                INTERFACE NOIF.
            END INTERFACE PI2.
            IDENTIFICATION DIVISION.
            CLASS-ID. PC3.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                INTERFACE NOIF2.
            IDENTIFICATION DIVISION.
            OBJECT.
            IMPLEMENTS NOIF2. *> @0840
            END OBJECT.
            END CLASS PC3.
            """ },
        // kb/Work PB4459: the implementation of an interface prototype is found through the roster key, so it may be a method NO METHOD-ID
        // of the group wrote — a PROPERTY clause's accessor (ISO §2023:13.18.42), the standard class BASE's New (ISO §2023:16.2). The §2023:9.3.8.2.3
        // conformance error about it (COBOL0841) stands at the class that must implement the prototype, not at a stale cursor.
        { "IMPLEMENTS-GENERATED-ACCESSOR", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. PG0.
            PROCEDURE DIVISION.
            METHOD-ID. GET PROPERTY BAL.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-R PIC 9(5).
            PROCEDURE DIVISION RETURNING LK-R.
            END METHOD.
            END INTERFACE PG0.
            IDENTIFICATION DIVISION.
            CLASS-ID. PG1 INHERITS FROM BASE. *> @0841
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE
                INTERFACE PG0.
            IDENTIFICATION DIVISION.
            OBJECT. IMPLEMENTS PG0.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 BAL PIC 9(3) PROPERTY WITH NO SET.
            PROCEDURE DIVISION.
            END OBJECT.
            END CLASS PG1.
            """ },
        // kb/Work PB4459 (review R1-1): the §2023:8.4.3.9.3 SR7 accessor-pair error stands at the METHOD-ID the class wrote; a pair whose class-owned
        // half is a PROPERTY clause's generated accessor (no METHOD-ID) stands at the class name, for a generated GET over an inherited SET ...
        { "PAIR-GENERATED-GET-INHERITED-SET", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PA1 INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            IDENTIFICATION DIVISION.
            OBJECT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 W-BAL PIC 9(3).
            PROCEDURE DIVISION.
            METHOD-ID. SET PROPERTY BAL.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-V PIC 9(3).
            PROCEDURE DIVISION USING LK-V.
            MAIN.
                MOVE LK-V TO W-BAL.
            END METHOD.
            END OBJECT.
            END CLASS PA1.
            IDENTIFICATION DIVISION.
            CLASS-ID. PA2 INHERITS FROM PA1. *> @2727
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PA1.
            IDENTIFICATION DIVISION.
            OBJECT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 BAL PIC 9(5) PROPERTY WITH NO SET. *> @2563
            PROCEDURE DIVISION.
            END OBJECT.
            END CLASS PA2.
            """ },
        // ... and for a generated SET over an inherited GET.
        { "PAIR-GENERATED-SET-INHERITED-GET", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PA3 INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            IDENTIFICATION DIVISION.
            OBJECT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 W-BAL PIC 9(3).
            PROCEDURE DIVISION.
            METHOD-ID. GET PROPERTY BAL.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-R PIC 9(3).
            PROCEDURE DIVISION RETURNING LK-R.
            MAIN.
                MOVE W-BAL TO LK-R.
            END METHOD.
            END OBJECT.
            END CLASS PA3.
            IDENTIFICATION DIVISION.
            CLASS-ID. PA4 INHERITS FROM PA3. *> @2727
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PA3.
            IDENTIFICATION DIVISION.
            OBJECT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 BAL PIC 9(5) PROPERTY WITH NO GET. *> @2563
            PROCEDURE DIVISION.
            END OBJECT.
            END CLASS PA4.
            """ },
        { "IMPLEMENTS-STANDARD-METHOD", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. PG2.
            PROCEDURE DIVISION.
            METHOD-ID. NEW.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-P PIC 9(5).
            PROCEDURE DIVISION USING LK-P.
            END METHOD.
            END INTERFACE PG2.
            IDENTIFICATION DIVISION.
            CLASS-ID. PG3 INHERITS FROM BASE. *> @0841
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE
                INTERFACE PG2.
            IDENTIFICATION DIVISION.
            FACTORY. IMPLEMENTS PG2.
            END FACTORY.
            END CLASS PG3.
            """ },
    };

    [Theory]
    [MemberData(nameof(Sources))]
    public void EveryPass1Diagnostic_IsPositionedAtItsClause(string label, string source)
    {
        string dir = ScratchDirectory.Create("oopos");
        try
        {
            string path = Path.Combine(dir, "PT" + label + ".cob");
            File.WriteAllText(path, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success, $"{label}: expected a rejection");
            string all = string.Join("\n", r.Errors);
            var unpositioned = r.Errors.Where(e => e.Contains("error COBOL", StringComparison.Ordinal)
                && !Positioned.IsMatch(e)).ToList();
            Assert.True(unpositioned.Count == 0, $"{label}: diagnostics with no source position:\n"
                + string.Join("\n", unpositioned));
            var got = r.Errors.Select(e => Positioned.Match(e)).Where(m => m.Success)
                .Select(m => (Code: m.Groups[3].Value, Line: int.Parse(m.Groups[1].Value))).ToHashSet();
            string[] lines = source.Split('\n');
            for (int i = 0; i < lines.Length; i++)
                foreach (Match mk in Marker.Matches(lines[i]))
                    Assert.True(got.Contains(("COBOL" + mk.Groups[1].Value, i + 1)),
                        $"{label}: expected COBOL{mk.Groups[1].Value} at line {i + 1}; got:\n{all}");
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
