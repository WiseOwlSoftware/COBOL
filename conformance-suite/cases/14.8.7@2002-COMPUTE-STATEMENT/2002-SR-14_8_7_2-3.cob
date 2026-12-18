      *>--- conformance-case
      *> id: 2002-SR-14_8_7_2-3
      *> rules: [2002-SR-14.8.7.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.7.2 SR3 (COMPUTE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1   PIC 1(4) VALUE B"1100".
       01  B2   PIC 1(4) VALUE B"1010".
       01  R    PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = B1 B-AND ALL B"1"
           DISPLAY R
           COMPUTE R = B2 B-OR ALL B"0"
           DISPLAY R
           COMPUTE R = B1 B-XOR ALL B"1"
           DISPLAY R
           STOP RUN.
