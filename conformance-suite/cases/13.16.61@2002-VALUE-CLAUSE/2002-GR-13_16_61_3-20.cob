      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-20
      *> rules: [GR-13.18.63.4-25, 2002-GR-13.16.61.3-20,
      *>    2014-GR-13.18.63.3-21, 2002-FMT-13.14.1, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR20 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> VALIDATE SR (cited by WiseOwl): no entry of identifier-1 or
      *> subordinate to it shall hold a VALIDATE-STATUS clause
      *> referencing identifier-1 or an item subordinate to it; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.63.4 GR25 keeps the rule. Fails if the entry is not
      *> applied at content validation, or sets another indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALFMT5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-CODE PIC X.
             88 VALUE "Z" IS INVALID.
       01 WS-STAT PIC X VALIDATE-STATUS IS "E"
                WHEN ERROR ON CONTENT FOR WS-CODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Z" TO WS-CODE
           MOVE "-" TO WS-STAT
           VALIDATE WS-REC
           IF WS-STAT = "E"
               DISPLAY "Z:ERR"
           ELSE
               DISPLAY "Z:OK"
           END-IF
           MOVE "A" TO WS-CODE
           MOVE "-" TO WS-STAT
           VALIDATE WS-REC
           IF WS-STAT = "E"
               DISPLAY "A:ERR"
           ELSE
               DISPLAY "A:OK"
           END-IF
           STOP RUN.
