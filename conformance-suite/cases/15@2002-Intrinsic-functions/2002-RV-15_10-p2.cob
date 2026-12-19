      *>--- conformance-case
      *> id: 2002-RV-15_10-p2
      *> rules: [2002-RV-15.10-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.10 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 15.10 (ATAN) p2: The type of this function is numeric. The test
      *> DISPLAYs unedited numeric items R and S, which breaks the
      *> suite's portability rule; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE E ROUNDED = FUNCTION ATAN(1) * 4
           DISPLAY E
           IF FUNCTION ATAN(1) > 0.78 AND FUNCTION ATAN(1) < 0.79
               DISPLAY "NUMERIC"
           END-IF
           STOP RUN.
