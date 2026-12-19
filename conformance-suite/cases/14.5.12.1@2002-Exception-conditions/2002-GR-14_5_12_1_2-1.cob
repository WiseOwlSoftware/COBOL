      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_2-1
      *> rules: [2002-GR-14.5.12.1.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.2 GR1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO N
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-ADD
           MOVE N TO N-E
           DISPLAY "N=" N-E
           DISPLAY "CONTINUED"
           STOP RUN.
