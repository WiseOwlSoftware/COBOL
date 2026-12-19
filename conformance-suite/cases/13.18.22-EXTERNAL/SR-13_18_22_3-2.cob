      *>--- conformance-case
      *> id: SR-13_18_22_3-2
      *> rules: [SR-13.18.22.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.22.3 SR2 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-A EXTERNAL PIC X(5).
       01 EXT-B EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
           MOVE "ALPHA" TO EXT-A
           MOVE "BRAVO" TO EXT-B
           DISPLAY EXT-A
           DISPLAY EXT-B
           STOP RUN.
