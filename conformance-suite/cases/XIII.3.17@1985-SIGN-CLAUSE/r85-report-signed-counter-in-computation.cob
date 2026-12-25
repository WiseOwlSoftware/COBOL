      *>--- conformance-case
      *> id: r85-report-signed-counter-in-computation
      *> rules: [1985-GR-XIII.3.17.4-4]
      *> accept: [85]
      *> requires: [A.3-15, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.17.4 GR4: "Every numeric data description entry
      *> whose PICTURE contains the character 'S' is a signed numeric
      *> data description entry. If a SIGN clause applies to such an
      *> entry and conversion is necessary for purposes of computation
      *> or comparisons, conversion takes place automatically."
      *> TOT, with SIGN IS LEADING SEPARATE, names the sum counter
      *> (§1985:XIII.3.19.4 GR5). The two detail groups add -20 and 5
      *> to it, so it holds -15 before the footing is presented. TOT *
      *> 2 is -30, a binary item that holds -14 is greater than TOT,
      *> and ADD 20 makes it 5: as the counter is signed, each
      *> operation sees the value and not the characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RSGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "p85rsgn.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  P REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-VAL PIC S9(3).
       01  WS-BIN PIC S9(4) BINARY VALUE -14.
       01  WS-E PIC ---9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X VALUE "D".
       01  CFF TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  TOT COLUMN 1 PIC S9(3) SIGN IS LEADING SEPARATE
               SUM WS-VAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SHOW-SUM SECTION.
           USE BEFORE REPORTING CFF.
       SHOW-SUM-PARA.
           MOVE TOT TO WS-E.
           DISPLAY "[" WS-E "]".
           COMPUTE WS-E = TOT * 2.
           DISPLAY "[" WS-E "]".
           IF TOT < WS-BIN DISPLAY "LESS" ELSE DISPLAY "NOT LESS".
           ADD 20 TO TOT.
           MOVE TOT TO WS-E.
           DISPLAY "[" WS-E "]".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT P.
           INITIATE RPT.
           MOVE -20 TO WS-VAL.
           GENERATE DL.
           MOVE 5 TO WS-VAL.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE P.
           STOP RUN.
