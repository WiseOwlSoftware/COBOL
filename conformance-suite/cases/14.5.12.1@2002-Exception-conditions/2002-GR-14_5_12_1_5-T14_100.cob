      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_100
      *> rules: [2002-GR-14.5.12.1.5-T14.100, GR-14.6.13.1.6-T13.136]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 100 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-EXPONENTIATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE 0.
       01 B PIC S9(4) VALUE 0.
       01 R PIC S9(4) VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           COMPUTE R = A ** B
           DISPLAY "AFTER"
           STOP RUN.
