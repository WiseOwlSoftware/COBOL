      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb332-use-format1-needs-exception-or-error
      *> rules: [FMT-14.9.49.2]
      *> portable: unverified
      *>---
      *> ISO 14.9.49.2 Format 1 prints `{ EXCEPTION | ERROR }` inside BRACES, both words UNDERLINED.
      *> 5.2.6.3: braces mean "one of the options contained within the braces shall be selected";
      *> 5.2.2 makes each underlined word required. PB332 made AFTER, STANDARD, PROCEDURE and ON
      *> omittable because none of them is underlined - it did NOT make the braced choice optional,
      *> and a Format 1 USE that names neither EXCEPTION nor ERROR selects no format at all.
      *> 4.2.2 requires a mechanism "to indicate violations of the general formats and the explicit
      *> syntax rules of standard COBOL"; strict mode is where this compiler provides it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB332N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb332n2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SECT SECTION.
           USE PROCEDURE ON F1.
       H-PARA.
           DISPLAY "HANDLER=" ST1.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           CLOSE F1
           STOP RUN.
      *>--- test
      *> id: pb332_use_optional_words
      *> rules: [FMT-14.9.49.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> Omitting PROCEDURE is a COBOL-2002 relaxation (2002 Annex F.2 item 141: "The word PROCEDURE,
      *> previously required, is optional."; kb/Work PB4305), so the test runs from 2002.
      *> !! ALL FOUR OPTIONAL WORDS OF USE FORMAT 1, OMITTED (kb/Work PB332).
      *> ISO 14.9.49.2 Format 1 prints
      *>     USE [ GLOBAL ] AFTER STANDARD { EXCEPTION | ERROR } PROCEDURE ON { ... }
      *> with USE, GLOBAL, EXCEPTION, ERROR, INPUT, OUTPUT, I-O and EXTEND UNDERLINED and AFTER,
      *> STANDARD, PROCEDURE and ON NOT underlined - measured off the PDF's vector rectangles and
      *> confirmed on the 600 dpi render of printed folio 774. 5.2.3 makes a non-underlined uppercase
      *> word an OPTIONAL word, and 8.3.2.4.3 says such a word "may be specified at the user's option
      *> with no effect on the semantics of the format". Only STANDARD and ON were accepted as
      *> optional before PB332 - the two words the witness corpus happened to omit.
      *> DERIVATION - the expected lines follow from the rules, nothing from the compiler.
      *>  . Neither file is ever opened. 14.9.6.4 GR1: "If the file connector is not open, the CLOSE
      *>    statement is unsuccessful and the I-O status indicator for the file connector is set to
      *>    '42'"; 9.1.13.7 rule 2 names the same value. So both handlers report 42.
      *>  . 14.9.49.4 GR6 a): "If file-name-1 is specified, the associated procedure is executed when
      *>    the condition described in the USE statement occurs" - each file-scoped declarative runs
      *>    once, in the order its CLOSE is executed.
      *>  . 8.3.2.4.3 is what makes the two declaratives one statement form: the TERSE section, which
      *>    writes none of the four optional words, must behave exactly as the FULL one, which writes
      *>    all four. The two blocks below are byte-identical but for the tag and the file.
      *>  . Status 42 is a "4x" value, which Table 13 classifies EC-I-O-LOGIC-ERROR / Fatal, so what
      *>    happens after the USE procedure falls to 14.9.49.4 GR7 c): "the implementor determines
      *>    what action is taken as described in 9.1.13". This compiler takes the 14.9.49.4 GR7 b) action -
      *>    control returns to an implicit CONTINUE after the offending statement, which is the
      *>    surveyed behaviour - so the AFTER- lines show the same 42 the handler saw. That choice is
      *>    NOT what this golden is about: its subject is 8.3.2.4.3, and TERSE and FULL are asserted
      *>    to agree line for line WHATEVER the resumption rule, because an optional word cannot
      *>    change the semantics of the format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB332UOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb332uow-1.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "pb332uow-2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       FD F2.
       01 R2 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       TERSE-SECT SECTION.
           USE ERROR F1.
       TERSE-PARA.
           DISPLAY "TERSE=" ST1.
       FULL-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       FULL-PARA.
           DISPLAY "FULL=" ST2.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           CLOSE F1
           DISPLAY "AFTER-F1=" ST1
           CLOSE F2
           DISPLAY "AFTER-F2=" ST2
           DISPLAY "DONE"
           GOBACK.
       END PROGRAM PB332UOW.
      *>--- test
      *> id: pb4305-use-without-procedure-at-85
      *> rules: [FMT-14.9.49.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_use_without_procedure_2002. COBOL-85 required the
      *>   word PROCEDURE in the USE AFTER STANDARD EXCEPTION/ERROR
      *>   statement (2002 Annex F.2 item 141). Expected: COBOL0900 at
      *>   85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB4305NOFILE".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           STOP RUN.
      *>--- test
      *> id: pb4305_use_without_procedure_2002
      *> rules: [FMT-14.9.49.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 14.9.49.2 Format 1 prints [PROCEDURE] as
      *>   optional (2002 Annex F.2 item 141). The OPEN INPUT of a file
      *>   that does not exist fails with I-O status 35, and the
      *>   declarative runs. Expected: "ERR" then "DONE". It fails if
      *>   the USE statement is refused or its procedure is not run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305UP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB4305NOFILE".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT F
           DISPLAY "DONE"
           GOBACK.
       END PROGRAM PB4305UP.
      *>--- test
      *> id: pb4919-use-without-after-at-85
      *> rules: [FMT-14.9.49.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4919 - the edition half of pb332_use_optional_words
      *>   (whose USE ERROR F1 omits AFTER and is accepted from 2002).
      *>   COBOL-85 underlines AFTER in the file-exception USE statement
      *>   (§1985:VII.4.6.2, page VII-50: USE AFTER STANDARD
      *>   {EXCEPTION | ERROR} PROCEDURE ON ...), so it is a required
      *>   word; the ISO/IEC 1989:2002 post-ballot text (14.8.45.1
      *>   Format 1) prints it without underlining, as §2023:14.9.49.2
      *>   does. The statement below keeps PROCEDURE, so only the AFTER
      *>   relaxation is measured. Compiled clean at 85 before the gate.
      *>   Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4919NA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P4919NOFILE".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           STOP RUN.
      *>--- test
      *> id: pb5337_generate_report_name_runs_detail_use
      *> rules: [GR-14.9.16.4-2, GR-14.9.49.4-9]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5337 - GENERATE report-name of a report with one detail runs that detail's USE BEFORE REPORTING procedure.
      *> §1985:XIII.3.20.4 GR11b (cite.py: OK): for a report with exactly one detail the steps run "as though a GENERATE data-name
      *> statement were being executed", and step b is "If there is a USE BEFORE REPORTING procedure that refers to the data-name
      *> of the report group, the USE procedure is executed"; step a (the subtotalling) precedes it, and §1985:XIII.3.20.4 GR11d
      *> (cite.py: OK) ends the processing there: "processed as a consequence of a GENERATE report-name statement, there is no
      *> further processing done". §2023:14.9.16.4 GR2 (cite.py: OK): "the same processing as for a GENERATE data-name statement
      *> for the same report, except that no detail is printed", and §2023:14.9.49.4 GR9 (cite.py: OK) performs the declarative
      *> "on each occasion that the named report group is processed". The several-details form (2002 on) is the sibling case
      *> pb5337_generate_report_name_several_details.
      *> DERIVATION. R1 has one detail DE-1; S-UP is SUM WS-AMT UPON DE-1. WS-AMT 1.5, WS-SUP "Y", GENERATE R1: S-UP 1.5 first
      *> (GR11a), then the USE procedure (HITS 1, it sees UP 001.5) whose SUPPRESS has nothing left to inhibit; no line prints, so
      *> LINE-COUNTER stays 0. WS-SUP "N", WS-AMT -0.5, GENERATE DE-1: S-UP 1.0, the procedure (HITS 2, UP 001.0), DE-1 prints
      *> (LINE PLUS 1: LINE-COUNTER 1), so the SUPPRESS of the summary GENERATE did not carry over.
      *> Each leg can fail: an engine that skips the procedure for GENERATE R1 displays no USE line and HITS 0; one that runs it
      *> before the subtotal shows UP 000.0; one that prints the detail shows LINE-COUNTER 1 after GENERATE R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5337U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5337U.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-KEY   PIC 9    VALUE 1.
       01  WS-AMT   PIC S9V9 VALUE 0.
       01  WS-SUP   PIC X    VALUE "N".
       01  WS-HITS  PIC 9    VALUE 0.
       01  WS-LC    PIC 9    VALUE 0.
       01  WS-D     PIC -999.9.
       01  WS-HITS-E PIC X.
       01  WS-LC-E PIC X.
       REPORT SECTION.
       RD  R1 CONTROLS ARE WS-KEY.
       01  DE-1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC -9.9 SOURCE IS WS-AMT.
       01  CF-K TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           02  S-UP  COLUMN 1  PIC -999.9 SUM WS-AMT UPON DE-1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DE-1-USE SECTION.
           USE BEFORE REPORTING DE-1.
       DE-1-USE-P.
           ADD 1 TO WS-HITS.
           MOVE S-UP TO WS-D.
           DISPLAY "USE DE-1 UP=" WS-D.
           IF WS-SUP = "Y"
               SUPPRESS PRINTING
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 1.5 TO WS-AMT.
           MOVE "Y" TO WS-SUP.
           GENERATE R1.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-HITS TO WS-HITS-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER GEN R1 HITS=" WS-HITS-E " LC=" WS-LC-E.
           MOVE "N" TO WS-SUP.
           MOVE -0.5 TO WS-AMT.
           GENERATE DE-1.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-HITS TO WS-HITS-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER GEN DE1 HITS=" WS-HITS-E " LC=" WS-LC-E.
           TERMINATE R1.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM PB5337U.
      *>--- test
      *> id: pb5337_generate_report_name_several_details
      *> rules: [GR-14.9.16.4-2, GR-14.9.49.4-9]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5337 - GENERATE report-name of a report with SEVERAL details runs no detail's USE BEFORE REPORTING procedure.
      *> §2023:14.9.16.4 GR2 (cite.py: OK) gives the statement "the same processing as for a GENERATE data-name statement for the
      *> same report, except that no detail is printed" and names no detail when the report has several; the pinned choice of
      *> docs/CONFORMANCE.md (kb/Work PB5249) is that such a statement processes none, so §2023:14.9.49.4 GR9's "on each occasion
      *> that the named report group is processed" never comes for either. (At --std 85 the form is refused, §1985:XIII.3.20.3 SR6.)
      *> The one-detail case is pb5337_generate_report_name_runs_detail_use.
      *> DERIVATION. GENERATE R2: no detail processed, HITS 0. GENERATE D2-A: its procedure runs, HITS 1.
      *> The leg can fail: an engine that picks a detail for the summary GENERATE (GnuCOBOL runs D2-A's) shows HITS 1, then 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5337S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5337S.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WS-KEY   PIC 9    VALUE 1.
       01  WS-HITS  PIC 9    VALUE 0.
       REPORT SECTION.
       RD  R2 CONTROLS ARE WS-KEY.
       01  D2-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       01  D2-B TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D2-A-USE SECTION.
           USE BEFORE REPORTING D2-A.
       D2-A-USE-P.
           ADD 1 TO WS-HITS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R2.
           GENERATE R2.
           DISPLAY "AFTER GEN R2 HITS=" WS-HITS.
           GENERATE D2-A.
           DISPLAY "AFTER GEN D2A HITS=" WS-HITS.
           TERMINATE R2.
           CLOSE PRT.
           GOBACK.
       END PROGRAM PB5337S.
      *>--- test
      *> id: pb326_flow_report_unconditional
      *> rules: [GR-14.9.49.4-10]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.4 GR10: "If a GENERATE, INITIATE, or TERMINATE statement is executed within the range of
      *> a declarative procedure whose USE statement contains the BEFORE REPORTING phrase, the EC-FLOW-REPORT
      *> exception condition is set to exist, the result of the execution of the GENERATE, INITIATE, or
      *> TERMINATE statement is unsuccessful, and the state of the report is unchanged."
      *>
      *> THE POINT OF THIS PROGRAM IS THE UNCONDITIONAL HALF. §2023:14.6.13.1.1 gates only the RAISING of the condition on
      *> checking being enabled; "the result ... is unsuccessful, and the state of the report is unchanged" is stated outright
      *> and holds at every checking setting. This program has no >>TURN directive at all, so no checking is enabled here — and
      *> the nested GENERATE must still produce nothing.  (Its checked twin is pb326_ec_flow_report.)  It is not a COBOL-85
      *> program: §1985:XIII.4.9.3 SR3 refuses a PERFORM in a USE BEFORE REPORTING procedure whose range holds a GENERATE at
      *> compile time (COBOL7234, kb/Work PB5254; conformance:pb5254-perform-range-generate-85), and COBOL-2002 replaced that
      *> sentence by this run-time rule.
      *>
      *> The program is legal: §2023:14.9.49.3 SR10 forbids GENERATE/INITIATE/TERMINATE only "in a paragraph within a
      *> USE BEFORE REPORTING procedure", and GEN-P is a paragraph of a DIFFERENT declarative section, which SR4
      *> ("Procedure-names within a declarative section may be referenced in a different declarative section …
      *> only with a PERFORM statement") expressly permits BR-P to PERFORM.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  The single GENERATE presents DET-1; §2023:14.9.49.4 GR8/GR9d run the
      *> declarative just before the group's LINE clauses are processed, so BR-P sets WS-N to 1 and PERFORMs
      *> GEN-P, whose GENERATE is inside the range and therefore does nothing at all.  Control returns and the
      *> outer presentation composes DET-1 with WS-N = 1 (§2023:13.18.53.4 GR1/GR3 — the implicit MOVE executes when
      *> the line is printed).  The report has no RH/PH/CH/CF/PF/RF, so TERMINATE prints nothing further
      *> (§2023:14.9.46.4 GR3).  Expected: N=1.
      *>
      *> WHY N ALONE COUNTS THE DETAIL LINES.  §2023:14.9.49.4 GR8/GR9d execute the USE BEFORE REPORTING procedure
      *> ONCE per PRESENTATION of the group, immediately before its LINE clauses are processed, so WS-N IS the
      *> number of DET-1 lines presented: N=1 says "exactly one detail line", and the nested GENERATE's
      *> presentation would have re-entered BR-P (N=3, its own recursion stopping at the WS-N < 3 guard).
      *> Before kb/Work PB326 the nested GENERATE succeeded and a SECOND detail line was produced.
      *> This program used to CONFIRM that by re-reading the report file through a second SELECT with
      *> ORGANIZATION IS LINE SEQUENTIAL; that organization is a COBOL-2023 introduction (§2023:12.4.5.10.3 GR2 —
      *> the Foreword lists it among the main changes over ISO/IEC 1989:2014) and cannot appear in a COBOL-85
      *> program at all, so the read-back is gone (kb/Work PB688).  Nothing is lost: it observed the same
      *> count at the file that the declarative already observes at the source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB326RW85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb326-flow85.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-F85.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-F85 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-SEC SECTION.
           USE BEFORE REPORTING DET-1.
       BR-P.
           ADD 1 TO WS-N.
           IF WS-N < 3
               PERFORM GEN-P
           END-IF.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT.
       GEN-P.
           GENERATE DET-1.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-F85.
           GENERATE DET-1.
           TERMINATE R-F85.
           CLOSE RPT.
           DISPLAY "N=" WS-N.
           GOBACK.
       END PROGRAM PB326RW85.
      *>--- test
      *> id: pb3261_sender_first_order
      *> rules: [GR-14.9.49.4-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB3261. ISO §2023:14.9.49.4 GR11: "The exception condition
      *> that is used to determine which USE statement to select is the
      *> first one that occurs in the order of evaluation of the
      *> statement that causes the exception to exist." Every leg below
      *> fails on BOTH sides, the sending side with EC-BOUND-REF-MOD
      *> (L = 50 into an 8-position X) and the receiving side with
      *> EC-BOUND-SUBSCRIPT (I = 9 into OCCURS 3), so the declarative
      *> that runs names the side the statement evaluates first.
      *>   MOVE: §2023:14.9.25.4 GR1, identifier-1's reference modifier "is
      *>     evaluated only once, immediately before data is moved to
      *>     the first of the receiving operands", and "Item
      *>     identification for identifier-2 is performed immediately
      *>     before the data is moved" - the sender first, whichever
      *>     side carries which failure (M1-M5).
      *>   Arithmetic: §2023:14.7.7 GR4, the initial evaluation first,
      *>     then "Item identification for the receiving data items is
      *>     done as each data item is accessed" (A1-A4).
      *>   STRING: no timing of its own, so §2023:14.6.4 GR7: "the
      *>     identifiers within a statement are evaluated in left to
      *>     right order" - identifier-1 and the delimiter before
      *>     identifier-3 (S1-S2).
      *>   INITIALIZE: the same §2023:14.6.4 GR7 order puts identifier-1, the
      *>     receiver, before the REPLACING sender (I1).
      *>   EVALUATE: the NONFATAL EC-RANGE-INVALID of the first WHEN's
      *>     reversed THRU range occurs before the second WHEN's
      *>     subscript fails, so its declarative runs first; it
      *>     returns (§2023:14.6.13.1.4) and the fatal EC-BOUND-SUBSCRIPT
      *>     follows (E1).
      *> The V legs run the same shapes in range and check the values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3261SF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC X(4) OCCURS 3 TIMES.
       01 NB.
          05 N PIC 9(4) OCCURS 3 TIMES.
       01 GB.
          05 G OCCURS 3 TIMES.
             10 G1 PIC X(2).
             10 G2 PIC X(2).
       01 X  PIC X(8) VALUE "ABCDEFGH".
       01 Y  PIC X(8) VALUE "12345678".
       01 I  PIC 99 VALUE 9.
       01 L  PIC 99 VALUE 50.
       01 Z  PIC 99 VALUE 0.
       01 J  PIC 99 VALUE 2.
       01 K  PIC 99 VALUE 3.
       01 W  PIC 9(4) VALUE 1.
       01 V  PIC X VALUE "M".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-SUB-P.
           DISPLAY "  EC-BOUND-SUBSCRIPT"
           RESUME AT NEXT STATEMENT.
       D-REF SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       D-REF-P.
           DISPLAY "  EC-BOUND-REF-MOD"
           RESUME AT NEXT STATEMENT.
       D-RNG SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INVALID.
       D-RNG-P.
           DISPLAY "  EC-RANGE-INVALID".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           >>TURN EC-BOUND EC-RANGE CHECKING ON
           DISPLAY "M1 MOVE X(1:L) TO T(I)"
           MOVE X(1:L) TO T(I)
           DISPLAY "M2 MOVE T(I) TO X(1:L)"
           MOVE T(I) TO X(1:L)
           DISPLAY "M3 MOVE T(I) TO X(Z:1)"
           MOVE T(I) TO X(Z:1)
           DISPLAY "M4 MOVE X(1:L) TO N(I)"
           MOVE X(1:L) TO N(I)
           DISPLAY "M5 MOVE X(1:L) TO G(I)"
           MOVE X(1:L) TO G(I)
           DISPLAY "A1 COMPUTE N(I) = NUMVAL(X(1:L))"
           COMPUTE N(I) = FUNCTION NUMVAL(X(1:L))
           DISPLAY "A2 ADD NUMVAL(X(1:L)) TO N(I)"
           ADD FUNCTION NUMVAL(X(1:L)) TO N(I)
           DISPLAY "A3 DIVIDE NUMVAL(X(1:L)) INTO N(I)"
           DIVIDE FUNCTION NUMVAL(X(1:L)) INTO N(I)
           DISPLAY "A4 ADD NUMVAL(X(1:L)) TO W GIVING N(I)"
           ADD FUNCTION NUMVAL(X(1:L)) TO W GIVING N(I)
           DISPLAY "S1 STRING X(1:L) INTO T(I)"
           STRING X(1:L) DELIMITED BY SIZE INTO T(I)
           DISPLAY "S2 STRING X DELIMITED BY X(1:L) INTO T(I)"
           STRING X DELIMITED BY X(1:L) INTO T(I)
           DISPLAY "I1 INITIALIZE T(I) REPLACING BY X(1:L)"
           INITIALIZE T(I) REPLACING ALPHANUMERIC DATA BY X(1:L)
           DISPLAY "E1 EVALUATE V WHEN Z THRU A WHEN T(I)"
           EVALUATE V
               WHEN "Z" THRU "A" DISPLAY "  W1"
               WHEN T(I) DISPLAY "  W2"
               WHEN OTHER DISPLAY "  W3"
           END-EVALUATE
           MOVE SPACES TO TB
           MOVE ZERO TO NB
           MOVE 3 TO L
           MOVE X(1:L) TO T(J)
           MOVE X(K:2) TO G(J)
           COMPUTE N(J) = FUNCTION NUMVAL(Y(1:L))
           ADD FUNCTION NUMVAL(Y(K:2)) TO N(J)
           ADD FUNCTION NUMVAL(Y(1:2)) TO W GIVING N(K)
           STRING Y(1:L) DELIMITED BY SIZE INTO T(K)
           DISPLAY "V [" T(J) "] [" G(J) "] [" T(K) "] "
               N(J) " " N(K)
           DISPLAY "END"
           GOBACK.
       END PROGRAM PB3261SF.
      *>--- test
      *> id: pb370_exception_object_identity
      *> rules: [GR-14.9.49.4-15]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.4 GR15: "Upon entry to the associated declarative,
      *> the predefined object reference EXCEPTION-OBJECT references the
      *> exception object." That is an IDENTITY claim, and §2023:8.8.4.2.15
      *> makes object-reference equality one: the relation is true "if
      *> the object referenced by identifier-3 is the same object that
      *> is referenced by identifier-4". So each leg compares the
      *> register with the very object RAISEd AND with a second live
      *> instance of the same class: a register set to SELF, to a fresh
      *> instance, to the first object ever raised or to any other
      *> non-null object fails one of the two comparisons (a NOT = NULL
      *> test, which conformance:cases/14.6.13.1.5-Exception-objects/oo_ec_raise_object makes, passes
      *> all of them).
      *>   P1  RAISE E1 in the program: EQ-E1 and NE-E2.
      *>   P2  RAISE E2 next: NE-E1 and EQ-E2 - the register follows the
      *>       raise, it is not latched by the first one.
      *>   M1  a METHOD's own declarative (§2023:14.2.2 SR10 admits the
      *>       DECLARATIVES format in a method definition): RAISE M1 in
      *>       the method enters the method's USE, where
      *>       EXCEPTION-OBJECT is M1 and not M2. GR14 a) selects the
      *>       object-class-name-1 arm (the raised object is an instance
      *>       of PB370ER).
      *> §2023:14.6.13.1.5: "If execution of the declarative completes
      *> normally, execution continues with the statement following the
      *> RAISE statement."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370EO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB370ER
           CLASS PB370HO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 USAGE OBJECT REFERENCE PB370ER.
       01 E2 USAGE OBJECT REFERENCE PB370ER.
       01 U  USAGE OBJECT REFERENCE.
       01 H  USAGE OBJECT REFERENCE PB370HO.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-ERR SECTION.
           USE AFTER EXCEPTION OBJECT PB370ER.
       D-ERR-P.
           SET U TO EXCEPTION-OBJECT
           IF U = E1 DISPLAY "EQ-E1" ELSE DISPLAY "NE-E1" END-IF
           IF U = E2 DISPLAY "EQ-E2" ELSE DISPLAY "NE-E2" END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB370ER "NEW" RETURNING E1
           INVOKE PB370ER "NEW" RETURNING E2
           DISPLAY "P1"
           RAISE E1
           DISPLAY "P2"
           RAISE E2
           DISPLAY "M1"
           INVOKE PB370HO "NEW" RETURNING H
           INVOKE H "RAISE-ONE"
           DISPLAY "END"
           GOBACK.
       END PROGRAM PB370EO.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB370ER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB370ER.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB370HO INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB370ER.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. RAISE-ONE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 M1 USAGE OBJECT REFERENCE PB370ER.
       01 M2 USAGE OBJECT REFERENCE PB370ER.
       01 MU USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       M-ERR SECTION.
           USE AFTER EXCEPTION OBJECT PB370ER.
       M-ERR-P.
           SET MU TO EXCEPTION-OBJECT
           IF MU = M1 DISPLAY "M-EQ-M1" ELSE DISPLAY "M-NE-M1" END-IF
           IF MU = M2 DISPLAY "M-EQ-M2" ELSE DISPLAY "M-NE-M2" END-IF.
       END DECLARATIVES.
       M-MAIN SECTION.
       M-MAIN-P.
           INVOKE PB370ER "NEW" RETURNING M1
           INVOKE PB370ER "NEW" RETURNING M2
           RAISE M1
           DISPLAY "M-AFTER".
       END METHOD RAISE-ONE.
       END OBJECT.
       END CLASS PB370HO.
      *>--- test
      *> id: pb368-flow-use-name-below-2002
      *> rules: [GR-14.9.49.4-2]
      *> portable: unverified
      *>---
      *> The REJECT half of conformance:cases/14.9.49-USE/pb368_flow_use_reentrancy.
      *> EC-FLOW-USE is the exception-name ISO §2023:14.9.49.4 GR2 sets to
      *> exist, and §2023:14.6.13.1.6 Table 13 carries it as Fatal; both
      *> belong to the exception-condition facility ISO/IEC 1989:2002
      *> introduced, so naming it in a declarative below COBOL-2002 is
      *> refused with the introduction-band diagnostic COBOL0878.
      *> This fixture carries NO >>TURN directive on purpose: that would
      *> be refused first (COBOL0900 — the §2023:7.3 directive facility is
      *> itself 2002+) and the case would pin the directive's gate
      *> instead of the NAME's, which is the thing kb/Work PB368 made
      *> raisable.  The USE format-3 header takes COBOL0877 on the
      *> same compile; the .err names 0878 because the exception-name is
      *> this case's subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB368N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb368n1-absent.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC   PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1      PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DFU SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-USE.
       DFU-P.
           DISPLAY "FLOW-USE-HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN INPUT F1.
           DISPLAY "AFTER".
           STOP RUN.
      *>--- test
      *> id: pb370_use_file_beats_mode_method
      *> rules: [GR-14.9.49.4-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.4 GR5 inside a METHOD: "Within a given procedure
      *> division, a USE statement specifying file-name-1 takes
      *> precedence over any USE statements specifying an INPUT, OUTPUT,
      *> I-O, or EXTEND phrase." A method definition's procedure
      *> division is one such procedure division: §2023:14.2.2 SR10 admits
      *> the DECLARATIVES format in "a method definition", and GR4 a)
      *> selects the declaratives of the element containing the failing
      *> statement. The twin of
      *> conformance:cases/14.9.49-USE/pb370_use_file_beats_mode, run where the
      *> declaratives sit in a method over the object's files (OO is a
      *> COBOL-2002 introduction). The mode declarative is written
      *> FIRST.
      *>   F2  absent, opened INPUT by the method, named by no file USE:
      *>       the INPUT procedure runs (the control).
      *>   F1  absent, opened INPUT, named by the file USE: ONLY the
      *>       file procedure runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370UM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB370UH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE OBJECT REFERENCE PB370UH.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB370UH "NEW" RETURNING H
           INVOKE H "OPEN-BOTH"
           GOBACK.
       END PROGRAM PB370UM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB370UH INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb370um-absent-1.dat"
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "pb370um-absent-2.dat"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OPEN-BOTH.
       PROCEDURE DIVISION.
       DECLARATIVES.
       M-MODE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       M-MODE-P.
           DISPLAY "M-MODE-USE " ST1 " " ST2.
       M-FILE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       M-FILE-P.
           DISPLAY "M-FILE-USE " ST1.
       END DECLARATIVES.
       M-MAIN SECTION.
       M-MAIN-P.
           MOVE "--" TO ST1
           OPEN INPUT F2
           DISPLAY "F2 " ST2
           OPEN INPUT F1
           DISPLAY "F1 " ST1.
       END METHOD OPEN-BOTH.
       END OBJECT.
       END CLASS PB370UH.
