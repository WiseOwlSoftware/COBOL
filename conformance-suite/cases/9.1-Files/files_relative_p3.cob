      *>--- conformance-case
      *> id: files_relative_p3
      *> rules: [GR-9.1.7.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.7.3 (Relative organization): a relative record is
      *> stored or retrieved by its relative record number. The DISPLAY
      *> lines of its .out are what that requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELORGX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELORGX3.DAT"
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
