      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-1
      *> rules: [2002-GR-14.8.21.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.21.3 GR1 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The count stays 7, for the group has no character. With 3
      *> elements, stored again (their content was undefined), the two
      *> A are counted. Fails if the group is examined at its maximum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01 WS-GRP.
          05 WS-CH PIC X OCCURS 0 TO 5 TIMES DEPENDING ON WS-N.
       01 WS-CNT PIC 99 VALUE 7.
       01  WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 3 TO WS-N
           MOVE "ABA" TO WS-GRP
           MOVE 0 TO WS-N
           INSPECT WS-GRP TALLYING WS-CNT FOR ALL "A"
           INSPECT WS-GRP REPLACING ALL "A" BY "Z"
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E
           MOVE 3 TO WS-N
           MOVE "ABA" TO WS-GRP
           INSPECT WS-GRP TALLYING WS-CNT FOR ALL "A"
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E
           STOP RUN.
