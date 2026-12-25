      *>--- conformance-case
      *> id: same-sort-merge-area-external-file-85-control
      *> rules: [1985-SR-XI.2.5.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of same-sort-merge-area-external-file-85: the
      *> clause names F1, which is no external file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SSMEXTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "ssmexts.dat".
           SELECT F1 ASSIGN TO "ssmext1.dat".
           SELECT F2 ASSIGN TO "ssmext2.dat".
       I-O-CONTROL.
           SAME SORT-MERGE AREA FOR S1 F1.
       DATA DIVISION.
       FILE SECTION.
       SD  S1.
       01  S1-REC PIC X(5).
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2 IS EXTERNAL.
       01  F2-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
