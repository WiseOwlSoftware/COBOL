      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-17-legal
      *> rules: [2002-SR-13.16.36.2-17, 2014-SR-13.18.38.2-18]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.2 SR17 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The contained program changes CNT to 4 and stores the four
      *> elements, since the content above the old count is undefined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 GLOBAL.
       01 GRP GLOBAL.
          05 ITEM PIC X OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       PROCEDURE DIVISION.
           MOVE 5 TO CNT
           MOVE "ABCDE" TO GRP
           CALL "INNERPG"
           DISPLAY GRP
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPG.
       PROCEDURE DIVISION.
           MOVE 3 TO CNT
           DISPLAY GRP
           DISPLAY ITEM (2)
           MOVE 4 TO CNT
           MOVE "WXYZ" TO GRP
           EXIT PROGRAM.
       END PROGRAM INNERPG.
       END PROGRAM OUTERPG.
