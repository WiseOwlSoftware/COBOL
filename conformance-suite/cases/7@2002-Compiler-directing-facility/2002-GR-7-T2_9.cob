      *>--- conformance-case
      *> id: 2002-GR-7-T2_9
      *> rules: [2002-GR-7-T2.9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 9 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Table 2: PROPAGATE | Compilation; the directive
      *> need only be accepted. DISPLAY WS-C shows an unedited numeric
      *> item, whose device form the suite's portability rules forbid;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 7.
       01 WS-B PIC 9(2) VALUE 5.
       01 WS-C PIC 9(3) VALUE 0.
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD WS-A TO WS-B GIVING WS-C
           MOVE WS-C TO WS-E
           DISPLAY "SUM=" WS-E
           DISPLAY "PROPAGATE ACCEPTED"
           STOP RUN.
       END PROGRAM PROPTEST.
