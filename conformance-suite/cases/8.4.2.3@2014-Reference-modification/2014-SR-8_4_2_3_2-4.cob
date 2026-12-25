      *>--- conformance-case
      *> id: 2014-SR-8_4_2_3_2-4
      *> rules: [2014-SR-8.4.2.3.2-4, 2002-SR-8.4.2.3.2-4,
      *>    SR-8.4.3.3.3-4, 1985-SR-IV.4.3.8.4.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-8_4_2_3_2-4-control
      *>---
      *> §2014:8.4.2.3.2 SR4 (Reference-modification). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0844 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9SR4L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC X(4) VALUE "0002".
       01 W  PIC X(5) VALUE "ABCDE".
       01 R  PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
<<         MOVE W(1:XE) TO R
           STOP RUN.
