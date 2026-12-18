      *>--- conformance-case
      *> id: 2002-GR-8_8_1_2-p1
      *> rules: [2002-GR-8.8.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.2 p1 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATARITH.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 7.
       01 B PIC 99 VALUE 5.
       01 R PIC 999.
       PROCEDURE DIVISION.
           COMPUTE R = A + B * 2
           DISPLAY R
           ADD A TO B
           DISPLAY B
           DISPLAY "NATIVE OK"
           STOP RUN.
