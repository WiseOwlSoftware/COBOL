      *>--- conformance-case
      *> id: 2002-SR-7_1_2_2-4
      *> rules: [2002-SR-7.1.2.2-4]
      *> files: [MYTXT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR4 (COPY statement). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2450 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COPYLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "MYTX" & "T".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG.
           STOP RUN.
