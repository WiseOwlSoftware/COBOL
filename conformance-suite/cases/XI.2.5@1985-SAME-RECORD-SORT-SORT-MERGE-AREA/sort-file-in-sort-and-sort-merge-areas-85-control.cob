      *>--- conformance-case
      *> id: sort-file-in-sort-and-sort-merge-areas-85-control
      *> rules: [1985-SR-XI.2.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sort-file-in-sort-and-sort-merge-areas-85: each
      *> clause names a sort file of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMTWOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samtwo1.dat".
           SELECT F2 ASSIGN TO "samtwo2.dat".
           SELECT S1 ASSIGN TO "samtwo3.dat".
           SELECT S2 ASSIGN TO "samtwo4.dat".
       I-O-CONTROL.
           SAME SORT AREA F1 S1
           SAME SORT-MERGE AREA F2 S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       SD  S1.
       01  S1-REC PIC X(6).
       SD  S2.
       01  S2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
