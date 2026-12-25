      *>--- conformance-case
      *> id: RV-15_94_4-1
      *> rules: [RV-15.94.4-1, RV-15.6-T21.88, 2014-RV-15.87.3-1,
      *>    2014-RV-15.6-T22.81]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.94.4 RV1 (TEST-NUMVAL-C function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The last line: "argument-1 contains only spaces" is an error of
      *> RV1 c), so three spaces give LENGTH + 1 = 4. It fails if spaces
      *> conform (0) or are characters in error (1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNUMVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 99.
       01  WS-R-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-NUMVAL-C(' 12.5 ') TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION TEST-NUMVAL-C('0 1') TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION TEST-NUMVAL-C('A1') TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION TEST-NUMVAL-C(' +.') TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION TEST-NUMVAL-C('   ') TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
