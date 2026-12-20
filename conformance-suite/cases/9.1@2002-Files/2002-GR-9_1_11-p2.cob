      *>--- conformance-case
      *> id: 2002-GR-9_1_11-p2
      *> rules: [2002-GR-9.1.11-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.11 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "FPIREL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "AAAA" TO REL-REC
           WRITE REL-REC
           MOVE 2 TO WS-KEY
           MOVE "BBBB" TO REL-REC
           WRITE REL-REC
           MOVE 3 TO WS-KEY
           MOVE "CCCC" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 2 TO WS-KEY
           READ REL-FILE
           DISPLAY REL-REC
           READ REL-FILE NEXT
           DISPLAY REL-REC
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-KEY-E
           CLOSE REL-FILE
           STOP RUN.
