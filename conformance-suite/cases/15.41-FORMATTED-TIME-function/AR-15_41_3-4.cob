      *>--- conformance-case
      *> id: AR-15_41_3-4
      *> rules: [AR-15.41.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.41.3 AR4 (FORMATTED-TIME function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FTOFFSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OFF PIC S9(4) VALUE -1439.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION FORMATTED-TIME ("hhmmss+hhmm" 45296 1439)
           DISPLAY FUNCTION FORMATTED-TIME ("hhmmss+hhmm" 45296
               WS-OFF)
           DISPLAY FUNCTION FORMATTED-TIME ("hhmmss+hhmm" 45296 90)
           STOP RUN.
