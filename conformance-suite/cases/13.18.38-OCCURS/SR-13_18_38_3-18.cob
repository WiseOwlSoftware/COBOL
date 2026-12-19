      *>--- conformance-case
      *> id: SR-13_18_38_3-18
      *> rules: [SR-13.18.38.3-18]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR18 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 GLOBAL.
       01 GRP GLOBAL.
          05 ELEM PIC XX OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       PROCEDURE DIVISION.
           MOVE 3 TO CNT
           CALL "INNERP"
           MOVE 2 TO CNT
           DISPLAY GRP
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           MOVE "ABCDEFGHIJ" TO GRP
           DISPLAY GRP
           DISPLAY ELEM (3)
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
