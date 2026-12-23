      *>--- conformance-case
      *> id: RV-15_57_4-5
      *> rules: [RV-15.57.4-5, RV-15.6-T21.51, 2014-FMT-15.53.1,
      *>    2014-RV-15.53.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.57.4 RV5 (LOWER-CASE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN  PIC X(8) VALUE "ABC def1".
       01 WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY "[" FUNCTION LOWER-CASE(WS-IN) "]"
           MOVE FUNCTION LENGTH(FUNCTION LOWER-CASE(WS-IN))
             TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
