      *>--- conformance-case
      *> id: FMT-15_55_2
      *> rules: [FMT-15.55.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.55.2 (LOG function). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the WEAK drafts (checked
      *> against the 2023 text, §2023:15.55.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC 9V9 VALUE 0.5.
       01 R1 PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R1 ROUNDED = FUNCTION LOG ( A1 * 2 )
           DISPLAY R1
           DISPLAY "LOG FORMAT ACCEPTED"
           STOP RUN.
