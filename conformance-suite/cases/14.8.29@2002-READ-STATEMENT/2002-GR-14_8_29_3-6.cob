      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-6
      *> rules: [2002-GR-14.8.29.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR6 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLOCK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDLOCKG"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ALPHA" TO F-REC
           WRITE F-REC
           MOVE "BETA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
           DISPLAY "R1 " WS-ST " " F-REC
           MOVE "GAMMA" TO F-REC
           REWRITE F-REC
           DISPLAY "RW " WS-ST
           READ F
           DISPLAY "R2 " WS-ST " " F-REC
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "R3 " WS-ST " " F-REC
           CLOSE F
           STOP RUN.
