      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-20
      *> rules: [2002-GR-13.16.61.3-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR20 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALFMT5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-CODE PIC X INVALID IS "Z".
          05 WS-STAT PIC X VALIDATE-STATUS IS "E"
                WHEN ERROR ON CONTENT FOR WS-CODE.
          05 WS-OK   PIC X VALIDATE-STATUS IS "Y"
                WHEN NO ERROR ON CONTENT FOR WS-CODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Z" TO WS-CODE
           MOVE "-" TO WS-STAT
           MOVE "-" TO WS-OK
           VALIDATE WS-REC
           DISPLAY "Z:" WS-STAT WS-OK
           MOVE "A" TO WS-CODE
           MOVE "-" TO WS-STAT
           MOVE "-" TO WS-OK
           VALIDATE WS-REC
           DISPLAY "A:" WS-STAT WS-OK
           STOP RUN.
