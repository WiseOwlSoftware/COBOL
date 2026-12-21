      *>--- conformance-case
      *> id: FMT-15_93_2
      *> rules: [FMT-15.93.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.93.2 (TEST-NUMVAL function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.93.4 RV1a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-NUMVAL ( "42" ) TO R
           DISPLAY "FORMAT ACCEPTED"
           STOP RUN.
