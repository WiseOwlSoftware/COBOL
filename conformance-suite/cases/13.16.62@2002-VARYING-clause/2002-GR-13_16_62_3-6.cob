      *>--- conformance-case
      *> id: 2002-GR-13_16_62_3-6
      *> rules: [2002-GR-13.16.62.3-6, 2014-GR-13.18.64.3-6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11, 2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.62.3 GR6 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR6:
      *> a non-integer FROM value sets EC-VALIDATE-VARYING and the
      *> VALIDATE is unsuccessful. If that exception is fatal, no
      *> declarative means abnormal end, so the IF never runs; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-VALIDATE-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 ITM PIC X OCCURS 3 TIMES
                VARYING V-CNT FROM 3 / 2 BY 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VV-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-VARYING.
       VV-PARA.
           DISPLAY "EXCEPTION"
           RESUME AT AFTER-VAL.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           MOVE "ABC" TO REC
           VALIDATE REC
           DISPLAY "NO EXCEPTION".
       AFTER-VAL.
           DISPLAY "DONE"
           STOP RUN.
