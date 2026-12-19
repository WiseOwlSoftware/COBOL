      *>--- conformance-case
      *> id: 2002-GR-7-T2_1
      *> rules: [2002-GR-7-T2.1]
      *> accept: [2002]
      *> files: [CCONV.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 1 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WEAK: Table 2: CALL-CONVENTION | Compilation; 7 p4: the
      *> compilation stage completes the compilation process utilizing
      *> the structured compilation group; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           REPLACE ==DO-CALL== BY ==CALL "SUBPROG"==.
           DISPLAY "START"
           COPY CCONV.
           DO-CALL
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
