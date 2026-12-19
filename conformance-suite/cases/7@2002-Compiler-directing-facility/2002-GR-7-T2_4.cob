      *>--- conformance-case
      *> id: 2002-GR-7-T2_4
      *> rules: [2002-GR-7-T2.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 4 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability rule: never DISPLAY an unedited numeric
      *> item. Line 11 DISPLAYs WS-C (PIC 9(3)), whose device form the
      *> implementor defines (14.9.11.4 GR1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>FLAG-85 ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAG85T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 12.
       01 WS-B PIC 9(2) VALUE 30.
       01 WS-C PIC 9(3) VALUE 0.
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD WS-A WS-B GIVING WS-C
           MOVE WS-C TO WS-E
           DISPLAY "SUM " WS-E
           DISPLAY "FLAG-85 DONE"
           STOP RUN.
