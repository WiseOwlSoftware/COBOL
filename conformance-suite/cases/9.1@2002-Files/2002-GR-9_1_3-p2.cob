      *>--- conformance-case
      *> id: 2002-GR-9_1_3-p2
      *> rules: [2002-GR-9.1.3-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.3 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCATTR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CONN-FILE ASSIGN TO "FCATTR2.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  CONN-FILE.
       01  CONN-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CONN-FILE
           MOVE "ABC" TO CONN-REC
           WRITE CONN-REC
           CLOSE CONN-FILE
           OPEN INPUT CONN-FILE
           READ CONN-FILE
               AT END DISPLAY "UNEXPECTED EOF"
           END-READ
           DISPLAY "READ " WS-STAT " " CONN-REC
           CLOSE CONN-FILE
           STOP RUN.
