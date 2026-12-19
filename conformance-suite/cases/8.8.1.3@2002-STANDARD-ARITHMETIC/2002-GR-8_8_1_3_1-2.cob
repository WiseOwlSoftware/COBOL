      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1-2
      *> rules: [2002-GR-8.8.1.3.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.1 GR2 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZUNDER.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 5.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE X = 10 ** -99999999
               ON SIZE ERROR DISPLAY "UNDERFLOW SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
