      *>--- conformance-case
      *> id: RV-15_94_4-1
      *> rules: [RV-15.94.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.94.4 RV1 (TEST-NUMVAL-C function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNUMVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-NUMVAL-C(' 12.5 ') TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION TEST-NUMVAL-C('0 1') TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION TEST-NUMVAL-C('A1') TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION TEST-NUMVAL-C(' +.') TO WS-R
           DISPLAY WS-R
           STOP RUN.
