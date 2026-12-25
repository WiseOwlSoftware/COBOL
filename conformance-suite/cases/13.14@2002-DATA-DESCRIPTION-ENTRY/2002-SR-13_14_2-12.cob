      *>--- conformance-case
      *> id: 2002-SR-13_14_2-12
      *> rules: [2002-SR-13.14.2-12, 2014-SR-13.16.2-12, SR-13.16.3-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_14_2-12-ok
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR12 (Data description entry). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1555 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5).
<<     01 WS-B SAME AS WS-A VALUE "HELLO".
       PROCEDURE DIVISION.
           MOVE "HELLO" TO WS-B
           DISPLAY WS-B
           STOP RUN.
