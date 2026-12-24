      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-3
      *> rules: [2002-GR-13.16.17.3-3, 2014-GR-13.18.18.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.17.3 GR3 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> PRESENT WHEN false: item absent, not processed by VALIDATE, so
      *> no DESTINATION move. DEFAULT GR1 assigns a default only when
      *> the item is invalid on format or all spaces; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-AMT  PIC 9(3)
                     DEFAULT IS 123
                     DESTINATION IS OUT-AMT.
       01 OUT-AMT PIC 9(3) VALUE 0.
       01 OUT-ED  PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO IN-REC
           VALIDATE IN-REC
           MOVE OUT-AMT TO OUT-ED
           DISPLAY OUT-ED
           STOP RUN.
