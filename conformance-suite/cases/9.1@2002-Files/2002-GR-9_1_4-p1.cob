      *>--- conformance-case
      *> id: 2002-GR-9_1_4-p1
      *> rules: [2002-GR-9.1.4-p1, 2014-GR-9.1.4-p1]
      *> accept: [2002, 2014]
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §2002:9.1.4 p1: "A file connector is open when its open mode
      *> is either input, output, i-o, or extend. When a file connector
      *> is open, it is the linkage between the logical file and the
      *> physical file." A record is written in the output mode and one
      *> in the extend mode, and both come back in the input mode, in
      *> that order, before the at end condition. A file connector that
      *> does not link the logical file to the one physical file, or
      *> that loses the record of the extend mode, prints other lines.
      *> The i-o mode is not used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FCDATA"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAAA" TO F1-REC
           WRITE F1-REC
           DISPLAY "OUTPUT " WS-FS
           CLOSE F1
           OPEN EXTEND F1
           MOVE "BBBBB" TO F1-REC
           WRITE F1-REC
           DISPLAY "EXTEND " WS-FS
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF1"
           END-READ
           DISPLAY "READ1 " F1-REC
           READ F1
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY "READ2 " F1-REC
           READ F1
               AT END DISPLAY "AT END " WS-FS
           END-READ
           CLOSE F1
           DISPLAY "CLOSE " WS-FS
           STOP RUN.
