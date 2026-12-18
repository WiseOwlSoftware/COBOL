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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 10.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
           DIVIDE A BY Z GIVING R
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           DISPLAY R
           STOP RUN.
