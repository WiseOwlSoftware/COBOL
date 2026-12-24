      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3-p1
      *> rules: [2014-GR-8.8.1.3-p1]
      *> accept: [2014]
      *> requires: [A.3-16, A.3-22, arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.3 p1 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATUSE.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BC USAGE BINARY-CHAR VALUE 1.
       01 BS USAGE BINARY-SHORT VALUE 1.
       01 BL USAGE BINARY-LONG VALUE 1.
       01 BD USAGE BINARY-DOUBLE VALUE 1.
       01 FS USAGE FLOAT-SHORT VALUE 0.1.
       01 FL USAGE FLOAT-LONG VALUE 0.1.
       01 FL2 USAGE FLOAT-LONG VALUE 0.2.
       01 FX USAGE FLOAT-EXTENDED VALUE 0.1.
       01 FX2 USAGE FLOAT-EXTENDED VALUE 0.2.
       01 W PIC 9V99.
       01 R PIC 9.99.
       01 V PIC 9V9(25).
       01 E PIC 9.9(25).
       PROCEDURE DIVISION.
           COMPUTE W = BC / 3 * 3
           MOVE W TO R
           DISPLAY "BC=" R
           COMPUTE W = BS / 3 * 3
           MOVE W TO R
           DISPLAY "BS=" R
           COMPUTE W = BL / 3 * 3
           MOVE W TO R
           DISPLAY "BL=" R
           COMPUTE W = BD / 3 * 3
           MOVE W TO R
           DISPLAY "BD=" R
           COMPUTE V = FS + FL2
           MOVE V TO E
           DISPLAY "FS=" E
           COMPUTE V = FL + FL2
           MOVE V TO E
           DISPLAY "FL=" E
           COMPUTE V = FX + FX2
           MOVE V TO E
           DISPLAY "FX=" E
           STOP RUN.
