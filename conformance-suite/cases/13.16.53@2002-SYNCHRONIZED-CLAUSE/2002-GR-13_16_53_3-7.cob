      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-7
      *> rules: [GR-13.18.55.4-8, 2002-GR-13.16.53.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.53.3 GR7 (SYNCHRONIZED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR7:
      *> SYNCHRONIZED applies to each occurrence and implicit FILLER is
      *> generated for each occurrence, so table length = 3 x entry
      *> length. Test DISPLAYs unedited numeric OUT-NUM; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.55.4 GR8. Fails if only the first occurrence is
      *> aligned: the table would not be three times as long as an
      *> occurrence.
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
       01 OUT-NUM PIC Z(3)9.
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
