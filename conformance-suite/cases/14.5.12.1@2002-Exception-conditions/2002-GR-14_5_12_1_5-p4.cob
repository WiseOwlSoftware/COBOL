      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-p4
      *> rules: [2002-GR-14.5.12.1.5-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 p4 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECDESC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC 99 VALUE 10.
       01 Z PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           DIVIDE Z INTO Y
               ON SIZE ERROR DISPLAY "ZERO DIVIDE"
               NOT ON SIZE ERROR DISPLAY "NO ZERO DIVIDE"
           END-DIVIDE
           DISPLAY Y
           STOP RUN.
