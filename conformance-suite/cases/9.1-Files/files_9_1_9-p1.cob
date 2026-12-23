      *>--- conformance-case
      *> id: files_9_1_9-p1
      *> rules: [GR-9.1.9-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.9 (Files): the terms reel and unit are synonymous
      *> and apply to sequential files. The DISPLAY lines of its .out
      *> are what that requires of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REELTST2X3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "REELTST2X3.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "RECORD-ONE" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           READ SEQ-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           CLOSE SEQ-FILE
           STOP RUN.
