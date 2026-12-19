      *>--- conformance-case
      *> id: 2002-SR-13_16_62_2-1
      *> rules: [2002-SR-13.16.62.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.62.2 SR1 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC 9 OCCURS 3 VARYING VX FROM 1 BY 1.
       01  ELEM-E1 PIC X.
       PROCEDURE DIVISION.
           MOVE 7 TO ELEM (1)
           MOVE 8 TO ELEM (2)
           MOVE 9 TO ELEM (3)
           DISPLAY TBL
           MOVE ELEM (2) TO ELEM-E1
           DISPLAY ELEM-E1
           STOP RUN.
