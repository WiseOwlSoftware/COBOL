      *>--- conformance-case
      *> id: FMT-15_64_2
      *> rules: [FMT-15.64.2, RV-15.6-T21.58, 2014-FMT-15.60.1,
      *>    2014-RV-15.6-T22.54]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.64.2 (MOD function). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the WEAK drafts (checked
      *> against the 2023 text, §2023:15.64.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 11.
       01 B PIC 9 VALUE 5.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD ( A B )
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION MOD (17 5)
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
