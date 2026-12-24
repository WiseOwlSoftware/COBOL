      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_2-3
      *> rules: [2014-GR-8.8.1.3.1.3.2-3, 2014-GR-11.9.9.2-2]
      *> accept: [2014]
      *> requires: [A.3-10, A.3-14, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.2 GR3 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGE.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 1000000000000000000000000000002.
       01 N PIC 9(31) VALUE 9999999999999999999999999999999.
       01 R PIC 9(31) VALUE 0.
       01  R-E PIC ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = A + .5
           MOVE R TO R-E
           DISPLAY "A " R-E
           COMPUTE R ROUNDED MODE IS TRUNCATION = A + .5
           MOVE R TO R-E
           DISPLAY "B " R-E
           MOVE 0 TO R
           COMPUTE R = N + .5
               ON SIZE ERROR DISPLAY "C SIZE"
               NOT ON SIZE ERROR
               MOVE R TO R-E
               DISPLAY "C " R-E
           END-COMPUTE
           STOP RUN.
