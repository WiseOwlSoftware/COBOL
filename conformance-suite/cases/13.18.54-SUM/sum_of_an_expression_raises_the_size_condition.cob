      *>--- conformance-case
      *> id: sum_of_an_expression_raises_the_size_condition
      *> rules: [GR-13.18.54.4-3, 2014-GR-13.18.54.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR3 (§2014:13.18.54.3 GR3): the adding is
      *> consistent with "the ADD statement with the ON SIZE ERROR
      *> phrase or, in the case of an arithmetic expression, the
      *> COMPUTE statement with the ON SIZE ERROR phrase", and "if a
      *> size error occurs, the EC-REPORT-SUM-SIZE exception condition
      *> is set to exist". The counter has one digit. The first
      *> GENERATE adds 2 * 2, the second one 3 * 3, and 13 has two
      *> digits. The condition is fatal and checked, so the declarative
      *> runs and the run unit ends after it. Fails if the addition of
      *> an expression sets no condition, or that of COMPUTE.
        >>TURN EC-REPORT-SUM-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10SUMEX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M10SUMEX.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  D TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  COLUMN 1 PIC 9 SUM (K * K).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-SUM-SIZE.
       S-P.
           DISPLAY "RAISED".
       END DECLARATIVES.
       M-1 SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R
           GENERATE D
           DISPLAY "FIRST DONE"
           MOVE 3 TO K
           GENERATE D
           DISPLAY "SECOND DONE"
           STOP RUN.
