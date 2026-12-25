      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-1
      *> rules: [2002-SR-8.4.2.2.2-1, 2014-SR-8.4.2.2.2-1,
      *>    SR-8.4.3.2.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_2_2_2-1-control
      *>---
      *> §2002:8.4.2.2.2 SR1 (Function-identifier). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1632 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
<<         MOVE "HELLO" TO FUNCTION UPPER-CASE(WS-X).
           DISPLAY WS-X.
           STOP RUN.
