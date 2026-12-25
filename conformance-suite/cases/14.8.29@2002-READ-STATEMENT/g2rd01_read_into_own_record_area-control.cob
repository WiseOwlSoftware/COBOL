      *>--- conformance-case
      *> id: g2rd01_read_into_own_record_area-control
      *> rules: [2002-SR-14.8.29.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2rd01_read_into_own_record_area: the receiving
      *> item is in the working storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RD01-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G2F ASSIGN TO "G2RD01.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G2F.
       01  R1 PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT G2F
           MOVE "AAAA" TO R1
           WRITE R1
           CLOSE G2F
           OPEN INPUT G2F
           READ G2F INTO W AT END DISPLAY "EOF" END-READ
           DISPLAY R1
           CLOSE G2F
           STOP RUN.
