      *>--- conformance-case
      *> id: RV-15_84_4-1
      *> rules: [RV-15.84.4-1, GR-8.8.1.5.1-p1, RV-15.6-T21.78,
      *>    2014-RV-15.6-T22.72, RV-15.84.1-p2]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:15.84.4 RV1 (SQRT function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.84.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQRTSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9V9(5).
       01 E1 PIC 9.9(5).
       PROCEDURE DIVISION.
           COMPUTE R1 =
               FUNCTION SQRT(3.999999999999999999999999999999)
           MOVE R1 TO E1
           DISPLAY E1
           STOP RUN.
