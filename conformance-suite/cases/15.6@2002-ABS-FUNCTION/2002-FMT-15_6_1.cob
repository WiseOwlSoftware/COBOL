      *>--- conformance-case
      *> id: 2002-FMT-15_6_1
      *> rules: [2002-FMT-15.6.1, 2014-RV-15.7.3-1, 2014-FMT-15.7.1,
      *>    2002-RV-15.6.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.6.1 (ABS function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: The portability
      *> rules forbid DISPLAYing an unedited numeric item. W-RES PIC
      *> 9(3) is DISPLAYed three times. Its unsigned receiver would also
      *> hide a negative ABS result; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NEG PIC S9(3) VALUE -42.
       01 W-POS PIC S9(3) VALUE 17.
       01 W-ED  PIC -(5)9.
       PROCEDURE DIVISION.
           COMPUTE W-ED = FUNCTION ABS ( W-NEG )
           DISPLAY W-ED
           COMPUTE W-ED = FUNCTION ABS ( W-POS )
           DISPLAY W-ED
           COMPUTE W-ED = FUNCTION ABS ( -7 - 5 )
           DISPLAY W-ED
           STOP RUN.
