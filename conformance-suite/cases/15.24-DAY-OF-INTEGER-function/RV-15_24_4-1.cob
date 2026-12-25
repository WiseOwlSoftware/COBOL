      *>--- conformance-case
      *> id: RV-15_24_4-1
      *> rules: [RV-15.24.4-1, GR-15.5.4-p1, RV-15.6-T21.18,
      *>    2014-AR-15.21.2-1, 2014-RV-15.21.3-1, 2014-GR-15.5.3-p1,
      *>    2014-RV-15.6-T22.15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.24.4 RV1 (DAY-OF-INTEGER function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOIJUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-JUL PIC 9(7).
       01  WS-JUL-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DAY-OF-INTEGER(1) TO WS-JUL
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           MOVE FUNCTION DAY-OF-INTEGER(365) TO WS-JUL
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           MOVE FUNCTION DAY-OF-INTEGER(366) TO WS-JUL
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           MOVE FUNCTION DAY-OF-INTEGER(1096) TO WS-JUL
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           MOVE FUNCTION DAY-OF-INTEGER(1461) TO WS-JUL
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           STOP RUN.
