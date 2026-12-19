      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-8-legal
      *> rules: [2002-SR-8.4.2.2.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR8 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR8:
      *> with a BY VALUE formal parameter, argument-1 shall be of class
      *> numeric, object, or pointer. The test DISPLAYs D PIC 9(4), an
      *> unedited numeric item; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC S9(9).
       01 R PIC S9(9).
       PROCEDURE DIVISION USING BY VALUE N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(9) VALUE 21.
       01 D PIC Z(3)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER(A) TO D
           DISPLAY D
           MOVE FUNCTION DOUBLER(5) TO D
           DISPLAY D
           MOVE FUNCTION DOUBLER(A + 1) TO D
           DISPLAY D
           STOP RUN.
       END PROGRAM MAINP.
