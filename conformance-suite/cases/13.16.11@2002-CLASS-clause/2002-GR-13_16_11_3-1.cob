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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-REC.
          05 W-ITEM PIC X(3) CLASS IS NUMERIC.
          05 W-FLAG PIC 1 VALIDATE-STATUS IS ERROR FOR CONTENT
                ON W-ITEM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO W-ITEM
           DISPLAY W-ITEM
           VALIDATE W-REC
           IF W-FLAG = B"1"
               DISPLAY "CONTENT ERROR"
           ELSE
               DISPLAY "NO ERROR"
           END-IF
           MOVE "123" TO W-ITEM
           VALIDATE W-REC
           IF W-FLAG = B"1"
               DISPLAY "CONTENT ERROR"
           ELSE
               DISPLAY "NO ERROR"
           END-IF
           STOP RUN.
