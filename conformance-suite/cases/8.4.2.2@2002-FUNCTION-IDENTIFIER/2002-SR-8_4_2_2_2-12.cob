      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-12
      *> rules: [2002-SR-8.4.2.2.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR12 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TESTBIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC 1(8) USAGE BIT.
       01 R PIC 9.
       PROCEDURE DIVISION USING BY REFERENCE B RETURNING R.
           IF B = B"00000001"
               MOVE 1 TO R
           ELSE
               MOVE 0 TO R
           END-IF
           GOBACK.
       END FUNCTION TESTBIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TESTBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC 1(8) USAGE BIT OCCURS 3 TIMES.
       01 W PIC 9.
       PROCEDURE DIVISION.
           MOVE B"00000000" TO ELEM(1)
           MOVE B"00000001" TO ELEM(2)
           MOVE B"00000000" TO ELEM(3)
           COMPUTE W = FUNCTION TESTBIT(ELEM(1 + 1))
           DISPLAY "RESULT " W
           COMPUTE W = FUNCTION TESTBIT(ELEM(3))
           DISPLAY "RESULT " W
           STOP RUN.
       END PROGRAM MAINPROG.
