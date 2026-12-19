      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_1-p1
      *> rules: [2002-GR-8.3.1.1.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.1 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: A call-convention-name identifies an
      *> implementor-defined convention for mapping a method-name or a
      *> program-name to its externalized name; what the text leaves to
      *> the implementor, which this test does not show:
      *> 'implementor-defined convention' leaves to the implementor
      *> which call-convention-names exist, how names are externalized
      *> and which linkage attributes apply. A portable program can name
      *> none of them, so it can show only a default CALL. The test also
      *> DISPLAYs unedited numerics; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OUTERPGM.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-VAL PIC 9(2) VALUE 5.
000600 01 WS-ED  PIC Z9.
000700 PROCEDURE DIVISION.
000800     CALL "INNERPGM" USING WS-VAL
000900     MOVE WS-VAL TO WS-ED
001000     DISPLAY "OUTER VAL " WS-ED
001100     STOP RUN.
001200 IDENTIFICATION DIVISION.
001300 PROGRAM-ID. INNERPGM.
001400 DATA DIVISION.
001500 WORKING-STORAGE SECTION.
001600 01 IN-ED  PIC Z9.
001700 LINKAGE SECTION.
001800 01 LK-VAL PIC 9(2).
001900 PROCEDURE DIVISION USING LK-VAL.
002000     MOVE LK-VAL TO IN-ED
002100     DISPLAY "INNER GOT " IN-ED
002200     ADD 10 TO LK-VAL
002300     EXIT PROGRAM.
002400 END PROGRAM INNERPGM.
002500 END PROGRAM OUTERPGM.
