      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-1
      *> rules: [2002-GR-14.5.2.1.2.1-1, 2014-GR-14.6.2.1.2.1-1,
      *>    2014-GR-8.6.5-p5, 2014-GR-14.6.2.1.2-p1,
      *>    2002-GR-14.5.2.1.2-p1, 2002-GR-8.6.5-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.2.1 GR1 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. CNTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FCNT PIC 9 VALUE 5.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
           MOVE FCNT TO RES
           ADD 1 TO FCNT
           GOBACK.
       END FUNCTION CNTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION CNTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 NX PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION CNTF TO N
           MOVE N TO NX
           DISPLAY "F " NX
           MOVE FUNCTION CNTF TO N
           MOVE N TO NX
           DISPLAY "F " NX
           STOP RUN.
       END PROGRAM MAINP.
