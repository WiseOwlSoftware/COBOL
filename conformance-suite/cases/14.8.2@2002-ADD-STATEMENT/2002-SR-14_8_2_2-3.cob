      *>--- conformance-case
      *> id: 2002-SR-14_8_2_2-3
      *> rules: [2002-SR-14.8.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR3 (ADD statement). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0844 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 10.
       PROCEDURE DIVISION.
           ADD "5" TO WS-A.
           DISPLAY WS-A.
           STOP RUN.
