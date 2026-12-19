      *>--- conformance-case
      *> id: 2002-RV-15_68-p2
      *> rules: [2002-RV-15.68-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.68 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 15.68 p2: SQRT 'The type of this function is numeric.' The test
      *> DISPLAYs the unedited numeric items R1-R3, whose displayed form
      *> the implementor decides; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC -(3)9.99.
       01 E2 PIC -(3)9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE E1 ROUNDED = FUNCTION SQRT (6.25) * 2
           COMPUTE E2 ROUNDED = FUNCTION SQRT (6.25) + 1
           DISPLAY E1
           DISPLAY E2
           STOP RUN.
