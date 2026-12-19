      *>--- conformance-case
      *> id: 2002-GR-13_16_11_3-1
      *> rules: [2002-GR-13.16.11.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.11.3 GR1 (CLASS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR1:
      *> CLASS takes effect in content validation of VALIDATE and is
      *> ignored elsewhere. The flag must use the 2002 form
      *> VALIDATE-STATUS IS literal WHEN ERROR ON CONTENT FOR item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-REC.
          05 W-ITEM PIC X(3) CLASS IS NUMERIC.
          05 W-FLAG PIC X VALIDATE-STATUS IS "E"
                WHEN ERROR ON CONTENT FOR W-ITEM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO W-ITEM
           DISPLAY W-ITEM
           MOVE SPACE TO W-FLAG
           VALIDATE W-REC
           IF W-FLAG = "E"
               DISPLAY "CONTENT ERROR"
           ELSE
               DISPLAY "NO ERROR"
           END-IF
           MOVE "123" TO W-ITEM
           MOVE SPACE TO W-FLAG
           VALIDATE W-REC
           IF W-FLAG = "E"
               DISPLAY "CONTENT ERROR"
           ELSE
               DISPLAY "NO ERROR"
           END-IF
           STOP RUN.
