      *>--- conformance-case
      *> id: 2002-RV-15_62-p1
      *> rules: [2002-RV-15.62-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.62 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 15.62 p1: RANDOM returns a pseudo-random number
      *> from a rectangular distribution; no rule fixes how many of 1000
      *> values in a given sequence fall below 0.5; what the text leaves
      *> to the implementor, which this test does not show: 15.3.1 p7: a
      *> numeric function without an equivalent arithmetic expression
      *> has its returned value 'implementor-defined unless otherwise
      *> specified'. The generator, and so the 400-600 count, is left
      *> open; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANDDST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-R      PIC S9V9(9).
       01 W-I      PIC 9(4).
       01 W-BAD    PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION RANDOM (13)
           IF W-R < 0 OR W-R NOT < 1
               ADD 1 TO W-BAD
           END-IF
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 1000
               COMPUTE W-R = FUNCTION RANDOM
               IF W-R < 0 OR W-R NOT < 1
                   ADD 1 TO W-BAD
               END-IF
           END-PERFORM
           IF W-BAD = 0
               DISPLAY "RANDOM IN RANGE"
           ELSE
               DISPLAY "RANDOM OUT OF RANGE"
           END-IF
           STOP RUN.
