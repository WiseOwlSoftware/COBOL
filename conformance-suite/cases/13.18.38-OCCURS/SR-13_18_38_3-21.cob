      *>--- conformance-case
      *> id: SR-13_18_38_3-21
      *> rules: [SR-13.18.38.3-21]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR21 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOEXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-CNT  PIC 9(2) EXTERNAL.
       01  EXT-REC  EXTERNAL.
           05  EXT-ITEM PIC X OCCURS 1 TO 10 TIMES
                        DEPENDING ON EXT-CNT.
       01  WS-LEN   PIC 9(2).
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO EXT-CNT
           MOVE "ABC" TO EXT-REC
           MOVE FUNCTION LENGTH(EXT-REC) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY EXT-REC
           DISPLAY EXT-ITEM(2)
           MOVE 5 TO EXT-CNT
           MOVE "VWXYZ" TO EXT-REC
           MOVE FUNCTION LENGTH(EXT-REC) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY EXT-REC
           DISPLAY EXT-ITEM(5)
           STOP RUN.
