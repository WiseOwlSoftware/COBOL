      *>--- conformance-case
      *> id: 2002-FMT-13_13_1
      *> rules: [2002-FMT-13.13.1, 2014-FMT-13.18.38.1,
      *>    2014-SR-12.4.4.2-11, 2014-FMT-13.18.37.1,
      *>    2002-SR-12.3.4.2-12, 2002-FMT-13.16.35.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.13.1 (Report group description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGFMT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RGF1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC S9(3) VALUE -12.
       01  WS-N   PIC 9 VALUE 2.
       01  WS-TXT PIC X(2) VALUE "AB".
       01  WS-TAB.
           05  WS-E PIC 9 OCCURS 3 VALUE 7.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 50 LINES 80 COLUMNS.
       01  DL TYPE DETAIL LINE PLUS 1 NEXT GROUP PLUS 1.
           05  AMT COLUMN 1 PIC S9(3) SIGN LEADING SEPARATE
               SOURCE WS-AMT.
           05  COLUMN 6 PIC X(4) JUSTIFIED RIGHT SOURCE WS-TXT.
           05  COLUMN 11 PIC N(2) USAGE NATIONAL VALUE N"NN".
           05  COLUMN 14 PIC 9 OCCURS 3 STEP 2 VARYING I FROM 1 BY 1
               SOURCE WS-E(I).
           05  COLUMN 21 PIC 9 OCCURS 1 TO 3 DEPENDING ON WS-N STEP 1
               SOURCE WS-N.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1 PIC S9(4) SIGN TRAILING SEPARATE SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           INITIATE R1
           GENERATE DL
           TERMINATE R1
           CLOSE F1
           DISPLAY "RG FORMS OK"
           STOP RUN.
