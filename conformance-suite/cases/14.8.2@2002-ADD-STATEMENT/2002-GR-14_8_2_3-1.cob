      *>--- conformance-case
      *> id: 2002-GR-14_8_2_3-1
      *> rules: [2002-GR-14.8.2.3-1, 2014-GR-14.9.2.3-1,
      *>    2014-DOC-A.4.2-1, 2014-GR-14.9.2.3-2, 2014-SR-14.9.2.2-1, 2002-SR-14.8.2.2-1, 2002-GR-14.8.2.3-2]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.2.3 GR1 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDF1STD.
      *> §2002:14.8.2.3 GR1 under ARITHMETIC IS STANDARD: the initial
      *> evaluation is (10**30 + H + ... + H), each partial sum the
      *> exact sum truncated to 32 significant digits (§2002:8.8.1.3.2):
      *> 10**30 + .05 has 33 digits, so every .05 is lost and C + 10**30
      *> ends 0. A 34-digit (or exact) model gives 1.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC S9(31) VALUE -1000000000000000000000000000000.
       01 H PIC SV99 VALUE .05.
       01 M PIC S9(31) VALUE -1000000000000000000000000000000.
       01 D PIC S9(31).
       01 C-E PIC -(31)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1000000000000000000000000000000 H H H H H H H H H H
               H H H H H H H H H H TO C
           MOVE C TO C-E
           DISPLAY "C=" C-E
           ADD 1000000000000000000000000000000 H H H H H H H H H H
               H H H H H H H H H H TO M GIVING D
           MOVE D TO C-E
           DISPLAY "D=" C-E
           ADD H H H H H H H H H H H H H H H H H H H H
               1000000000000000000000000000000 TO M GIVING D
           MOVE D TO C-E
           DISPLAY "D=" C-E
           STOP RUN.
