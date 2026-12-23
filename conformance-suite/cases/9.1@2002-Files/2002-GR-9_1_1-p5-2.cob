      *>--- conformance-case
      *> id: 2002-GR-9_1_1-p5-2
      *> rules: [2002-GR-9.1.1-p5, 2014-GR-9.1.1-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.1 p5. "For each file connector there is one
      *> associated logical file that is referenced by the file-name
      *> that refers to that file connector, even though there may be
      *> several logical files associated with one physical file."
      *> F1 and F2 name one physical file: each reads its own logical
      *> file from the first record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWOLOG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "TWOLOG.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "TWOLOG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 BLOCK CONTAINS 3 RECORDS.
       01  R1 PIC X(3).
       FD  F2 BLOCK CONTAINS 3 RECORDS.
       01  R2 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAA" TO R1
           WRITE R1
           MOVE "BBB" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           OPEN INPUT F2
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "F1=" R1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "F1=" R1
           READ F2 AT END DISPLAY "EOF" END-READ
           DISPLAY "F2=" R2
           CLOSE F1 F2
           STOP RUN.
