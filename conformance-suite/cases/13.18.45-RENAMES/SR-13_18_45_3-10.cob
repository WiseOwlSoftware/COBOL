      *>--- conformance-case
      *> id: SR-13_18_45_3-10
      *> rules: [SR-13.18.45.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.45.3 SR10 (RENAMES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-B PIC X(2) VALUE "DE".
          05 WS-C PIC X(4) VALUE "FGHI".
       66 WS-R RENAMES WS-A THROUGH WS-B.
       PROCEDURE DIVISION.
           DISPLAY WS-R.
           MOVE "VWXYZ" TO WS-R.
           DISPLAY WS-REC.
           STOP RUN.
