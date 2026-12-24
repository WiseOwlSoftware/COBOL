      *>--- conformance-case
      *> id: 2014-FMT-13_18_38_1-3
      *> rules: [2014-FMT-13.18.38.1, 2014-SR-13.18.38.2-24]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.1 (OCCURS clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF064.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rfr.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1 REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       REPORT SECTION.
       RD RPT.
       01 D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X OCCURS 1 TO 3 TIMES DEPENDING N
               STEP 2 VALUE "x".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           INITIATE RPT
           GENERATE D1
           TERMINATE RPT
           CLOSE F1
           DISPLAY "OK"
           STOP RUN.
