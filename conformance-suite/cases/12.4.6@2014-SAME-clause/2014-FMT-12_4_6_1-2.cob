      *>--- conformance-case
      *> id: 2014-FMT-12_4_6_1-2
      *> rules: [2014-FMT-12.4.6.1, FMT-12.4.6.4.2, 2002-FMT-12.3.6.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.4.6.1 (SAME clause). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "a1.dat".
           SELECT S1 ASSIGN TO "s1.dat".
       I-O-CONTROL.
           SAME SORT S1 F1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X.
       SD S1.
       01 R2 PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
