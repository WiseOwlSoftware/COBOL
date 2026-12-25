      *>--- conformance-case
      *> id: GR-14_7_7-3
      *> rules: [GR-14.7.7-3, 2014-GR-14.7.6-3, GR-14.7.7-p1,
      *>    GR-14.9.8.4-1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:14.7.7 GR3 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARTRANS.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1      PIC 9.
       01  N2      PIC 9.
       01  E1      PIC 999.9.
       01  E2      PIC 999.9.
       01  N1-E PIC X.
       01  N2-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N1 = 10 / 4
           COMPUTE N2 ROUNDED = 10 / 4
           COMPUTE E1 = 123.456
           COMPUTE E2 ROUNDED = 123.456
           MOVE N1 TO N1-E
           DISPLAY N1-E
           MOVE N2 TO N2-E
           DISPLAY N2-E
           DISPLAY E1
           DISPLAY E2
           STOP RUN.
