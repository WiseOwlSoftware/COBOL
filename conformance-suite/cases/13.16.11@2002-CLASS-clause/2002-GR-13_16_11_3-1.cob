      *>--- conformance-case
      *> id: 2002-GR-13_16_11_3-1
      *> rules: [GR-13.18.11.4-1, 2002-GR-13.16.11.3-1,
      *>    2014-GR-13.18.11.3-1, 2002-GR-14.8.46.3-4,
      *>    2002-GR-14.8.46.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.11.3 GR1 (CLASS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> VALIDATE: the entry of identifier-1 or an item subordinate to
      *> it shall not contain a VALIDATE-STATUS clause referencing
      *> identifier-1 or an item subordinate to it; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.11.4 GR1 has the same text. Fails if the MOVE of
      *> "ABC" checks the clause, or if VALIDATE does not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-REC.
          05 W-ITEM PIC X(3) CLASS IS NUMERIC.
       01 W-STAT.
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
