      *>--- conformance-case
      *> id: 2014-GR-8_4_2_14_3-1
      *> rules: [2014-GR-8.4.2.14.3-1, 2002-GR-8.4.2.13.3-1,
      *>    GR-8.4.3.14.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.14.3 GR1 (LINAGE-COUNTER). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LC1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F5 ASSIGN TO "LC1A.TXT".
           SELECT F100 ASSIGN TO "LC1B.TXT".
           SELECT FD3 ASSIGN TO "LC1C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD F5 LINAGE IS 5 LINES.
       01 R5 PIC X(4).
       FD F100 LINAGE IS 100 LINES.
       01 R100 PIC X(4).
       FD FD3 LINAGE IS PGS LINES.
       01 RD3 PIC X(4).
       WORKING-STORAGE SECTION.
       01 PGS PIC 9(3) VALUE 20.
       01 LN PIC 99.
       01 LE PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F5 F100 FD3
           MOVE FUNCTION LENGTH(LINAGE-COUNTER OF F5) TO LE
           DISPLAY "L5=" LE
           MOVE FUNCTION LENGTH(LINAGE-COUNTER OF F100) TO LE
           DISPLAY "L100=" LE
           MOVE FUNCTION LENGTH(LINAGE-COUNTER OF FD3) TO LE
           DISPLAY "LD=" LE
           CLOSE F5 F100 FD3
           STOP RUN.
