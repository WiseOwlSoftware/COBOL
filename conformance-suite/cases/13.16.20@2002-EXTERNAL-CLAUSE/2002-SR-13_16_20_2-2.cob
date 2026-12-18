      *>--- conformance-case
      *> id: 2002-SR-13_16_20_2-2
      *> rules: [2002-SR-13.16.20.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.20.2 SR2 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-A IS EXTERNAL PIC X(5).
       01  EXT-B IS EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
           MOVE "ALPHA" TO EXT-A
           MOVE "BRAVO" TO EXT-B
           DISPLAY EXT-A
           DISPLAY EXT-B
           MOVE "CHAR " TO EXT-A
           DISPLAY EXT-B
           STOP RUN.
