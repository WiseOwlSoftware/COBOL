      *>--- conformance-case
      *> id: FMT-15_9_2
      *> rules: [FMT-15.9.2, RV-15.9.1-p1, 2014-RV-15.6-T22.3,
      *>    2014-FMT-14.7.3.1, 2014-FMT-14.9.7.1, 2014-RV-15.9-p1,
      *>    RV-15.6-T21.3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.9.2 (ANNUITY function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:15.9.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.9999.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = FUNCTION ANNUITY (0 4)
           DISPLAY R
           COMPUTE R ROUNDED = FUNCTION ANNUITY (1 2)
           DISPLAY R
           STOP RUN.
