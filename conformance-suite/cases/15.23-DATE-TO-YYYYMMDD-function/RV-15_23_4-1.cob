      *>--- conformance-case
      *> id: RV-15_23_4-1
      *> rules: [RV-15.23.4-1, RV-15.23.1-p1, RV-15.6-T21.17,
      *>    2002-RV-15.18-p1, 2014-RV-15.20-p1, 2002-RV-15.5-T22.13,
      *>    2014-RV-15.6-T22.14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.23.4 RV1 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(8).
       01  WS-R-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (851003, 10, 2002)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R =
               FUNCTION DATE-TO-YYYYMMDD (981002, (-10), 1994)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (051003, 50, 2000)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
