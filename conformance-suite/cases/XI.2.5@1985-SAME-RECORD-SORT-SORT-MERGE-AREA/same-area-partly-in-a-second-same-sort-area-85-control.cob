      *>--- conformance-case
      *> id: same-area-partly-in-a-second-same-sort-area-85-control
      *> rules: [1985-SR-XI.2.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of same-area-partly-in-a-second-same-sort-area-85:
      *> both SAME SORT AREA clauses name F1 and F2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21AC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M21AC1".
           SELECT F2 ASSIGN TO "M21AC2".
           SELECT S1 ASSIGN TO "M21ACA".
           SELECT S2 ASSIGN TO "M21ACB".
       I-O-CONTROL.
           SAME AREA F1 F2 SAME SORT AREA S1 F1 F2
           SAME SORT AREA S2 F1 F2.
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
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
