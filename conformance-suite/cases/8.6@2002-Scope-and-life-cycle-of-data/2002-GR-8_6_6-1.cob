      *>--- conformance-case
      *> id: 2002-GR-8_6_6-1
      *> rules: [2002-GR-8.6.6-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.6 GR1 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-REC EXTERNAL.
          05 SHARED-VAL PIC X(5).
       PROCEDURE DIVISION.
           MOVE "ALPHA" TO SHARED-VAL
           CALL "SUBPROG"
           DISPLAY SHARED-VAL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-REC EXTERNAL.
          05 OTHER-NAME PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY OTHER-NAME
           MOVE "OMEGA" TO OTHER-NAME
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
