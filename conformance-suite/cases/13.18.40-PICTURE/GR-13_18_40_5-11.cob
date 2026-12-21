      *>--- conformance-case
      *> id: GR-13_18_40_5-11
      *> rules: [GR-13.18.40.5-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.5 GR11 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED  PIC 9(5).99 LOCALE SIZE IS 20.
       01 WS-SRC PIC 9(5)V99 VALUE 1234.56.
       01 WS-DST PIC 9(5)V99 VALUE 0.
       PROCEDURE DIVISION.
           MOVE WS-SRC TO WS-ED
           MOVE WS-ED TO WS-DST
           IF WS-DST = 1234.56
               DISPLAY "ROUNDTRIP OK"
           ELSE
               DISPLAY "ROUNDTRIP BAD"
           END-IF
           DISPLAY WS-DST
           STOP RUN.
