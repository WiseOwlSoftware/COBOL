      *>--- conformance-case
      *> id: 2002-GR-9_1_7_2-p3
      *> rules: [2002-GR-9.1.7.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.7.2 p3 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How many bytes does an implementation reserve per relative
      *> record on the device, and does the 2002 text make that choice
      *> observable to a conforming program? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELORG.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-FS  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "ALPHA01" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 1 FAILED"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "GAMMA03" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 3 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "MISSING 3"
           END-READ
           DISPLAY "[" REL-REC "]"
           MOVE 1 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "MISSING 1"
           END-READ
           DISPLAY "[" REL-REC "]"
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "NO RECORD 2 " WS-FS
           END-READ
           CLOSE REL-FILE
           STOP RUN.
