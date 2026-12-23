      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-p1
      *> rules: [2002-GR-14.5.2.1.2.1-p1, 2014-GR-14.6.2.1.2.1-L2.1,
      *>    2014-GR-14.6.2.1.2.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.2.1 p1 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CALL "SUBP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT-E PIC X.
       LOCAL-STORAGE SECTION.
       01 CNT PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           ADD 1 TO CNT
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
