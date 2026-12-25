      *>--- conformance-case
      *> id: 2002-RV-15_70-p2
      *> rules: [2002-RV-15.70-p2, 2014-RV-15.6-T22.74,
      *>    2002-RV-15.5-T22.65]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.70 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: 15.70
      *> is STANDARD-DEVIATION: 'The type of this function is numeric.'
      *> The test calls only SQRT (15.68) and REM (15.64), so it never
      *> reaches this rule; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9V99.
       01 E1 PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 ROUNDED =
               FUNCTION STANDARD-DEVIATION(1 2) + 1
           MOVE R1 TO E1
           DISPLAY E1
           COMPUTE R1 ROUNDED =
               FUNCTION STANDARD-DEVIATION(2 4 4 4 5 5 7 9) * 1.25
           MOVE R1 TO E1
           DISPLAY E1
           STOP RUN.
