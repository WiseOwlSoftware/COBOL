      *>--- conformance-case
      *> id: 2002-GR-9_1_11-1
      *> rules: [2002-GR-9.1.11-1, 2014-GR-9.1.11-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.11 GR1: "No valid record position has been
      *> established." The case after the at end condition: the first
      *> READ is successful, the second gives status 10, and no valid
      *> record position is left, so the third gives 46, which the
      *> declarative displays. A compiler whose READ after the at end
      *> condition succeeds, or gives 10 again, prints another last
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "NOPOSF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SEQ-FILE.
       ERR-PARA.
           DISPLAY WS-STAT
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "AAAAA" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
           END-READ
           DISPLAY WS-STAT
           DISPLAY SEQ-REC
           READ SEQ-FILE
               AT END CONTINUE
           END-READ
           DISPLAY WS-STAT
           READ SEQ-FILE
           END-READ
           CLOSE SEQ-FILE
           STOP RUN.
