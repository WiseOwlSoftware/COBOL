      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-7
      *> rules: [2002-SR-13.16.55.2-7, 2014-SR-13.18.57.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR7 (TYPE clause). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1536 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-T TYPEDEF.
          05 GA PIC X(2).
          05 GB PIC X(2).
       01 ELEM-T TYPEDEF PIC X(4).
       77 W TYPE GRP-T.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO W.
           DISPLAY W.
           STOP RUN.
