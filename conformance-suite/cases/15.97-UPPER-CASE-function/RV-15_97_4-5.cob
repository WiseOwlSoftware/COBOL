      *>--- conformance-case
      *> id: RV-15_97_4-5
      *> rules: [RV-15.97.4-5, 2014-RV-15.6-T22.84, 2014-FMT-15.90.1,
      *>    2014-RV-15.90.3-1, 2014-RV-15.90.3-5, RV-15.97.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.97.4 RV5 (UPPER-CASE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UCASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN  PIC X(9) VALUE "abc Xyz 1".
       01 WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY "[" FUNCTION UPPER-CASE(WS-IN) "]"
           MOVE FUNCTION LENGTH(FUNCTION UPPER-CASE(WS-IN))
             TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
