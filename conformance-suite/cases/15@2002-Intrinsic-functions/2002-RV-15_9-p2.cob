      *>--- conformance-case
      *> id: 2002-RV-15_9-p2
      *> rules: [2002-RV-15.9-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.9 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: 15.9
      *> is ASIN (15.8 is ANNUITY): 'The type of this function is
      *> numeric.' The test never references ASIN and DISPLAYs unedited
      *> numeric items RESULT-A/RESULT-B; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RESULT-E PIC -9.99.
       PROCEDURE DIVISION.
           COMPUTE RESULT-E ROUNDED = FUNCTION ASIN (1) * 2
           DISPLAY RESULT-E
           IF FUNCTION ASIN (0.5) > 0.52
              AND FUNCTION ASIN (0.5) < 0.53
              DISPLAY "NUMERIC"
           ELSE
              DISPLAY "WRONG"
           END-IF
           STOP RUN.
