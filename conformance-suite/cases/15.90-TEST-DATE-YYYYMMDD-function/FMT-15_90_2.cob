      *>--- conformance-case
      *> id: FMT-15_90_2
      *> rules: [FMT-15.90.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.90.2 (TEST-DATE-YYYYMMDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.90.3 AR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(8) VALUE 20240229.
       01 W PIC 9.
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION TEST-DATE-YYYYMMDD (D)
           COMPUTE W = FUNCTION TEST-DATE-YYYYMMDD (20240229)
           DISPLAY "ACCEPTED"
           STOP RUN.
