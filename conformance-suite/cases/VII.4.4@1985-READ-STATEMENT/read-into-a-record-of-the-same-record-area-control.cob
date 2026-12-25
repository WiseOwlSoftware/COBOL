      *>--- conformance-case
      *> id: read-into-a-record-of-the-same-record-area-control
      *> rules: [2002-SR-14.8.29.2-2, 1985-SR-VII.4.4.3-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of read-into-a-record-of-the-same-record-area: the
      *> program has no SAME RECORD AREA clause, so G-REC has a storage
      *> area of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031srcf.dat".
           SELECT G ASSIGN TO "m1031srcg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-K PIC X.
           05  F-D PIC X(3).
       FD  G.
       01  G-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F G.
           MOVE "FREC" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO G-REC AT END DISPLAY "NO RECORD".
           DISPLAY G-REC.
           CLOSE F G.
           STOP RUN.
