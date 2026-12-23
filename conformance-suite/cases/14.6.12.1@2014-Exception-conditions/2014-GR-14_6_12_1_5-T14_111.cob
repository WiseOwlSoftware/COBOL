      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_111
      *> rules: [2014-GR-14.6.12.1.5-T14.111]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 111 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r33 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-EXPONENTIATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T14X111.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE 0.
       01 B PIC S9(4) VALUE 0.
       01 R PIC S9(4) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-EXPONENTIATION.
       D1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "BEFORE"
           COMPUTE R = A ** B
           DISPLAY "AFTER"
           STOP RUN.
