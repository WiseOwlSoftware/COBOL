      *>--- conformance-case
      *> id: 2014-SR-8_8_3_2-1-2
      *> rules: [2014-SR-8.8.3.2-1, 2002-SR-8.8.3.2-1, SR-8.8.3.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_3_2-1-2-control
      *>---
      *> §2014:8.8.3.2 SR1 (Concatenation expressions). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1540 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
<<         MOVE "1" & B"0" TO W
           DISPLAY W
           STOP RUN.
