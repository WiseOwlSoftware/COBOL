// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONE FAULT, ONE DIAGNOSTIC, AT THE FAULT. Each program below breaks exactly one rule, and the compiler reports exactly
/// that rule's code, at the word the rule is about — never a second, cascading error from a later stage that met the text the
/// first diagnostic already refused. The suite's refusal tests (<c>conformance-suite/wiseowl/diagnostics</c>) only ask that the
/// expected text APPEARS, which every cascade below satisfied; these facts ask that nothing else does.
/// </summary>
public sealed partial class OneFaultOneDiagnosticTests
{
    public static TheoryData<string, int, string, string> Programs => new()
    {
        // §2002:15.23.1 and §2014:15.25.1 — EXCEPTION-FILE has no argument before COBOL-2023, so the edition gate is the one report: the
        // rule that argument-1 names a file connector (§2023:15.28.3 AR1) is asked where the edition has it.
        { "exception-file-argument-2002", 2002, "(9,41) COBOL0900", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCF02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(9).
       01  S PIC X(9).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE FUNCTION EXCEPTION-FILE("X") TO S
           STOP RUN.
""" },
        { "exception-file-argument-2014", 2014, "(9,41) COBOL0900", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCF14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(9).
       01  S PIC X(9).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE FUNCTION EXCEPTION-FILE("X") TO S
           STOP RUN.
""" },
        { "exception-file-argument-2023", 2023, "(9,41) COBOL1574", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCF23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(9).
       01  S PIC X(9).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE FUNCTION EXCEPTION-FILE("X") TO S
           STOP RUN.
""" },
        // §2023:8.3.5 SR4 — an argument list without its right parenthesis: the list is the fault, not the word TO that ends it.
        { "argument-list-not-closed", 2023, "(9,36) COBOL5506", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPAREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(9).
       01  S PIC X(9).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE FUNCTION REVERSE(X TO S
           STOP RUN.
""" },
        // §2023:8.10 — NUMBERS after COLUMN is the keyword, so the word IS that §2023:13.18.14.3 SR5 forbids after it is the fault,
        // and the name reading that fails at the same word is no second one.
        { "context-word-reading-fails-at-the-next-word", 2002, "(17,32) COBOL0001", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXNEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctxnext.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  NUMBERS CONSTANT AS 5.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
      * NUMBERS is a constant of the program too.
               05  COL NUMBERS IS 3 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STOP RUN.
""" },
        { "context-word-reading-fails-at-the-next-word", 2023, "(17,32) COBOL0001", null! },
        // §2023:8.10 — the name reading completes the clause, so the word is the fault.
        { "context-word-as-a-name", 2002, "(6,28) COBOL9600", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BYTE-LENGTH CONSTANT AS 4.
       01  C-1 CONSTANT AS BYTE-LENGTH + BYTE-LENGTH.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY C-1
           STOP RUN.
""" },
        { "context-word-as-a-name", 2014, "(6,28) COBOL9600", null! },
        // kb/Work PB7380 — §2023:7.2.4.4 GR9 / §1985:XII.3.4 GR5: the produced REPLACE statement is reported and left out, with
        // its period, so the parser does not refuse it again (it drew COBOL0001 "unexpected 'REPLACE'" after COBOL2574).
        { "replace-produces-replace", 85, "(7,8) COBOL2574", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPNEST.
           REPLACE ==END-OF-NAMES== BY ==REPLACE OFF==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TOTAL           PIC 9(3) VALUE 7.
       END-OF-NAMES.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY TOTAL
           STOP RUN.
""" },
        { "replace-produces-replace", 2023, "(7,8) COBOL2574", null! },
        // The partial-word path (2002+): LEADING ==XQ== BY ==CO== spells COPY out of XQPY.
        { "replace-leading-produces-copy", 2023, "(9,12) COBOL2574", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPNEST2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TOTAL           PIC 9(3) VALUE 7.
           REPLACE LEADING ==XQ== BY ==CO==.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           XQPY.
           DISPLAY TOTAL
           STOP RUN.
""" },
        // kb/Work PB9840 — the replacement completes the word COPY with the text beside it, and the statement is left out the same way.
        { "replace-joins-copy", 85, "(6,14) COBOL2574", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPNEST3.
       PROCEDURE DIVISION.
           REPLACE ==(4)== BY ====.
       MAIN-PARAGRAPH.
           CO(4)PY SOMETEXT.
           STOP RUN.
""" },
        { "replace-joins-copy", 2023, "(6,14) COBOL2574", null! },
        // kb/Work PB7386 — §2023:8.3.5 rule 2 / §1985:IV.4.2.1 SR2: a comma no space follows is no separator, reported once
        // (it drew COBOL5506 "expected an integer literal" after COBOL2631).
        { "comma-without-space", 85, "(11,21) COBOL2631;(12,22) COBOL2631", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMASP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC 9 VALUE 1.
       01  B               PIC 9 VALUE 2.
       01  T.
           05 E PIC 9 OCCURS 3 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY A,B
           ADD 1 TO A,B
           STOP RUN.
""" },
        { "comma-without-space", 2023, "(11,21) COBOL2631;(12,22) COBOL2631", null! },
        // kb/Work PB7374 — §2023:12.3.2 / §1985:VI.4.2: the misspelled header is named, not its entry's first word.
        { "misspelled-special-names-with-entry", 2002, "(5,8) COBOL1971", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BADPARA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAME.
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "STARTED"
           STOP RUN.
""" },
        { "misspelled-special-names-with-entry", 85, "(5,8) COBOL1971", null! },
        // An entry under a foreign header is the header's: one COBOL1971, on the header, not a second on WISEOWL.
        { "misspelled-source-computer-with-name", 2023, "(5,8) COBOL1971", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BADPARA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTERS. WISEOWL.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "STARTED"
           STOP RUN.
""" },
        // kb/Work PB7385 — §2023:7.2.3.3 SR5 / §1985:IV.4.2.2.1.1: a numeric literal names no library text, and nothing is
        // searched for (it drew COBOL3620 "copybook '123' not found").
        { "copy-numeric-literal", 85, "(5,17) COBOL2450", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COPYNUM.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COPY 123.
           DISPLAY "X"
           STOP RUN.
""" },
        { "copy-numeric-literal", 2023, "(5,17) COBOL2450", null! },
        // kb/Work PB7420 — §2023:8.3.2.1 SR1 / §2023:8.3.2.2.3: a reserved word is no compilation-variable-name. The DEFINE is
        // refused where it is written, and the >>IF that names the refused variable adds nothing (it drew COBOL1619
        // "malformed compile-time expression" and the DEFINE drew nothing).
        { "define-reserved-word", 2023, "(1,17) COBOL0901", """
       >>DEFINE ADD AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGVAR.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF ADD = 1
           DISPLAY "DEBUG ON"
       >>END-IF
           STOP RUN.
""" },
        { "define-reserved-word", 2002, "(1,17) COBOL0901", null! },
        // A reserved word written as the name of a defined condition is named, not a malformed expression.
        { "defined-condition-reserved-word", 2023, "(5,13) COBOL0901", """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGVAR2.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF ADD IS DEFINED
           DISPLAY "DEFINED"
       >>END-IF
           STOP RUN.
""" },
    };

    /// <summary>The programs, by name, each written once (a row with a null source reuses the named program's).</summary>
    private static readonly Dictionary<string, string> Sources = Programs
        .Select(row => ((string)row[0], (string?)row[3]))
        .Where(r => r.Item2 is not null)
        .ToDictionary(r => r.Item1, r => r.Item2!);

    [Theory]
    [MemberData(nameof(Programs))]
    public void TheOneRuleBroken_IsTheOneDiagnostic(string name, int edition, string expected, string? source)
    {
        var (errors, warnings) = Compile(source ?? Sources[name], edition);
        var drawn = errors.Concat(warnings)
            .Select(d => DiagnosticShape().Match(d.ToString()))
            .Where(m => m.Success)
            .Select(m => $"({m.Groups["line"].Value},{m.Groups["col"].Value}) {m.Groups["code"].Value}");
        Assert.Equal(expected, string.Join(';', drawn));
    }

    [GeneratedRegex(@"\((?<line>\d+),(?<col>\d+)\): (?:error|warning) (?<code>[A-Z]+\d+):")]
    private static partial Regex DiagnosticShape();

    private static (IReadOnlyList<Diagnostic> Errors, IReadOnlyList<Diagnostic> Warnings) Compile(string source, int edition)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_OneFault_");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "prog.dll"), CheckOnly: true), new RoslynBackend());
            return (r.Diagnostics.Errors(), r.Diagnostics.Warnings());
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
