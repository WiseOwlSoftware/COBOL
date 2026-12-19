      *>--- conformance-case
      *> id: 2002-GR-3_3-1
      *> rules: [2002-GR-3.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.3 GR1 (Conformance to this International Standard). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Run unit 'is composed of one or more runtime
      *> modules'; the expected values are right, but DISPLAY of WS-VAL,
      *> an unedited numeric item, breaks the suite's portability rule;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(2) VALUE 5.
       01 WS-OUT PIC Z9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY REFERENCE WS-VAL
           MOVE WS-VAL TO WS-OUT
           DISPLAY "MAIN GOT " WS-OUT
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(2).
       PROCEDURE DIVISION USING LK-VAL.
           DISPLAY "IN SUBPROG"
           ADD 10 TO LK-VAL
           GOBACK.
       END PROGRAM SUBPROG.
