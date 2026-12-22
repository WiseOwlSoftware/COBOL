      *>--- conformance-case
      *> id: files_9_1_11-1
      *> rules: [GR-9.1.11-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.11 (Files): the file position indicator says what
      *> record is accessed next. The DISPLAY lines of its .out are
      *> what that requires of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPOSX3.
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
