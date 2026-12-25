      *>--- conformance-case
      *> id: 2014-SR-8_3_2-6-2
      *> rules: [2014-SR-8.3.2-6, 2002-SR-8.3.2-6, SR-8.3.5-6,
      *>    1985-SR-IV.4.2.1-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}, unclosed: "the second
      *>    pseudo-text of REPLACE has no closing delimiter"}
      *> control: 2014-SR-8_3_2-6-2-control
      *>---
      *> §2014:8.3.2 SR6 (Lexical elements). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2449 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTUNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         REPLACE ==XX1== BY ==AAA.
           DISPLAY XX1.
           STOP RUN.
