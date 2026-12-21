      *>--- conformance-case
      *> id: RV-15_23_4-1
      *> rules: [RV-15.23.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (851003, 10, 2002)
           DISPLAY WS-R
           COMPUTE WS-R =
               FUNCTION DATE-TO-YYYYMMDD (981002, (-10), 1994)
           DISPLAY WS-R
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (051003, 50, 2000)
           DISPLAY WS-R
           STOP RUN.
