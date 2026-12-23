      *>--- conformance-case
      *> id: 2002-SR-7_1_2_2-2
      *> rules: [2002-SR-7.1.2.2-2, 2014-SR-7.2.2.2-2]
      *> files: [NUMTXT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR2 (COPY statement). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2451 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION.
           COMPUTE N = (COPY NUMTXT.
           DISPLAY N
           STOP RUN.
