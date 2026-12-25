      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p12
      *> rules: [2002-SR-8.3.1.1.1-p12, 2014-SR-8.3.1.1.1-p12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2002-SR-8_3_1_1_1-p12-control
      *>---
      *> §2002:8.3.1.1.1 p12 (COBOL words). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1639 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM IS EXTERNAL AS "SHARED-ITEM" PIC X(5).
       PROCEDURE DIVISION.
<<         MOVE "HELLO" TO SHARED-ITEM
           DISPLAY WS-ITEM
           STOP RUN.
