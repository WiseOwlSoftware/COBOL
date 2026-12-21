      *>--- conformance-case
      *> id: 2002-GR-8_4_5_1_1-p1-2
      *> rules: [2002-GR-8.4.5.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.1.1 p1 (Local and global names). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF GLOBAL.
          05 TF PIC X(3).
       PROCEDURE DIVISION.
           CALL "INNERP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V TYPE T-REC.
       PROCEDURE DIVISION.
           MOVE "ABC" TO TF OF V
           DISPLAY TF OF V
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
