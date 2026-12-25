      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-2
      *> rules: [2002-SR-8.4.1.2.2-2, 2014-SR-8.4.1.2.2-2,
      *>    SR-8.4.2.3.3-2, 1985-SR-IV.4.3.8.2.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-8_4_1_2_2-2-control
      *>---
      *> §2002:8.4.1.2.2 SR2 (Subscripts). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2096 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY WS-ITEM (1).
           STOP RUN.
