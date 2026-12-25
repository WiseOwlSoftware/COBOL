      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p5
      *> rules: [2002-GR-8.6.3-p5, 2014-GR-8.6.3-p5, 2014-GR-8.6.3-p1,
      *>    2014-GR-8.6.3-p2, 2002-GR-8.6.3-p1, 2002-GR-8.6.3-p2,
      *>    2002-GR-8.6.5-p6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.3 p5 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           CALL "SUBPROG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTR PIC 9 VALUE 1.
       01  CTR-E PIC X.
       PROCEDURE DIVISION.
           MOVE CTR TO CTR-E
           DISPLAY CTR-E
           ADD 1 TO CTR
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
