      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_113
      *> rules: [2014-GR-14.6.12.1.5-T14.113, GR-14.6.13.1.6-T13.138]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 113 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r33 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T14X113.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE 0.
       01 B PIC S9(4) VALUE 0.
       01 R PIC S9(4) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
       D1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "BEFORE"
           COMPUTE R = 10 ** 5000 * 10 ** 5000
           DISPLAY "AFTER"
           STOP RUN.
