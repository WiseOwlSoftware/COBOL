      *>--- conformance-case
      *> id: FMT-15_91_2
      *> rules: [FMT-15.91.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.91.2 (TEST-DAY-YYYYDDD function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.91.3 AR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDYFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-D PIC 9(7) VALUE 2004060.
       01 W-RES PIC 9.
       PROCEDURE DIVISION.
           COMPUTE W-RES = FUNCTION TEST-DAY-YYYYDDD ( W-D )
           DISPLAY "FORM OK"
           STOP RUN.
