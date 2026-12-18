      *>--- conformance-case
      *> id: 2002-GR-14_5_1-p4
      *> rules: [2002-GR-14.5.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.1 p4 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-CNT PIC 9(2) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE 3 TO EXT-CNT
           CALL "SUBPROG"
           DISPLAY EXT-CNT
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-CNT PIC 9(2) EXTERNAL.
       PROCEDURE DIVISION.
           ADD 4 TO EXT-CNT
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
