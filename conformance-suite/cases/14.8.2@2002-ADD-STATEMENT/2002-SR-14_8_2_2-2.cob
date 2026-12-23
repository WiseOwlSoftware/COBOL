      *>--- conformance-case
      *> id: 2002-SR-14_8_2_2-2
      *> rules: [2002-SR-14.8.2.2-2, 2014-SR-14.9.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR2 (ADD statement). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0844 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(2) VALUE "12".
       01 WS-N PIC 9(2) VALUE 12.
       01 WS-B PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           ADD WS-A TO WS-B.
           DISPLAY WS-B.
           STOP RUN.
