      *>--- conformance-case
      *> id: GR-14_9_39_4-30
      *> rules: [GR-14.9.39.4-30, GR-14.9.39.1-p1, DOC-A.4.4-3,
      *>    2014-FMT-14.9.35.1, FMT-14.9.39.2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR30 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.39.3 SR29) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * Exercises SET capacity-name: TO, UP BY, DOWN BY, and the
      * rule that a capacity below the OCCURS minimum becomes the minimum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X(2) OCCURS DYNAMIC CAPACITY IN CAP-T
                FROM 2 TO 20.
       01 OUT-N PIC 99.
       01 N     PIC 99 VALUE 1.
       01  OUT-N-E PIC Z9.
       PROCEDURE DIVISION.
           SET CAP-T TO 5
           MOVE CAP-T TO OUT-N
           MOVE OUT-N TO OUT-N-E
           DISPLAY OUT-N-E
           SET CAP-T UP BY N + 2
           MOVE CAP-T TO OUT-N
           MOVE OUT-N TO OUT-N-E
           DISPLAY OUT-N-E
           SET CAP-T DOWN BY 2
           MOVE CAP-T TO OUT-N
           MOVE OUT-N TO OUT-N-E
           DISPLAY OUT-N-E
           SET CAP-T DOWN BY 50
           MOVE CAP-T TO OUT-N
           MOVE OUT-N TO OUT-N-E
           DISPLAY OUT-N-E
           STOP RUN.
