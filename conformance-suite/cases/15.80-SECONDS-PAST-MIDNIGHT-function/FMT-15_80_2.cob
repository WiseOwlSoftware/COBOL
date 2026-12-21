      *>--- conformance-case
      *> id: FMT-15_80_2
      *> rules: [FMT-15.80.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.80.2 (SECONDS-PAST-MIDNIGHT function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.80.3 RV2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPMFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SECS PIC 9(5)V9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-SECS = FUNCTION SECONDS-PAST-MIDNIGHT
           DISPLAY "FORMAT ACCEPTED"
           STOP RUN.
