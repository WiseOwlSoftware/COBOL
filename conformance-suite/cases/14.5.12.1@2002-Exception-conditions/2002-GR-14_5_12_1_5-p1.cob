      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-p1
      *> rules: [2002-GR-14.5.12.1.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 p1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> EC-SIZE-ZERO-DIVIDE | Fatal | Division by zero; fatal GR1: a
      *> conditional phrase without NOT means the non-fatal procedures
      *> apply, so the SIZE ERROR imperative runs; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 10.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9(3) VALUE 123.
       01 R-ED PIC ZZ9.
       PROCEDURE DIVISION.
           DIVIDE A BY Z GIVING R
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           MOVE R TO R-ED
           DISPLAY R-ED
           STOP RUN.
