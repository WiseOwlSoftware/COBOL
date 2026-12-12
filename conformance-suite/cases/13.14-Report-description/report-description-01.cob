      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c27_global_report_counters
      *> rules: [GR-13.14.4-1]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.14.4 GR1 — a GLOBAL report's groups and counters are
      *> global
      *> "If GLOBAL is specified, report-name-1 and all its constituent
      *> report groups, its PAGE-COUNTER and LINE-COUNTER, and any sum
      *> counters defined in report-name-1 are global."
      *> cite.py --check 13.14.4 "If GLOBAL is specified, report-name-1
      *>   and all its constituent report groups, its PAGE-COUNTER and
      *>   LINE-COUNTER, and any sum counters defined in report-name-1
      *>   are global" -> OK §2023:13.14.4 GR1
      *> Supporting rules (each --check OK):
      *>   §2023:8.4.6.2.1 "A global name may be referenced in the source
      *>     element in which it is declared or in any source elements
      *>     that are directly or indirectly contained within that
      *>     source element"
      *>   §2023:8.4.3.15.3 SR1 "In the procedure division, PAGE-COUNTER and
      *>     LINE-COUNTER may be referenced in any context where an
      *>     integer data item may appear"
      *>   §2023:13.18.35.4 GR5b.3 "if that report group is the first body
      *>     group to be printed on the current page, the line number is
      *>     given by the FIRST DETAIL integer; otherwise ... adding
      *>     integer-2 to the current value of the report's
      *>     LINE-COUNTER"
      *>   §2023:13.18.35.4 GR6 "the report's LINE-COUNTER is set equal to
      *>     that line number"
      *>   §2023:13.18.54.4 GR2 "The sum counter is set to zero ... when the
      *>     INITIATE statement"; 5) "the data-name is the name of the
      *>     sum counter"; 7) c) 1. "if no UPON phrase is specified,
      *>     whenever any GENERATE statement is executed for the current
      *>     report or any detail defined for the current report"; 12)
      *>     procedure division statements may alter the content of sum
      *>     counters.
      *>   §2023:14.9.16.3 SR3 "the file description entry associated with
      *>     that report description entry shall contain a GLOBAL
      *>     clause" (why the FD is GLOBAL too: L1C27C GENERATEs a
      *>     containing program's detail)
      *>
      *> DERIVATION (FIRST DETAIL 3; DET-1 is LINE PLUS 1; TOT-N sums
      *> WS-N at every GENERATE):
      *>   A: INITIATE -> PC=1, LC=0, TOT-N=0. WS-N=5, GENERATE DET-1:
      *>      first body group on the page -> line 3, LC=3; TOT-N=5
      *>                                     -> "A1 PC= 1 LC= 3 SUM=  5"
      *>   C (contained; the names reach it only through GLOBAL):
      *>      WS-N=7, GENERATE DET-1 -> LC=4, TOT-N=12;
      *>      GENERATE DET-1 OF R-1 -> LC=5, TOT-N=19; PAGE-COUNTER is 1
      *>                                     -> "C  PC= 1 LC= 5 SUM= 19"
      *>      MOVE 100 TO TOT-N (the containing program's sum counter).
      *>   A: LINE-COUNTER and TOT-N are the SAME items C used
      *>                                     -> "A2 PC= 1 LC= 5 SUM=100"
      *>      GENERATE DET-1 (WS-N still 7) -> LC=6, TOT-N=107
      *>                                     -> "A3 PC= 1 LC= 6 SUM=107"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R-FL ASSIGN TO "L1C27B.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD R-FL GLOBAL REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9   VALUE 0 GLOBAL.
       01 WS-PC  PIC 99  VALUE 0 GLOBAL.
       01 WS-LC  PIC 99  VALUE 0 GLOBAL.
       01 WS-T   PIC 999 VALUE 0 GLOBAL.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       01  WS-T-E PIC ZZ9.
       REPORT SECTION.
       RD R-1 IS GLOBAL CONTROL IS FINAL
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 25.
       01 DET-1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-N.
       01 TOT TYPE CF FINAL LINE PLUS 1.
          02 TOT-N COLUMN 1 PIC 999 SUM WS-N.
       PROCEDURE DIVISION.
       A-1.
           OPEN OUTPUT R-FL.
           INITIATE R-1.
           MOVE 5 TO WS-N.
           GENERATE DET-1.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE TOT-N TO WS-T.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           MOVE WS-T TO WS-T-E
           DISPLAY "A1 PC=" WS-PC-E " LC=" WS-LC-E " SUM=" WS-T-E.
           CALL "L1C27C".
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE TOT-N TO WS-T.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           MOVE WS-T TO WS-T-E
           DISPLAY "A2 PC=" WS-PC-E " LC=" WS-LC-E " SUM=" WS-T-E.
           GENERATE DET-1.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE TOT-N TO WS-T.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           MOVE WS-T TO WS-T-E
           DISPLAY "A3 PC=" WS-PC-E " LC=" WS-LC-E " SUM=" WS-T-E.
           TERMINATE R-1.
           CLOSE R-FL.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       01  WS-T-E PIC ZZ9.
       PROCEDURE DIVISION.
       C-1.
           MOVE 7 TO WS-N.
           GENERATE DET-1.
           GENERATE DET-1 OF R-1.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER OF R-1 TO WS-LC.
           MOVE TOT-N TO WS-T.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           MOVE WS-T TO WS-T-E
           DISPLAY "C  PC=" WS-PC-E " LC=" WS-LC-E " SUM=" WS-T-E.
           MOVE 100 TO TOT-N.
           EXIT PROGRAM.
       END PROGRAM L1C27C.
       END PROGRAM L1C27B.
      *>--- test
      *> id: pb1285-report-in-no-clause
      *> rules: [SR-13.14.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1285. ISO/IEC 1989:2023 13.14.3 SR1: "There shall be one and only one REPORT clause specifying
      *> report-name-1 in a given file description entry." (cite.py OK). R-B has a report description entry and
      *> no file description entry names it (COBOL2714, which replaced the not-implemented code this arm
      *> carried).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1285N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1285-n3.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-A.
       REPORT SECTION.
       RD R-A.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       RD R-B.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-A
           GENERATE DET-A
           TERMINATE R-A
           CLOSE RPT
           STOP RUN.
      *>--- test
      *> id: pb1285-report-in-two-clauses
      *> rules: [SR-13.14.3-1, SR-13.18.46.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1285. ISO/IEC 1989:2023 13.18.46.3 SR2: "Each report-name-1 may appear in only one REPORT
      *> clause." (cite.py OK), and 13.14.3 SR1: "There shall be one and only one REPORT clause specifying
      *> report-name-1 in a given file description entry." Both FDs name R-A (COBOL2714); before PB1285 the
      *> second was ignored and the report went to the first file alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1285N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1285-n2.rpt".
           SELECT RPT2 ASSIGN TO "pb1285-n2b.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-A.
       FD RPT2 REPORT IS R-A.
       REPORT SECTION.
       RD R-A.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-A
           GENERATE DET-A
           TERMINATE R-A
           CLOSE RPT
           STOP RUN.
      *>--- test
      *> id: pb483_control_final_first
      *> rules: [SR-13.14.3-2, GR-13.18.16.4-2, FMT-13.18.16.2]
      *> accept: [85, 2002]
      *>---
      *> ISO 13.18.16.2 (CONTROL clause general format, rendered from the PDF): the second operand form is
      *> FINAL [ data-name-1 ] ... - FINAL is written ONCE, FIRST, and the ellipsis applies only to the bracket
      *> enclosing data-name-1 (5.2.7: "the ellipsis applies to the portion of the format between the
      *> determined pair of delimiters").  13.18.16.4 GR2: "FINAL, if specified, is associated with the highest
      *> level in the hierarchy."  13.14.3 SR2: "The clauses that follow report-name-1 may appear in any
      *> order", and 13.18.39.3 SR4: "The HEADING, FIRST DETAIL, LAST CONTROL HEADING, LAST DETAIL, and FOOTING
      *> phrases may be written in any order" - an ORDER licence, exercised below (CONTROL after PAGE; LAST
      *> DETAIL before HEADING before FIRST DETAIL), which kb/Work PB483's once-only screens must not refuse.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  13.18.16.4 GR3: the first GENERATE saves WS-K (1) as the prior
      *> control; the second finds it unchanged; the third finds 2, so "control break processing for that level
      *> and any lower levels is performed" - WS-K is the minor level, FINAL the major (GR1/GR2), so ONLY the
      *> CF WS-K group is produced.  14.9.46.4 GR3 b): at TERMINATE "Each control footing is printed, if
      *> defined, beginning with the minor control footing ... as though a control break has been sensed in
      *> the most major control data item" - CF WS-K, then CF FINAL.  Each USE BEFORE REPORTING procedure
      *> DISPLAYs its group's name just before the group is produced, so the three lines are, in order:
      *>   BEFORE CF WS-K / BEFORE CF WS-K / BEFORE CF FINAL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB483CFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb483cff.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1
           PAGE LIMIT IS 30 LINES LAST DETAIL 25 HEADING 1
           FIRST DETAIL 3
           CONTROLS ARE FINAL WS-K.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
          02 COLUMN 3 PIC 9 SOURCE WS-K.
       01 CF-K TYPE CF WS-K LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "CF-K".
       01 CF-F TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "CF-F".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BK-SEC SECTION.
           USE BEFORE REPORTING CF-K.
       BK-P.
           DISPLAY "BEFORE CF WS-K".
       BF-SEC SECTION.
           USE BEFORE REPORTING CF-F.
       BF-P.
           DISPLAY "BEFORE CF FINAL".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           GENERATE DET-A.
           MOVE 2 TO WS-K.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           EXIT PROGRAM.
       END PROGRAM PB483CFF.
