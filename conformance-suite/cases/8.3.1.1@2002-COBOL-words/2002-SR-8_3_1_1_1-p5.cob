      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p5
      *> rules: [SR-8.3.2.2-p5, 2002-SR-8.3.1.1.1-p5,
      *>    2014-SR-8.3.1.1.1-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p5 (COBOL words). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2693 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 1-2 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       0100.
           DISPLAY "OK"
           STOP RUN.
