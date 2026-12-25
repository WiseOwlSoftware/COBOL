      *>--- conformance-case
      *> id: 2002-SR-8_8_3_2-2
      *> rules: [2002-SR-8.8.3.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_8_3_2-2-control
      *>---
      *> §2002:8.8.3.2 SR2 (Concatenation expressions). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1545 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAT161.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  WS-A  PIC X(161) VALUE
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
           "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB" &
           "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB".
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
