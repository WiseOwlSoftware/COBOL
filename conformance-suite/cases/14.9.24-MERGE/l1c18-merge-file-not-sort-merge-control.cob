      *>--- conformance-case
      *> id: l1c18-merge-file-not-sort-merge-control
      *> rules: [SR-14.9.24.3-2, 2014-SR-14.9.23.2-2, 2014-SR-9.1.17-p2,
      *>    2002-SR-14.8.23.2-2, 1985-SR-XI.4.1.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c18-merge-file-not-sort-merge:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18C-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1c18c1.dat".
           SELECT F2 ASSIGN TO "l1c18c2.dat".
           SELECT F3 ASSIGN TO "l1c18c3.dat".
           SELECT FO ASSIGN TO "l1c18co.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC        PIC X(5).
       FD  F2.
       01  F2-REC        PIC X(5).
       SD  F3.
       01  F3-REC        PIC X(5).
       FD  FO.
       01  FO-REC        PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE F3 ON ASCENDING KEY F3-REC
               USING F1 F2 GIVING FO.
           DISPLAY "OK"
           STOP RUN.
