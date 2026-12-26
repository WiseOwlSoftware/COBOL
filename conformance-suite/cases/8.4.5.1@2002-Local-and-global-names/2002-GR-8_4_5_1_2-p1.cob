      *>--- conformance-case
      *> id: 2002-GR-8_4_5_1_2-p1
      *> rules: [2002-GR-8.4.5.1.2-p1, 2014-GR-8.4.5.1.2-p1,
      *>    GR-8.4.6.2.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.1.2 p1 (Local and global names). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL GLOBAL.
          05 ELEM PIC X(3) OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
           MOVE "AAA" TO ELEM(1)
           MOVE "BBB" TO ELEM(2)
           MOVE "CCC" TO ELEM(3)
           SET IX TO 2
           CALL "INNER"
           DISPLAY ELEM(IX)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY ELEM(IX)
           SET IX UP BY 1
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
