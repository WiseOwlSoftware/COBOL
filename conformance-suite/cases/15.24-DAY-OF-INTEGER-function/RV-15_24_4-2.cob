      *>--- conformance-case
      *> id: RV-15_24_4-2
      *> rules: [RV-15.24.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.24.4 RV2 (DAY-OF-INTEGER function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION DAY-OF-INTEGER(1)
           DISPLAY WS-R
           COMPUTE WS-R = FUNCTION DAY-OF-INTEGER(365)
           DISPLAY WS-R
           COMPUTE WS-R = FUNCTION DAY-OF-INTEGER(366)
           DISPLAY WS-R
           COMPUTE WS-R = FUNCTION DAY-OF-INTEGER(1461)
           DISPLAY WS-R
           STOP RUN.
