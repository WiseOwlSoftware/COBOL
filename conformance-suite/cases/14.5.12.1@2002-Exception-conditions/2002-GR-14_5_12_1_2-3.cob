      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_2-3
      *> rules: [2002-GR-14.5.12.1.2-3, 2014-GR-14.6.12.1.2-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.2 GR3 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Table 14: EC-SIZE-TRUNCATION | Fatal | Significant digits
      *> truncated in store. ADD 1 TO X (PIC 9, 9) stores 10, so the
      *> status is EC-SIZE-TRUNCATION, not OVERFLOW; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-HANDLER-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-SIZE-TRUNCATION"
               DISPLAY "PROPAGATED TRUNCATION"
           ELSE
               DISPLAY "OTHER EXCEPTION"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "MAIN START"
           CALL "PROPSUB"
           DISPLAY "MAIN AFTER CALL"
           STOP RUN.
       END PROGRAM PROPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB START"
           ADD 1 TO X
           DISPLAY "SUB AFTER ADD"
           GOBACK.
       END PROGRAM PROPSUB.
