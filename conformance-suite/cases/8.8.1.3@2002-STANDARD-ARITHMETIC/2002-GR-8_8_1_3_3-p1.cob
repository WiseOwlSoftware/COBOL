      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_3-p1
      *> rules: [2002-GR-8.8.1.3.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.3 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBT2.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9V9 VALUE -2.5.
       01 B PIC S9V9 VALUE -4.0.
       01 R PIC S9V9.
       01 D PIC -9.9.
       PROCEDURE DIVISION.
           COMPUTE R = A - B
           MOVE R TO D
           DISPLAY D
           COMPUTE R = A + (- B)
           MOVE R TO D
           DISPLAY D
           STOP RUN.
