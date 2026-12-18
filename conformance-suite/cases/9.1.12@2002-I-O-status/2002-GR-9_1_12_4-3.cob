      *>--- conformance-case
      *> id: 2002-GR-9_1_12_4-3
      *> rules: [2002-GR-9.1.12.4-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.4 GR3 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOST23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "IOST23R"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "RECORD-ONE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 5 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "INVALID KEY"
           END-READ
           DISPLAY "STATUS " WS-ST
           MOVE 1 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "UNEXPECTED"
           END-READ
           DISPLAY "STATUS " WS-ST " " REL-REC
           CLOSE REL-FILE
           STOP RUN.
