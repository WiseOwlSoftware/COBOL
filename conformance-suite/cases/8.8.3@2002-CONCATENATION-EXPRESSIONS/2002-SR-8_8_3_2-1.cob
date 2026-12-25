      *>--- conformance-case
      *> id: 2002-SR-8_8_3_2-1
      *> rules: [2002-SR-8.8.3.2-1, SR-8.8.3.2-1, 2014-SR-8.8.3.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_8_3_2-1-control
      *>---
      *> §2002:8.8.3.2 SR1 (Concatenation expressions). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1540 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATMIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-A PIC X(4) VALUE "AB" & N"CD".
       PROCEDURE DIVISION.
           DISPLAY WS-A
           STOP RUN.
