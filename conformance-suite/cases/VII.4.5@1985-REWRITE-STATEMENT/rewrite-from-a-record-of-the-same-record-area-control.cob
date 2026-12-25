      *>--- conformance-case
      *> id: rewrite-from-a-record-of-the-same-record-area-control
      *> rules: [2002-SR-14.8.33.2-1, 1985-SR-VII.4.5.3-1]
      *> accept: [85, 2002]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> The control of rewrite-from-a-record-of-the-same-record-area:
      *> the program has no SAME RECORD AREA clause, so G-REC has a
      *> storage area of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SWC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031swcf.dat".
           SELECT G ASSIGN TO "m1031swcg.dat".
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
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD".
           MOVE "GREC" TO G-REC.
           REWRITE F-REC FROM G-REC.
           CLOSE F G.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY F-REC.
           CLOSE F.
           STOP RUN.
