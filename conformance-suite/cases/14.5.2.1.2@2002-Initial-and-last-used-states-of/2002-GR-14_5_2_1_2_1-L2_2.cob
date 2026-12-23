      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-L2_2
      *> rules: [2002-GR-14.5.2.1.2.1-L2.2, 2014-GR-14.6.2.1.2.1-L2.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.2.1 GRL2.2 (Initial and last-used states of
      *> data). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by
      *> inventory-2002 w4 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBF"
           CANCEL "SUBF"
           CALL "SUBF"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "W4S05L22.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           CLOSE F
           DISPLAY "CLOSE " FS
           OPEN OUTPUT F
           DISPLAY "OPEN " FS
           GOBACK.
       END PROGRAM SUBF.
       END PROGRAM MAINP.
