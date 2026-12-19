      *>--- conformance-case
      *> id: 2002-RV-15_34_3-1
      *> rules: [2002-RV-15.34.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.34.3 RV1 (INTEGER function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Argument-1 is not rounded; the greatest integer <= 4.999…9 is
      *> 4, and the greatest integer <= -1.5 is -2. The test DISPLAYs R,
      *> an unedited numeric item; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTARG.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A2 PIC S9V9 VALUE -1.5.
       01 A3 PIC S9V9(30)
           VALUE 4.999999999999999999999999999999.
       01 R PIC -(3)9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION INTEGER (A3)
           DISPLAY R
           COMPUTE R = FUNCTION INTEGER (A2)
           DISPLAY R
           STOP RUN.
