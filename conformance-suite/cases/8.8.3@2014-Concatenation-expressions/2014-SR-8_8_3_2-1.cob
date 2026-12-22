      *>--- conformance-case
      *> id: 2014-SR-8_8_3_2-1
      *> rules: [2014-SR-8.8.3.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.3.2 SR1 (Concatenation expressions). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1541 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           MOVE "X" & ALL "Y" TO W
           DISPLAY W
           STOP RUN.
