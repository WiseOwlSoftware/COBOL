      *>--- conformance-case
      *> id: 2002-GR-13_16_62_3-6
      *> rules: [2002-GR-13.16.62.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.62.3 GR6 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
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
       MAIN-PARA.
           MOVE "ABC" TO REC
           VALIDATE REC
           IF FUNCTION EXCEPTION-STATUS = "EC-VALIDATE-VARYING"
              DISPLAY "EXCEPTION"
           ELSE
              DISPLAY "NO EXCEPTION"
           END-IF
           STOP RUN.
