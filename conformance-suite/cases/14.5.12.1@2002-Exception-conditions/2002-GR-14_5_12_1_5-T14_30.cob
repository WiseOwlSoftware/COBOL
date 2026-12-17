      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_30
      *> rules: [2002-GR-14.5.12.1.5-T14.30]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 30 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "ECIKREL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD REL-FILE.
       01 REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9(4).
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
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
               INVALID KEY DISPLAY "INVALID KEY " WS-FS
               NOT INVALID KEY DISPLAY "FOUND"
           END-READ
           DISPLAY "CONTINUED " WS-FS
           CLOSE REL-FILE
           STOP RUN.
