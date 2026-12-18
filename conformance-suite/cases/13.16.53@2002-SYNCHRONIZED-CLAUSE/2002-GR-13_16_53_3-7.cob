      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-7
      *> rules: [2002-GR-13.16.53.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.53.3 GR7 (SYNCHRONIZED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-TBL.
             10 WS-ENT OCCURS 3 TIMES.
                15 WS-CHR PIC X.
                15 WS-NUM PIC S9(4) COMP SYNCHRONIZED.
       01 WS-IX  PIC 9 VALUE 0.
       01 OUT-NUM PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO WS-CHR (1)
           MOVE 11 TO WS-NUM (1)
           MOVE "B" TO WS-CHR (2)
           MOVE 222 TO WS-NUM (2)
           MOVE "C" TO WS-CHR (3)
           MOVE 3333 TO WS-NUM (3)
           PERFORM VARYING WS-IX FROM 1 BY 1 UNTIL WS-IX > 3
              MOVE WS-NUM (WS-IX) TO OUT-NUM
              DISPLAY WS-CHR (WS-IX) " " OUT-NUM
           END-PERFORM
           IF FUNCTION LENGTH (WS-TBL) =
              3 * FUNCTION LENGTH (WS-ENT (1))
              DISPLAY "UNIFORM"
           ELSE
              DISPLAY "NOT UNIFORM"
           END-IF
           STOP RUN.
