      *>--- conformance-case
      *> id: 2002-FMT-15_6_1
      *> rules: [2002-FMT-15.6.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.6.1 (ABS function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NEG PIC S9(3) VALUE -42.
       01 W-POS PIC S9(3) VALUE 17.
       01 W-RES PIC 9(3).
       PROCEDURE DIVISION.
           COMPUTE W-RES = FUNCTION ABS ( W-NEG )
           DISPLAY W-RES
           COMPUTE W-RES = FUNCTION ABS ( W-POS )
           DISPLAY W-RES
           COMPUTE W-RES = FUNCTION ABS ( -7 - 5 )
           DISPLAY W-RES
           STOP RUN.
