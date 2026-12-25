      *>--- conformance-case
      *> id: same-sort-file-in-sort-and-sort-merge-areas-control
      *> rules: [SR-12.4.6.4.3-1, 2014-SR-12.4.6.2-1,
      *>    2002-SR-12.3.6.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of same-sort-file-in-sort-and-sort-merge-areas:
      *> each clause names a sort file of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420SSMK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420ssmf.dat".
           SELECT G ASSIGN TO "m420ssmg.dat".
           SELECT S ASSIGN TO "m420ssms.dat".
           SELECT T ASSIGN TO "m420ssmt.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR S F SAME SORT-MERGE AREA FOR T G.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       FD  G.
       01  G-REC PIC X(6).
       SD  S.
       01  S-REC PIC X(6).
       SD  T.
       01  T-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
